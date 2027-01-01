# Worship Show

Flutter prototype for preparing and presenting church songs. The product goal is one canonical song source with different views for the operator, musicians and audience.

## Current development scope

- Local song library with stable identifiers and legacy JSON import.
- Song sections with lyrics, manually entered chords, key and slide layout.
- Desktop editor, responsive library navigation and local musician/audience preview.
- No account service, remote synchronization, shared church workspace or calendar yet.
- Web storage and platform-specific deployment have not been implemented.

## Development

Requires Flutter with Dart 3.8.1 or later (compatible with the project constraints).

Run:

    flutter pub get
    flutter analyze
    flutter test
    flutter run -d windows

Use another supported target if appropriate. The local library is stored in the application support directory. The old working-directory songs folder is imported once and left intact. The test suite uses temporary directories.

See [architecture and roadmap](docs/architecture.md).
