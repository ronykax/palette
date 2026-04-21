import SwiftUI

struct CommandRowView: View {
    let name: String
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkle")
                .font(.system(size: 16))
                .frame(width: 16)

            Text(name)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
        .background(isHovering ? Color.secondary : .clear)
        .contentShape(Rectangle())
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onHover { hovering in
            isHovering = hovering
        }
    }
}
