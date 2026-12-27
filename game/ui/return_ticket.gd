extends "res://ui/ink.gd"
## Printed at full size even on a small phone. The three stock views were taken
## in the village, using the cameras in tests/mementos.gd. The shop's
## own block print is made a second time on the cancellation.
const Pass=preload("res://systems/day_pass.gd")
const DIM=Vector2i(1920,912)
const Book=preload("res://systems/bakery.gd")
const POST=preload("res://actors/inkstone.gd")
const STOCK=[
    preload("res://assets/souvenirs/sea.jpg"),
    preload("res://assets/souvenirs/pond.jpg"),
    preload("res://assets/souvenirs/wind.jpg")]
const LETTERS=[
    "只有这个港口，闭着眼也认得。",
    "从水车数到桥，今天有四只小鸭子。",
    "屋顶一片一片，像烤得刚好的酥皮。"]
const Sheet=preload("res://systems/round_sheet.gd")
const Cat=preload("res://actors/bread_cat.gd")
const ROUTE=["暮色港","水车湾","风车坡"]
# A station mark is a souvenir of the stop, never a replacement for a
# shop sign. All twelve woodblocks are also usable on the loft desk.
const CUTS=[8,7,0,2,9,4,3,6,11,10,5,1,3,0,7,8,4,9]
const VISITS=["撑伞接信","九枚，还是十枚","趁热尝第一口","给外婆回信号","开出小火车","配一车汽水",
    "请街坊吃午饭","山坡与海港","替灯鲸借些光","烤盘里的四个位置","还差两枚","找陶叔做铃舌","点亮小蜜号","和阿浦击掌","两半拼成一枚","车铃再响一声","拨拨小风车","试试叫风铃"]
const VERMILION=Color("bc412c")
const CREAM=Color("fff2cd")
const BRASS=Color("b47a3a")
const NAVY=Color("15453f")
const COUNTER=1624.
var record={}
var guest=-1
var vignette=-1
var custom_view
var own=""
var received=false
var photo_back=false
var drawn=false
const Letter=preload("res://systems/ticket_letter.gd")
var station=0
var board:SubViewport
var nameplate
class Sign extends "res://actors/inkstone.gd":
    var symbol=0
    var marks=[]
    func _draw():
        if not marks:
            draw_texture_rect_region(ATLAS,Rect2(77,79,358,358),region(symbol),Color("b63425"))
        else:
            for m in marks:impression(m)

func build(parent):
    board=SubViewport.new()
    board.name="PaperTicket"
    board.size=DIM
    board.disable_3d=true
    board.transparent_bg=true
    board.render_target_update_mode=SubViewport.UPDATE_ONCE
    parent.add_child(board)
    board.add_child(self)
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    size=DIM
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    nameplate=Sign.new()
    add_child(nameplate)
    nameplate.scale=Vector2.ONE*(180./512.)
    nameplate.rotation=-.196
    nameplate.position=Vector2(1137.,735.)-Vector2(90.,90.).rotated(-.196)

func print_face(info:Dictionary,which:int,route=-1,photo=null,reverse=false):
    drawn=false
    photo_back=photo!=null and (photo.received or photo.showing)
    own=photo.caption if photo and photo.showing else ""
    received=reverse or (photo!=null and photo.received)
    guest=route
    vignette=route if route>=0 else photo.motif if photo else -1
    custom_view=Pass.new().view(guest) if guest>=0 else null
    if own!="":custom_view=photo.slide
    record=info
    station=which
    nameplate.symbol=CUTS[guest] if guest>=0 else 0
    nameplate.marks=info.get("emblem",[])
    nameplate.queue_redraw()
    board.render_target_update_mode=SubViewport.UPDATE_ONCE
    queue_redraw()

