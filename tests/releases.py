"""Verify an offline set of downloads from one export. Does not start a game.

Check the launchers, all licences and the exact bytes of each game resource
across Linux, Windows, macOS and the two reassembled Web packs. Use --source
to also compare the source archive to the tracked tree at HEAD.
"""
from argparse import ArgumentParser
from hashlib import sha256
import json
from pathlib import Path
import re
import struct
import subprocess
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from package import VERSION, mac_app, single, digest, TITLE
from shipments import index, require


def resource_hashes(data):
    entries = index(data)
    block = memoryview(data)
    return {name: sha256(block[r.start:r.start + r.size]).digest() for name, r in entries.items()}


def read_into(archive, name, buffer, pos):
    length = archive.getinfo(name).file_size
    view = memoryview(buffer)[pos:pos + length]
    require(len(view) == length, "Unexpected size " + name)
    with archive.open(name) as stream:
        for p in range(0, length, 1024 * 1024):
            part = view[p:p + 1024 * 1024]
            require(stream.readinto(part) == len(part), "Short read " + name)
    return view


def desktop(platform, archive):
    first = "Windbell-" + platform + "/"
    if platform == "Linux":
        exe = archive.getinfo(first + "Windbell.x86_64")
        require(exe.external_attr >> 16 & 0o111, "Missing execute bit")
        with archive.open(exe) as stream:
            data = stream.read(64)
        require(data[:7] == b"\x7fELF\x02\x01\x01" and data[18:20] == b"\x3e\0", "Expected x64 ELF")
    if platform == "Windows":
        with archive.open(first + "Windbell.exe") as stream:
            data = stream.read(4096)
        pe, = struct.unpack_from("<I", data, 60)
        require(data[:2] == b"MZ" and data[pe:pe + 6] == b"PE\0\0\x64\x86", "Expected x64 PE")
        require(data[pe + 24:pe + 26] == b"\x0b\x02" and data[pe + 92:pe + 94] == b"\x02\0",
                "Expected PE32+ Windows GUI")
    if platform == "macOS":
        mac_app(archive)
        name = single(archive, "/Resources/" + TITLE + ".pck")
    else:
        name = first + "Windbell.pck"
    raw = bytearray(archive.getinfo(name).file_size)
    read_into(archive, name, raw, 0)
    return resource_hashes(raw)


def web(archive):
    folder = "Windbell-Web/build/site/"
    with archive.open(folder + "index.wasm") as stream:
        require(stream.read(8) == b"\0asm\x01\0\0\0", "Expected WebAssembly")
    require(archive.read("Windbell-Web/tools/serve.py") == (ROOT / "tools/serve.py").read_bytes(),
            "Unexpected local Web server")
    page = archive.read(folder + "index.html").decode("utf8")
    info = json.loads(re.search(r"const info=({.+});", page)[1])
    result = {}
    for key, size in (("quay", "primary"), ("rooms", "size")):
        raw = bytearray(info[size])
        pos = 0
        for url, length, sha in info[key]:
            name = folder + url.split("?")[0]
            fragment = read_into(archive, name, raw, pos)
            require(len(fragment) == length and sha256(fragment).hexdigest() == sha,
                    "Bad Web fragment " + name)
            pos += length
            del fragment
        require(pos == len(raw), "Incomplete Web package " + key)
        found = resource_hashes(raw)
        require(result.keys().isdisjoint(found), "Web packages overlap")
        result.update(found)
        del raw
    return result


def read_release(folder, platform):
    path = folder / f"Windbell-{VERSION}-{platform}.zip"
    with ZipFile(path) as archive:
        notes = archive.read(single(archive, "开始游戏.txt")).decode("utf-8-sig")
        require(TITLE in notes and platform in notes, "Missing release instructions")
        for f in (ROOT / "licenses").iterdir():
            if f.suffix.lower() == ".txt":
                require(f.read_bytes() == archive.read(single(archive, "licenses/" + f.name)),
                        "Licence changed or missing " + f.name)
        require((ROOT / "game/assets/fonts/posthand.gd").read_bytes() ==
                archive.read(single(archive, "licenses/Posthand-Strokes.txt")), "Missing editable strokes")
        result = web(archive) if platform == "Web" else desktop(platform, archive)
    print(platform, len(result), "resources", flush=True)
    return result


def source(folder):
    name = folder / f"Windbell-{VERSION}-Source.zip"
    prefix = f"Windbell-{VERSION}/"
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=ROOT)
    with ZipFile(name) as archive:
        require(archive.comment == git("rev-parse", "HEAD").strip(), "Source built at another revision")
        names = [n for n in archive.namelist() if not n.endswith("/")]
        tree = git("ls-tree", "--name-only", "-rz", "HEAD").decode("utf8").split("\0")[:-1]
        require(sorted(prefix + n for n in tree) == sorted(names), "Unexpected source file set")
        for n in tree:
            with archive.open(prefix + n) as saved, (ROOT / n).open("rb") as original:
                require(digest(saved) == digest(original), "Source differs from working tree " + n)
    print(f"{len(names)} tracked files in source archive {archive.comment.decode('ascii')}")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, nargs="?", default=ROOT / "build/release")
    parser.add_argument("--source", action="store_true")
    opt = parser.parse_args()
    reference = read_release(opt.folder, "Linux")
    require(not any(n.startswith("tests/") for n in reference), "Test files in release")
    for key in ("project.binary", "main.gdc", "assets/souvenirs/excursions.field"):
        require(key in reference, "Missing " + key)
    startup = "assets/first_light.png"
    require(reference.get(startup) == sha256((ROOT / "game" / startup).read_bytes()).digest(),
            "Missing or changed morning illustration")
    for item in ("Windows", "macOS", "Web"):
        actual = read_release(opt.folder, item)
        diff = sorted(n for n in actual.keys() | reference.keys() if actual.get(n) != reference.get(n))
        require(not diff, f"{item} has {len(diff)} mismatched entries " + ", ".join(diff[:10]))
    print("Same resource bytes in all four releases.")
    if opt.source:
        source(opt.folder)
