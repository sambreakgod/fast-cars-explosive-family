"""Play through lab selection, range, and Survival in the web export."""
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
    shot("lab-title")
    tap(128,215)
    tap(132,225)
    tap(523,325)
    career = shot("lab-career")
    assert career.getpixel((113,309))==(255,219,54)
    tap(430,322)
    tap(320,323)
    tap(128,215)
    tap(175,275)
    menu = shot("lab-menu")
    assert menu.getpixel((38,73))==(255,219,54)
    tap(165,90)
    tap(237,228)
    tap(117,320)
    page.wait_for_timeout(850)
    tap(315,158)
    shot("lab-range")
    page.keyboard.press("Escape")
    page.wait_for_timeout(550)
    tap(329,269)
    tap(320,325)
    shot("lab-survival")
    tap(132,316)
    page.wait_for_timeout(1600)
    run = shot("lab-run")
    assert run.getpixel((606,16))==(255,219,54)
    assert not errors,errors[:3]
    print("PASS Baby Lab, range and Survival")
    browser.close()
