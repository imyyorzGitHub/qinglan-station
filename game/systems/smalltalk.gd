extends RefCounted
## These are optional exchanges in the lane, never a pop-up. A neighbour
## can remember a particular outcome exactly once. The short break after
## each exchange lets a second tap find the ordinary directions as usual.
## Each group alternates the neighbour and Xiaoman, beginning with them.
const NOTES={
    "scrap":[
        "手里那一小团面，还凉着呢。",
        "有面没杏，开不了第四个窝。",
        "你瞧，一只派里的杏，够填几个甜卷？"],
    "basket":[
        "这两颗小家伙怎么又回篓子里去了？",
        "四份面全卷完啦。它们没赶上。",
        "炉子还没点。把杏搁到甜卷上头试试？"],
    "one_apricot":[
        "筐底咕噜噜直响。是不是还剩一颗？",
        "就一颗，可是已经没有面啦。",
        "要是把一只甜卷摊开，倒能把它也包进去呢。"],
    "flat":[
        "小满，往筐底摸摸。",
        "空的。连一颗杏都没剩。面也用完了！",
        "那好。替我把筐翻过来晒晒太阳。"],
    "eight":[
        "我听见你数到八，停了好一会儿。",
        "还差两枚。我……",
        "穿鞋，去赶海。阿珠藏的陶贝也能换铜料。"],
    "nine":[
        "抽屉里那一枚，你数过三回了。",
        "还差一枚。数第四回也没长出来。",
        "去滩头找一枚陶贝吧。会在太阳底下眨眼的。"],
    "ten":[
        "我开店那天，你妈妈也替我数过钱。",
        "她数对了吗？",
        "九、十、十一。最后那一枚，是她自己的纽扣。"],
    "handful":[
        "还记得你带回来的陶贝吗？",
        "带着沙子，放桌上一磕，沙沙的。",
        "陶叔把沙倒进了铜模里。咱们的铃是从沙子里长出来的。"],
    "dough_back":[
        "第一天没用完的面团，被你外婆要走了。",
        "她拿去做什么啦？",
        "揉成了老面。你明天的面包里，也有开张那天的一点点。"],
    "both":[
        "船上有人问我，你家做的是甜卷还是杏派？",
        "你说什么？",
        "我说，左手一只，右手一只。要空着两只手来。"],
    "rolls":[
        "水手们给你第一天的甜卷取了个名字。",
        "叫什么呀？",
        "舷窗。凑在一排，金灿灿的，跟咱们的船一模一样。"],
    "mix":[
        "船上都在猜，那一只和别的不一样，是给谁的？",
        "你猜呢？",
        "给先来的人。明天我就搬个凳子，坐在你窗口。"],
    "pocket":[
        "上岸的时候有人提醒我，口袋上有一朵花。",
        "你又出门忘了摘？",
        "才没忘。一路走回来，我有一小块地方是春天。"],
    "night_road":[
        "你牵我的时候，我没敢走快。",
        "咱们又没带什么重东西。",
        "嗯。那条路，比我在船上想的短多了。"],
    "lemon":[
        "你撑开伞，船头就多了一只小太阳。",
        "能看清上面的针脚吗？",
        "看不清。可伞一歪，我就知道是你。"],
    "splash":[
        "我把两双鞋晾在窗外了。",
        "外婆有没有问？",
        "她给水洼起了个名。叫晴岚岛，最小的海。"],
    "shelter":[
        "那三只寄居蟹，我又去看了一趟。",
        "它们搬家了吗？",
        "嗯。房子扛在背上，三家人一起往海里走。"],
    "table":[
        "我不在的时候，你常坐桌子哪边？",
        "朝海这边呀。你呢？",
        "以前也朝海。往后就坐你对面。"],
    "press":[
        "阿珠从海边跑回来，举着两只空手。",
        "她那对鱼风筝呢？",
        "线搁下了，手还记得风往哪边吹。两只手都在游。"],
    "paint":[
        "以前你妈妈放学回来，就坐在我的工具箱上。",
        "原来铜片上的花是这么刻的。",
        "第一瓣刻歪了。后头四瓣，她就一块儿刻歪了。"],
    "old_train":[
        "车铃从坡上传下来，铛！",
        "陶叔，在船坞里也听得见？",
        "我特意停了一锤。就等它拐过来。"],
    "two_wheels":[
        "纸鸢号的车轮够大吧？",
        "比阁楼那辆大多了。",
        "都是从同一张图纸上描的。小的那张，我垫在茶缸底下。"],
    "afterglow":[
        "你猜，小蜜号身上有几盏灯？",
        "两盏呀。我和你一起点的！",
        "我在岸边数出了二十盏。浪一层一层，把它们送到我鞋尖。"],
    "double":[
        "小满，花船那两把红壶，你先别封口。",
        "怕碰洒吗？",
        "货郎带了几罐蜜来。咱俩去车边，试试别的调法？"],
    "bloom":[
        "你妈妈还戴着那朵纸花吗？",
        "她把花收好了，和去年的干花放在一起。",
        "那张蜡纸也做了一次水手。"],
    "hive":[
        "我路过你的小院，一路有人跟着我。",
        "是谁呀？",
        "嗡嗡嗡，跟到花铺，又把我的客人全领回你家啦。"],
    "sprout":[
        "我在风里见过一粒跟你打招呼的种子。",
        "它还住在我帽子上呢。",
        "往草地上跳一跳。也让它摸摸泥土吧。"],
    "new_grove":[
        "要给新长的那一小丛花立块牌子吗？",
        "写上谁种的？",
        "写上‘风和小满’。风先跑了一段，你又跑了好远。"],
    "for_three":[
        "坐长椅那天，我们一人拿了一只甜卷。",
        "等到了晨班车吗？",
        "等到了。阿浦让我们别动，说要把影子也留在长椅上。"],
    "packet":[
        "你给我留的点心，纸袋我也收下了。",
        "要拿去装花种子吗？",
        "折条船。墨水写上我的名字，去跟晴岚号打个招呼。"],
    "across":[
        "那只杏派有点烫，我摊开手吹了吹。",
        "麦粒有没有凑过来？",
        "凑过来瞧瞧，又退回椅子上。大概嫌我吃相不好。"],
    "stars":[
        "灯塔底下，我们一人捧一只杏派。",
        "那样远，看得清吗？",
        "看得清。灯转一圈，咬一口。阿浦总是偷咬两口。"],
    "late":[
        "那天约好的点心，我在信上画了一个小圈。",
        "我记得，咱们差了一点。",
        "圈先留着。下次凑齐了，我给它添个笑脸。"],
    "letter":[
        "有封你的信，送到我手上又飞走了。",
        "我把三封都接住了！",
        "替我谢谢你的伞，今天的邮班它也跑了一趟。"],
    "print":[
        "我没舍得撕那张包面包的纸。",
        "折起来放哪儿啦？",
        "夹进邮袋了。明天一打开，全是你家窗户的味道。"],
    "round":[
        "我娘也看见你的邮戳啦。",
        "你没洗脸就跑回家了？",
        "她蘸了点面粉，在我另一边脸上也点了一下。说这样才好看。"],
    "two_cats":[
        "你们两个，别动。",
        "怎么了？",
        "我正往信里画两只小花猫。一只戴铃铛，一只戴帽子。"],
    "rail":[
        "小满，你有没有在车窗里看见另一座面包房？",
        "玻璃上那一座？",
        "对。它跟着咱们跑，一直送到海边。"],
    "whale":[
        "那条鲸鱼一出门，我就收起了笔。",
        "怎么不画？",
        "我得空一双手，接住它漏下来的星星。"],
    "canvas":[
        "这颜色不好调。蓝里加一点杏黄，还差一点。",
        "画的什么呀？",
        "我在画你头顶上的风。"],
    "sugar":[
        "有半个下午，鸽子都没落在我的画板上。",
        "白糖去送信啦？",
        "嗯。小腿上多了一封信，走起路来神气极了。"],
    "stool":[
        "我在你的长椅边留了一小块空白。",
        "画纸不够了吗？",
        "够的。下回你坐下来，我就在这儿添个店长。"],
    "sunday":[
        "你的雨棚一换，我的画又得改了。",
        "对不住呀，顾先生。",
        "哪儿的话。旧的那张留给我，新的这张我送你。"],
    "short_wing":[
        "花模上那只小燕子，你瞧过它的翅膀吗？",
        "一边短了一截！是我压歪了吗？",
        "你妈妈八岁刻的左边。等她刻右边，已经九岁啦。"],
    "coming_back":[
        "外婆又笑我那只燕子啦？",
        "她说，你刻两只翅膀，隔了整整一年。",
        "头一年它只会往前飞。我想，得让它会拐个弯，飞回来呀。"],
    "blue_train":[
        "你开的那辆小火车，从我的拖鞋上轧过去了。",
        "没压着脚吧？",
        "没有，脚早给麦粒占了。拖鞋是空的。"],
    "porch":[
        "我把碗筷收走了，还想再坐一会儿。",
        "我也想。",
        "那就给月亮留张凳子，咱们陪它坐坐。"],
    "spent":[
        "有一回，我多买了一缸蜜，天天往茶里搁。",
        "喝了多久？",
        "喝到秋天。后来买蜜，总先看看有几只空罐。"],
    "flower_roll":[
        "我拿到的那只面包上，有个小小的花样。",
        "你从哪儿开始吃的呀？",
        "我把它留到最后。我娘也这么吃。"]
}

