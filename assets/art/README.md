# Level 1-1 art

## Sipu (hero; asset ID `cursor`)

- `hero/concept.png` is the character turnaround. `hero/src/` contains 2× Krita documents with one named, editable paint layer per drawing. The first pose in each sheet is visible by default; toggle layers to edit the other poses.
- `hero/cursor/` contains transparent, right-facing PNGs exported at 1.35× from the 2× sources (0.675 of source size) on a consistent 346 × 304 canvas for a roughly 240 px tall hero at 1920 × 1080. The origin for placement is the shared foot baseline at **(173, 276)**, or **(256, 408)** in the sources. Manifest pivots, muzzles, anchors and hitboxes are in these exported pixels.
- `hero/manifest.json` lists the ordered drawings, source documents, loop status, and timing. The animation timebase is 24 fps; each drawing's `hold` is its duration in ticks on that timebase. The jump poses are keyed to gameplay events: anticipation, rise, fall, and land.
- Idle, run, and both running shots use 16 unique drawings with one tick each. The three run cycles share stride timing, so keep the frame index when switching aim while running. Their current sources are the corresponding `*_loop.kra` documents; the original sources are retained.
- Dash spans four ticks (167 ms, the closest whole-tick duration to 180 ms), and parry spans six. Jump includes preload, rise, apex, fall, and landing drawings; use the gameplay jump trajectory for vertical placement. `defeat` replaces the player's old `knockout` tag; `death` is still the separate ghost pose. Victory is a 16-drawing loop. Draw `dash_streak`, `parry_smear`, and `fx_pop` from the FX manifest separately.
- `duck_enter`, `duck_idle`, `duck_shoot`, and `duck_exit` share the standing baseline. `ultimate` has frame-local `icon_anchor` and `beam_origin` coordinates for the separate effects; the points can be above the hero canvas.
- For the moving jump, `jump_ball_enter` stretches into a tuck, `jump_ball` makes one full rotation in 12 ticks, and `jump_ball_land` uncurls, squashes and settles into idle. `jump_ball_shoot` shares the curl's timing: retain the frame index when switching loops. These four clips use the same **(173, 152)** pivot ((256, 224) in the source). Move that pivot along the gameplay jump trajectory and mirror the art when facing left. At ground contact, use the landing frames' `ground_contact: [173, 276]` to align the feet to the floor and hand off to the normal foot pivot without a pop. The original `jump` is unchanged.
- `crouch` and `aim_lock` are held-stance loops. Use `crouch_shoot`, `air_shoot`, `air_shoot_down`, or `shoot_diagonal_down` for the directional shot and recoil. `ex` plays both EX phases; use `ex_windup` and `ex_release` to drive those phases separately.
- For a vertical shot, use `shoot_down` on the ground and `air_shoot_straight_down` in the air. Both use the shared foot pivot and include a fingertip muzzle on each cel. The shot and recoil are held for one and two ticks, respectively, at 24 fps.
- Muzzles are pixel coordinates from the top-left of each shooting drawing. To position a shot from the character origin, subtract the pivot and mirror the resulting X offset when facing left. The suggested hurtbox rectangle is relative to the pivot; it excludes accessories and effects, and is not meant to resize per drawing.
- Sipu's victory reel shows a grade-neutral exam paper; display the awarded grade on the separate results sheet. The 16 loop cels keep the shared foot pivot and one tick per drawing at 24 fps. The editable victory cels are in `hero/src/victory_exam_paper.kra`.

## Data Structures (boss) and combat sprites

