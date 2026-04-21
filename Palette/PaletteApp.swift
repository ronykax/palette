import SwiftUI

@main
struct PaletteApp: App {
    var body: some Scene {
        MenuBarExtra("Palette", systemImage: "globe") {
            ContentView()
                .frame(width: 380, height: 320)
        }
        .menuBarExtraStyle(.window)

        Settings {
            Text("Palette Settings")
                .padding()
        }
    }
}
