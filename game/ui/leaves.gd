extends "res://ui/miniature.gd"
func menu_screen():
    box(0.,0.,W,H,Color("092c2ab1"))
    match g.modal:
        "map": atlas()
        "ledger": journal()
        "tickets": tickets()
        "honeybook": honey_book()
        "mail": one_letter()
        "card": postcard()
        "printing":choose_bedside_frame()
        "pause": paused()
        "timetable":timetable()
        "passage": ticket_desk()
        "options": options()
        "help": help()
        "finish": chapter_end()
        "sleep","reset": confirm()
func paused():
    var w=734.
    var h=661.
    leaf(w,h)
    var y=cy-253.
    ear(cx-126.,y+6.,.86,HONEY,-1)
    ear(cx+126.,y+6.,.86,HONEY,1)
    var visiting=g.trips.live>=0
    middle("正在试乘" if visiting else "歇一会儿",cx,y,46,PINE,PEN)
    var line1="第 %d 天    ·    %s    ·    %d 枚贝币"%[b.day,b.fair()[0],b.tender]
    if not b.introduced: line1="第一章    等风铃响"
    middle(line1,cx,y+65.,21+large/2,MUD,SONG)
    var body=y+120.
    button("back","回到晴岚",cx,body,490.,70.,0,"play",26+large)
    button("options","设置",cx-131.,body+81.,224.,60.,1,"settings",22+large)
    button("help","怎么玩",cx+131.,body+81.,224.,60.,1,"book",22+large)
    if visiting:button("daypass","换一站",cx-131.,body+157.,224.,60.,3,"wind",22+large)
    else:button("save","保存进度",cx-131.,body+157.,224.,60.,1,"check",22+large)
    button("full","切换全屏",cx+131.,body+157.,224.,60.,1,"",22+large)
    if b.introduced:
        button("ticketcase","带走回程票" if touch or pad else "J    带走回程票",cx,body+233.,490.,60.,1,"mail",22+large)
    var native=not OS.has_feature("web")
    button("title","结束试乘" if visiting else "返回标题",cx-131. if native else cx,body+317.,224. if native else 490.,61.,6,"",22+large)
    if native: button("exit","退出游戏" if visiting else "保存并退出",cx+131.,body+317.,224.,61.,6,"",22+large)
    var how="由当前浏览器保存旅程" if not native else "已在这台设备上自动保存"
    if visiting:how="结束或换站后不留进度。想接着玩，先带走回程票。"
    middle(how,cx,cy+264.,19+large/2,MUD,REG)
func heading(text,y):
    var len1=measure(text,42,PEN)
    middle(text,cx,y,42,PINE,PEN)
    for side in [-1.,1.]:
        ear(cx+side*(len1*.5+21.),y+9.,.76,HONEY,side)
