extends "res://ui/postroad.gd"
## A little order slip is only hung up when honey is in stock. Everyone's
## request is visible from the start, even if the queue has not arrived.
func small_order():
    var v=g.glaze
    var n=b.Nectar
    var orders=n.orders(b.day)
    var total=n.available(b)
    var row=b.sold.size()
    var spoken=q.sold_time>.0
    var current=row-1 if spoken else row
    var w=minf(236.+large*3.,W*.213)
    var x=W-w-25.
    var y=138.
    var pitch=42.+large
    var h=100.+b.tray.size()*pitch
    var size=20+large/2
    var u=x+w*.5
    box(x,y,w,h,PARCH,22,LINE,2,7)
    box(x,y,w,55.,PINE,21)
    box(x,y+23.,w,35.,PINE)
    for i in 3:
        var dx=x+20.+i*19.
        treacle(dx,y+28.,11.6,HONEY if total>i else Color("608573"))
    word("%d 勺"%total,x+75.,y+27.,size,IVORY)
    rosette(x+w-75.,y+25.,14.6)
    word(str(b.rosettes),x+w-18.,y+26.,size,SUNNY,BOLD,RIGHT,0,UNDER,38.)
    for j in b.tray.size():
        var sy=y+62.+pitch*(.5+j)
        var used=(b.poured&(1<<j))!=0
        var now_serving=j==current
        var faded=j<row and not now_serving
        var pen=MUD if faded else DARK
        if now_serving:box(x+7.,sy-pitch*.5+2.,w-14.,pitch-4.,SUNNY,13)
        var p=x+18.
        word(n.CLIENTS[j],p,sy,size,pen,BOLD,LEFT,0,UNDER,w*.331)
        if j>=row:
            word("%d 勺"%orders[j][0],x+w*.43,sy,size,RUST if now_serving else MUD)
            line(Vector2(x+w*.673,sy),Vector2(x+w*.715,sy),pen,1.73)
            line(Vector2(x+w*.703,sy-3.1),Vector2(x+w*.719,sy),pen,1.65)
            rosette(x+w*.793,sy,10.76)
            word(str(orders[j][1]),x+w*.913,sy,size,pen,BOLD,RIGHT)
        elif used:
            rosette(x+w*.68,sy,12.)
            word("+ "+str(orders[j][1]),x+w-20.,sy,size,RUST,BOLD,RIGHT)
        else:word("原味",x+w-20.,sy,size-1,MUD,REG,RIGHT)
    var label="收绣花，装扮店面"
    if current>=0 and current<row and (b.poured&(1<<current)):
        var amount=orders[current][1]
        var level=n.unlocked(b.rosettes)
        if level>n.unlocked(b.rosettes-amount):
            label="解锁「"+n.CANVAS[level]+"」"
    line(Vector2(x+21.,y+h-34.),Vector2(x+w-21.,y+h-34.),LINE,1.3)
    middle(label,u,y+h-17.,17+large/2,RUST,BOLD,0,CLEAR,w-19.)
    if not spoken and b.phase==Book.OPEN and total>0:
        var hot=n.can_give(b)
        var text="淋蜜" if hot else "蜂蜜不够啦"
        if hot:text+=("" if touch else ("   Y" if pad else "   F"))
        if v.ready():
            button("glaze",text,u,y+h+42.,w-8.,60.,3 if hot else 4,"",23+large)
        if v.vessel.visible:
            var p=g.lens.cam.unproject_position(v.vessel.global_position+Vector3.UP*.084)
            var r=54.
            register("glaze",Rect2(p-Vector2(r,r),Vector2(r,r)*2.))
            if hot and v.ready():
                star(p.x-27.,p.y-33.+5.*sin(now*4.),8.5,SUNNY)
                star(p.x-12.,p.y-47.+7.*sin(now*3.),4.73,IVORY)
func glaze_station():
    var v=g.glaze
    var n=23+large
    var y=64.
    var ready=v.stage in ["ready","dip"]
    var act="  A" if pad else "" if touch else "  E"
    var undo="  Y" if pad else "" if touch else "  R"
    edge_buttons()
    if v.stage=="give":return
    var info=v.person+"的"+b.name_of(v.recipe)
    var w=measure(info,n,SONG)+145.
    box(102.,34.,w,60.,UNDER,30,Color("ffdd9dad"),1,3)
    word(info,125.,62.,n,IVORY,SONG)
    var last=102.+w-39.
    for j in v.need:
        treacle(last-24.*(v.need-1-j),y,14.,SUNNY if j<v.count else Color("658277"))
    if v.stage=="draw" or v.stage=="lift":
        var progress=v.paint.total/v.LIMIT if v.drawing else (v.samples/160.)
        if v.stage=="lift":progress=1.
        box(cx-143.,H-73.,286.,12.,UNDER,6)
        box(cx-141.,H-71.,maxf(.01,282.*minf(progress,1.)),8.,SUNNY,4)
        middle("第 %d 勺 / %d 勺"%[mini(v.need,v.count+int(v.stage=="draw")),v.need],cx,H-106.,n,IVORY,BOLD,6,UNDER)
        if v.drawing and v.pointer<0:
            button("swirl","收笔"+act,W-137.,H-72.,197.,61.,3,"",n)
        return
    shade(.0,H-161.,W,161.,Color("07221a00"),Color("0d241cdd"))
    if ready:
        var dx=149.+large*3.
        for j in 3:
            var label=v.MOULDS[j] if touch or pad else "%d   %s"%[j+1,v.MOULDS[j]]
            button("pattern@"+str(j),label,cx+(j-1.78)*dx,H-66.,dx-11.,58.,3 if v.pattern==j else 1,"",22+large)
        var action="帮我绕花" if v.count==0 else "接着绕花"
        button("swirl",action+act,cx+1.5*dx,H-66.,dx*1.41,61.,0,"",n)
        var hint="沿着点心拖动画蜜线，或选个花样。"
        if pad:hint="推左摇杆画蜜线，按 A 收笔。十字键也能选花样。"
        if v.stage=="dip":hint="小满在蘸蜜……" if not v.auto else "再添一勺……"
        middle(hint,cx,H-132.,21+large,IVORY,BOLD,6,UNDER)
    else:
        var text="送给"+v.person
        button("rewind","重画"+undo,cx-155.,H-65.,198.,61.,1,"",n)
        button("swirl",text+act,cx+101.,H-65.,278.,65.,3,"",n)
        var key="回礼  ·  %d 朵绣花"%v.prize
        var span=measure(key,n-1)
        box(W-89.-span,33.,span+62.,52.,UNDER,26,Color("ffd681b8"))
        rosette(W-62.-span,58.,14.52)
        word(key,W-43.,58.,n-1,IVORY,BOLD,RIGHT)
    if v.count>0 and ready:
        button("rewind","重画"+undo,W-127.,H-176.,172.,55.,1,"",22+large)

