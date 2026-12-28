"""Isolate the CPU and retained JS heap cost of the package's data scripts.

Every fixture is a fresh local Chromium context under the release CSP, and
only loads byte-for-byte copies of production data scripts. No 3D drawing,
injected SDK, storage, music decoding, transfer or developer hooks. Results
exclude the game and are not a measure of launch time on a phone.
"""
import argparse
import json
from pathlib import Path
import re
from statistics import median
import tempfile
from zipfile import ZipFile

from archive import inspect_bundle
from mobile_page import browser, mobile


def one(client,url,expected):
    errors=[]
    p=mobile(client,(390,844),errors=errors)
    try:
        dev=p.context.new_cdp_session(p)
        dev.send("Network.setCacheDisabled",{"cacheDisabled":True})
        dev.send("Performance.enable",{"timeDomain":"threadTicks"})
        p.goto(url)
        data={m["name"]:m["value"] for m in dev.send("Performance.getMetrics")["metrics"]}
        assert not errors,errors
        sizes=p.evaluate("""()=>{
            const obj=window.Tides||{};
            const audio=Object.keys(obj).filter(v=>v.startsWith("s_")).length;
            const models=obj.deck?Object.keys(obj.deck.meshes).filter(v=>obj[v]).length:0;
            return [models,audio];
        }""")
        assert sizes==expected,(sizes,expected)
        dev.send("HeapProfiler.collectGarbage")
        heap=dev.send("Runtime.getHeapUsage")
        return dict(compile_ms=round(data["V8CompileDuration"]*1000,2),
                    script_ms=round(data["ScriptDuration"]*1000,2),
                    retained_MiB=round(heap["usedSize"]/1024**2,3))
    finally:
        p.context.close()


def costs(path,runs):
    assert 3<=runs<=21
    meta=inspect_bundle(path)
    report={"sha256":meta["sha256"],"engine":"chromium","cases":{}}
    with tempfile.TemporaryDirectory() as d,ZipFile(path) as z:
        root=Path(d)
        scripts=sorted(n for n in z.namelist() if re.fullmatch(r"cargo\d\d\.js",n))
        model_end=re.search('id="scenery-end" src="\\./(cargo[0-9]+\\.js)"',
                            z.read("index.html").decode())[1]
        for n in scripts:
            (root/n).write_bytes(z.read(n))
        scenes=[("blank",[],[0,0]),
                ("models",scripts[:scripts.index(model_end)+1],[meta["models"],0]),
                ("all",scripts,[meta["models"],meta["sounds"]])]
        for name,files,expected in scenes:
            entry='<!doctype html><html lang="zh-CN"><meta charset="utf-8">'
            entry+=''.join('<script defer src="./'+n+'"></script>' for n in files)
            (root/(name+".html")).write_text(entry+'<body>风铃</body></html>')
            report["cases"][name]={"script_bytes":sum(z.getinfo(n).file_size for n in files),
                                    "raw":[]}
        with browser(d) as (client,url):
            report["version"]=client.version
            for i in range(runs):
                for name,files,expected in (scenes if i%2==0 else reversed(scenes)):
                    sample=one(client,url.replace("index.html",name+".html"),expected)
                    report["cases"][name]["raw"].append(sample)
                    print(name,sample)
        for key,item in report["cases"].items():
            rows=item["raw"]
            item["median"]={k:median(x[k] for x in rows) for k in rows[0]}
            print("median",key,item["median"])
    return report


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("archive",type=Path)
    ap.add_argument("--runs",type=int,default=5)
    ap.add_argument("--out",type=Path)
    args=ap.parse_args()
    result=costs(args.archive,args.runs)
    if args.out:
        args.out.write_text(json.dumps(result,indent=2)+"\n")
