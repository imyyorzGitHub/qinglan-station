extends RefCounted
## Spoken lines are kept short enough to read in a single cut. The
## important teaching is in the cost of each thing made on the table.
const CAPTIONS={"intro":"第一章　等风铃响","dock":"送到晴岚港","water":"山泉流进了果园",
    "close":"今日售罄","bell":"等风铃响","return":"欢迎回家","tomorrow":"天亮了"}
const OPENING=[
    ["man","外婆，你听。","listen","bell"],
    ["lin","我听见海鸥……还有你肚子叫。","laugh","pair"],
    ["man","风这么大，铃却不响。妈妈今天怎么认得咱们家？","surprise","face"],
    ["lin","去年那场风，把铃舌卷走啦。陶叔说，今早在船底捞着一片铜。","listen","pair"],
    ["lin","跑一趟码头吧。顺便把这个海盐包给他，趁热。","hand","pair"]]
const RETURN=[
    ["lan","小满！","wave","boat"],
    ["man","妈妈，你在船上听见了吗？","listen","pair"],
    ["lan","第一声很轻。第二声，船上的人都把头探出了窗。","laugh","face"],
    ["man","那第三声呢？","surprise","face"],
    ["lan","第三声，我在甲板上喊了你的名字。","laugh","pair"],
    ["man","欢迎回家，船长。明天早上，想吃什么？","cheer","face"],
    ["lan","店长做什么，我就吃什么。","listen","pair"]]
const SHORT={
    "lin":["今天听见风铃了吗？","今天的风真好。把窗子支起来吧。","麦粒从前怕人，躲在面粉袋子后头，只有尾巴尖露在外面。"],
    "tao":["刚补完这条小船。来，站在船头望一望。","瞧那道白浪，信天翁也跟着船回来了。"],
    "gu":["我在画镇上的树。等我画完左边，右边已经冒了新叶子。","我借了两本书，一本自己读，一本垫在画板底下。"],
    "su":["你知道是哪一株杏树先结果吗？是桥东边最矮的那一株。","院里并排放张椅子和一盆花，麦粒就有地方躲太阳了。"],
    "pu":["偷偷告诉你，风车坡上有股看不见的风。撑伞跳一下，能看见半座岛。","我给自己写过一封信。早上寄出去，下午又自己送回家。"],
    "lan":["我最想念的，是家里那只烤得焦黄的小面包。","海图上，晴岚只有一小点。可我能指给你看，咱家的小店就在这里。"]}
const LABELS=["归航的船","杏花邮戳","借风的伞"]
const VIEW_LINES=[
    "越过灯塔就是外海。每天最后一束光落在这儿。",
    "磨坊的水流得慢，四只鸭子游进了同一幅画。",
    "我从风车坡飞起来，屋顶一片一片，像烤得刚好的酥皮。"]
const MAIL=[
    ["阿浦","小满店长","我把你新立的信箱画到了投递图上。\n从前我跑过这里，总忍不住往面包房里望。这回可有正经理由停下啦！\n\n附上我最喜欢的杏花邮戳。"],
    ["外婆","给接班的小老板","还记得第一次做的面包吗？你把三个派堆到一起，说要造一座三层的房子。\n\n我在橱柜底下找到了当年的小围裙。放进阁楼的海员箱了，回来试试吧。"],
    ["顾先生","花旁边的长椅","我在你摆的长椅上画了好一会儿。原先只想画棵树，画着画着，连边上那盆花也舍不得漏掉。\n\n这本速写簿还剩半页，给你留着。"],
    ["阿穗","杏树下的秘密","杏树的叶子卷起来，并不都是缺水。要是叶梢闪着光，就别碰它。\n\n里面有一只蝴蝶，正编着明年春天的翅膀。"],
    ["妈妈","我的小满","从海上看，每个港口都有一排亮闪闪的灯。\n\n只有一个港口，闭上眼也能认出来。"],
    ["妈妈","屋顶上有一片海","你四岁那年，我带你上阁楼看海。你踮起脚，窗外却只有一片红屋瓦。\n\n你说，海也有红的呀，今天的浪好整齐。"],
    ["妈妈","灯塔替我眨了眼","我去上第一班夜航那晚，你不肯睡。你说要陪我值班。\n\n半夜，灯塔闪了两下。外婆后来才告诉我，你早就抱着枕头睡着啦。"],
    ["妈妈","伞上的小花","有一年在磨坊躲雨，我用你的蜡笔在伞上画了一朵雏菊。你嫌一朵太孤单，我俩一直画到雨停。\n\n还记得吗？那天，整条路上只有我们带着一片蓝天。"],
    ["陶叔","给七号车的风","小满，你阁楼那辆小火车，是我照着纸鸢号削的。车头那片风叶，我在船厂找了好久。昨天，你妈妈带回了剩下的半片！\n\n我把它焊好了，搁在风车坡站。料钱八枚贝币，不急。等你开车，记得冲码头摇摇铃。"],
    ["妈妈","两双湿鞋","早上说好一人撑一边。回到家，伞明明一点也没漏，怎么会有两双湿透了的鞋呢？\n\n外婆问起来，你可别告诉她，第一个往水洼里跳的是我。"]]
