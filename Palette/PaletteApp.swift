import SwiftUI

@main
struct PaletteApp: App {
    var body: some Scene {
        MenuBarExtra("Palette", systemImage: "globe") {
            ContentView()
                .frame(width: 376, height: 276)
        }
        .menuBarExtraStyle(.window)

        Settings {
            Text("Palette Settings")
                .padding()
        }
    }
}
