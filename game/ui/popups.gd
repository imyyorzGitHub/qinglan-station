extends Control
const U=preload("res://ui/paper.gd")
const Book=preload("res://lessons/book.gd")
const L=preload("res://core/linear.gd")
var app
var card:Panel
var close_button:Button
const Archive=preload("res://core/record.gd")
var incoming:Dictionary={}
var notice:Label
var picker:FileDialog
var poll:Timer
var pending:=""
var pending_name:=""

func create(host):
    app=host
    var backdrop=U.fill(self,-1600,-1350,4640,3570,Color("#0d2429a6"))
    backdrop.mouse_filter=Control.MOUSE_FILTER_STOP
    mouse_filter=Control.MOUSE_FILTER_STOP

func frame(w:int,h:int,title:String,id:String="mail"):
    if is_instance_valid(card):card.queue_free()
    card=U.panel(self,(1440-w)*.5,(810-h)*.5,w,h,U.PAPER,24,Color("#dab670"),3,13)
    card.mouse_filter=Control.MOUSE_FILTER_STOP
    U.panel(card,12,12,w-24,h-24,U.CLEAR,15,U.EDGE)
    U.icon(card,id,45,42,36,U.MOSS,2)
    U.text(card,title,97,27,w-194,64,30,U.INK,U.SERIF)
    close_button=U.circle(card,"close",w-91,34,50,app.close_popup,"soft","关闭  Esc")
    U.line(card,43,109,w-86)
    if not app.journal.prefs.reduced:U.animate(card,.17,12.)
    return card

func welcome():
    frame(938,543,"集市前的一封信")
    U.image(card,U.GUIDE,34,137,352,353)
    U.text(card,"给今天的调度员",417,133,474,57,28,U.DEEP,U.SERIF)
    U.note(card,"我是送信员小岚。明天海风集市就要开张，四个站点还在等投放方案。\n\n先去山坡邮局，替四位居民分配优惠券。想先复习哪一课，也可以从地图直接选。",417,206,464,201,20,U.BODY)
    U.button(card,"选关地图",415,429,178,61,app.map_screen,"soft",19,"map")
    U.button(card,"前往邮局",609,427,277,64,func():app.close_popup();app.screen.arrive(0),"primary",21,"arrow")

func settings():
    frame(794,684,"旅程设置","gear")
    var p:Dictionary=app.journal.prefs
    for i in 4:
        var key=["sound","music","reduced","lite"][i]
        var y=126+i*67
        U.text(card,["全局声音","背景音乐","减弱动态效果","轻量画面"][i],47,y,202,54,20,U.INK,U.BOLD)
        U.text(card,["海风、鸟鸣、配乐与交互声","做题时自动降低音量","减少镜头移动和页面动画","关闭阴影、草丛和抗锯齿"][i],249,y,342,54,16,U.SOFT)
        var b=U.button(card,"开启" if p[key] else "关闭",606,y+3,137,48,Callable(),"chosen" if p[key] else "soft",18,"",23)
        b.pressed.connect(func():
            p[key]=not p[key]
            b.text="开启" if p[key] else "关闭"
            U.btn_style(b,"chosen" if p[key] else "soft",23)
            app.apply_settings()
            app.journal.write()
            if key=="sound" and p.sound:app.sfx("bell")
            if app.mode=="title":
                var buttons=app.screen.find_children("*","Button",true,false)
                for node in buttons:
                    if node.tooltip_text=="声音":
                        var icon=node.get_child(0)
                        icon.glyph="speaker" if p.sound else "silent"
                        icon.queue_redraw()
        )
    U.line(card,47,403,698)
    U.text(card,"总音量",47,414,141,48,19,U.INK,U.BOLD)
    var value=U.text(card,"%d%%"%roundi(p.volume*100),618,414,124,48,18,U.MOSS,U.BOLD,U.RIGHT)
    var slider:=HSlider.new()
    slider.min_value=0
    U.style_slider(slider)
    slider.max_value=100
    slider.value=roundi(p.volume*100)
    U.place(card,slider,200,422,421,36)
    slider.value_changed.connect(func(v):
        p.volume=v/100.
        value.text="%d%%"%roundi(v)
        app.apply_settings()
        app.journal.write()
    )
    U.text(card,"WASD / 方向键走动      E 进站      M 地图      J 手记      P 取景      F 镜头复位",47,473,710,37,16,U.SOFT)
    U.text(card,"进度自动保存在当前设备。清除浏览器站点数据会移除网页版存档。" if app.journal.saved else "当前存储不可写。关闭本次游戏后进度可能无法保留。",47,513,703,41,16,U.SOFT if app.journal.saved else U.RED)
    U.line(card,47,566,698)
    U.button(card,"清除进度",45,591,147,53,confirm_reset,"ghost",17)
    U.button(card,"标题画面",204,591,173,53,app.home,"soft",18,"home")
    U.button(card,"全屏",389,591,150,53,toggle_fullscreen,"soft",18,"full")
    U.button(card,"完成",553,589,192,57,app.close_popup,"primary",19,"tick")

