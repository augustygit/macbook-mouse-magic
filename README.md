# MacBook Mouse Magic (MacMouseGestures) 🖱️✨

Unlock the full power of your 3rd-party mouse on macOS.

MacBook Mouse Magic is a lightweight, open-source Menu Bar app that lets you map typical mouse buttons (Middle, Side, DPI, etc.) to native macOS gestures like **Mission Control**, **Space Switching (Swipes)**, and **Show Desktop**. It also solves the annoyance of mixed scrolling directions by offering a **Mouse-Only Reverse Scroll** feature.

## Features

- **Universal Button Mapping**: Supports standard 3-button mice, 5-button gaming mice, and those with "Show Desktop" keys (e.g., Logitech, generic brands).
- **Auto-Detection**: Buttons appear in the menu only when you press them, keeping the UI clean.
- **Smart Sorting**: Automatically organizes buttons logically (Middle -> Desktop -> DPI -> Side).
- **Reverse Mouse Scrolling**: Inverts scroll direction for your mouse wheel *without* reversing your Trackpad behavior.
- **Native Reliability**: Uses AppleScript and Accessibility APIs for reliable gesture triggering.
- **Lightweight**: fast, native Swift executable.

## Installation

### Prerequisites
- macOS 13.0 (Ventura) or later.
- Xcode or Swift installed (for building).

### Build from Source
1. Clone the repository:
   ```bash
   git clone https://github.com/augustygit/macbook-mouse-magic.git
   cd macbook-mouse-magic
   ```
2. Build and run:
   ```bash
   swift run
   ```
   
## Usage

1. **Launch**: Run the app. A **Magic Mouse icon** will appear in your Menu Bar.
2. **Permissions**: The first time you run it, you must grant **Accessibility Permissions** when prompted. 
   - *Note: If Swipes don't work initially, approve "System Events" or "Terminal" in System Settings -> Privacy & Security -> Accessibility.*
3. **Configuration**:
    - **Reverse Scroll**: Toggle this if you prefer "Natural" scrolling on your mouse.
    - **Detect Buttons**: Press your mouse buttons (Middle click, Side buttons, DPI button, etc.) to make them appear in the menu.
    - **Map Actions**: Assign "Mission Control", "Swipe Left/Right", or "Show Desktop" to any button.

## License

This project is open source. Feel free to modify and distribute.

---
*Built with Swift & SwiftUI for macOS.*
