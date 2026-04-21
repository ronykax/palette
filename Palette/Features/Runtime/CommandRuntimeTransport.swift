import Foundation

protocol CommandRuntimeTransport: Sendable {
    func invoke(
        command: Command,
        request: CommandRequest,
        eventSink: @escaping @Sendable (CommandLifecycleEvent) -> Void
    ) async throws -> CommandResult
}

struct RuntimeTransportFactory: Sendable {
    func makeInProcessTransport() -> CommandRuntimeTransport {
        InProcessJavaScriptRuntimeTransport()
    }

    func makeXPCTransportPlaceholder() -> CommandRuntimeTransport {
        XPCCommandRuntimeTransportPlaceholder()
    }
}

struct XPCCommandRuntimeTransportPlaceholder: CommandRuntimeTransport {
    func invoke(
        command: Command,
        request: CommandRequest,
        eventSink: @escaping @Sendable (CommandLifecycleEvent) -> Void
    ) async throws -> CommandResult {
        throw CommandRuntimeError.executionFailed(
            "XPC runtime transport is not implemented yet."
        )
    }
}
