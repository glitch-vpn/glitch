# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Probes a Cross-platform page from disk: frame and card ids, missing icons, separator glyphs and
# sideways scrollers inside the S, N, I, D, H (hotspot), L (Home with Play), V (app updates), W (the tray), T (TV) and B (tablet, TB)
# flows. Prints one JSON line.
#   python tool/design/probe_page.py ["design/Cross-platform app.dc.html"]

import html
import io
import os
import re
import sys
import tempfile
import uuid

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import chrome  # noqa: E402

page = sys.argv[1] if len(sys.argv) > 1 else os.path.join(chrome.DESIGN, 'Cross-platform app.dc.html')
src = io.open(page, encoding='utf-8').read()
src = chrome.with_base(src, os.path.dirname(os.path.abspath(page)))
js = r"""setTimeout(function(){
var ids=[].slice.call(document.querySelectorAll('[id]')).map(function(e){return e.id}).filter(function(i){return /^(A[SPM]|S[SPM]|N[SPM]|U[SPM]|I[SPM]|D[SPM]|H[SP]|L[MSB]|O[MSB]|V[MSB]|WS|R[MSP]|TV|TB)\d+$|^K\d+$/.test(i)});
var bad=[],over=[];
ids.forEach(function(id){if(!/^[SNUIDHTLVWR]/.test(id))return;var f=document.getElementById(id);
f.querySelectorAll('*').forEach(function(el){if(el.children.length===0&&/[•·|]/.test(el.textContent))bad.push(id+': '+el.textContent.trim().slice(0,40));
var cs=getComputedStyle(el);if(el.scrollWidth>el.clientWidth+1&&(cs.overflowX==='auto'||cs.overflowX==='scroll'))over.push(id);});});
document.title=JSON.stringify({count:ids.length,ids:ids.join(' '),missing:[].slice.call(document.querySelectorAll("[data-missing]")).map(function(e){var f=e.closest("[id]");return (f?f.id:"?")+":"+e.getAttribute("name")}),separators:bad.slice(0,12),separatorCount:bad.length,sideways:over.slice(0,12)});
},16000);"""
src = src.replace('</body>', '<script>' + js + '</script>\n</body>', 1)
probe = os.path.join(tempfile.gettempdir(), 'glitch-probe-' + uuid.uuid4().hex + '.html')
io.open(probe, 'w', encoding='utf-8').write(src)
try:
    result = chrome.run_headless(['--window-size=1600,1000', '--virtual-time-budget=25000', '--dump-dom',
                                  chrome.file_url(probe)], timeout=300)
finally:
    os.remove(probe)
match = re.search(r'<title>(.*?)</title>', result.stdout.decode('utf-8', 'replace'), re.S)
sys.stdout.reconfigure(encoding='utf-8')
print(html.unescape(match.group(1)) if match else 'no title')
