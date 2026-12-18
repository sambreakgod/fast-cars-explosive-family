"""Run against tools/web.sh output served on port 3000. Uses Chromium + Playwright + Pillow."""
from io import BytesIO
from pathlib import Path
from shutil import which
from playwright.sync_api import sync_playwright
from PIL import Image

out = Path("build/checks")
out.mkdir(parents=True, exist_ok=True)
errors = []
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"), args=["--enable-unsafe-swiftshader"])
    for mobile in (False, True):
        width, height = (844, 390) if mobile else (1280, 720)
        scale = height/360
        left = (width-scale*640)/2
        page = browser.new_page(viewport=dict(width=width, height=height), has_touch=mobile, is_mobile=mobile)
        page.on("pageerror", lambda exc: errors.append(str(exc)))
        page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
        page.goto("http://127.0.0.1:3000/")
        page.wait_for_selector("#status", state="hidden", timeout=30000)
        page.wait_for_timeout(1100)
        def tap(x, y):
            click = page.touchscreen.tap if mobile else page.mouse.click
            click(left+x*scale, y*scale)
            page.wait_for_timeout(350)
        def capture(name):
            raw = page.screenshot(path=out / f"{name}-{mobile}.png")
            return Image.open(BytesIO(raw)).convert("RGB")
        def color(im, x, y, rgb):
            got = im.getpixel((round(left+x*scale),round(y*scale)))
            assert max(abs(a-b) for a,b in zip(got,rgb)) < 12, (x,y,got,rgb)
        gold = (255,219,54)
        color(capture("title"),80,130,gold)
        if not mobile:
            for x,y,name,sub in [(218,133,"map",0),(136,216,"challenges",183),(135,255,"garage",0),(136,216,"scores",228),(134,296,"settings",0),(136,216,"credits",228)]:
                tap(x,y)
                if sub: tap(450 if name=="credits" else 132,sub)
                capture(name)
                page.keyboard.press("Escape")
                page.wait_for_timeout(250)
        if mobile:
            tap(136,296)
            tap(320,255)
            assert page.evaluate("!!document.fullscreenElement")
            page.evaluate("document.exitFullscreen()")
            page.wait_for_timeout(700)
            tap(320,306)
            tap(215,133)
            tap(196,66)
            color(capture("locked"),196,87,(255,50,123))
            tap(72,94)
            tap(49,217)
        else:
            tap(130,128)
            color(capture("comic"),344,314,gold)
            tap(564,323)
        page.wait_for_timeout(1400)
        color(capture("play"),606,16,gold)
        if mobile:
            session = page.context.new_cdp_session(page)
            def drag(event, x):
                points = [] if event=="touchEnd" else [dict(x=left+x*scale, y=256*scale)]
                session.send("Input.dispatchTouchEvent", dict(type=event,touchPoints=points))
                page.wait_for_timeout(120)
            drag("touchStart",320)
            drag("touchMove",385)
            drag("touchMove",450)
            drag("touchEnd",450)
            # The visor follows the finger. Look for its skin highlight in the new position.
            moved = capture("drag")
            pixels = moved.crop((round(left+438*scale),round(222*scale),
                                 round(left+461*scale),round(247*scale)))
            assert any(r>190 and 95<g<215 and b<155 for _,(r,g,b) in pixels.getcolors(pixels.width*pixels.height))
            tap(149,325)
        else:
            page.keyboard.down("d")
            page.wait_for_timeout(470)
            page.keyboard.up("d")
            page.keyboard.press("3")
            page.wait_for_timeout(220)
        color(capture("ammo"),136,308,gold)
        tap(320,165)
        color(capture("impact"),25,308,gold)
        if mobile: tap(610,20)
        else: page.keyboard.press("Escape")
        page.wait_for_timeout(300)
        color(capture("pause"),252,177,gold)
        tap(315,220)
        color(capture("restart"),606,16,gold)
        if not mobile:
            page.keyboard.press("Escape")
            page.wait_for_timeout(300)
            tap(320,265)
            tap(130,215)
            tap(165,185)
            tap(320,245)
            color(capture("daily"),606,16,gold)
        page.close()
        print("PASS", "mobile emulation" if mobile else "desktop")
    browser.close()
assert not errors,errors[:5]
