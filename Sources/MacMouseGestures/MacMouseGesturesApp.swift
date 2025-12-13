import SwiftUI

@main
struct MacMouseGesturesApp: App {
    @StateObject var inputMonitor = InputMonitor()
    @StateObject var permissionsManager = PermissionsManager()
    @StateObject var launchManager = LaunchManager()
    
    init() {
        // Ensure the app runs as an accessory (doesn't show in Dock, but shows in Menu Bar)
        NSApplication.shared.setActivationPolicy(.accessory)
    }
    
    var body: some Scene {
        MenuBarExtra("Mouse Gestures", systemImage: "magicmouse") {
            SettingsView(inputMonitor: inputMonitor, permissionsManager: permissionsManager, launchManager: launchManager)
        }
        .menuBarExtraStyle(.window)
    }
}
