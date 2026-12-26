extends "res://ui/syrup.gd"
## The float sits inside the visit to the soda cart. Keep the four
## honey jars and six possible destinations clear of the controls.
const Crate=preload("res://systems/honey_market.gd")
const HIVE_TINT=Color("ffda67")
const BEE_GLASS=Color("082f36da")
func soda_counter():
    if hands.hidden:return
    var s=g.fizz
    var p=s.pollen
    var n=21+large/2
    if s.phase!=p.POST:
        super.soda_counter()
        if p.available(s):
            var receipt=s.phase=="served"
            var u=139. if not receipt else 191.
            var v=H-132. if not receipt else H-233.
            var tone=1 if b.flowerboat else (3 if s.route==2 and receipt else 1)
            var text=("小蜜号" if b.flowerboat else "花船的灯")+shortcut("G","↑" if receipt else "LT")
            button("spritz@flowerboat",text,u,v,211. if not receipt else 248.,54. if not receipt else 62.,tone,"sprout",n)
        return
    match p.stage:
        "talk","after":bee_host(p,n)
        "mix":bee_stall(p,n)
        "compare":bee_costs(p,n)
        "float":bee_drift(p,n)
func bee_header(n,label="花船的灯",details="阿穗的晚市"):
    icon_button("back","back",53.,52.,28.)
    var w=measure(label,25+large/2,PEN)+measure(details,n-1)+97.
    box(103.,24.,w,56.,BEE_GLASS,28,Color("fff5bc8a"),1,4)
    art("sprout",131.,52.,14.6,SUNNY,IVORY)
    word(label,154.,51.,25+large/2,HIVE_TINT,PEN)
    word(details,103.+w-24.,52.,n-1,IVORY,REG,RIGHT)
func bee_host(p,n):
    var start=p.stage=="talk"
    var words=p.PASSAGE[p.index] if start else p.AFTER[p.index]
    bee_header(n)
    icon_button("spritz@photo","camera",W-286.,52.,27.)
    icon_button("spritz@hide","hide",W-355.,52.,27.)
    var quick="去试试" if start else "去巡游"
    button("spritz@skip",quick+shortcut("F","Y"),W-134.,52.,188.,54.,2,"",n)
    var l=cx-524.
    var a=28+large
    var sayings=rows(words[1],808.,a)
    var y=H-129.-(sayings.size()-1)*21.
    shade(.0,H-266.,W,266.,CLEAR,Color("0a2424ef"))
    spray(l-16.,y-23.,measure(words[0],a)+86.,46.,SUNNY)
    art("sprout",l+9.,y,14.,GREEN,PINE)
    word(words[0],l+36.,y-3.,a,DARK)
    for text in sayings:
        y+=43.+large/2
        word(text,l,y,a,IVORY,BOLD,LEFT,6,Color("0f2825ce"))
    var go="继续"
    if start and p.index==p.PASSAGE.size()-1:go="到船上"
    elif not start and p.index==p.AFTER.size()-1:go="出发"
    button("spritz@okay",go+shortcut("E","A"),cx+457.,H-69.,181.,61.,3,"",n+3)

func bee_hint(p):
    var row=p.market.places
    var j=p.held
    if p.dest>=0 or p.dest==-1:j=p.picked
    if j<0:return
    if p.dest!=-2 or row[j]!=-1:return
    var u=p.hull.point(p.hull.pot(j)+Vector3.UP*.294)
    arrow(u.x,u.y,10.,PINE,PI*.5)
func bee_income(p,x,y,n):
    var tray=p.market.places
    var tender=Crate.sales(tray)-Crate.expense(tray)
    var projected=p.market.preview(p.picked,p.dest)
    var cost=Crate.expense(projected)
    var money=Crate.sales(projected)
    var bright=Crate.lights(projected)
    var preview=projected!=tray
    var net=money-cost
    var delta=net-tender
    var warm=HIVE_TINT if net>=3600 else IVORY
    var caption="卖 "+Syrup.total(money)+"    −    买蜜 "+Syrup.total(cost)
    var result="余 "+Syrup.total(net)+" 枚"
    var w=maxf(466.,measure(caption,n)+measure(result,n+4)+134.)
    var bg=Color("744520e8") if preview else BEE_GLASS
    box(x-w*.5,y-30.,w,60.,bg,30,SUNNY if preview or bright>0 else Color("fff8b396"),2,5)
    art("coin",x-w*.5+34.,y,19.,SUNNY,RUST)
    word(caption,x-w*.5+67.,y,n,IVORY)
    word("=",x+w*.5-measure(result,n+4)-68.,y,n+1,SUNNY,BOLD)
    word(result,x+w*.5-29.,y-1.,n+4,warm,BOLD,RIGHT)
    var note="灯油还差 "+Syrup.total(3600-net)+" 枚" if net<3600 else "两盏灯都有油啦"
    if preview:note="这次"+("多剩 " if delta>=0 else "少剩 ")+Syrup.total(absi(delta))+" 枚"
    var span=measure(note,n-1)+73.
    var mx=x-99.
    box(mx-span*.5,y+38.,span,42.,bg,20)
    middle(note,mx,y+58.,n-1,SUNNY if preview else IVORY)
    var count1=Crate.count(projected)
    var tag="蜜  %d / 4  罐    每罐 2 枚"%count1
    var sw=measure(tag,n-2)+36.
    var x1=mx+span*.5+12.
    box(x1,y+38.,sw,42.,bg,20)
    middle(tag,x1+sw*.5,y+58.,n-2,IVORY)
