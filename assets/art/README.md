# Level 1-1 art

## Cursor (hero)

- `hero/concept.png` is the character turnaround. `hero/src/` contains 2× Krita documents with one named, editable paint layer per drawing. The first pose in each sheet is visible by default; toggle layers to edit the other poses.
- `hero/cursor/` contains 30 transparent, right-facing PNGs at 1× on a consistent 256 × 224 canvas for a roughly 180 px tall hero at 1920 × 1080. The origin for placement is the shared foot baseline at **(128, 204)**, or **(256, 408)** in the sources.
- `hero/manifest.json` lists the ordered drawings, source documents, loop status, and timing. The animation timebase is 24 fps; each drawing's `hold` is its duration in ticks on that timebase (usually two). The jump poses are keyed to gameplay events: anticipation, rise, fall, and land. The running shots are single action poses to insert into the run cycle.
- Muzzles are pixel coordinates from the top-left of each shooting drawing. To position a shot from the character origin, subtract the pivot and mirror the resulting X offset when facing left. The suggested hurtbox rectangle is relative to the pivot; it excludes accessories and effects, and is not meant to resize per drawing.

## Opening comic

- `intro/manifest.json` lists the two 1920 × 1080 PNGs in reading order. Each page has three panels and is shown as a still.
- `intro/src/` contains the editable SVG illustrations for the PNG exports.
