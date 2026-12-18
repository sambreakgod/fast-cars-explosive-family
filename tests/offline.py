"""Test a clean first visit and offline game launch from a nested Pages URL."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from shutil import which
import sys
from threading import Thread
from playwright.sync_api import sync_playwright

folder = Path(sys.argv[1] if len(sys.argv)>1 else "build/web").resolve()
server = ThreadingHTTPServer(("127.0.0.1",0),partial(SimpleHTTPRequestHandler,directory=str(folder.parent)))
Thread(target=server.serve_forever,daemon=True).start()
url = f"http://127.0.0.1:{server.server_port}/{folder.name}/"
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"),args=["--enable-unsafe-swiftshader"])
    context = browser.new_context(viewport=dict(width=960,height=540))
    page = context.new_page()
    errors = []
    page.on('pageerror',lambda e: errors.append(str(e)))
    page.goto(url)
    page.wait_for_function("navigator.serviceWorker.controller !== null",timeout=60000)
    page.wait_for_selector("#status",state="hidden")
    assert page.evaluate("fetch('index.manifest.json').then(r=>r.json()).then(m=>m.display==='standalone' && m.orientation==='landscape')")
    server.shutdown()
    context.set_offline(True)
    page.reload()
    page.wait_for_selector("#status",state="hidden",timeout=30000)
    page.wait_for_timeout(1000)
    assert page.evaluate("performance.getEntriesByType('resource').filter(e=>e.name.endsWith('.wasm')||e.name.endsWith('.pck')).length>=2")
    assert page.locator('canvas').is_visible()
    assert not errors,errors
    print("PASS offline launch with HTTP server stopped")
    browser.close()
