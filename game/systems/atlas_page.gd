extends RefCounted
## The fold-out is a 90 × 90 m sheet. UI coordinates are not navigation
## targets. All journeys (including free pins) use the village's foot graph.
const EDGE=710.
const SCALE=EDGE/90.
const CARD=preload("res://assets/textures/survey.png")
const MARKS=[
    ["source","水闸",-174.,-185.,"沿溪流走，山泉就在木水槽后面"],
    ["mill","磨坊",-222.,-111.,"过木桥，去看水轮舀水"],
    ["apricot1","杏林",-154.,76.,"去鸭塘上游，两座木桥之间"],
    ["home","面包房",-48.,-110.,"沿着麦香，回红白雨棚下"],
    ["light","灯塔",190.,181.,"沿东岸爬坡，登高看船"],
    ["dock","晴岚港",26.,321.,"穿过沙滩，走到栈桥尽头"],
    ["platform0","杏林口站",-286.,-45.,"西边的终点站"],
    ["platform1","风车坡站",10.,-279.,"风车背后的小车站"],
    ["platform2","白灯塔站",284.,47.,"坐在车上，能看见港口"]]
const SLOPE=["tower","风车坡",123.,-162.,"到风车底下，听叶片划过风的声音"]
var g
var b
var q
var centre=Vector2.ZERO
var folded=false
var extra=[]
var names=[]
var catalogue={}
var route:PackedVector3Array
var track:PackedVector2Array
var length=.0
var page_anchor=Vector2.INF
var flag=Vector3.INF
var under=""
var target=""
var mark=""
var title=""
var tip=""
var src=Vector3.INF
var where=Vector3.INF
var trace=""
var move_bad=false
var distances=PackedFloat32Array()

static func label(key):
    if key.begins_with("platform"):return "station_walk@"+key[-1]
    if key.begins_with("air"):return "wind@"+key[-1]
    return "place@"+key

func at(p):
    return centre+Vector2(p.x,p.z)*SCALE

func paper():
    return Rect2(centre-Vector2.ONE*EDGE*.5,Vector2.ONE*EDGE)

func enter(game):
    g=game
    b=game.book
    q=g.quest
    folded=false
    flag=Vector3.INF
    move_bad=false
    trace=""
    g.hands.tab=""
    g.hands.hovering=""
    q.update_goal()
    index()

func add(key,name1,kind,keycap,pad,note,id=""):
    var item=[label(key) if id=="" else id,name1,kind,keycap,pad,note,key]
    catalogue[item[0]]=item
    extra.append(item)

func index():
    names=MARKS.duplicate()
    names.insert(1,SLOPE)
    catalogue.clear()
    extra.clear()
    for row in names:
        var id=label(row[0])
        var note=row[4]
        if row[0].begins_with("platform"):
            if not b.home:note="等晴岚号回来，再去坐纸鸢号"
            elif b.day<2:note="明早去车站，给纸鸢号换风叶"
            elif not b.wind_car:note="换一副新风叶，要 8 枚贝币"
        catalogue[id]=[id,row[1],"","","",note,row[0]]
    if b.delivered:
        for i in 3:
            var k="wind@"+str(i)
            var tip1="撑起伞，去接空中的金色信封" if not i+5 in b.letters else "这封信已经在小满的手记里了"
            catalogue[k]=[k,["坡上的风","海上的风","杏林的风"][i],"wind","","",tip1,"air"+str(i)]
    if g.fairs.announced():
        add("fair",g.fairs.label(),"sun","V","","收店后，"+g.fairs.invitation() if not g.fairs.after_close() else g.fairs.invitation())
    if g.voyage.useful():
        var crates=g.provisions.useful()
        add("order" if crates else "sail","早班船点心" if crates else "和妈妈出海","boat","O","X","给早班渡轮分装点心" if crates else "和妈妈划到对岸的柠檬屿","canal")
    if g.milk.offered():
        add("cycle","骑车送早餐" if g.milk.Mail.open(b) else "骑车逛小镇","bike","Y","Y","按响车铃，沿海岸骑一圈","cycle")
    if g.homeward.available():add("homeward","牵手回家","heart","5","","从码头出发，举起小鲸灯和外婆说晚安","homeward")
    if g.salon.available():
        add("parlour","等船的小客厅","lamp","6","","点三盏灯，等八只杯子里的花开")
    if g.homing.available():
        add("pigeon","给阿浦的信","mail","7","","写一张预订单，让白糖带回邮局")
    if g.blooms.offered():
        add("petals","珊瑚花铺" if b.home or b.bouquet else "给妈妈的花","flower","U","L3","选几枝花，扎成一束胸花")
    if b.delivered:
        add("tide","小蟹湾" if b.neighbours==3 else "会走的螺壳","tenant","","","蹲在潮池边，看看谁想搬家")
    if g.fizz.available():add("fountain","海风汽水","soda","Z","RB","转动摇柄，给小镇调一瓶汽水")
    if g.painter.available():add("say_gu","街头写生","pencil","8","","和顾先生画一张街头小像")
    if g.sands.available():add("kite","飞鱼风筝","kite","0","LB","迎着海风，和阿珠一起放风筝")
    if g.lantern.available():
        add("lantern","坐灯鲸" if b.lantern>=7 else "第一百扇窗","theatre","9","R3","海边的小剧场，今晚亮几盏灯？")
    if b.home and not g.hero.body.desired_load:add("postoffice","南风邮局","post","","","看看阿浦收在墙上的邮票")
    if g.rain.offer():add("say_lan","雏菊伞","umbrella","","","和妈妈一起打伞回家")