static func where(b):
    if not b:return "从远方来"
    if b.get("footpath",[]):return "回家路上"
    if b.get("downstairs",false):return "等船的小客厅"
    if b.get("indoors",[]):return "外婆的阁楼"
    if b.get("deck",[]):return "柠檬屿的海风"
    if b.get("outdoor",false):return "午饭的露台"
    if b.get("wheels",[]) and b.wheels[3]:return "早餐累计  %d 袋"%b.bags
    if b.get("tickets",[]) and b.tickets[0]==1:return "风铃号  ·  已上车"
    if Sheet.Vouchers.today(b):return "明早预订  %d 袋"%Sheet.Vouchers.ordered(b)
    if not b.delivered:return "海盐包，趁热送"
    if not b.water:return "去山坡找泉水"
    if not b.milled:return "去磨坊取面粉"
    if b.picked.count(true)<3:return "杏子熟了"
    if b.phase==Book.WAIT:return "风铃面包房"
    if b.phase==Book.PACKED:return "等一炉香气"
    if b.phase<=Book.OPEN:return "今日开张"
    if not b.repaired:return "找陶叔修风铃"
    if not b.rang:return "等风铃响"
    if not b.home:return "去码头接妈妈"
    return "收店后的晴岚"

func stub(b):
    if guest>=0:return VISITS[guest]
    # The banked order and a bicycle in use always take priority.
    if b and photo_back and not (b.wheels and b.wheels[3]) and not Sheet.Vouchers.today(b):
        match vignette:
            5:
                if b.home:
                    return "渡口  ·  七船都开了" if b.cellar.size()==7 else "渡口  ·  第 %d 船汽水"%(b.cellar.size()+1)
            12:
                if b.cellar.size()>=3:return "小蜜号  ·  亮灯啦" if b.flowerboat else "小蜜号  ·  借点光"
            6:
                if b.outdoor or b.home and b.phase==Book.BAKED:return "树荫下的长桌"
            8:
                if b.home:return "戏箱  ·  灯鲸出发" if b.lantern>=7 else "戏箱  ·  第 %d 幕"%(b.lantern+1)
            13:
                if b.day==1 and b.phase==Book.CLOSED:return "蓝屋邮局的邮戳"
            16:
                if b.wind_car and b.vanes:
                    return "纸风车  ·  %d 种颜色"%Sheet.Vouchers.headcount(b.vanes)
            7:
                if b.wind_car and not b.tickets:return "风车坡的站台"
                if b.tickets and b.tickets[0]==0:return "试吃班车  ·  递券"
    return where(b)

func rail(color):
    # The ticket stub has a ruled edge and alternating station punches.
    box(18.,18.,1280.,876.,CLEAR,19,color,3)
    box(1347.,18.,555.,876.,CLEAR,19,color,3)
    box(26.,26.,1264.,860.,CLEAR,14,colour(BRASS,.88),2)
    box(1355.,26.,539.,860.,CLEAR,14,colour(BRASS,.88),2)
    for j in 43:
        var at=Vector2(1322.,35.+20.*j)
        if j%5==1:dot(at.x,at.y,3.7,color)
        else:line(at,at+Vector2(0.,8.),colour(color,.59),2.5)
    for side in [0.,1.]:
        var y=side*DIM.y
        dot(1322.,y,19.,Color("795734"))
        dot(1322.,y,16.,Color("12352f"))
        var sy=36. if side==0. else DIM.y-36.
        for x in [36.,1280.,1365.,1883.]:star(x,sy,8.,BRASS)
func cancellation(spot):
    var red=VERMILION
    dot(spot.x,spot.y,116.,Color("502d237f"))
    dot(spot.x,spot.y,112.,Color("fff2d6"))
    dot(spot.x,spot.y,104.,red,5.)
    dot(spot.x,spot.y,94.,red,2.)
    for i in 44:
        var angle=.013+TAU*i/44.
        var p=spot+Vector2.from_angle(angle)*86.8
        if i%11==0:star(p.x,p.y,6.21,red,angle)
        else:dot(p.x,p.y,1.571,red)
    for i in 3:
        var pts=[]
        for j in 26:
            var x=j*6.62
            pts.append(spot+Vector2(x-254.,i*21.+12.8*sin(x*.052)-16.+.156*(88.-x)))
        stem(pts,colour(red,.91),5.4)
func flourish(y,color):
    for side in [-1.,1.]:
        var a=COUNTER+36.*side
        line(Vector2(a,y),Vector2(COUNTER+201.*side,y),color,2.6)
        dot(a,y,4.16,color)
        star(COUNTER+210.*side,y,8.,color)
    flower(COUNTER,y,15.93,color,CREAM)
func mark_row(y,kind,label,value,color):
    art(kind,1450.,y+2.,23.26,color,CREAM)
    word(label,1494.,y,32,NAVY,SONG)
    word(value,1824.,y,36,color,BOLD,RIGHT,0,UNDER,191.)