func toggle_fullscreen():
    var on=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if on else DisplayServer.WINDOW_MODE_FULLSCREEN)

func confirm_reset():
    frame(678,353,"清除这台设备上的进度？","reset")
    U.note(card,"所有邮戳、草稿、提示和重试记录都会清除。音量及画面选项会保留。此操作不会修改原课程文档。",48,139,584,107,20,U.BODY)
    U.button(card,"保留进度",44,249,223,61,settings,"primary",19)
    U.button(card,"确认清除",401,249,223,61,func():app.journal.reset();app.reflect();app.home(),"red",19)

func cat(i:int):
    app.journal.cats[str(i)]=true
    app.journal.write()
    frame(726,401,["橘子的便条","墨点的便条","糖豆的便条"][i],"leaf")
    U.text(card,["用完了，就值得再买吗？","要腾出两种资源，一定得撤两项吗？","上界和到手的钱差多少？"][i],47,131,625,51,23,U.DEEP,U.BOLD)
    U.note(card,[
        "一条约束刚好取等号，影子价格仍可能为零。另一种资源也许早已卡住了收益，放宽这一条未必能再多赚。",
        "先找能释放完整资源包的组合。有时撤掉一个同时耗用两种资源的动作，损失反而更小。若它被锁定，再比较其他可行替代。",
        "合法报价可以偏松。已知收益和上界之差，只说明改善额的上限。找到更高的可行收益，才能证明至少能改善多少。"
    ][i],49,196,629,114,19,U.BODY)
    U.text(card,"猫咪来信   %d / 3"%app.journal.cats.size(),46,310,250,49,18,U.MOSS,U.BOLD)
    U.button(card,"收下便条",456,305,222,55,app.close_popup,"primary",19,"tick")

func syllabus():
    frame(1160,730,"运筹学　十五课大纲","flag")
    U.text(card,"首卷  ·  点击课程，从对应委托开始复习",50,125,540,42,19,U.MOSS,U.BOLD)
    U.text(card,"后续规划  ·  尚未开放",655,125,457,42,19,U.SOFT,U.BOLD)
    U.fill(card,618,139,1,461,U.EDGE)
    for i in Book.SYLLABUS.size():
        var lesson=Book.SYLLABUS[i]
        if i<4:
            var row=U.button(card,"",49,181+107*i,531,94,func():app.study(lesson[3]),"paper",18,"",14)
            U.text(row,"%02d"%(i+1),14,0,54,91,25,U.MOSS,U.SERIF,U.MID)
            U.text(row,lesson[0],81,8,246,41,21,U.INK,U.BOLD)
            U.text(row,"复习",325,8,139,41,16,U.MOSS,U.BOLD,U.RIGHT)
            U.text(row,lesson[1],81,47,424,36,17,U.SOFT)
            U.icon(row,"go",484,23,23,U.MOSS)
        else:
            var y=176+(i-4)*39
            if i%2==0:U.panel(card,646,y,471,39,U.MIST,7)
            U.text(card,"%02d"%(i+1),650,y,50,39,16,U.MOSS,U.BOLD,U.MID)
            U.text(card,lesson[0],707,y,222,39,17,U.INK,U.BOLD)
            U.text(card,lesson[1],928,y,174,39,16,U.SOFT,U.FACE,U.RIGHT)
    U.line(card,46,622,1068)
    U.text(card,"首卷覆盖建模语言、线性规划、敏感性分析和对偶理论。第 3、4 课联合复习。",50,634,852,36,17,U.BODY)
    U.text(card,"游戏邮戳单独记录，正式进度停在 3.S3 导入。",50,670,861,33,16,U.SOFT)
    U.button(card,"回到地图",913,640,197,56,app.close_popup,"primary",19,"back")

