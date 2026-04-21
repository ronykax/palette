import SwiftUI

struct CommandPayloadRenderer: View {
    let envelope: CommandResultEnvelope
    let onPush: (CommandViewPayload) -> Void

    var body: some View {
        VStack(spacing: 0) {
            switch envelope.payload {
            case .list(let payload):
                CommandListView(payload: payload, onPush: onPush)
            case .grid(let payload):
                CommandGridView(payload: payload, onPush: onPush)
            case .chat(let payload):
                CommandChatView(payload: payload, onPush: onPush)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