func target_for(key):
    if key=="flag":return flag
    if key.begins_with("air"):return g.air.source(int(key[-1]))
    return q.goal_spot(key)

func details(hot):
    under=hot if hot in catalogue or hot in ["itinerary","map_flag"] else ""
    target=q.goal
    title=q.label
    tip=q.hint
    if under in catalogue:
        var row=catalogue[under]
        title=row[1]
        tip=row[5]
        target=row[6]
    elif flag!=Vector3.INF and under!="itinerary":
        title="我的图钉"
        tip="再点图钉出发，或在别处重新标记"
        target="flag"
    elif move_bad:
        tip="那里没法落脚，试试近一点的草地"
    mark=target
    if target=="ferry":mark="dock"
    elif target in ["counter","table","oven","bell","parlour"]:mark="home"
    elif target.begins_with("apricot"):mark="apricot1"
    var from=g.hero.body.position
    var target1=target_for(target)
    if trace==target and src==from and where==target1 and page_anchor==centre:
        return
    page_anchor=centre
    src=from
    where=target1
    trace=target
    route=g.nav.route(from,target1)
    length=.0
    track=PackedVector2Array([at(src)])
    distances=PackedFloat32Array([.0])
    var last=from
    for pos in route:
        length+=last.distance_to(pos)
        last=pos
        track.append(at(pos))
        distances.append(length)

func dot_at(d):
    for i in range(1,track.size()):
        if d<=distances[i]:
            var w=(d-distances[i-1])/maxf(.00001,distances[i]-distances[i-1])
            return track[i-1].lerp(track[i],w)
    return track[-1]

func set_flag(pos):
    if folded or not paper().has_point(pos) or g.modal!="map":return
    var q1=(pos-centre)/SCALE
    var loc=g.land.at(q1.x,q1.y)
    var pin=g.nav.snap(loc)
    var ok=pin.distance_to(loc)<3.09 and g.nav.navigable(pin,.268)
    if ok and flag!=Vector3.INF and flag.distance_to(pin)<1.721:
        go()
        return
    if ok:ok=not g.nav.route(g.hero.body.position,pin).is_empty()
    move_bad=not ok
    flag=pin if ok else Vector3.INF
    g.hands.tab=""
    g.hands.hovering=""
    g.sound.play("pat" if ok else "thud",-7.,1.28 if ok else .883)

func clear():
    move_bad=false
    flag=Vector3.INF
    g.hands.tab=""
    g.hands.hovering=""
    g.sound.play("letter",-5.,1.29)

func go():
    if g.modal!="map" or flag==Vector3.INF or g.mode!="field":return
    var dest1=flag
    g.panel("")
    q.walk_to(dest1)

func toggle():
    folded=not folded
    g.hands.tab=""
    g.hands.hovering=""
    g.sound.play("letter",-6.,.923)
