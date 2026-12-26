extends "res://ui/flowers.gd"
## The brass collars are the controls. Only the money and the flavour under
## the player's hand are repeated here. The books can always stay closed.
const Syrup=preload("res://systems/bottler.gd")
const CITRUS=[Color("ec9723"),Color("51ae92"),Color("d96c27"),Color("d94d39")]
const SCOOPS=[Color("eaae21"),Color("bf5933")]
const COLS=["A","B","D","N"]
func slice_mark(x,y,r,dye,seed=.15):
    dot(x,y,r,dye)
    dot(x,y,r*.848,IVORY)
    dot(x,y,r*.771,dye)
    var centre=Vector2(x,y)
    for j in 8:
        var u=Vector2.from_angle(TAU*j/8.+seed)
        line(centre,centre+u*r*.842,IVORY,clampf(r*.073,1.6,4.))
        if j%3==1:
            var a=centre+u.rotated(.36)*r*.432
            oval(a.x,a.y,r*.132,r*.062,IVORY,TAU*j/8.+seed+.36,8)
    dot(x,y,r*.156,IVORY)
func soda_tag(s,browse=false):
    var title=s.TITLES[s.route]
    var n=21+large/2
    var l=105.
    var r=round(measure(title,n))+134.
    var y=52.
    box(l,y-26.,r,52.,UNDER,26,Color("fcd58998"),1,5)
    slice_mark(l+29.,y,18.54,SUNNY)
    word("%d / 7"%[s.route+1],l+60.,y-1.,n,SUNNY)
    word(title,l+120.,y-1.,n,IVORY)
    if browse and b.cellar:
        icon_button("spritz@prev","back",l+r+44.,y,26.)
        var id="spritz@next"
        var x=l+r+110.
        dot(x,y+2.,27.,SHADOW)
        dot(x,y,26.,SUNNY if hover(id) else UNDER)
        dot(x,y,25.5,Color("ffedb19a"),1.8)
        arrow(x,y,12.,DARK if hover(id) else IVORY)
        register(id,Rect2(x-31.,y-31.,62.,62.))
func spritz_line(s):
    var hello=s.phase=="hello"
    var name1=g.crowd.ALIASES[s.BUYERS[s.route]]
    var words=s.HELLO[s.route] if hello else s.AFTER[s.route]
    var n=28+large
    var l=cx-525.
    var quote=rows(words,829.,n)
    var y=H-126.-(quote.size()-1)*21.
    shade(.0,H-259.,W,259.,CLEAR,Color("0c241ef0"))
    shade(.0,.0,W,113.,Color("0a2a302e"),CLEAR)
    spray(l-18.,y-22.,measure(name1,n)+74.,44.,SUNNY)
    slice_mark(l+5.,y,14.4,RUST)
    word(name1,l+32.,y-2.,n,DARK)
    for text in quote:
        y+=43.+large
        word(text,l,y,n,IVORY,BOLD,LEFT,6,Color("0f2825ce"))
    if hello:
        icon_button("back","back",53.,52.,28.)
        soda_tag(s)
        button("spritz@okay","接单"+shortcut("E","A"),cx+452.,H-76.,201.,64.,3,"",25+large/2)
    else:
        if s.age<.6:return
        button("spritz@okay","收船票"+shortcut("E","A"),cx+427.,H-76.,221.,57.,2,"",23+large/2)
    icon_button("spritz@hide","hide",W-131.,52.,27.)
    icon_button("spritz@photo","camera",W-55.,52.,27.)
