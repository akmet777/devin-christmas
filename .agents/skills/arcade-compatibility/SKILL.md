---
name: arcade-compatibility
description: Check a browser game against every device, browser, screen size, input and player-frame condition it will meet on Devin Arcade, and fix what fails. Run it before publishing or updating a game on Devin Arcade.
---

# Devin Arcade compatibility review

Run this on a game before it is uploaded to Devin Arcade, and again before every update. A game that is already on the Arcade and has never had this review gets the whole review at its next update, not only the part that changed: most games published before this skill existed break at least one rule in it. The Arcade's publishing server only publishes; this review is what makes the game work for the people who open it. Do every section, fix what fails in the game's source, and rerun the section that failed. Do not change gameplay, art or story to pass a check unless the developer agrees.

Skill version: 2. The Arcade's publishing server reports the current version (`compatibility_skill_version` from `create_game`, and in its instructions). If it is higher than this number, fetch the skill again from `https://devinarcade.com/skills/arcade-compatibility/SKILL.md` and replace this file before you start.

Finish with the report in section 9. The developer approves publishing from that report and the preview link.

## 1. How the Arcade runs a game

Test under these conditions, not on a bare page. Most games that fail on the Arcade work fine when opened directly.

- The game is a static build: `index.html` at the top level of a zip, relative paths, no server, nothing loaded over `http://`.
- It runs inside an iframe on a separate address, with `sandbox="allow-scripts allow-pointer-lock allow-modals"` and `allow="fullscreen *; gamepad *; autoplay *; cross-origin-isolated *"`.
- The sandbox has no `allow-same-origin`, so the game has an opaque origin. Cookies and browser storage are not available to it. The Arcade gives the game a stand-in `localStorage` and `sessionStorage` that last only for the visit, and keeps Godot and Unity save folders between visits. Any other save that must last goes through the Arcade SDK (`Arcade.save`, `Arcade.load`; copy `https://devinarcade.com/sdk.js` into the build as `arcade-sdk.js`). Service workers are not available. The game cannot open pop-ups, navigate the page, submit forms or read anything outside its frame.
- The frame is anything from about 330x200 to 2560x1440 px, upright or sideways, and it resizes when the phone turns or fullscreen starts or ends. On a phone the game opens fullscreen.
- In fullscreen a round exit button sits over the top right corner. Keep the top right 52x52 px free of controls and text.

Build a local harness page that embeds the built game in an iframe with exactly the `sandbox` and `allow` values above, served from a different port than the game, and run every check below through it. After upload, repeat the critical ones on the PREVIEW link, which is the real player.

## 2. Devices and browsers

These are the devices most players use, grouped by the frame they give the game in fullscreen (CSS px, upright). Check every row. A row passes when the game passes sections 3 to 7 at that size, upright and sideways, in each browser listed.

| # | Device | Frame | Browsers |
|---|---|---|---|
| 1 | iPhone SE (2nd, 3rd gen) | 375x667 | Safari, Chrome |
| 2 | iPhone 13 mini | 375x812 | Safari, Chrome |
| 3 | iPhone 13, 14 | 390x844 | Safari, Chrome |
| 4 | iPhone 15, 16 | 393x852 | Safari, Chrome |
| 5 | iPhone 16 Pro, 17 | 402x874 | Safari, Chrome |
| 6 | iPhone 14 Plus, 15 Pro Max | 430x932 | Safari, Chrome |
| 7 | iPhone 16 Pro Max, 17 Pro Max | 440x956 | Safari, Chrome |
| 8 | Samsung Galaxy A15, A16 | 360x780 | Chrome, Samsung Internet |
| 9 | Samsung Galaxy A54, A55 | 360x800 | Chrome, Samsung Internet |
| 10 | Samsung Galaxy S23, S24 | 360x780 | Chrome, Samsung Internet |
| 11 | Samsung Galaxy S24 Ultra, S25 Ultra | 384x824 | Chrome, Samsung Internet |
| 12 | Samsung Galaxy Z Fold (open) | 768x884 | Chrome, Samsung Internet |
| 13 | Google Pixel 7, 8 | 412x915 | Chrome |
| 14 | Google Pixel 8a, 9 | 412x923 | Chrome |
| 15 | Xiaomi Redmi Note 13 | 393x873 | Chrome |
| 16 | Small Android phone | 320x640 | Chrome |
| 17 | iPad mini | 744x1133 | Safari |
| 18 | iPad (10th gen), iPad Air | 820x1180 | Safari, Chrome |
| 19 | iPad Pro 11" | 834x1194 | Safari |
| 20 | iPad Pro 13" | 1024x1366 | Safari |
| 21 | Samsung Galaxy Tab A, S | 800x1280 | Chrome, Samsung Internet |
| 22 | Amazon Fire HD 10 | 800x1280 | Silk (test in Chrome) |
| 23 | Laptop, 1366x768 | 1366x768 | Chrome, Edge, Firefox |
| 24 | MacBook Air 13" | 1440x900 | Safari, Chrome, Firefox |
| 25 | Windows laptop, scaled | 1536x864 | Chrome, Edge, Firefox |
| 26 | MacBook Pro 14" | 1512x982 | Safari, Chrome |
| 27 | Desktop, 1080p | 1920x1080 | Chrome, Edge, Firefox, Safari |
| 28 | Desktop, 1440p | 2560x1440 | Chrome, Edge, Firefox |
| 29 | Steam Deck | 1280x800 | Chrome, with gamepad |
| 30 | Chromebook | 1366x768 | Chrome, with touch |

