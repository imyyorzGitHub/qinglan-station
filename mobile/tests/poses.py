"""Compare the phone sampler to all decoded joint tracks of the real ZIP."""
import argparse
import json
from pathlib import Path
import subprocess
import zipfile


SOURCE = Path(__file__).resolve().parents[1] / "client"
PREP = """
const assert = require("node:assert/strict");
const inflate = require("node:zlib").inflateRawSync;
const tinf_uncompress = (bytes,out) => {
    const raw = inflate(bytes);
    assert.equal(raw.length,out.length);
    out.set(raw);
    return out;
};
"""

RUN = """
const reference = inflate(Buffer.from(cargo.steps[1].join(""),"base64"));
const n = atlas.bones.length;
motions();
let cursor = 0, rows = 0, checked = 0, bytes = 0, swaps = 0;
const probe = new Array(7).fill(1), expected = new Array(7).fill(0);
for (const [name, [length,duration,stride,shift]] of Object.entries(atlas.motion)) {
    const clip = clips[name];
    assert.equal(clip.length, length);
    assert.equal(clip.duration, duration);
    assert.equal(clip.stride, stride);
    bytes += clip.raw.byteLength + clip.offset.byteLength;
    const width = n*4 + shift.length*3;
    // Expand one clip at a time, independently of Stream and offset maps.
    const frames = Array.from({length}, () =>
        Array.from({length:n}, () => [0,0,0,0,0,0,0]));
    for(let c=0;c<width;c++) {
        let v=0;
        const loc=c-n*4;
        const bone=loc<0 ? c>>2 : shift[Math.floor(loc/3)];
        const channel=loc<0 ? c%4 : 4+loc%3;
        for(let f=0;f<length;f++) {
            const p=cursor+c*length+f;
            const diff=reference[p]+256*reference[p+length*width];
            v += (diff&1) ? -((diff+1)/2) : diff/2;
            frames[f][bone][channel] = (v<<16>>16) / (loc<0?16384:8192);
        }
    }
    cursor += length*width*2;
    rows += length;
    for(let f=0;f<length;f++) {
        const g=(f+1)%length;
        for(const t of [0,1/30,0.239,0.5,0.853,0.99999,1]) {
            for(let j=0;j<n;j++) {
                const a=frames[f][j],b=frames[g][j];
                if (!t && a[0]*b[0]+a[1]*b[1]+a[2]*b[2]+a[3]*b[3]<0) swaps++;
                slerpFast(expected,a,b,t);
                sampleBone(probe,clip,j,width*f,width*g,t);
                for(let k=0;k<7;k++) {
                    if(!Object.is(probe[k],expected[k]))throw Error([name,f,t,j,k,probe[k],expected[k]]);
                }
                checked++;
            }
        }
    }
}
assert.equal(cursor,reference.length);
assert.equal(bytes,cursor+2*n*Object.keys(atlas.motion).length);
assert.ok(bytes < 1024*1024);
console.log("PASS", JSON.stringify({clips:Object.keys(clips).length,rows,bones:n,checked,swaps,bytes}));
"""


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("archive", type=Path)
    args = parser.parse_args()
    with zipfile.ZipFile(args.archive) as z:
        packet = z.read("cargo01.js").decode().splitlines()
    data = {}
    for name in ("steps","deck"):
        line = next(x for x in packet if x.startswith(f'window.Tides["{name}"]='))
        data[name] = json.loads(line.split("=",1)[1][:-1])
    data["deck"] = {k:data["deck"][k] for k in ("motion","bones")}
    payload = json.dumps(json.dumps(data,separators=(",",":")))
    header = "const window={Tides:JSON.parse(" + payload + ")};\n"
    source = "\n".join((SOURCE/x).read_text() for x in ("math.js","assets.js"))
    subprocess.run(["node","-"],input=PREP+header+source+RUN,text=True,check=True)


if __name__ == "__main__":
    main()