func _draw():
    if not board:return
    drawn=true
    var b=record
    var place=Pass.STOPS[guest][1] if guest>=0 else ROUTE[station]
    var spot=Vector2(1137.,735.)
    var accent=[Color("ad452d"),Color("207266"),Color("285379")][station]
    var trim=[Color("13584f"),Color("234c3b"),Color("18455b")][station]
    box(.0,.0,1920.,912.,Color("fff2cf"),34,Color("f6daa2"),5)
    shade(38.,40.,1240.,824.,Color("fffcf383"),Color("eedcb02a"))
    shade(1372.,40.,501.,824.,Color("fffdf780"),Color("e9c99419"))
    # Soft grain and a misregistered second rule, printed only once.
    var rng=RandomNumberGenerator.new()
    rng.seed=4515
    for _n in 2081:
        var p=Vector2(rng.randf_range(25.,1890.),rng.randf_range(29.,882.))
        line(p,p+Vector2(rng.randf_range(2.,8.),-.6),Color("87532113"),1.134)
    rail(trim)
    if received:
        ticket_letter(b,trim,accent)
    else:
        ticket_front(place,trim)
    art("bell",107.,801.,37.,accent,CREAM)
    word("风铃面包房",160.,799.,66,trim,PEN)
    line(Vector2(514.,774.),Vector2(514.,841.),BRASS,2.37)
    if received:
        var hint="照片留在原图里" if photo_back else "风景印在车票正面"
        word(hint,550.,800.,32,NAVY,SONG,LEFT,0,UNDER,461.)
    elif guest>=0:
        word("%02d    %s"%[guest+1,Pass.STOPS[guest][0]],550.,800.,35,accent,SONG,LEFT,0,UNDER,471.)
    elif b:
        var message="下次来的时候，认得这里吗？" if own else LETTERS[station]
        if Sheet.Vouchers.today(b):
            var seats=4-Sheet.Vouchers.layout(b.breakfast[1]).count(-1)
            message="%d 位客人，订了 %d 袋。"%[seats,Sheet.Vouchers.ordered(b)]
        if b.get("wheels",[]) and b.wheels[3] and b.run_sheet:
            var dest=Cat.address(b)
            if dest>=0:message="第一百袋早餐，捎给%s。"%Sheet.Vouchers.NAMES[dest]
            elif b.bags==99:message="麦粒，还差一袋！"
            elif Sheet.open(b):message="今早 %d 袋，还要送 %d 家。"%[Sheet.total(b),Sheet.remaining(b)]
        word(message,550.,800.,29,NAVY,SONG,LEFT,0,UNDER,485.)
    else:
        word("带上回程票，下一次接着走。",550.,800.,29,NAVY,SONG)
    cancellation(spot)
    var cx1=COUNTER
    ear(cx1-157.,105.,.984,BRASS,-1)
    ear(cx1+157.,105.,.984,BRASS,1)
    middle("晴  岚  小  站",cx1,93.,39,trim,SONG)
    middle("回 程 票" if guest<0 else "试 乘 票",cx1,210.,112,accent,PEN)
    flourish(301.,BRASS)
    var day="第 %d 天   ·   %s"%[b.day,Book.FAIRS[(b.day-1)%5][0]] if b else "静候启程"
    middle(day,cx1,370.,47,trim,SONG,0,UNDER,458.)
    box(COUNTER-207.,422.,414.,65.,trim,32)
    middle(stub(b),cx1,452.,34,CREAM,BOLD,0,UNDER,385.)
    mark_row(558.,"coin","贝币",str(b.tender) if b else "—",accent)
    mark_row(628.,"shell","陶贝",str(b.earned) if b else "—",accent)
    mark_row(698.,"mail","收信",("%d 封"%b.letters.size()) if b else "—",accent)
    flourish(758.,BRASS)
    var tip="票内有旅程进度    请保留原图" if b else "选一张带进度的 PNG 原图"
    if guest>=0:tip="在标题的「回程票」读入原图"
    middle(tip,cx1,819.,27,trim,BOLD)

