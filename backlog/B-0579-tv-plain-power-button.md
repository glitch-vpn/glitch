# B-0579: Reduce motion: a still wordmark and a power button, switched in Interface, on by itself on weak hardware

Domain: app-ui, design
Kind: idea
Weight: gets in the way
Found: 2026-11-25, the person, after B-0578's measurement on the Mi TV Stick
Related: B-0578, B-0575, B-0469, B-0580

## What happens

On the TV, Connect is the mascot (K32, K33), and with the focus on it the visor's frame cycle asks for a
frame every vsync. On the Mi TV Stick each of those frames costs a whole-page raster of about 33 ms
(B-0578), so the cycle plays at half rate and a key press waits behind it.

## What should happen

Try the concept other VPN apps use on the TV: a plain icon button with the power glyph as Connect, in
place of the animated mascot. The person, 2026-11-25: decide from the device's own resources and frame
rate, not for every TV — a device that keeps up keeps the mascot.

The TV's wordmark goes with it. B-0575 stopped it on every TV; the person, 2026-11-25: that was a
mistake, since its own drawing is not the cost (B-0578). It runs again on every TV until this card
decides where it stands still (on the devices that get the power button); the return is B-0580.

## How to see it

Home on the Mi TV Stick (serial 26919800005961273), focus on Connect; compare with the phone or a faster
Android TV.

## Notes

To settle in the design first: the power button's frames and states on K33 (idle, focused, connecting,
connected), and what measure of the device picks it — RAM and the ABI known at start, or the frame
times the app measures while running, and whether a choice made once is kept. B-0578's routes may make
the stick fast enough that this is not needed.

## Decided, 2026-11-30 (the person)

Take it now, wider than the TV: a light look the person can switch on any device, and that turns
itself on for weak hardware. On the person's own Google TV the app runs as well as on a phone; the
light look is for budget devices like the stick, where the wordmark's glitch and the mascot hold the
frame rate down.

- **A still wordmark.** The GLITCH wordmark drawn as one captured frame of its glitch, slices
  included — not the clean logo — and never animated.
- **A power button in place of the mascot.** An icon button with the power glyph is Connect: its
  states (idle, connecting, connected, error) say what the mascot's do, and the TV's focus is the
  shell's usual focus mark.
- **Every shell.** Phone, desktop, TV and tablet can use it.
- **A toggle in Settings › Interface.** It turns the light look on and off.
- **On by itself on weak hardware.** Until the person touches the toggle, the app decides from the
  device (memory, the CPU's architecture, Android's own low-RAM flag); once touched, the person's
  choice holds.

## Card

Goal: Reduce motion — a still glitch frame of the wordmark and a power button in place of the mascot —
that the person switches in Settings › Interface on any shell, and that is on by itself on weak
hardware until the person chooses.
Out of scope: the TV's focus style (B-0592) and the TV's settings layout (B-0593); the stick's
whole-page raster (B-0578); removing the mascot from the full look.
Domains: design — the still wordmark's frame, the power button as Connect in its four states on every
shell, the Interface row; copy — the toggle's label and line; data — the stored choice (unset, on, off)
beside the interface scale in the preferences, with a migration; platform — what the device reports
(Android's `ActivityManager.isLowRamDevice` and total memory; Windows reports nothing
and stays full); app-ui — the wordmark and Connect read Reduce motion wherever they are drawn.
Contract: one provider says whether Reduce motion is on: the person's stored choice when set,
otherwise the device's verdict. The wordmark (`GlitchAnimator` in the top bar and `tv_lead_head`) and
Connect (`ConnectButton` on Home, on every shell) read it; nothing else decides it.
Design: K4/K9 for the wordmark, F4 and K32/K33 for Connect, K14 for the Interface row — the frames the
designer draws for this card, marked as proposals until the person approves.
Copy: the toggle's label and one line, approved by the person in English and Russian.
Flows: AF-01/shells; walked on the stick (on by itself), the phone and Windows (off by default, the
toggle switching it live).
Done when: design approved; copy approved; `flutter analyze` clean; `dart run tool/areas.dart --check`;
the schema dumped and its migration tested; the tests the areas tool lists, goldens of Reduce motion
on each shell tagged with their frames; the walk, with the stick's frame rate on Home measured before
and after.
Base: oss at the tip when each part starts.