func bubbler(s):
    if s.balance.frame.closing:return
    var y=H-53.
    var font=21+large/2
    var a=s.art
    shade(.0,H-143.,W,143.,CLEAR,Color("132b25a3"))
    shade(.0,.0,W,113.,Color("1f36384f"),CLEAR)
    icon_button("back","back",53.,52.,28.)
    soda_tag(s,true)
    var caption="能卖 "+Syrup.total(s.bill())+" 枚"
    var size=27+large/2
    var w=measure(caption,size)+88.
    var l=cx-w*.5
    box(l,21.,w,62.,UNDER,31,Color("ffeaabbd"),2,6)
    art("coin",l+34.,52.,19.,SUNNY,RUST)
    word(caption,l+65.,51.,size,IVORY)
    button("spritz@balance","换一换"+shortcut("F","R3"),W-424.,52.,190.,55.,1,"",font)
    button("spritz@notes","翻账本"+shortcut("B","Y"),W-213.,52.,187.,55.,2,"book",font)
    icon_button("spritz@hide","hide",W-55.,52.,27.)
    var n=Syrup.number(s.route)
    for j in n:
        var p=a.on_screen(Vector3(a.x_of(j)-.113,1.632,.168))
        if not touch and not pad:
            keycap(str(j+1),p.x,p.y-3.,18,false,s.focus==j)
    var key=s.focus
    var text=Syrup.DRINKS[key]
    var idl="spritz@undo"
    button(idl,"撤销"+shortcut("Z","X"),102.,y,143.,57.,2 if s.past else 4,"",font)
    button("spritz@clear","清空"+shortcut("R","L3"),264.,y,143.,57.,2,"",font)
    var limited=s.route<b.cellar.size() and s.bill()<=Syrup.pay(s.route,b.cellar[s.route])
    var action="试算" if limited else "装瓶"
    if s.route>0:button("spritz@old","上一单"+shortcut("C"),W-361.,y,159.,57.,2,"",font)
    button("spritz@okay",action+shortcut("E","A"),W-148.,y,238.,64.,3,"",25+large/2)
    var pivot=cx-28.
    var step_w=93.
    for side in [-1,1]:
        var sign1="−" if side<0 else "+"
        button("spritz@less" if side<0 else "spritz@more",sign1+" 1",pivot+side*249.,y,step_w,55.,1,"",font+2)
        button("spritz@minus" if side<0 else "spritz@plus",sign1+" 0.1",pivot+side*148.,y,step_w,55.,2,"",font)
    box(pivot-93.,y-30.,186.,60.,UNDER,27,CITRUS[key],2,3)
    middle(text+"  "+Syrup.amount(s.q[key])+" 升",pivot,y-2.,font+2,IVORY,BOLD,0,UNDER,166.)
    var msg=""
    if s.wake>.0:msg=s.hint
    elif g.prefs.hints:
        msg="拖量筒上的铜环，底下是每升要用的勺数"
        if not touch:msg="拖铜环或按 1–4 加一升，按住 Shift 减一升"
        if pad:msg="左右选口味，上下调一升，LB / RB 调 0.1 升"
        if s.bill()>0 and s.age>3.64:
            if s.route<b.cellar.size():msg="已签 "+Syrup.total(Syrup.pay(s.route,b.cellar[s.route]))+" 枚    改单只补差额"
            elif s.drag<0:msg="牌子是每升的用料，剩下添满气泡水"
        if s.route==0 and not touch and not pad:msg=msg.replace("1–4","1–3")
        if s.age>6.3 and s.age<12.12 and s.drag<0 and not s.past:
            msg="「换一换」  "+s.balance.link.VERSE[s.balance.link.START[s.route]]
    if msg:
        var hi=a.on_screen(Vector3(.0,.855,.26)).y
        var ty=clampf((hi+y-35.)*.5,hi+18.,y-57.)
        middle(msg,cx,ty,20+large/2,SUNNY if s.wake>.0 else IVORY,BOLD,5,Color("0c3029ef"),780.)
func seltzer_pull(s):
    icon_button("back","back",53.,52.,28.)
    icon_button("spritz@hide","hide",W-131.,52.,27.)
    icon_button("spritz@photo","camera",W-55.,52.,27.)
    var y=H-58.
    shade(.0,H-164.,W,164.,CLEAR,Color("102c267f"))
    if s.engaged or s.drag>=0:
        box(cx-164.,y-11.,328.,22.,UNDER,11,Color("fcdea195"),1,4)
        box(cx-159.,y-6.,318.*s.pressure,12.,SUNNY,6)
        return
    if g.prefs.hints and not pad:toast_label("向下拉手柄",cx-104.,y,21+large/2)
    button("spritz@okay","压下去"+shortcut("E","A"),cx+(112. if g.prefs.hints and not pad else .0),y,212.,63.,3,"",23+large/2)
func soda_counter():
    if hands.hidden:return
    var s=g.fizz
    match s.phase:
        "hello","taste":spritz_line(s)
        "dial":bubbler(s)
        "balance":scale_pans(s)
        "charge":seltzer_pull(s)
        "notes":soda_pages(s)
        "served":soda_bill(s)
        "back":
            shade(.0,H-281.,W,281.,CLEAR,Color("092b22dd"))
            toast_label("汽水还没装瓶，离开就要重调啦。",cx,H-152.,23+large/2)
            button("spritz@leave","先回去"+shortcut("X","X"),cx-147.,H-72.,244.,56.,1)
            button("spritz@desk","接着调"+shortcut("E","A"),cx+147.,H-72.,244.,61.,3)

