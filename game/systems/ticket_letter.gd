extends RefCounted
## Xiaoman's note to herself. Derive it from the sealed ledger each time.
## The note and its illustrated stamp never come from a filename or pixels.
const Book=preload("res://systems/bakery.gd")
const Sheet=preload("res://systems/round_sheet.gd")
const Car=preload("res://systems/vouchers.gd")
const Cat=preload("res://actors/bread_cat.gd")
const Seats=preload("res://systems/four_seats.gd")
const Gu=preload("res://actors/move_the_sea.gd")
const VISITS=preload("res://systems/day_pass.gd")

# This number chooses a stamp only. Even a stamp deliberately changed
# on the outside cannot select a destination, run an action or change cash.
static func context(g):
    match g.mode:
        "fountain":return 12 if g.fizz.pollen.active else 5
        "lantern":return 8
        "patio":return 6
        "supper","depot","tram":
            if g.book.tickets and g.book.vanes>0 and g.book.vanes!=63:return 16
            return 7
        "film":
            if g.film.palms.active:return 13
        "field":
            match g.quest.auto_tag:
                "fountain":return 5
                "lantern":return 8
                "lunch":return 6
            if g.film.palms.calling>.0:return 13
    return -1

func make(record,theme=-1):
    var b=Book.new()
    if not record or not b.restore(record):return []
    if b.footpath:return [3,"妈妈走得比我慢一点。","等我一回头，她就笑。","握紧了。前面那段路，咱们一起走。"]
    if b.downstairs:return [3,"我知道妈妈为什么不肯闭眼睛了。","她在等窗边的那一点光。","再坐一小会儿，听一听窗外。"]
    if b.indoors:return [4,"外婆的火车还停在楼上。","要是车站也肯收面团和杏子，","开个什么价，我才舍得卖呢？"]
    if b.deck:return [5,"妈妈说，船上也有一条街。","连风里都是柠檬汽水的味道。","等摇晃停了，咱们再看看货单。"]
    if b.outdoor or theme==6 and Book.Lunch.ready(b):return [6,"长桌上还铺着那块格子布。","有人喜欢靠着花，有人怕晒。","先问问他们，再拉开椅子吧。"]
    if Car.onboard(b):
        return [7,"电车一转弯，茶匙就叮叮地响。","开窗前，先数一遍试吃券。","记得给每位客人留对口味。"]
    if b.wheels and b.wheels[3]:return morning(b)
    if theme==5 and quiet(b):return pier(b)
    if theme==12 and quiet(b) and b.cellar.size()>=3:
        if b.flowerboat:return [12,"阿穗把两盏小灯都拨亮了。","水里又多了两盏，","小蜜号忽然有了条小尾巴。"]
        return [12,"小蜜号还差一枚贝币点灯。","每添一罐蜜，要给货郎两枚。","两壶双柠蜜都拆完了，再添呢？"]
    if theme==8 and quiet(b):return theatre(b)
    if theme==13 and b.day==1 and b.phase==Book.CLOSED:
        if "lane:postmark_flour" in b.tutorial:
            return [13,"阿浦说要把邮戳带回家。","他一路仰着脸，","怕风把鼻尖上那点面粉吹跑了。"]
        if "lane:postmark" in b.tutorial:
            return [13,"阿浦的邮戳，热乎乎的。","我试着在信封上写了一遍，","小满店长收。"]
        if not b.repaired:return [13,"刚才阿浦说，有个邮戳给我。","他摊开两只手，什么都没有。","咦？那我也伸手试试。"]
    if Car.today(b):return tomorrow(b)
    if theme in [7,16] and Car.can_ride(b):return station(b,theme)
    if not b.delivered:return [14,"刚才那声叮当，是麦粒的铃铛。","海盐包还热着，给陶叔送去吧。","在码头，一闻到木头香就到了。"]
    if not b.water:return [0,"妈妈在船上数得到咱家的屋顶吗？","沿着水渠，找到石头边的泉眼。","等水流下山，我撑伞跟它赛跑。"]
    if not b.milled:return [0,"水渠里，蓝天也装了一点。","看，磨坊的水车转起来了。","去接那一袋面粉，别让它扑到脸上！"]
    if b.got_fruit()<6:
        if b.got_fruit()==0:return [9,"树上的杏，比外婆说的还要黄。","一棵两颗。小心别砸到麦粒。","给它留个空篮子，它喜欢钻进去。"]
        return [9,"篮里已经有 %d 颗杏啦。"%b.got_fruit(),"树底下再找找，还有几颗。","滚得最远那一颗，准是最甜的。"]
    if b.phase==Book.WAIT:return kitchen(b)
    if b.phase==Book.PACKED:return [9,"烤盘装好了。","%d 只杏派，%d 只甜卷。"%[b.tray.count(0),b.tray.count(1)],"推到炉子里，看着火，等它鼓起来。"]
    if b.phase in [Book.BAKED,Book.OPEN]:return [2,"隔着百叶窗，都能听见肚子叫。","先看看门口的人想吃哪一只。","小心，最甜的地方也最烫。"]
    if not b.repaired:
        var missing=b.short_by()-b.earned
        if missing>0:return [10,"陶叔肯收海滩上的陶贝。","连小口袋里的都算上，","还差 %d 枚。趁着退潮找找吧。"%missing]
        return [11,"修风铃的钱已经凑齐啦！","码头边有盏小灯，底下是陶叔。","听，锤子也有高低两个声音。"]
    if not b.home:
        if b.rang:return [3,"刚才海上也有声音，你听见了吗？","跑吧，跑去码头！","这一次，是妈妈先看见我吗？"]
        return [11,"陶叔把铜片磨得亮亮的。","回家，挂到屋檐下面。","记得让那只小铃也听一听。"]
    if Cat.KEEPSAKE in b.tutorial:return [17,"麦粒已经会开火车了。","一到站，客人得先交一条小鱼。","去风车坡看看，车长睡醒了没有？"]
    if b.day==1:return [3,"妈妈真的听见了。","刚才我没敢问，船上有多吵。","明天，再给她烤一炉吧。"]
    return [13,"又收了一天店。","门帘放下来，风还在里头。","回家前，拐个弯去找找麦粒吧。"]

