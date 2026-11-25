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
import sys

DESIGN = pathlib.Path(__file__).resolve().parents[2] / "design"


class NoStoreHandler(http.server.SimpleHTTPRequestHandler):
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
