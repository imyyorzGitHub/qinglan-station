#!/bin/sh
# Rebuild the local game ZIP, check its contents and extract it.
# This file never starts the game, connects to the network, or needs sudo.
set -eu
cd -P "$(dirname "$0")"
out='Windbell-0.1.0-Linux.zip'
if [ -e "$out" ] || [ -L "$out" ] || [ -e 'Windbell-Linux' ] || [ -L 'Windbell-Linux' ]; then
    printf '这份游戏已经解开过了。重试请用新目录。\n' >&2
    exit 1
fi
printf '拼合本机游戏包…\n'
set -C
cat data/01.part data/02.part data/03.part data/04.part data/05.part data/06.part > "$out"
[ "$(wc -c < "$out" | tr -d '[:space:]')" = '214970577' ] || {
    printf '没有收到完整的文件，先不要打开。请重新解压下载的压缩包。\n' >&2
    exit 1
}
if command -v sha256sum >/dev/null 2>&1; then
    actual=$(sha256sum "$out")
elif command -v shasum >/dev/null 2>&1; then
    actual=$(shasum -a 256 "$out")
else
    printf '已生成 %s。可以用系统解压工具打开。\n' "$out"
    exit 0
fi
if [ "09c5daa697178b72d974377db239c3afecc64e795e3c1a9a6f5601cee13e756d" != "${actual%% *}" ]; then
    printf '校验没通过，先不要打开。请重新下载。\n' >&2
    exit 1
fi
printf 'SHA-256 校验通过，正在解压…\n'
if command -v unzip >/dev/null 2>&1; then
    unzip -qn "$out"
    printf '完成。请执行 ./Windbell-Linux/Windbell.x86_64\n'
else
    printf '已生成 %s。可以用系统解压工具打开。\n' "$out"
fi
