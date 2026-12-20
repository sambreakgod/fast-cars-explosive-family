"""Serve two consecutive web exports on one origin. Exercise real cache and save updates."""
from base64 import b64decode
import json
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from shutil import which
from threading import Thread
from playwright.sync_api import sync_playwright

Path("build/checks").mkdir(parents=True, exist_ok=True)
folder = Path("build/previous").resolve()
assert (folder/"index.pck").is_file(), "Extract the previous web ZIP to build/previous first"

class Host(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(folder), **kwargs)

server = ThreadingHTTPServer(("127.0.0.1", 0), Host)
Thread(target=server.serve_forever, daemon=True).start()
url = f"http://127.0.0.1:{server.server_port}/"
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"), args=["--enable-unsafe-swiftshader"])
    context = browser.new_context(viewport=dict(width=640,height=360), has_touch=True)
    errors = []
    def launch():
        page = context.new_page()
        page.on("pageerror",lambda exc:errors.append(str(exc)))
        page.goto(url)
        page.wait_for_function("!!navigator.serviceWorker.controller", timeout=60000)
        page.wait_for_selector("#status",state="hidden")
        page.wait_for_timeout(1400)
        return page
    def tap(x,y):
        page.touchscreen.tap(x,y)
        page.wait_for_timeout(520)
    def export():
        tap(515,305)
        with page.expect_download(timeout=7000) as download:
            tap(144,209)
        return download.value.path().read_text()
    page = launch()
    tap(120,213)  # Arcade > Showroom > paint and collect a daily reward.
    tap(173,326)
    tap(78,257)
    tap(550,298)
    tap(94,88)
    tap(309,321)
    tap(507,337)
    tap(121,296)
    tap(315,215)  # Change difficulty and keep it across the upgrade.
    before = export()
    saved = json.loads(b64decode(before.split(".")[1]))
    assert saved["mods"][0]==1 and saved["coins"]==50 and saved["difficulty"]==2
    page.wait_for_timeout(1600)
    folder = Path("build/web").resolve()
    page.evaluate("async () => (await navigator.serviceWorker.ready).update()")
    page.wait_for_function("async () => !!(await navigator.serviceWorker.ready).waiting")
    page.close()
    # Let the new worker activate after the old client closes.
    probe = context.new_page()
    probe.goto(url+"OFL.txt")
    probe.wait_for_function("async () => !(await navigator.serviceWorker.ready).waiting")
    probe.close()
    page = launch()
    tap(121,296)
    assert export()==before, "Saved data changed during upgrade"
    tap(470,310)
    tap(550,117)
    page.screenshot(path="build/checks/feedback.png")
    with page.expect_download(timeout=7000) as download:
        tap(160,311)
    forms = download.value.path().read_text()
    assert "v1.8.0" in forms and "First confusing" in forms and "Steps to reproduce" in forms
    assert "FCE1." not in forms
    # Intercept the draft before it can leave this test browser.
    context.route("https://github.com/**",lambda route:route.fulfill(status=200,body="Draft"))
    for x,expected in [(160,"Steps%20to%20reproduce"),(430,"First%20confusing")]:
        with context.expect_page(timeout=7000) as event:
            tap(x,233)
        draft = event.value
        draft.wait_for_url("https://github.com/sambreakgod/fast-cars-explosive-family/issues/new**")
        assert expected in draft.url and "FCE1." not in draft.url
        draft.close()
    tap(320,140)
    tap(450,314)
    tap(312,303)
    tap(332,332)
    page.wait_for_timeout(1500)
    page.screenshot(path="build/checks/practice-meter.png")
    tap(610,20)
    tap(512,183)
    with page.expect_download(timeout=7000) as download:
        tap(160,311)
    paused = download.value.path().read_text()
    assert "Practice" in paused and "FPS" in paused
    assert not errors, errors
    browser.close()
    print("PASS same-origin update, save equality, offline forms, intercepted drafts and practice diagnostics")
server.shutdown()
