import Foundation
import AppKit

enum CaptureResult {
    case saved(URL)
    case cancelled
    case failed(String)
}

final class CaptureEngine {
    static let shared = CaptureEngine()

    private let captureQueue = DispatchQueue(label: "com.gabotonatiu.SnapClip.capture", qos: .userInitiated)
    private var isCapturing = false
    private(set) var lastCaptureURL: URL?

    func currentMonthFolderURL(baseFolder: URL = SettingsStore.shared.baseFolderURL, date: Date = Date()) -> URL {
        let calendar = Calendar.current
        let year = String(format: "%04d", calendar.component(.year, from: date))
        let month = String(format: "%02d", calendar.component(.month, from: date))
        return baseFolder
            .appendingPathComponent(year, isDirectory: true)
            .appendingPathComponent(month, isDirectory: true)
    }

    func makeDestinationURL(date: Date = Date(), format: ImageFormat = SettingsStore.shared.imageFormat) throws -> URL {
        let folderURL = currentMonthFolderURL(date: date)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let baseName = "\(L("file.prefix"))_\(formatter.string(from: date))"
        let ext = format.rawValue

        var candidate = folderURL.appendingPathComponent("\(baseName).\(ext)")
        var suffix = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = folderURL.appendingPathComponent("\(baseName)_\(suffix).\(ext)")
            suffix += 1
        }
        return candidate
    }

    func captureRegion(completion: @escaping (CaptureResult) -> Void) {
        guard !isCapturing else { return }
        isCapturing = true

        let format = SettingsStore.shared.imageFormat
        let playSound = SettingsStore.shared.playSound

        let destinationURL: URL
        do {
            destinationURL = try makeDestinationURL(date: Date(), format: format)
        } catch {
            isCapturing = false
            completion(.failed(L("error.create_folder", error.localizedDescription)))
            return
        }

        captureQueue.async { [weak self] in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")

            var arguments = ["-i", "-t", format.rawValue]
            if !playSound {
                arguments.append("-x")
            }
            arguments.append(destinationURL.path)
            process.arguments = arguments

            do {
                try process.run()
                process.waitUntilExit()
            } catch {
                DispatchQueue.main.async {
                    self?.isCapturing = false
                    completion(.failed(L("error.start_screencapture", error.localizedDescription)))
                }
                return
            }

            let fileExists = FileManager.default.fileExists(atPath: destinationURL.path)
            guard fileExists,
                  let data = try? Data(contentsOf: destinationURL),
                  !data.isEmpty else {
                // User cancelled with Esc or capture produced no file.
                try? FileManager.default.removeItem(at: destinationURL)
                DispatchQueue.main.async {
                    self?.isCapturing = false
                    completion(.cancelled)
                }
                return
            }

            let copied = Self.copyImageToClipboard(data: data, format: format)
            DispatchQueue.main.async {
                self?.isCapturing = false
                self?.lastCaptureURL = destinationURL
                if copied {
                    completion(.saved(destinationURL))
                } else {
                    completion(.failed(L("error.clipboard_failed")))
                }
            }
        }
    }

    @discardableResult
    static func copyFileToClipboard(url: URL) -> Bool {
        guard let data = try? Data(contentsOf: url), !data.isEmpty else {
            return false
        }
        let format: ImageFormat = url.pathExtension.lowercased() == "jpg" ? .jpg : .png
        return copyImageToClipboard(data: data, format: format)
    }

    @discardableResult
    static func copyImageToClipboard(data: Data, format: ImageFormat) -> Bool {
        guard let image = NSImage(data: data) else {
            return false
        }

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        var wroteAny = false
        if format == .png {
            wroteAny = pasteboard.setData(data, forType: .png) || wroteAny
        } else if let tiff = image.tiffRepresentation,
                  let bitmap = NSBitmapImageRep(data: tiff),
                  let pngData = bitmap.representation(using: .png, properties: [:]) {
            wroteAny = pasteboard.setData(pngData, forType: .png) || wroteAny
        }

        if let tiffData = image.tiffRepresentation {
            wroteAny = pasteboard.setData(tiffData, forType: .tiff) || wroteAny
        }

        return wroteAny
    }
}