Also check the Arcade's own page frames, where the game sits before fullscreen: 330x206 (phone page) and 980x560 (laptop page).

How to run them, most trustworthy first. Use the best one you have for each row and say in the report which one you used.

1. A real device.
2. The iOS Simulator (Safari, on a Mac) and an Android emulator (Chrome). These run the real browser engine and catch what desktop emulation misses.
3. Playwright with all three engines: Chromium, WebKit and Firefox, at each row's frame size, with touch and the device pixel ratio set for phone and tablet rows.
4. Chrome's phone emulation alone. This is the weakest: it is still desktop Chrome and does not behave like Safari.

Every Safari row needs WebKit at the least. A game checked only in Chrome is not checked. Chrome on iPhone and iPad uses Safari's engine, so those rows pass with Safari. No simulator shows a real phone's memory limits, heat or mobile network: say so in the report rather than claim those rows as proven.

## 3. Starts and plays

- From a cold load in the harness, the first screen appears and the game reaches gameplay. Play to a win or a game over, then restart.
- No errors in the browser console in Chromium, WebKit or Firefox. Read the console in each one; an error in only one browser is still a failure. The one exception is an error that comes from the engine and not from the game's code (section 7 names the known Godot one): confirm in a screenshot that the picture is right, then list the message in the report instead of failing the game on it.
- The main loop survives a browser API that is refused or missing. Wrap calls to `navigator.getGamepads()`, `localStorage`, `navigator.vibrate`, `requestFullscreen`, `screen.orientation.lock`, pointer lock, wake lock and the Web Audio API so that a thrown error or a rejected promise does not stop the loop. One unguarded call in the frame callback, before the next `requestAnimationFrame`, leaves the game black forever.
- Sound starts only after the player's first tap or key press, and the game plays without it if the browser refuses.
- Leaving the tab and coming back, locking the phone and unlocking it: the game pauses and resumes, and sound stops while hidden.

## 4. Fits every frame

At each frame in section 2, upright and sideways, on every screen of the game (title, menus, cut scenes, gameplay, pause, endings):

- Nothing is cut off, and every button, text and score is on screen.
- Nothing sits under the top right 52x52 px.
- Text is readable and tap targets are at least 44x44 px on phone rows. Measure, do not judge by eye: take a screenshot at the row's frame size and measure the smallest text and the smallest button on it. The smallest text is at least 12 CSS px tall on every row, phone, tablet and desktop. A menu drawn for a 1920x1080 window and scaled down to a phone fails this, and so does a phone layout shown small in the middle of a desktop frame.
- The game uses the frame. In each direction, what the player looks at and touches (the play area plus its controls and menus) covers at least 60% of the frame's area. Measure it in the same screenshots. A sideways game held upright that plays in the middle third of the screen fails: lay it out again for that direction, or, if the game truly cannot be played that way, show a turn-the-phone screen that fills the frame. Empty bars around a fixed-shape picture are fine only while this number holds.
- The game scales to the frame it is given. It never assumes a fixed size or orientation, and it does not ask the player to rotate when it could lay out for both.
- Resize the frame in the middle of a game, and turn the phone mid-game: the layout follows without a reload and without losing the game state.
- The page has `<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">`, and the game uses `env(safe-area-inset-*)` so nothing sits under a notch or the home bar.
- Size from the frame (`window.innerWidth`, `innerHeight`, or a ResizeObserver), not from `screen.width` or `100vh`.
- The canvas is sharp at device pixel ratios 1, 2 and 3, and its backing size is capped so a 3x phone is not drawing a 4K canvas.

