#!/usr/bin/env python3
"""Verify presence and basic format of the known Figma asset inventory.

This is not a provenance check and does not establish visual fidelity.
The inventory must be extended to all remaining states before release.
"""
import json
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
manifest = json.loads((ROOT / "docs/figma-assets.json").read_text(encoding="utf-8"))
folder = ROOT / manifest["assetDirectory"]
errors = []
for name in manifest["requiredFiles"]:
    path = folder / name
    if not path.is_file() or path.stat().st_size == 0:
        errors.append(f"Missing original asset: {name}")
        continue
    if path.suffix.lower() == ".svg":
        try:
            root = ET.parse(path).getroot()
            if root.tag.split("}")[-1] != "svg":
                raise ValueError("not an SVG document")
        except (ET.ParseError, ValueError) as error:
            errors.append(f"Invalid SVG {name}: {error}")
    elif path.suffix.lower() == ".png":
        with path.open("rb") as stream:
            if stream.read(8) != b"\x89PNG\r\n\x1a\n":
                errors.append(f"Invalid PNG {name}")
if errors:
    print("\n".join(errors), file=sys.stderr)
    print(f"{len(errors)} asset checks failed; do not claim exact design fidelity.", file=sys.stderr)
    sys.exit(1)
print(f"Basic format and presence verified: {len(manifest['requiredFiles'])} known assets.")
