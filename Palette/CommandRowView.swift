import SwiftUI

struct CommandRowView: View {
    let title: String
    let iconSystemName: String
    let isSelected: Bool
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconSystemName)
                .font(.system(size: 16))
                .frame(width: 16)
                .accessibilityHidden(true)

            Text(title)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
        .background((isHovering || isSelected) ? Color.secondary.opacity(0.35) : .clear)
        .contentShape(Rectangle())
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onHover { hovering in
            isHovering = hovering
        }
    }
}
