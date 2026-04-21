import SwiftUI

struct CommandChatView: View {
    let payload: ChatPayload
    let onPush: (CommandViewPayload) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(payload.messages) { message in
                    Group {
                        if let destination = message.destination {
                            Button {
                                onPush(destination)
                            } label: {
                                row(for: message)
                            }
                            .buttonStyle(.plain)
                        } else {
                            row(for: message)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.all, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func symbolName(for role: ChatMessagePayload.Role) -> String {
        switch role {
        case .assistant:
            "sparkle"
        case .system:
            "gearshape"
        case .user:
            "person"
        }
    }

    private func row(for message: ChatMessagePayload) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbolName(for: message.role))
                .font(.system(size: 14))
                .frame(width: 16)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

            Text(message.content)
                .font(.caption)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
