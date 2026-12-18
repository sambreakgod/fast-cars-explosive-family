"""Verify arena, bridge collapse and replay navigation on the exported game."""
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
    tap(128,215)
    tap(480,141)
    menu = shot("carnage-menu")
    assert menu.getpixel((31,261))==(255,219,54)
    tap(80,272)
    page.wait_for_timeout(3300)
    shot("carnage-fight")
    tap(103,154)
    page.wait_for_timeout(1700)
    page.keyboard.press("Escape")
    page.wait_for_timeout(650)
    shot("carnage-pause")
    tap(514,269)
    clip = shot("carnage-replay")
    assert clip.getpixel((238,310))==(255,219,54)
    tap(325,322)
    pause = shot("carnage-back")
    assert pause.getpixel((248,177))==(255,219,54)
    assert not errors, errors[:3]
    print("PASS Carnage browser replay")
    browser.close()