var postal_mark
func ticket_front(place,trim):
    box(52.,52.,1211.,686.,trim,4)
    var frame=Rect2(59.,59.,1197.,672.)
    if own!="":
        # Fit the original framing on narrow tablets and wide screens.
        var size2=Vector2(custom_view.get_size())
        size2*=minf(frame.size.x/size2.x,frame.size.y/size2.y)
        frame=Rect2(frame.get_center()-size2*.5,size2)
        place=own
    draw_texture_rect(custom_view if custom_view else STOCK[station],frame,false)
    # A narrow printed identification strip leaves the actual view clear.
    var mark="camera" if own!="" else "pin"
    var wide=225. if own=="" else clampf(95.+measure(place,33,SONG),225.,431.)
    box(84.,84.,wide,63.,Color("143f39eb"),7,CREAM,2)
    art(mark,125.,116.,21.,SUNNY,trim)
    middle(place,218.+(wide-225.)*.5,114.,33,IVORY,SONG,0,UNDER,wide-81.)

    for x in [71.,1244.]:
        for y in [71.,719.]:
            var s=1. if x<90. else -1.
            var p=1. if y<90. else -1.
            stem([Vector2(x+s*36.,y),Vector2(x,y),Vector2(x,y+36.*p)],CREAM,2.5)

func ticket_letter(b,trim,accent):
    var page=Color("fff8e4")
    var rust=accent
    var ruled=Color("96b5a18d")
    var navy=Color("294760")
    var note=Letter.new().make(b,vignette)
    if note.size()!=4:
        ticket_front(ROUTE[station],trim)
        return
    postal_mark=Pass.new().view(note[0])
    box(52.,52.,1211.,686.,page,6,colour(trim,.59),2)
    # Alternating airmail stripes, then a single red margin.
    for i in 22:
        var x=77.+float(i)*53.33
        for base in [60.,715.]:
            poly([Vector2(x,base+13),Vector2(x+9.,base),Vector2(x+40.,base),Vector2(x+31.,base+13.)],colour(rust if i%2==0 else trim,.74))
    for j in 21:
        line(Vector2(72.,92.+j*29.),Vector2(1248.,92.+j*29.),Color("b0905612"),.96)
    line(Vector2(105.,100.),Vector2(105.,695.),Color("d5927972"),2.15)
    for i in 3:
        var y=335.+108.*i
        line(Vector2(83.,y+46.),Vector2(1233.,y+46.),ruled,2.34)
        word(note[i+1],146.+(8. if i==1 else 0.),y,57,navy,PEN,LEFT,0,UNDER,1057.)
    box(143.,111.,268.,54.,CLEAR,26,rust,2.5)
    middle("蓝 屋 邮 局",277.,136.,30,rust,SONG)
    word("给下次来的我",141.,225.,72,trim,PEN)
    ear(612.,232.,.87,BRASS)
    # A different perforated stamp for each scene in the town.
    draw_set_transform(Vector2(1053.,190.),.083,Vector2.ONE)
    box(-160.,-91.,334.,211.,Color("6544223b"),5)
    box(-167.,-98.,334.,211.,IVORY,3,Color("a69776"),1.)
    for i in 19:
        for yy in [-99.,114.]:dot(-155.+17.32*i,yy,5.13,page)
    for i in 11:
        for xx in [-168.,168.]:dot(xx,-88.+18.67*i,4.97,page)
    box(-153.,-85.,306.,186.,trim,2)
    if postal_mark:draw_texture_rect(postal_mark,Rect2(-150.,-82.,300.,168.75),false)
    for dx in [-1.,1.]:star(136.*dx,92.,4.6,CREAM)
    draw_set_transform(Vector2(840.,178.),-.196,Vector2.ONE)
    var frank=Color("254a50e5")
    dot(.0,.0,81.,colour(page,.47))
    dot(.0,.0,79.,frank,4.31)
    dot(.0,.0,72.,frank,2.)
    middle("晴 岚",.0,-35.,26,frank,SONG)
    middle("第 %d 天"%b.day,.0,.0,24,frank,BOLD,0,UNDER,119.)
    art("mail",.0,39.,15.,frank,page)
    for side in [-1.,1.]:
        line(Vector2(-67.,side*18.),Vector2(67.,side*18.),frank,2.6)
        star(42.*side,36.,5.,frank)
    draw_set_transform(Vector2(921.,646.),-.062,Vector2.ONE)
    middle("小 满",.0,.0,60,trim,PEN)
    flower(106.,-4.,17.,BRASS,CREAM)
    draw_set_transform(Vector2.ZERO,.0,Vector2.ONE)