func fizz_stamp(x,y,i,lit,full,zoom=1.):
    draw_set_transform(Vector2(x,y),-.14+.213*sin(1.78*i),Vector2.ONE*zoom)
    dot(.0,.0,21.,SUNNY if full else TIDE if lit else PALE)
    dot(.0,.0,21.,RUST if full else GREEN if lit else LINE,1.6)
    if lit:
        if full:star(.0,.0,17.4,Color("f1a539"),.61)
        else:dot(.0,.0,16.6,PARCH,1.15)
    middle(str(i+1),.0,-2.,22,RUST if full else GREEN if lit else MUD)
    canvas_reset()
func soda_bill(s):
    var n=21+large/2
    var next=s.route+1<Syrup.TRIPS
    var t=.0 if g.prefs.reduced else 1.-smoothstep(.01,.46,s.age)
    var x=W-509.
    var y=cy-353.+46.*t
    var w=456.
    var mid=x+w*.5
    var m=Syrup.good_marks(b.cellar)
    var signed=Syrup.pay(s.route,b.cellar[s.route])
    var good=s.bill()==s.certificate.upper
    var co_op=Syrup.sales(b.cellar)
    shade(.0,H-231.,W,231.,CLEAR,Color("071f1bd1"))
    box(x+12.,y+12.,w-5.,587.,Color("29200f56"),9)
    box(x,y,w,589.,CARD,9,Color("eec286"),2,10)
    for j in 24:
        var u=x+(j+.5)*w/24.
        for v in [y+2.,y+587.]:
            dot(u,v,8.1,CARD)
    box(x+16.,y+12.,w-32.,565.,CLEAR,7,LINE,1)
    slice_mark(x+56.,y+52.,23.,HONEY)
    word("海  风  汽  水",x+95.,y+48.,30,GREEN,PEN)
    word("船票  %02d  /  07"%(s.route+1),x+w-34.,y+52.,n,MUD,REG,RIGHT)
    for j in 32:line(Vector2(x+31.+j*12.45,y+84.),Vector2(x+38.+j*12.45,y+84.),LINE,1.87)
    word(s.TITLES[s.route],x+34.,y+115.,n+4,PINE,SONG)
    var who=g.crowd.ALIASES[s.BUYERS[s.route]]
    word(who,x+w-34.,y+115.,n,RUST,BOLD,RIGHT)
    for j in Syrup.number(s.route):
        var dy=y+163.+j*42.
        var ink=PINE if s.q[j] else MUD
        slice_mark(x+50.,dy,13.,CITRUS[j])
        word(Syrup.DRINKS[j],x+78.,dy,n,ink)
        word(Syrup.amount(s.q[j])+" 升",x+271.,dy,n,ink,BOLD,RIGHT)
        word(Syrup.total(s.q[j]*Syrup.PRICES[s.route][j])+" 枚",x+w-34.,dy,n,ink,BOLD,RIGHT)
    line(Vector2(x+31.,y+325.),Vector2(x+w-31.,y+325.),LINE,1.82)
    var label="船上已签收" if s.updated else "试算"
    if s.updated and not s.first:label="补单已签收"
    word(label,x+34.,y+363.,n+1,GREEN)
    word(Syrup.total(s.bill())+" 枚",x+w-34.,y+361.,34,RUST,BOLD,RIGHT)
    var fine="这次入账   +%d 枚"%s.paid
    if not s.updated:fine="原单 "+Syrup.total(signed)+" 枚  ·  沿用原单"
    elif not s.first:fine="补差 "+Syrup.total(s.improvement)+" 枚    入账 +%d 枚"%s.paid
    elif not s.paid:fine="记在账上，等下一船结算"
    box(x+32.,y+398.,w-64.,53.,PALE,10)
    middle(fine,mid,y+423.,n+1,GREEN)
    var remain=Syrup.total(co_op%Syrup.CELLAR)
    middle("每卖 10 枚分 1 枚    已攒 "+remain+" / 10",mid,y+479.,n-2,MUD,REG,0,CLEAR,w-48.)
    for j in Syrup.TRIPS:
        var u=1.
        if j==s.route and not g.prefs.reduced:u+=.451*(1.-smoothstep(.29,.53,s.age))
        fizz_stamp(mid+(j-3)*54.9,y+533.,j,j<b.cellar.size(),m&(1<<j),u)
    icon_button("spritz@leave","back",53.,52.,29.)
    icon_button("spritz@hide","hide",129.,52.,27.)
    icon_button("spritz@photo","camera",205.,52.,27.)
    var caption="这张船票盖上了金印。" if good else "船票上还留着一小块空白。"
    if b.cellar.size()==Syrup.TRIPS:
        var sail_label="收起柠檬伞" if b.wing else "撑开柠檬伞"
        button("spritz@sail",sail_label+shortcut("V","L3"),423.,52.,241.,51.,2,"wind",n-1)
    if s.souvenir:caption="柠檬伞缝好啦！站进气泡里试试。"
    if not s.updated:caption="再调一遍，船上只补多出来的差价。"
    var m1=H-152.
    toast_label(caption,cx-211.,m1,n)
    var center=cx-222.
    button("spritz@notes","翻账本"+shortcut("B","Y"),center-252.,H-64.,231.,57.,1,"book",n+1)
    button("spritz@desk","再调调"+shortcut("R","X"),center-19.,H-64.,193.,57.,2,"",n+1)
    var next_title="下一班船" if next else "去试新伞" if s.souvenir else "回到岸上"
    button("spritz@okay",next_title+shortcut("E","A"),center+231.,H-64.,261.,62.,3,"",n+2)
    if next:
        button("spritz@leave","先回去"+shortcut("Esc","B"),mid,H-64.,225.,56.,2,"",n)
    else:
        button("spritz@prev","看前一单"+shortcut("←","←"),mid,H-64.,219.,56.,2,"",n)

