import Foundation
import ServiceManagement
import SwiftUI

class LaunchManager: ObservableObject {
    @Published var isLaunchAtLoginEnabled: Bool = false
    
    init() {
        checkStatus()
    }
    
    func checkStatus() {
        if #available(macOS 13.0, *) {
            let service = SMAppService.mainApp
            isLaunchAtLoginEnabled = (service.status == .enabled)
        } else {
            // Fallback or just disable for older macOS (Project target is 13.0)
            isLaunchAtLoginEnabled = false
        }
    }
    
    func toggleLaunchAtLogin(enabled: Bool) {
        if #available(macOS 13.0, *) {
            let service = SMAppService.mainApp
            do {
                if enabled {
                    if service.status != .enabled {
                        try service.register()
                    }
                } else {
                    if service.status == .enabled {
                        try service.unregister()
                    }
                }
                isLaunchAtLoginEnabled = enabled
                print("Launch at login set to: \(enabled)")
            } catch {
                print("Failed to toggle launch at login: \(error)")
                // Revert UI if failed
                checkStatus()
            }
        }
    }
}
