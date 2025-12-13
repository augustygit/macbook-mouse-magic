import Foundation
import CoreGraphics
import Cocoa

class InputMonitor: ObservableObject {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    
    @Published var isMonitoring = false
    @Published var monitorStatus = "Not started"
    
    @Published var isReverseScrollEnabled = false
    
    // Auto-detected buttons (START with Button 2 present by default)
    @Published var detectedButtons: Set<Int> = [2]
    
    // Map button number to action
    @Published var buttonMappings: [Int: MouseAction] = [
        2: .missionControl, // Middle Click / Wheel
        3: .none,
        4: .swipeLeft,      // Side button
        5: .swipeRight,     // Side button
        6: .none,
        7: .none,           // DPI Button
        8: .none  // Virtual Button for "Show Desktop" key
    ]
    
    // Double click mappings (defaults to .none)
    @Published var doubleClickMappings: [Int: MouseAction] = [:]
    
    // Timers for double click detection
    private var clickTimers: [Int: DispatchWorkItem] = [:]
    
    // Keyboard Tap for distinguishing Mouse Buttons that send keys
    private var keyboardEventTap: CFMachPort?
    private var keyboardRunLoopSource: CFRunLoopSource?
    
    init() {
        startMonitoring()
    }
    
    func startMonitoring() {
        // Reset if existing
        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            if let source = runLoopSource {
                CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
            }
            self.eventTap = nil
            self.runLoopSource = nil
        }
        
        if let keyTap = keyboardEventTap {
            CGEvent.tapEnable(tap: keyTap, enable: false)
            if let source = keyboardRunLoopSource {
                CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
            }
            self.keyboardEventTap = nil
            self.keyboardRunLoopSource = nil
        }

        // 1. Mouse Monitor
        // Add scrollWheel to mask
        let eventMask = (1 << CGEventType.otherMouseDown.rawValue) | (1 << CGEventType.otherMouseUp.rawValue) | (1 << CGEventType.scrollWheel.rawValue)
        
        if let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: eventTapCallback,
            userInfo: UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        ) {
            self.eventTap = eventTap
            self.runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
            CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
            CGEvent.tapEnable(tap: eventTap, enable: true)
        } else {
             print("Failed to create mouse tap")
             self.monitorStatus = "Failed to create mouse tap."
        }
        
        // 2. Keyboard Monitor (Restored for signature detection)
        let keyMask = (1 << CGEventType.keyDown.rawValue)
        if let keyTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(keyMask),
            callback: keyboardTapCallback,
            userInfo: UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        ) {
            self.keyboardEventTap = keyTap
            self.keyboardRunLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, keyTap, 0)
            CFRunLoopAddSource(CFRunLoopGetCurrent(), keyboardRunLoopSource, .commonModes)
            CGEvent.tapEnable(tap: keyTap, enable: true)
            print("Keyboard tap started")
        } else {
            print("Failed to create keyboard tap")
        }
        
        self.isMonitoring = true
        self.monitorStatus = "Active"
        print("Event tap started")
    }
    
    func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .scrollWheel && isReverseScrollEnabled {
            let isContinuous = event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0
            if !isContinuous {
                let deltaY = event.getIntegerValueField(.scrollWheelEventDeltaAxis1)
                let ptDeltaY = event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1)
                let fixedPtDeltaY = event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1)
                
                event.setIntegerValueField(.scrollWheelEventDeltaAxis1, value: -deltaY)
                event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: -ptDeltaY)
                event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: -fixedPtDeltaY)

                let deltaX = event.getIntegerValueField(.scrollWheelEventDeltaAxis2)
                let ptDeltaX = event.getIntegerValueField(.scrollWheelEventPointDeltaAxis2)
                let fixedPtDeltaX = event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2)
                
                event.setIntegerValueField(.scrollWheelEventDeltaAxis2, value: -deltaX)
                event.setIntegerValueField(.scrollWheelEventPointDeltaAxis2, value: -ptDeltaX)
                event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2, value: -fixedPtDeltaX)
                
                print("Debug: Reversed Scroll")
            }
            return Unmanaged.passUnretained(event)
        }
        
        if type == .otherMouseDown {
            let buttonNumber = Int(event.getIntegerValueField(.mouseEventButtonNumber))
            print("Debug: Mouse Down - Button Number: \(buttonNumber)")
            
            // Auto-detect: Add to set
            if !detectedButtons.contains(buttonNumber) {
                DispatchQueue.main.async {
                    self.detectedButtons.insert(buttonNumber)
                }
            }
            
            // --- Double Click Logic ---
            if let timer = clickTimers[buttonNumber] {
                timer.cancel()
                clickTimers.removeValue(forKey: buttonNumber)
                print("Debug: Double Click Detected for Button \(buttonNumber)")
                
                if let doubleAction = doubleClickMappings[buttonNumber], doubleAction != .none {
                    print("Performing Double Click Action: \(doubleAction)")
                    ActionPerformer.perform(action: doubleAction)
                }
                return nil
            }
            
            let hasDoubleAction = (doubleClickMappings[buttonNumber] ?? .none) != .none
            
            if hasDoubleAction {
                let workItem = DispatchWorkItem { [weak self] in
                    guard let self = self else { return }
                    self.clickTimers.removeValue(forKey: buttonNumber)
                    if let action = self.buttonMappings[buttonNumber], action != .none {
                         print("Performing Delayed Single Click Action: \(action)")
                         ActionPerformer.perform(action: action)
                    }
                }
                clickTimers[buttonNumber] = workItem
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: workItem)
                return nil
            } else {
                if let action = buttonMappings[buttonNumber], action != .none {
                    print("Intercepted Button \(buttonNumber), performing \(action)")
                    ActionPerformer.perform(action: action)
                    return nil
                }
            }
        }
        return Unmanaged.passUnretained(event)
    }
    
    func handleKeyboardEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .keyDown {
            let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
            let flags = event.flags
            
            // Check for 'D' key (Key Code 2)
            if keyCode == 2 {
                print("DEBUG: 'D' Key Pressed. Flags: \(flags.rawValue)")
                
                if flags.contains(.maskCommand) {
                    print("DEBUG: Command+D detected -> Treating as Show Desktop Button")
                    
                    if !detectedButtons.contains(8) {
                        DispatchQueue.main.async {
                            self.detectedButtons.insert(8)
                        }
                    }
                    
                    if let action = buttonMappings[8], action != .none {
                         print("Intercepted Command+D, performing \(action)")
                         ActionPerformer.perform(action: action)
                         return nil 
                    }
                } else {
                    print("DEBUG: Naked 'D' detected -> Ignoring (Allowing typing)")
                }
            }
        }
        return Unmanaged.passUnretained(event)
    }
}

// C-function callback for CGEvents
func eventTapCallback(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent, refcon: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
    let monitor = Unmanaged<InputMonitor>.fromOpaque(refcon).takeUnretainedValue()
    return monitor.handleEvent(proxy: proxy, type: type, event: event)
}

func keyboardTapCallback(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent, refcon: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
    let monitor = Unmanaged<InputMonitor>.fromOpaque(refcon).takeUnretainedValue()
    return monitor.handleKeyboardEvent(proxy: proxy, type: type, event: event)
}

enum MouseAction: String, CaseIterable, Identifiable {
    case none = "None"
    case missionControl = "Mission Control"
    case swipeLeft = "Swipe Left (Previous Space)"
    case swipeRight = "Swipe Right (Next Space)"
    case applicationWindows = "Application Windows"
    case showDesktop = "Show Desktop"
    
    var id: String { self.rawValue }
}