func syrup_index(s,j,x,y,w,small=false):
    var size=16.1 if small else 19.6
    var dye=SCOOPS[j-4] if j>=4 else CITRUS[j]
    var label=Syrup.SYRUPS[j-4] if j>=4 else Syrup.DRINKS[j]
    slice_mark(x+size,y,size,dye)
    if j<4:
        middle(COLS[j],x+size,y-1.,(15 if small else 18),DARK)
    word(label,x+size*2.+11.,y,(20 if small else 22)+large/2,PINE,BOLD,LEFT,0,CLEAR,w-size*2.-10.)
func soda_book_one(s,x,y,n):
    var left=Syrup.spare(s.route,s.q)
    var start=Syrup.stock(s.route)
    var r=s.certificate
    var k=Syrup.gap(r,s.q)
    var h=493.
    field_label(x,y,h,"今天的调法","每勺浓汁 100 毫升")
    for j in Syrup.number(s.route):
        var dy=y+72.+55.*j
        syrup_index(s,j,x,dy,146.)
        var price=Syrup.amount(Syrup.PRICES[s.route][j])
        var note=Syrup.amount(s.q[j])+" 升  ×  "+price
        word(note,x+344.,dy,n,INK,BOLD,RIGHT,0,CLEAR,186.)
        word(Syrup.total(s.q[j]*Syrup.PRICES[s.route][j])+" 枚",x+h,dy,n+2,GREEN,BOLD,RIGHT)
    box(x-4.,y+277.,h+9.,62.,PALE,12)
    word("这一船共卖",x+14.,y+307.,n,PINE)
    word(Syrup.total(s.bill())+" 枚",x+h-18.,y+305.,30,RUST,BOLD,RIGHT)
    word("还剩多少",x,y+379.,n+4,PINE,SONG)
    for j in 2:
        var py=y+430.+j*53.
        var span=233.
        word(Syrup.SYRUPS[j],x,py,n,PINE)
        box(x+80.,py-9.,span,19.,Color("ebd9ba"),9)
        box(x+80.,py-9.,span*float(left[j])/start[j],19.,SCOOPS[j],9)
        for i in range(1,start[j]/10):
            var ax=x+80.+span*i*10./start[j]
            line(Vector2(ax,py-10.),Vector2(ax,py+11.),IVORY,1.8)
        word(Syrup.amount(left[j])+" / "+Syrup.amount(start[j])+" 勺",x+h,py,n,MUD,BOLD,RIGHT)
    var l=cx+45.
    if not s.reveal:
        field_label(l,y,h,"每升要几勺","余下添气泡水")
        for j in Syrup.number(s.route):
            var py=y+72.+55.*j
            syrup_index(s,j,l,py,151.)
            for i in 2:
                var qty=Syrup.BLENDS[j][i]
                var xx=l+197.+i*151.
                for z in 2:
                    var fill=z<qty
                    var centre=xx+30.*z
                    oval(centre,py-4.,12.,8.9,SCOOPS[i] if fill else PALE,-.46)
                    line(Vector2(centre+9.,py+1.),Vector2(centre+15.,py+16.),SCOOPS[i] if fill else LINE,2.8)
                word(["柠","蜜"][i]+str(qty),xx+66.,py,n,INK if qty else MUD)
        word("换一升，看看值不值",l,y+304.,n+5,PINE,SONG)
        var words="卖完不用剩原料吗？试着先调一升柠檬蜜，再改成一升清柠和一升蜜露。"
        var tag="两边都用一勺柠檬、一勺花蜜。"
        if s.route>0:
            words="一升双柠蜜，碰巧用掉一升柠檬蜜和一升清柠的原料。"
            tag="船上这次开价，值不值得换？"
        if s.route>2:
            words="两升柠檬蜜，和一升双柠蜜加一升蜜露用料一样。"
            tag="如果还剩花蜜，试试另一种搭配。"
        para(words,l,y+359.,h,n+1,INK,REG,34.)
        word(tag,l,y+481.,n+1,GREEN,BOLD,LEFT,0,CLEAR,h)
        return
    field_label(l,y,h,"再对一遍","最佳调法之一")
    for j in Syrup.number(s.route):
        var py=y+72.+55.*j
        syrup_index(s,j,l,py,147.,true)
        var u=235.
        var old=u*s.q[j]/80.
        var revised=u*r.recipe[j]/80.
        box(l+157.,py-10.,u,16.,PALE,8)
        box(l+157.,py-10.,revised,16.,CITRUS[j],8)
        if old>0:line(Vector2(l+157.,py+12.),Vector2(l+157.+old,py+12.),PINE,3.7)
        word(Syrup.amount(r.recipe[j])+" 升",l+h,py,n,PINE,BOLD,RIGHT)
    box(l-4.,y+277.,h+8.,62.,Color("daecd6"),12)
    word("最多能卖",l+12.,y+307.,n,GREEN)
    word(Syrup.total(r.upper)+" 枚",l+h-18.,y+305.,30,GREEN,BOLD,RIGHT)
    var more=Syrup.value(k.short)
    word("细线是你这次调的量",l,y+375.,n-2,MUD,REG)
    word("相差 "+more+" 枚",l+h,y+374.,n+2,RUST,BOLD,RIGHT)
    if k.short==0:
        word("每勺浓汁都用得值，这一船拿到了金印。",l,y+431.,n,PINE,BOLD,LEFT,0,CLEAR,h)
        word("下一页看看，为什么不可能卖得更多。",l,y+477.,n,MUD,REG,LEFT,0,CLEAR,h)
    else:
        var idle=k.idle.x+k.idle.y
        var lost=k.short-idle
        word("没用完的原料",l,y+431.,n,INK)
        word(Syrup.value(idle)+" 枚",l+h,y+431.,n,RUST,BOLD,RIGHT)
        word("调成别的口味能多卖的部分",l,y+478.,n,INK)
        word(Syrup.value(lost)+" 枚",l+h,y+478.,n,RUST,BOLD,RIGHT)
