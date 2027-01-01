# Worship Show — desktop web workspace design specification

Status: founder requirements recorded 2027-01-01. Visual implementation pending access to original Figma frames and the remaining inspector reference. The existing published web application must stay usable until a tested replacement is ready.

## Shared workspace shell
- Desktop-first web application. Preserve dark, dense professional visual style of the two supplied screenshots.
- Persistent left sidebar: song library, song creation/search controls, playlists and playlist controls. Same selection and navigation state on the main screen and editor.
- Header: product name, module selector (Songs / Bible), active module outline across the header, screen tabs inside this outline, profile on the right. Active module icon belongs inside the accent-colored outline; inactive module icon sits outside to its left. Swapping modules changes icon position and the accent/outline. Songs is initially active.
- Bible is a future module. Its selector exists, but do not implement Bible content or imply that it works yet. Show an honest planned-state view if navigated.
- Songs module includes Main (Главная) and Editing (Редактирование). Editing is a separate workspace screen, not a modal. Preserve the chosen song and slide when moving between screens.

## Main screen
- Top of center workspace: arrangement panel with ordered, colored part labels (e.g. verse 1, verse 1, chorus, verse 2). Repeated parts must reference their canonical slide(s) instead of duplicating lyrics. Final grouping model needs alignment with the supplied Figma reference.
- Center: grid of slide thumbnails grouped by song section; preserve section/selection colors and add-slide control.
- Bottom: contextual settings for the song and slide. Exact controls pending further design reference.
- Right: display/output panel with large live preview and smaller display previews. Chat below. Local preview can be wired now; actual shared displays and chat require backend/live-session implementation. No fake messages or connected devices.
- Distinguish selected slide from live slide. Editor changes must not silently switch live output.

## Editing screen
- Left sidebar stays visible.
- Center: large slide canvas with reference-size scaling, selection outline and compact vertical tool strip beside it.
- Bottom: horizontally scrolling strip of slides, with add-slide control. Selection changes the canvas and inspector.
- Right: independent vertically scrolling inspector. Visible areas in supplied reference include text/position, alignment, X/Y coordinates, orientation, size/scale, layout, appearance, opacity/rounding and typography. Exact labels, icons, geometry, remaining controls and supported property scopes await original Figma and the additional full-height inspector screenshot.
- Each implemented control must have a real effect, persist on save, and agree with preview. No nonfunctional decorative controls presented as finished.
- Song text remains canonical across audience and musician views; layout and decorations are separate presentation concerns.

## Design-to-code handoff
Obtain node-specific Figma links for both screens and the full inspector; inspect components, dimensions, type, colors, icons, variants and interaction states. Use source assets rather than tracing the screenshots or baking them into the interface. Compare actual rendered desktop web screens with those frames. Responsive behavior for phone and tablet is separate from exact desktop fidelity.

## Foundation added in this branch
Stable slide IDs and a versioned arrangement list can reference the same slide more than once. Editing a canonical slide changes every occurrence. Existing legacy songs default to their stored slide order. The current visible UI is unchanged; section grouping, arrangement controls, playback wiring, playlists, display management and chat remain future implementation work.
