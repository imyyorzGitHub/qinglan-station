"""Build a self-contained, deterministic, classic-script mini tool archive."""
from pathlib import Path
import argparse
import base64
import io
import json
import os
import re
import shutil
import subprocess as sp
import tempfile
import zipfile
import zlib

from geometry import GAME, HERE, geometry_size, HOMECOMING
import mix

CLIENT = HERE / 'client'
ART = GAME.parent / 'art'
OFFLINE = ('sky', 'canopy', 'meadow', 'ochre')
FILES = "math assets bridge screen readings renderer batches actors sound stream tide loaf ledger ground town quarters markets nectar trips carriage round keepsake syrup soda docks theatre skies stories playground garden journal daypass icons interface control paper main".split()


def compact(data):
    return json.dumps(data, ensure_ascii=False, separators=(",",":"))


def spans(raw):
    n = 72*1024
    return [base64.b64encode(raw[i:i+n]).decode("ascii") for i in range(0,len(raw),n)]


class Cargo:
    """Local typed data; the decompressor never handles executable code."""
    def __init__(self,output):
        self.parts = []
        self.buffer = []
        self.size = 0
        self.output = output

    def put(self,key,code):
        source = "window.Tides["+compact(key)+"]="+compact(code)+";\n"
        if len(source) + self.size > 420*1024 and self.buffer:
            self.flush()
        self.buffer.append(source)
        self.size += len(source)

    def put_bytes(self,key,raw):
        blob = zlib.compress(raw,9)[2:-4]
        self.put(key,[len(raw),spans(blob)])

    def flush(self):
        path = "cargo%02d.js" % (len(self.parts)+1)
        pre = "" if self.parts else "window.Tides=Object.create(null);\n"
        (self.output/path).write_text(pre+"".join(self.buffer))
        self.parts.append(path)
        self.size = 0
        self.buffer = []

    def geometry(self,work):
        data = json.loads((work/"sculpt.json").read_bytes())
        buf = (work/"sculpt.dat").read_bytes()
        if HOMECOMING:
            data["voices"]={}
            local = json.loads((CLIENT/"homecoming"/"voices.json").read_text())
            script_lines = "".join(f.read_text() for f in (CLIENT/"homecoming").glob("*.js"))
            names = set()
            for speaker, lines in local.items():
                cast = data["voices"].setdefault(speaker, {})
                for text, entry in lines.items():
                    assert text not in cast and entry[0] not in names
                    assert f'say("{speaker}","{text}"' in script_lines, text
                    syllables = 0
                    before = 0
                    for sounds, bounds in entry[1:]:
                        assert len(sounds.split())+1 == len(bounds)
                        assert before <= bounds[0] and all(x<y for x,y in zip(bounds,bounds[1:]))
                        syllables += len(bounds)-1
                        before = bounds[-1]
                    assert syllables == sum(ch.isalpha() for ch in text), text
                    names.add(entry[0])
                    cast[text] = entry
            assert names == {p.stem for p in mix.VOICE if p.parent.name=="homevoices"}
        self.put("deck",data)
        offset = sum(n * (len(data['bones'])*4+3*len(shift))*2 for n,_,_,shift in data['motion'].values())
        self.put_bytes("steps",buf[:offset])
        for key,spec in data["meshes"].items():
            end = offset + geometry_size(spec)
            self.put_bytes(key,buf[offset:end])
            offset = end
        assert offset == len(buf)


def sunlight(work,output,parts):
    """Project exactly the shipping meshes onto the island and the title set."""
    import hashlib
    # No runtime GLSL compilation for the static sun pass. The offline JS
    # pass reads the same transforms and compressed meshes as a player.
    source = "const window={};global.window=window;const tinf_uncompress=require('tiny-inflate');\n"
    source += "\n".join("require('./"+name+"');" for name in parts)
    for name in ("math","assets","ground","town"):
        source += "\n"+(CLIENT/(name+".js")).read_text()
    source += "\n"+next(line for line in (CLIENT/"renderer.js").read_text().splitlines()
                         if line.startswith("const FLAT="))
    source += "\n"+(HERE/"build"/"project_sun.cjs").read_text()
    digest=hashlib.sha256(source.encode())
    for key in parts:digest.update((output/key).read_bytes())
    stamp=digest.hexdigest()[:24]
    layers=[("island",2048),("porch",1024)]
    paths=[work/(name+"-"+stamp+".webp") for name,size in layers]
    if not all(p.exists() for p in paths):
        with tempfile.TemporaryDirectory(dir=work) as scratch:
            tmp=Path(scratch)
            sp.run(["node","-",str(tmp.resolve())],cwd=output,
                   input=source,text=True,check=True)
            for (name,size),path in zip(layers,paths):
                rgb=tmp/(name+".rgb")
                assert rgb.stat().st_size==size**2*3
                result=tmp/(name+".webp")
                sp.run(["ffmpeg","-loglevel","error","-nostdin","-y","-f","rawvideo",
                        "-s",f"{size}x{size}","-pix_fmt","rgb24","-i",rgb,
                        "-pix_fmt","bgra","-frames:v","1","-c:v","libwebp",
                        "-lossless","1","-compression_level","6",result],check=True)
                # Colour conversion or lossy compression can invalidate depth.
                back=sp.check_output(["ffmpeg","-loglevel","error","-nostdin","-i",result,
                                      "-f","rawvideo","-pix_fmt","rgb24","-"])
                assert back==rgb.read_bytes(),"Depth atlas did not survive encoding"
                result.replace(path)
    for (name,size),path in zip(layers,paths):
        shutil.copyfile(path,output/(name+".webp"))