func options():
    leaf(1091.,678.)
    var y=cy-266.
    heading("旅途设置",y)
    var left=cx-485.
    var right=cx+32.
    line(Vector2(cx,y+63.),Vector2(cx,y+515.),LINE,1.37)
    var t=0
    var sections=[
        ["音乐","music"],["环境与动作","effects"],["剧情配音","dialogue"],["画面质量","quality"],["镜头灵敏","speed"],["手柄振动","rumble"],["摇杆死区","deadzone"],["全屏显示","full"],
        ["全部静音","muted"],["加大文字","large"],["路线提示","hints"],["总是奔跑","running"],["触屏按键","touch"],["减少动态效果","reduced"],["反转俯仰","invert"],["自动对话","autoplay"]]
    for row in sections:
        var key=row[1]
        var x=left if t<8 else right
        var yy=y+84.+(t%8)*57.3
        var chosen=hands.tab in ["setting@"+key,"decrease@"+key] or (key=="full" and hands.tab=="full")
        if chosen:
            box(x-18.,yy-26.5,481.,53.,Color("ffe4a3"),26)
            arrow(x-8.,yy,5.,RUST)
        word(row[0],x+5.,yy,22+large/2,PINE if chosen else INK)
        var bool_opt=t>=8
        var button_x=x+321.
        var gap=110.
        var value=g.prefs.get(key)
        if key=="full":
            button("full","切换全屏",button_x,yy,183.,45.,1,"",21)
        elif bool_opt:
            var full_touch=key=="touch" and DisplayServer.is_touchscreen_available()
            var set_to=bool(value) or full_touch
            var k="setting@"+key
            var bw=106.
            var bg=GREEN if set_to else Color("aa9772")
            if hover(k): bg=RUST
            var dx=1. if set_to else -1.
            box(button_x-bw*.5,yy-21.,bw,42.,bg,21)
            dot(button_x+dx*29.,yy,16.6,IVORY)
            middle("开" if set_to else "关",button_x-dx*16.,yy-1.,19,PARCH)
            register(k,Rect2(button_x-65.,yy-26.,130.,52.))
        else:
            button("decrease@"+key,"−",button_x-gap,yy,50.,45.,1,"",25)
            if key=="quality":
                middle(["轻快","均衡","精细"][int(value)],button_x,yy,21+large/2,GREEN)
            else:
                middle("%d%%"%roundi(value*100.),button_x,yy,21+large/2,GREEN)
            button("setting@"+key,"+",button_x+gap,yy,50.,45.,1,"",25)
        t+=1
    var caption="设置会自动保存。若转身时不流畅，试试「轻快」画质。"
    if pad:caption="摇杆或方向键移动，A 确认，左右肩键微调数值，B 返回。"
    if g.initial_quality!=g.prefs.quality: caption="画质已保存。光影立即生效，草木密度在下次启动时更新。"
    var selected=hands.tab if hands.tab!="" else over
    if selected.ends_with("@deadzone"):caption="松手还在走，就调高摇杆死区。要推很远才动，就调低一点。"
    if selected.ends_with("@rumble"):caption="调到 0% 关闭手柄振动。部分手柄或浏览器不支持振动。"
    middle(caption,cx,cy+284.,20+large/2,MUD,REG)
func help():
    leaf(1085.,689.)
    var y=cy-272.
    heading("怎么玩",y)
    var x=cx-454.
    var z=cx+46.
    var one=[
        ["WASD  /  方向键","走路"],["Shift","按住跑步"],["空格","跳跃，空手时长按撑伞"],["拖动  /  滚轮","转动镜头，拉近拉远"],
        ["E  或 点击","互动，推进对话"],["Q  /  T","找方向，跟着路线走"],["R  /  Esc","镜头回正，返回或暂停"]]
    var two=[["M  /  B","地图，小满手记"],["G  /  C","布置，呼唤麦粒"],["P  /  H","拍照模式，隐藏提示"],["1  /  2","做杏派，做甜卷"],
        ["退格  /  E","退回一份，端起烤盘"],["空格","添火，松开降温"],["1 至 4","递出对应的点心"]]
    var tail="点地面或人物能走过去。摸摸麦粒，空手时按 X，让它带你散步。"
    if touch and not pad:
        one=[["左边拖动","走路，推远些就会跑"],["右边拖动","环顾四周"],["跳跃","双手空着时长按撑伞"],["点地面","走到那里"],["点人或物","走过去，互动"],["点左上任务","带路，再点就停"],["点右上地图","挑想去的地方"]]
        two=[["菜篮","布置小院"],["相机","拍照，点画面藏起按钮"],["猫脸","呼唤麦粒"],["木槽","直接点木槽来旋转"],["烤盘","点做好的点心可撤回"],["石炉","长按添火，松开降温"],["柜台","把客人喜欢的点心递给他"]]
        tail="摸摸麦粒，选「你带路」一起散步。点案板两边的样品，能直接做点心。"
    elif pad:
        one=[["左摇杆","走路"],["右肩键","按住跑步"],["X  /  右扳机","跳跃，空手时长按撑伞"],["右摇杆","转动镜头"],["A","互动，推进对话"],["Y","跟着路线走"],["左肩键 / B","镜头回正，返回"]]
        two=[["选择键","小镇地图"],["方向键","手记、麦粒、布置、拍照"],["A  /  X","做杏派，做甜卷"],["左肩键  /  Y","撤一份，端起烤盘"],["A  /  扳机","添火，扳机半按保温"],["左右键","选择商品，按 A 递出"],["开始键","暂停"]]
        tail="方向键切换，按 A 确认。摸麦粒时按 Y，让它带你散步。"
    if g.mode=="prep":
        if g.galley.mould.active:
            tail="左右键翻配方，按 F 换燕子印的位置。按 E 压一炉，Esc 收起花模。"
            if pad:tail="左右翻配方，按 X 换燕子印的位置。按 A 压一炉，B 收起花模。"
            elif touch:tail="左右滑动翻配方，把小海燕拖到点心上。往下拉压一炉，点左上角收起。"
        elif b.day>1:
            tail="空盘时按 Q 打开外婆的花模。按 V 捏面花。按 R 可以拆一只杏派，或合起两只甜卷。"
            if pad:tail="空盘按十字键上方打开花模。按下右摇杆捏面花。右肩键能拆杏派或合起两只甜卷。"
            elif touch:tail="空盘时点「外婆的花模」重做卖过的点心。拖一份面团到杏派上，就能分出两个卷。"
        else:
            tail="把面团拖到杏派上能分出两个卷，把两只卷拖到一起又能合回去。按空格试试手作。"
            if pad:tail="按下左摇杆开始手作，按右摇杆捏面花。右肩键能拆杏派，或合起两只甜卷。"
            elif touch:tail="把面团拖到杏派上能分出两个卷，把两只卷拖到一起又能合回去。点擀面杖试试手作。"
    for j in 2:
        var left=x if j==0 else z
        var items=one if j==0 else two
        field_label(left,y+73.,412.,"去镇上" if j==0 else "当店长")
        for i in 7:
            var top=y+150.+i*53.
            var item=items[i]
            word(item[0],left,top,21+large/2,GREEN,BOLD,LEFT,0,UNDER,162.)
            word(item[1],left+175.,top,21+large/2,INK,REG,LEFT,0,UNDER,267.)
    middle(tail,cx,cy+281.,20+large/2,MUD,REG,0,UNDER,947.)
