import SwiftUI
import ApplicationServices

class PermissionsManager: ObservableObject {
    @Published var isTrusted: Bool = false
    
    init() {
        checkPermissions()
    }
    
    func checkPermissions() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        self.isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
}