def newer(dest, src):
    return dest.is_file() and dest.stat().st_mtime_ns > src.stat().st_mtime_ns


def textures(work,output):
    for name,size,quality in [("sky","2048:1024",87),("canopy","1024:1024",82),
                              ("meadow","512:512",84),("ochre","512:512",84),
                              ("headland","1024:1024",82),("copse","512:512",80)]:
        file = GAME/"assets"/"textures"/(name+".png")
        path = work / (name+str(quality)+".webp")
        if not newer(path,file):
            sp.run(["ffmpeg","-loglevel","error","-nostdin","-y","-i",file,
                    "-vf","scale="+size+":flags=lanczos","-c:v","libwebp",
                    "-compression_level","6","-q:v",str(quality),path],check=True)
        shutil.copyfile(path,output/(name+".webp"))


def brush_text(programs):
    """The Bell face is only used for headings, letter signatures and the map.

    Include the titles of *all* tickets, ships and letters, including
    unopened ones. Read the same JSON literals as the client without
    running the game on the build machine.
    """
    def table(name):
        declaration = re.search(r"\bconst\s+" + name + r"\s*=\s*(\[)",programs)
        if not declaration:
            raise ValueError("Missing title list " + name)
        return json.JSONDecoder().raw_decode(programs,declaration.start(1))[0]

    headings = ["风铃面包房 等风铃响 晚饭时间 晴岚港的夏天",
                "小镇海图 北 小满 同行的约定 各家的试吃单 第0123456789船",
                "风铃又响了 修铃 10 枚 红绸另加 1 枚 早船 我猜最多 早船收货 杏派涨价了",
                "杏花会 给妈妈留团面 四个小水手 今天的订单 归航日 早航日 赶集日 长夏节",
                "四种摆法 选哪盘 一盘也不漏 第一炉的账 今日收据"]
    headings.extend(re.findall(r'\breturn loafInk\("([^"]+)"',programs))
    headings.extend(row[0] for row in table("outings"))
    headings.extend(row[0]+row[1] for row in table("postLetters"))
    headings.extend(table("cruises"))
    # Literal headings inside journal leaves, and both arms of conditional
    # page titles such as 出港小票 and 航海账单.
    headings.extend(re.findall(r"<h2>([^'\"<]+)</h2>",programs))
    for title in re.findall(r"\breturn\s+pageShell\(([^,]+),",programs):
        words = re.findall(r"['\"]([^'\"]+)['\"]",title)
        if not words:
            raise ValueError("Declare brush glyphs for page title " + title)
        headings.extend(words)
    if HOMECOMING:
        headings.extend((
            "第一卷 第一张请柬 清晨的送别 两个心愿 多重最优 一样长的灯绸 相差丈 码头竞旗 纸船里的客人 灯鲸首航 海堤 风车 航线 运筹手账 分章试玩",
            "长夏节来吃早饭 谁家挂旗 挂起了戏班的旗 栈桥揭榜 风车坡下 第一位客人 门外的风 第一封回信 长夏节 货单 一条亮线",
            "晴岚港 生日夜 第一天 十岁的约定 十岁这一天 杏树下 水磨旁 灯塔下 外湾 海风吹来的地方",
            "今夜靠岸 邮船开走了 妈妈没赶上 灯塔引航 进港中 一起吹蜡烛 十岁生日快乐 三个人的生日 小满十岁 妈妈到家了",
            "窗边的留言 港口灯款 店里的账 手账收据 留样 试算 上限 运筹学 金帆小掌柜 十枚从哪里来",
            "阿浦的船餐 杏派 甜卷 袋子 红绸 用面 用杏 小镇 港口 栈桥",
        ))
    return ''.join(headings)