func chapter_end():
    var y=cy-247.
    var plate=b.first_bake if not b.first_bake.is_empty() else b.tray
    var pie=plate.count(Book.PIE)
    var roll=plate.count(Book.ROLL)
    leaf(870.,599.)
    art("bell",cx,y+24.,30.,HONEY,GREEN)
    for sign_x in [1.,-1.]:
        ear(cx+42.*sign_x,y+38.,.94,LEAF,sign_x)
        star(cx+89.*sign_x,y,7.7,HONEY)
    middle("第一章   ·   等风铃响",cx,y+100.,25,GREEN,SONG)
    middle("妈妈回家了",cx,y+170.,54,RUST,PEN)
    var amount=3*pie+2*roll
    middle("杏派 %d 个    甜卷 %d 个      ·      卖出 %d 枚贝币"%[pie,roll,amount],cx,y+239.,23+large/2,INK,BOLD)
    var ans="这一炉刚好够修铃。刻着杏花的铜片又有了声音。"
    if b.trades>0: ans="还有 %d 枚陶贝，换来了风铃的最后一点铜料。"%b.trades
    middle(ans,cx,y+288.,21+large/2,MUD,REG)
    button("back","再去逛逛",cx-264.,y+383.,213.,68.,1,"sprout",23+large/2)
    button("homeward","牵手回家"+shortcut("F","Y"),cx-15.,y+383.,251.,68.,0,"heart",23+large/2)
    button("teagarden","和妈妈去喝茶",cx+249.,y+383.,242.,68.,1,"tea",23+large/2)
    middle("外婆送了你一张小折桌。天晚了，记得回阁楼睡觉。",cx,y+476.,20+large/2,GREEN,REG)
func confirm():
    var sleeping=g.modal=="sleep"
    leaf(818.,468.)
    var y=cy-146.
    heading("明早见" if sleeping else "从头开始",y)
    if sleeping:
        var next_day=Book.FAIRS[b.day%5]
        middle("明天是%s，店长。"%next_day[0],cx,y+92.,28+large/2,GREEN,SONG)
        middle("杏派每个 %d 枚，甜卷每个 %d 枚。"%[next_day[1],next_day[2]],cx,y+150.,24+large/2,INK)
        middle("院子、手记和手里的钱都会留着。",cx,y+209.,21+large/2,MUD,REG)
    else:
        middle("从小满出门那一刻重新开始吗？",cx,y+101.,25+large/2,INK,BOLD)
        middle("这会把现在的进度、摆件和日记换成新的。",cx,y+173.,22+large/2,RUST,REG)
    button("back","再等等" if sleeping else "保留进度",cx-155.,y+294.,246.,61.,1,"",23)
    button("start_day" if sleeping else "reset","睡到早上" if sleeping else "重新开始",cx+155.,y+294.,246.,61.,0 if sleeping else 5,"",23)


