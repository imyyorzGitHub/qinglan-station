extends "res://ui/lunchtime.gd"
func printing_bench():
    var bench=g.seal
    var design=bench.q
    var table=bench.art
    var bold=21+large/2
    var y=H-54.
    if hands.hidden:return
    if bench.state=="proof":
        button("back","继续画",114.,54.,175.,53.,2,"back",bold)
        icon_button("capture","camera",W-54.,54.,29.)
        if bench.clock<4.8 and g.prefs.hints:
            var saying="包装纸上也会印上它。" if design.marks else "门帘和包装都用回原来的。"
            toast_label(saying,cx,58.,bold)
        button("chop@curtain","换个角度"+shortcut("R","X"),cx-157.,y,226.,58.,2,"",bold)
        var hang="就挂这张" if design.marks else "收起门帘"
        button("chop@signoff",hang+shortcut("E","A"),cx+132.,y,294.,63.,3,"check",bold+1)
        return
    if bench.state=="close":
        shade(.0,H-269.,W,269.,CLEAR,Color("142c25fe"))
        toast_label("刚才画的店印还没挂上。",cx,H-146.,23+large/2)
        button("back","继续画"+shortcut("C","B"),cx-294.,y,227.,57.,2,"",bold)
        button("chop@split","放弃改动"+shortcut("X","X"),cx-33.,y,254.,57.,1,"",bold)
        button("chop@signoff","试挂"+shortcut("E","A"),cx+248.,y,253.,60.,3,"",bold)
        return
    var n=design.block
    var loaded=bench.ready<=.0 and bench.action==""
    icon_button("back","back",54.,54.,30.)
    var selected=design.SHAPES[n]+"   ·   "+design.COLOURS[design.ink]
    var w=measure(selected,bold)+92.
    box(99.,26.,w,55.,UNDER,27,Color("ffdf978e"),1.49,3)
    dot(132.,53.,12.6,IVORY)
    dot(132.,53.,10.6,table.Ink.ink(design.ink))
    word(selected,158.,53.,bold,IVORY,BOLD)
    button("chop@prior","撤销"+shortcut("Z","L3"),W-374.,54.,136.,52.,2,"",bold)
    button("chop@repeat","重做"+shortcut("Y","R3"),W-226.,54.,136.,52.,2,"",bold)
    button("chop@wipe","换张纸",W-82.,54.,132.,52.,2,"",bold)
    var f=minf(1.,W/1348.)
    if n!=design.BRUSH:
        button("chop@disc","旋转"+shortcut("R","X"),107.*f,y,161.*f,56.,2,"",bold)
    else:
        button("chop@quill","用印章"+shortcut("X"),107.*f,y,161.*f,56.,2,"",bold)
    button("chop@thinner","−",238.*f,y,63.,56.,1,"",31)
    var hand=design.size_index()
    var title="大小" if n!=design.BRUSH else "粗细"
    var l=285.*f
    for i in 6:
        var x=l+i*21.4*f+6.
        dot(x,y+7.,3.+i*.92,HONEY if hand==i else IVORY)
        if hand==i:dot(x,y+7.,9.11,HONEY,1.7)
    middle(title,l+59.*f,y-16.,18+large/2,IVORY,BOLD,2,UNDER)
    button("chop@thicker","＋",446.*f,y,63.,56.,1,"",27)
    var mark="试挂门帘" if design.marks else "收起门帘" if b.emblem else "试挂门帘"
    button("chop@signoff",mark+shortcut("F","Y"),W-145.,y,228.,60.,3,"",bold+1)
    if g.loft.still>.0:dialogue_line(g.loft,H-134.)
    elif bench.reading>.0:toast_label(bench.info,cx,H-132.,bold)
    if g.prefs.hints and (loaded or bench.action=="write"):
        var help="左边选章，右边蘸色，点纸盖印"
        if not touch:help="Q 换章   C 换色   方向键移动   E 盖印   X 毛笔"
        if pad:help="LB  RB  换章    十字键调色和大小    A  盖印"
        if n==design.BRUSH:help="在纸上画画，松手收笔" if touch else "按住 "+("A" if pad else "E")+" 画画，松开收笔"
        var ww=W-789.*f
        middle(help,(W+197.*f)*.5,y-1.,bold,IVORY,BOLD,4,UNDER,ww)
    if not loaded:return
    if not pad and not touch and bench.hover_ink>=0:
        var hover=table.screen(table.pad(bench.hover_ink))
        dot(hover.x,hover.y,6.3,IVORY)
        middle(design.COLOURS[bench.hover_ink],hover.x,hover.y-29.,bold,IVORY,BOLD,3,UNDER)
    if not pad and not touch and bench.hover_tool>=0:
        var idx=bench.hover_tool
        var pt=table.screen(table.block(idx)+Vector3.UP*.117) if idx!=design.BRUSH else table.screen(Vector3(.492,.064,.20))
        middle(design.SHAPES[idx],pt.x,pt.y-49.,bold,IVORY,BOLD,3,UNDER)
    var art=table.screen(table.pad(design.ink))
    var radius=art.distance_to(table.screen(table.pad(design.ink)+Vector3.RIGHT*.062))
    var p=table.screen(table.block(n)+Vector3.UP*.104) if n!=design.BRUSH else table.screen(Vector3(.492,.064,.20))
    var r=radius*.784 if n!=design.BRUSH else radius*.53
    dot(art.x,art.y,radius+2.,Color("762b2364"),3.)
    dot(art.x,art.y,radius,IVORY,2.83)
    if n!=design.BRUSH:
        dot(p.x,p.y,r,HONEY,3.)
        dot(p.x,p.y,r+2.,IVORY,1.3)
    else:
        star(p.x-38.,p.y,11.6,HONEY)
