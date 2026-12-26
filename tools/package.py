#!/usr/bin/env python3
"""Make player archives and check their contents. Never publish anything.

Run tools/build.sh first. Source is optional and uses precisely the tracked
tree at HEAD. Leave the contents and attributes of the signed Mac app intact.
"""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import plistlib
import re
import shutil
import stat
import struct
import subprocess
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

from shipments import require

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
PROJECT = (ROOT / "game/project.godot").read_text("utf8")
VERSION = re.search(r'^config/version="([0-9.]+)"', PROJECT, re.M)[1]
TITLE = re.search(r'^config/name="(.+)"', PROJECT, re.M)[1]
DESKTOP = {"Windows": ("win", "Windbell.exe"), "Linux": ("linux", "Windbell.x86_64")}
PACKS = (*DESKTOP, "macOS", "Web", "Source")
LAUNCH = {
    "Windows": (
        "Windows x86-64\n"
        "完整解压，在同一文件夹保留 Windbell.exe 和 Windbell.pck，打开 Windbell.exe。\n"
        "此版未签名。若电脑限制启动，可选网页版。"
    ),
    "Linux": (
        "Linux x86-64\n"
        "完整解压，让 Windbell.x86_64 和 Windbell.pck 留在同一文件夹。\n"
        "在这个文件夹执行 ./Windbell.x86_64\n"
        "若解压器没有保留执行权限，可先执行 chmod +x Windbell.x86_64"
    ),
    "macOS": (
        "macOS 通用版，适用 Apple 芯片和 Intel\n"
        f"完整解压，打开「{TITLE}.app」。\n"
        "此版由 Godot 本地临时签名，未经过 Apple 公证。若系统拒绝打开，可选网页版。"
    ),
    "Web": (
        "本机网页版，需 Python 3.10 或更高版本及支持 WebGL 2 的浏览器。\n"
        "完整解压，在这个目录打开终端，运行下面一行。\n\n"
        "  python3 tools/serve.py --port 3000\n\n"
        "Windows 也可以使用 py -3 tools/serve.py --port 3000\n"
        "保持终端打开，浏览器访问 http://127.0.0.1:3000/ 。请用相同的地址继续上次的旅程。\n"
        "游戏从本机读取所有资源，直接双击 index.html 无法加载。关闭后在终端按 Ctrl+C。\n"
        "请保留 build/site 下的所有文件，包含 goods 和 licenses 两个目录。"
    ),
}


def digest(stream):
    h = hashlib.sha256()
    for data in iter(lambda: stream.read(1024 * 1024), b""):
        h.update(data)
    return h.hexdigest()


def checked(data, name, path):
    """Only allow the plain files selected for this specific release."""
    require(not path.is_symlink() and path.is_file(), "Missing export " + str(path))
    require(name not in data, "Duplicate entry " + name)
    data[name] = path


def web(data):
    folder = BUILD / "site"
    prefix = "build/site/"
    # The manifest is authoritative. Ignore leftovers from older exports.
    for name in ("index.html", "index.js", "index.wasm", "index.png", "index.icon.png",
                 "index.apple-touch-icon.png", "index.audio.position.worklet.js",
                 "index.audio.worklet.js", "firstlight.js", "morning.ttf", "harbour.jpg", "sill.bin"):
        checked(data, prefix + name, folder / name)
    page = (folder / "index.html").read_text("utf8")
    info = json.loads(re.search(r'const info=({.+});', page)[1])
    for group, total in (("quay", "primary"), ("rooms", "size")):
        size = 0
        for url, length, sha in info[group]:
            name = url.split("?", 1)[0]
            require(re.fullmatch(r"(index\.pck|supper\.pck|goods/(quay|rooms)-[0-9]+\.bin)", name),
                    "Unexpected Web resource " + name)
            path = folder / name
            checked(data, prefix + name, path)
            with path.open("rb") as f:
                require(path.stat().st_size == length and digest(f) == sha, "Changed Web resource " + name)
            size += length
        require(size == info[total], "Incomplete Web pack " + group)
    checked(data, "tools/serve.py", ROOT / "tools/serve.py")


def single(archive, suffix):
    matches = [n for n in archive.namelist() if n.endswith(suffix)]
    require(len(matches) == 1, f"Expected one {suffix} in {archive.filename}")
    return matches[0]