## 5. Controls

- Decide what the game is built for and say it. Most Arcade plays are on phones, so the default is that the game plays fully by touch on the phone rows. If it is built for a mouse and a large screen (a management or strategy game with many small buttons, hover tips, right click or keyboard shortcuts) and a touch layout is out of scope, do not pass the phone rows: mark them failed in the report with the reason, ask the developer whether to build a touch layout or ship as a desktop game, and if it ships as a desktop game put "Best on desktop" in the first line of the description and in the controls text. Never report a desktop-only game as working on phones.
- Every action works by touch alone, and by mouse and keyboard alone. A game that needs a keyboard shows on-screen controls when there is none.
- Touch: no page scroll, pull to refresh, pinch zoom, double-tap zoom, text selection or long-press menu while playing (`touch-action: none` on the play area, `user-select: none`, `preventDefault` on the touch events the game uses). Two fingers at once work where the game needs them.
- Keyboard: arrow keys and Space do not scroll the frame. Keys work after a click into the game and after returning from another tab.
- Gamepad, if the game supports one: an Xbox, PlayStation and Switch Pro controller each work, in Chrome and in Safari, connected before the game starts and plugged in mid-game. Use the standard mapping and do not assume a button count. The game is fully playable without one.
- Gamepad, always: every `navigator.getGamepads()` call is inside `try`/`catch` and treats a failure as no gamepad. Safari has refused this call inside frames, and games that polled it unguarded did not start.
- Pointer lock and fullscreen requests are made from a tap or key press, and the game works when they are refused.

## 6. Fast and light on a phone

- The first screen appears after loading only what it needs, with a loading bar while the rest arrives. Load art per level, not all at once.
- Aim for under 10 MB to first play.
- Run the game once from an empty cache with the network throttled to 4 Mbps (Chrome DevTools, or Playwright with a throttled CDP session). Something the game drew, a loading bar or the first screen, is visible within 3 seconds, and the bar keeps moving until the game can be played. Write the time to the first screen and the time to first play in the report. A game that took 42 seconds to start on that connection showed players a black frame the whole time.
- No image larger than 4096 px on a side. Keep all images loaded at once under about 128 MB of memory: width x height x 4 bytes each, whatever the file size. Phones reload a page that goes over, and the player sees a black screen. Split big sprite sheets and free art the current level does not use.
- Holds 30 frames a second or better with Chrome's CPU throttle at 4x.
- Play for five minutes and watch memory: it levels off instead of climbing.
- At most 50 MB zipped, 150 MB unpacked, 50 MB per file and 400 files. Only the built game: no source, `node_modules` or source maps.

## 7. Inside the frame

Run these in the harness, then again on the PREVIEW link:

- The game starts with the sandbox on. Nothing depends on cookies, IndexedDB, a service worker, `window.top`, `window.parent` (other than the Arcade SDK), `document.domain`, pop-ups, `window.open`, form posts or links that leave the frame.
- Progress that should last is saved with `Arcade.save` and read with `Arcade.load` (Godot `user://` and Unity `PlayerPrefs` are kept for you), and the game starts cleanly when there is no save.
- Prove saves last. On the PREVIEW link: play until the game saves something (a level reached, a high score, a setting), close the tab, open the PREVIEW link again in a new tab and press Play. The progress is there. Then list everything the game stores (search the source for `localStorage`, `sessionStorage`, `indexedDB` and cookies) and confirm each thing that should last goes through `Arcade.save`. Plain `localStorage` works during the visit and is empty on the next one, so a game that only uses it passes every other check and still loses the player's progress. Write in the report what was saved and that it came back.
- Every file path is relative (`./assets/x.png`), and file name case matches exactly: the Arcade's file server is case sensitive.
- No requests to other sites: no CDN scripts, web fonts, analytics or remote APIs. Bundle everything into the build.
- Unity: WebGL build with Decompression Fallback off and multithreading off.

### Godot games

