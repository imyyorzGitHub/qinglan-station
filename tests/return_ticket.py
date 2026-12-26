"""Exercise export, a clean recipient, refusal, acceptance and one-step undo.

The two ledgers are checkpoints made in previous playthrough tests. Only the
source and destination at boot are seeded. After that, controls and the Web
file picker are the only inputs.
"""
import json
import struct
import zlib


def unpack_ticket(path):
    raw = path.read_bytes()
    assert raw[:8] == b'\x89PNG\r\n\x1a\n'
    found = None
    p = 8
    while p < len(raw):
        n, typ = struct.unpack_from('>I4s', raw, p)
        data = raw[p + 8:p + 8 + n]
        assert zlib.crc32(typ + data) == int.from_bytes(raw[p + n + 8:p + n + 12], 'big')
        if typ == b'IHDR':
            assert struct.unpack_from('>II', data) == (1920, 912)
        if typ == b'iTXt' and data.startswith(b'Windbell journey v1\x00'):
            tag, flags = data.split(b'\0', 1)
            assert flags[:2] == bytes(2)
            lang, desc, words = flags[2:].split(b'\0', 2)
            assert lang == b'zh-CN' and found is None
            found = json.loads(words.decode('utf8'))
        p += 12 + n
    assert p == len(raw) and typ == b'IEND' and found is not None
    return found


def passage(paths, page, out, ready, capture, click, key, frames, record):
    source, host = [json.loads(p.read_text(encoding='utf8')) for p in paths]
    keys = ['phase', 'seconds', 'emblem', 'player_pos', 'day', 'tender', 'letters', 'tray']
    local = 'qinglan-windbell-1'
    backup = 'qinglan-windbell-previous-1'

    def get(name=local):
        return page.evaluate('key=>JSON.parse(localStorage.getItem(key))', name)

    def expect(saved, reference, exact=False):
        for k in keys:
            if k in ('seconds', 'player_pos') and not exact:
                continue
            if k == 'player_pos':
                assert all(abs(v - u) < 0.0001 for v, u in zip(saved[k], reference[k]))
            else:
                assert saved[k] == reference[k], (k, saved[k], reference[k])

    def boot():
        page.reload(wait_until='domcontentloaded')
        ready()
        frames(12)

    def choose(path):
        with page.expect_file_chooser(timeout=35000) as dialog:
            click(891, 714)
        dialog.value.set_files(str(path))
        frames(15)

    assert source['phase'] != host['phase'] or source['day'] != host['day']
    expect(get(), source, True)
    click(1194, 54)
    frames(12)
    capture('desk')
    click(1325, 352)
    frames(8)
    capture('new-view')
    with page.expect_download(timeout=45000) as result:
        click(549, 714)
    download = result.value
    assert download.suggested_filename.startswith('晴岚回程票-')
    printed = out/'issued.png'
    download.save_as(str(printed))
    ledger = unpack_ticket(printed)
    expect(ledger, source, True)
    assert ledger['ticket_view'] == source['day'] % 3
    frames(5)
    capture('issued-note')
    page.evaluate('host=>localStorage.setItem("qinglan-windbell-1",JSON.stringify(host))',host)
    boot()
    expect(get(),host,True)
    key('j')
    frames(10)
    capture('another-player')
    choose(out/'title.png')
    capture('ordinary-png')
    expect(get(),host,True)
    choose(printed)
    capture('candidate')
    expect(get(),host,True)
    click(530,719)
    frames(8)
    capture('cancel')
    expect(get(),host,True)
    assert not get(backup)
    choose(printed)
    click(892,720)
    frames(21)
    expect(get(),source)
    expect(get(backup),host,True)
    capture('destination')
    boot()
    expect(get(),source)
    click(1194,54)
    frames(9)
    capture('spare')
    click(1060,714)
    frames(11)
    capture('read-spare')
    key('Enter')
    frames(19)
    expect(get(),host)
    expect(get(backup),source)
    capture('host-restored')
    record('WEB PASS ticket: PNG, picker, validation, cancel, recover and exchange back')
