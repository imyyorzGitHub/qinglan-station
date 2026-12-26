extends RefCounted
## Pu, Su and Gu compare notes on Pu's round. An invitation is a lower
## bound on the existing tray. It creates neither extra buyers nor cash.
## A code is 1-based. Zero means it is an ordinary business day.
const STOCK=[Vector2i(0,3),Vector2i(1,1),Vector2i(2,0),Vector2i(3,0)]
const NAMES=["晨班车","晴岚号","麦粒","灯塔湾"]
const GUESTS=["pu","su","gu"]
const TERMS=["甜卷 3 只","杏派、甜卷各 1 只","杏派 2 只","杏派 3 只"]
const LITTLE=["留三只甜卷","留一只杏派和一只甜卷","留两只杏派","留三只杏派"]
const FRIENDS=["叫上阿穗和顾先生。","叫上阿穗来吧。","和阿穗一人一只。","叫上阿穗和顾先生。"]
const REPLIES=[
    "我们仨坐在车站的长椅上，\n一口，等一等，再一口。\n等车开走了才想起，\n谁也没买车票。",
    "阿穗把纸袋折成了小船，\n放进磨坊的水渠。你猜，\n是它先到海里，\n还是我的信先到你家？",
    "第三把椅子给了麦粒。\n它闻了闻杏派，走了。\n回来的时候，嘴里叼了朵花。\n我替你夹在信里啦。",
    "那晚灯塔亮了三回。\n顾先生说，三艘船进港了。\n阿穗说，分明是咱们的杏派\n在跟灯塔眨眼。"]
const WELCOME=[
    "信上说的那只%s，给我留了吗？",
    "阿浦说，你给我留了一只%s。",
    "照信上写的，来取我的%s。"]
const THANKS=[
    "我收着那张纸条呢。","连邮票也是你挑的？","这个得画下来。"]

static func date(b):
    return b.day+int(b.phase==b.CLOSED)

static func pending(b,day=0):
    if not b.postbook:return 0
    if day==0:day=b.day
    for j in range(b.postbook.size()-1,-1,-1):
        var rec=b.postbook[j]
        if rec[0]==day:return rec[1]
        if rec[0]<day:break
    return 0

static func receive(b,code,wind=false):
    if not b.home or b.phase not in [b.CLOSED,b.WAIT]:return false
    if not code is int or code<1 or code>STOCK.size():return false
    var on=date(b)
    if pending(b,on):b.postbook[-1][1]=code
    else:b.postbook.append([on,code])
    if not b.first_letter:b.first_letter=on
    # Pins remember a journey, not an order. The mail can be amended
    # before a bake. The first day each wind was brought home stays.
    if wind and not b.windmarks[code-1]:b.windmarks[code-1]=b.day
    return true

static func keep(b):
    while b.postbook and b.postbook[0][0]<b.day-31:
        b.postbook.pop_front()

static func count(b):
    return STOCK.size()-b.postmarks.count(0)

static func met(code,x,y):
    if code==0:return false
    var need=STOCK[code-1]
    return x>=need.x and y>=need.y

static func placed(b):
    return Vector2i(b.tray.count(b.PIE),b.tray.count(b.ROLL))

static func fit(b):
    var c=pending(b)
    return met(c,b.tray.count(b.PIE),b.tray.count(b.ROLL))

static func short(b):
    var c=pending(b)
    if not c:return Vector2i.ZERO
    var need=STOCK[c-1]-placed(b)
    return Vector2i(maxi(need.x,0),maxi(need.y,0))

static func warning(code,x,y):
    if not code:return ""
    # Only warn if another pastry cannot make up the shortfall.
    var needs=STOCK[code-1]
    var px=maxi(x,needs.x)
    var py=maxi(y,needs.y)
    if px+py<=4 and 2*px+py<=6:return ""
    if px>x:return "预订会缺 %d 只派"%(px-x)
    return "预订会缺 %d 只卷"%(py-y)

static func can_finish(b):
    var here=placed(b)
    return warning(pending(b),here.x,here.y).is_empty()

