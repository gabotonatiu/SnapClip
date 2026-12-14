# Contributing to SnapClip

Thank you for your interest in contributing to **SnapClip**!

## Development Setup

SnapClip is built with pure Swift and Apple system frameworks (`AppKit`, `Carbon`, `ServiceManagement`) — no CocoaPods, SwiftPM packages, or Xcode project files required.

1. Make sure you have Xcode Command Line Tools installed:
   ```zsh
   xcode-select --install
   ```
2. Fork and clone the repository:
   ```zsh
   git clone https://github.com/<your-username>/SnapClip.git
   cd SnapClip
   ```
3. Build the app bundle:
   ```zsh
   ./build.sh
   ```
4. Launch `build/SnapClip.app` to test your changes.

## Guidelines

- Keep the app lightweight, native, and dependency-free.
- Add new user-facing strings to both `Resources/en.lproj/Localizable.strings` and `Resources/es.lproj/Localizable.strings` (additional language `.lproj` folders are also welcome!).
- Open an issue first for major behavioral changes so we can discuss the approach.

## License

By contributing, you agree that your contributions will be licensed under the [MIT License](LICENSE).
