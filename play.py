#!/usr/bin/env python3
"""Play the offline Web build. Python 3.10+, standard library, localhost only."""
import argparse
import functools
import hashlib
from http.server import ThreadingHTTPServer
import json
from pathlib import Path
import re
import sys
import tempfile
import zlib
from tools import shipments, serve

BASE = Path(__file__).resolve().parent
SITE = BASE / "build" / "site"
GAME = "3ef9e048b64ca69a3f0dc07a7b17f7f221c95d1bee73e896c227c0745aa78adf"
SIZE = 190695184


def expand():
    """Restore the same .pck bytes as the desktop release. Do not trust partial files."""
    pack = bytearray()
    decoder = zlib.decompressobj(-15)
    for name in ("02.part", "03.part", "04.part", "05.part"):
        with (BASE / "data" / name).open("rb") as src:
            for piece in iter(lambda: src.read(512 * 1024), b""):
                pack.extend(decoder.decompress(piece, SIZE + 1 - len(pack)))
                if len(pack) > SIZE or decoder.unused_data or decoder.unconsumed_tail:
                    raise ValueError("游戏包长度不符，请重新解压到新目录。")
    if not decoder.eof or len(pack) != SIZE or hashlib.sha256(pack).hexdigest() != GAME:
        raise ValueError("没有收到完整的游戏包，请重新解压到新目录。")
    return bytes(pack)


def unpack(cache):
    """Use the original Godot exporter's directory order, split and verify every fragment."""
    packed = expand()
    entries = shipments.index(packed)
    later = shipments.selection(entries)
    (cache / "goods").mkdir()
    for family, first in (("quay", "index.pck"), ("rooms", "supper.pck")):
        chosen = [r for name, r in entries.items() if (name in later) == (family == "rooms")]
        archive = cache / (family + ".part")
        shipments.emit(packed, chosen, archive)
        shipments.boxes(archive, first, family)


def checked(root, name, size, digest):
    path = root / name
    if path.is_symlink() or not path.is_file() or path.stat().st_size != size:
        return False
    return hashlib.sha256(path.read_bytes()).hexdigest() == digest


def prepare():
    manifest = re.search(r"const info=({.+});", (SITE / "index.html").read_text("utf-8"))
    if not manifest:
        raise ValueError("找不到游戏清单。请重新解压到新目录。")
    info = json.loads(manifest[1])
    items = [(u.split("?")[0], n, h) for u, n, h in info["quay"] + info["rooms"]]
    for name, size, _ in items:
        if not re.fullmatch(r"(index\.pck|supper\.pck|goods/(quay|rooms)-\d\d\.bin)", name):
            raise ValueError("不认识的游戏数据。")
        if type(size) is not int or not 0 < size <= 6 * 1024 * 1024:
            raise ValueError("游戏数据大小不符。")
    if (SITE / "goods").is_symlink():
        raise ValueError("请把游戏解压到空目录。")
    if all(checked(SITE, *item) for item in items):
        return
    print("正在拆开小满的行李。这一步只需一次。", flush=True)
    with tempfile.TemporaryDirectory(dir=BASE, prefix="windbell-") as folder:
        staging = Path(folder)
        unpack(staging)
        if not all(checked(staging, *item) for item in items):
            raise ValueError("校验失败，请重新下载游戏包。")
        (SITE / "goods").mkdir(exist_ok=True)
        for name, *_ in items:
            (staging / name).replace(SITE / name)
    print("准备好了。", flush=True)


def main():
    parser = argparse.ArgumentParser(description="晴岚小站 · 风铃面包房，单人离线网页游戏")
    parser.add_argument("--port", type=int, default=3000)
    parser.add_argument("--prepare", action="store_true", help="只解压游戏，不启动服务器")
    args = parser.parse_args()
    if not 0 < args.port < 65536:
        parser.error("端口号应在 1 到 65535 之间。")
    prepare()
    if args.prepare:
        return
    handler = functools.partial(serve.Handler, directory=str(SITE))
    with ThreadingHTTPServer(("127.0.0.1", args.port), handler) as server:
        print(f"请在浏览器打开 http://127.0.0.1:{args.port}/", flush=True)
        print("保留这个窗口。玩好后按 Ctrl+C 关掉它。", flush=True)
        server.serve_forever()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
    except (OSError, zlib.error, ValueError) as problem:
        sys.exit(f"启动失败，{problem}。端口若已占用，可试试 --port 3010。")
