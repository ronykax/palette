import SwiftUI

struct RootCommandView: View {
    let commands: [Command]
    let selectedCommandID: String?
    let onSelect: (Command) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(commands) { command in
                    Button {
                        onSelect(command)
                    } label: {
                        CommandRowView(
                            title: command.title,
                            iconSystemName: command.iconSystemName,
                            isSelected: selectedCommandID == command.id
                        )
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(command.title)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.all, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
