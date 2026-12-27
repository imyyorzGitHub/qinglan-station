extends "res://tests/first_day.gd"
## Two breakfasts. All input starts at the eighteenth stop.
const Day=preload("res://systems/day_pass.gd")
const Sheet=preload("res://systems/round_sheet.gd")
const Pass=preload("res://systems/vouchers.gd")
const Reader=preload("res://systems/ticket_png.gd")
const FULL=[0,1,1,0,2,1]
const AIR=[0,1,0,0,2,2]
const FAMILY=[1,0,2,1,2,0]
var empty=false
var path
var live=false
var view=0
var orders=[]
var arrivals=[]
var extra=0
func start():
    args=OS.get_cmdline_user_args()
    path=ProjectSettings.globalize_path("res://../build/"+("one-extra" if "window" in args else "all-four"))
    for k in args:
        if k.begins_with("out="):path=k.substr(4)
    if DisplayServer.get_name()!="headless":
        if not DirAccess.dir_exists_absolute(path):DirAccess.make_dir_recursive_absolute(path)
    empty="window" in args
    extra=1 if empty else 0
    live=DisplayServer.get_name()!="headless"
    dt=1./13.
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    if live:root.size=Vector2i(1920,1080)
    else:root.size=Vector2i(1440,810)
    book=g.book
    controls=g.hands
    g.passage.drop_root=path
    q=g.quest
    if not require(g.mode=="title" and g.saved.is_empty() and not FileAccess.file_exists(g.slot),"fresh launch"):return
    spend(1.181)
    for k in [KEY_T,KEY_V,KEY_9,KEY_E]:
        press(k,.981)
    spend(2.982)
    if not require(g.trips.live==17 and book.tender==24 and book.vanes==63 and book.day==4 and book.bags==49 and g.mode=="cycle","same beginning"):return
    print("BEGIN ",args," ",g.mode," ",book.bags," ",book.tender)
    press(KEY_E,4.714)
    if not require(g.mode=="field","back on foot"):return
    if not await supper(4):return
    if not await morning(4):return
    if not require(book.tender==42 and book.bags==72+extra,"day five finances"):return
    if not await tour(5):return
    if not await supper(5):return
    if not await morning(5):return
    if not require(book.tender==63+extra and book.bags==99+extra,"new week's finances"):return
    if not await tour(6):return
    if empty and not await conductor():return
    if not require(book.vanes==63 and book.earnings==57 and book.tender==63+extra and checkpoints>18,"one payout"):return
    if not require(not FileAccess.file_exists(g.slot),"main unchanged"):return
    print("PASS ",args," • orders ",orders," addresses ",arrivals," • balance ",book.tender," bags ",book.bags," yield ",book.earnings," saves ",checkpoints)
    g.sound.stop_all()
    await process_frame
    quit(0)

func press(k,s=.492):
    controls.press(k)
    spend(s)

func look(tag):
    if not live:return
    if "few" in args and not tag in args:return
    for count in 2:await process_frame
    await RenderingServer.frame_post_draw
    var image=root.get_texture().get_image()
    if not require(image.get_size()==Vector2i(1920,1080),"dimensions "+str(image.get_size())):return
    if not require(image.save_png(path.path_join(tag+".png"))==OK,"print "+tag):return
    print("SHOT ",tag)
func voucher(tag,side):
    check_save(tag)
    var riding=tag!="market"
    var keep="cycle" if riding else "field"
    if not require(g.mode==keep and g.modal=="","ready for ticket"):return false
    press(KEY_F2,.82)
    if not require(g.modal=="pause","pause before printing"):return false
    press(KEY_J,.988)
    var p=g.passage
    if not require(p.active and g.modal==p.PANEL and p.printable() and p.before.wheels[3]==riding,"ink"):return false
    if side!=p.index:
        press(KEY_RIGHT if posmod(side-p.index,3)==1 else KEY_LEFT,1.281)
    if not require(p.index==side,"view"):return false
    if live:
        press(KEY_C,.517)
        for i in 4:
            await process_frame
            await RenderingServer.frame_post_draw
            if p.photo.showing and p.printer.drawn:break
        spend(.743)
        await look(tag+"Desk")
        if not require(p.photo.showing and not p.error and p.printer.drawn,"printed from life"):return false
        press(KEY_P,.391)
        var extra_data={}
        var stamp=Reader.read_local(p.file,extra_data)
        if not require(not p.error and not stamp.is_empty() and Day.match_visit(stamp)==-1 and stamp.tender==book.tender and stamp.bags==book.bags and stamp.run_sheet==book.run_sheet and stamp.wheels[3]==riding,"recoverable journey"):return false
        if not require(extra_data.get("photo",false) and extra_data.get("view",-1)==side and stamp==Game.Book.parse_text(JSON.stringify(p.before)),"personal cover"):return false
        print("PRINT ",tag," ",p.file)
        if not require(DirAccess.rename_absolute(p.file,path.path_join(tag+".png"))==OK,"safe filename"):return false
    press(KEY_ESCAPE,.6)
    if not require(g.modal=="pause","back"):return false
    press(KEY_ESCAPE,.832)
    return require(g.mode==keep and g.modal=="" and not p.photo.slide,"back on the road")

