import SwiftUI

struct ContentView: View {
    @State private var searchText = ""

    var body: some View {
        VStack(spacing: 0) {
            SearchBarView(text: $searchText)
            
            Divider()
                .padding(.horizontal, 16)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(builtInCommands.enumerated()), id: \.offset) { _, command in
                        Button(action: command.action) {
                            CommandRowView(name: command.name)
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.all, 8)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

//#Preview {
//    ContentView()
//}
