extends RefCounted
## The direction of a ticket matters. The array maps socket -> passenger,
## while lights go with the passengers. Moving two can affect all four.
const LIN=0
const GU=1
const LAN=2
const TAO=3
const ACTORS=[0,2,3,4]
const ROUND=[LAN,LIN,TAO,GU]
const SEATED=[LIN,GU,LAN,TAO]
const MEMORY="first_coach"
const CLUES=[
    "我一伸手，就能摸到车头的小烟囱。",
    "我坐在外婆和船长正中间，一边画一个。",
    "陶叔就坐在我身边。他那时还没留胡子呢。",
    "我坐在红帘子旁边，还帮着修过它呢。"]
const ENCORE=[
    "我一伸手，你就往我手心里塞面包屑。",
    "画到一半，你就来抓我的笔。",
    "你在我怀里睡着啦。下车时，我半边肩膀都麻了。",
    "小满，你还记得怎么开火车吗？"]
const REUNION=[
    [2,"我的画上怎么才四个人？"],
    [0,"小满，把脑袋再探过来一点。"],
    [3,"这回五个人，画得下吗？"],
    [2,"画得下。我把海往旁边挪一点。"]]
const FIRST=[
    [0,"咦，头班车只卖过四张票呀。"],
    [3,"还有一个，坐在我怀里。"],
    [6,"那顶小帽子……是我！"]]
const PLEDGE="这个长夏节，我想再请你们四个坐趟车。"
const FEAST="四位老乘客，来尝尝我做的面包吧。"

static func lights(order):
    var draw=order.find(GU)
    var nana=order.find(LIN)
    var mum=order.find(LAN)
    var mate=order.find(TAO)
    return [nana==0,absi(draw-nana)==1 and absi(draw-mum)==1,absi(mum-mate)==1,mate==3]

static func exchange(order,one,other):
    var a=order.duplicate()
    a[one]=order[other]
    a[other]=order[one]
    return a

static func anniversary(t):
    return t.Book.day_index(t.b.day)==4

static func solved(t):
    return MEMORY in t.b.tutorial

static func invited(t):
    return anniversary(t) and solved(t) and t.Book.layout(t.picks)==ACTORS

static func farewell(t):
    return REUNION if invited(t) else t.Mail.farewell(t.picks)