func reference(m:int):
    var site:int=app.book[m].site
    var heads:=[
        ["把行动写成变量","把规则写成约束","可行和最优"],
        ["可行域与松弛量","如何找最高收益","求解异常"],
        ["边际价值与机会成本","对偶覆盖","可达到的上界"],
        ["最大化问题的检验数","间隙拆解与互补松弛","两类敏感性表"]
    ]
    var details:=[
        ["i 标识用户，j 标识券包。xᵢⱼ 取 0 或 1，表示是否展示。每份贡献 gᵢⱼ 和每份成本 cᵢⱼ 是给定参数。连续投放则可以按比例拆分。",
        "预算 Σ cᵢⱼxᵢⱼ ≤ B。按用户汇总限制一人一券，按券包汇总限制库存。资格 eᵢⱼ 为零时，xᵢⱼ ≤ eᵢⱼ 会阻止展示。注意最多、至少、恰好三种方向。",
        "满足全部硬条件才可执行。对最大化问题，找到可行方案先给出下界，再证明没有方案能超过它，才说明达到最优。"],
        ["把每一条约束拆成允许的一侧，所有允许区域重叠的部分就是可行域。对于 ≤ 约束，余量 = 上限 − 使用量，余量为零时约束取紧。",
        "移动等收益直线，直到它最后接触可行域。有界非空多边形上，线性目标至少在一个角点最优。若最后贴住一条边，则这条边都最优。",
        "约束互相冲突会导致不可行。只有沿可行方向能无限改善目标时，才报告目标无界。可行域延伸到无穷远时，收益仍可能有上限。"],
        ["腾出完整资源包需要牺牲的最低收益就是该替代选择的机会成本。其他条件不变且在有效范围内，影子价格给出资源上限的边际价值。",
        "最大化 cᵀx，Ax ≤ b，x ≥ 0，对应最小化 bᵀy，Aᵀy ≥ c，y ≥ 0。每行资源对应一个价格，每列动作要求资源估值至少覆盖它的收益。",
        "对任意原、对偶可行配对，z ≤ W。找到可行数量与合法价格，使 z = W，就同时证明两边最优。有限最优的 LP 满足强对偶。"],
        ["RC = 单份收益 − 按价估算的资源消耗。特定动作检验数的正负取决于当前价格，任意组合的收益变化不能直接称为某个动作的 RC。",
        "W − z = p × 补贴余量 + q × 曝光余量 + Σ (−RCⱼ) xⱼ。数量和价格各自可行时，各项非负。达界要求正价格的资源用满，负 RC 的动作投入为 0。",
        "目标系数表的范围保留原份数最优。资源表的范围内可沿用原影子价格估算最优值变化。通常每行假设其他数据固定，多项同变要另行核对。"]
    ]
    frame(882,702,Book.FIELDS[site]+"　随身手记","book")
    for i in 3:
        var y=128+148*i
        U.text(card,"%02d    %s"%[i+1,heads[site][i]],53,y,766,37,21,U.MOSS,U.BOLD)
        U.note(card,details[site][i],53,y+44,773,100,18,U.BODY)
    U.line(card,49,580,781)
    U.text(card,"模型与金额均为教学假设。",52,611,391,44,17,U.SOFT)
    U.button(card,"回到委托",598,605,234,58,app.close_popup,"primary",20,"back")

func letter():
    frame(897,684,"下一封信　3.S3 资源约束表","mail")
    U.panel(card,48,135,136,37,Color("#f1d9aa"),17)
    U.text(card,"待答 · 续学",48,135,136,36,16,U.RUST,U.BOLD,U.MID)
    U.text(card,"只改上限，保持每份收益和单位消耗不变。",204,126,641,55,20,U.INK,U.BOLD)
    var mx=[0,156,322,482,642,793]
    var table=[["动作","A","B","D","N"],["补贴 / 曝光","1 / 1","1 / 0","0 / 1","2 / 1"],["单份收益","5","2.1","3.4","7.5"]]
    for j in 3:
        var y=191+j*40
        U.panel(card,51,y,794,40,Color("#e1ead7") if j==0 else U.CREAM,5)
        for i in 5:U.text(card,table[j][i],51+mx[i],y,mx[i+1]-mx[i],40,18,U.MOSS if j==0 else U.INK,U.BOLD if j==0 else U.FACE,U.MID)
    U.note(card,"非负连续，无额外动作上限。基准资源 (8,7)，最优分配 (0,8,7,0)，收益 40.6，价格 (2.1,3.4)。补贴和曝光允许减少 8 和 7，允许增加量均为 ∞。",51,333,792,101,19,U.BODY)
    U.text(card,"补贴从 8 降至 6，曝光从 7 增至 9。",51,432,792,46,23,U.DEEP,U.BOLD)
    U.note(card,"下次先用原影子价格预测收益变化，再构造新可行分配，核对是否达到新上界。这里保留题面，未判定通过。",51,484,792,81,18,U.BODY)
    U.line(card,51,561,794)
    U.text(card,"归档位置　3.S3 导入，后续内容待开发",51,582,499,54,17,U.SOFT)
    U.button(card,"留到下次",613,584,231,58,app.close_popup,"primary",20,"mail")

