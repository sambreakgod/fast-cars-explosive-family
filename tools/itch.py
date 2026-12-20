"""Make a self-contained iframe export without a persistent service worker."""
import re
from pathlib import Path
from shutil import copyfile

src, out = Path("build/web"), Path("build/itch")
out.mkdir(parents=True,exist_ok=True)
for file in src.iterdir():
    if file.is_file() and file.name not in {"index.service.worker.js","index.offline.html","index.manifest.json","index.html"}:
        copyfile(file,out/file.name)
html = (src/"index.html").read_text()
html = re.sub(r'<link rel="manifest"[^>]+>', '', html)
html = re.sub(r"<script>\s*if \('serviceWorker' in navigator.*?</script>", '', html, flags=re.S)
html = html.replace('"serviceWorker":"index.service.worker.js"', '"serviceWorker":""')
assert "index.service.worker.js" not in html and "index.manifest.json" not in html
assert "GODOT_THREADS_ENABLED = false" in html
(out/"index.html").write_text(html)
