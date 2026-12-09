"""Serve the thread-free Godot export with negotiated gzip."""

import argparse
import gzip
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import shutil


class WebHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        if Path(self.translate_path(self.path)).suffix in {"", ".html"}:
            self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def send_head(self):
        original = Path(self.translate_path(self.path))
        if original.suffix not in {".wasm", ".js", ".pck"}:
            if original.suffix in {"", ".html"} and "If-Modified-Since" in self.headers:
                del self.headers["If-Modified-Since"]
            return super().send_head()
        compressed = original.with_name(original.name + ".gz")
        if not original.is_file():
            return super().send_head()
        preferences = {}
        for item in self.headers.get("Accept-Encoding", "").lower().split(","):
            encoding, _, quality = item.strip().partition(";")
            try:
                preferences[encoding] = float(quality.partition("=")[2]) if quality else 1.0
            except ValueError:
                preferences[encoding] = 0.0
        use_gzip = (
            preferences.get("gzip", preferences.get("*", 0.0)) > 0
            and compressed.is_file()
            and compressed.stat().st_mtime_ns >= original.stat().st_mtime_ns
        )
        payload = compressed if use_gzip else original
        try:
            source = payload.open("rb")
        except OSError:
            return super().send_head()
        stat = payload.stat()
        etag = f'"{stat.st_ino:x}-{stat.st_mtime_ns:x}-{stat.st_size:x}"'
        fresh = any(tag.strip().removeprefix("W/") in {etag, "*"}
                    for tag in self.headers.get("If-None-Match", "").split(","))
        self.send_response(304 if fresh else 200)
        self.send_header("ETag", etag)
        self.send_header("Vary", "Accept-Encoding")
        self.send_header("Cache-Control", "no-cache, must-revalidate")
        if fresh:
            source.close()
            self.end_headers()
            return None
        self.send_header("Content-Type", "application/wasm" if original.suffix == ".wasm" else self.guess_type(self.path))
        self.send_header("Content-Length", str(stat.st_size))
        if use_gzip:
            self.send_header("Content-Encoding", "gzip")
        self.end_headers()
        return source


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--directory", default="build/web")
    parser.add_argument("--port", type=int, default=8080)
    parser.add_argument("--compress-only", action="store_true")
    args = parser.parse_args()
    export = Path(args.directory)
    if not (export / "index.html").is_file():
        parser.error("export the Web preset before serving")
    for source in sorted(export.iterdir()):
        if source.suffix in {".wasm", ".js", ".pck"}:
            target = source.with_name(source.name + ".gz")
            if not target.is_file() or target.stat().st_mtime_ns < source.stat().st_mtime_ns:
                pending = target.with_name(target.name + ".tmp")
                with source.open("rb") as raw, gzip.open(pending, "wb", compresslevel=6) as packed:
                    shutil.copyfileobj(raw, packed)
                pending.replace(target)
            print(f"{source.name}: {source.stat().st_size:,} → {target.stat().st_size:,} bytes")
    if not args.compress_only:
        def handler(*params):
            return WebHandler(*params, directory=export)

        with ThreadingHTTPServer(("127.0.0.1", args.port), handler) as server:
            print(f"Playing at http://localhost:{args.port}/", flush=True)
            server.serve_forever()


if __name__ == "__main__":
    main()