def typeset(work,output,phrase):
    from fontTools import subset
    from fontTools.ttLib import TTFont
    import hashlib
    # The brush subset is for the signboard and titles. Simplified Chinese
    # running text uses the device's UI font.
    glyphs = ''.join(sorted(set(re.findall(r"[\u3000-\u9fffA-Za-z0-9]",phrase))))
    source = ART/"fonts"/"MaShanZheng-Regular.ttf"
    checksum = hashlib.sha256(source.read_bytes())
    checksum.update(glyphs.encode())
    target = work / ("seal-"+checksum.hexdigest()[:16]+".woff2")
    if not target.exists():
        font = TTFont(source,recalcTimestamp=False)
        missing = set(map(ord,glyphs)).difference(font.getBestCmap())
        if missing:
            raise ValueError("Missing title glyphs: "+''.join(map(chr,sorted(missing))))
        cfg = subset.Options()
        cfg.name_IDs = ['*']
        cfg.name_languages = ['*']
        pick = subset.Subsetter(options=cfg)
        pick.populate(text=glyphs)
        pick.subset(font)
        font.flavor = 'woff2'
        font.save(target)
    shutil.copyfile(target,output/"seal.woff2")


def script(path):
    return '<script defer src="./'+path+'"></script>'


def check_scenes(files):
    # The registry is shared by every chapter. Prevent an otherwise silent
    # overwrite (e.g. the family photo and the keepsake carriage).
    known = {}
    destinations = set()
    for f in files:
        text = f.read_text()
        for name in re.findall(r"\broutes\.(\w+)\s*=\s*\{", text):
            if name in known:
                raise ValueError(f"Duplicate scene {name}: {known[name]} and {f.name}")
            known[name] = f.name
        destinations.update(re.findall(r"""\bsetStage\(\s*["'](\w+)["']""", text))
    missing = destinations.difference(known)
    if missing:
        raise ValueError("Unregistered scenes: " + ", ".join(sorted(missing)))


def js_code(out,debug):
    tiny = Path(sp.check_output(["node","-p",'require.resolve("tiny-inflate")'],text=True).strip())
    vendor = tiny.read_text().split("module.exports")[0]
    lic = (tiny.parent/"LICENSE").read_text()
    type_lic = (GAME.parent/'licenses'/'MaShanZheng-OFL.txt').read_text()
    files = [CLIENT/(fn+".js") for fn in FILES]
    check_scenes(files)
    if set(CLIENT.glob("*.js")) != set(files):
        raise ValueError("Scripts on disk and FILES disagree")
    if HOMECOMING:
        files.remove(CLIENT/"stream.js")
        morning=CLIENT/"homecoming"
        chapter=[morning/(name+".js") for name in
                 "reels day town corners bench notebook samples market beacon sunset birthday voyage paperboat freight ribbons wash nightpost longtable lookout plot logbook".split()]
        if set(morning.glob("*.js"))!=set(chapter):
            raise ValueError("Homecoming chapter files disagree")
        files[-1:-1]=chapter
    if debug:
        files.append(HERE/'tests'/'probe.js')
    if HOMECOMING and debug:
        files.append(HERE/'tests'/'home_probe.js')
    programs = "\n".join(f.read_text() for f in files)
    shaders = {p.stem:p.read_text() for p in sorted((CLIENT/"shaders").glob("*.glsl"))}
    shaders['lantern'] = shaders['lantern'].replace('#include spinal', (GAME/"shaders"/"spine.gdshaderinc").read_text())
    shaders['ink'] = (GAME/"shaders"/"strokes.gdshaderinc").read_text()
    shaders = {name:re.sub(r'(?m)^\s*//[^\n]*', '', shader) for name,shader in shaders.items()}
    raw = '(()=>{"use strict";\n'+vendor+'\nconst GLSL='+compact(shaders)+';\n'+programs+"})();\n"
    if debug:
        sp.run(["node","--check"],input=raw,text=True,check=True)
    else:
        raw = sp.run(["terser","--ecma","2017","--mangle","--compress","passes=2"],
                     input=raw,text=True,stdout=sp.PIPE,check=True).stdout
    out.write_text("/*! tiny-inflate\n"+lic+"\nBrush face\n"+type_lic+"*/\n"+raw)
    return programs


