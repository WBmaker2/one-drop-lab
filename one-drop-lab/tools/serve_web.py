#!/usr/bin/env python3
"""Local web server for the exported Godot build.

GitHub Pages gzips text-like files in transit. This server does the same for
.wasm/.pck/.js/.html so a local load test resembles the deployed transfer size.

Usage:
    python3 one-drop-lab/tools/serve_web.py
    python3 one-drop-lab/tools/serve_web.py --port 8080 --dir one-drop-lab/build/web
"""
from __future__ import annotations

import argparse
import gzip
import http.server
import os
import socketserver
from pathlib import Path

COMPRESS_EXT = {".wasm", ".pck", ".js", ".html"}
MIME = {
    ".wasm": "application/wasm",
    ".pck": "application/octet-stream",
    ".js": "application/javascript",
    ".html": "text/html; charset=utf-8",
    ".png": "image/png",
}


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, directory: str | None = None, **kwargs):
        super().__init__(*args, directory=directory, **kwargs)

    def guess_type(self, path: str) -> str:
        suffix = Path(path).suffix.lower()
        return MIME.get(suffix, super().guess_type(path))

    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        super().end_headers()

    def do_GET(self) -> None:
        path = self.translate_path(self.path)
        if not os.path.isfile(path):
            return super().do_GET()
        suffix = Path(path).suffix.lower()
        wants_gzip = "gzip" in self.headers.get("Accept-Encoding", "")
        if suffix in COMPRESS_EXT and wants_gzip:
            with open(path, "rb") as f:
                body = gzip.compress(f.read(), 6)
            self.send_response(200)
            self.send_header("Content-Type", self.guess_type(path))
            self.send_header("Content-Encoding", "gzip")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Vary", "Accept-Encoding")
            self.end_headers()
            self.wfile.write(body)
            return
        return super().do_GET()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8080)
    parser.add_argument(
        "--dir",
        default=str(Path(__file__).resolve().parent.parent / "build" / "web"),
    )
    args = parser.parse_args()
    directory = str(Path(args.dir).resolve())
    if not Path(directory, "index.html").exists():
        raise SystemExit(f"index.html이 없습니다: {directory}\n먼저 tools/build_web.sh를 실행하세요.")
    handler = lambda *a, **kw: Handler(*a, directory=directory, **kw)  # noqa: E731
    with socketserver.ThreadingTCPServer(("127.0.0.1", args.port), handler) as httpd:
        print(f"http://127.0.0.1:{args.port}/  (gzip transport, {directory})")
        httpd.serve_forever()


if __name__ == "__main__":
    main()
