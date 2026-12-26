extends "res://ui/ink.gd"
## Printed at full size even on a small phone. All three views are taken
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
var custom_view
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

func print_face(info:Dictionary,which:int,route=-1):
    guest=route
    custom_view=Pass.new().view(guest) if guest>=0 else null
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
    if not b.delivered:return "海盐包，趁热送"
    if not b.water:return "去山坡找泉水"
    if not b.milled:return "水车转起来了"
    if b.picked.count(true)<3:return "杏子熟了"
    if b.phase==Book.WAIT:return "风铃面包房"
    if b.phase==Book.PACKED:return "等一炉香气"
    if b.phase<=Book.OPEN:return "今日开张"
    if not b.repaired:return "找陶叔修风铃"
    if not b.rang:return "等风铃响"
    if not b.home:return "去码头接妈妈"
    return "收店后的晴岚"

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
    var b=record
    var place=Pass.LABELS[guest][1] if guest>=0 else ROUTE[station]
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
    box(52.,52.,1211.,686.,trim,4)
    draw_texture_rect(custom_view if custom_view else STOCK[station],Rect2(59.,59.,1197.,672.),false)
    # A narrow printed identification strip leaves the actual view clear.
    box(84.,84.,225.,63.,Color("143f39eb"),7,CREAM,2)
    art("pin",125.,116.,21.,SUNNY,trim)
    middle(place,218.,114.,33,IVORY,SONG)
    for x in [71.,1244.]:
        for y in [71.,719.]:
            var s=1. if x<90. else -1.
            var p=1. if y<90. else -1.
            stem([Vector2(x+s*36.,y),Vector2(x,y),Vector2(x,y+36.*p)],CREAM,2.5)
    art("bell",107.,801.,37.,accent,CREAM)
    word("风铃面包房",160.,799.,66,trim,PEN)
    line(Vector2(514.,774.),Vector2(514.,841.),BRASS,2.37)
    if guest>=0:
        word("%02d    %s"%[guest+1,Pass.LABELS[guest][0]],550.,800.,35,accent,SONG,LEFT,0,UNDER,471.)
    elif b:
        word(LETTERS[station],550.,800.,29,NAVY,SONG,LEFT,0,UNDER,485.)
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
    middle(VISITS[guest] if guest>=0 else where(b),cx1,452.,34,CREAM,BOLD,0,UNDER,385.)
    mark_row(558.,"coin","贝币",str(b.tender) if b else "—",accent)
    mark_row(628.,"shell","陶贝",str(b.earned) if b else "—",accent)
    mark_row(698.,"mail","收信",("%d 封"%b.letters.size()) if b else "—",accent)
    flourish(758.,BRASS)
    var tip="票内有旅程进度    请保留原图" if b else "选一张带进度的 PNG 原图"
    if guest>=0:tip="在标题的「回程票」读入原图"
    middle(tip,cx1,819.,27,trim,BOLD)
