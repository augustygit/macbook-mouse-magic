import SwiftUI

@main
struct MacMouseGesturesApp: App {
    @StateObject private var inputMonitor = InputMonitor()
    @StateObject private var permissionsManager = PermissionsManager()
    
    init() {
        // Ensure the app runs as an accessory (doesn't show in Dock, but shows in Menu Bar)
        NSApplication.shared.setActivationPolicy(.accessory)
    }
    
    var body: some Scene {
        MenuBarExtra("Mouse Gestures", systemImage: "magicmouse") {
            SettingsView(inputMonitor: inputMonitor, permissionsManager: permissionsManager)
        }
        .menuBarExtraStyle(.menu)
    }
}
