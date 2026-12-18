"""World Tour menu, movie playback and gameplay in Chromium."""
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
    gold=(255,219,54)
    shot("forever")
    tap(135,176)
    assert shot("destinations").getpixel((45,230))==gold
    tap(526,321)
    shot("theatre")
    tap(179,133)
    shot("film")
    tap(399,322)
    shot("film2")
    tap(555,320)
    tap(452,324)
    tap(125,177)
    tap(95,240)
    tap(567,322)
    page.wait_for_timeout(2500)
    assert shot("miami").getpixel((606,16))==gold
    assert not errors,errors[:3]
    print("PASS tour menu, gallery, replay exit, intro and Miami")
    browser.close()
