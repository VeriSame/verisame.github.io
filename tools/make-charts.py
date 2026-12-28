#!/usr/bin/env python3
"""Draw the mirror charts on the home page from _data/tensors/*.json. Run it after adding a new export.

Published file up, our rebuild down, one bar per tensor in file order. Bar height is the tensor's size on a
compressed scale; the tallest bars are cut short. A bar is marked different only if its data hash, type or
shape differs, never because of its height. Colours come from assets/css/home.css.
"""
import json
import pathlib

SITE = pathlib.Path(__file__).resolve().parents[1]
STEP, BAR, HALF, GAP = 10, 7, 100, 3

for source in sorted((SITE / "_data/tensors").glob("*.json")):
    rows = json.loads(source.read_text())
    # Scale to the second-largest tensor: one huge embedding table would flatten everything else.
    top = sorted(r["published"]["bytes"] for r in rows)[-2] * 1.6
    height = lambda size: round(min(HALF, max(2.5, HALF * (size / top) ** 0.4)), 1)
    paths = {"published": [], "same": [], "different": []}
    for i, r in enumerate(rows):
        x, up, down = i * STEP, height(r["published"]["bytes"]), height(r["rebuilt"]["bytes"])
        paths["published"].append(f"M{x} {HALF}v-{up}h{BAR}v{up}z")
        paths["same" if r["same"] else "different"].append(f"M{x} {HALF + 2 * GAP}v{down}h{BAR}v-{down}z")
    different = len(paths["different"])
    label = (f"Chart of {len(rows)} tensors. "
             + ("Our rebuild is the same as the published file for every one." if not different
                else f"Our rebuild differs from the published file for {different} of them."))
    body = "".join(f'<path class="{name}" d="{"".join(d)}"/>' for name, d in paths.items() if d)
    width = len(rows) * STEP - (STEP - BAR)
    (SITE / "_includes/charts" / f"{source.stem}.svg").write_text(
        f'<svg class="chart" viewBox="0 0 {width} {2 * (HALF + GAP)}" preserveAspectRatio="none" role="img" '
        f'aria-label="{label}">{body}</svg>\n')
    print(f"{source.stem}: {len(rows)} tensors, {different} different")
