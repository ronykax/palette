import SwiftUI

struct CommandGridView: View {
    let payload: GridPayload
    let onPush: (CommandViewPayload) -> Void
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(payload.items) { item in
                    Group {
                        if let destination = item.destination {
                            Button {
                                onPush(destination)
                            } label: {
                                cell(for: item)
                            }
                            .buttonStyle(.plain)
                        } else {
                            cell(for: item)
                        }
                    }
                    .accessibilityLabel(item.accessibilityLabel)
                }
            }
            .padding(8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func cell(for item: GridItemPayload) -> some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(Color.secondary.opacity(0.15))
            .frame(height: 44)
            .overlay {
                Image(systemName: item.iconSystemName)
                    .font(.system(size: 17))
                    .accessibilityHidden(true)
            }
    }
}
