import Foundation
import AppKit
import ServiceManagement

enum ImageFormat: String, CaseIterable {
    case png = "png"
    case jpg = "jpg"

    var label: String {
        switch self {
        case .png: return L("format.png")
        case .jpg: return L("format.jpg")
        }
    }
}

final class SettingsStore {
    static let shared = SettingsStore()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let baseFolderPath = "baseFolderPath"
        static let hotKeyCode = "hotKeyCode"
        static let hotKeyModifiers = "hotKeyModifiers"
        static let playSound = "playSound"
        static let imageFormat = "imageFormat"
    }

    static var defaultBaseFolderURL: URL {
        let pictures = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Pictures", isDirectory: true)
        return pictures.appendingPathComponent(L("folder.default_name"), isDirectory: true)
    }

    var baseFolderURL: URL {
        get {
            if let path = defaults.string(forKey: Keys.baseFolderPath), !path.isEmpty {
                return URL(fileURLWithPath: (path as NSString).expandingTildeInPath, isDirectory: true)
            }
            return Self.defaultBaseFolderURL
        }
        set {
            defaults.set(newValue.path, forKey: Keys.baseFolderPath)
        }
    }

    var hotKey: KeyCombo {
        get {
            guard defaults.object(forKey: Keys.hotKeyCode) != nil,
                  defaults.object(forKey: Keys.hotKeyModifiers) != nil else {
                return .defaultShortcut
            }
            let keyCode = UInt32(defaults.integer(forKey: Keys.hotKeyCode))
            let modifiers = UInt32(defaults.integer(forKey: Keys.hotKeyModifiers))
            return KeyCombo(keyCode: keyCode, carbonModifiers: modifiers)
        }
        set {
            defaults.set(Int(newValue.keyCode), forKey: Keys.hotKeyCode)
            defaults.set(Int(newValue.carbonModifiers), forKey: Keys.hotKeyModifiers)
        }
    }

    var playSound: Bool {
        get {
            if defaults.object(forKey: Keys.playSound) == nil {
                return true
            }
            return defaults.bool(forKey: Keys.playSound)
        }
        set {
            defaults.set(newValue, forKey: Keys.playSound)
        }
    }

    var imageFormat: ImageFormat {
        get {
            guard let raw = defaults.string(forKey: Keys.imageFormat),
                  let format = ImageFormat(rawValue: raw) else {
                return .png
            }
            return format
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.imageFormat)
        }
    }

    var launchAtLogin: Bool {
        get {
            SMAppService.mainApp.status == .enabled
        }
        set {
            do {
                if newValue {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                NSLog("[SnapClip] Failed to update launch at login: \(error.localizedDescription)")
            }
        }
    }

    func displayPath(for url: URL) -> String {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        if url.path.hasPrefix(home) {
            return "~" + url.path.dropFirst(home.count)
        }
        return url.path
    }
}
