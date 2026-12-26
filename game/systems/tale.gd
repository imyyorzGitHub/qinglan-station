extends RefCounted
## Spoken lines are kept short enough to read in a single cut. The
## important teaching is in the cost of each thing made on the table.
const Street=preload("res://systems/smalltalk.gd")
const CAPTIONS={"intro":"第一章　等风铃响","dock":"送到晴岚港","water":"山泉流进了果园",
    "close":"今日售罄","bell":"等风铃响","return":"欢迎回家","tomorrow":"天亮了"}
const OPENING=[
    ["man","外婆，你听。","listen","pair"],
    ["lin","听见啦。叮当一声，还有一声喵。","laugh","pair"],
    ["man","那是麦粒的铃铛！咱家的不响了，妈妈在船上怎么听得见？","surprise","face"],
    ["lin","去年那场风，把铃舌卷走啦。陶叔说，今早在船底捞着一片铜。","listen","pair"],
    ["lin","给码头的陶叔送个海盐包吧。跟着那只会学猫叫的海鸥走。","hand","pair"]]
const RETURN=[
    ["man","妈妈，你在船上听见了吗？","listen","pair"],
    ["lan","第一声很轻。第二声，船上的人都把头探出了窗。","laugh","face"],
    ["man","那第三声呢？","surprise","face"],
    ["lan","第三声，我在甲板上喊了你的名字。","laugh","pair"],
    ["man","欢迎回家，船长。明天早上，想吃什么？","cheer","face"],
    ["lan","店长做什么，我就吃什么。","listen","pair"]]
const LAST_SUMMER=[
    ["man","是去年那朵！那时都被我攥蔫了。","surprise","face"],
    ["lan","我把它夹在回家这条航线上。翻到这页，我就知道快到了。","listen","face"],
    ["man","那今天这朵呢？","listen","pair"],
    ["lan","今天这朵，陪我在这儿过夏天。","laugh","pair"],
    ["man","那……明天早上，船长想吃什么？","cheer","face"],
    ["lan","店长做什么，我就吃什么。","laugh","pair"]]
const SHORT={
    "lin":["围裙口袋里找找，有时会掉进去一颗杏核。","今天的风真好。把窗子支起来吧。","麦粒从前怕人，躲在面粉袋子后头，只有尾巴尖露在外面。","有些日子，我光闻着炉子里的香味，就知道是谁揉的面。"],
    "tao":["刚补完一条小船。闻见松脂味儿了吗？","瞧那道白浪，信天翁也跟着船回来了。","下回要量风，别看我那面小旗。它总爱在杆上打结。"],
    "gu":["我在画镇上的树。等我画完左边，右边已经冒了新叶子。","我借了两本书，一本自己读，一本垫在画板底下。"],
    "su":["你知道是哪一株杏树先结果吗？是桥东边最矮的那一株。","院里并排放张椅子和一盆花，麦粒就有地方躲太阳了。"],
    "pu":["偷偷告诉你，风车坡上有股看不见的风。撑伞跳一下，能看见半座岛。","我给自己写过一封信。早上寄出去，下午又自己送回家。","寄到七号的包裹好重。里面是一双新雨靴，还有两块试水的小石头。"],
    "lan":["真怪，一回到家，就总想顺着面包香转个弯。","海图上，晴岚只有一小点。可我能指给你看，咱家的小店就在这里。","衣服口袋里总有洗不干净的沙子。晒干了抖一抖，就听见潮水。"]}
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
    ["妈妈","两双湿鞋","早上说好一人撑一边。回到家，伞明明一点也没漏，怎么会有两双湿透了的鞋呢？\n\n外婆问起来，你可别告诉她，第一个往水洼里跳的是我。"],
    ["妈妈","靠海的那张桌","小满店长：\n有一年我也像你这么高。外婆觉得我够不着桌子，在矮凳上缝了只厚垫子。\n\n你瞧，蓝的那只，垫子底下还绣着我歪歪扭扭的名字。下回出海前，咱们再来喝茶吧。"],
    ["小岚","汽水铺的旧账页","七月十八，晴。\n\n今天卖了十杯汽水，用掉二十片柠檬。十片从店里拿的，十片是我自己摘的。\n\n总有人买一杯，要两根吸管呀。\n\n小岚，十一岁"]]