func syrup_cost_line(j,price):
    var terms=[]
    for i in 2:
        var qty=Syrup.BLENDS[j][i]
        if qty>0:terms.append(("2 × " if qty==2 else "")+Syrup.total(price[i]))
    return " + ".join(terms)
func soda_book_two(s,x,y,n):
    var r=s.certificate
    var h=493.
    var l=cx+45.
    var drop=Syrup.gap(r,s.q)
    var spare=drop.unspent
    field_label(x,y,h,"给每一勺标个价","影子价格")
    for j in 2:
        var dy=y+82.+68.*j
        slice_mark(x+22.,dy,21.,SCOOPS[j])
        word(Syrup.SYRUPS[j],x+59.,dy,n+2,PINE)
        word(Syrup.amount(r.supply[j])+" 勺",x+227.,dy,n,INK,BOLD,RIGHT)
        word("×  "+Syrup.total(r.price[j]),x+251.,dy,n,INK)
        word(Syrup.total(r.supply[j]*r.price[j]/10)+" 枚",x+h,dy,n+2,GREEN,BOLD,RIGHT)
    box(x-5.,y+202.,h+9.,69.,Color("daecd6"),12)
    word("全部浓汁的估价",x+15.,y+235.,n,GREEN)
    word(Syrup.total(r.upper)+" 枚",x+h-18.,y+233.,32,GREEN,BOLD,RIGHT)
    for j in 2:
        var dy=y+314.+41.*j
        word("剩 "+Syrup.amount(spare[j])+" 勺"+Syrup.SYRUPS[j],x,dy,n,INK)
        word("少卖 "+Syrup.value(drop.idle[j])+" 枚",x+h,dy,n,RUST,BOLD,RIGHT)
    word("为什么这是一个上界？",x,y+409.,n+4,GREEN,SONG)
    para("每升汽水的价格都不超过用掉的浓汁估价。\n再怎么调，也卖不过全部浓汁的估价。",x,y+451.,h,n,INK,REG,33.)
    field_label(l,y,h,"每升能抵回原料吗","检验数 = 售价 − 估价")
    for j in Syrup.number(s.route):
        var dy=y+74.+85.*j
        syrup_index(s,j,l,dy,147.,true)
        var left=Syrup.total(r.rates[j])
        var sub=Syrup.total(r.reduced[j])
        var rhs=syrup_cost_line(j,r.price)
        word(left+" − ("+rhs+") = "+sub,l+h,dy,n+1,GREEN if r.reduced[j]==0 else RUST,BOLD,RIGHT,0,CLEAR,357.)
        var meaning="每升刚好抵回"
        if r.reduced[j]<0:meaning="每升少 "+Syrup.total(-r.reduced[j])+" 枚"
        word(meaning,l+46.,dy+34.,n-2,MUD,REG)
        word("这次少卖 "+Syrup.value(drop.mix[j])+" 枚",l+h,dy+34.,n-2,MUD,REG,RIGHT)
    line(Vector2(l,y+394.),Vector2(l+h,y+394.),LINE,1.83)
    word("本船差额",l,y+428.,n,GREEN)
    word(Syrup.total(r.upper)+" − "+Syrup.total(s.bill())+" = "+Syrup.value(drop.short)+" 枚",l+h,y+428.,n+2,RUST,BOLD,RIGHT)
    word("没用完的损失，加上换口味的损失。",l,y+479.,n,INK,REG,LEFT,0,CLEAR,h)
