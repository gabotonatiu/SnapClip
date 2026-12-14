import Foundation
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private let hotKeyManager = HotKeyManager()
    private var recorderController: HotKeyRecorderWindowController?
    private var iconResetWorkItem: DispatchWorkItem?

    private let defaultIconName = "camera.viewfinder"

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupStatusItem()
        registerCurrentHotKey()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        setStatusIcon(symbolName: defaultIconName, tooltip: L("app.tooltip.ready"))

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
    }

    private func setStatusIcon(symbolName: String, tooltip: String? = nil) {
        guard let button = statusItem.button else { return }
        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "SnapClip") {
            let config = NSImage.SymbolConfiguration(pointSize: 15, weight: .medium)
            let configured = image.withSymbolConfiguration(config) ?? image
            configured.isTemplate = true
            button.image = configured
        }
        if let tooltip = tooltip {
            button.toolTip = tooltip
        }
    }

    private func flashSuccessIcon() {
        iconResetWorkItem?.cancel()
        setStatusIcon(symbolName: "checkmark.circle.fill", tooltip: L("app.tooltip.saved"))

        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            self.setStatusIcon(symbolName: self.defaultIconName, tooltip: L("app.tooltip.ready"))
        }
        iconResetWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6, execute: workItem)
    }

    private func registerCurrentHotKey() {
        let combo = SettingsStore.shared.hotKey
        let ok = hotKeyManager.register(combo: combo) { [weak self] in
            self?.triggerCapture()
        }
        if !ok {
            showAlert(
                title: L("alert.hotkey_busy.title"),
                message: L("alert.hotkey_busy.message", combo.displayString)
            )
        }
    }

    // MARK: - NSMenuDelegate

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let settings = SettingsStore.shared
        let engine = CaptureEngine.shared
        let monthFolder = engine.currentMonthFolderURL()

        // Primary capture action
        let captureTitle = L("menu.capture", settings.hotKey.displayString)
        let captureItem = NSMenuItem(title: captureTitle, action: #selector(triggerCapture), keyEquivalent: "")
        captureItem.target = self
        menu.addItem(captureItem)

        menu.addItem(.separator())

        // Last capture quick actions
        if let lastURL = engine.lastCaptureURL, FileManager.default.fileExists(atPath: lastURL.path) {
            let lastHeader = NSMenuItem(title: L("menu.last_capture", lastURL.lastPathComponent), action: nil, keyEquivalent: "")
            lastHeader.isEnabled = false
            menu.addItem(lastHeader)

            let recopyItem = NSMenuItem(title: L("menu.copy_last"), action: #selector(copyLastCapture), keyEquivalent: "")
            recopyItem.target = self
            menu.addItem(recopyItem)

            let revealItem = NSMenuItem(title: L("menu.reveal_last"), action: #selector(revealLastCapture), keyEquivalent: "")
            revealItem.target = self
            menu.addItem(revealItem)

            menu.addItem(.separator())
        }

        // Folder info & actions
        let folderInfo = NSMenuItem(title: L("menu.current_folder", settings.displayPath(for: monthFolder)), action: nil, keyEquivalent: "")
        folderInfo.isEnabled = false
        menu.addItem(folderInfo)

        let openMonthItem = NSMenuItem(title: L("menu.open_month_folder"), action: #selector(openCurrentMonthFolder), keyEquivalent: "")
        openMonthItem.target = self
        menu.addItem(openMonthItem)

        let changeFolderItem = NSMenuItem(title: L("menu.change_base_folder"), action: #selector(chooseBaseFolder), keyEquivalent: "")
        changeFolderItem.target = self
        menu.addItem(changeFolderItem)

        menu.addItem(.separator())

        // Preferences
        let changeShortcutItem = NSMenuItem(title: L("menu.change_shortcut", settings.hotKey.displayString), action: #selector(openShortcutRecorder), keyEquivalent: "")
        changeShortcutItem.target = self
        menu.addItem(changeShortcutItem)

        // Format submenu
        let formatMenuItem = NSMenuItem(title: L("menu.format", settings.imageFormat.rawValue.uppercased()), action: nil, keyEquivalent: "")
        let formatSubmenu = NSMenu()
        for format in ImageFormat.allCases {
            let item = NSMenuItem(title: format.label, action: #selector(selectImageFormat(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = format.rawValue
            item.state = (format == settings.imageFormat) ? .on : .off
            formatSubmenu.addItem(item)
        }
        formatMenuItem.submenu = formatSubmenu
        menu.addItem(formatMenuItem)

        let soundItem = NSMenuItem(title: L("menu.play_sound"), action: #selector(toggleSound), keyEquivalent: "")
        soundItem.target = self
        soundItem.state = settings.playSound ? .on : .off
        menu.addItem(soundItem)

        let loginItem = NSMenuItem(title: L("menu.launch_at_login"), action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        loginItem.target = self
        loginItem.state = settings.launchAtLogin ? .on : .off
        menu.addItem(loginItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: L("menu.quit"), action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }

    // MARK: - Actions

    @objc private func triggerCapture() {
        CaptureEngine.shared.captureRegion { [weak self] result in
            switch result {
            case .saved:
                self?.flashSuccessIcon()
            case .cancelled:
                break
            case .failed(let message):
                self?.showAlert(title: L("alert.capture_error.title"), message: message)
            }
        }
    }

    @objc private func copyLastCapture() {
        guard let url = CaptureEngine.shared.lastCaptureURL else { return }
        if CaptureEngine.copyFileToClipboard(url: url) {
            flashSuccessIcon()
        }
    }

    @objc private func revealLastCapture() {
        guard let url = CaptureEngine.shared.lastCaptureURL else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    @objc private func openCurrentMonthFolder() {
        let folder = CaptureEngine.shared.currentMonthFolderURL()
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            NSWorkspace.shared.open(folder)
        } catch {
            showAlert(title: L("alert.folder_error.title"), message: L("alert.folder_error.message", error.localizedDescription))
        }
    }

    @objc private func chooseBaseFolder() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.title = L("panel.folder.title")
        panel.message = L("panel.folder.message")
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.directoryURL = SettingsStore.shared.baseFolderURL

        if panel.runModal() == .OK, let selectedURL = panel.url {
            SettingsStore.shared.baseFolderURL = selectedURL
        }
    }

    @objc private func openShortcutRecorder() {
        hotKeyManager.unregister()
        let controller = HotKeyRecorderWindowController(
            currentCombo: SettingsStore.shared.hotKey,
            onSave: { [weak self] newCombo in
                SettingsStore.shared.hotKey = newCombo
                self?.recorderController = nil
                self?.registerCurrentHotKey()
            },
            onCancel: { [weak self] in
                self?.recorderController = nil
                self?.registerCurrentHotKey()
            }
        )
        recorderController = controller
        controller.showWindow(nil)
    }

    @objc private func selectImageFormat(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let format = ImageFormat(rawValue: raw) else { return }
        SettingsStore.shared.imageFormat = format
    }

    @objc private func toggleSound() {
        SettingsStore.shared.playSound.toggle()
    }

    @objc private func toggleLaunchAtLogin() {
        SettingsStore.shared.launchAtLogin.toggle()
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }

    private func showAlert(title: String, message: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: L("alert.ok"))
        alert.runModal()
    }
}

@main
struct SnapClipMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}
