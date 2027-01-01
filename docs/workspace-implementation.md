# Implementation checkpoint: workspace behavior

- Fixed malformed Block source and misplaced arrangement tests in the draft branch.
- Schema v4 stores explicitly grouped sections and repeated section references. Existing slide-ID arrangements and older JSON remain supported; no guessed grouping for old data.
- Local preview now follows actual arrangement order, including repeated occurrences.
- Added a workspace state controller to separate editing selection from live position, preserve selection across screens and manage three independent output enable states. Controller is not wired into the new screens yet; outputs are not physical or network connections.
- Added tests for repeated sections, invalid membership and isolated live state.

The new UI is still blocked on original Figma asset downloads and rate limits. No replacement graphics were introduced, and no new screens are claimed to match Figma. Existing published main is untouched. The schema/controller decisions are implementation choices; the visual design remains the founder's original. Flutter CI must validate the changes before merging.
