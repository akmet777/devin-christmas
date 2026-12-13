# Crunch Before Christmas

A hand-drawn, 1930s-cartoon-style boss rush made in Godot. You play Sipu, a
computer science student with a CRT monitor for a head, who has one night to
hand in an endterm before Christmas. The subjects on campus come alive to stop
him, starting with Data Structures.

Play it in the browser: https://devinarcade.com/g/crunch-before-christmas
(best with a keyboard or a controller; there are no touch controls).

## Contents

- [The game](#the-game)
- [Controls](#controls)
- [Running locally](#running-locally)
- [Tests](#tests)
- [Builds](#builds)
  - [Web](#web)
  - [Devin Arcade](#devin-arcade)
  - [Nintendo Switch homebrew](#nintendo-switch-homebrew)
- [Repository layout](#repository-layout)
- [Art pipeline](#art-pipeline)
- [Credits and licenses](#credits-and-licenses)

## The game

Level 1-1 is a three-phase fight against Data Structures:

| Phase | Boss HP | Attacks |
| --- | --- | --- |
| Stack | 300 | LIFO floor binders and a high pink card; move out of the marked Overflow drop |
| Queue | 425 | FIFO porters, duckable Priority Parcels, and Low Freight to jump |
| Binary Tree | 500 | Seeds that split into two, then four; root bursts, a Branch Sweep, and a half-arena Rebalance stomp |

After PLAY you choose where to start (Stack, Queue or Binary Tree) and pick two
weapons on the loadout screen. Each weapon card shows its real projectile
flying its real pattern.

| Weapon | Pattern |
| --- | --- |
| Pen Shot | Fast, straight shots |
| Paper Spread | A five-pellet fan with mid range |
| Highlighter Homing | Leaves along your aim, then curves onto the target |
| Eraser Lob | A high arc that bounces twice along the floor |

Systems:

- **Exam deadline.** A 15:00 clock that only runs during combat. Retry keeps the
  remaining time unless it has run out.
- **Parry.** Jump, then press jump again in the air next to a pink projectile.
  A parry always wins over a hit in the same frame and gives a short guard.
- **Cards.** Damage and parries fill Super cards. One card buys an EX shot (it
  also clears small red projectiles) or the Ultimate beam (30 damage).
- **Grade.** Time, hits taken and parries give a letter grade at the end.

There is a two-page comic prologue before the title screen. It can be replayed
from the loadout screen.

## Controls

| Action | Keyboard | Xbox | PlayStation | Switch (homebrew) |
| --- | --- | --- | --- | --- |
| Move, aim, menus | WASD or arrow keys | Left stick or D-pad | Left stick or D-pad | Left stick or D-pad |
| Duck (on the ground) | S or Down | Down | Down | Down |
| Jump, air parry | Z or Space | A | Cross | A |
| Shoot | X or J | RT or X | R2 or Square | ZR or X |
| Dash, menu back | C or K | B | Circle | B |
| Aim lock (hold) | Shift | LT | L2 | ZL |
| Swap weapon | Q | LB | L1 | L |
| EX (1 card) | V or L | Y | Triangle | Y |
| Ultimate (1 card) | B | RB | R1 | R |
| Pause, resume | Esc or P | Menu | Options | + |
| Confirm | Enter, Space or Z | A or X | Cross or Square | A or X |
| Replay comic (loadout) | R | Y | Triangle | Y |
| Mute all audio | M | | | |
| Toggle film grain | F | | | |

In a browser, P (or Resume) leaves the pause screen, so Esc can exit fullscreen
without resuming the fight. Holding View (Xbox) or Create (PlayStation) for two
seconds shows the last button pressed, which helps when a controller is mapped
unusually. Controllers that a browser does not report as "standard" are mapped
to the standard layout by the game.

## Running locally

Requirements: [Godot 4.7.2](https://godotengine.org/) with the Compatibility
renderer (the project is set up for it).

1. Open the repository root in the Godot editor.
2. Press Play (F5). The main scene is `main.tscn`.

## Tests

The headless suite exercises combat timing, parries, weapons, menus and the
deadline. It prints the number of passed checks or lists the failures.

```sh
godot --headless --path . -s tests/level_1_1_test.gd
```

## Builds

Export templates for Godot 4.7.2 must be installed for the web build
(Editor > Manage Export Templates, or extract the official `.tpz` into
`~/Library/Application Support/Godot/export_templates/4.7.2.stable/` on macOS).

### Web

```sh
python3 package_arcade.py --godot /path/to/godot
python3 serve_web.py            # http://localhost:8080
```

`package_arcade.py` exports the `Web` preset to `build/web/`, copies the
loading logo, icon and thumbnail from `arcade/`, writes
`build/crunch-before-christmas-arcade.zip` and fails if the zip breaks the
Arcade's limits (50 MB zipped, 150 MB unpacked, 400 files). Use `--web` and
`--zip` to write somewhere else.

`serve_web.py` serves the export with gzip; `--port` changes the port and
`--compress-only` writes gzip sidecar files for a static host. WebAssembly must
be served as `application/wasm`.

The custom page shell is `web_shell.html`. It sizes the canvas to the frame at
the device pixel ratio (capped at 1080p), shows a full-frame "turn sideways"
screen on upright phones and tablets (the game pauses while it is shown), asks
for fullscreen on the first tap on touch devices, and keeps working when
fullscreen or the service worker is refused in a sandboxed frame.

### Devin Arcade

Before every upload, run the compatibility review in
`.agents/skills/arcade-compatibility/SKILL.md` (refresh it from
https://devinarcade.com/skills/arcade-compatibility/SKILL.md first; the
current version is 2). Then:

1. `python3 package_arcade.py --godot /path/to/godot`
2. With the Devin Arcade MCP server: `list_my_games` to find
   `crunch-before-christmas`, `upload_build`, then PUT the zip to the returned
   upload URL.
3. Test the PREVIEW link, then `submit_for_publication`.
4. Open the PUBLISHED page with an empty cache and confirm the new version is
   the one running.

Known review results for this build: the game is desktop or controller only
(touch-only phone rows fail by design), and `index.pck` is about 20 MB, above
the Arcade's 5 MB guideline, because the art and music are kept at full
quality.

### Nintendo Switch homebrew

This uses the unofficial Godot 4.7.2 Switch port
[DemoxDev/godot-switch-template](https://github.com/DemoxDev/godot-switch-template)
(devkitPro devkitA64, libnx and Mesa). It is experimental and not affiliated
with Nintendo or the Godot project.

1. Build the engine once with the port's `scripts/build.sh`. Its toolchain is
   an amd64 Docker image; on Apple Silicon set
   `DOCKER_DEFAULT_PLATFORM=linux/amd64`, enable Rosetta in Docker Desktop and
   use a low `JOBS` value. The output is
   `out/godot.switch.template_release.arm64`.
2. Export the game data with your editor:
   `godot --headless --path . --export-pack Web game.pck`
3. Pack the NRO. Build `nacptool` and `elf2nro` from
   [switchbrew/switch-tools](https://github.com/switchbrew/switch-tools)
   (`elf2nro` also needs `lz4.c` from [lz4](https://github.com/lz4/lz4)), then:

   ```sh
   mkdir -p romfs
   cp game.pck romfs/game.pck
   echo Crunch_Before_Christmas > romfs/app.id    # save folder on the SD card
   nacptool --create "Crunch Before Christmas" "Tibi" "2.0.0" app.nacp
   elf2nro godot.switch.template_release.arm64 "Crunch Before Christmas.nro" \
     --icon=icon.jpg --nacp=app.nacp --romfsdir=romfs
   ```

   `icon.jpg` must be a 256 x 256 JPEG; `arcade/icon.png` resized works.
4. Copy the `.nro` to `sdmc:/switch/` and start it from the Homebrew Menu in
   full-memory mode (hold R while launching any installed game, not from the
   Album).

The first launch shows a black screen while shaders compile, and output is
fixed at 1280 x 720. Settings and the engine log are written to
`sdmc:/switch/Crunch_Before_Christmas/`.

## Repository layout

| Path | Contents |
| --- | --- |
| `main.tscn`, `game.gd` | Game state, input, combat rules and timing |
| `studio.gd` | All drawing: menus, comic, arena, boss, HUD, effects |
| `hero_reel.gd` | Loads animation manifests into timed frame reels |
| `arcade_audio.gd` | Music crossfades, sound cues and volume settings |
| `film.gdshader` | Film grain and vignette overlay |
| `web_shell.html` | Page shell for the web export |
| `tests/` | Headless test suite |
| `assets/art/` | Hero, boss, FX, UI, arena and comic art with manifests |
| `assets/audio/` | Music and sound effects (see `CREDITS.md`) |
| `assets/fonts/` | Limelight and Alegreya Sans (SIL OFL) |
| `arcade/` | Arcade icon, thumbnail, loading logo and logo sources |
| `art_requests/prologue/` | Comic prompts, references, generated panels and the page builder |
| `package_arcade.py` | Web export and Arcade zip |
| `serve_web.py` | Local web server with gzip |
| `.agents/skills/` | Devin Arcade compatibility review |

The game runs its logic once per rendered frame in substeps of at most 1/60 s,
so motion stays smooth on high-refresh displays. Physics processing is off;
tests call `_physics_process` directly with fixed steps.

## Art pipeline

- `assets/art/README.md` documents canvas sizes, pivots, muzzles, hitboxes and
  timing for every sprite set. The game reads positions and timing from the
  `manifest.json` file in each folder, so art can be redrawn without code
  changes as long as the manifests are kept in step.
- Krita sources live next to the exports in each `src/` folder.
- The prologue pages are composed by `art_requests/prologue/build_pages.py`:
  it pastes `drop_results_here/panel_1` to `panel_5` into the page frames in
  `base/` and letters captions, panel numbers and sound effects. Rerun it after
  replacing a panel. `PROMPTS.md` holds the prompts and reference images used
  to generate the panels.
- `arcade/make_logos.py` builds the logo options from the character sheet;
  `arcade/icon.png` is option A.

## Credits and licenses

- Design and direction: Temuulen "Tibi" Norovpel. Built with Devin agents.
- Fonts: Limelight and Alegreya Sans, SIL Open Font License (texts in
  `assets/fonts/`).
- Audio: CC0 sound effects from Kenney and Juhani Junkala; music arranged from
  public-domain carols. Details in `assets/audio/CREDITS.md`.
- The Ultimate attack uses the Devin logo. It is not owned by this project and
  was shown to and accepted by the event organizer. This game is not an
  official Devin or Cognition product.
- ELTE is used as the setting; the game is not affiliated with the university.