const RAIN=[
    ["lan","小满，你瞧。","listen","face"],
    ["man","是我画的雏菊！怎么有一朵少了片花瓣？","listen","daisy"],
    ["lan","那时你说，留个缺口，太阳才有地方钻进来。","laugh","face"],
    ["man","像是要出太阳了。咱们挤一把伞回家吧。","laugh","pair"]]
static func hello(key,book):
    var groups=SHORT[key]
    var line=groups[posmod(book.day+book.talk_log.count(key)-1,groups.size())]
    if key=="lin":
        if not book.delivered: line="港口那条长长的木栈桥，陶叔就站在尽头。"
        elif not book.water: line="沿磨坊右手边那条路爬上山。要是水能拐过两道弯，就到果园啦。"
        elif not book.ready(): line="面粉一袋，杏子六颗。老面已经发好，就等你来揉了。"
        elif book.phase==book.WAIT: line="先在盘里摆摆看。没进炉子，随时都能拆开重做。"
        elif book.phase==book.CLOSED and not book.home:
            if book.short_by()>0: line="陶叔给孙女攒海贝做风铃。去海滩找两枚，换点铜料吧。"
            elif book.repaired: line="把它挂上吧。说不定妈妈的船已经过了灯塔。"
            else: line="十枚贝币都凑齐了，趁着太阳还没下山，去找陶叔吧。"
        elif book.home: line="喂，店长，一起看晚霞吧。明早换我揉面。"
    if key=="tao" and not book.repaired:
        if not book.water: line="转动木槽，先接住上游的水，再看它往哪边拐。"
        else: line="铜片在我兜里。你安心开店，十枚贝币就能换齐修铃的材料。"
    if key=="pu" and book.purchases.size()>0:
        line="门口竖起了红邮筒，那我以后可有活儿干啦！" if has_mailbox(book) else "我包里有给你的信。等你在院里装个邮筒，我就送过去。"
    if key=="pu" and book.delivered and book.wind_mail()<3 and book.talk_log.count("pu")%2==0:
        line="有三封你的信，刚从船上卸下就叫风吹跑啦！看到卷着羽毛的风了吗？飞上去试试。"
    if key=="lan" and book.day>1 and not book.wind_car:
        line="以前，你外婆一听见车铃，就知道该把面包送去站台了。纸鸢号停了这么久，我都快忘了它的声音。"
    if key=="tao" and book.day>1:
        if book.rides>0: line="我在这儿听见铃啦。麦粒没把爪子伸出车窗吧？" if book.cat_friend else "山坡上的车铃，海边的风铃。隔着一座岛，一问一答。"
        elif not book.wind_car: line="纸鸢号还停在风车坡站。我给你留了张条子，夹在手记里。"
    if key=="su" and book.water and book.got_fruit()<6: line="我刚看见一只小橘猫在杏树下打滚。摸摸它，兴许它愿意帮你。"
    book.talk_log.append(key)
    if book.talk_log.size()>46: book.talk_log.pop_front()
    return [[key,line,"wave","pair"]]
static func has_mailbox(book):
    for row in book.purchases:
        if row[0]==4: return true
    return false