- Web export with Thread Support off.
- Size: the engine file (`index.wasm`) is 7 to 9.5 MB to download before any of the game arrives, so a Godot game cannot meet "under 10 MB to first play" in section 6. Its budget is the engine plus at most 5 MB of game data (`index.pck`), and the 4 Mbps run still applies. A `.pck` over 5 MB needs work: it is already packed and barely shrinks in transit, so every MB is about two more seconds on a phone connection. Export only the resources the game uses, import textures as lossy or at a lower size, use Ogg Vorbis for music and short WAV only for effects, and leave out anything the web build does not show. Write the size of `index.wasm` and `index.pck` in the report.
- Loading screen: do not ship the stock Godot logo and bar. Set the game's own image in Project Settings, Application, Boot Splash, and its own background colour, so the first thing a player sees belongs to the game. The bar must still move while the engine and the data load.
- Layout: set the stretch mode and aspect (Project Settings, Display, Window, Stretch) so the game fills an upright phone and a sideways one, then run the text and frame measurements in section 4. A desktop-sized project scaled down to a phone gives buttons a few px tall.
- Saves: `user://` is kept between visits, up to about 150 KB. Run the save test above all the same.
- Known message: Godot's renderer logs `WebGL: INVALID_OPERATION: Read and write color attachments cannot be the same image` many times in WebKit under Playwright. It comes from the engine, not the game. Check a WebKit screenshot of gameplay against a Chromium one; if the picture matches, list the message in the report and move on. If the WebKit picture is wrong or black, that is a failure.

## 8. Listing and rules

- Look at every piece of art at full size before it ships: each cut scene and story page, each character portrait, the title screen and the endings. Open the image files themselves, not only the running game, and check faces, eyes, hands and text for drawing errors (extra or missing eyes, smeared features, garbled letters). Do this again for any art that changed in an update. List what you looked at in the report.

- `thumbnail.png` (or .jpg, .webp) at the top level: a real gameplay screenshot, or cover art in the game's own style showing what is actually in the game. The Arcade uses this one file everywhere and crops it to fit, it does not make other sizes: 4:3 on catalog tiles, 16:10 on the featured poster, and about 1.91:1 as the image in link previews on X, Slack, Discord and iMessage. Make it 1280x800 px, under 500 KB, with the subject and any title in the middle so it survives all three crops. Crop a copy to 4:3 and to 1200x630 and look at both before uploading.
- `icon.png` at the top level: square, 512x512, in the game's style, no transparency and no text. It is the icon on a player's home screen when they add the game. Phones round or mask the corners, so keep the subject inside the middle 80% and fill the whole square with background. Shrink it to 60x60 and check it still reads.
- Link preview: on the PREVIEW page, and again on the game page once published, confirm `og:image` and `twitter:image` point to the game's thumbnail and that the title and description read well cut to one line and two lines.
- The title, description and controls text describe this build accurately.
- Read the code as well as playing it: no real money (gambling, crypto, deposits, paid upsells); no collecting player data, tracking or fake sign-in; no obfuscated code; no pornography or explicit sexual content; no harassment of real people; no copy of a commercial game or another company's brand; no claim to be an official Cognition or Devin product. The Arcade reviews every build for the same things and holds one that fails.

## 9. Report, then publish

Write a short report for the developer:

- What failed, on which device row and browser, and what you changed.
- A table of the 30 rows with pass or fail and how each was run (real device, simulator, Playwright engine, or Chrome emulation).
- Time to the first screen and to first play at 4 Mbps, and for a Godot game the size of `index.wasm` and `index.pck`.
- The smallest text and the smallest button in px, and the share of the frame the game uses, on one phone row upright, one phone row sideways and one desktop row.
- What the game saves, and that it came back after closing and reopening the PREVIEW link.
- Whether the game is for phones and desktop, or desktop only, and which rows failed because of that.
- Console messages you listed instead of failing, and why.
- The art you reviewed at full size.
- Anything you could not check, named plainly.
- A screenshot of the game at one phone, one tablet and one desktop frame, plus the thumbnail at its 4:3 and 1200x630 crops and the icon at 60x60.

Then publish with the Devin Arcade MCP server: `create_game` (new games only), `upload_build`, `create_preview`, open the PREVIEW link and repeat sections 3 and 7 there, show the developer the preview and this report, and call `submit_for_publication` once they say yes.

Publishing is not done when the call returns. Open the PUBLISHED page it gives you in a fresh browser with an empty cache, press Play, and confirm the version running is the one you just uploaded: the change you made is visible, and the game starts and plays as it did on the preview. A change that is merged in the repo is not live until this check passes. Tell the developer the PUBLISHED link and what you confirmed there. If the old version still shows, check `get_build_status`, and do not report the update as live.
