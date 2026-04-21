import SwiftUI

struct CommandListView: View {
    let payload: ListPayload
    let onPush: (CommandViewPayload) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(payload.items) { item in
                    Group {
                        if let destination = item.destination {
                            Button {
                                onPush(destination)
                            } label: {
                                row(for: item)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(item.title)
                        } else {
                            row(for: item)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.all, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(for item: ListItemPayload) -> some View {
        CommandRowView(
            title: item.title,
            iconSystemName: item.iconSystemName,
            isSelected: false
        )
    }
}
