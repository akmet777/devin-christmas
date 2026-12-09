# Prologue comic: Gemini prompt pack

The prologue is two comic pages with three panels each. Generate **one image per
panel (panels 1–5)**, with **no text** except where a prompt asks for it. The game
adds the page frame, the "WINTER TALES" header, the panel numbers and all captions
on top, so lettering stays sharp and spelled right. Panel 6 is the title card,
built from the game's own logo, so it needs no generation.

## How to run it

1. Open a new Gemini chat (an image model such as Nano Banana Pro).
2. Attach the reference images listed for the panel from `refs/`.
3. Paste the **Style block** first, then the panel's prompt.
4. Pick the aspect ratio shown and the highest resolution offered.
5. Save the result into `drop_results_here/` as `panel_1.png` … `panel_5.png`.
   Extra takes are welcome (`panel_3_b.png`). I'll choose, crop and fit them.

If Gemini adds stray words, signatures or speech bubbles, regenerate, or tell me
and I'll paint them out.

---

## Style block (paste before every panel)

> 1930s rubber-hose cartoon comic panel, hand-inked with confident thick black
> outlines, flat vintage colours with soft paper grain and a light halftone
> texture, warm lamplight, cosy Christmas-in-winter mood. Muted retro palette:
> cream #F4EAD5, ink #1A1423, brick red #D9433F, navy #22305A, gold #FFD97A,
> pine green #3D6B4F. Match the drawing style of the attached old comic pages.
> **No text, no letters, no numbers, no speech bubbles, no captions, no
> signature, no watermark, no panel border, no frame.** Full-bleed illustration.
>
> The hero is **Sipu**, exactly as in the attached character sheet: a cheerful
> CS student whose head is a beige retro CRT computer monitor with a lime-green
> screen that shows a simple cartoon face (big black pie-cut eyes, wide toothy
> grin), a blue knit beanie with a cream pom-pom, a long red knitted scarf, thin
> black rubber-hose arms and legs, white four-finger cartoon gloves, big cream
> clown shoes, a brown leather satchel and a black USB cable tail. Keep his
> proportions, colours and face style the same in every panel.

---

## Panel 1: Asleep through finals week

- **Aspect ratio:** 21:9 (ultra-wide). It becomes a 1828×466 strip, so keep everything
  important in the **middle 60% of the height** with empty wall/floor above and below.
- **Attach:** `01_sipu_character_sheet.png`, `06_style_old_page_1.png`
- **Caption I'll add:** "December at ELTE. Sipu slept clear through finals week."

> Wide interior of a cosy student dorm room at night. On the left, a tall arched
> window shows a snowy university campus under a full moon and falling snow. On
> the right, Sipu is fast asleep slumped over a wooden desk, monitor-head resting
> on his arm, eyes shut in a peaceful curve, little "z" shapes drawn as simple
> curly doodles (not letters) floating up. A string of Christmas lights is
> tangled round his beanie. A desk lamp casts a warm cone of light; a stack of
> textbooks and a quill pen lie beside him. A wall calendar with every day crossed
> out in red, without readable words. Leave the lower-left corner calm and
> uncluttered (the caption goes there).

## Panel 2: The notice under the door

- **Aspect ratio:** 16:9. It becomes 906×456.
- **Attach:** `06_style_old_page_1.png`
- **Caption I'll add:** "Then a notice slid under the door…", with the notice text
  ("ENDTERM DUE BEFORE CHRISTMAS. NO SUBMISSION, NO WINTER BREAK. – The Dean")
  lettered onto the paper by me.

> Low, dramatic floor-level view of a wooden dorm door at night. A large official
> paper notice is sliding in through the gap under the door, tilted towards the
> viewer, with motion lines and a draught of snow flakes. **The paper is blank:
> plain cream paper with a thin red ruled border and a wax seal in one corner, no
> writing at all.** Long shadow from the hallway light. The paper fills the right
> two-thirds of the panel, large and flat enough to letter on.

## Panel 3: 23:59

- **Aspect ratio:** 16:9. It becomes 910×456.
- **Attach:** `01_sipu_character_sheet.png`, `06_style_old_page_1.png`
- **Text I'll add:** a burst bubble reading "OH, CRUMBS!"

> Close-up of Sipu jolting awake in panic, both gloved hands flung up, beanie
> pom-pom bouncing, his screen-face showing wide shocked eyes, a tiny open mouth
> and a sweat drop. Behind him, comic speed rays burst outward in warm orange and
> cream. On the right, a big retro red-digit alarm clock reads **23:59** (this is
> the only text allowed in the whole set; keep the digits large and correct).
> Leave empty space at the lower right for a speech burst I'll add.

## Panel 4: Into the storm

- **Aspect ratio:** 16:9. It becomes 906×506.
- **Attach:** `01_sipu_character_sheet.png`, `02_sipu_in_game_pose.png`, `07_style_old_page_2.png`
- **Caption I'll add:** "Bag in hand, he blasted into the snowstorm."

> Sipu bursts out of a dorm doorway into a howling snowstorm, mid-stride with a
> huge determined grin, one gloved finger pointing forward like a finger-gun, satchel
> swinging, scarf whipping behind him. The wooden door slams open with cartoon
> impact lines and a little puff of snow. Snowy pine trees and drifts outside,
> swirling wind lines. Keep the top-left corner calm (the caption goes there).

## Panel 5: The subjects come alive

- **Aspect ratio:** 16:9. It becomes 910×506.
- **Attach:** `03_boss_stack.png`, `04_boss_queue.png`, `05_boss_binary_tree.png`, `07_style_old_page_2.png`
- **Caption I'll add:** "But the subjects came alive to stop him. Data Structures was first in line."

> Night on a snowy university campus under a huge full moon. Three cartoon exam
> monsters march out towards the viewer, drawn exactly like the attached
> references: in front, **Stack**, a scowling tower of stacked cream-and-navy
> blocks with rubber-hose arms and white gloves and a pink scarf; behind him,
> **Queue** and **Binary Tree** as in their references, menacing but funny. Long
> blue moonlit shadows on the snow, a lit campus building behind them. Keep the
> top-left area calm (the caption goes there).

## Panel 6: Title card (no generation needed)

I'll build this from the game's logo. If you'd like a painted background behind it,
optionally generate:

- **Aspect ratio:** 21:9. It becomes 1828×424, so keep it calm through the middle.

> Rich deep-red vintage theatre-card background with a thin gold double border,
> gold sparkles and holly sprigs in the far left and right corners, soft paper
> grain. The centre is plain and empty. No text.
