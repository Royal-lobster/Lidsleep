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
    var infoWindow: NSWindow?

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

        let statusMenuItem = NSMenuItem(title: "LidSleep", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)

        menu.addItem(NSMenuItem.separator())

        let enabledItem = NSMenuItem(
            title: "Enabled",
            action: #selector(toggleEnabled),
            keyEquivalent: "e"
        )
        enabledItem.target = self
        enabledItem.state = isEnabled ? .on : .off
        menu.addItem(enabledItem)

        let loginItem = NSMenuItem(
            title: "Launch at Login",
            action: #selector(toggleLoginItem),
            keyEquivalent: "l"
        )
        loginItem.target = self
        loginItem.state = isLoginItemEnabled() ? .on : .off
        menu.addItem(loginItem)

        menu.addItem(NSMenuItem.separator())

        let statusItem2 = NSMenuItem(title: "Status: Monitoring", action: nil, keyEquivalent: "")
        statusItem2.tag = 999
        statusItem2.isEnabled = false
        menu.addItem(statusItem2)

        menu.addItem(NSMenuItem.separator())

        let infoItem = NSMenuItem(title: "About LidSleep...", action: #selector(showInfo), keyEquivalent: "i")
        infoItem.target = self
        menu.addItem(infoItem)

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        self.statusItem?.menu = menu
    }

    func updateMenu() {
        guard let menu = self.statusItem?.menu else { return }

        // Update enabled/disabled state
        if let enabledItem = menu.items.first(where: { $0.action == #selector(toggleEnabled) }) {
            enabledItem.state = isEnabled ? .on : .off
        }

        // Update status
        if let statusItem = menu.items.first(where: { $0.tag == 999 }) {
            statusItem.title = "Status: \(lastState.isEmpty ? "Monitoring" : lastState)"
        }

        // Update login item
        if let loginItem = menu.items.first(where: { $0.action == #selector(toggleLoginItem) }) {
            loginItem.state = isLoginItemEnabled() ? .on : .off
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

    @objc func showInfo() {
        // If window already exists, just bring it to front
        if let window = infoWindow, window.isVisible {
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
            return
        }

        // Create new info window
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 400),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "About LidSleep"
        window.center()
        window.isReleasedWhenClosed = false

        // Create content view
        let contentView = NSView(frame: window.contentView!.bounds)
        contentView.wantsLayer = true

        // App icon
        let iconView = NSImageView(frame: NSRect(x: 190, y: 310, width: 100, height: 100))
        // Try to load custom icon from bundle, fallback to system icon
        if let appIcon = NSImage(named: "lid-sleep") {
            iconView.image = appIcon
        } else {
            iconView.image = NSImage(systemSymbolName: "moon.circle.fill", accessibilityDescription: "LidSleep")
            iconView.contentTintColor = .systemBlue
        }
        iconView.imageScaling = .scaleProportionallyUpOrDown
        contentView.addSubview(iconView)

        // Title
        let titleLabel = NSTextField(labelWithString: "LidSleep")
        titleLabel.font = NSFont.systemFont(ofSize: 28, weight: .bold)
        titleLabel.alignment = .center
        titleLabel.frame = NSRect(x: 20, y: 270, width: 440, height: 35)
        contentView.addSubview(titleLabel)

        // Version
        let versionLabel = NSTextField(labelWithString: "Version 2.0.0")
        versionLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        versionLabel.textColor = .secondaryLabelColor
        versionLabel.alignment = .center
        versionLabel.frame = NSRect(x: 20, y: 250, width: 440, height: 16)
        contentView.addSubview(versionLabel)

        // Description with scroll view
        let descriptionText = """
        LidSleep automatically puts your MacBook to sleep when you close the lid, \
        even when connected to an external display.

        The Problem:
        • macOS normally keeps your Mac awake with the lid closed when connected \
        to an external monitor
        • This can drain battery and cause overheating if you forget it's on

        The Solution:
        • LidSleep monitors your lid state in real-time
        • When the lid closes, it immediately puts your Mac to sleep
        • Works seamlessly in the background as a menu bar utility

        Enable or disable monitoring from the menu bar icon at any time.
        """

        let scrollView = NSScrollView(frame: NSRect(x: 20, y: 20, width: 440, height: 220))
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder

        let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 420, height: 0))
        textView.string = descriptionText
        textView.isEditable = false
        textView.isSelectable = true
        textView.font = NSFont.systemFont(ofSize: 13)
        textView.textColor = .labelColor
        textView.backgroundColor = .clear
        textView.textContainerInset = NSSize(width: 10, height: 10)
        textView.textContainer?.lineFragmentPadding = 0

        // Make text view size to content
        textView.sizeToFit()

        scrollView.documentView = textView
        contentView.addSubview(scrollView)

        window.contentView = contentView
        self.infoWindow = window

        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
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
