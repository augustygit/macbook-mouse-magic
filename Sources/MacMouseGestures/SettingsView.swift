import SwiftUI

struct SettingsView: View {
    @ObservedObject var inputMonitor: InputMonitor
    @ObservedObject var permissionsManager: PermissionsManager
    @ObservedObject var launchManager: LaunchManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // ... (Header) ...
            HStack {
                Text("MacMouseGestures")
                    .font(.headline)
                Spacer()
                if inputMonitor.isMonitoring {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                } else {
                    Button {
                        // Access via wrappedValue to satisfy compiler
                        _inputMonitor.wrappedValue.startMonitoring()
                    } label: {
                        Image(systemName: "mouse.fill")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
            
            Divider()
            
            // Permissions Warning
            if !permissionsManager.isTrusted {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.yellow)
                    Text("Permissions Needed")
                        .font(.caption)
                        .bold()
                    Spacer()
                    Button("Open Settings") {
                        permissionsManager.checkPermissions()
                    }
                    .controlSize(.small)
                }
                .padding(.vertical, 4)
                Divider()
            }
            
            // Reverse Scroll Toggle
            Toggle("Reverse Mouse Scroll", isOn: $inputMonitor.isReverseScrollEnabled)
                .toggleStyle(.checkbox)
                .font(.body)
                .padding(.horizontal, 4)
            
            // Launch at Login Toggle
            Toggle("Launch at Login", isOn: Binding<Bool>(
                get: { launchManager.isLaunchAtLoginEnabled },
                set: { launchManager.toggleLaunchAtLogin(enabled: $0) }
            ))
            .toggleStyle(.checkbox)
            .font(.body)
            .padding(.horizontal, 4)
            
            Divider()
            
            // Button Configuration Grid
            if inputMonitor.detectedButtons.count <= 1 {
                 Text("Press buttons on your mouse to configure them.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
            }

            ScrollView {
                Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 8) {
                    ForEach(sortedButtons, id: \.self) { buttonNumber in
                        // Button Name Row (Spans 2 columns)
                        GridRow {
                            Text(buttonDisplayName(for: buttonNumber))
                                .font(.headline)
                                .gridCellColumns(2)
                        }
                        
                        // Single Click Row
                        GridRow {
                            let singleBinding = Binding<MouseAction>(
                                get: { self.inputMonitor.buttonMappings[buttonNumber] ?? .none },
                                set: { self.inputMonitor.buttonMappings[buttonNumber] = $0 }
                            )
                            
                            Menu {
                                Picker("Action", selection: singleBinding) {
                                    ForEach(MouseAction.allCases) { action in
                                        Text(action.rawValue).tag(action)
                                    }
                                }
                                .labelsHidden()
                            } label: {
                                HStack {
                                    Text("1x")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .frame(width: 25, alignment: .leading)
                                    
                                    Text(singleBinding.wrappedValue.rawValue)
                                        .truncationMode(.tail)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                .contentShape(Rectangle()) // Make entire area clickable
                            }
                            .menuStyle(.borderlessButton)
                            .gridCellColumns(2) // Span across to look unified
                        }
                        
                        // Double Click Row
                        GridRow {
                            let doubleBinding = Binding<MouseAction>(
                                get: { self.inputMonitor.doubleClickMappings[buttonNumber] ?? .none },
                                set: { self.inputMonitor.doubleClickMappings[buttonNumber] = $0 }
                            )
                            
                            Menu {
                                Picker("Action", selection: doubleBinding) {
                                    ForEach(MouseAction.allCases) { action in
                                        Text(action.rawValue).tag(action)
                                    }
                                }
                                .labelsHidden()
                            } label: {
                                HStack {
                                    Text("2x")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .frame(width: 25, alignment: .leading)
                                    
                                    Text(doubleBinding.wrappedValue.rawValue)
                                        .truncationMode(.tail)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                .contentShape(Rectangle())
                            }
                            .menuStyle(.borderlessButton)
                            .gridCellColumns(2)
                        }
                        
                        Divider()
                            .gridCellColumns(2)
                    }
                }
                .padding(.horizontal, 4)
            }
            // Constrain height to avoid huge window
            .frame(maxHeight: 500)
            
            Divider()
            
            HStack {
                Text("v1.0")
                    .font(.caption2)
                    .foregroundColor(.gray)
                Spacer()
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q")
                .controlSize(.small)
            }
        }
        .padding(12)
        .frame(width: 320)
    }
    
    // Custom Sorting Logic as requested:
    // 1. Button 2 (Middle)
    // 2. Button 3 (Third Slot - actually Btn 3) ... Wait, user said "Show Desktop as 3rd"
    // Let's interpret user request: "Show Desktop button as in third and dpi button as 4th".
    // 1 -> Middle (2)
    // 2 -> Button 3 (if exists?) or just skipping to Show Desktop?
    // Let's stick to a logical Priority list:
    // Priority 1: Button 2
    // Priority 2: Button 3
    // Priority 3: Button 8 (Show Desktop)
    // Priority 4: Button 7 (DPI)
    // Priority 5+: Others sorted numerically
    var sortedButtons: [Int] {
        let buttons = Array(inputMonitor.detectedButtons)
        return buttons.sorted { (a, b) -> Bool in
            let priority: [Int: Int] = [
                2: 0,
                3: 1,
                8: 2, // Show Desktop
                7: 3  // DPI
            ]
            
            let pA = priority[a] ?? 100 + a
            let pB = priority[b] ?? 100 + b
            return pA < pB
        }
    }
    
    func buttonDisplayName(for number: Int) -> String {
        switch number {
        case 2: return "Middle Click"
        case 8: return "Show Desktop Btn"
        case 7: return "DPI Button"
        default: return "Button \(number)"
        }
    }
}