func bee_stall(p,n):
    var y=H-56.
    shade(.0,H-164.,W,164.,CLEAR,Color("0529329c"))
    icon_button("back","back",53.,52.,28.)
    icon_button("spritz@hide","hide",W-55.,52.,27.)
    icon_button("spritz@photo","camera",W-133.,52.,27.)
    button("spritz@notes","看账"+shortcut("B","R3"),W-289.,52.,197.,57.,1,"book",n)
    bee_income(p,cx,51.,n)
    bee_hint(p)
    var tag="小 蜜 号"
    box(104.,25.,158.,54.,BEE_GLASS,27,Color("fff3bf89"),1,3)
    art("sprout",132.,52.,15.4,SUNNY,IVORY)
    word(tag,156.,52.,n+4,IVORY,PEN)
    if not pad and not touch:
        for i in 6:
            var c=p.hull.point(p.hull.cap(i)+Vector3.UP*(.249 if i<2 else .204))
            if c.y>149. and p.picked<0 and p.hull.since>p.hull.DURATION:
                keycap(str(i+1),c.x,c.y,18,false,i==p.cap_focus())
    var msg=p.state_hint()
    if msg:
        var ink=HIVE_TINT if p.duration>.0 else IVORY
        var space1=minf(W-720.,measure(msg,n+1)+66.)
        box(cx-space1*.5,y-28.,space1,56.,BEE_GLASS,28)
        middle(msg,cx,y-1.,n+1,ink,BOLD,0,CLEAR,space1-37.)
    button("spritz@undo","撤销"+shortcut("Z","X"),111.,y,156.,56.,2 if p.market.history else 4,"",n)
    button("spritz@clear","重来"+shortcut("R","L3"),273.,y,143.,56.,1,"",n)
    var text1="开船" if not b.flowerboat or Crate.lights(p.market.places)==2 else "再去巡游"
    button("spritz@cast",text1+shortcut("空格","Y"),W-161.,y,257.,65.,3 if b.flowerboat or Crate.lights(p.market.places)==2 else 2,"wind",n+3)
func bee_drift(p,n):
    var ride=p.flotilla
    var y=H-54.
    shade(.0,H-144.,W,144.,CLEAR,Color("05243880"))
    bee_header(n,"小蜜号",ride.CAMERAS[ride.camera])
    icon_button("spritz@hide","hide",W-55.,52.,27.)
    icon_button("spritz@photo","camera",W-133.,52.,27.)
    button("spritz@again","回船摊"+shortcut("R","X"),W-297.,52.,194.,52.,1,"",n)
    button("spritz@prev","上一景"+shortcut("A","LB"),129.,y,188.,55.,2,"",n)
    button("spritz@next","下一景"+shortcut("D","RB"),333.,y,188.,55.,2,"",n)
    button("spritz@cast","放花灯"+shortcut("E","A"),W-161.,y,244.,64.,3,"sprout",n+3)
    var saying="轻触水面，放一盏纸花灯。" if touch else "点水面放灯。左右可以换个角度。" if not pad else "用肩键选角度，A 放灯。"
    if ride.done>0:
        saying="第 %d 朵   ·   让潮水带着它走一程。"%ride.done
    if g.prefs.hints and (p.clock<6.088 or ride.first>.0):
        middle(saying,cx+54.,y,n+1,IVORY,BOLD,5,UNDER,509.)

