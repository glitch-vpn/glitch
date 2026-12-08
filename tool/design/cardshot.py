# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Screenshots cards of a design page side by side, cloned out of the page in one theme.
#   python tool/design/cardshot.py <page> <id>[,<id>...] <theme> <out.png> <width> <height> [--scale 2] [--out-dir <folder>]
# <page> is a path, or a page name inside design/, with the address after # that opens the view holding the cards
# ("index.html#kit" for the UI-kit's, "index.html#cards" for every K-card). <out.png> lands in --out-dir, or in
# glitch-design-shots under the system's temp folder.

import argparse
import io
import os
import sys
import tempfile
import uuid

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import chrome  # noqa: E402

parser = argparse.ArgumentParser()
parser.add_argument('page')
parser.add_argument('ids')
parser.add_argument('theme')
parser.add_argument('out')
parser.add_argument('width', type=int)
parser.add_argument('height', type=int)
parser.add_argument('--scale', type=int, default=1)
parser.add_argument('--out-dir')
arguments = parser.parse_args()

page, _, address = arguments.page.partition('#')
page = page if os.path.isfile(page) else os.path.join(chrome.DESIGN, page)
src = io.open(page, encoding='utf-8').read()
src = chrome.with_base(src, os.path.dirname(os.path.abspath(page)))
js = ("setTimeout(function(){var T='%s';var ids='%s'.split(',');var w=document.createElement('div');"
      "w.setAttribute('data-theme',T);w.style.cssText='position:absolute;left:0;top:0;padding:16px;display:flex;flex-direction:row;flex-wrap:wrap;width:1600px;gap:24px;align-items:flex-start;background:rgb(232,230,222);z-index:2147483647;';"
      "ids.forEach(function(id){var e=document.getElementById(id);var c=e.cloneNode(true);c.style.order='';w.appendChild(c);});"
      "Array.prototype.forEach.call(document.body.children,function(k){k.style.display='none';});"
      "document.body.appendChild(w);window.scrollTo(0,0);},14000);") % (arguments.theme, arguments.ids)
src = src.replace('</body>', '<script>' + js + '</script>\n</body>', 1)
probe = os.path.join(tempfile.gettempdir(), 'glitch-cardshot-' + uuid.uuid4().hex + '.html')
io.open(probe, 'w', encoding='utf-8').write(src)
target = os.path.join(chrome.output_dir(arguments.out_dir), arguments.out)
if os.path.exists(target):
    os.remove(target)
try:
    chrome.run_headless(['--hide-scrollbars', '--window-size=%d,%d' % (arguments.width, arguments.height),
                         '--force-device-scale-factor=%d' % arguments.scale,
                         '--virtual-time-budget=20000', '--screenshot=' + target,
                         chrome.file_url(probe) + ('#' + address if address else '')], timeout=240)
finally:
    os.remove(probe)
print('saved' if os.path.exists(target) else 'FAILED', target)