def mac_app(archive):
    base = TITLE + ".app/Contents/"
    settings = plistlib.loads(archive.read(base + "Info.plist"))
    require(settings["CFBundleIdentifier"] == "org.qinglan.windbell", "Bad bundle identifier")
    require(settings["CFBundleShortVersionString"] == VERSION == settings["CFBundleVersion"],
            "Bad Mac version")
    require(archive.getinfo(base + "_CodeSignature/CodeResources").file_size, "Unsigned app")
    exe = base + "MacOS/" + settings["CFBundleExecutable"]
    with archive.open(exe) as binary:
        magic, count = struct.unpack(">II", binary.read(8))
        require(magic == 0xcafebabe and count == 2, "Expected universal binary")
        cpus = {struct.unpack(">IIIII", binary.read(20))[0] for _ in range(count)}
        require(cpus == {0x1000007, 0x100000c}, "Missing Mac architecture")
    require(archive.getinfo(exe).external_attr >> 16 & 0o111, "Mac binary lost execute bit")


def put(archive, path, name, executable=False):
    info = ZipInfo.from_file(path, arcname=name)
    info.create_system = 3
    info.external_attr = (stat.S_IFREG | (0o755 if executable else 0o644)) << 16
    info.compress_type = ZIP_DEFLATED
    with path.open("rb") as source, archive.open(info, "w") as target:
        shutil.copyfileobj(source, target, 1024 * 1024)


def for_players(platform, pending):
    data = {}
    if platform in DESKTOP:
        directory, name = DESKTOP[platform]
        for n in (name, "Windbell.pck"):
            checked(data, n, BUILD / directory / n)
    elif platform == "Web":
        web(data)
    if platform == "macOS":
        shutil.copyfile(BUILD / "mac/Windbell.zip", pending)
    else:
        with ZipFile(pending, "w"):
            pass
    prefix = "" if platform == "macOS" else "Windbell-" + platform + "/"
    licences = ("build/site/" if platform == "Web" else "") + "licenses/"
    for f in sorted((ROOT / "licenses").glob("*")):
        if f.suffix.lower() == ".txt":
            checked(data, licences + f.name, f)
    require(licences + "ARPHICPL.TXT" in data, "Missing stroke licence")
    # Keep the edit notice and selected pen strokes readable even if the
    # copy in the Godot pack uses the engine's binary script format.
    checked(data, licences + "Posthand-Strokes.txt", ROOT / "game/assets/fonts/posthand.gd")
    with ZipFile(pending, "a", compression=ZIP_DEFLATED) as z:
        notes = LAUNCH[platform] + "\n\n" + (ROOT / "docs/开始游戏.txt").read_text("utf8")
        z.writestr(prefix + "开始游戏.txt", notes.replace("\n", "\r\n").encode("utf-8-sig"))
        for name, path in data.items():
            put(z, path, prefix + name, name.endswith((".x86_64", "serve.py")))


def build(out, platform):
    dest = out / f"Windbell-{VERSION}-{platform}.zip"
    pending = dest.with_suffix(".zip.new")
    if platform == "Source":
        subprocess.run(["git", "archive", "--format=zip", f"--prefix=Windbell-{VERSION}/",
                        "--output", pending, "HEAD"], check=True, cwd=ROOT)
    else:
        for_players(platform, pending)
    with ZipFile(pending) as z:
        names = z.namelist()
        require(len(set(names)) == len(names), "Repeated zip entry")
        for n in names:
            p = PurePosixPath(n)
            require(not p.is_absolute() and ".." not in p.parts and "\\" not in n, n)
        if platform == "Source":
            single(z, "/game/project.godot")
            single(z, "/art/children.py")
            single(z, "/game/assets/souvenirs/excursions.field")
            require(any(n.endswith(".blend") for n in names), "Missing Blender sources")
        else:
            single(z, "开始游戏.txt")
            single(z, "licenses/ARPHICPL.TXT")
        if platform == "macOS":
            mac_app(z)
        if platform in (*DESKTOP, "macOS"):
            single(z, ".pck")
        if platform == "Linux":
            info = z.getinfo(single(z, "Windbell.x86_64"))
            require(info.external_attr >> 16 & 0o111, "Linux binary lost execute bit")
        if platform == "Web":
            single(z, "index.wasm")
            single(z, "supper.pck")
            single(z, "goods/rooms-01.bin")
        bad = z.testzip()
        require(bad is None, "CRC mismatch " + str(bad))
    pending.replace(dest)
    with dest.open("rb") as stream:
        print(f"{digest(stream)}  {dest.name}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=BUILD / "release")
    parser.add_argument("--only", choices=PACKS, nargs="+", default=PACKS)
    args = parser.parse_args()
    dest = args.out.resolve()
    dest.mkdir(parents=True, exist_ok=True)
    for platform in args.only:
        build(dest, platform)


if __name__ == "__main__":
    main()
