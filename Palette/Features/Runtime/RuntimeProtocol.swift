import Foundation

struct CommandExecutionContext: Codable, Sendable {
    var query: String
    var localeIdentifier: String
    var isDarkMode: Bool
}

struct CommandCapabilities: Codable, Sendable {
    var canLog: Bool
}

struct CommandRequest: Codable, Sendable {
    let protocolVersion: Int
    let requestID: String
    let commandID: String
    let context: CommandExecutionContext
    let capabilities: CommandCapabilities
    let deadlineMs: Int
}

struct CommandProgress: Codable, Sendable {
    let requestID: String
    let message: String
}

struct CommandResult: Codable, Sendable {
    let requestID: String
    let envelope: CommandResultEnvelope
    let isPartial: Bool
}

struct CommandError: Codable, Sendable, Error {
    let requestID: String
    let code: String
    let message: String
}

enum CommandLifecycleEvent: Sendable {
    case started(requestID: String, commandID: String)
    case progress(CommandProgress)
    case completed(requestID: String)
    case cancelled(requestID: String)
    case failed(CommandError)
}

enum CommandRuntimeError: Error, LocalizedError, Sendable {
    case missingEntryPoint(String)
    case executionFailed(String)
    case invalidResultShape
    case payloadTooLarge(Int)
    case timedOut(Int)
    case cancelled

    var errorDescription: String? {
        switch self {
        case .missingEntryPoint(let functionName):
            return "Missing JavaScript entry point '\(functionName)'."
        case .executionFailed(let details):
            return "Command execution failed: \(details)"
        case .invalidResultShape:
            return "Command returned an invalid result payload."
        case .payloadTooLarge(let bytes):
            return "Command payload exceeded limit (\(bytes) bytes)."
        case .timedOut(let milliseconds):
            return "Command timed out after \(milliseconds)ms."
        case .cancelled:
            return "Command execution was cancelled."
        }
    }
}
