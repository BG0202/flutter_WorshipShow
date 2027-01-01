# Worship Show: architecture and implementation plan

## Product direction

One canonical song, different views. The operator owns the presentation position during a service. Musicians see lyrics, chords, key and upcoming content; the audience sees the presentation. Desktop is the main authoring surface. Mobile is primarily a songbook and live participant view.

## This iteration

The existing Flutter prototype is retained. The local song model has a stable ID, versioned JSON, a musical key, sections and chord text. The first text element in a section is its canonical lyric text. Other elements are presentation decorations. A common renderer serves the thumbnail and local audience preview. The editor saves snapshots through a serialized local repository. Legacy JSON is imported without overwriting existing IDs.

This is not a production-ready cloud architecture. Layout objects still use Flutter types; chord strings are not parsed or transposed, and local preview advances by section rather than lyric line.

## Next stages

1. Stabilize local editing and test on Windows/macOS/Linux plus mobile. Extract a framework-independent song/section/chord model with stable section and line IDs; separate lyrics, chord annotations, and display templates. Add undo/redo, validation and migration fixtures.
2. Define a backend-neutral repository contract, API schema and offline conflict rules. Choose and configure a backend based on hosting, identity, data access and operational requirements.
3. Implement authenticated users, church spaces, memberships and permissions; enforce permissions server-side. Add the shared song library and revisions.
4. Implement planned services, ordered song references with arrangement/key overrides, and a calendar.
5. Implement a live service session. The operator publishes versioned state (session, song revision, section ID, lyric-line ID, monotonic sequence). Clients receive a snapshot when joining, process only newer sequences, reconnect and recover missed state. Define a local fallback for network loss.
6. Build dedicated mobile musician/songbook and audience clients. Test network reconnects, simultaneous clients, projector output and accessibility.

## Verification

Run flutter pub get (refresh the lockfile), flutter analyze and flutter test. Test real target devices before deployment. No credentials, cloud accounts or external infrastructure are assumed in this change.

## Web-first decision (2027-01-01)

Flutter Web is now the primary delivery target. The same editor and local presentation views run in the browser. The repository has separate native and web persistence implementations; browser data is local, not an account or cloud database. GitHub Pages serves the static frontend. Shared accounts, song revisions and live sessions will require a separately hosted backend. Native packaging is deferred, not removed.
