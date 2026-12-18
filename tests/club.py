"""Check practice, challenges, gallery navigation and touch settings on the release export."""
from pathlib import Path
from PIL import Image
from playwright.sync_api import sync_playwright
from shutil import which

out = Path('build/checks')
out.mkdir(exist_ok=True)
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"),args=["--enable-unsafe-swiftshader"])
    page = browser.new_page(viewport=dict(width=640,height=360),has_touch=True)
    errors = []
    page.on('pageerror',lambda exc: errors.append(str(exc)))
    page.on('console',lambda msg: errors.append(msg.text) if msg.type=='error' else None)
    page.goto("http://127.0.0.1:3000/")
    page.wait_for_selector('#status', state='hidden')
    page.wait_for_timeout(1200)

    def tap(x,y,delay=550):
        page.touchscreen.tap(x,y)
        page.wait_for_timeout(delay)

    def snap(name):
        page.screenshot(path=out/(name+'.png'))
        print(name,errors[:1])

    def gold(name,x,y):
        with Image.open(out/(name+'.png')) as img:
            assert img.getpixel((x,y))[:3]==(255,219,54),name

    tap(132,296)
    tap(452,252)
    tap(300,106)
    snap("controls6")
    gold("controls6",161,93)
    tap(305,321)
    tap(310,306)
    tap(128,215)
    tap(463,185)
    snap("lesson")
    tap(288,155,1350)
    tap(152,327)
    snap("trucks")
    tap(320,166,1350)
    tap(570,331)
    snap("graduate")
    gold("graduate",137,287)
    tap(416,299)
    tap(128,215)
    tap(171,185)
    tap(412,320)
    snap("club")
    gold("club",78,90)
    tap(175,231)
    snap("missions")
    tap(320,325)
    tap(462,230)
    tap(308,324)
    snap("collection")
    tap(510,320)
    tap(153,275)
    tap(494,106)
    snap("guide")
    tap(319,323)
    tap(140,106,4600)
    snap("rush")
    gold("rush",606,16)
    assert not errors, errors[:5]
    browser.close()
