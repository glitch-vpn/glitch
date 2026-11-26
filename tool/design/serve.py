# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

"""Serve design/ on loopback for a person to look at the pages in a browser.

The address it prints is the design's start view, design/index.html: the areas, a view of each, the search.

Every answer says no-store: a page loads its JSX by fetch, and a browser that
kept yesterday's copy shows the old frames even after a hard reload.
"""

import functools
import http.server
import pathlib
import re
import sys
from urllib.parse import urlsplit

DESIGN = pathlib.Path(__file__).resolve().parents[2] / "design"
GOLDENS = DESIGN.parent / "test" / "golden" / "goldens"
GOLDEN_PATH = re.compile(r"/goldens/([A-Za-z0-9_]+\.png)")


class NoStoreHandler(http.server.SimpleHTTPRequestHandler):
    def translate_path(self, path):
        golden = GOLDEN_PATH.fullmatch(urlsplit(path).path)
        if golden:
            png = GOLDENS / golden[1]
            if png.resolve().parent == GOLDENS:
                return str(png)
        return super().translate_path(path)

    def end_headers(self):
        self.send_header("Cache-Control", "no-store, max-age=0")
        super().end_headers()


def main():
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8780
    handler = functools.partial(NoStoreHandler, directory=str(DESIGN))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", port), handler)
    print(f"http://127.0.0.1:{port}/", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
