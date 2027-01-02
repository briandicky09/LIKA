# Contributing to LIKA

Thank you for your interest in contributing to **LIKA**! Bug fixes, responsive UI polish, tests, and documentation improvements are all welcome.

## Prerequisites

- **Flutter SDK** (`stable` channel) & Dart `3.x`
- Android Studio / VS Code with Flutter extensions (optional, for running on an emulator or device)

## Local Setup

```bash
git clone https://github.com/<your-username>/LIKA.git
cd LIKA
flutter pub get
flutter run
```

## Quality Checks

Run the analyzer and test suite before opening a pull request:

```bash
flutter analyze
flutter test
```

## Pull Request Guidelines

1. Fork this repository and create a focused branch from `main` (e.g., `fix/cart-persistence`, `test/donation-validation`).
2. Keep pull requests small and focused on one logical change.
3. Add unit or widget tests in `test/` for new features or bug fixes.
4. Keep `pubspec.lock` unchanged unless your PR intentionally updates dependencies.
5. Describe your changes and test results in the PR description.

## License

By contributing to LIKA, you agree that your contributions are licensed under the [MIT License](LICENSE).
