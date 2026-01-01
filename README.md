<div align="center">

# 🌙 LidSleep

**A native macOS utility that automatically puts your Mac to sleep when you close the lid while connected to an external display.**

Universal binary for Apple Silicon & Intel • Menu bar app • Minimal & lightweight

</div>

---

## ✨ Features

- **Native Support** - Works perfectly on M1/M2/M3 Macs and Intel Macs.
- **Menu Bar App** - Lives quietly in your menu bar (look for the moon 🌙).
- **Simple Control** - Turn it on/off with two clicks.
- **Launch at Login** - Set it and forget it.

---

## 📥 Download & Install

### 1. Download the App
Go to the **Releases** page on the right and download the latest `LidSleep.dmg` file.

### 2. Install
1. Open the downloaded `.dmg` file.
2. Drag the **LidSleep** app into the **Applications** folder.

### 3. ⚠️ First Launch (Important!)
Because this is a free, open-source app and not on the App Store, macOS will show a security warning when you first open it. **This is normal.**

**How to open the app:**

1. Double-click **LidSleep** in your Applications folder.
2. You will see a warning: *"LidSleep can't be opened because it is from an unidentified developer."* Click **OK**.
3. Open **System Settings** (or System Preferences).
4. Go to **Privacy & Security**.
5. Scroll down to the **Security** section.
6. You will see a message: *"LidSleep was blocked from use..."*
7. Click the **Open Anyway** button.
8. Click **Open** in the final confirmation dialog.

> **Note:** You only have to do this once! After that, the app will open normally.

---

## 🚀 Quick Start

1. **Launch the App**: Open LidSleep from your Applications folder.
2. **Check the Menu Bar**: You'll see a small moon icon (🌙) appear in the top right of your screen.
3. **That's it!** The app is now running.

**Optional Settings:**
Click the moon icon 🌙 to see options:
- **Launch at Login**: Click this if you want LidSleep to start automatically when you restart your Mac.
- **Enabled**: Click this to temporarily turn off the sleep feature without quitting the app.

---

## ❓ How It Works

Normally, if you have an external monitor connected and you close your MacBook's lid, macOS keeps the computer awake (Clamshell Mode).

**LidSleep changes this:**
- It checks every few seconds to see if your lid is closed.
- If the lid is closed, it forces the Mac to sleep immediately, even with a monitor connected.

---

## 🗑️ Uninstalling

If you want to remove the app:

1. Click the moon icon 🌙 and uncheck **Launch at Login** (if it's checked).
2. Click **Quit**.
3. Drag **LidSleep** from your Applications folder to the Trash.

---

## 🛠️ For Developers & Advanced Users

<details>
<summary><strong>Build from Source</strong></summary>

### Prerequisites
- Xcode Command Line Tools

### Build Command
```bash
chmod +x scripts/build-native-app.sh
./scripts/build-native-app.sh
```
</details>

<details>
<summary><strong>Manual Uninstall (Terminal)</strong></summary>

```bash
rm -rf /Applications/LidSleep.app
rm ~/Library/LaunchAgents/com.user.lidsleep.plist
```
</details>

<details>
<summary><strong>Troubleshooting & Logs</strong></summary>

**App won't open (Quarantine fix):**
```bash
xattr -cr /Applications/LidSleep.app
```

**Debug Logs:**
The app logs activity to `/tmp/lid_sleep.log`.
View live logs:
```bash
tail -f /tmp/lid_sleep.log
```
</details>

---

<div align="center">

**Built with ❤️ for Mac users who want their laptops to sleep properly**

</div>