func syrup_bounds(span):
    if is_inf(span.x):return "不超过 "+Syrup.total(roundi(span.y*100))
    if is_inf(span.y):return "至少 "+Syrup.total(roundi(span.x*100))
    return Syrup.total(roundi(span.x*100))+" 至 "+Syrup.total(roundi(span.y*100))
func soda_book_three(s,x,y,n):
    var r=s.certificate
    var h=493.
    var l=cx+45.
    var i=s.index
    var v=s.what
    var price=i<4
    var title=Syrup.DRINKS[i] if price else Syrup.SYRUPS[i-4]
    field_label(x,y,h,"换个条件试试","每次只变一项")
    for j in r.columns:
        var cmd="spritz@sample"+str(j)
        var u=x+254.*(j%2)
        var dy=y+78.+floori(j*.5)*63.
        var on=j==i
        var label="单价" if j<4 else "库存"
        var bg=Color("f8d483") if on else PARCH if hover(cmd) else Color("f4eacc")
        box(u-3.,dy-26.,239.,52.,bg,13,HONEY if on else LINE,2)
        syrup_index(s,j,u+11.,dy,135.,true)
        word(label,u+218.,dy,n-2,INK if on else MUD,REG,RIGHT)
        register(cmd,Rect2(u-3.,dy-26.,239.,52.))
    var unit=" 枚 / 升" if price else " 勺"
    var was=Syrup.amount(v.before) if price else str(v.before)
    var sug=Syrup.amount(v.at) if price else str(v.at)
    var dist="0.1" if price else "1"
    var vy=y+322.
    word(title+"原来是 "+was+unit,x,y+265.,n,MUD)
    button("spritz@less_sample","− "+dist+shortcut("","LB"),x+57.,vy,121.,54.,1,"",n+1)
    middle(sug+unit,x+h*.5,vy,29,GREEN)
    button("spritz@more_sample","+ "+dist+shortcut("","RB"),x+h-57.,vy,121.,54.,1,"",n+1)
    var pos=x+5.
    var scale=(h-10.)/(10. if price else 16.)
    var lo=pos+scale*maxf(.0,v.limits.x)
    var hi=pos+scale*minf(10. if price else 16.,v.limits.y)
    var by=scale*(.1 if price else 1.)
    var py=y+391.
    line(Vector2(pos,py),Vector2(pos+h-10.,py),LINE,8.)
    line(Vector2(lo,py),Vector2(hi,py),MINT,12.)
    dot(pos+v.before*by,py,10.,DARK)
    dot(pos+v.before*by,py,7.,PARCH)
    dot(pos+v.at*by,py,11.,RUST)
    arrow(pos+v.at*by,py-20.,7.4,RUST,PI*.5,true)
    word("绿色一段",x,y+435.,n-1,GREEN)
    word(syrup_bounds(v.limits)+unit,x+h,y+435.,n,GREEN,BOLD,RIGHT)
    word("只试算，不改动船上的订单。",x,y+478.,n-2,MUD,REG)
    button("spritz@zero_sample","还原"+shortcut("C","L3"),x+h-70.,y+476.,143.,47.,1,"",n)
    field_label(l,y,h,"这时最多能卖多少","连续调配")
    var name1="沿用原来的最佳升数" if price else "按原影子价格估算"
    word(name1,l,y+81.,n,INK)
    word(Syrup.total(v.predict)+" 枚",l+h,y+81.,n+2,PINE,BOLD,RIGHT)
    box(l-5.,y+116.,h+9.,62.,Color("daecd6"),12)
    word("重新找最好的调法",l+13.,y+147.,n,GREEN)
    word(Syrup.total(v.exact)+" 枚",l+h-15.,y+145.,29,GREEN,BOLD,RIGHT)
    for j in Syrup.number(s.route):
        var dy=y+222.+49.*j
        syrup_index(s,j,l,dy,146.,true)
        var before=Syrup.amount(r.recipe[j])
        var after=Syrup.amount(v.blend[j])
        word(before+" 升",l+276.,dy,n-1,MUD,BOLD,RIGHT)
        arrow(l+326.,dy,8.,LINE)
        word(after+" 升",l+h,dy,n+1,RUST if after!=before else PINE,BOLD,RIGHT)
    var why="绿色范围内，老调法照样能拿金印。" if price else "绿色范围内，可以照原来的影子价格估算。"
    if not v.inside:
        why="老调法还能卖，但换个搭配会卖得更多。" if price else "原来的估价还是上界，现在已经够不到了。"
    word(why,l,y+438.,n,INK,BOLD,LEFT,0,CLEAR,h)
    var clue="试试把价格调到绿线外。" if price else "改库存时，最佳升数也可能跟着变。"
    if not v.inside:clue="两者相差 "+Syrup.total(absi(v.predict-v.exact))+" 枚。"
    elif price and s.index in s.certificate.basis:clue="使用它的升数不变，影子价格却可能变了。"
    word(clue,l,y+483.,n-1,MUD,REG,LEFT,0,CLEAR,h)
