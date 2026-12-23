"""Serve the playground on loopback and revalidate modules after local edits."""

from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import sys


class Playground(SimpleHTTPRequestHandler):
    def end_headers(self):
        # A reload can otherwise reuse old imports even after fetching index.html.
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()


if __name__ == "__main__":
    handler = partial(Playground, directory=Path(__file__).with_name("web"))
    with ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), handler) as server:
        print(f"Serving blu at http://127.0.0.1:{server.server_port}/", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
