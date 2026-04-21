import Foundation
import JavaScriptCore

struct JavaScriptCoreRunner: Sendable {
    @MainActor
    func invokeJavaScript(
        source: String,
        entryPoint: String,
        request: CommandRequest
    ) throws -> CommandResultEnvelope {
        let virtualMachine = JSVirtualMachine()
        guard let context = JSContext(virtualMachine: virtualMachine) else {
            throw CommandRuntimeError.executionFailed("Unable to initialize JSContext.")
        }

        let hostBridge = HostBridge(
            capabilities: request.capabilities,
            requestID: request.requestID
        )
        context.setObject(hostBridge, forKeyedSubscript: "host" as NSString)

        var capturedError: String?
        context.exceptionHandler = { _, exception in
            capturedError = exception?.toString()
        }

        context.evaluateScript(source)
        if let capturedError {
            throw CommandRuntimeError.executionFailed(capturedError)
        }

        guard let function = context.objectForKeyedSubscript(entryPoint), !function.isUndefined else {
            throw CommandRuntimeError.missingEntryPoint(entryPoint)
        }

        let encoder = JSONEncoder()
        let requestData = try encoder.encode(request)
        let requestJSONString = String(data: requestData, encoding: .utf8) ?? "{}"

        guard let resultValue = function.call(withArguments: [requestJSONString]) else {
            throw CommandRuntimeError.executionFailed("Entry point did not return a value.")
        }
        if let capturedError {
            throw CommandRuntimeError.executionFailed(capturedError)
        }

        guard let jsonString = resultValue.toString(),
              let jsonData = jsonString.data(using: .utf8) else {
            throw CommandRuntimeError.invalidResultShape
        }

        let decoder = JSONDecoder()
        return try decoder.decode(CommandResultEnvelope.self, from: jsonData)
    }
}
