import SwiftUI

@main
struct CaffeineApp: App {
    @StateObject private var manager = CaffeineManager()

    var body: some Scene {
        MenuBarExtra {
            PopoverView(manager: manager)
        } label: {
            Image(systemName: manager.isEnabled ? "cup.and.saucer.fill" : "cup.and.saucer")
        }
        .menuBarExtraStyle(.window)
    }
}
