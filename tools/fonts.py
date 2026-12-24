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
charset+="积分启程手记场景插画云朵晴岚小站运筹学夏日旅程抵达第进度课程目录选项查看暂停继续游戏音效声音音乐自由行走主菜单返回重新开始简体中文已送达灵感原理练习对话章集市题解灵敏度图表进度复盘上次待办书签调度员印提示看看扉页印章收藏湖畔海滨信笺打开邮票最优规划计入建模日落日出接单关闭图鉴设置清空键移动重置地图缩放跳转小径声音设置画质存档已录入新去完成撤销收藏继续尝试返回位置选择开始晚风第一卷旅途验证复习批注存本地进度口述快递全部验收继续学习资料预览退出上一下封自由察看按住加减号可调量页当前模型笔记份数初始初值价格当前增量最高下一步档案本期清除多重备用约束场景覆盖公式当前对照线性唯一问题学习记录照相相册晴光簿数值教室信札村风晴岚小站运筹学手记"
charset+="· • / ：。；「」…、。【】《》！？”“→←↑↓↗↘−—–×÷±～。〇一二三四五六七八九十（），：％ · ✓✔✕！★☆◆○●◎▲▼◀▶◉▸△□↻│⌂℃™⌘₁₂₃₄₅₆₇₈₉₀°∞≤≥≠∈Σ∑Δ∗∅≥ ε α β γ θ ᵀ²³⁴ᵢⱼ"
raw=Path("/usr/share/fonts/opentype/noto")
brush=Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'art/fonts/MaShanZheng-Regular.ttf'
for source,target,text in [(Path("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"),"math.ttf",charset),(raw/'NotoSansCJK-Regular.ttc','text.otf',charset),(raw/'NotoSansCJK-Bold.ttc','bold.otf',charset),(raw/'NotoSerifCJK-Bold.ttc','serif.otf',charset),(brush,'brush.ttf',"晴岚小站运筹学手记海风集市邮局工坊灯塔车站夏日调度一二三四五六七八九十叁壹贰肆已达寄出送印信封启程回执复习再会未完待续航线章纪念下一卷答通关收藏完毕")]:
    f=TTFont(source,fontNumber=2 if '.ttc' in str(source) else 0)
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

