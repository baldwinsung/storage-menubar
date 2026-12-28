// StorageMenuBar
// Created with assistance from Claude (https://claude.ai) by Anthropic.
// MIT License — see LICENSE file for details.

import Cocoa
import ServiceManagement

/// Menu bar: a drive icon and the used percentage, coloured by level; from
/// 95% a flashing red siren.
class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var statusItem: NSStatusItem!
    var disk: Disk?
    var percent = 0
    var timer: Timer?
    var flashTimer: Timer?
    var flashOn = true
    var updateTitle = "Check for Updates…"
    var pendingRelease: Updater.Release?
    static let repoURL = "https://github.com/baldwinsung/storage-menubar"

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.imagePosition = .imageLeading
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in self?.refresh() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { self.runUpdateCheck(quiet: true) }
    }

    func refresh() {
        disk = Disk.startup()
        guard let p = percentOverride() ?? disk?.percent else {
            stopFlashing()
            statusItem.button?.image = nil
            statusItem.button?.title = "Disk ?"
            return
        }
        percent = p
        if Level(percent: p) == .siren {
            if flashTimer == nil {
                let t = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
                    guard let self = self else { return }
                    self.flashOn.toggle()
                    self.draw()
                }
                RunLoop.main.add(t, forMode: .common)   // keeps flashing while the menu is open
                flashTimer = t
            }
        } else {
            stopFlashing()
        }
        draw()
    }

    func stopFlashing() {
        flashTimer?.invalidate()
        flashTimer = nil
        flashOn = true
    }

    func draw() {
        guard let button = statusItem.button else { return }
        let level = Level(percent: percent)
        let base: NSColor
        switch level {
        case .green: base = .systemGreen
        case .yellow: base = .systemYellow
        case .red, .siren: base = .systemRed
        }
        // The dim half of the flash keeps the width, so neighbours don't jump.
        let color = flashOn ? base : base.withAlphaComponent(0.2)
        let symbol = level == .siren ? "light.beacon.max.fill" : "internaldrive.fill"
        let config = NSImage.SymbolConfiguration(paletteColors: [color])
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Disk \(percent)% used")?
            .withSymbolConfiguration(config)
        image?.isTemplate = false
        button.image = image
        button.attributedTitle = NSAttributedString(string: " \(percent)%", attributes: [
            .foregroundColor: color,
            .font: NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .medium)
        ])
    }

    func info(_ menu: NSMenu, _ text: String) {
        let item = NSMenuItem(title: text, action: nil, keyEquivalent: "")
        item.isEnabled = false
        menu.addItem(item)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        refresh()
        if let d = disk {
            info(menu, "Used: \(Disk.format(d.used)) of \(Disk.format(d.total)) (\(d.percent)%)")
            info(menu, "Free: \(Disk.format(d.free))")
        } else {
            info(menu, "Couldn't read the startup disk")
        }
        if let p = percentOverride() { info(menu, "Preview: showing \(p)%") }

        menu.addItem(.separator())
        let storage = NSMenuItem(title: "Open Storage Settings…", action: #selector(openStorageSettings), keyEquivalent: "s")
        storage.target = self
        menu.addItem(storage)

        menu.addItem(.separator())
        let prefsMenu = NSMenu()
        let login = NSMenuItem(title: "Open at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        prefsMenu.addItem(login)
        let prefsItem = NSMenuItem(title: "Preferences", action: nil, keyEquivalent: "")
        prefsItem.submenu = prefsMenu
        menu.addItem(prefsItem)

        let helpMenu = NSMenu()
        let about = NSMenuItem(title: "About StorageMenuBar", action: #selector(showAbout), keyEquivalent: "")
        about.target = self
        helpMenu.addItem(about)
        let update = NSMenuItem(title: updateTitle, action: #selector(checkForUpdates), keyEquivalent: "")
        update.target = self
        helpMenu.addItem(update)
        helpMenu.addItem(.separator())
        let copy = NSMenuItem(title: "Copy Summary", action: disk == nil ? nil : #selector(copySummary), keyEquivalent: "c")
        copy.target = self
        helpMenu.addItem(copy)
        helpMenu.addItem(.separator())
        let github = NSMenuItem(title: "GitHub: baldwinsung", action: #selector(openGitHub), keyEquivalent: "")
        github.target = self
        helpMenu.addItem(github)
        let helpItem = NSMenuItem(title: "Help", action: nil, keyEquivalent: "")
        helpItem.submenu = helpMenu
        menu.addItem(helpItem)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @objc func copySummary() {
        guard let d = disk else { return }
        let v = ProcessInfo.processInfo.operatingSystemVersion
        var text = d.summary(percent: percent, app: Updater.currentDisplayVersion,
                             os: "\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)")
        if percentOverride() != nil { text += "\nPreview: the percentage above is not the real reading" }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    @objc func openStorageSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.settings.Storage") { NSWorkspace.shared.open(url) }
    }

    // MARK: - Preferences

    @objc func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch {
            showAlert("Open at Login", message: "Could not update Login Items:\n\(error.localizedDescription)")
        }
    }

    // MARK: - Help

    @objc func showAbout() {
        let body = NSFont.systemFont(ofSize: NSFont.smallSystemFontSize)
        let bold = NSFont.boldSystemFont(ofSize: NSFont.smallSystemFontSize)
        let para = NSMutableParagraphStyle()
        para.alignment = .center
        para.paragraphSpacing = 4
        let credits = NSMutableAttributedString()
        func add(_ text: String, font: NSFont, link: String? = nil) {
            var attrs: [NSAttributedString.Key: Any] = [.font: font, .paragraphStyle: para, .foregroundColor: NSColor.labelColor]
            if let link = link, let url = URL(string: link) { attrs[.link] = url }
            credits.append(NSAttributedString(string: text, attributes: attrs))
        }
        add("Shows how full the startup disk is: green under 80%, yellow from 80%, red from 90%, and a flashing red siren from 95%.\n\n", font: body)
        add("Privacy\n", font: bold)
        add("Reads only the disk's size and free space; no analytics. The only network use is the update check against GitHub.\n\n", font: body)
        add("Source code (MIT License)", font: body, link: AppDelegate.repoURL)
        add("\nRequires macOS 13 or later.", font: body)
        AppDelegate.bringToFront()
        NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
    }

    @objc func openGitHub() {
        if let url = URL(string: "https://github.com/baldwinsung") { NSWorkspace.shared.open(url) }
    }

    @objc func checkForUpdates() {
        if let rel = pendingRelease { offerUpdate(rel) } else { runUpdateCheck(quiet: false) }
    }

    func runUpdateCheck(quiet: Bool) {
        if !quiet { updateTitle = "Checking for Updates…" }
        Updater.latest { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .success(let rel) where rel.build > Updater.currentBuild:
                    self.pendingRelease = rel
                    self.updateTitle = "⬆︎ Update to \(rel.displayVersion)…"
                    if !quiet { self.offerUpdate(rel) }
                case .success:
                    self.updateTitle = "Check for Updates…"
                    if !quiet { self.showAlert("You're up to date", message: "StorageMenuBar \(Updater.currentDisplayVersion) is the latest version.") }
                case .failure(let err):
                    self.updateTitle = "Check for Updates…"
                    if !quiet { self.showAlert("Update check failed", message: err.localizedDescription) }
                }
            }
        }
    }

    func offerUpdate(_ rel: Updater.Release) {
        AppDelegate.bringToFront()
        let alert = NSAlert()
        alert.window.level = .floating
        alert.messageText = "StorageMenuBar \(rel.displayVersion) is available"
        alert.informativeText = "You have \(Updater.currentDisplayVersion).\n\n\(rel.notes)\n\nInstalling quits the app, replaces it in /Applications and reopens it."
        alert.addButton(withTitle: "Install & Relaunch")
        alert.addButton(withTitle: "Release Notes")
        alert.addButton(withTitle: "Later")
        switch alert.runModal() {
        case .alertFirstButtonReturn:
            updateTitle = "Downloading \(rel.displayVersion)…"
            Updater.install(rel) { [weak self] err in
                guard let err = err else { return }
                DispatchQueue.main.async {
                    self?.updateTitle = "⬆︎ Update to \(rel.displayVersion)…"
                    self?.showAlert("Update failed", message: err.localizedDescription)
                }
            }
        case .alertSecondButtonReturn:
            NSWorkspace.shared.open(rel.pageURL)
        default:
            break
        }
    }

    func showAlert(_ title: String, message: String) {
        AppDelegate.bringToFront()
        let alert = NSAlert()
        alert.window.level = .floating
        alert.messageText = title
        alert.informativeText = message
        alert.runModal()
    }

    /// A menu bar (accessory) app isn't active, so its windows can open behind others.
    static func bringToFront() {
        if #available(macOS 14.0, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