const INVITED=["for_three","packet","across","stars"]
const NAMES=["pu","su","su","gu"]
const FLAG="lane:"
const LAST="talk:"
const SIGN=preload("res://systems/spool.gd")
const TENDER=["eight","nine","ten"]
const EARLY_MIX=["rolls","mix","both","dough_back"]
const QUIET=["eight","nine","scrap","basket","handful","pocket","late","night_road","press","whale","bloom","paint","sprout","table","stool"]
const QUESTION=["short_wing","splash","press","sprout","hive","two_cats","afterglow","old_train","canvas","sugar","blue_train","sunday","pocket","night_road"]
const GLAD=["short_wing","coming_back","round","ten","both","mix","stool","sugar","shelter","rail","print","two_cats","splash","stars","late","across","press","afterglow","blue_train","flower_roll"]
const PAUSE=["eight","nine","late","night_road"]

static func choices(who,b):
    # One event can yield a different afterthought for each listener.
    # Neither the quoted price nor an unsealed draft counts as a sale.
    var q=[]
    if b.home and b.phase==b.CLOSED:
        var reservation=b.Promise.pending(b)
        if reservation>0:
            if b.Promise.fit(b):
                if who==NAMES[reservation-1]:q.append(INVITED[reservation-1])
            elif who=="pu":q.append("late")
    match who:
        "lin":
            if b.phase in [b.WAIT,b.PACKED] and b.day==1 and b.close_tray():
                if b.dough()>0:q.append("scrap")
                elif b.fruit()>=2:q.append("basket")
                elif b.fruit()==1:q.append("one_apricot")
                elif b.fruit()==0:q.append("flat")
            if b.day==1 and b.phase==b.CLOSED and not b.repaired:
                var shell=10-b.projected()
                if shell==0 or b.earned<shell:q.append(TENDER[clampi(b.projected()-8,0,2)])
            if b.home:
                if b.day>1 and "press:swallow" in b.tutorial:q.append("short_wing")
                if b.trades>0:q.append("handful")
                if b.departures:q.append("blue_train")
                if b.cupful and b.phase==b.CLOSED:q.append("porch")
                if b.flowerboat:q.append("spent")
                if b.day==1 and b.sold.size()==4 and b.flower_at(b.sold[3])!=0:q.append("flower_roll")
        "lan":
            if b.home:
                if b.day>1 and "lane:short_wing" in b.tutorial:q.append("coming_back")
                if b.bouquet:q.append("pocket")
                if b.night_home:q.append("night_road")
                if b.day==1 and b.first_bake:q.append(EARLY_MIX[clampi(b.first_bake.count(b.PIE),0,3)])
                if b.promenade==2 or 9 in b.letters:q.append("splash")
                if b.neighbours==3:q.append("shelter")
                if 10 in b.letters:q.append("table")
                if b.wing:q.append("lemon")
                if b.day>1 and b.first_bake:q.append(EARLY_MIX[clampi(b.first_bake.count(b.PIE),0,3)])
        "pu":
            if b.day>1 and "lane:postmark_flour" in b.tutorial:q.append("round")
            if b.flour_dab==2 and not "lane:postmark_flour" in b.tutorial:q.append("two_cats")
            if b.wind_mail()==3:q.append("letter")
            if b.day==1 and b.sold:q.append("print")
            if b.rides>0:q.append("rail")
        "gu":
            if b.lantern>=SIGN.RETURN:q.append("whale")
            if b.first_letter:q.append("sugar")
            if b.canvas or b.fascia or b.charm:q.append("sunday")
            if 2 in b.letters:q.append("stool")
            if b.ever_glide:q.append("canvas")
        "su":
            if b.flowerboat:q.append("afterglow")
            elif b.cellar.size()>=3:q.append("double")
            if b.bouquet and b.home:q.append("bloom")
            if b.windseed:q.append("sprout")
            elif b.nursery:q.append("new_grove")
            if b.hive_at()>=0 and (b.honey or b.morning_jar or b.rosettes):q.append("hive")
        "tao":
            if b.twins:q.append("press")
            if b.rides:q.append("old_train")
            if b.wind_car and b.departures:q.append("two_wheels")
            if b.repaired:q.append("paint")
    return q