## The person on the first frames, 2026-11-30

- The still wordmark (q26): none of A, B, C; B does not read at all. More candidates are needed, or
  another way to choose — a page where the person scrubs the glitch and picks the frame themselves.
- The power button (q27): redo. It looks cheap; not "average" — it should be striking. The loader
  sits badly with four bars: three. (The person's note continued past what was saved.)
- The Interface toggle (q28): approved as drawn — one toggle, no Auto choice, the device decides until
  the person touches it. The copywriter writes its words.

## Copy approved, 2026-11-30

| key | EN | RU |
|---|---|---|
| `settings.reduceMotion.title` | Reduce motion | Меньше анимации |
| `settings.reduceMotion.description` | Still logo, power button instead of the mascot | Неподвижный логотип, кнопка вместо маскота |
| `accessibility.connect` | Connect | Подключиться |
| `accessibility.disconnect` | Disconnect | Отключиться |
| `accessibility.retry` | Retry | Повторить |
| `accessibility.connecting` | Connecting | Подключение |

The term for `docs/map/copy.md`: Reduce motion («Меньше анимации») is the toggle for the still wordmark
and the power button; never «Simple mode», «Lite», «Light mode» or «Performance mode» — «Simple» reads as
the Standard / Advanced interface mode, «Light» is the themes' word. The title was first approved as
Simple mode («Простой режим») and renamed by the person (q33, below).

## The second round of frames, 2026-11-30

- **The still wordmark.** `design/logo-stills.html` (77d70961) steps the wordmark's own glitch and
  lets the person scrub it and pick a frame by eye. The person named step 2201 the best one, and K40
  holds it (16a150fc): one `LOGO_STILL` record with four slices and no colour split. K40 stays a
  proposal until the whole look is approved.
- **The power button.** K41 (e52c9d85) draws six looks side by side in the four states on the phone,
  the TV and the desktop: Prism, Orbit, Slice, Visor, Screen, Signal. None asks for a frame at rest;
  each uses F1's three-bar loader. Looks A–E need a bare power glyph (`power_settings_new`) through
  icons-sync; Signal uses the font's `power_settings_circle`. Open with the person: which look, and
  whether Orbit's comet turns all the time (q30); whether the loader steps at about 9 fps in Simple
  mode (q31).

## Parts

1. **copy** — the approved keys in all six locales and the term in `docs/map/copy.md` (copywriter).
2. **data and platform** — the decision, with no UI:
   - the stored choice: a nullable `reduceMotion` beside `interfaceScale` in the preferences table
     (null is unset), the schema bumped with its migration and the dumps, and
     `SettingsRepository.setReduceMotion(bool)`;
   - the device's verdict from Android over an existing channel: `ActivityManager.isLowRamDevice`,
     total memory. On when the low-RAM flag is set or total memory is under 1.5 GiB. The CPU's
     architecture is not read: many TVs that run well have a 32-bit userspace. Windows reports
     nothing and stays off. The stick reads `ro.config.low_ram` true, 32-bit only and 982 MiB;
   - one provider, `reduceMotionProvider`, that is the stored choice when set and the verdict otherwise.
3. **app-ui** — the Interface toggle (K14, NS16, NM51, TV93), the still wordmark painted from K40's
   `LOGO_STILL` numbers wherever `GlitchAnimator` draws it, after parts 1 and 2.
4. **app-ui** — the power button in place of the mascot on every shell, after the person settles the
   connecting state (q34).

## The person's choice, 2026-11-30

- The power button is K41's **B · Orbit** (q30): a comet on a conic-gradient ring that closes in the
  four brand colours when connected, and turns only while connecting, in 16 steps per 1.6 s. Not the
  always-turning option.
- In Simple mode F1's three-bar loader moves in steps, about 9 fps (q31); outside it the loader stays
  smooth.
- Orbit's comet shows only while connecting (the person, on the coordinator's proposal): a still comet
  at idle or on error read as progress stuck partway. Idle is an empty dim orbit with the blue glyph;
  error is a closed pink ring with one break; connected stays the ring closed in the four brand
  colours.

## The person on the whole set, 2026-11-30