func morning(b):
    var dest=Cat.address(b)
    var pending=Sheet.remaining(b)
    if dest>=0 and not Cat.KEEPSAKE in b.tutorial:
        var who=Car.NAMES[dest]
        var note="第 100 袋是捎给%s的。"%who if Sheet.next(b,dest) else "第 100 袋已经送到%s那里。"%who
        var next="记得问声早，再按一次铃。" if not Sheet.answered(b,dest) else "送到后，再按一下车铃。"
        if not Sheet.next(b,dest) and Sheet.answered(b,dest):next="去小旗跟前，再按一下车铃。"
        return [17,"先别告诉麦粒，我藏了一只小纸猫。",note,next]
    if Cat.KEEPSAKE in b.tutorial and pending==0:
        return [17,"小纸猫抬了抬爪子。","好像在招手，要我带上它。","去风车坡，让它开一次头班车。"]
    if pending:
        var bags=0
        for j in 6:
            if Sheet.next(b,j):bags+=Sheet.parcel(b,j)
        var order="还剩 %d 袋，分给 %d 家。"%[bags,pending]
        if b.bags==99:
            return [15,"数来数去，正好九十九袋。",order,"再开一趟餐车，纸猫就能出门啦。"]
        if Seats.MEMORY in b.tutorial and Car.day_index(b.day)==4 and not Gu.KEEP in b.tutorial:
            var last="那只小纸猫，还差 %d 袋。"%(100-b.bags) if b.bags<100 else "这回，让顾先生把我也画进去。"
            return [7,order,"今天约好了，请那四位老乘客。",last]
        return [15,"小店的门还没开，车篮先香起来了。",order,"一声送早餐，再响一声问早。"]
    if b.run_sheet and b.run_sheet[2]:
        return [15,"剩下的面包，阿浦接过去了。","他的车铃和我的只差一点点。","下次在路上，听得出来吗？"]
    if b.vanes==63:return [17,"车轮停了，小风车还在转。","六种颜色，一种也没少。","回到面包房，按一下车铃吧。"]
    return [15,"车篮空了，拐进小巷还有面包香。","下次再来，试试送完多按一声铃。","有人要送我一片特别的纸。"]

func tomorrow(b):
    var booked=Car.ordered(b)
    var who=Car.layout(b.breakfast[1])
    var seats=4-who.count(-1)
    var after=b.bags+booked
    var row="%d 位客人，订了 %d 袋早餐。"%[seats,booked]
    var next="明早一结账，又有 %d 枚贝币。"%Car.credit(b) if Car.credit(b)>0 else "还没凑成四袋，先记在账上。"
    if Gu.KEEP in b.tutorial and Car.day_index(b.day)==4 and who==Seats.ACTORS:
        if after==99:return [7,"这回，画上有五个人。",row,"一共九十九袋。给麦粒的票先收好。"]
        if b.bags<100 and after>=100:return [7,"这回，画上有五个人。",row,"第一百袋到了！明早记得借车。"]
    if Car.day_index(b.day)==3 and Seats.MEMORY in b.tutorial:
        var guess="那张空椅子，还替我多订了一袋。" if seats==3 and booked==24 else "下次，试试给风留一把椅子。"
        return [7,row,guess,"明天请木头火车里的老朋友。"]
    return [7,row,next,"天亮了，去借阿浦的车。"]

