# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Probes the design's views from disk, one area at a time: the cards and frames each view draws, the icons the font
# lacks (data-missing) in any card or frame, separator glyphs and sideways scrollers inside the frames, and any card or
# frame that failed to draw. Prints one JSON line; an area's entry lists only what it found. Exits 1 when any did.
#   python -I tool/design/probe_page.py [area ...]

import html
import io
import json
import os
import re
import sys
import tempfile
import uuid

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import chrome  # noqa: E402

VIEWS = os.path.join(chrome.DESIGN, 'index.html')
AREA_ID = re.compile(r"^ {4}id: '([a-z][a-z0-9-]*)',\r?$", re.M)

# A view draws a frame once it nears the screen, which headless Chrome under virtual time does not report as the
# pane scrolls; the probe tells every frame it is in sight, so all of them draw.
IN_SIGHT = r"""<script>
window.IntersectionObserver = function (report) {
  this.observe = function (target) { setTimeout(function () { report([{ isIntersecting: true, target: target }]); }, 0); };
  this.disconnect = function () {};
  this.unobserve = function () {};
};
</script>"""
# The probe reads the view once its frames have drawn; Chrome's virtual time runs past that.
PROBE_AFTER_MS = 25000
VIRTUAL_TIME_MS = PROBE_AFTER_MS + 12000
PROBE = r"""<script>
setTimeout(function () {
  var frames = [].slice.call(document.querySelectorAll('[data-frame]'));
  var cards = [].slice.call(document.querySelectorAll('[id]')).filter(function (node) { return /^[KSF]\d+$/.test(node.id); });
  var separators = [], sideways = [];
  frames.forEach(function (frame) {
    var id = frame.getAttribute('data-frame');
    frame.querySelectorAll('*').forEach(function (element) {
      if (element.children.length === 0 && /[•·|]/.test(element.textContent)) separators.push(id + ': ' + element.textContent.trim().slice(0, 40));
      var style = getComputedStyle(element);
      if (element.scrollWidth > element.clientWidth + 1 && (style.overflowX === 'auto' || style.overflowX === 'scroll')) sideways.push(id);
    });
  });
  var missing = [].slice.call(document.querySelectorAll('[data-missing]')).map(function (icon) {
    var holder = icon.closest('[data-frame],[id]');
    return (holder ? (holder.getAttribute('data-frame') || holder.id) : '?') + ':' + icon.getAttribute('name');
  });
  var failed = [].slice.call(document.querySelectorAll('[data-render-error]')).map(function (node) { return node.textContent.slice(0, 120); });
  if (!document.getElementById('view')) failed.push('view: ' + document.getElementById('root').textContent.slice(0, 300));
  document.title = JSON.stringify({
    frames: frames.length,
    undrawn: frames.filter(function (frame) { return !frame.firstElementChild; }).map(function (frame) { return frame.getAttribute('data-frame'); }),
    cards: cards.length, missing: Array.from(new Set(missing)), separators: separators.slice(0, 12), separatorCount: separators.length,
    sideways: Array.from(new Set(sideways)).slice(0, 12), failed: failed,
  });
}, %d);
</script>"""


def area_ids():
    return AREA_ID.findall(io.open(os.path.join(chrome.DESIGN, 'views', 'areas.js'), encoding='utf-8').read())


def probe(area):
    source = io.open(VIEWS, encoding='utf-8').read()
    source = chrome.with_base(source, chrome.DESIGN)
    source = source.replace('</head>', IN_SIGHT + '\n</head>', 1).replace('</body>', PROBE % PROBE_AFTER_MS + '\n</body>', 1)
    page = os.path.join(tempfile.gettempdir(), 'glitch-probe-' + uuid.uuid4().hex + '.html')
    io.open(page, 'w', encoding='utf-8').write(source)
    try:
        result = chrome.run_headless(['--window-size=1600,1000', '--virtual-time-budget=%d' % VIRTUAL_TIME_MS, '--dump-dom',
                                      chrome.file_url(page) + '?theme=dark&zoom=1#' + area], timeout=600)
    finally:
        os.remove(page)
    match = re.search(r'<title>(\{.*?\})</title>', result.stdout.decode('utf-8', 'replace'), re.S)
    return json.loads(html.unescape(match.group(1))) if match else {'failed': ['no result: the view did not finish']}


def main():
    areas = sys.argv[1:] or area_ids()
    report = {}
    clean = True
    for area in areas:
        found = probe(area)
        problems = {key: value for key, value in found.items()
                    if key in ('undrawn', 'missing', 'separators', 'sideways', 'failed') and value}
        clean = clean and not problems
        report[area] = {'frames': found.get('frames', 0), 'cards': found.get('cards', 0), **problems}
    sys.stdout.reconfigure(encoding='utf-8')
    print(json.dumps({'clean': clean, 'areas': report}, ensure_ascii=False))
    return 0 if clean else 1


if __name__ == '__main__':
    sys.exit(main())
