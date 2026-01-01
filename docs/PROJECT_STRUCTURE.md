# Project Structure

## Active Files

### Source Code (`src/`)
- **LidSleepApp.swift** - Main Swift application with menu bar interface
- **Info.plist** - App bundle configuration and metadata

### Build Scripts (`scripts/`)
- **build-native-app.sh** - Universal binary build script (arm64 + x86_64)

### Assets (`assets/`)
- **lid-sleep.icns** - Application icon
- **dmg-background.png** - DMG installer background

### Documentation (`docs/`)
- **QUICKSTART.md** - Quick start guide for users

### Root Files
- **README.md** - Main project documentation
- **LICENSE** - MIT License
- **.gitignore** - Git ignore rules

## Generated Files (gitignored)

### Build Directory (`build/`)
- **LidSleep.app** - Compiled application bundle
- **LidSleep-2.0.0.dmg** - Distributable DMG installer

## Archived Files (`.archive/`)

Legacy v1.0.0 shell script implementation (kept for reference):
- **build-dmg-app.sh** - Old build script
- **lid_sleep.sh** - Original shell script
- **com.user.lidsleep.plist** - LaunchAgent plist
- **Install/install.command** - Old installer
- **Uninstall/uninstall.command** - Old uninstaller

## Quick Commands

```bash
# Build the app
./scripts/build-native-app.sh

# Run the app
open build/LidSleep.app

# Clean build
rm -rf build

# Install to Applications
cp -R build/LidSleep.app /Applications/
```

## File Count Summary
- Active source files: 2
- Build scripts: 1
- Assets: 2
- Documentation: 3
- Total active: 8 files
- Archived: 5 legacy files
