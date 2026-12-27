#!/usr/bin/env python3
"""Serve only the exported Godot Web game. Use --pack after each new export."""
from argparse import ArgumentParser
from email.utils import parsedate_to_datetime
import functools
import gzip
import os
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import shutil

def prepare(folder):
    files = ['index.wasm', 'index.pck', 'index.js']
    if (folder / 'firstlight.js').is_file():
        files += ['firstlight.js', 'sill.bin']
    for filename in files:
        src = folder / filename
        dst = folder / (filename + '.gz')
        with src.open('rb') as plain, gzip.GzipFile(str(dst), 'wb', compresslevel=7, mtime=0) as raw:
            shutil.copyfileobj(plain, raw)
        print(f'{filename}: {src.stat().st_size} -> {dst.stat().st_size}', flush=True)

def accepts_gzip(value):
    """Explicit q=0 takes precedence over a wildcard."""
    wildcard = False
    for field in value.lower().split(','):
        name, *params = field.split(';')
        if name.strip() not in ('*', 'gzip'):
            continue
        enabled = True
        for param in params:
            key, _, q = param.partition('=')
            if key.strip() == 'q':
                try:
                    enabled = 0 < float(q) <= 1
                except ValueError:
                    enabled = False
        if name.strip() == 'gzip':
            return enabled
        wildcard = enabled
    return wildcard

def unchanged(request, tag, modified):
    # If-None-Match takes precedence even when the dates are identical.
    if 'If-None-Match' in request:
        keys = [v.strip().removeprefix('W/') for v in request['If-None-Match'].split(',')]
        return '*' in keys or tag.removeprefix('W/') in keys
    if 'If-Modified-Since' in request:
        try:
            date = parsedate_to_datetime(request['If-Modified-Since'])
            return date.tzinfo is not None and int(modified) <= date.timestamp()
        except (OverflowError, ValueError, TypeError, OSError):
            pass
    return False

class Handler(SimpleHTTPRequestHandler):
    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, '.wasm': 'application/wasm',
                      '.pck': 'application/octet-stream', '.js': 'text/javascript'}
    def list_directory(self, path):
        self.send_error(404)
    def end_headers(self):
        self.send_header('X-Content-Type-Options', 'nosniff')
        # Revalidate across exports while keeping local updates cheap.
        self.send_header('Cache-Control', 'no-cache')
        self.send_header('Vary', 'Accept-Encoding')
        super().end_headers()
    def send_head(self):
        target = Path(self.translate_path(self.path)).resolve()
        if not target.is_relative_to(Path(self.directory).resolve()):
            self.send_error(403)
            return
        if not target.is_file():
            return super().send_head()
        compressed = target.with_name(target.name + '.gz')
        encoded = (accepts_gzip(self.headers.get('Accept-Encoding', ''))
                   and compressed.is_file()
                   and compressed.resolve().is_relative_to(Path(self.directory).resolve())
                   and compressed.stat().st_mtime_ns >= target.stat().st_mtime_ns)
        try:
            body = (compressed if encoded else target).open('rb')
        except OSError:
            self.send_error(404)
            return
        info = os.fstat(body.fileno())
        tag = f'W/"{int(encoded)}-{info.st_ino:x}-{info.st_size:x}-{info.st_mtime_ns:x}"'
        fresh = unchanged(self.headers, tag, info.st_mtime)
        try:
            self.send_response(304 if fresh else 200)
            self.send_header('ETag', tag)
            self.send_header('Last-Modified', self.date_time_string(info.st_mtime))
            if not fresh:
                self.send_header('Content-Type', self.guess_type(str(target)))
                if encoded:
                    self.send_header('Content-Encoding', 'gzip')
                self.send_header('Content-Length', str(info.st_size))
            self.end_headers()
        except OSError:
            body.close()
            raise
        if fresh:
            body.close()
            return
        return body

if __name__ == '__main__':
    parser = ArgumentParser()
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parent.parent/'build'/'site')
    parser.add_argument('--bind',default='127.0.0.1')
    parser.add_argument('--port',type=int, default=3000)
    parser.add_argument('--pack', action='store_true')
    args=parser.parse_args()
    folder = args.root.resolve()
    if not (folder/'index.html').is_file():
        parser.error('Export Web to ' + str(folder) + ' first')
    if args.pack:
        prepare(folder)
    else:
        with ThreadingHTTPServer((args.bind, args.port), functools.partial(Handler, directory=str(folder))) as server:
            print(f'Qinglan Station http://{args.bind}:{args.port}/',flush=True)
            server.serve_forever()
