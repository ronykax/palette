import SwiftUI

@main
struct PaletteApp: App {
    var body: some Scene {
        MenuBarExtra("Palette", systemImage: "globe") {
            ContentView()
                .frame(width: 350, height: 250)
        }
        .menuBarExtraStyle(.window)

        Settings {
            Text("Palette Settings")
                .padding()
        }
    }
}
