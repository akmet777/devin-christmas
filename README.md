# devin-christmas
Christmas video game built with Godot

Open the repository root in Godot 4.7.2 to play locally. To export and serve
the browser build with gzip compression:

```sh
mkdir -p build/web
godot --headless --path . --export-release Web build/web/index.html
python3 serve_web.py
```

Visit http://localhost:8080/. If you already have a server on that port, use
`python3 serve_web.py --port 8081`. A static host can serve the ordinary export
or negotiate gzip with the sidecar files from `python3 serve_web.py --compress-only`;
WebAssembly must be served as `application/wasm`.
