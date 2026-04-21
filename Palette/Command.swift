import Foundation

enum CommandKind: String, Codable, Sendable {
    case builtin
    case userExtension
}

enum CommandExecutionDescriptor: Sendable {
    case javascript(source: String, entryPoint: String = "run")
}

struct Command: Identifiable, Sendable {
    let id: String
    let title: String
    let iconSystemName: String
    let kind: CommandKind
    let execution: CommandExecutionDescriptor
}