func ending():
    app.journal.milestone_seen=true
    app.journal.write()
    frame(880,662,"晴岚小站　旅程回执","sun")
    for i in 4:
        U.stamp(card,i,62+i*195,135,164,153)
        U.text(card,Book.STOPS[i],52+i*195,293,181,36,19,U.MOSS,U.BOLD,U.MID)
    U.text(card,"%d 枚邮戳已集齐"%app.book.size(),51,355,780,66,35,U.INK,U.SERIF,U.MID)
    U.text(card,"你重走了从券包建模到资源约束表的旅程。正式课程仍停在 3.S3 导入，独立建模、求解验证和工作迁移保留给后续验收。",78,433,720,90,20,U.BODY,U.FACE,U.MID,true)
    U.line(card,51,540,778)
    U.button(card,"学习手记",51,565,216,55,app.log_screen,"soft",19,"book")
    U.button(card,"回到小镇",309,565,216,55,func():app.travel(),"soft",19,"pin")
    U.button(card,"拆开待答信",566,562,263,60,app.next_letter,"primary",19,"mail")

func review(m:int,selected:int=-1):
    var mission:Dictionary=app.book[m]
    var passed=[]
    for i in mission.steps.size():
        if app.journal.solved.has(app.journal.key(m,i)):passed.append(i)
    if passed.is_empty():
        app.close_popup()
        return
    var s:int=selected if selected in passed else passed[0]
    var step:Dictionary=mission.steps[s]
    var key=app.journal.key(m,s)
    var recorded=Archive.outcome(step,app.journal.solved[key])
    var answer=recorded.strip_edges().trim_prefix("- ").replace("\n- ","\n")
    frame(1098,732,"复盘　%02d　%s"%[m+1,mission.name],"book")
    for i in mission.steps.size():
        var b=U.button(card,"第 %d 步"%(i+1),51+137*i,131,122,48,func():review(m,i),"primary" if i==s else "soft",18)
        b.disabled=i not in passed
    var n:int=app.journal.errors.get(key,0)
    U.text(card,("看过提示" if app.journal.hints.get(key,false) else "未看提示")+"     ·     累计重试 %d 次"%n,530,126,513,54,17,U.SOFT,U.BOLD,U.RIGHT)
    U.text(card,step.q,51,186,991,77,22,U.INK,U.BOLD,U.LEFT,true)
    U.panel(card,51,274,995,164,U.MIST,14)
    U.text(card,"我的方案",71,276,111,157,19,U.MOSS,U.BOLD,U.MID)
    U.fill(card,196,293,1,126,Color("#acc9af"))
    U.text(card,answer,219,278,805,154,18,U.INK,U.FACE,U.LEFT,true)
    U.text(card,"核对依据",71,448,111,108,19,U.MOSS,U.BOLD,U.MID)
    U.text(card,step.why,219,445,806,114,18,U.BODY,U.FACE,U.LEFT,true)
    U.line(card,51,563,995)
    U.text(card,"试着口述",71,568,111,65,19,U.RUST,U.BOLD,U.MID)
    U.text(card,Book.RETELL[m],219,568,816,65,18,U.RUST,U.BOLD,U.LEFT,true)
    U.button(card,"回到手记",51,647,208,51,app.close_popup,"soft",18,"back")
    U.text(card,"仅展示已核对通过的步骤。重做会保留邮戳。",290,649,515,50,16,U.SOFT,U.FACE,U.MID)
    U.button(card,"重做这一步",814,644,231,57,func():app.study(m,s),"primary",18,"reset")

func archives():
    incoming={}
    frame(882,635,"随身存档","save")
    U.text(card,"本地复习    %d / %d 枚邮戳"%[app.journal.total(),app.book.size()],54,121,702,48,21,U.DEEP,U.BOLD)
    var note="存档会自动保存在这台设备上。换设备或更新游戏前，建议下载一份备份。"
    if not app.journal.saved or (OS.has_feature("web") and not OS.is_userfs_persistent()):
        note="当前环境可能无法保留记录，离开前请导出备份。"
    U.note(card,note,54,178,773,75,18,U.BODY)
    for i in 3:
        var y=242+i*82
        U.button(card,["备份进度","恢复进度","导出复盘"][i],53,y,226,58,[send_game,open_picker,send_report][i],"primary" if i==0 else "soft",19,["save","reset","book"][i])
        U.text(card,["下载 JSON，含邮戳、草稿、已通过的方案与重试次数。","从本机读取游戏备份。确认后才替换进度，保留本机设置。","生成 Markdown 手记，只列出你已经通过的步骤和核对依据。"][i],304,y-5,518,65,17,U.BODY,U.FACE,U.LEFT,true)
    U.line(card,50,493,778)
    notice=U.text(card,"备份只在本地处理，不写入课程文档。",53,512,539,77,17,U.SOFT,U.FACE,U.LEFT,true)
    U.button(card,"回到手记",609,528,219,57,app.close_popup,"primary",19,"back")

