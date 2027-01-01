# Worship Show

Flutter prototype for preparing and presenting church songs. The product goal is one canonical song source with different views for the operator, musicians and audience.

## Current development scope

- Local song library with stable identifiers and legacy JSON import.
- Song sections with lyrics, manually entered chords, key and slide layout.
- Desktop editor, responsive library navigation and local musician/audience preview.
- No account service, remote synchronization, shared church workspace or calendar yet.
- Web uses browser-local storage; cloud synchronization and desktop deployment are future work.

## Development

Requires Flutter with Dart 3.8.1 or later (compatible with the project constraints).

Run:

    flutter pub get
    flutter analyze
    flutter test
    flutter run -d chrome

Web is the primary target. On web, songs are stored in the current browser and origin. Clearing site data removes them; other devices do not share songs yet. Native platforms retain their file repository.

See [architecture and roadmap](docs/architecture.md).

## Web hosting

Enable GitHub Pages in Settings > Pages, choose GitHub Actions as Source, then merge the web changes to main. The deployment workflow builds and publishes the app to `https://bg0202.github.io/flutter_WorshipShow/` after tests pass. See Actions for deployment status.