- **Approved (q32):** K40 and the frames of every shell — SM27–SM30, SS19–SS22, SP14–SP17, TV87–TV92,
  TB20–TB23, NS16, NM51, TV93 — with one question on connecting: since the comet already turns, should
  the loader leave the button, the power glyph stay, and the comet be the only indicator? The designer
  draws that; the person confirms or keeps the loader (q34).
- **The name is Reduce motion (q33),** «Меньше анимации»: «Простой режим» stood two rows from the
  Interface row «Режим: Стандартный / Расширенный» and read as a third interface mode. The keys, the
  term, the column, the provider and the design's names follow.

## Progress, 2026-11-30

- Parts 1–3 are on oss: the copy (16b203d9, renamed in 3c87541c), the decision (8ff09809, c1d58b95,
  5d428c12), the toggle (d35a21f1) and the still wordmark (19b42b7d). Walked: on the stick Reduce motion
  is on by itself and the wordmark holds still, with the toggle left untouched so its choice stays unset
  for the final walk; on Windows it is off by default and the toggle switches the wordmark live both
  ways. The phone was not walked.
- The design marks the set approved, all but the connecting frames (SM28, SS20, SP15, TV88, TB21) and
  K40, which wait on q34.

## The person on connecting and the system's animations, 2026-11-30

- **Connecting (q34, answered in the session):** the glyph stays, in `warning-mark`, and the comet alone
  shows progress. It turns smoothly, not in steps: «16 steps in 1.6 s is 10 frames a second» read as
  jerky and cheap. On the stick it runs at what its 33 ms frame allows until B-0578 lands.
- **F1's loader turns smoothly in Reduce motion too,** replacing the stepped loader of q31: nothing in
  Reduce motion jerks; there is simply less that moves.
- **The system's animations (q35):** Reduce motion is also on by itself when the system has animations
  off, until the person touches the toggle; the person's choice still wins.

## Progress, later on 2026-11-30

- Part 4 is on oss: the bare power glyph (7cde213b), the Orbit power button (63c6194c), Connect on
  every Home under Reduce motion (15d6282e) and its golden tags (8fff1fb2); the comet turns smoothly
  in a layer that repaints nothing. The system's animations turn Reduce motion on by itself too
  (59873a62); what Windows and Android report for that flag is checked in the final walk. The whole
  suite passed at the merge (7167 tests).
- B-0578's measurement found the stick at 60 fps with one comet on Home; the 33 ms frames did not
  come back, and the comet is drawn as one shaded arc, the cheap shape. The person chose to stay on
  Impeller rather than Skia's deprecated opt-out.
- Left: B-0597 (Connect as one control with interchangeable looks) lands first, then the final walk on
  the stick, the phone and Windows with the stick's Home frame rate measured.

## Done

On oss: the copy (16b203d9, 3c87541c), the decision and its system-animations trigger (8ff09809, c1d58b95,
5d428c12, 59873a62, and on Windows 515c122e, b51e8c21, 843a0de6, since Flutter's Windows embedder ignores
the «Animation effects» switch), the toggle (d35a21f1), the still wordmark (19b42b7d), the power button
(7cde213b, 63c6194c, 15d6282e, 8fff1fb2), and Connect as one control with interchangeable looks (B-0597).
The whole suite passed at each merge, last at 7181 tests.

Walked at b025d24d (the same code as oss but for a regenerated doc comment): on the stick Reduce motion
is on by itself with the choice unset, and connect and disconnect work; on the phone it is off by
default, comes on live when the system's transition animation scale is 0, and once the person chooses,
the system's setting no longer changes it; on Windows the Orbit shows in simple and advanced with hover
and keyboard focus, and a probe build saw the «Animation effects» switch at start and live both ways.

Home on the stick (profile build, Impeller GLES), against B-0578's mascot of the same day:

| | the mascot | Reduce motion |
|---|---|---|
| idle | 60 fps, the visor's cycle | no frames |
| connecting | — | about 26 fps at about 25 ms, for the second a connect lasts there |
| connected | 53 fps, the live mascot | bursts of 60 fps at 16.5 ms for the marquee and timer, else none |

Found on the way: B-0595, B-0596, B-0598.

## Cost

Four parts and a refactor across two days: about a dozen builders, designers and copywriter runs, two
reviewers per part with re-checks, three live walks and the stick's raster measurement (B-0578), and
five full-suite merge checks.
