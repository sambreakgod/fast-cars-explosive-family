"""Measure the browser's combined Web Audio output and check the pause mixer."""
from pathlib import Path
import sys
from shutil import which
from playwright.sync_api import sync_playwright
from base64 import b64decode

out = Path('build/checks')
out.mkdir(parents=True, exist_ok=True)
with sync_playwright() as api:
    browser = api.chromium.launch(executable_path=which("chromium"), args=["--enable-unsafe-swiftshader"])
    page = browser.new_page(viewport=dict(width=960,height=540))
    errors = []
    page.on('pageerror',lambda exc: errors.append(str(exc)))
    page.on('console',lambda msg: errors.append(msg.text) if msg.type=='error' else None)
    page.add_init_script("""
    const connect = AudioNode.prototype.connect;
    AudioNode.prototype.connect = function(dest, ...args) {
        if (dest instanceof AudioDestinationNode) {
            if (!window.tap) {
                const tap = window.tap = this.context.createGain();
                const record = this.context.createMediaStreamDestination();
                const meter = window.meter = this.context.createAnalyser();
                meter.fftSize = 4096;
                tap.connect(record);
                tap.connect(meter);
                const rec = window.rec = new MediaRecorder(record.stream);
                const data = [];
                rec.ondataavailable = e => data.push(e.data);
                window.result = new Promise(resolve => rec.onstop = () => {
                    const r = new FileReader();
                    r.onload = () => resolve(r.result.split(',')[1]);
                    r.readAsDataURL(new Blob(data));
                });
                connect.call(tap,dest);
            }
            dest = window.tap;
        }
        return connect.call(this,dest,...args);
    };
    window.peak = () => {
        const buf = new Float32Array(meter.fftSize);
        meter.getFloatTimeDomainData(buf);
        return Math.max(...buf.map(Math.abs));
    };
    """)
    page.goto('http://127.0.0.1:3000/')
    page.wait_for_selector('#status',state='hidden')
    page.wait_for_timeout(1200)

    def click(x,y):
        page.mouse.click(x*1.5,y*1.5)
        page.wait_for_timeout(650)

    if "--street" in sys.argv:
        click(128,215)
        click(171,140)
        click(470,148)
        page.keyboard.down("u")
    else:
        click(128,215)
        click(164,91)  # Endless
    page.wait_for_function('window.rec && peak() > 0.01',timeout=10000)
    page.evaluate('rec.start()')
    page.mouse.move(480,196)
    page.mouse.down()
    peaks = []
    for i in range(48):
        if i%8 == 0:
            page.mouse.move(480+85*((i//8)%3-1),185)
        page.wait_for_timeout(250)
        peaks.append(page.evaluate('peak()'))
    page.mouse.up()
    raw = page.evaluate('() => {rec.stop(); return result;}')
    (out/'gameplay.webm').write_bytes(b64decode(raw))
    print('Peak',max(peaks),'active samples',sum(p>.001 for p in peaks))
    assert .03<max(peaks)<.98
    page.keyboard.press('Escape')
    page.wait_for_timeout(600)
    click(320,308)
    page.screenshot(path=out/'mixer.png')
    click(320,83)
    page.wait_for_timeout(600)
    assert page.evaluate('peak()')<.0001, "master mute"
    click(320,83)
    page.wait_for_function('peak() > .005',timeout=5000)
    assert not errors,errors
    print('PASS Chromium audio, pause mixer, mute and resume')
    browser.close()
