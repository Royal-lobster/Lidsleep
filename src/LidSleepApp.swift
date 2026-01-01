import Cocoa
import ServiceManagement

// Main entry point
class LidSleepApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}

LidSleepApp.main()

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var monitorTimer: Timer?
    var isEnabled = true
    var lastState = ""

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create menu bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "moon.fill", accessibilityDescription: "LidSleep")
            button.image?.isTemplate = true
        }

        setupMenu()

        // Enable login at startup if not already
        self.enableLoginItem()

        // Start monitoring
        self.startMonitoring()
    }

    func setupMenu() {
        let menu = NSMenu()

        let statusMenuItem = NSMenuItem(title: "LidSleep Active", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)

        menu.addItem(NSMenuItem.separator())

        let enabledItem = NSMenuItem(
            title: isEnabled ? "✓ Enabled" : "Disabled",
            action: #selector(toggleEnabled),
            keyEquivalent: "e"
        )
        enabledItem.target = self
        menu.addItem(enabledItem)

        menu.addItem(NSMenuItem.separator())

        let loginItem = NSMenuItem(
            title: "Launch at Login",
            action: #selector(toggleLoginItem),
            keyEquivalent: "l"
        )
        loginItem.target = self
        loginItem.state = isLoginItemEnabled() ? NSControl.StateValue.on : NSControl.StateValue.off
        menu.addItem(loginItem)

        menu.addItem(NSMenuItem.separator())

        let statusItem2 = NSMenuItem(title: "Status: Monitoring", action: nil, keyEquivalent: "")
        statusItem2.tag = 999
        statusItem2.isEnabled = false
        menu.addItem(statusItem2)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        self.statusItem?.menu = menu
    }

    func updateMenu() {
        guard let menu = self.statusItem?.menu else { return }

        // Update enabled/disabled state
        if let enabledItem = menu.items.first(where: { $0.action == #selector(toggleEnabled) }) {
            enabledItem.title = isEnabled ? "✓ Enabled" : "Disabled"
        }

        // Update status
        if let statusItem = menu.items.first(where: { $0.tag == 999 }) {
            statusItem.title = "Status: \(lastState.isEmpty ? "Monitoring" : lastState)"
        }

        // Update login item
        if let loginItem = menu.items.first(where: { $0.action == #selector(toggleLoginItem) }) {
            loginItem.state = isLoginItemEnabled() ? NSControl.StateValue.on : NSControl.StateValue.off
        }
    }

    @objc func toggleEnabled() {
        isEnabled.toggle()
        updateMenu()

        if isEnabled {
            startMonitoring()
        } else {
            stopMonitoring()
        }
    }

    @objc func toggleLoginItem() {
        if isLoginItemEnabled() {
            disableLoginItem()
        } else {
            enableLoginItem()
        }
        updateMenu()
    }

    func isLoginItemEnabled() -> Bool {
        if #available(macOS 13.0, *) {
            return SMAppService.mainApp.status == .enabled
        } else {
            // For older macOS versions, check LaunchAgents
            let plistPath = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/LaunchAgents/com.user.lidsleep.plist")
            return FileManager.default.fileExists(atPath: plistPath.path)
        }
    }

    func enableLoginItem() {
        if #available(macOS 13.0, *) {
            do {
                try SMAppService.mainApp.register()
            } catch {
                print("Failed to enable login item: \(error)")
            }
        } else {
            // For older macOS, use LaunchAgent
            createLegacyLoginItem()
        }
    }

    func disableLoginItem() {
        if #available(macOS 13.0, *) {
            do {
                try SMAppService.mainApp.unregister()
            } catch {
                print("Failed to disable login item: \(error)")
            }
        } else {
            removeLegacyLoginItem()
        }
    }

    func createLegacyLoginItem() {
        let plistDir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents")
        let plistPath = plistDir.appendingPathComponent("com.user.lidsleep.plist")

        do {
            try FileManager.default.createDirectory(at: plistDir, withIntermediateDirectories: true)

            let bundlePath = Bundle.main.bundlePath
            let plistContent = """
            <?xml version="1.0" encoding="UTF-8"?>
            <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
            <plist version="1.0">
            <dict>
                <key>Label</key>
                <string>com.user.lidsleep</string>
                <key>ProgramArguments</key>
                <array>
                    <string>/usr/bin/open</string>
                    <string>-a</string>
                    <string>\(bundlePath)</string>
                </array>
                <key>RunAtLoad</key>
                <true/>
            </dict>
            </plist>
            """

            try plistContent.write(to: plistPath, atomically: true, encoding: .utf8)
        } catch {
            print("Failed to create login item: \(error)")
        }
    }

    func removeLegacyLoginItem() {
        let plistPath = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/com.user.lidsleep.plist")

        try? FileManager.default.removeItem(at: plistPath)
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    func startMonitoring() {
        stopMonitoring()

        monitorTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.checkLidState()
        }
    }

    func stopMonitoring() {
        monitorTimer?.invalidate()
        monitorTimer = nil
    }

    func checkLidState() {
        guard isEnabled else { return }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/ioreg")
        task.arguments = ["-r", "-k", "AppleClamshellState", "-d", "4"]

        let pipe = Pipe()
        task.standardOutput = pipe

        do {
            try task.run()
            task.waitUntilExit()

            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8) {
                parseLidState(output: output)
            }
        } catch {
            print("Error checking lid state: \(error)")
        }
    }

    func parseLidState(output: String) {
        if let line = output.components(separatedBy: "\n").first(where: { $0.contains("AppleClamshellState") }) {
            let isClosed = line.contains("Yes")
            lastState = isClosed ? "Lid Closed" : "Lid Open"

            DispatchQueue.main.async {
                self.updateMenu()
            }

            if isClosed {
                log("Lid closed - sleeping now")
                putToSleep()
            } else {
                log("Lid open - monitoring")
            }
        }
    }

    func putToSleep() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        task.arguments = ["sleepnow"]

        try? task.run()
    }

    func log(_ message: String) {
        let logFile = "/tmp/lid_sleep.log"
        let timestamp = Date()
        let logMessage = "\(timestamp): \(message)\n"

        if let data = logMessage.data(using: .utf8) {
            if FileManager.default.fileExists(atPath: logFile) {
                if let fileHandle = FileHandle(forWritingAtPath: logFile) {
                    fileHandle.seekToEndOfFile()
                    fileHandle.write(data)
                    fileHandle.closeFile()
                }
            } else {
                try? data.write(to: URL(fileURLWithPath: logFile))
            }
        }
    }
}