static func dock(book):
    if not book.delivered:
        var last="山上的木槽歪了。先把水引下来，磨坊才能磨面，果园也等着喝水呢。"
        if book.water: last="我听见水车在转了！拿上磨坊的面粉，再摘六颗杏，够做一炉。"
        if book.milled and book.got_fruit()==6: last="好家伙，材料都备齐了。那我等着你的好消息！"
        return [["tao","还是热的！我正想念这一口海盐呢。","taste","pair"],
                ["tao","你瞧，铜片上这朵杏花，是你妈妈小时候刻的。","hand","face"],
                ["tao","磨成一枚新铃舌，还得添十枚贝币的铜料。","listen","pair"],
                ["man","十枚……我来开一天面包房！","cheer","face"],
                ["tao",last,"wave","pair"]]
    if book.can_pay() or (book.short_by() and book.short_by()<=book.earned):
        var ask="陶叔，十枚贝币，刚刚好。" if book.can_pay() else "陶叔，我还差%d枚贝币。这些海贝，可以换铜料吗？"%book.short_by()
        var reply="正好，我孙女想做一串贝壳铃。我和她一起磨的，你看看。" if not book.can_pay() else "我就知道你会来。你听，磨圆的铜片，也有自己的声音。"
        return [["man",ask,"hand","pair"],["tao",reply,"work","face"],["tao","拿稳喽。刻着杏花的那一面，朝着海。","hand","pair"]]
    return hello("tao",book)
static func finish_bell(book):
    return [["lin","小满，听！海那边也有声音。","listen","pair"]]
static func customers(key,k,book):
    var snack=book.GOODS[k]
    var serve={
        "pu":"给我一个%s！我好赶下一趟邮船。"%snack,
        "su":"我闻着香味来的，来个%s吧。"%snack,
        "gu":"一份%s，谢谢。想带去写生。"%snack,
        "lin":"最后这个%s，给船长留着。"%snack if not book.home else "今天这一炉，最后一个我包了。"}
    return serve.get(key,"来一份%s。"%snack)
static func thanks(key,quality):
    if quality==3 and key=="su": return "边上这点儿焦糖最好吃！"
    return {"pu":"烫烫烫，好香！","su":"和树上摘的一样甜。","gu":"有了它，我能画到日落。","lin":"喏，收好。"}.get(key,"谢谢！")
static func guide(key,book):
    var label={
        "dock":"把海盐包送到码头",
        "source":"接通山上的木水槽",
        "mill":"去磨坊取一袋面粉",
        "table":"回面包房配一炉点心",
        "oven":"把烤盘送进石炉",
        "counter":"把面包摆到窗口" if book.phase==book.BAKED else "招呼等在窗口的街坊",
        "shell":"在海滩再找 %d 枚海贝"%maxi(0,book.short_by()-book.earned),
        "recover":"收回摆件，取回海贝",
        "bell":"把铃舌挂回屋檐下",
        "ferry":"去码头接妈妈回家",
        "home":"到面包房楼上看看"}
    if key=="dock" and book.delivered:
        return "拿海贝找陶叔换铜料" if book.short_by()>0 else "带十枚贝币去找陶叔"
    if key.begins_with("apricot"):
        return "拾起掉落的杏子" if book.fell(int(key[-1])) else "到杏树下摇一摇"
    return label.get(key,"去港湾逛逛")
static func hint(key,book):
    if key.begins_with("apricot"): return "熟杏  %d / 6    ·    桥两边都有"%book.got_fruit()
    if key=="dock":
        if book.delivered: return "晴岚港    ·    修一枚铃舌"
        return "往海边走，找蓝帽子的陶叔"
    if key=="mill": return "水轮下面，取面粉揉 4 份面团"
    if key=="counter": return "甜卷和杏派都要趁热卖"
    if key=="source": return "过磨坊前的木桥，沿水渠上山"
    if key=="table": return "店前有张铺了白布的木桌"
    if key=="oven": return "趁进炉前，还能回桌边改配方"
    if key=="ferry": return "晴岚号已经靠岸了"
    if key=="bell": return "风铃在红白条纹的雨棚旁"
    if key=="shell": return "沿着潮线走，留意闪光"
    if key=="home": return "随时散步、摆花，困了就上床睡觉"
    if key=="recover": return "布置时可收回摆件，全额退回"
    return ""
