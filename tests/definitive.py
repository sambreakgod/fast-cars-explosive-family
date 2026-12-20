"""Test the itch export as an embedded game served from localhost:3001."""
from pathlib import Path
from shutil import which
from playwright.sync_api import sync_playwright
from PIL import Image

out = Path("build/checks")
out.mkdir(parents=True, exist_ok=True)
errors = []
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"), args=["--enable-unsafe-swiftshader"])
    page = browser.new_page(viewport=dict(width=1280,height=720),has_touch=True)
    page.route("**/favicon.ico", lambda route: route.fulfill(status=204))
    page.goto("http://127.0.0.1:3001/OFL.txt")
    page.wait_for_timeout(300)
    page.on("pageerror",lambda e: errors.append(str(e)))
    page.on("console",lambda m: errors.append(m.text) if m.type=="error" else None)
    page.set_content('<link rel="icon" href="data:,"><body style="margin:0"><iframe style="border:0" width="1280" height="720" src="http://127.0.0.1:3001/"></iframe></body>')
    frame = page.frames[1]
    frame.wait_for_selector("#canvas",state="attached")
    page.wait_for_timeout(2500)
    frame.wait_for_selector("#status",state="hidden",timeout=60000)
    page.wait_for_timeout(1550)
    def tap(x,y):
        page.touchscreen.tap(x*2,y*2)
        page.wait_for_timeout(610)
    def shot(name):
        path = out / (name+".png")
        page.screenshot(path=path)
        return Image.open(path).convert("RGB").resize((640,360),Image.Resampling.NEAREST)
    gold = (255,219,54)
    tap(119,297)
    tap(436,257)
    tap(228,265)
    tap(428,265)
    assert shot("shapes").getpixel((355,254))==gold
    tap(307,320)
    tap(302,311)
    tap(120,132)
    tap(373,322)
    tap(373,322)
    shot("supply")
    tap(68,321)
    tap(563,321)
    page.wait_for_timeout(1300)
    assert shot("guard").getpixel((606,16))==gold
    tap(610,21)
    tap(134,270)
    assert shot("report").getpixel((245,312))==gold
    tap(314,322)
    assert shot("back").getpixel((252,177))==gold
    assert not errors,errors[:4]
    print("PASS embedded itch, touch settings, supply, report and pause return")
    browser.close()
