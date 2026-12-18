"""Exercise real Web backup download, preview, confirmation and undo."""
from pathlib import Path
from playwright.sync_api import sync_playwright
from shutil import which
from PIL import Image
from io import BytesIO

out = Path("build/checks")
out.mkdir(exist_ok=True)
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"),args=["--enable-unsafe-swiftshader"])
    page = browser.new_page(viewport=dict(width=640,height=360),accept_downloads=True)
    errors = []
    page.on("pageerror",lambda e:errors.append(str(e)))
    page.on("console",lambda m:errors.append(m.text) if m.type=="error" else None)
    page.goto("http://127.0.0.1:3000/")
    page.wait_for_selector("#status",state="hidden")
    page.wait_for_timeout(1300)
    def click(x,y):
        page.mouse.click(x,y)
        page.wait_for_timeout(540)
    def export():
        with page.expect_download(timeout=7000) as download:
            click(144,209)
        return download.value.path().read_text()
    click(125,296)
    click(515,305)
    page.screenshot(path=out/'backup.png')
    old = export()
    assert old.startswith('FCE1.')
    click(470,310)
    click(310,216)
    click(515,305)
    new = export()
    assert old!=new
    page.once('dialog',lambda d:d.accept(old))
    click(315,210)
    click(486,207)
    frame=page.screenshot(path=out/'confirm.png')
    assert Image.open(BytesIO(frame)).getpixel((139,275))[:3]==(255,219,54)
    click(454,283)
    assert export()==old
    click(169,313)
    click(454,283)
    assert export()==new
    assert not errors, errors[:4]
    print('PASS browser backup, restore and undo')
    browser.close()
