"""Make one local, offline web-play file from an inspected production ZIP.

An optional distribution for browsers with WebGL. It never goes into the
MiniTool package. Keep original script order, model/audio bytes and
the loader's error handling. No fetch redirector or browser polyfill.
"""
import argparse
from base64 import b64encode
from hashlib import sha256
from pathlib import Path
import re
import sys
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tests"))
from archive import inspect_bundle


def data_uri(mime, content):
    return "data:" + mime + ";base64," + b64encode(content).decode("ascii")


def browser_shelf(program):
    """Attach the browser-only storage adapter to the game's existing
    read/validate/serial-write path. The mini tool does not ship this code.
    Fail the build if Terser changes the shape of the feature test.
    """
    binder = Path(__file__).with_name("browser_shelf.js").read_text().strip()
    predicate = r'([\w$]+)\.available=([\w$]+)\(9460,"getStorage"\)&&\2\(9460,"setStorage"\)'
    program, count = re.subn(predicate,lambda m:m.group()+"||(\n"+binder+"("+m[1]+"))",program)
    assert count == 1, "storage capability test changed"
    return (program.replace("小红书提供的本地空间", "本浏览器的本地空间")
            .replace("没能连接小红书存档", "未开启浏览器存档")
            .replace("小红书还没确认写入", "浏览器还没确认写入"))


def browser_files(src):
    """HTTP play keeps the staged loader and separate asset URLs."""
    source = inspect_bundle(src)["sha256"]
    with ZipFile(src) as z:
        data = {key:z.read(key) for key in z.namelist()}
    data["harbour.js"] = browser_shelf(data["harbour.js"].decode("utf-8")).encode("utf-8")
    html = data["index.html"].decode("utf-8")
    html = html.replace("请退出小工具再打开一次。","请用支持 WebGL 的浏览器打开。")
    html = html.replace('<head>', '<head>\n<!-- Browser edition / Windbell.zip SHA-256 '+source+' -->')
    data["index.html"] = html.encode("utf-8")
    return data


def single_page(src):
    source = inspect_bundle(src)["sha256"]
    with ZipFile(src) as z:
        entries = {key:z.read(key) for key in z.namelist()}
    html = entries.pop("index.html").decode("utf-8")
    css = entries.pop("sea.css").decode("utf-8")
    textures = {k[:-5]:data_uri("image/webp", entries.pop(k))
                for k in sorted(entries) if k.endswith(".webp")}
    font = data_uri("font/woff2", entries.pop("seal.woff2"))
    css = css.replace("./seal.woff2",font).replace("./sky.webp",textures["sky"])
    assert "url(./" not in css and "</style" not in css
    scripts,hashes=[],[]
    def script(m):
        path = m.group(2)
        payload = entries.pop(path)
        if path == "harbour.js":
            # The release uses img.src="./"+name+".webp". Fail loudly if the
            # compiler stops emitting a single, identifiable asset expression.
            JS = payload.decode("utf-8")
            assert "windbell.birthday" in JS
            JS, n = re.subn(r'''\.src=["']\./["']\+([\w$]+)\+["']\.webp["']''',
                            r'.src=document.getElementById("wb-tex-"+\1).textContent', JS)
            assert n == 1, "texture loader changed"
            payload = browser_shelf(JS).encode("utf-8")
        # Execute after the body, in the original order. With no external
        # scene tag the game uses its DOMContentLoaded readiness path.
        assert not re.search(rb"</?script|<!--",payload,re.IGNORECASE)
        assert b"\r" not in payload
        hashes.append("'sha256-"+b64encode(sha256(payload).digest()).decode("ascii")+"'")
        scripts.append("<script>"+payload.decode("utf-8")+"</script>")
        return ""
    html = re.sub(r'(<script defer(?: id="[\w-]+")? src=")\./([\w-]+\.js)"></script>',script,html)
    assert not entries, sorted(entries)
    tag = '<link rel="stylesheet" href="./sea.css">'
    assets = "\n".join('<script type="application/octet-stream" id="wb-tex-'+k+'">'+v+'</script>'
                       for k,v in textures.items())
    assert html.count(tag) == 1
    policy=("default-src 'none'; script-src "+" ".join(hashes)+"; style-src 'unsafe-inline'; "
            "font-src data:; img-src data: blob:; media-src 'none'; connect-src 'none'; "
            "form-action 'none'; base-uri 'none'")
    meta='<meta http-equiv="Content-Security-Policy" content="'+policy+'">'
    html = html.replace('<meta charset="UTF-8">','<meta charset="UTF-8">\n'+meta)
    html = html.replace("</body>","\n".join(scripts)+"\n</body>")
    html = html.replace(tag, '<style>'+css+'</style>\n'+assets)
    assert "<title>风铃面包房 · 第一张请柬</title>" in html
    html = html.replace("请退出小工具再打开一次。","请用支持 WebGL 的浏览器打开。")
    html = html.replace('<head>', '<head>\n<!-- Browser edition / Windbell.zip SHA-256 '+source+' -->')
    assert 'src="./' not in html and 'href="./' not in html
    return html.encode("utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--web", type=Path, help="Also write the HTTP edition into a new or empty directory")
    args = parser.parse_args()
    assert args.out.suffix==".html" and args.out.resolve()!=args.zip.resolve()
    result = single_page(args.zip)
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_bytes(result)
    print(args.out, len(result),"bytes",sha256(result).hexdigest())
    if args.web:
        args.web.mkdir(parents=True, exist_ok=True)
        if any(args.web.iterdir()):
            parser.error("Choose a new or empty --web directory")
        for filename, data in browser_files(args.zip).items():
            with (args.web/filename).open("xb") as dest:
                dest.write(data)
        print("For HTTP play only", args.web)
