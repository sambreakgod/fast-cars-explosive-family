"""Exercise showroom, driving, pit controls and rewards on the web export."""
from pathlib import Path
from shutil import which
from playwright.sync_api import sync_playwright
from PIL import Image

out = Path("build/checks")
out.mkdir(parents=True, exist_ok=True)
errors = []
gold = (255,219,54)
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"), args=["--enable-unsafe-swiftshader"])
    page = browser.new_page(viewport=dict(width=1280,height=720),has_touch=True)
    page.on("pageerror",lambda e: errors.append(str(e)))
    page.on("console",lambda m: errors.append(m.text) if m.type=="error" else None)
    page.goto("http://127.0.0.1:3000/")
    page.wait_for_selector("#status",state="hidden",timeout=60000)
    page.wait_for_timeout(1500)
    def tap(x,y):
        page.touchscreen.tap(x*2,y*2)
        page.wait_for_timeout(560)
    def shot(name):
        path = out / (name+".png")
        page.screenshot(path=path)
        return Image.open(path).convert("RGB").resize((640,360),Image.Resampling.NEAREST)
    tap(120,213)
    tap(173,326)
    assert shot("showroom").getpixel((24,113))==gold
    for x in [78,243,388,539]: tap(x,257)
    tap(124,297)
    tap(276,300)
    page.wait_for_timeout(2500)
    page.keyboard.down("d")
    page.wait_for_timeout(550)
    page.keyboard.up("d")
    page.keyboard.press("Space")
    assert shot("sprint").getpixel((591,10))==gold
    page.keyboard.press("Escape")
    page.wait_for_timeout(500)
    assert shot("pit").getpixel((58,305))==gold
    tap(514,310)
    tap(550,298)
    tap(94,88)
    shot("daily-reward")
    tap(309,321)
    tap(405,298)
    page.wait_for_timeout(2600)
    tap(124,225)
    tap(535,321)
    assert shot("derby").getpixel((591,10))==gold
    tap(604,20)
    tap(521,314)
    tap(507,337)
    assert shot("race-return").getpixel((80,130))==gold
    assert not errors,errors[:5]
    print("PASS browser showroom, sprint, rewards, touch derby and return")
    browser.close()
