import Foundation

struct InProcessJavaScriptRuntimeTransport: CommandRuntimeTransport {
    private let runner = JavaScriptCoreRunner()

    func invoke(
        command: Command,
        request: CommandRequest,
        eventSink: @escaping @Sendable (CommandLifecycleEvent) -> Void
    ) async throws -> CommandResult {
        let descriptor = command.execution

        switch descriptor {
        case .javascript(let source, let entryPoint):
            let envelope = try await MainActor.run {
                try runner.invokeJavaScript(
                    source: source,
                    entryPoint: entryPoint,
                    request: request
                )
            }
            eventSink(.progress(CommandProgress(requestID: request.requestID, message: "Rendered payload")))
            return CommandResult(
                requestID: request.requestID,
                envelope: envelope,
                isPartial: false
            )
        }
    }
}