- `boss/manifest.json` groups the same animation records under `phases.stack`, `phases.queue`, and `phases.binary_tree`. Each phase faces left and uses an 832 × 680 canvas with foot pivot **(416, 630)**. Boss artwork stands roughly 500 px tall at idle; wind-ups, transformations, and defeats change silhouette. The collapse tag is `boss_knockout`; `transition` is separate.
- Stack's `telegraph_high` and `telegraph_low` are two-cel wind-ups at 24 fps. Use them for the upper and lower launch heights; keep `telegraph` as the fallback. Place the separate `lane_warning` FX at the upcoming projectile's actual lane Y, not its current stack position. The left-facing marker is 120 × 74 at 1:1, anchored at **(60, 37)**, and is not parryable. Clear it on release or if the top block is parried.
- Stack's numbered block sprites use an 80 px canvas at 1:1. Draw `stack_number_badge` and the live tier number over the block rather than baking the number into the projectile. The 32 × 32 badge is centered on its pivot. These sizes are visual only.
- `fx/manifest.json` identifies player projectiles, harmful enemy projectiles, parryable projectiles, and standalone effects. The parry box and parry node use **#ff5fa8**. The pink burst is feedback for a parry, not a projectile.
- Binary Tree's `tree_red_node` and `tree_parry_node` seeds use 80 × 58 art at 1:1. They point right in the source; draw from pivot **(47, 29)** and rotate to match travel. A cream outline and short trail are baked in; keep parry feedback separate. The art does not change the collision radius.
- Player weapon sprites marked `display_scale: 1` are authored at their final size in a 1920 × 1080 viewport, with glow included in the frame. Draw them at that size before applying viewport scaling, not at a width derived from the collision radius. Use the existing static keys or the 24 fps `pen_shot_loop`, `pen_muzzle_anim`, `pen_impact_anim`, and `highlighter_ex_loop` clips; the Highlighter EX static key is `highlighter_ex`. Draw from the manifest pivot and rotate with the shot direction. These are visual sizes only and do not change hitboxes.
- Devin's ultimate effects are in `fx/manifest.json` under `animations`, with the same 24 fps/tick timing as the hero. The logo is 160 px wide at 1×; use the FX pivot, not the edge of its glow, to place it. The last frames of `devin_icon_summon` carry the charging ring. Draw the beam behind the icon using ordinary alpha blending. Tile `devin_beam_loop` horizontally three times for 1920 px of art. The beam's 214 px visual canvas includes the glow and edge crackle; the suggested hitbox is still 64 px high around the beam origin.
- `boss/src/` and `fx/src/` hold the 2× Krita sources with named layers for individual drawings. Some authored hit flashes and sweep strokes overlap the boss silhouette and remain part of those poses.

## ELTE arena

- `bg/manifest.json` gives the back-to-front draw order: snowy campus (`bg_far`, 0.1), hall (`bg_mid`, 0.3), and foreground decor (`bg_front`, 1.1). The far layer has 96 px horizontal and 54 px vertical overscan on each side. Transparent window panes in the hall reveal the campus.
- At 1920 × 1080, the plank band begins at y=925 and the suggested contact baseline is y=1010. Use either `bg_front.png` or the positioned sprites in `bg/props/`, not both.
- The 76 × 60 `corner_books` prop replaces the lamp-and-books at the lower left. Draw it after `snowy_papers` at **(54, 950)** with foreground parallax (1.1); it stays inside the viewport and clear of Sipu’s spawn silhouette across the camera range.
- `bg/src/` contains the layered Krita composite and the full overscan campus painting.

## UI

- `loadout_sipu` is a static, loadout-only Sipu portrait: 1080 × 940 with a foot pivot at **(540, 856)** and layered source `ui/src/loadout_sipu.kra`. At 1080p, draw the PNG at 1:1 with that pivot at the existing portrait anchor rather than enlarging a gameplay idle cel.
- `ui/manifest.json` lists the transparent sprite files, sizes, center pivots, and Krita source documents. The title screen combines `title_logo.png`, `name_card_sipu.png`, and the PLAY button.
- The HUD includes HP.3 through HP.0, five grade cards, and the endterm clock. READY and KNOCKOUT are standalone banners. PAUSED and ENDTERM RESULTS are separate panels; the six grade stamps are separate sprites.
- The nine buttons have normal, hover, and pressed states on a shared 416 × 224 canvas. START uses three authored drawings. The other hover and pressed states retain the illustration and letterforms of their normal state.

## Opening comic

- `intro/manifest.json` lists the two 1920 × 1080 PNGs in reading order. Each page has three panels and is shown as a still.
- `intro/src/` contains the original editable SVG art and the OpenRaster (`.ora`) masters for the current painted pages. Captions, speech, and title lettering are separate layers in the painted masters; lettering on painted props stays with the panel art.
- The unrevealed-panel overlays are UI sprites, `comic_panel_cover` for half-width panels and `comic_panel_cover_wide` for full-width panels. Draw the selected cover to the exact panel rectangle and fade its opacity as that panel reveals.
- The original page 2 SVG embeds the released `hero/cursor/run_shoot_straight_0001.png` and `boss/stack/intro_0001.png` drawings for Sipu and Stack.
- `comic_skip_footer_textless` is a 900 × 50 alternative footer with a clear area for live Next/Skip prompts and a separate hold-progress groove centered at y=41 (x=75–825).