static func bound(b,on=0,code=0):
    if not on:on=b.day
    if not code:code=pending(b,on)
    var price=b.FAIRS[(on-1)%b.FAIRS.size()]
    var best=-1
    var ways=[]
    var all=[]
    var exact=[]
    for x in 4:
        for y in 5-x:
            if 2*x+y>6:continue
            var point=Vector2i(x,y)
            all.append(point)
            if code and not met(code,x,y):continue
            exact.append(point)
            var score=price[1]*x+price[2]*y
            if score>best:
                best=score
                ways.clear()
            if score==best:ways.append(point)
    return {"best":best,"ways":ways,"all":all,"exact":exact}

static func close(b):
    if b.phase!=b.CLOSED or not fit(b):return
    var index=pending(b)-1
    if not b.postmarks[index]:b.postmarks[index]=b.day

static func reply(b):
    if not pending(b) or b.phase!=b.CLOSED:return ""
    if not fit(b):return "阿浦留了字条，咱们下次再约。"
    var idx=pending(b)-1
    if b.postmarks[idx]!=b.day:return "阿浦的朋友都拿到预订的点心了。"
    return "邮局多了一枚「"+NAMES[idx]+"」邮票！"

static func set_aside(b,code):
    # Reserve the actual slots before assigning the walk-ins. Even if
    # one kind runs out the other part of the agreement can be kept.
    var need=STOCK[code-1]
    var taken=[]
    for k in 2:
        var left=need[k]
        for i in b.tray.size():
            if not left:break
            if b.tray[i]==k:
                taken.append(i)
                left-=1
    return taken

static func slot(b,guest):
    var c=pending(b)
    if c==0:return b.Lunch.id_for(b.day,b.tray.size(),guest)
    var taken=set_aside(b,c)
    if guest<taken.size():return taken[guest]
    var waiting=[]
    for j in b.tray.size():
        if j not in taken:waiting.append(j)
    var i=-1
    for j in range(taken.size(),guest+1):
        i=waiting.pop_at((b.day+j*2)%waiting.size())
    return i

static func order(b):
    if b.outdoor:
        for i in b.tray.size():
            var k=slot(b,i)
            if k not in b.sold:return b.tray[k]
    var who=b.sold.size()
    if b.lunch_count:who=b.Lunch.queue(b)[who]
    var food=b.tray[slot(b,who)]
    for j in b.remaining_slots():
        if b.tray[j]==food:return food
    # Gracefully handle a legacy manually reordered sale list.
    return b.tray[b.remaining_slots()[0]]

static func invited(b,key):
    var code=pending(b)
    if not code or key not in GUESTS:return false
    return GUESTS.find(key)<set_aside(b,code).size()

static func legal(b):
    if b.postbook.size()>33 or b.postmarks.size()!=4 or not b.integers(b.postmarks,0,b.day,4):return false
    if b.windmarks.size()!=4 or not b.integers(b.windmarks,0,b.day,4):return false
    if not b.first_letter:return not b.postbook and count(b)==0 and b.windmarks.count(0)==4
    for stamp1 in b.windmarks:
        if stamp1 and stamp1+1<b.first_letter:return false
    if not b.home or b.first_letter<2 or b.first_letter>date(b):return false
    var days={}
    for row in b.archive:
        days[row[0]]=Vector2i(row[1],row[2])
    if b.phase==b.CLOSED:days[b.day]=placed(b)
    var old=0
    var marked={}
    for j in 4:
        var when=b.postmarks[j]
        if not when:continue
        if when in marked or when<b.first_letter:return false
        if when==b.day and b.phase!=b.CLOSED:return false
        if when>=b.day-31 and not when in days:return false
        marked[when]=j+1
    for record in b.postbook:
        if not record is Array or record.size()!=2:return false
        if not b.integers(record,1,b.day+4,2):return false
        var when=record[0]
        var code=record[1]
        if code>4 or when<b.first_letter or when<=old or when>date(b) or when<b.day-31:return false
        old=when
        if when<date(b):
            if not when in days:return false
            var v=days[when]
            var ok=met(code,v.x,v.y)
            var issued=b.postmarks[code-1]
            if ok and (issued==0 or issued>when):return false
            if when in marked and (not ok or code!=marked[when]):return false
            marked.erase(when)
    if b.first_letter>=b.day-31 and not pending(b,b.first_letter):return false
    for when in marked:
        if when>=b.day-31:return false
    return true