func soda_pages(s):
    var x=cx-538.
    var y=cy-229.
    var n=21+large/2
    box(.0,.0,W,H,Color("162a25ad"))
    leaf(1196.,738.)
    slice_mark(x+16.,y-86.,23.,HONEY)
    word("海风汽水",x+60.,y-87.,33,GREEN,PEN)
    word("%d / 7    "%[s.route+1]+s.TITLES[s.route],x+239.,y-86.,n,MUD,SONG)
    middle(["这一船的账","顶多能卖多少","改个价，添一勺"][s.book_page],cx+269.,y-86.,n+4,GREEN,SONG)
    line(Vector2(x-18.,y-48.),Vector2(cx+556.,y-48.),LINE,1.64)
    shade(cx-13.,y-48.,13.,568.,Color("f0dfb000"),Color("a7936227"),true)
    shade(cx,y-48.,10.,568.,Color("a7936227"),Color("f0dfb000"),true)
    match s.book_page:
        0:soda_book_one(s,x,y,n)
        1:soda_book_two(s,x,y,n)
        2:soda_book_three(s,x,y,n)
    var v=cy+318.
    if s.reveal:
        button("spritz@prev","上一页"+shortcut("←","←"),cx-451.,v,166.,53.,1,"",n)
        middle("%d  /  3"%(s.book_page+1),cx-307.,v,n,MUD)
        button("spritz@next","下一页"+shortcut("→","→"),cx-164.,v,166.,53.,1,"",n)
        button("spritz@adopt","试试最佳调法"+shortcut("R","Y"),cx+159.,v,246.,54.,1,"",n)
    else:
        button("spritz@compare","对一对最佳调法"+shortcut("F","X"),cx+123.,v,313.,55.,1,"",n)
    button("spritz@notes","合上"+shortcut("B","A"),cx+434.,v,205.,56.,0,"",n+1)