const RAIN=[
    ["lan","小满，你瞧。","listen","face"],
    ["man","是我画的雏菊！怎么有一朵少了片花瓣？","listen","daisy"],
    ["lan","那时你说，留个缺口，太阳才有地方钻进来。","laugh","face"],
    ["man","像是要出太阳了。咱们挤一把伞回家吧。","laugh","pair"]]
const POST_REPLY={
    "lin":["早上是谁在磨坊门口学风铃响呀？","外婆也分得出来？","嗯。骑着车的那只，末尾还笑了一声。"],
    "su":["给你看，我把纸袋折成了花盆。","里头埋了什么？","昨天你帽檐上粘的那颗种子。叫它小小满，怎么样？"],
    "gu":["本来要画你送早餐的样子。可惜呀。","是我骑太快了吗？","是早饭太香。我一放下笔，就忘了再拿起来。"],
    "lan":["轮机舱那小伙子，今天破天荒地上甲板看了日出。","今天的日出特别好看吗？","他说，再不来，小满送的早饭就要被我们分光啦。"],
    "tao":["那帮孩子等你使劲摇车铃。我说，都别出声。","怕吵醒谁吗？","听听船坞里的回音。一辆车进来，三辆车跟着响。"],
    "pu":["快递员收到包裹，该在这里签收，是吧？","你在纸袋上画什么呀？","一辆车，两只翅膀。还有你的那把小红伞。"]}
static func reply_waiting(key,book):
    if not book.run_sheet or key not in POST_REPLY:return false
    var idx=book.Vouchers.KEYS.find(key)
    if idx==-1 or not (book.run_sheet[1]&(1<<idx)):return false
    return ("heard_%d_%s"%[book.day,key]) not in book.talk_log
static func morning_mail(key,book):
    if not reply_waiting(key,book):return []
    var stamp="heard_%d_%s"%[book.day,key]
    Street.remember(book,stamp)
    var text=POST_REPLY[key]
    return [[key,text[0],"wave","pair"],["man",text[1],"listen","face"],[key,text[2],"laugh","pair"]]
static func hello(key,book):
    var reply=morning_mail(key,book)
    if reply:return reply
    var scene=Street.stop(key,book)
    if scene:return scene
    var groups=SHORT[key]
    var said=book.talk_log.count(key)
    var line=groups[posmod(book.day+said-1,groups.size())]
    if key=="lin":
        if book.home:
            if book.phase==book.CLOSED and said%3==0:line="喂，店长，一起看晚霞吧。明早换我揉面。"
            elif book.phase==book.WAIT and not book.milled and said%3==1:line="山上来水了。我把面袋晾在水车边，你替我带回来吧。"
            elif book.phase==book.WAIT and book.ready() and said%3==1:line="今天，想从哪一团面开始揉呀？"
        elif not book.delivered: line="港口那条长长的木栈桥，陶叔就站在尽头。"
        elif not book.water: line="沿磨坊右手边那条路爬上山。要是水能拐过两道弯，就到果园啦。"
        elif not book.ready(): line="面粉一袋，杏子六颗。老面已经发好，就等你来揉了。"
        elif book.phase==book.WAIT: line="先在盘里摆摆看。没进炉子，随时都能拆开重做。"
        elif book.phase==book.CLOSED and not book.home:
            if book.short_by()>0: line="小时候玩过寻宝吧？海滩上藏着杏花陶贝。拿去换点铜料吧。"
            elif book.repaired: line="把它挂上吧。说不定妈妈的船已经过了灯塔。"
            else: line="十枚贝币都凑齐了，趁着太阳还没下山，去找陶叔吧。"
    if key=="tao" and not book.repaired:
        if not book.water: line="转动木槽，先接住上游的水，再看它往哪边拐。"
        else: line="铜片在我兜里。你安心开店，十枚贝币就能换齐修铃的材料。"
    if key=="pu" and book.purchases.size()>0 and said%2==1:
        line="门口竖起了红邮筒，那我以后可有活儿干啦！" if has_mailbox(book) else "我包里有给你的信。等你在院里装个邮筒，我就送过去。"
    if key=="pu" and book.delivered and book.wind_mail()<3 and book.talk_log.count("pu")%2==0:
        line="有三封你的信，刚从船上卸下就叫风吹跑啦！看到卷着羽毛的风了吗？飞上去试试。"
    if key=="lan" and book.day>1 and not book.wind_car and said%3==0:
        line="以前，你外婆一听见车铃，就知道该把面包送去站台了。纸鸢号停了这么久，我都快忘了它的声音。"
    if key=="tao" and book.day>1 and said%3==0:
        if book.rides>0: line="我在这儿听见铃啦。麦粒没把爪子伸出车窗吧？" if book.cat_friend else "山坡上的车铃，海边的风铃。隔着一座岛，一问一答。"
        elif not book.wind_car: line="纸鸢号还停在风车坡站。我给你留了张条子，夹在手记里。"
    if key=="su" and book.water and book.got_fruit()<6 and said%3==0: line="我刚看见一只小橘猫在杏树下打滚。摸摸它，兴许它愿意帮你。"
    if key=="su" and book.delivered and not book.home and not book.bouquet and said%2==0:
        line="咱们把面包房的蜡纸折成花了。来我家窗下挑几朵，给妈妈接风吧。"
    Street.remember(book,key)
    return [[key,line,"wave","pair"]]
