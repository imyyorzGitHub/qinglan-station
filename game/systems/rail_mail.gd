extends RefCounted
## These are reservations for the next morning. They do not change the
## recipes or prices on the tray the player has just baked.
const Tickets=preload("res://systems/vouchers.gd")
const ACCEPT=[
    ["我要软的。隔壁几家也一样。",""],
    ["留两袋让我挂在花车上。","杏花酥皮，和我的花茶配一对。"],
    ["画室里有几张嘴，一闻到这个味儿就得歇笔。","我得先把它画完。谁也不许动！"],
    ["船员问过两回了，明早配牛奶。","船一靠岸，我带大家来提。"],
    ["","修船费劲。给船坞留最厚的那几只！"],
    ["挂在车把上，骑一路都是面包味。","邮戳是圆的，杏派也是。明天一起送！"]]
const THANK=[
    "对了，小满。厨房那袋面粉，让我来揉。",
    "你瞧，我那一半，像不像一片花瓣？",
    "好脆。刚才那一口，画笔都吓了一跳。",
    "小船长，杏子一路平安，到港啦。",
    "是这股香味！装风叶时我就闻到了。",
    "有封急信。收信人是我的肚子。"]
const COUPLES=[
    [[0,3],[[0,"小岚，你还是把最好吃的那一口留到了最后。"],[3,"哪有。妈，这一口留给你。"]]],
    [[1,5],[[5,"阿穗，我现在敢睁开眼啦。"],[1,"那就快看海。我的袖子也能松开了吧？"]]],
    [[3,4],[[4,"下次你靠岸，就看那辆红车。"],[3,"瞧见了。岸上又多了一条船。"]]],
    [[0,4],[[4,"从前修车，收工时你总给我留个热面包。"],[0,"这回也留了。趁热呀。"]]],
    [[1,2],[[1,"画完了吗？花瓣都要飞走了。"],[2,"飞走了才好。我正想画风。"]]],
    [[3],[[3,"天天在海上，倒没从这个窗户看过海。"],[6,"今天轮到我当船长。"]]],
    [[4],[[4,"从前我都在底下修轮子。原来车上能看到这么远。"],[6,"下趟也给你留座。"]]],
    [[5],[[5,"店长，我能给你寄张车票吗？"],[6,"收件地址就写，窗边第五个座位。"]]]]
static func farewell(picks):
    for couple in COUPLES:
        var ok=true
        for i in couple[0]:
            if not picks[i]:ok=false
        if ok:return couple[1]
    return [[6,"一半留在手里，一半留给明天。"],[6,"外婆，小火车开到海边啦！"]]
static func response(guest,kind,picks):
    if guest==3 and kind==1:return "这只甜卷，晃晃悠悠地进港啦。"
    if guest==0 and picks[3]:return "小岚，慢点吃。又没人抢你的。"
    return THANK[guest]
static func mode(day):
    var f=Tickets.rules(day)
    var a="两条街都要请到"
    if f[Tickets.RATIO]:
        a="两街都请，"+("港口" if f[Tickets.RATIO]>0 else "山坡")+"至少占一半"
    if f[Tickets.COMPANY]:a+="　·　阿浦只和阿穗同车"
    return a
