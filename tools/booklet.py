#!/usr/bin/env python3
"""Check all 18 scenic PNGs against the embedded game and put them in a ZIP."""
from pathlib import Path
import json
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tests'))
from return_ticket import unpack_ticket

ORIGIN = ROOT / 'game/assets/souvenirs/excursions.field'
NOTE = """晴岚一日试乘   ·   风铃面包房
十八张实机车票，含第一章后半段的情节。想先自己走一遍，可在标题直接选择「走进晴岚」。

整张票都是一份起点。请解压 ZIP，保留 PNG 原图。
在标题点「回程票」→「读入回程票」，选一张 PNG。也可以从桌面把原图拖到标题画面上。
「试乘这站」不动你的存档，结束或换站时清空这一次试乘。想带走刚才的成果，可以在暂停里导出一张自己的回程票。
「留作进度」会另存当前进度，并从原图里那一刻接着玩。只保留一份备份。回到标题选「回程票」→「上一份进度」可以换回来。
回程票装得下旅程和店章，装不下你阁楼里的三张照片。截图、翻拍或聊天工具压缩过的图片可能只剩风景。

01–18 也能从标题的「一日试乘」直接出发。按 T 打开，V 翻页，1 到 9 选这一页的第几行，E 出发。
触屏可以横划翻页。手柄按 Y 打开，肩键翻页，十字键选站，A 出发。
想看小满在风里做什么，先选 01。想试试改变一份配方能否修好风铃，选 02。
想在妈妈回港后走一段夜路，选 04。想经营海边的小摊，选 06。
想接手四份面团和六颗杏子，从空烤盘开始，读入 10。若沿着 11 或 12 走一趟，你会遇到两种不同的收摊时刻。
刚打完烊，想去海上放盏花灯，读入 13。阿穗还差一枚贝币，试试把木盘上的蜜拖到不同的地方。
读入 14，在门口跟阿浦击掌。这一炉剩一颗杏，也卖九枚。跟 02 的三只杏派比一比，能不能让烤盘多装下一枚贝币？
读入 15，长夏节的烤盘装满了，可怎么还比小火车少卖一枚？试试拨动算钱盒上蓝色的半圆。
读入 16，昨晚 08 号餐车的订单已经出炉。按 T 带路，到红旗前按两次空格，看看车后多了什么。
读入 17，杏花会的餐车订出 26 袋。拨拨小风车，看看两只纸蝶要找谁。能不能一袋不少，让两只都落在车票上？
读入 18，六种颜色都在，车也骑回家了。轻轻按下空格，听一听屋檐下的风铃。
试乘时点右侧「试乘」小票签，或用 F2 / 手柄开始键，可以随时换站。
"""

def pack(target):
    folder = ROOT / 'build/trips'
    routes = json.loads(ORIGIN.read_text('utf8'))
    files = sorted(folder.glob('[0-9][0-9]-*.png'))
    assert len(files) == len(routes) == 18
    for index, (path, (key, saved)) in enumerate(zip(files, routes.items()), start=1):
        assert path.name.startswith(f'{index:02d}-'), path
        payload = unpack_ticket(path)
        assert payload.pop('ticket_view') in range(3)
        assert payload == saved, (key, path)
    target.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(target, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=5) as bundle:
        bundle.writestr('晴岚一日试乘/读票说明.txt', NOTE.replace('\n', '\r\n').encode('utf-8-sig'))
        for path in files:
            bundle.write(path, '晴岚一日试乘/' + path.name)
    with zipfile.ZipFile(target) as bundle:
        assert not bundle.testzip()
    print('PASS', target, len(files), 'tickets')

if __name__ == '__main__':
    pack(Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT/'build/Windbell-Tickets.zip')