static func has_mailbox(book):
    for row in book.purchases:
        if row[0]==4: return true
    return false
static func dock(book):
    if not book.delivered:
        var last="借你个背篓。山上的木槽歪了，去把水引回磨坊和果园吧。"
        if book.water: last="这背篓给你！装一袋面粉、六颗杏，正好一炉。"
        if book.milled and book.got_fruit()==6: last="好家伙，材料都备齐了。那我等着你的好消息！"
        return [["tao","你们俩都来啦！嘿，海盐包还是热的。","taste","pair"],
                ["tao","你瞧，铜片上这朵杏花，是你妈妈小时候刻的。","hand","face"],
                ["tao","磨成一枚新铃舌，还得添十枚贝币的铜料。","listen","pair"],
                ["man","十枚……我来开一天面包房！","cheer","face"],
                ["tao",last,"wave","pair"]]
    if book.can_pay() or (book.short_by() and book.short_by()<=book.earned):
        var ask="陶叔，十枚贝币，刚刚好。" if book.can_pay() else "陶叔，我还差%d枚贝币。这些陶贝，可以换铜料吗？"%book.short_by()
        var reply="好眼力！我孙女每天藏九枚，回来一枚，就给她的铃串上一枚。" if not book.can_pay() else "我就知道你会来。你听，磨圆的铜片，也有自己的声音。"
        return [["man",ask,"hand","pair"],["tao",reply,"work","face"],["tao","拿稳喽。刻着杏花的那一面，朝着海。","hand","pair"]]
    return hello("tao",book)
static func finish_bell(book):
    return [["lin","小满，听！海那边也有声音。","listen","pair"]]
# Each visit hints at something a neighbour will do with the purchase.
# The first order still comes from the pastries physically on the sill.
const ORDERS=[
    {"pu":"一个%s！我还赶着去收信呢。","su":"我从花店就闻见了。来个%s！","gu":"一份%s，带去码头写生。","lin":"这份%s，给船长留着。"},
    {"pu":"一个%s，底下垫张蜡纸哦。","su":"来个%s。我去池边占个位子。","gu":"要个%s。纸别包得太紧。","lin":"我也带个%s去野餐。"},
    {"pu":"一个%s。阿穗托我把核带回去。","su":"好圆的%s！配我的花茶正好。","gu":"来一份%s，像春天那样甜的。","lin":"来个%s。还记得串花环吗？"},
    {"pu":"给我个%s。等下还要去摆摊！","su":"集市上可热了。我要一份%s。","gu":"来个%s。我爸守摊时最爱吃这个。","lin":"给我留个%s，我也去凑个热闹。"},
    {"pu":"一份%s。我去给第一盏灯点火。","su":"要个%s，今晚带到海边吃。","gu":"给我个%s。天上刚亮了一颗星。","lin":"我也来个%s，边等灯边吃。"}]
const FAREWELL=[
    {"pu":"烫烫烫，好香！","su":"比树上摘的还甜。","gu":"能画到日落啦。","lin":"喏，收好。"},
    {"pu":"这张能折成小船！","su":"嘘，别惊动小鸭子。","gu":"多谢。船帆有着落了。","lin":"池边见，小船长！"},
    {"pu":"杏核，一颗也不落。","su":"来杏树下找我！","gu":"春天跑进嘴里啦。","lin":"别忘了带篮子。"},
    {"pu":"听，摊子支起来啦。","su":"扇子借我用用吧。","gu":"待会儿帮我转转风车？","lin":"我先去看摊啦！"},
    {"pu":"又能多点几盏了！","su":"晚上可别睡早了。","gu":"我去给它添个伴。","lin":"你妈妈在码头等你。"}]