def zip_output(bundle,target):
    with zipfile.ZipFile(target,"w",zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
        for file in sorted(bundle.rglob("*")):
            if file.is_file():
                info = zipfile.ZipInfo(file.relative_to(bundle).as_posix(),(2026,1,1,0,0,0))
                info.external_attr = 0o100644 << 16
                archive.writestr(info,file.read_bytes(),zipfile.ZIP_DEFLATED,9)


def compatibility_css(css):
    # Alpha hex was still experimental in Chromium 61. A single such stop
    # invalidates an entire gradient, shadow list or button background.
    def rgba(match):
        digits=match[1]
        if len(digits)==4:
            digits="".join(c*2 for c in digits)
        r,g,b,a=bytes.fromhex(digits)
        return f"rgba({r},{g},{b},{a/255:.5f})"
    return re.sub(r"#([a-fA-F0-9]{4}(?:[a-fA-F0-9]{4})?)\b",rgba,css)


def build(work,output,debug):
    work.mkdir(exist_ok=True,parents=True)
    cargo = Cargo(output)
    cargo.geometry(work)
    cargo.flush()
    sunlight(work,output,cargo.parts)
    # Read the host and start image decoding as soon as the catalogue is
    # available. All scripts stay external, local and statically declared.
    assert len(cargo.parts)>1
    assert '"steps"' in (output/cargo.parts[0]).read_text()
    last_model=cargo.parts[-1]
    paths=[cargo.parts[0],'harbour.js',*cargo.parts[1:]]
    textures(work,output)
    if not (debug and os.environ.get("HARBOUR_MUTE_TESTS")):
        cargo.put("volumes",mix.levels())
        reels,tracks=mix.resources(work)
        if reels:cargo.put("reels",reels)
        for key,track in tracks:
            cargo.put("s_"+key,spans(track.read_bytes()))
        cargo.flush()
        paths.extend(cargo.parts[len(paths)-1:])
    html = (CLIENT/'index.html').read_text()
    badge = (CLIENT/'bell.svg').read_text()
    if HOMECOMING:
        # The loading screen and browser tab are part of the opening shot.
        # Use the same airmail motif as the physical envelope in her hands.
        badge = (CLIENT/'homecoming'/'postage.svg').read_text()
        letter = (CLIENT/'homecoming'/'ship-mail.svg').read_text()
        start = html.index('<svg class="dawn-bell"')
        stop = html.index('</svg>', start) + len('</svg>')
        envelope = letter.replace('<svg ', '<svg aria-hidden="true" class="dawn-airmail" ', 1)
        html = html[:start] + envelope.rstrip() + html[stop:]
        html = html.replace('麦粒在窗台等你…','从海上捎来的信…')
        html = html.replace('<title>风铃面包房</title>', '<title>风铃面包房 · 第一张请柬</title>')
        html = html.replace('晴 岚 港　·　第 一 章', '晴 岚 港　·　第 一 卷')
        html = html.replace('和小满一起开店，赶在妈妈归航前修好风铃。','妈妈的邮船今晚到港。小满要和她一起吹生日蜡烛。')
    # Chrome can fetch the implicit website icon long after the host went offline.
    icon = base64.b64encode(badge.encode()).decode("ascii")
    html = html.replace('href="./bell.svg"', 'href="data:image/svg+xml;base64,'+icon+'"')
    html = html.replace('<!--scripts-->','\n'.join(map(script,paths)))
    html = html.replace(script(last_model),script(last_model).replace(' defer ', ' defer id="scenery-end" '))
    (output/'index.html').write_text(html)
    styles=(CLIENT/'sea.css').read_text()
    if HOMECOMING:
        styles=styles.replace(".dawn-bell",".dawn-airmail")
        styles+="\n"+(CLIENT/"homecoming"/"shore.css").read_text()
        styles+="\n"+(CLIENT/"homecoming"/"tide.css").read_text()
    (output/'sea.css').write_text(compatibility_css(styles))
    source = js_code(output/'harbour.js',debug)
    typeset(work,output,brush_text(source))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("work",type=Path)
    ap.add_argument("directory",type=Path)
    ap.add_argument("--probe",action="store_true",help="development-only instrumentation")
    ap.add_argument("--archive",type=Path)
    args = ap.parse_args()
    dest = args.directory.resolve()
    dest.mkdir(parents=True,exist_ok=True)
    assert not args.probe or not args.archive
    with tempfile.TemporaryDirectory(dir=args.work) as temp:
        output = Path(temp)
        build(args.work.resolve(),output,args.probe)
        marker = args.work/(dest.name+'.mobile-files')
        current = [p.name for p in output.iterdir()]
        if marker.exists() and json.loads(marker.read_text())[0]==str(dest):
            for previous in json.loads(marker.read_text())[1]:
                if previous not in current and Path(previous).name==previous:
                    (dest/previous).unlink(missing_ok=True)
        for name in current:
            shutil.copyfile(output/name, dest/name)
        marker.write_text(compact([str(dest),current]))
        total = sum(p.stat().st_size for p in output.iterdir())
        print(f"{dest}: {len(current)} local files, {total:,} bytes")
        if args.archive:
            args.archive.parent.mkdir(parents=True,exist_ok=True)
            zip_output(output,args.archive)
            print(f"{args.archive}: {args.archive.stat().st_size:,} bytes")