# The price describes the samples in that pan, not the total already in
# the main bank. The button remains interactive even on a short ration:
# the spring catches and the player learns which ingredient is missing.
func scale_pans(s):
    var font=21+large/2
    var m=s.balance
    var link=m.link
    var f=m.frame
    var a=s.art
    shade(.0,H-157.,W,157.,CLEAR,Color("0f261fba"))
    shade(.0,.0,W,143.,Color("142d3576"),CLEAR)
    icon_button("back","back",53.,52.,28.)
    soda_tag(s)
    button("spritz@undo","撤销"+shortcut("Z","X"),472.,52.,148.,55.,2 if s.past else 4,"",font)
    var caption="能卖 "+Syrup.total(s.bill())+" 枚"
    var w=measure(caption,font+6)+96.
    var l=cx-w*.5
    box(l,21.,w,62.,UNDER,31,Color("ffeaabbd"),2,6)
    art("coin",l+34.,52.,19.,SUNNY,RUST)
    word(caption,l+65.,51.,font+6,IVORY)
    button("spritz@measure","每杯 "+Syrup.amount(link.unit)+" 升"+shortcut("R","Y"),W-428.,52.,211.,54.,2,"",font)
    button("spritz@okay","回量筒"+shortcut("E","A"),W-219.,52.,175.,56.,3,"",font)
    icon_button("spritz@hide","hide",W-55.,52.,27.)
    if m.last>.0:
        var extra=("+" if m.last_gain>0 else "")+Syrup.total(m.last_gain)
        if m.last_gain==0:extra="刚好一样"
        toast_label(extra+" 枚" if m.last_gain else extra,cx,122.,font+1,m.last_gain>=0)
    if s.age<.294 and not g.prefs.reduced:return
    for j in Syrup.number(s.route):
        var p=a.on_screen(Vector3(a.x_of(j),a.GAUGE+a.STEP*s.q[j],.186))
        if p.y<106.:
            box(p.x-43.,91.,86.,40.,UNDER,20,CITRUS[j],2,4)
            middle(Syrup.amount(s.q[j])+" 升",p.x,110.,font,IVORY)
    var y=H-49.
    # Selecting the ingredient or its bottling is independent of which
    # way the lever is going to move.
    for k in 2:
        if not link.accepts(k):continue
        var loose=(link.loose&(1<<k))>0
        var alt=link.NAMES[k+1 if loose else k+4]
        var title="改用"+alt+shortcut(str(k+1),"LB" if k==0 else "RB")
        button("spritz@lemon" if k==0 else "spritz@honey",title,141.+k*234.,y,213.,55.,1,"",font)
    var units=link.columns
    var amount="两盘各用   柠 "+Syrup.amount(units.x)+"  蜜 "+Syrup.amount(units.y)+" 勺"
    middle(amount,W-235.,y-2.,font+1,IVORY,BOLD,6,UNDER,410.)
    var legend=link.SIGNS[link.notch]
    if link.count()>1:
        button("spritz@rewind","上组"+shortcut("W","↑"),cx-167.,y,112.,55.,2,"",font)
        button("spritz@forward","下组"+shortcut("S","↓"),cx+167.,y,112.,55.,2,"",font)
        legend=str(link.notch+1)+"/4  "+legend
    middle(legend,cx,y-2.,font,IVORY,BOLD,5,UNDER,205.)
    var ty=0.
    for side in 2:
        var dir=side*2.-1.
        var p=a.on_screen(f.PLACE+f.CENTRE+Vector3(.4*dir,.013,.243))
        var cash=Syrup.total(link.due[side])+" 枚"
        var key=shortcut("D" if side else "A","→" if side else "←")
        var cap="调成"+("右" if side else "左")+"盘  "+cash+key
        var id="spritz@right" if side else "spritz@left"
        var active=(m.swing==side and m.last>.0) or (f.picked==2 and f.magnet*dir>.37)
        var mode=3 if active else 0 if link.room[1-side] else 4
        var py=minf(y-78.,p.y+82.)
        ty=py
        button(id,cap,p.x,py,314.,61.,mode,"",font+1)
    if s.wake>.0:
        var span=minf(374.,measure(s.hint,20+large/2)+46.)
        box(cx-span*.5,ty-25.,span,50.,UNDER,24,colour(PARCH,.514),1,6)
        middle(s.hint,cx,ty-1.,20+large/2,SUNNY,BOLD,0,UNDER,span-29.)
    elif g.prefs.hints:
        var tip="点一边的杯子，或左右扳红柄"
        if pad:tip="左右扳动手柄，向另一边扳就能倒回"
        if f.picked==2:
            var side=1 if f.magnet>.0 else 0
            var change=link.gain(side)
            if absf(f.magnet)>.37:
                tip=link.reason(side) if not link.room[1-side] else "松开换到"+("右盘" if side else "左盘")+"  "+("+" if change>0 else "")+Syrup.total(change)+" 枚"
        elif not link.room[0] and not link.room[1]:tip="两边都不够，试试换个搭配或小杯"
        middle(tip,cx,ty-2.,20+large/2,IVORY,BOLD,6,UNDER,378.)
