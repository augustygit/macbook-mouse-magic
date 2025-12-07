import Foundation
import CoreGraphics

struct ActionPerformer {
    static func perform(action: MouseAction) {
        switch action {
        case .none:
            break
        case .missionControl:
            // "open -a 'Mission Control'" is very reliable
            triggerMissionControlApp()
        case .swipeLeft:
            // Control + Left Arrow (123)
            runAppleScript(keyCode: 123)
        case .swipeRight:
            // Control + Right Arrow (124)
            runAppleScript(keyCode: 124)
        case .applicationWindows:
            // Control + Down Arrow (125)
            runAppleScript(keyCode: 125)
        case .showDesktop:
            // F11 (103) - Note: standard F11 might vary. trying Cmd+F3 logic or just F11.
            // Let's stick to key code 103 (F11) via AppleScript
             runAppleScript(keyCode: 103, usingControl: false)
        }
    }
    
    static func triggerMissionControlApp() {
        let process = Process()
        process.launchPath = "/usr/bin/open"
        process.arguments = ["-a", "Mission Control"]
        try? process.run()
    }
    
    static func runAppleScript(keyCode: Int, usingControl: Bool = true) {
        let process = Process()
        process.launchPath = "/usr/bin/osascript"
        
        // Construct standard script: tell application "System Events" to key code <code > using control down
        var script = "tell application \"System Events\" to key code \(keyCode)"
        if usingControl {
            script += " using control down"
        }
        
        process.arguments = ["-e", script]
        try? process.run()
        print("Executed AppleScript: \(script)")
    }
}
