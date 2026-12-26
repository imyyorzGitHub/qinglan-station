extends "res://tests/curios.gd"
## Start from the last turn of the cyclist or load a stamp from two_mornings.
const Day=preload("res://systems/day_pass.gd")
var bike
var mail
var tour
var store=""
var dt=.042
var facing=INF
var offset=.0
var moment=0
var names=["start","fling","over","near","one","dive","two","spiral","three","together","reply","ring","release","home"]
var times=[.07,.516,1.099,1.91,2.58,3.318,3.76,4.377,4.887,5.317,5.932,6.111,6.591,8.131]

func run():
    flags=OS.get_cmdline_user_args()
    prefix="gallery/echo"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        elif opt.begins_with("fps="):dt=1./float(opt.substr(4))
        elif opt.begins_with("yaw="):facing=float(opt.substr(4))
        elif opt.begins_with("save="):store=opt.substr(5)
    headless=DisplayServer.get_name()=="headless"
    var data=Day.record("echo")
    if store:
        data=Game.Book.parse_text(FileAccess.get_file_as_string("res://../build/"+store))
    if not check_start(data):return
    if not is_inf(facing):data.wheels[2]=facing
    await enter(data)
    bike=g.milk
    mail=bike.chorus
    tour=g.chime.breeze
    step(2.136)
    await play()
    print("MURMUR ",flags," ",count," checks ",errors," failures, last ",tour.streak," hits ",mail.hits," gap ",mail.gap," focus ",offset)
    g.sound.stop_all()
    quit(1 if errors>0 else 0)

func check_start(data):
    if not data or not data.wheels:
        printerr("FAIL: missing riding data "+store)
        quit(1)
        return false
    return true
func play():
    if not check(mail.invited(bike),"home position"):return
    var gold=b.tender
    var count0=b.bags
    var saved=b.run_sheet.duplicate(true)
    await snap("before")
    h.press(KEY_SPACE)
    if not check(mail.active and mail.looking,"catch the wind"):return
    var t=.0
    var impact=0
    var previous=0
    var sound=0
    while t<8.681:
        g.advance(dt)
        t+=dt
        if "interrupt" in flags and t>1.43:
            h.press(KEY_E)
            step(4.32)
            check(not mail.active and not mail.looking and g.mode=="field" and g.lens.style=="follow","let go")
            check(b.tender==gold and b.run_sheet==saved and b.vanes==63,"disembark")
            return
        if "turn" in flags and previous==0 and t>.481:
            h.press(KEY_V)
            previous=1
        if "more" in flags and previous<4 and t>(previous+1)*1.212:
            h.press(KEY_SPACE)
            previous+=1
        if mail.strike>=0:
            print("Brush ",mail.strike," at ",t," blade ",tour.shaft," displacement ",mail.gap)
            impact+=1
        if tour.notes!=sound:
            sound=tour.notes
            print("Sound ",sound," at ",t)
        if mail.looking and t>2.42:
            var spot=pos(mail.remote)/g.get_viewport().get_visible_rect().size
            offset=maxf(offset,spot.distance_to(Vector2(.5,.5)))
        if moment<times.size() and t>=times[moment]:
            await snap(names[moment])
            moment+=1
    if "turn" in flags:check(bike.lane!=0,"manual view")
    check(not mail.looking and not mail.active and g.lens.style=="follow" and bike.ready(),"return to the bicycle")
    check(mail.hits==3 and impact==3 and mail.gap<.0001,"the three visits")
    check(offset<.087,"focus on clapper")
    check(tour.notes==3 and tour.answers==1,"three strikes, one response")
    check(b.tender==gold and b.bags==count0 and b.run_sheet==saved and b.vanes==63,"no new order")
