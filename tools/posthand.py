#!/usr/bin/env python3
"""Extract only the stroke centre-lines used on Xiaoman's five-line note.
Run with the path to npm's hanzi-writer-data-2.0.1.tgz, no network access.
The generated data file is included in the game and source distribution.
"""
from pathlib import Path
import json
import sys
import hashlib
import base64
import tarfile
from io import BytesIO

ROOT=Path(__file__).resolve().parents[1]
INTEGRITY='nbQwM+MaryGoq7pBMIZLCd3lFq03nXuJuwku1+6UbjL58uU+9OULVcMkoNvNuJSoIV7f1bbPRfD4D/LQa5S7qg=='
CHARS='阿浦这次换我寄给你上回的信收到啦想个花样明早今天面包房见们留三只甜卷杏派和各一两小满'
NOTICE="""## Modified 2026-12-25 for Windbell. Selected only the stroke medians
## of the Chinese characters used on Pu's note, from hanzi-writer-data
## 2.0.1 (Make Me A Hanzi), transcribed into a GDScript data dictionary.
## This file is freely redistributable and modifiable under the Arphic
## Public License. See licenses/ARPHICPL.TXT in the distribution.
## Copyright (C) 1999 Arphic Technology Co., Ltd. No warranty.
extends RefCounted
const PATHS={
"""

def write(data:bytes):
    if hashlib.sha512(data).digest()!=base64.b64decode(INTEGRITY):
        raise SystemExit('Expected the published archive of hanzi-writer-data 2.0.1')
    with tarfile.open(fileobj=BytesIO(data),mode='r:gz') as src:
        rows={}
        for ch in sorted(set(CHARS)):
            path=json.load(src.extractfile('package/'+ch+'.json'))
            rows[ch]=path['medians']
        (ROOT/'licenses/ARPHICPL.TXT').write_bytes(src.extractfile('package/ARPHICPL.TXT').read())
    body=',\n'.join('    "'+ch+'":'+json.dumps(strokes,separators=(',',':')) for ch,strokes in rows.items())
    (ROOT/'game/assets/fonts/posthand.gd').write_text(NOTICE+body+'}\n','utf8')
    print(len(rows),'characters and',sum(len(strokes) for strokes in rows.values()),'strokes')

if __name__=='__main__':
    write(Path(sys.argv[1]).read_bytes())
