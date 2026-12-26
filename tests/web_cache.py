"""Only loopback traffic. Exercise a first visit, reload and a rebuild."""
from functools import partial
import gzip
from http.client import HTTPConnection
from http.server import ThreadingHTTPServer
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from threading import Thread

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'tools'))
from serve import Handler, prepare

class Quiet(Handler):
    def log_message(self, *args):
        pass

def check(folder):
    counter = 0
    content = b'Qinglan Windbell' * 1024
    for suffix in ['wasm', 'js', 'pck', 'html']:
        (folder/f'index.{suffix}').write_bytes(content)
    prepare(folder)
    with ThreadingHTTPServer(('127.0.0.1', 0), partial(Quiet, directory=str(folder))) as server:
        Thread(target=server.serve_forever, daemon=True).start()
        def fetch(code, filename='/index.pck', encoding='gzip, br', headers=None, verb='GET'):
            nonlocal counter
            conn = HTTPConnection('127.0.0.1', server.server_port, timeout=10)
            conn.request(verb, filename, headers={'Accept-Encoding':encoding, **(headers or {})})
            reply = conn.getresponse()
            data = reply.read()
            conn.close()
            assert reply.status == code, (reply.status, code)
            assert reply.headers['Cache-Control'] == 'no-cache'
            assert reply.headers['Vary'] == 'Accept-Encoding'
            if code == 304 or verb == 'HEAD':
                assert not data
            elif code == 200:
                assert int(reply.headers['Content-Length']) == len(data)
                if reply.headers.get('Content-Encoding') == 'gzip':
                    data = gzip.decompress(data)
                assert data == content
            counter += 1
            return reply.headers
        for filename in ['/index.wasm', '/index.js?chapter=1', '/index.pck']:
            info = fetch(200, filename)
            assert info['Content-Encoding'] == 'gzip'
            tag = info['ETag']
            assert tag
            cache = {'If-None-Match':tag}
            assert fetch(304, filename, headers=cache)['ETag'] == tag
            fetch(304, filename, headers={'If-None-Match':'"x", '+tag[2:]}, verb='HEAD')
            fetch(304, filename, headers={'If-Modified-Since':info['Last-Modified']})
            fetch(200, filename, headers={'If-None-Match':'"old"', 'If-Modified-Since':info['Last-Modified']})
            plain = fetch(200, filename, 'gzip; q=0, *; q=1', cache)
            assert not plain.get('Content-Encoding') and plain['ETag'] != tag
            fetch(304, filename, 'identity', {'If-None-Match':plain['ETag']})
            assert fetch(200, filename, '*;q=0.2', verb='HEAD')['ETag'] == tag
        fetch(200, '/')
        fetch(404, '/missing')
        # A new build can land in the same second, with the same file length.
        payload = folder/'index.pck'
        stamp = (folder/'index.pck.gz').stat().st_mtime_ns
        content = content[::-1]
        payload.write_bytes(content)
        os.utime(payload, ns=(stamp+1, stamp+1))
        assert not fetch(200, headers=cache).get('Content-Encoding')
        prepare(folder)
        assert fetch(200, headers=cache)['ETag'] != tag
        server.shutdown()
    print('PASS', counter, 'web retrievals')

if __name__ == '__main__':
    with TemporaryDirectory() as name:
        check(Path(name))