func supper(day):
    press(KEY_M,.821)
    controls.press(KEY_R)
    for tick in ceili(49./dt):
        g.advance(dt)
        if g.mode=="depot":break
    spend(2.31)
    if not require(g.mode=="depot" and g.tram.here==1,"reached station"):return false
    press(KEY_F,2.52)
    var t=g.supper
    if not require(t.phase=="platform" and t.picks==[0,0,0,0,0,0],"party starts"):return false
    var c=t.coach
    if day==4:
        if not require(not c.Seats.solved(t) and c.available(t),"found the toy"):return false
        press(KEY_G,2.641)
        if not require(c.active and not c.solved,"counter"):return false
        await look("underGlass")
        for pair in [[KEY_2,KEY_1],[KEY_4,KEY_2],[KEY_4,KEY_3]]:
            press(pair[0],.621)
            press(pair[1],1.031)
        if not require(c.solved and c.Seats.solved(t) and c.flips==3,"four wishes"):return false
        spend(4.49)
        await look("arms")
        spend(8.394)
        press(KEY_E,1.631)
        await look("promise")
        if not require(not c.active and t.phase=="platform","offer slips"):return false
    if not require(c.fare.possible(t) and c.fare.target==book.bags,"count so far"):return false
    var keys=[KEY_2,KEY_3,KEY_5,KEY_6] if day==4 else [KEY_1,KEY_3,KEY_3,KEY_4,KEY_5]
    for key in keys:press(key)
    if day==4 and empty:
        for key in [KEY_DOWN,KEY_LEFT,KEY_LEFT,KEY_LEFT,KEY_UP]:press(key)
    spend(1.624)
    var target=(AIR if empty else FULL) if day==4 else FAMILY
    var total=23+extra if day==4 else 27
    if not require(t.picks==target and t.summary.ok and t.summary.bags==total,"order "+str(t.picks)):return false
    if not require(c.fare.target==book.bags+total and c.fare.target==c.fare.packed(t) and book.bags+total==((72 if day==4 else 99)+extra),"breakfast counter"):return false
    if day==5 and not require(c.Seats.invited(t),"family"):return false
    print("PLAN ",day," ",target," bags ",t.summary.bags," guests ",t.summary.seats," dough ",t.summary.used)
    await look("plan"+str(day))
    if failed:return false
    press(KEY_E,7.81)
    if not require(t.phase=="ride" and t.row==Pass.layout(target),"aboard"):return false
    var reserved=t.row.duplicate()
    for j in 4:
        if reserved[j]<0:continue
        controls.press(KEY_1+j)
        for n in ceili(14./dt):
            g.advance(dt)
            if t.given&(1<<reserved[j]) and not t.service.guest:break
        if not require(t.given&(1<<reserved[j]),"served "+str(j)):return false
        spend(1.183)
    for n in ceili(28./dt):
        if t.phase=="portrait":break
        g.advance(dt)
    var credit=6+extra if day==5 else 6
    if not require(t.phase=="portrait" and Pass.ordered(book)==total and Pass.credit(book)==credit and Pass.today(book),"signed receipts"):return false
    spend(3.106)
    print("DINNER ",day," riders ",reserved," order ",total," from ",book.bags," coins ",book.tender," + ",credit)
    orders.append(total)
    await look("portrait"+str(day))
    check_save("portrait")
    if failed:return false
    if day==5:
        spend(8.683)
        if not require(t.farewell>=4 and t.wishes==c.Seats.REUNION,"all five"):return false
        await look("picture")
        spend(2.228)
        if not require(t.picture.active and t.picture.placed and t.picture.KEEP in book.tutorial,"one more face"):return false
        await look("raised")
        press(KEY_G,1.137)
        if not require(t.picture.close and g.prints.where()=="把海往旁边挪一点","look closer"):return false
        await look("page")
        press(KEY_5,1.224)
        if not require(t.picture.over==4 and t.speaker==6,"Xiaoman in paint"):return false
        await look("face")
        press(KEY_R,1.063)
        press(KEY_H,.873)
        await look("art")
        press(KEY_H,.219)
        press(KEY_ESCAPE,.937)
        if not require(t.picture.active and not t.picture.close,"five again"):return false
    elif not require(not t.picture.active and t.picture.KEEP not in book.tutorial,"only on a summer day"):return false
    press(KEY_B,1.372)
    if not require(g.modal=="breakfast" and t.note.base==target,"the real receipt"):return false
    await look("receipt"+str(day))
    if failed:return false
    press(KEY_ESCAPE,1.171)
    press(KEY_E,15.994)
    if not require(g.mode=="field" and book.phase==book.WAIT and book.breakfast==[day,target],"dinner finished"):return false
    if day==4 and empty:
        if not await voucher("market",0):return false
    return true

