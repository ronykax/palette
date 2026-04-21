import Foundation

struct CommandResultEnvelope: Codable, Sendable {
    let payload: CommandViewPayload
    var actions: [CommandAction]
    var metadata: [String: String]

    init(
        payload: CommandViewPayload,
        actions: [CommandAction] = [],
        metadata: [String: String] = [:]
    ) {
        self.payload = payload
        self.actions = actions
        self.metadata = metadata
    }
}

struct CommandAction: Codable, Identifiable, Sendable {
    let id: String
    let title: String
    let systemImage: String?
    let destination: CommandViewPayload?

    init(
        id: String,
        title: String,
        systemImage: String? = nil,
        destination: CommandViewPayload? = nil
    ) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.destination = destination
    }
}

indirect enum CommandViewPayload: Codable, Sendable {
    case list(ListPayload)
    case grid(GridPayload)
    case chat(ChatPayload)

    private enum CodingKeys: String, CodingKey {
        case type
        case list
        case grid
        case chat
    }

    private enum PayloadType: String, Codable {
        case list
        case grid
        case chat
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(PayloadType.self, forKey: .type)
        switch type {
        case .list:
            self = .list(try container.decode(ListPayload.self, forKey: .list))
        case .grid:
            self = .grid(try container.decode(GridPayload.self, forKey: .grid))
        case .chat:
            self = .chat(try container.decode(ChatPayload.self, forKey: .chat))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .list(let payload):
            try container.encode(PayloadType.list, forKey: .type)
            try container.encode(payload, forKey: .list)
        case .grid(let payload):
            try container.encode(PayloadType.grid, forKey: .type)
            try container.encode(payload, forKey: .grid)
        case .chat(let payload):
            try container.encode(PayloadType.chat, forKey: .type)
            try container.encode(payload, forKey: .chat)
        }
    }
}

struct ListPayload: Codable, Sendable {
    let title: String
    let items: [ListItemPayload]
}

struct ListItemPayload: Codable, Identifiable, Sendable {
    let id: String
    let title: String
    let iconSystemName: String
    let destination: CommandViewPayload?
}

struct GridPayload: Codable, Sendable {
    let title: String
    let items: [GridItemPayload]
}

struct GridItemPayload: Codable, Identifiable, Sendable {
    let id: String
    let iconSystemName: String
    let accessibilityLabel: String
    let destination: CommandViewPayload?
}

struct ChatPayload: Codable, Sendable {
    let title: String
    let messages: [ChatMessagePayload]
}

struct ChatMessagePayload: Codable, Identifiable, Sendable {
    enum Role: String, Codable, Sendable {
        case system
        case assistant
        case user
    }

    let id: String
    let role: Role
    let content: String
    let destination: CommandViewPayload?
}
