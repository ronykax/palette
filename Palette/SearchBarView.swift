import SwiftUI

struct SearchBarView: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .font(.system(size: 16))
                .frame(width: 16)

            TextField("Search for commands", text: $text)
                .textFieldStyle(.plain)
        }
        .padding()
    }
}
