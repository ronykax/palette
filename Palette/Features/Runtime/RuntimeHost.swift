import Foundation
import Combine
import OSLog

enum RuntimeIsolationMode: Sendable {
    case inProcess
    case xpc
}

@MainActor
final class RuntimeHost: ObservableObject {
    @Published private(set) var latestEvent: CommandLifecycleEvent?

    private let logger = Logger(subsystem: "Palette.Runtime", category: "RuntimeHost")
    private let maxPayloadBytes: Int
    private let timeoutMilliseconds: Int
    private let transport: CommandRuntimeTransport

    init(
        isolationMode: RuntimeIsolationMode = .inProcess,
        maxPayloadBytes: Int = 250_000,
        timeoutMilliseconds: Int = 2_500
    ) {
        let factory = RuntimeTransportFactory()
        self.transport = switch isolationMode {
        case .inProcess:
            factory.makeInProcessTransport()
        case .xpc:
            factory.makeXPCTransportPlaceholder()
        }
        self.maxPayloadBytes = maxPayloadBytes
        self.timeoutMilliseconds = timeoutMilliseconds
    }

    init(
        transport: CommandRuntimeTransport,
        maxPayloadBytes: Int = 250_000,
        timeoutMilliseconds: Int = 2_500
    ) {
        self.transport = transport
        self.maxPayloadBytes = maxPayloadBytes
        self.timeoutMilliseconds = timeoutMilliseconds
    }

    func execute(
        command: Command,
        query: String,
        isDarkMode: Bool
    ) async throws -> CommandResultEnvelope {
        let requestID = UUID().uuidString
        let context = CommandExecutionContext(
            query: query,
            localeIdentifier: Locale.current.identifier,
            isDarkMode: isDarkMode
        )
        let request = CommandRequest(
            protocolVersion: 1,
            requestID: requestID,
            commandID: command.id,
            context: context,
            capabilities: CommandCapabilities(canLog: true),
            deadlineMs: timeoutMilliseconds
        )

        publish(.started(requestID: requestID, commandID: command.id))
        let startedAt = ContinuousClock.now

        do {
            let result = try await withThrowingTaskGroup(of: CommandResult.self) { group in
                group.addTask { [self] in
                    try Task.checkCancellation()
                    return try await self.transport.invoke(command: command, request: request, eventSink: { event in
                        Task { @MainActor in
                            self.publish(event)
                        }
                    })
                }

                group.addTask { [self] in
                    try await Task.sleep(for: .milliseconds(self.timeoutMilliseconds))
                    throw CommandRuntimeError.timedOut(self.timeoutMilliseconds)
                }

                let first = try await group.next()!
                group.cancelAll()
                return first
            }

            try enforcePayloadLimit(result)
            publish(.completed(requestID: requestID))

            let duration = ContinuousClock.now - startedAt
            logger.info("run_id=\(requestID, privacy: .public) command_id=\(command.id, privacy: .public) status=completed duration_ms=\(Int(duration.components.seconds * 1000), privacy: .public)")
            return result.envelope
        } catch is CancellationError {
            publish(.cancelled(requestID: requestID))
            logger.warning("run_id=\(requestID, privacy: .public) command_id=\(command.id, privacy: .public) status=cancelled")
            throw CommandRuntimeError.cancelled
        } catch let runtimeError as CommandRuntimeError {
            let mappedError = CommandError(
                requestID: requestID,
                code: String(describing: runtimeError),
                message: runtimeError.localizedDescription
            )
            publish(.failed(mappedError))
            logger.error("run_id=\(requestID, privacy: .public) command_id=\(command.id, privacy: .public) status=failed error=\(mappedError.message, privacy: .public)")
            throw runtimeError
        } catch {
            let mappedError = CommandError(
                requestID: requestID,
                code: "unexpected_error",
                message: error.localizedDescription
            )
            publish(.failed(mappedError))
            logger.error("run_id=\(requestID, privacy: .public) command_id=\(command.id, privacy: .public) status=failed error=\(mappedError.message, privacy: .public)")
            throw CommandRuntimeError.executionFailed(error.localizedDescription)
        }
    }

    private func enforcePayloadLimit(_ result: CommandResult) throws {
        let data = try JSONEncoder().encode(result)
        guard data.count <= maxPayloadBytes else {
            throw CommandRuntimeError.payloadTooLarge(data.count)
        }
    }

    private func publish(_ event: CommandLifecycleEvent) {
        latestEvent = event
    }
}
