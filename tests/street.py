"""Smoke-test the new title entry and both patrol roles on port 3000."""
from pathlib import Path
from shutil import which
from playwright.sync_api import sync_playwright
from PIL import Image

out = Path("build/checks")
out.mkdir(parents=True, exist_ok=True)
errors = []
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"), args=["--enable-unsafe-swiftshader"])
    page = browser.new_page(viewport=dict(width=1280,height=720))
    page.on("pageerror",lambda e: errors.append(str(e)))
    page.on("console",lambda m: errors.append(m.text) if m.type=="error" else None)
    page.goto("http://127.0.0.1:3000/")
    page.wait_for_selector("#status",state="hidden")
    page.wait_for_timeout(1400)
    def tap(x,y):
        page.mouse.click(x*2,y*2)
        page.wait_for_timeout(600)
    def shot(name):
        path = out / (name+".png")
        page.screenshot(path=path)
        return Image.open(path).convert("RGB").resize((640,360),Image.Resampling.NEAREST)
    shot("street-title")
    tap(128,215)
    tap(172,140)
    menu = shot("street-menu")
    assert menu.getpixel((74,138))==(255,219,54)
    tap(470,148)
    page.mouse.move(350,305)
    page.mouse.down()
    page.keyboard.down("u")
    page.keyboard.down("j")
    page.wait_for_timeout(630)
    page.keyboard.up("j")
    page.wait_for_timeout(4000)
    game = shot("street-drive")
    assert game.getpixel((20,308))==(255,219,54)
    page.keyboard.up("u")
    page.mouse.up()
    page.keyboard.press("Escape")
    page.wait_for_timeout(450)
    tap(320,268)
    tap(128,215)
    tap(172,140)
    tap(145,148)
    page.wait_for_timeout(2200)
    assert shot("street-solo").getpixel((20,308))==(255,219,54)
    assert not errors, errors
    print("PASS Street Wars browser flow")
    browser.close()
