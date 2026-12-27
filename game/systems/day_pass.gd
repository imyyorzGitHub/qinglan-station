extends RefCounted
## All eighteen stops are recoverable saves from a single chapter. A visit uses
## the normal simulation, a temporary book and its own in-memory picture wall.
## Reboarding goes through a fresh root so no minigame, NPC or input survives.
const Book=preload("res://systems/bakery.gd")
const BOARD="timetable"
const NEXT=&"windbell_next_trip"
const FILE="res://assets/souvenirs/excursions.field"
const IMAGES="res://assets/souvenirs/stops/"
const KEYS=["breeze","oneleft","goodmorning","night","attic","soda","picnic","tram","whale"]
# The reverse of the foldout has the same nine slots.
const BONUSES=["table","shells","tongue","punt","postmark","solstice","raincheck","wingpost","echo"]
const PER_PAGE=9
const DAYS=[1,1,1,1,1,2,2,2,2,1,1,1,2,1,5,3,3,4]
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
    ["第一百扇窗","戏箱","灯鲸游回家要五分钟，灯芯只够烧三分钟。","摇动顾先生的小戏箱，替它借两分钟的光。","iris"],
    ["空空的烤盘","面包房","四团面，六颗杏。第一炉就交给小满了。","把面团放进烤盘，再加一颗或两颗杏。","dough"],
    ["两枚陶贝","海滩","钱匣里只有八枚。沙子底下还藏着什么？","退潮了。去水边找一找带着杏花的陶贝。","shell"],
    ["风铃的声音","修船铺","攒够十枚了！陶叔手里攥着一小片铜。","等陶叔磨圆铜片，带回家试试声音。","flower"],
    ["花船的灯","西海湾","阿穗的小蜜号，还差一枚贝币才能点灯。","把花蜜拖到木盘上，换个位置试试。","boatlamp"],
    ["开张邮戳","街角","阿浦要给新店长盖个戳。可他两手空空呀？","和他击个掌，留心看他的鼻尖。","palmprint"],
    ["两枚半","面包房","盘子装满了，小火车怎么还多给一枚？","长夏节的算钱盒里，有两块蓝色的小半圆。","halves"],
    ["第二声车铃","蓝屋邮局","车篮里装着昨天餐车上订的二十三袋早餐。","选「带路」。停稳按铃送到，再按一声问早。","bicycle"],
    ["纸蝶找谁","风车坡","有人又来排队了。谁还没等到第一声铃？","拨拨信箱上的风车。能换个人，订单一袋也不少吗？","paperwing"],
    ["回家的汽笛","面包房","风车集齐六种颜色，麦粒也等在车篮里。","对着屋檐按一声车铃，听听谁会回应。","bell"]]
var g
var live=-1
var pick=0
var wait_car=false
var stamps={}
var previous=-1
var turned=-1.
var last_pick=-1.
const FLIP=.508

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
func offset():
    return pick-pick%PER_PAGE
func open_page():
    return 0 if pick<PER_PAGE else 1
func flip():
    if g.modal!=BOARD:return
    previous=pick
    turned=g.clock
    var j=pick%PER_PAGE
    pick=j+(PER_PAGE if open_page()==0 else 0)
    last_pick=-1.
    g.hands.hovering=""
    g.hands.tab=""
    g.sound.play("notepaper",-3.62,1.088 if open_page()==1 else .971)
func progress():
    if g.prefs.reduced or previous<0:return 1.
    return clampf((g.clock-turned)/FLIP,.0,1.)
func swipe(swipe_vector):
    if absf(swipe_vector.x)<76. or absf(swipe_vector.y)>.675*absf(swipe_vector.x):return
    flip()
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
        pick=live if live in range(ALL.size()) else 0
        previous=-1
        last_pick=-1.
func select(n):
    if g.modal!=BOARD or n<offset() or n>=offset()+PER_PAGE:return
    previous=-1
    if pick!=n:
        g.sound.play("letter",-6.,.97+.026*(n%PER_PAGE))
        last_pick=g.clock
    pick=n
    g.hands.tab=""
func key(code,n):
    if n>=0:select(offset()+n)
    elif code in [KEY_V,KEY_PAGEUP,KEY_PAGEDOWN,KEY_T]:flip()
    elif code in [KEY_UP,KEY_A,KEY_W,KEY_LEFT]:select(offset()+posmod(pick-1,PER_PAGE))
    elif code in [KEY_DOWN,KEY_S,KEY_D,KEY_RIGHT]:select(offset()+posmod(pick+1,PER_PAGE))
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
func borrow(pending):
    # A personal ticket is a plain, validated ledger. It has no stop
    # index and cannot choose an introductory action. Use the standard
    # resume path. Only the built-in invitations run the staging below.
    if g.mode!="title" or g.modal!=g.passage.PANEL or live>=0:return false
    var data=Book.parse_text(JSON.stringify(pending))
    if not data.get("introduced",false):return false
    g.panel("")
    wait_car=false
    live=ALL.size()
    pick=0
    previous=-1
    last_pick=-1.
    g.prints.disk=false
    g.saved=data
    g.hands.clear()
    g.play(true)
    return true

func begin(n):
    if g.mode!="title" or n<0 or n>=ALL.size():return
    var data=record(ALL[n])
    if not data.get("introduced",false):return
    if g.modal!="":g.panel("")
    live=n
    pick=n
    previous=-1
    last_pick=-1.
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