func kitchen(b):
    var pie=b.tray.count(0)
    var rolls=b.tray.count(1)
    var cash=pie*b.price(0)+rolls*b.price(1)
    if Car.day_index(b.day)==4 and pie==2 and rolls==2:
        return [14,"盘子满了，木盒空了。","两枚蓝色的小半圆，还对不上账。","两个甜卷放在一起，够烤一只什么？"]
    if b.day==1 and pie==3:
        return [1,"三只杏派，能卖九枚。","还剩最后一团面，杏子用完了。","把面团放到一只派上，试试呢？"]
    if b.tray:
        return [9,"%d 只派、%d 只卷，能卖 %d 枚。"%[pie,rolls,cash],"还剩 %d 团面、%d 颗杏。"%[b.dough(),b.fruit()],"进炉以前，还来得及换个主意。"]
    return [14 if Car.day_index(b.day)==4 else 9,"杏派 %d 枚，甜卷 %d 枚。"%[b.price(0),b.price(1)],"手上有 %d 团面和 %d 颗杏。"%[b.dough(),b.fruit()],"外婆说，先在空盘里挪挪看。"]

func quiet(b):
    return b.home and b.phase in [Book.CLOSED,Book.WAIT] and not b.delivery and b.promenade!=1

func pier(b):
    if b.cellar.size()==7:return [5,"七班船都开出去啦。","妈妈把第一瓶的小太阳缝在伞上了。","撑开的时候，脚下有一小片晴天。"]
    var notes=[
        ["妈妈小时候也踩这张小凳子。","柠檬八勺，蜜只有六勺。","剩下的酸，单独装几瓶呢？"],
        ["阿浦的信袋鼓鼓的。","一升双柠蜜，六枚半！","得少卖哪两瓶，才够调这一瓶？"],
        ["昨天那张信纸，沾了一点蜜。","花船肯比邮班多出一枚。","这回，要不要拆开那两瓶呢？"],
        ["妈妈说花都开到水边了。","小桶里又多出一勺蜜。","调成蜜露，还是拆开一壶双柠蜜？"],
        ["有人画了一只冒泡的太阳。","小画家们肯出三枚买蜜露了。","试试让柠檬多和柠檬待在一起？"],
        ["磨坊催得紧，得赶上午休。","蜜露一升，又涨了两角。","照上回那样装，算一算能多收多少？"],
        ["妈妈把个小包裹藏到背后。","清柠涨一角，蜜露又涨两角。","两张价签一起变，上回的调法还好吗？"]]
    var lines=notes[b.cellar.size()]
    return [5,lines[0],lines[1],lines[2]]

func theatre(b):
    var lines=[
        ["那条小灯鲸，离家还有五分钟。","顾先生的灯油只够烧三分钟。","我知道有座灯塔，去借一点光吧。"],
        ["灯塔借了两分钟的光。","小灯鲸，趁现在，","我摇得慢一点，你跟紧了呀。"],
        ["面包房的招牌挂上小船啦。","只要再多演一分钟，就多给两文。","可这样一直摇，哪儿才算到家？"],
        ["船长钉了一枚小小的木钉。","过了第四分钟，船就要开了。","把那几分钟用足吧。"],
        ["一个客人也没来。","每摇一分钟，还要花两文灯油。","今天，能让小灯鲸睡个懒觉吗？"],
        ["草帽姑娘数了好久。","一人一扇窗，一张票一百文。","第一百扇窗里，会是谁呀？"],
        ["她说还有一个乘客，没买到票。","小小的，长胡须，有四只脚。","船长看了看那只爪子。"],
        ["一百扇窗都亮了。","小灯鲸还给我们留了个位置。","一起去海上看看吧。"],
        ["门口的小灯鲸坐不住了。","夜里，我看见它朝着海那边，","一闪，一闪，和它妈妈说话。"]][b.lantern]
    return [8,lines[0],lines[1],lines[2]]

func station(b,theme):
    if theme==16 and b.vanes!=63:
        var names=[]
        for i in 6:
            if (b.vanes&(1<<i))==0:names.append(Car.NAMES[i])
        if names.size()==2:return [16,"窗台上，那几片纸叶转呀转。","还少%s和%s的。"%names,"能换两位乘客，订的袋数也不少吗？"]
        return [16,"还有 %d 片纸叶没找到。"%names.size(),"把明早的名单换一换，","也让没听过车铃的人听一听吧。"]
    if b.vanes==63 and Car.day_index(b.day)==3:
        return [7,"赶集日，陶叔一个人就能订十袋。","他说，要让一把椅子坐风。","四个人坐满，真的订得更多吗？"]
    if Seats.MEMORY in b.tutorial and Car.day_index(b.day)==4 and not Gu.KEEP in b.tutorial:
        return [7,"长夏节，车窗外的太阳慢慢走。","想请头班车的四位老乘客再坐一回。","顾先生，记得给我也留个位置呀。"]
    return [7,"风车坡上，六个人朝我招手。","车上只有四个座，怎么办呢？","还有，别忘了两条街都要去。"]