func print_in(photo,base):
    var k=minf(base.size.x/photo.get_width(),base.size.y/photo.get_height())
    var bounds=Vector2(photo.get_size())*k
    draw_texture_rect(photo,Rect2(base.get_center()-bounds*.5,bounds),false)

func choose_bedside_frame():
    var m=g.prints
    if not m.pending:return
    leaf(1238.,654.)
    var x=cx-576.
    var y=cy-272.
    word("留在阁楼的夏天",x,y+12.,41,PINE,PEN)
    # Make the date independent of the length of the photographer's caption.
    var subtitle="第 %d 天"%m.pending.day
    var day_width=measure(subtitle,22+large,SONG)
    word(subtitle,x+632.,y+13.,22+large,MUD,SONG,RIGHT,0,CLEAR,252.)
    flower(x+606.-minf(252.,day_width),y+14.,10.5,HONEY,IVORY)
    draw_set_transform(Vector2(x+317.,cy-4.),-.021,Vector2.ONE)
    box(-333.,-197.,666.,420.,IVORY,6,LINE,2,8)
    print_in(m.pending_texture,Rect2(-317.,-182.,634.,356.))
    for j in [-1.,1.]:
        box(j*264.-36.,-209.,72.,25.,Color("d9bc80b5"),2)
    middle(m.pending.place,0.,197.,27+large,MUD,PEN,0,CLEAR,592.)
    canvas_reset()
    var start=cx+132.
    var tip="挑一只床头相框" if touch else "选相框   ·   "+("方向键" if pad else "1   2   3")
    word(tip,start,y+11.,26+large,PINE,SONG)
    for i in 3:
        var current=m.selection==i
        var id="print@"+str(i)
        var hot=hover(id)
        var by=y+58.+i*128.
        var panel=Rect2(start-5.,by,448.,113.)
        box(panel.position.x,by,panel.size.x,panel.size.y,PINE if current else (PARCH if hot else IVORY),15,HONEY if hot else LINE,2,3)
        var mat=Rect2(start+11.,by+11.,161.,91.)
        box(mat.position.x,mat.position.y,161.,91.,Color("f1dfbc"),3)
        if m.copies[i]:
            print_in(m.copies[i],mat)
        else:
            star(start+91.,by+55.,16.,PARCH)
            dot(start+91.,by+55.,5.21,HONEY)
        word(m.formats[i],start+196.,by+33.,25+large,SUNNY if current else PINE,SONG)
        var detail=IVORY if current else MUD
        if m.records[i]:
            word(m.records[i].place,start+196.,by+64.,19+large,detail,BOLD,LEFT,0,CLEAR,237.)
            word("第 %d 天"%m.records[i].day,start+196.,by+91.,17+large/2,detail,REG,LEFT,0,CLEAR,237.)
        else:word("还空着",start+196.,by+76.,19+large,detail)
        if current:star(start+409.,by+31.,11.,SUNNY)
        register(id,panel)
    var stage="换掉这一张" if m.records[m.selection] else "挂起来"
    if not touch:stage+="    "+("A" if pad else "E")
    if g.book.introduced and not g.saving_disabled:
        var share="印成票"+("" if touch else "   Y" if pad else "   J")
        button("ticketcase",share,start+91.,cy+235.,188.,67.,1,"",22+large)
        button("attach",stage,start+322.,cy+235.,242.,67.,3,"",23+large)
    else:button("attach",stage,start+217.,cy+235.,419.,69.,3,"",26+large)
    var info=m.latest_error
    if not info:
        if g.trips.live>=0:info="试乘结束就会收起相框。"
        else:info="相框保存在这个浏览器里。" if OS.has_feature("web") else "相框保存在这台电脑里。"
        if g.book.introduced and not g.saving_disabled and not m.records[m.selection]:info+=" 印成票就能带走。"

    if m.records[m.selection] and not m.latest_error:info+="  更换会覆盖旧相片。"
    middle(info,x+314.,cy+268.,21+large,MUD if not m.latest_error else RUST)
