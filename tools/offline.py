"""Complete the Godot web export with a versioned offline cache for this game only."""
from hashlib import sha256
import json
from pathlib import Path
import sys

out = Path(sys.argv[1])
manifest = out / "index.manifest.json"
config = json.loads(manifest.read_text())
config.update(short_name="Fast Cars", scope="./", theme_color="#0c0824", id="./")
icon = "index.192x192.png"
(out / icon).write_bytes(Path(__file__).with_name("app-icon.png").read_bytes())
config["icons"] = [entry for entry in config["icons"] if entry["src"] != icon]
config["icons"].append(dict(src=icon, sizes="192x192", type="image/png"))
manifest.write_text(json.dumps(config, indent=2))
html = out / "index.html"
source = html.read_text()
# Godot also registers the worker on supported targets. Explicit registration
# covers single-threaded shells that skip the cross-origin isolation bootstrap.
tag = """<script>
if ('serviceWorker' in navigator && window.isSecureContext) {
    navigator.serviceWorker.register('./index.service.worker.js').catch(console.warn);
}
</script>"""
(out / "index.logo.png").write_bytes((Path(__file__).parent.parent/"art"/"logo.png").read_bytes())
if 'id="arcade-loader"' not in source:
    css = Path(__file__).with_name("loading.css").read_text()
    source = source.replace("</head>", '<style id="arcade-loader">'+css+"</style></head>")
if tag not in source:
    source = source.replace('</head>',tag+'\n</head>')
html.write_text(source)
worker = out / "index.service.worker.js"
files = sorted(p.name for p in out.glob("index.*") if p != worker and p.is_file())
assert {"index.html", "index.pck", "index.wasm", "index.js"} <= set(files)
code = Path(__file__).with_name("offline.js").read_text()
digest = sha256(code.encode())
for name in files:
    digest.update(name.encode())
    digest.update((out / name).read_bytes())
runtime = sha256((out / "index.wasm").read_bytes()).hexdigest()
worker.write_text("const engineId = " + json.dumps(runtime) + ";\nconst assets = " + json.dumps(files) + ";\nconst version = '" +
                  digest.hexdigest()[:20] + "';\n" + code)
