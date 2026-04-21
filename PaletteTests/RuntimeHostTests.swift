import XCTest
@testable import Palette

private struct StubTransport: CommandRuntimeTransport {
    let result: Result<CommandResult, Error>

    func invoke(
        command: Command,
        request: CommandRequest,
        eventSink: @escaping @Sendable (CommandLifecycleEvent) -> Void
    ) async throws -> CommandResult {
        eventSink(.progress(CommandProgress(requestID: request.requestID, message: "stub")))
        return try result.get()
    }
}

@MainActor
final class RuntimeHostTests: XCTestCase {
    func testRuntimeHostReturnsEnvelopeForSuccessfulCommand() async throws {
        let envelope = CommandResultEnvelope(
            payload: .grid(
                GridPayload(
                    title: "Grid",
                    items: [
                        GridItemPayload(
                            id: "g1",
                            iconSystemName: "star",
                            accessibilityLabel: "Star",
                            destination: nil
                        )
                    ]
                )
            )
        )
        let command = Command(
            id: "test.command",
            title: "Test Command",
            iconSystemName: "sparkle",
            kind: .builtin,
            execution: .javascript(source: "function run(){ return '{}' }")
        )
        let host = RuntimeHost(
            transport: StubTransport(
                result: .success(
                    CommandResult(
                        requestID: "test-request",
                        envelope: envelope,
                        isPartial: false
                    )
                )
            ),
            maxPayloadBytes: 100_000,
            timeoutMilliseconds: 500
        )

        let executed = try await host.execute(
            command: command,
            query: "",
            isDarkMode: false
        )

        switch executed.payload {
        case .grid(let payload):
            XCTAssertEqual(payload.items.count, 1)
        default:
            XCTFail("Expected grid payload")
        }
    }
}
