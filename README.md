# LidSleep - Native macOS App

A native macOS utility that automatically puts your Mac to sleep when you close the lid while connected to an external display.

## Features

- ✨ **Native Apple Silicon & Intel Support** - Universal binary runs natively on both architectures (no Rosetta required)
- 🎨 **Menu Bar Interface** - Clean, simple menu bar app with moon icon
- 🔄 **Real-time Status** - See current lid state (Open/Closed) in the menu
- 🚀 **Launch at Login** - Automatically start when you log in (toggle in menu)
- ⚙️ **Enable/Disable** - Easily turn the service on or off without quitting
- 📊 **System Integration** - Works seamlessly with macOS power management

## Installation

### Option 1: DMG Installer (Recommended)
1. Download `LidSleep-2.0.0.dmg` from the releases
2. Open the DMG file
3. Drag `LidSleep.app` to your Applications folder
4. Launch LidSleep from Applications
5. The app will appear in your menu bar with a moon icon 🌙

### Option 2: Build from Source
```bash
./scripts/build-native-app.sh
```

The built app will be in `build/LidSleep.app` and a DMG will be created at `build/LidSleep-2.0.0.dmg`.

## Project Structure

```
lid-sleep/
├── src/                      # Source code
│   ├── LidSleepApp.swift    # Main application code
│   └── Info.plist           # App bundle configuration
├── scripts/                  # Build scripts
│   └── build-native-app.sh  # Universal binary builder
├── assets/                   # Resources
│   ├── lid-sleep.icns       # App icon
│   └── dmg-background.png   # DMG background
├── docs/                     # Documentation
│   └── QUICKSTART.md        # Quick start guide
├── build/                    # Build outputs (gitignored)
├── .archive/                 # Legacy scripts (v1.0.0)
├── README.md
├── LICENSE
└── .gitignore
```

## Usage

1. **Launch the App** - Double-click LidSleep.app or launch from Applications
2. **Menu Bar Icon** - Look for the moon icon (🌙) in your menu bar
3. **Configure Launch at Login** - Click the menu bar icon → "Launch at Login" to enable/disable
4. **Enable/Disable** - Click "Enabled" in the menu to toggle the service
5. **Monitor Status** - The menu shows the current lid state (Lid Open/Lid Closed)

### Menu Options

- **LidSleep Active** - Status indicator
- **✓ Enabled / Disabled** - Toggle the lid monitoring (⌘E)
- **Launch at Login** - Enable/disable auto-start (⌘L)
- **Status** - Shows current lid state
- **Quit** - Exit the application (⌘Q)

## How It Works

LidSleep monitors your Mac's clamshell state every 2 seconds:
- When the lid is **open** → Normal monitoring continues
- When the lid is **closed** → Mac immediately goes to sleep

The app uses macOS's native `ioreg` command to check the `AppleClamshellState` and `pmset sleepnow` to put the Mac to sleep.

## Requirements

- macOS 12.0 (Monterey) or later
- Works on both Apple Silicon (M1/M2/M3) and Intel Macs

## Technical Details

- **Language**: Swift
- **Frameworks**: Cocoa, ServiceManagement
- **Architecture**: Universal Binary (arm64 + x86_64)
- **UI**: Native macOS Menu Bar App
- **Background**: Runs as a menu bar utility with minimal resource usage

## Building

Prerequisites:
- Xcode Command Line Tools
- Swift compiler (comes with Xcode Command Line Tools)

Build command:
```bash
chmod +x scripts/build-native-app.sh
./scripts/build-native-app.sh
```

The build script:
1. Compiles the Swift source for both arm64 and x86_64
2. Creates a universal binary using `lipo`
3. Packages everything into an app bundle
4. Creates a distributable DMG installer

## Logs

The app logs its activity to `/tmp/lid_sleep.log`. You can view the log with:
```bash
tail -f /tmp/lid_sleep.log
```

## Uninstalling

1. Quit LidSleep from the menu bar (⌘Q)
2. Remove from Applications: `rm -rf /Applications/LidSleep.app`
3. Remove launch agent (if enabled): `rm ~/Library/LaunchAgents/com.user.lidsleep.plist`
4. Remove log file: `rm /tmp/lid_sleep.log`

## Troubleshooting

**App won't open:**
- Remove quarantine attribute: `xattr -cr /Applications/LidSleep.app`

**Not putting Mac to sleep:**
- Check if the app is enabled (should show "✓ Enabled" in menu)
- Check the log file at `/tmp/lid_sleep.log`

**Rosetta prompt appearing:**
- This should not happen with version 2.0.0+. The app is now a universal binary.
- Verify architecture: `lipo -info /Applications/LidSleep.app/Contents/MacOS/LidSleep`
- Should show: `Architectures in the fat file: ... are: x86_64 arm64`

## Version History

### 2.0.0 (Current)
- Native Swift implementation with menu bar UI
- Universal binary (Apple Silicon + Intel)
- Built-in launch at login support
- Real-time status display
- Enable/disable toggle
- No Rosetta required!

### 1.0.0 (Legacy)
- Shell script based
- Required Rosetta on Apple Silicon
- No GUI

## License

Open source - feel free to modify and distribute.

## Author

Built with ❤️ for Mac users who want their laptops to sleep when closing the lid with external displays.