static func fresh(who,b):
    if b.talk_log and b.talk_log[-1] in [LAST+who,"heard_%d_%s"%[b.day,who]]:return ""
    for idea in choices(who,b):
        if FLAG+idea not in b.tutorial:return idea
    return ""

static func pair(who,idea):
    var note=NOTES[idea]
    var first="listen" if idea in QUIET else "wave"
    var second="surprise" if idea in QUESTION else "listen"
    var last="laugh" if idea in GLAD else "listen" if idea in PAUSE else "hand"
    return [[who,note[0],first,"pair",idea],["man",note[1],second,"pair" if idea in PAUSE else "face",idea],
        [who,note[2],last,"face" if last=="laugh" else "pair",idea]]

static func stop(who,b):
    var idea=fresh(who,b)
    if idea=="":return []
    b.tutorial.append(FLAG+idea)
    remember(b,LAST+who)
    return pair(who,idea)

static func remember(b,stamp):
    # Six breakfast replies belong to this day. They must not play
    # again just because someone has chatted on their way to the bakery.
    if b.talk_log.size()>=46:
        var today="heard_%d_"%b.day
        for i in range(b.talk_log.size()-1,-1,-1):
            var old=b.talk_log[i]
            if old.begins_with(today):continue
            if i<8 or (old==stamp and b.talk_log.count(old)>9):
                b.talk_log.remove_at(i)
    b.talk_log.append(stamp)