static func customers(key,k,book):
    var line=ORDERS[book.season()][key]
    if key=="su" and book.day==1 and not book.bouquet:line="一个%s。来花铺呀，给你妈妈挑朵花！"
    if book.day==1 and key=="gu" and book.tray.size()==3:line="这份%s，让我请船长吧。"
    if book.day>1 and book.season()==0 and key=="lin":line="还想吃那天的%s，惦记好久啦。"
    if book.season()==2 and key=="pu" and book.promenade==2:line="给我个%s。你们俩怎么都湿了？"
    if key=="pu" and book.day==2 and "lane:postmark" in book.tutorial:line="小满店长，早！来一只%s。"
    if book.Promise.invited(book,key):line=book.Promise.WELCOME[book.Promise.GUESTS.find(key)]
    return line%book.GOODS[k]
# The order calls for a kind of bread. Which of the matching plates
# crosses the counter is the baker's choice.
const FLOWERS={
    "pu":["麦粒也来盖邮戳啦！","我要寄给春天。","快信！燕子来取件了。","这封信，寄给大海！"],
    "su":["我花盆里也有这脚印。","杏树又开一回了！","花棚里住着一对呢。","它喷水，能浇几盆花？"],
    "gu":["四颗小豆子。别动，我画！","还留了一片绿。","这两笔尾巴，好！","蓝里加点绿，像咱们的海。"],
    "lin":["麦粒洗过爪子了？","这副铜模子，还认得呀。","屋檐底下有个空窝呢。","给船长。尾巴留给你。"]}
static func thanks(key,book):
    if book.Promise.invited(book,key):return book.Promise.THANKS[book.Promise.GUESTS.find(key)]
    if book.sold and FLOWERS.has(key):
        var motif=book.flower_at(book.sold[-1])
        if motif:return FLOWERS[key][motif-1]
    if key=="pu" and book.flour_dab==1:return "嘿，鼻尖上还藏着一撮面粉！"
    if key=="pu" and book.flour_dab==2:return "呀，麦粒也和你一起揉面啦？"
    if key=="su" and book.day==1 and not book.bouquet:return "花在窗台上！"
    if book.season()==0 and key=="su" and book.warmth==3:return "边上这点儿焦糖最好吃！"
    if book.season()==0 and key=="lin" and book.day==1 and book.tender>=10:return "数数看，正好十枚！"
    if book.season()==4 and book.sold.size()==1:return "这就有%d盏灯啦！"%book.price(book.tray[book.sold[0]])
    return FAREWELL[book.season()].get(key,"谢谢！")
static func guide(key,book):
    var label={
        "dock":"把海盐包送到码头",
        "source":"接通山上的木水槽",
        "mill":"去磨坊取一袋面粉",
        "table":"回面包房配一炉点心",
        "oven":"把烤盘送进石炉",
        "counter":"把面包摆到窗口" if book.phase==book.BAKED else "招呼等在窗口的街坊",
        "shell":"在海滩再找 %d 枚陶贝"%maxi(0,book.short_by()-book.earned),
        "recover":"收回摆件，取回陶贝",
        "bell":"把铃舌挂回屋檐下",
        "ferry":"去码头接妈妈回家",
        "home":"到面包房楼上看看"}
    if key=="dock" and book.delivered:
        return "拿陶贝找陶叔换铜料" if book.short_by()>0 else "带十枚贝币去找陶叔"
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
    if key=="source": return "顺着水渠上山，找石头边的泉眼"
    if key=="table": return "店前有张铺了白布的木桌"
    if key=="oven": return "趁进炉前，还能回桌边改配方"
    if key=="ferry": return "晴岚号已经靠岸了"
    if key=="bell": return "风铃在红白条纹的雨棚旁"
    if key=="shell": return "沿着潮线走，留意闪光"
    if key=="home": return "随时散步、摆花，困了就上床睡觉"
    if key=="recover": return "布置时可收回摆件，全额退回"
    return ""
