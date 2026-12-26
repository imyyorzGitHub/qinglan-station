"""Subset OFL Chinese UI fonts. Requires fonttools and the three upstream fonts.
Keep existing game/assets/fonts intact if the source fonts are unavailable."""
import sys
from pathlib import Path
from fontTools import subset
from fontTools.ttLib import TTFont
ROOT=Path(__file__).resolve().parents[1]
FONT=ROOT/'game/assets/fonts'
FONT.mkdir(exist_ok=True,parents=True)
charset="".join(p.read_text("utf8") for q in ("*.gd","*.tscn") for p in (ROOT/'game').rglob(q) if '.godot' not in p.parts)
charset+="".join(chr(x) for x in range(32,127))
charset+="风铃面包房晴岚小站小满听见了么今天的账本第一章结束海岸镇夏天杏子手记再开张"
charset+="· • / ：。；「」…、。【】《》！？”“→←↑↓↗↘−—–×÷±～。〇一二三四五六七八九十（），：％ · ✓✔✕！★☆◆○●◎▲▼◀▶◉▸△□↻│⌂℃™⌘₁₂₃₄₅₆₇₈₉₀°∞≤≥≠∈Σ∑Δ∗∅≥ ε α β γ θ ᵀ²³⁴ᵢⱼ"
raw=Path("/usr/share/fonts/opentype/noto")
brush=Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'art/fonts/MaShanZheng-Regular.ttf'
for source,target,text in [(Path("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"),"math.ttf",charset),(raw/'NotoSansCJK-Regular.ttc','text.otf',charset),(raw/'NotoSansCJK-Bold.ttc','bold.otf',charset),(raw/'NotoSerifCJK-Bold.ttc','serif.otf',charset),(brush,'brush.ttf',charset)]:
    f=TTFont(source,recalcTimestamp=False,fontNumber=2 if '.ttc' in str(source) else 0)
    chars=set(map(ord,text))
    cmap=f.getBestCmap()
    if target=='text.otf':
        print('Not in font:',"".join(sorted(chr(c) for c in chars-set(cmap) if c>=32)))
    # Remove localized forms in other scripts and keep proportional digit metrics.
    opts=subset.Options()
    opts.layout_features=['kern','liga','mark','mkmk','ccmp']
    opts.name_IDs=[0,1,2,3,4,5,6,13,14]
    sub=subset.Subsetter(opts)
    sub.populate(unicodes=chars)
    sub.subset(f)
    f.save(FONT/target)
    print(target, len(f.getBestCmap()), (FONT/target).stat().st_size)


# A tiny face for the prologue, independently of the Web pack.
import subprocess
morning=ROOT/'web'/'morning.ttf'
morning.parent.mkdir(exist_ok=True)
subprocess.run([sys.executable,'-m','fontTools.subset',str(FONT/'brush.ttf'),'--text=晴岚小站风铃面包房清晨港麦粒',
    '--name-IDs=0,1,2,3,4,5,6,13,14','--output-file='+str(morning)],check=True)
