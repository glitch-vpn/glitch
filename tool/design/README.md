# Design tools

Tools for the Claude Design pages in `design/`, run from the repository's root. They read the pages
from disk in headless Chrome with no server, and find the repository from their own location. Chrome
is `$CHROME` when set, else the standard install; one headless Chrome runs at a time, because every
tool takes the same `Local\xp-headless-chrome` lock. Output goes to the folder named by `-OutDir` /
`--out-dir`, else to `glitch-design-shots` in the system's temp folder, never into the repository.

| Tool | What it does | How to run it |
|---|---|---|
| `shot.ps1` | Screenshots a page, or one spec card or screen through `xp-preview.html`; `-Scrollbars` shows overflow, `-Scale 2` renders at 2× | `tool/design/shot.ps1 -Query "screen=AS1&w=900&h=730&r=16&theme=dark" -Out as1.png -Width 960 -Height 790`, or a view at a card: `-Page index.html -Query "theme=dark&zoom=1#F12"`; at a frame: `-Page index.html -Query "theme=dark&zoom=1#TV19"` (headless lands it a few pixels above the top of the pane) |
| `xp-preview.html` | Renders one Cross-platform spec (`?spec=K3`) or screen (`?screen=AS1&w=&h=&r=`) alone, in `&theme=`, on `design/tokens.css` and the scripts of `design/cross-platform/registry.json` | through `shot.ps1 -Query` |
| `live-shot.ps1` | Real-time screenshots over CDP, for CSS animations virtual time does not step | `tool/design/live-shot.ps1 -File <page.html> -Out live -Count 6 -EveryMs 400` |
| `cardshot.py` | Screenshots cards of a view side by side, cloned out in one theme — a clone loses a frame's scroll position, so a scrolled frame goes through `shot.ps1`; `--scale 2` renders at 2× | `python -I tool/design/cardshot.py "index.html#kit" F12,F13 dark f12.png 1700 1400` |
| `serve.py` | Serves the design pages and PNGs from `test/golden/goldens/` on loopback. Caching is disabled so changes to designs and goldens show on reload. | `python -I tool/design/serve.py [port]`, then `http://127.0.0.1:8780/`, the design's start (`design/index.html`). An id after `#` opens that card or frame (`/#TV19`). |
| `probe_page.py` | Probes the views, one area at a time: the cards and frames each draws, missing icons in any of them, separator glyphs and sideways scrollers inside the frames, cards or frames that failed to draw; prints JSON with `clean`, and exits 1 when it is false | `python -I tool/design/probe_page.py [area ...]` |
| `compare.py` | Compares two folders of renders PNG by PNG in RGB; with `--base2`, a second render of the base, it masks the pixels the two base renders disagree on (the mascot's moving art), `--grow N` widening the mask; prints per changed render the pixel count, the box and the largest channel difference, and with `--out` writes a crop of each: base, change, and the difference amplified, masked pixels in blue | `python -I tool/design/compare.py before after --base2 before2 --grow 8 --out crops` |
| `design_index.py` | Writes `docs/map/design-index.md` with the locations and references of cards, frames, components and flow steps. Writes `design/views/index.json` with the scripts each area uses and the app goldens linked to each frame. Reads the flows through headless Chrome. | `python -I tool/design/design_index.py` |
| `cards/apply.py` | Writes the UI-kit's generated cards (`f6.py`, `f12.py`–`f20.py`, on `common.py`, `desk.py`, `keyframes.py`) as JSX into their files in `design/ui-kit/` (`jsx.py` converts the markup), and their `ct-` keyframes into `design/tokens.css`; idempotent | `python -I tool/design/cards/apply.py F6 F12 F13 F14 F15 F16 F17 F18 F19 F20` |
| `chrome.ps1`, `chrome.py` | What the tools share: the folders, finding Chrome, the lock, the output folder | dot-sourced or imported |

`cards/apply.py` rewrites `design/tokens.css` and `design/ui-kit/`; `git diff design/` shows what it changed.
