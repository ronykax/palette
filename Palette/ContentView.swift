import SwiftUI

struct ContentView: View {
    @State private var searchText = ""

    var body: some View {
        VStack(spacing: 8) {
            TextField("Search for commands", text: $searchText)
                .textFieldStyle(.plain)
                .padding(.all, 16)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 6) {
                    ForEach(0..<50, id: \.self) { _ in
                        Text("Hello, World")
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .padding(.all, 0)
    }
}

//#Preview {
//    ContentView()
//}
