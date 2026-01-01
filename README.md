<div align="center">

# 🌙 LidSleep

**A native macOS utility that automatically puts your Mac to sleep when you close the lid while connected to an external display.**

Universal binary for Apple Silicon & Intel • Menu bar app • Minimal & lightweight

</div>

---

## ✨ Features

- **Native Apple Silicon & Intel Support** - Universal binary runs natively on both architectures
- **Menu Bar Interface** - Clean, simple menu bar app with moon icon
- **Real-time Status** - See current lid state in the menu
- **Launch at Login** - Automatically start when you log in
- **Enable/Disable Toggle** - Turn the service on or off without quitting

## 📦 Installation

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

## 🚀 Usage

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
Launch LidSleep from Applications
2. Look for the moon icon (🌙) in your menu bar
3. Toggle "Launch at Login" to start automatically
4. Use "Enabled" to turn the service on/off

## ⚙️ Building

Prerequisites:
- Xcode Command Line Tools
- Swift compiler (comes with Xcode Command Line Tools)

Build command:
```bash
chmod +x scripts/build-native-app.sh
./scripts/build-native-app.sh
```
The app monitors your Mac's clamshell state every 2 seconds. When the lid closes, it immediately puts your Mac to sleep using native macOS commands.

**Requirements:** macOS 12.0+ • Apple Silicon or Intel

## 🔧 Remove log file: `rm /tmp/lid_sleep.log`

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
```bash
./scripts/build-native-app.sh
```

Requires Xcode Command Line Tools. The script compiles a universal binary for both architectures and creates a DMG installer.

## 🗑️```bash
rm -rf /Applications/LidSleep.app
rm ~/Library/LaunchAgents/com.user.lidsleep.plist  # if launch at login was enabled
```

## 🐛 Troubleshooting

**App won't open?** Run: `xattr -cr /Applications/LidSleep.app`

**Not sleeping?** Check if enabled in menu • View logs: `tail -f /tmp/lid_sleep.log`

---

<div align="center">

**Built with ❤️ for Mac users who want their laptops to sleep properly**

</div>