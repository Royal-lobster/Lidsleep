# Quick Start Guide

## 🚀 Getting Started

1. **Install the App**
   - Open `LidSleep-2.0.0.dmg`
   - Drag LidSleep to Applications
   - Launch LidSleep

2. **First Launch**
   - You'll see a moon icon (🌙) in your menu bar
   - Click it to access the menu

3. **Enable Launch at Login**
   - Click the moon icon
   - Select "Launch at Login" (⌘L)
   - The checkmark indicates it's enabled

4. **That's It!**
   - LidSleep is now monitoring your lid
   - Close the lid → Mac sleeps immediately
   - Open the lid → Mac wakes normally

## 📱 Menu Bar Interface

```
┌─────────────────────────────┐
│  LidSleep Active            │  ← Status header
├─────────────────────────────┤
│  ✓ Enabled            (⌘E)  │  ← Toggle on/off
├─────────────────────────────┤
│  ☑ Launch at Login   (⌘L)   │  ← Auto-start
├─────────────────────────────┤
│  Status: Lid Open           │  ← Current state
├─────────────────────────────┤
│  Quit                 (⌘Q)  │  ← Exit app
└─────────────────────────────┘
```

## ✨ What's New in 2.0?

- ✅ **No More Rosetta!** - Native Apple Silicon support
- ✅ **Menu Bar UI** - Easy access and control
- ✅ **Live Status** - See if lid is open or closed
- ✅ **Built-in Login Item** - No manual setup needed
- ✅ **Universal Binary** - Works on M1/M2/M3 and Intel

## 🎯 Pro Tips

- **Temporarily Disable**: Click menu bar → "Enabled" to toggle off
- **Check Status**: Menu shows "Lid Open" or "Lid Closed" in real-time
- **View Logs**: `tail -f /tmp/lid_sleep.log` to see activity
- **Keyboard Shortcuts**: 
  - ⌘E to toggle enabled/disabled
  - ⌘L to toggle launch at login
  - ⌘Q to quit

## 🔧 Troubleshooting

**Q: App won't open?**
```bash
xattr -cr /Applications/LidSleep.app
```

**Q: Not working?**
- Check menu bar icon shows "✓ Enabled"
- Look for moon icon in menu bar
- Check logs: `cat /tmp/lid_sleep.log`

**Q: Want to uninstall?**
```bash
# 1. Quit the app (⌘Q from menu)
# 2. Remove app
rm -rf /Applications/LidSleep.app
# 3. Remove launch agent
rm ~/Library/LaunchAgents/com.user.lidsleep.plist
```

## 🎉 Enjoy!

Your Mac will now sleep properly when you close the lid, even with external displays connected!
