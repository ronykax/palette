import Foundation

struct PalettePage: Identifiable, Sendable {
    enum Kind: Sendable {
        case root
        case list(ListPayload)
        case grid(GridPayload)
        case chat(ChatPayload)
    }

    let id: UUID
    let title: String
    let kind: Kind

    static let root = PalettePage(
        id: UUID(),
        title: "Commands",
        kind: .root
    )

    init(id: UUID = UUID(), title: String, kind: Kind) {
        self.id = id
        self.title = title
        self.kind = kind
    }

    init(payload: CommandViewPayload) {
        switch payload {
        case .list(let list):
            self = PalettePage(title: list.title, kind: .list(list))
        case .grid(let grid):
            self = PalettePage(title: grid.title, kind: .grid(grid))
        case .chat(let chat):
            self = PalettePage(title: chat.title, kind: .chat(chat))
        }
    }
}