func send_game():
    var data=app.journal.snapshot()
    var text=JSON.stringify(data,"  ")
    if Archive.parse(text,app.book,true).is_empty():
        notice.text="未能核对备份，请返回手记后再试。"
        return
    save_file(text,"json","application/json")
func send_report():
    save_file(Archive.digest(app.journal,app.book),"md","text/markdown")

func save_file(text:String,suffix:String,mime:String):
    pending_name=("Qinglan-progress-" if suffix=="json" else "Qinglan-notes-")+Time.get_date_string_from_system()+"."+suffix
    pending=text
    if OS.has_feature("web"):
        JavaScriptBridge.download_buffer(text.to_utf8_buffer(),pending_name,mime)
        notice.text="已请求下载 "+pending_name+"。请在浏览器的下载记录中查看。"
    else:
        native_picker(false,suffix)

func native_picker(reading:bool,suffix:String):
    if is_instance_valid(picker):picker.queue_free()
    picker=FileDialog.new()
    picker.title="选择游戏备份" if reading else "保存到本机"
    picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE if reading else FileDialog.FILE_MODE_SAVE_FILE
    picker.access=FileDialog.ACCESS_FILESYSTEM
    picker.use_native_dialog=DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE)
    picker.filters=PackedStringArray(["*.json ; Qinglan JSON" if suffix=="json" else "*.md ; Markdown"])
    picker.current_dir=OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
    if not reading:picker.current_file=pending_name
    picker.file_selected.connect(receive_file if reading else write_file)
    picker.exclusive=true
    add_child(picker)
    picker.popup_centered_clamped(Vector2i(850,570),.89)

func receive_file(path:String):
    validate_backup(Archive.load_text(path))
func write_file(path:String):
    if path.get_extension()=="":
        path+="."+pending_name.get_extension()
    if path.get_extension().to_lower()!=pending_name.get_extension():
        notice.text="请选择 ."+pending_name.get_extension()+" 文件名。"
        return
    var f=FileAccess.open(path,FileAccess.WRITE)
    if f==null:
        notice.text="未能写入文件。请选择有写入权限的目录。"
        return
    f.store_string(pending)
    f.flush()
    var ok=f.get_error()==OK
    f.close()
    notice.text="已保存 "+path.get_file()+"。" if ok else "保存未完成，请检查可用空间。"

func open_picker():
    if not OS.has_feature("web"):
        native_picker(true,"json")
        return
    if not poll:
        poll=Timer.new()
        poll.wait_time=.23
        poll.timeout.connect(check_web)
        add_child(poll)
    JavaScriptBridge.eval("window.qinglanPickSave()",true)
    notice.text="选择晴岚小站的 JSON 备份，文件不会上传。"
    poll.start()

func check_web():
    var msg=JavaScriptBridge.eval("window.qinglanSaveInbox",true)
    if not msg is String or msg=="":return
    JavaScriptBridge.eval("window.qinglanSaveInbox=''",true)
    poll.stop()
    if msg=="cancel":
        notice.text="已取消，保留原进度。"
        return
    validate_backup(msg.substr(4) if msg.begins_with("data") else "")

func validate_backup(raw:String):
    incoming=Archive.parse(raw,app.book,true)
    if incoming.is_empty():
        notice.text="备份无效或版本不兼容。原有进度保持不变。"
        return
    frame(738,407,"恢复这份进度？","reset")
    U.note(card,"备份有 %d 枚邮戳、%d 份草稿，当前有 %d 枚邮戳。确认后将替换本地复习记录。建议先备份现有进度。" % [incoming.done.size(),incoming.draft.size(),app.journal.total()],52,141,629,139,20,U.BODY)
    U.line(card,52,280,632)
    U.button(card,"保留原进度",51,305,241,61,archives,"primary",19)
    U.button(card,"确认恢复",445,305,241,61,restore_backup,"red",19)

func restore_backup():
    if incoming.is_empty():return
    app.journal.apply(incoming,false)
    app.journal.write()
    app.reflect()
    app.home()
    app.toast("已恢复备份，可从标题画面继续。" if app.journal.saved else "仅本次会话已恢复，请检查存储权限。")
