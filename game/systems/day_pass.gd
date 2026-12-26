extends RefCounted
## All nine stops are recoverable saves from a single chapter. A visit uses
## the normal simulation, a temporary book and its own in-memory picture wall.
## Reboarding goes through a fresh root so no minigame, NPC or input survives.
const Book=preload("res://systems/bakery.gd")
const BOARD="timetable"
const NEXT=&"windbell_next_trip"
const FILE="res://assets/souvenirs/excursions.field"
const IMAGES="res://assets/souvenirs/stops/"
const KEYS=["breeze","oneleft","goodmorning","night","attic","soda","picnic","tram","whale"]
# Nine punched transfers can also be brought in from the ticket booklet.
const BONUSES=["table","shells","tongue","punt","postmark","solstice","raincheck","wingpost","echo"]
const NEAR=[1,1,2,5,2,1,7,7,7]
const ALL=KEYS+BONUSES
const STOPS=[
    ["风从花里来","灯塔岬","风卷走了阿浦送的信。抬头看，蓝的那封！","长按跳跃撑开伞，高过屋顶再往前飞。","wind"],
    ["最后一份面团","面包房","三只杏派，九枚贝币。离修风铃还差一枚。","拨一拨木盒里剩的面团，或照原样开店。","dough"],
    ["推开百叶窗","街角","玻璃上印着个鼻尖。谁这么想尝第一口？","招呼窗外的阿浦，听听他今天想吃什么。","bell"],
    ["三下，回来吃面包","栈桥","妈妈的手有点凉。牵紧了，沿着灯火走吧。","举起小鲸鱼，给等在窗边的外婆回个信号。","heart"],
    ["外婆的小火车","阁楼","车站来收面团和杏子。给多少才舍得卖？","拨动两处价签，让小火车开到海边。","coin"],
    ["海风汽水","渡口","第一班船要开了，今天的柠檬比花蜜多。","挑一挑配方，把最值钱的一车汽水送上船。","fruit"],
    ["四把椅子的午饭","长桌","有人喜欢晒太阳，有人想坐在开花的伞下。","请四位客人入座，听完心愿再换换座位。","sun"],
    ["试吃餐车","风车坡","六位街坊，四个座。山上和海边都盼着呢。","给街坊递券。想换一换，拖到另一人手里。","mail"],
    ["第一百扇窗","戏箱","灯鲸游回家要五分钟，灯芯只够烧三分钟。","摇动顾先生的小戏箱，替它借两分钟的光。","iris"]]
const SPECIAL=[["空空的烤盘","面包房"],["两枚陶贝","海滩"],["风铃的声音","修船铺"],["花船的灯","西海湾"],["开张邮戳","街角"],["两枚半","面包房"],["第二声车铃","蓝屋邮局"],["纸蝶找谁","风车坡"],["回家的汽笛","面包房"]]
const LABELS=STOPS+SPECIAL
var g
var live=-1
var pick=0
var wait_car=false
var stamps={}

static func record(id):
    var booklets=JSON.parse_string(FileAccess.get_file_as_string(FILE))
    if not booklets is Dictionary or not booklets.has(id):return {}
    return Book.parse_text(JSON.stringify(booklets[id]))
static func match_visit(data):
    # Check the entire normalised game save. A PNG cannot supply a file
    # name, a scene, or a custom action. The guest route always loads
    # from the game's own booklet, just like selecting it from the title.
    if not data is Dictionary or not data.has_all(["day","sequence","seconds"]):return -1
    var bundle=JSON.parse_string(FileAccess.get_file_as_string(FILE))
    if not bundle is Dictionary:return -1
    for i in ALL.size():
        var raw=bundle.get(ALL[i],{})
        if raw.get("day")!=data.day or raw.get("sequence",0)!=data.sequence or not is_equal_approx(raw.get("seconds",.0),data.seconds):continue
        if data==Book.parse_text(JSON.stringify(raw)):return i
    return -1
static func nearest(n):
    if n<KEYS.size():return maxi(0,n)
    return NEAR[n-KEYS.size()]
func view(n):
    if not stamps.has(n):
        var path=IMAGES+ALL[n]+".jpg"
        if ResourceLoader.exists(path):stamps[n]=load(path)
        else:return null
    return stamps[n]
func setup(game):
    g=game
func boarding():
    var tree=g.get_tree()
    if not tree.has_meta(NEXT):return
    var index=tree.get_meta(NEXT)
    tree.remove_meta(NEXT)
    begin(index)
func open():
    if (g.mode=="title" and g.modal=="") or (live>=0 and g.modal=="pause"):
        g.panel(BOARD)
        g.hands.tab=""
        g.hands.hovering=""
        pick=nearest(live)
func select(n):
    if g.modal!=BOARD or n<0 or n>=KEYS.size():return
    if pick!=n:g.sound.play("letter",-6.,.97+.026*n)
    pick=n
    g.hands.tab=""
func key(code,n):
    if n>=0:select(n)
    elif code in [KEY_UP,KEY_A,KEY_W,KEY_LEFT]:select(posmod(pick-1,KEYS.size()))
    elif code in [KEY_DOWN,KEY_S,KEY_D,KEY_RIGHT]:select(posmod(pick+1,KEYS.size()))
    elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE]:depart()
func depart():
    if g.modal!=BOARD:return
    if live<0:begin(pick)
    else:
        # Also reset the visit when the same stop is selected again.
        var tree=g.get_tree()
        tree.set_meta(NEXT,pick)
        var err=tree.reload_current_scene()
        if err!=OK:
            tree.remove_meta(NEXT)
            g.panel("pause")
            g.tell("换乘没赶上。回标题再试一次吧。")
func begin(n):
    if g.mode!="title" or n<0 or n>=ALL.size():return
    var data=record(ALL[n])
    if not data.get("introduced",false):return
    if g.modal!="":g.panel("")
    live=n
    pick=nearest(n)
    g.prints.disk=false
    g.saved=data
    g.hands.clear()
    g.play(true)
    g.quest.cool=.0
    g.banner_time=.0
    match ALL[live]:
        "breeze":g.air.arrive(1)
        "oneleft","goodmorning","table","tongue","solstice":g.quest.seek("",true)
        "shells":g.banner("两枚陶贝","还差两枚。去滩头的潮水里找找吧。",3.4)
        "night":g.homeward.open()
        "attic":g.loft.go("station")
        "soda":g.fizz.guide()
        "punt":g.fizz.begin(true)
        "postmark":g.film.palms.shop(g)
        "picnic":g.patio.guide()
        "tram","wingpost":
            g.tram.office(1)
            wait_car=true
        "whale":g.lantern.guide()
        "echo":g.milk.hint("小满　·　车铃响一声，家里的风铃会听见吗？",5.519)
        "raincheck":g.milk.hint("阿浦　·　第一声送面包，第二声问早！",5.714)
func tick():
    if g.mode!="depot":wait_car=false
    elif g.tram.open_time<=.0 and g.supper.ready():
        wait_car=false
        g.supper.open()
