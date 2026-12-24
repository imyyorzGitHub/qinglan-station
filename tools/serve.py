#!/usr/bin/env python3
"""Serve only the exported Godot Web game. Use --pack after each new export."""
from argparse import ArgumentParser
import functools
import gzip
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import shutil

def prepare(folder):
    for filename in ['index.wasm', 'index.pck', 'index.js']:
        src = folder / filename
        dst = folder / (filename + '.gz')
        with src.open('rb') as plain, gzip.GzipFile(str(dst), 'wb', compresslevel=7, mtime=0) as raw:
            shutil.copyfileobj(plain, raw)
        print(f'{filename}: {src.stat().st_size} -> {dst.stat().st_size}', flush=True)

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
        compressed = target.with_name(target.name + '.gz')
        if (target.is_file() and compressed.is_file()
            and compressed.stat().st_mtime >= target.stat().st_mtime
            and 'gzip' in self.headers.get('Accept-Encoding', '')):
            self.send_response(200)
            self.send_header('Content-type',self.guess_type(str(target)))
            self.send_header('Content-Encoding','gzip')
            self.send_header('Content-Length',str(compressed.stat().st_size))
            self.end_headers()
            return compressed.open('rb')
        return super().send_head()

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
