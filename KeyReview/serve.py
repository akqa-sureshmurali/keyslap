"""Serve the review files on this Mac only."""
from pathlib import Path
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
import os
import sys
import webbrowser

root = Path(__file__).resolve().parent
os.chdir(root)

class Review(SimpleHTTPRequestHandler):
    def send_head(self):
        path = Path(self.translate_path(self.path)).resolve()
        if path == root:
            self.path = "/index.html"
        elif not path.is_file() or not (path == root / "index.html" or any(root / d in path.parents for d in ("site", "assets", "fonts"))):
            self.send_error(404)
            return
        return super().send_head()

    def end_headers(self):
        self.send_header("Cache-Control","no-cache")
        self.send_header("X-Content-Type-Options","nosniff")
        super().end_headers()

    def log_request(self, code="-", size="-"):
        if str(code).startswith(("4","5")):
            super().log_request(code,size)

url = "http://127.0.0.1:8765/"
with ThreadingHTTPServer(("127.0.0.1",8765), Review) as server:
    print("Keyslap review",url,flush=True)
    if "--open" in sys.argv:
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
