import Foundation
import AppKit
import Carbon

final class HotKeyRecorderWindowController: NSWindowController, NSWindowDelegate {
    private let currentCombo: KeyCombo
    private let onSave: (KeyCombo) -> Void
    private let onCancel: () -> Void

    private var recordedCombo: KeyCombo?
    private var localMonitor: Any?
    private var didFinish = false

    private let previewLabel = NSTextField(labelWithString: "")
    private let hintLabel = NSTextField(labelWithString: L("recorder.hint.initial"))
    private let saveButton = NSButton(title: L("recorder.button.save"), target: nil, action: nil)

    init(currentCombo: KeyCombo, onSave: @escaping (KeyCombo) -> Void, onCancel: @escaping () -> Void) {
        self.currentCombo = currentCombo
        self.onSave = onSave
        self.onCancel = onCancel

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: 185),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = L("recorder.window.title")
        window.isReleasedWhenClosed = false
        window.level = .floating
        window.center()

        super.init(window: window)
        window.delegate = self
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func showWindow(_ sender: Any?) {
        super.showWindow(sender)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        startMonitoring()
    }

    private func setupUI() {
        guard let contentView = window?.contentView else { return }

        let titleLabel = NSTextField(labelWithString: L("recorder.title"))
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.alignment = .center
        titleLabel.frame = NSRect(x: 20, y: 142, width: 340, height: 22)
        contentView.addSubview(titleLabel)

        previewLabel.stringValue = currentCombo.displayString
        previewLabel.font = .monospacedSystemFont(ofSize: 24, weight: .bold)
        previewLabel.alignment = .center
        previewLabel.wantsLayer = true
        previewLabel.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        previewLabel.layer?.cornerRadius = 8
        previewLabel.layer?.borderWidth = 1
        previewLabel.layer?.borderColor = NSColor.separatorColor.cgColor
        previewLabel.frame = NSRect(x: 60, y: 84, width: 260, height: 46)
        contentView.addSubview(previewLabel)

        hintLabel.font = .systemFont(ofSize: 11)
        hintLabel.textColor = .secondaryLabelColor
        hintLabel.alignment = .center
        hintLabel.frame = NSRect(x: 20, y: 58, width: 340, height: 18)
        contentView.addSubview(hintLabel)

        let resetButton = NSButton(title: L("recorder.button.reset"), target: self, action: #selector(resetDefault))
        resetButton.bezelStyle = .rounded
        resetButton.frame = NSRect(x: 20, y: 16, width: 145, height: 28)
        contentView.addSubview(resetButton)

        let cancelButton = NSButton(title: L("recorder.button.cancel"), target: self, action: #selector(cancelTapped))
        cancelButton.bezelStyle = .rounded
        cancelButton.frame = NSRect(x: 192, y: 16, width: 82, height: 28)
        contentView.addSubview(cancelButton)

        saveButton.target = self
        saveButton.action = #selector(saveTapped)
        saveButton.bezelStyle = .rounded
        saveButton.keyEquivalent = "\r"
        saveButton.isEnabled = false
        saveButton.frame = NSRect(x: 280, y: 16, width: 80, height: 28)
        contentView.addSubview(saveButton)
    }

    private func startMonitoring() {
        stopMonitoring()
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self = self else { return event }

            // Escape closes the recorder
            if event.keyCode == UInt16(kVK_Escape) {
                self.cancelTapped()
                return nil
            }

            let relevantFlags = event.modifierFlags.intersection([.command, .option, .control, .shift])
            let carbonMods = KeyCombo.carbonModifiers(from: relevantFlags)

            guard carbonMods != 0 else {
                self.hintLabel.stringValue = L("recorder.hint.need_modifier")
                self.hintLabel.textColor = .systemOrange
                return nil
            }

            let combo = KeyCombo(keyCode: UInt32(event.keyCode), carbonModifiers: carbonMods)
            self.recordedCombo = combo
            self.previewLabel.stringValue = combo.displayString
            self.hintLabel.stringValue = L("recorder.hint.ready", combo.displayString)
            self.hintLabel.textColor = .systemGreen
            self.saveButton.isEnabled = true
            return nil
        }
    }

    private func stopMonitoring() {
        if let monitor = localMonitor {
            NSEvent.removeMonitor(monitor)
            localMonitor = nil
        }
    }

    @objc private func resetDefault() {
        let combo = KeyCombo.defaultShortcut
        recordedCombo = combo
        previewLabel.stringValue = combo.displayString
        hintLabel.stringValue = L("recorder.hint.default_selected")
        hintLabel.textColor = .systemGreen
        saveButton.isEnabled = true
    }

    @objc private func saveTapped() {
        didFinish = true
        stopMonitoring()
        window?.close()
        if let combo = recordedCombo {
            onSave(combo)
        } else {
            onCancel()
        }
    }

    @objc private func cancelTapped() {
        didFinish = true
        stopMonitoring()
        window?.close()
        onCancel()
    }

    func windowWillClose(_ notification: Notification) {
        stopMonitoring()
        if !didFinish {
            didFinish = true
            onCancel()
        }
    }
}
