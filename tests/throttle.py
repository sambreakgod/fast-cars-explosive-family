"""Exercise the Boost page and its range with Chromium touchscreen input."""
from pathlib import Path
from shutil import which
from playwright.sync_api import sync_playwright
from PIL import Image

out = Path("build/checks")
out.mkdir(parents=True, exist_ok=True)
errors = []
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"), args=["--enable-unsafe-swiftshader"])
    page = browser.new_page(has_touch=True,viewport=dict(width=1280,height=720))
    page.on("pageerror",lambda e: errors.append(str(e)))
    page.on("console",lambda m: errors.append(m.text) if m.type=="error" else None)
    page.goto("http://127.0.0.1:3000/")
    page.wait_for_selector("#status",state="hidden")
    page.wait_for_timeout(1400)
    def tap(x,y):
        page.touchscreen.tap(x*2,y*2)
        page.wait_for_timeout(600)
    def shot(name):
        path = out / (name+".png")
        page.screenshot(path=path)
        return Image.open(path).convert("RGB").resize((640,360),Image.Resampling.NEAREST)
    gold = (255,219,54)
    tap(128,215)
    tap(175,275)
    tap(77,42)
    for index in range(4):
        tap(92+154*index,92)
        tap(242,230)
        menu = shot("boost-"+str(index))
        assert menu.getpixel((147+154*index,78)) == (78,255,249)
    tap(117,320)
    page.wait_for_timeout(900)
    for index in [3,4,5,6]:
        tap(32+index*62,330)
        tap(317,155)
        page.wait_for_timeout(550)
        play = shot("range-"+str(index))
        assert play.getpixel((606,16))==gold
        assert play.getpixel((20+60*index,308))==gold
    assert not errors,errors[:4]
    print("PASS touch Boost loadout and firing range")
    browser.close()
