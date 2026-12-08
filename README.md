# devin-christmas
Christmas video game built with Godot

Open the repository root in Godot 4.7.2 to play locally. To export and serve
the browser build with gzip compression:

```sh
mkdir -p build/web
godot --headless --path . --export-release Web build/web/index.html
python3 serve_web.py
```

Visit http://localhost:8080/. If you already have a server on that port, use
`python3 serve_web.py --port 8081`. A static host can serve the ordinary export
or negotiate gzip with the sidecar files from `python3 serve_web.py --compress-only`;
WebAssembly must be served as `application/wasm`.

On a phone, pair your Bluetooth controller before opening the link, rotate to
landscape, then tap **Tap to play** to focus the game and request fullscreen.
If the browser does not allow fullscreen, the game stays playable inline.

After PLAY, pick where to start Level 1–1: Stack (all three bosses), Queue
(Queue and Binary Tree), or Binary Tree (final boss only). Their HP is
300, 425 and 500, respectively.

The deadline only counts during active combat. Retry uses the existing clock
unless it expired. **Restart Exam** keeps the phase and weapons but resets the
deadline to 15:00. In a browser, press **P** or choose **Resume** to leave Intermission so **Esc** can exit fullscreen
without resuming the fight. Use Up/Down to navigate Intermission, then
Left/Right to adjust the selected volume slider, or drag either with the mouse.
**M** toggles all audio. The one-card Ultimate roots Sipu for a half-second
wind-up and deals 30 damage on contact; one-card EX shots are immediate and
can clear small red projectiles. Use Enter, Space or Z to confirm on keyboard.

| Action | Xbox | PlayStation |
| --- | --- | --- |
| Move / aim / navigate menus | Left stick or D-pad | Left stick or D-pad |
| Duck (grounded, aim lock off) | Down | Down |
| Jump / airborne parry | A | Cross |
| Shoot | RT or X | R2 or Square |
| Dash / menu back | B | Circle |
| Aim lock (hold) | LT | L2 |
| Weapon swap | LB | L1 |
| EX (1 card) | Y | Triangle |
| Ultimate (1 card) | RB | R1 |
| Pause / resume | Menu | Options |
| Confirm menu selection | A or X | Cross or Square |
| Comic advance / hold to skip | A or X | Cross or Square |
| Comic immediate skip | B or Menu | Circle or Options |
| Replay comic from loadout | Y | Triangle |

If a controller button doesn't respond as expected, hold **View** (Xbox) or
**Create/Share** (PlayStation) for two seconds to toggle the last-button display.