func morning(day):
    var gold=book.tender
    var today=book.bags
    var credit=Pass.credit(book)
    var paying=Pass.ordered(book)
    day_limit=day+1
    recipe=1 if day==4 else 2
    var value=12 if day==4 else 15
    for n in 42:
        if failed:return false
        if book.day==day+1:break
        await run_leg()
        if failed:return false
        if g.modal=="finish":
            g.back()
            spend(.641)
        if g.modal=="sleep":
            if not require(book.home and book.phase==book.CLOSED and book.tender-gold==value,"bedtime"):return false
            press(KEY_ENTER,6.571)
    print("DAWN ",book.day," coins ",book.tender," total ",book.bags," bakery ",book.earnings," addresses ",book.run_sheet)
    return require(book.day==day+1 and book.bags==today+paying and book.tender==gold+value+credit and Sheet.subtotal(book)==credit and Sheet.open(book),"overnight settlement")
func tour(day):
    var bike=g.milk
    var gold=book.tender
    press(KEY_Y,5.79)
    var picks=book.run_sheet[0].duplicate()
    var quota=Sheet.remaining(book)
    if not require(bike.ready() and quota==(4-extra if day==5 else 4),"round at the door"):return false
    var cat=bike.parcels.cat
    if not require(cat.target==(4 if day==6 and empty else -1),"right bag"):return false
    var leg=[]
    var angle=(3 if empty else 1) if day==5 else (2 if empty else 0)
    for j in angle:press(KEY_V,.264)
    spend(2.913)
    await look("bike"+str(day))
    if not await voucher("depart"+str(day), (0 if empty else 1) if day==5 else 2):return false
    for i in quota:
        var j=bike.focus
        if not require(j>=0 and j<6 and picks[j]>0 and j not in leg,"assigned street"):return false
        controls.press(KEY_T)
        for tick in ceili(38./dt):
            if not bike.road.waiting:break
            g.advance(dt)
        spend(.537)
        if not require(bike.reachable()==j,"home "+str(j)):return false
        if day==5 and j in [2,5]:await look("house"+str(j))
        press(KEY_SPACE,.714)
        spend(4.973)
        if not require(book.run_sheet[1]&(1<<j),"answered "+str(j)):return false
        if j==cat.target:
            if not require(cat.present(bike) and cat.KEEPSAKE not in book.tutorial,"the parcel opens here"):return false
            press(KEY_SPACE,1.187)
            if not require(cat.watching and cat.KEEPSAKE in book.tutorial,"little face"):return false
            await look("smallest")
            press(KEY_SPACE,.31)
            await look("press")
            press(KEY_ESCAPE,1.072)
        leg.append(j)
    if not require(not Sheet.open(book) and bike.focus==6 and book.tender==gold,"no extra money"):return false
    print("ROUND ",day," ",leg," coins ",gold," all delivered")
    arrivals.append(leg)
    controls.press(KEY_T)
    for tick in ceili(38./dt):
        if not bike.road.waiting:break
        g.advance(dt)
    spend(.75)
    if not require(bike.road.distance(6)<3.66,"home again"):return false
    press(KEY_E,3.687)
    return require(g.mode=="field" and not book.wheels[3],"parked by the bakery")

func conductor():
    press(KEY_M,.784)
    controls.press(KEY_R)
    for i in ceili(49./dt):
        if g.mode=="depot":break
        g.advance(dt)
    spend(2.419)
    if not require(g.mode=="depot" and g.tram.here==1,"visit again"):return false
    press(KEY_F,1.817)
    press(KEY_G,1.27)
    var c=g.supper.coach
    if not require(c.active and c.solved and c.fare.cat and c.fare.cat.watching and c.fare.cat.showing==1.,"steam cat"):return false
    await look("driver")
    press(KEY_6,.437)
    if not require(c.fare.visits==1 and c.fare.cat.action==0,"wave"):return false
    await look("sixth")
    press(KEY_J,1.421)
    var page=g.supper.picture
    if not require(page.shelf and page.close and page.active,"found the picture"):return false
    await look("easel")
    press(KEY_H,.761)
    await look("exhibition")
    press(KEY_H,.274)
    press(KEY_ESCAPE,.741)
    if not require(not page.active and c.fare.visits==1 and c.active,"train still running"):return false
    press(KEY_ESCAPE,1.441)
    press(KEY_ESCAPE,1.223)
    return require(g.mode=="field" and book.tender==64 and book.bags==100 and not Pass.today(book),"back from the station")