func bee_costs(p,n):
    # Net of jar costs. The old dual extends as an upper bound beyond
    # the green part of the line, even though the jugs have run out.
    var x=cx-526.
    var y=cy-266.
    var r=cx+51.
    var j=p.compare
    var w=468.
    var v=Crate.compare(j)
    box(.0,.0,W,H,Color("10222690"))
    leaf(1173.,715.)
    art("sprout",x+5.,y-34.,23.,PINE,HONEY)
    word("花船的蜜钱",x+54.,y-35.,32,GREEN,PEN)
    word("阿穗的晚市      ·      不从面包房扣钱",cx+528.,y-36.,n-1,MUD,SONG,RIGHT)
    shade(cx-21.,y+2.,21.,497.,CLEAR,Color("ae955c35"),true)
    shade(cx,y+2.,18.,497.,Color("ae955c35"),CLEAR,true)
    field_label(x,y+4.,474.,"扣掉蜜钱，还能剩多少","贝币")
    var a=Vector2(x+44.,y+342.)
    var step1=99.
    var rise=46.
    for label in range(33,38):
        var level=a.y-rise*(label-33)
        line(Vector2(a.x-6.,level),Vector2(a.x+step1*4.+22.,level),Color("c9bc94"),1.366)
        word(str(label),x+23.,level,n-1,MUD,REG,RIGHT)
    var old=Vector2.ZERO
    var best=old
    var guess=old
    var red=Color("b34c26")
    var gold=Color("bb812d")
    for k in 5:
        var book1=Crate.compare(k)
        var u=a.x+k*step1
        var sealed=Vector2(u,a.y-rise*(book1.sealed-book1.cost-3300)*.01)
        var peak=Vector2(u,a.y-rise*(book1.best-3300)*.01)
        var proj=Vector2(u,a.y-rise*(book1.estimate-book1.cost-3300)*.01)
        if j==k:
            box(u-38.,y+118.,76.,250.,Color("f5b1413a"),13)
        if k:
            line(old,sealed,red,3.713)
            line(best,peak,GREEN,4.331)
            if k>2:draw_dashed_line(guess,proj,gold,3.,6.)
        dot(sealed.x,sealed.y,6.74,red)
        dot(peak.x,peak.y,7.978,GREEN)
        if k>2:dot(proj.x,proj.y,5.3,gold)
        if j==k:
            dot(peak.x,peak.y,12.35,GREEN,2.74)
            dot(sealed.x,sealed.y,11.36,red,2.74)
        var id="spritz@fee"+str(k)
        old=sealed
        best=peak
        guess=proj
        button(id,str(k)+" 罐",u,y+388.,86.,49.,0 if j==k else 1,"",n-1)
        register(id,Rect2(u-46.,y+117.,92.,239.))
    for i in 2:
        var xx=x+244.*i
        dot(xx+10.,y+453.,7.,red if i==0 else GREEN)
        word("红壶已封" if i==0 else "重新调配，取最高",xx+36.,y+453.,n-1,INK)
    draw_dashed_line(Vector2(x,y+491.),Vector2(x+24.,y+491.),gold,3.,6.)
    word("照原来的影子价格估算",x+37.,y+491.,n-1,MUD)
    field_label(r,y+4.,w,"买 "+str(j)+" 罐，每罐两枚","只改花蜜库存")
    var own=p.market.places
    var comment="已封的四瓶柠檬蜜，按原价卖。"
    if j==Crate.count(own):
        var net=Crate.sales(own)-Crate.expense(own)
        comment="刚才那一船还剩 "+Syrup.total(net)+" 枚。"
    word(comment,r,y+96.,n,INK)
    var list1=[["红壶已封，多的蜜单卖",v.sealed,red],["让两壶都能重调",v.sold,GREEN],["按原影子价格估算",v.estimate,gold]]
    for i in 3:
        var line1=list1[i]
        var py=y+152.+83.*i
        word(line1[0],r,py,n,INK)
        var title=Syrup.total(line1[1]-v.cost)+" 枚"
        word(title,r+w,py,n+4,line1[2],BOLD,RIGHT)
        var what="卖 "+Syrup.total(line1[1])+" 枚" if i<2 else "35 + 2.5 × "+str(j)
        word(what+"    −    买蜜 "+Syrup.total(v.cost)+" 枚",r,py+35.,n-2,MUD,REG)
    box(r-6.,y+389.,w+19.,119.,Color("eee4bb"),13)
    var note="只卖蜜露，一罐多卖 1.5 枚，抵不过两枚蜜钱。"
    if j in [1,2]:note="一壶换成两瓶，就能多卖 2.5 枚。扣掉两枚蜜钱，多剩半枚。"
    if j>=3:note="红壶用完了，下一罐只多卖 1.5 枚。虚线仍是上界，船上却卖不到了。"
    para(note,r+13.,y+416.,w-23.,n,INK,REG,31.7)
    button("spritz@prev","少一罐"+shortcut("←","←"),x+93.,y+566.,184.,53.,1,"",n)
    button("spritz@next","多一罐"+shortcut("→","→"),x+302.,y+566.,184.,53.,1,"",n)
    button("spritz@notes","回到船上"+shortcut("B","A"),cx+411.,y+566.,234.,57.,0,"",n)