func swatch(x,y,r,id):
    var a=Color(g.dress.TINT[id])
    var c=Color(g.dress.STRIPES[id])
    dot(x,y,r+2.,DARK)
    dot(x,y,r,a)
    var path=[]
    var turn=-.475
    for i in range(-3,4,2):
        var lo=r*(i*.249-.13)
        var hi=r*(i*.249+.13)
        var left=sqrt(r*r-lo*lo)
        var right=sqrt(r*r-hi*hi)
        path=[]
        for p in [Vector2(lo,-left),Vector2(hi,-right),Vector2(hi,right),Vector2(lo,left)]:
            path.append(Vector2(x,y)+p.rotated(turn))
        poly(path,c)
    dot(x,y,r,PARCH,1.68)
func fittings():
    if hands.hidden:return
    var d=g.dress
    var n=d.N
    edge_buttons()
    var r=g.book.rosettes
    var size=22+large/2
    var extra="" if touch else ("  Y" if pad else "  R")
    box(100.,24.,182.,59.,UNDER,29,Color("f8e59cd7"),1,2)
    rosette(133.,51.,16.3)
    word("绣花   "+str(r),163.,52.,size,IVORY,BOLD,LEFT,0,UNDER,104.)
    var dx=132.
    for i in 4:
        var px=cx+(i-1.5)*dx
        button("fitting@"+str(i),d.TABS[i],px,56.,dx-8.,55.,3 if d.category==i else 2,"",size)
    button("look",d.LOOKS[(d.view+1)%3]+extra,W-182.,55.,153.,56.,2,"turn",21+large/2)
    icon_button("capture","camera",W-59.,55.,29.)
    shade(.0,H-212.,W,212.,Color("0b262400"),Color("0b261fed"))
    var current=d.current()
    var pitch=minf(196.,(W-391.)/5.)
    var base=cx-140.-2.*pitch
    for j in 5:
        var x=base+pitch*j
        var key="blind@"+str(j)
        var w=pitch-10.
        var at=d.work.has(j) if d.category==0 else d.work[d.category-1]==j
        var selected=j==current
        var y=H-78.-(9. if selected else .0)
        var light=hover(key)
        var bg=SUNNY if selected else PARCH if light else Color("12382fee")
        var pen=DARK if light or selected else IVORY
        box(x-w*.5,y-47.,w,94.,bg,19,IVORY if selected else Color("ffe0a593"),2,4)
        swatch(x-w*.5+33.,y,21.32,j)
        var cx1=x+21.
        middle(n.CANVAS[j],cx1,y-17.,size,pen,BOLD,0,UNDER,w-63.)
        var words="已拥有" if r>=n.COST[j] else "绣花   %d 朵"%n.COST[j]
        if at and n.COST[j]<=r:words="试装中"
        if d.committed()==d.work and at:words="使用中"
        middle(words,cx1,y+17.,18+large/2,pen,REG,0,UNDER,w-59.)
        register(key,Rect2(x-w*.5,y-47.,w,94.))
    var px=cx+pitch*2.5+3.
    var need=d.required()-r
    var how="" if touch else ("  A" if pad else "  E")
    var confirm="就这样吧" if d.work!=d.committed() else "回到街上" if not d.from_yard else "回到小院"
    var label="还差 %d 朵绣花"%need if need>0 else confirm+how
    button("adopt",label,px,H-77.,237.,71.,4 if need>0 else 3,"",size+1)
    var tip="把花蜜淋在点心上，街坊会送来绣花。"
    if r>0:
        if touch:tip="拖动画面看店面。点选上方的部件，可以自由搭配。"
        elif pad:tip="十字键上下选部件，左右换款式。推右摇杆看店面。"
        else:tip="上下选部件     左右换款式     拖动画面     P  拍照     H  隐藏"
    if need>0:tip="还差 %d 朵绣花。给街坊的点心淋上蜜试试吧。"%need
    if d.warned>.0:tip="这次先试试看。已经有的绣花可以反复用。"
    if d.view==0 and need<=0 and d.age<3.22:
        tip="今日牌价    ·    杏派 %d 枚    甜卷 %d 枚"%[b.price(0),b.price(1)]
    middle(tip,cx,H-176.,21+large/2,IVORY,BOLD,6,UNDER,W-166.)
