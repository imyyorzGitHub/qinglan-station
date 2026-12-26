"""Exercise the modal 3D camera in the real Web export."""
import struct
import time


def play(page, out, capture, click, key, frames, record, touch):
    def span(n):
        since = time.monotonic()
        frames(n)
        page.wait_for_timeout(max(5, round(n * 112 - (time.monotonic() - since) * 1000)))

    def ledger():
        return page.evaluate("()=>JSON.parse(localStorage.getItem('qinglan-windbell-1'))")

    span(12)
    before = ledger()
    assert before['home'] and before['phase'] == 4 and before['breakfast']
    key('m')
    span(5)
    capture('chart')
    if touch:
        click(1230, 368)
    else:
        key('f')
    span(8)
    capture('table')
    click(1155, 587)
    span(9)
    click(192, 461)
    span(9)
    capture('home')
    with page.expect_download(timeout=60000) as photo:
        if touch:
            click(1296, 53)
        else:
            key('p')
    download = photo.value
    assert download.suggested_filename.startswith("Windbell-Pocket-")
    image = out / 'photograph.png'
    download.save_as(str(image))
    data = image.read_bytes()
    assert len(data) > 90000 and data.startswith(b'\x89PNG')
    width, height = struct.unpack('>II', data[16:24])
    assert (width, height) == (1920, 1080), (width, height)
    record("keepsake print", width, height, len(data))
    span(4)
    click(155, 577)
    span(16)
    capture('carriage')
    click(293, 745)
    span(11)
    capture('music')
    key('Escape')
    span(11)
    key('l')
    span(12)
    capture('lights')
    key('Escape')
    span(6)
    capture('mapAgain')
    key('m')
    span(7)
    capture('again')
    after = ledger()
    for field in ('day', 'tender', 'phase', 'breakfast', 'departures', 'first_bake', 'wind_car'):
        assert after[field] == before[field], field
    key('.')
    span(8)
    key('3')
    span(9)
    click(194, 462)
    span(81)
    capture('waterfront')
    record('WEB PASS pocket town, print and ledger')
