extends "res://tests/supper.gd"
## Physical sliders, release, commission, price changes and save/restore.
const Bottle=preload("res://systems/bottler.gd")
var s
var st
var paper
var initially=0
var done=0
func snap(id):
    if real_taps and not "all" in flags and not id in flags:
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
    else:
        await super.snap(id)
func route_in():
    s=g.fizz
    st=s.art
    if not check(g.mode=="field" and s.available() and loaded(),"accepted port"):return false
    if "road" in flags:h.press(KEY_Z)
    else:
        h.press(KEY_M)
        advance(.386)
        await snap("map")
        if use_pad:controller(JOY_BUTTON_RIGHT_SHOULDER)
        elif real_taps:button("place@fountain")
        else:h.invoke("place@fountain")
    var seen=false
    for i in 222:
        if g.mode!="field":break
        g.advance(.071)
        var d=g.hero.body.position.distance_to(g.town.landmarks.fountain)
        if not seen and d<4.262:
            seen=true
            await snap("street")
    print("Kiosk ",g.mode," ",g.hero.body.position," target ",g.town.landmarks.fountain," (",s.phase,")")
    return check(g.mode=="fountain" and s.attached(),"walked")
func act():
    if use_pad:controller(JOY_BUTTON_A)
    elif real_taps:button("spritz@okay")
    else:h.press(KEY_E)
func recipe(k):
    return Bottle.solve(k).recipe
func adjust(k,v,cancel=false):
    var dir=1 if v>s.q[k] else -1
    if use_touch:
        var base=st.on_screen(Vector3(st.x_of(k),st.GAUGE+st.STEP*s.q[k],.181))
        var end=st.on_screen(Vector3(st.x_of(k),st.GAUGE+st.STEP*v,.181))
        if headless:s.down(pointer,base,false)
        else:h.down(pointer,base,false,true)
        if not check(s.drag==pointer and s.focus==k,"copper slider"):return
        var pos=base
        for i in 6:
            var p=base.lerp(end,(i+1)/6.)
            if headless:s.dragged(pointer,p)
            else:h.drag(pointer,p,p-pos)
            pos=p
            advance(.057)
            if i==3 and done==0:await snap("lift"+str(k))
        if headless:s.up(pointer,end,cancel)
        else:h.up(pointer,end,cancel)
    else:
        if use_pad:
            for i in 4:
                if s.focus==k:break
                controller(JOY_BUTTON_DPAD_RIGHT)
        for n in 10:
            if s.q[k]==v:break
            if use_pad:controller(JOY_BUTTON_DPAD_UP if dir>0 else JOY_BUTTON_DPAD_DOWN)
            else:h.press(KEY_1+k,dir<0)
            advance(.046)
    advance(.211)
    if not cancel:check(s.q[k]==v,"adjusted "+str(k)+" to "+str(v)+" was "+str(s.q[k]))
func load10(row):
    for k in 4:
        if s.q[k]>row[k]:await adjust(k,row[k])
    for k in 4:
        if s.q[k]<row[k]:await adjust(k,row[k])
    advance(.634)
    return check(s.q==row,"litres")
func tapper():
    if use_touch and "swipe" in flags:
        var pos=g.ui.get_viewport().get_visible_rect().size*Vector2(.64,.421)
        var delta=Vector2(.0,g.ui.get_viewport().get_visible_rect().size.y*.061)
        if headless:s.down(pointer,pos,false)
        else:h.down(pointer,pos,false,true)
        if not check(s.drag==pointer,"pressure handle"):return
        for i in 4:
            pos+=delta
            if headless:s.dragged(pointer,pos)
            else:h.drag(pointer,pos,delta)
            advance(.112)
            if i==1:await snap("push")
        if headless:s.up(pointer,pos)
        else:h.up(pointer,pos)
    else:
        act()
        advance(.46)
        await snap("push")
func pour(k):
    var index=str(k)
    advance(.88)
    if s.phase=="hello":
        await snap("guest"+index)
        act()
        advance(.744)
    if not check(s.phase=="dial" and s.route==k,"slides"):return false
    await snap("setup"+index)
    if "try" in flags:
        h.press(KEY_B)
        advance(.371)
        await snap("blank"+index)
        h.press(KEY_F)
        h.press(KEY_RIGHT)
        await snap("cover"+index)
        h.press(KEY_RIGHT)
        h.press(KEY_3)
        var old_sales=Bottle.sales(b.cellar)
        for i in 9:h.press(KEY_EQUAL)
        advance(.187)
        check(s.what.moves==9,"simulation")
        await snap("plus"+index)
        h.press(KEY_6)
        h.press(KEY_MINUS)
        h.press(KEY_MINUS)
        advance(.281)
        check(s.what.moves==-2 and Bottle.sales(b.cellar)==old_sales,"not for sale")
        await snap("less"+index)
        h.press(KEY_C)
        if check(s.what.moves==0,"reset projection"):
            h.press(KEY_R)
            advance(.273)
        check(s.q==recipe(k) and s.phase=="dial","set without charging")
        if s.past:h.press(KEY_Z)
        advance(.187)
        await snap("desk"+index)
    if k>0 and k>=b.cellar.size():check(s.q==b.cellar[k-1],"carry prices over")
    if done==0:
        if k<3:
            if use_touch:
                var old=s.q.duplicate()
                await adjust(0,10,true)
                check(s.q==old,"cancel")
            h.press(KEY_R)
            await adjust(0,20)
            h.press(KEY_EQUAL)
            check(s.q[0]==21,"a decilitre")
            if k>0:
                h.press(KEY_BRACKETLEFT)
                advance(.47)
                check(s.route==k-1 and s.q==b.cellar[k-1],"inspect previous")
                h.press(KEY_BRACKETRIGHT)
                advance(.47)
                check(s.route==k and s.q[0]==21 and s.past.size()>0,"return to unsealed recipe")
            h.press(KEY_Z)
            check(s.q[0]==20,"undo")
            h.press(KEY_ESCAPE)
            advance(.181)
            await snap("back")
            check(s.phase=="back","confirmation")
            h.press(KEY_ESCAPE)
            advance(.714)
    var blend=recipe(k)
    if "improve" in flags and done==0:blend=[10,20,0,0]
    if not await load10(blend):return false
    await snap("full"+index)
    act()
    advance(1.071)
    if not check(s.phase=="charge","prime"):return false
    await snap("prime"+index)
    if "mind" in flags:
        var credit=b.tender
        h.press(KEY_ESCAPE)
        advance(.613)
        check(s.phase=="dial" and b.tender==credit,"change mind")
        await snap("mind")
        act()
        advance(.693)
        await snap("prime2b")
    await tapper()
    var together=false
    var lifted=false
    var looking=false
    var tasted=false
    var late=false
    var poured=false
    var raising=false
    for j in 260:
        if s.phase=="served":break
        g.advance(.048)
        if s.phase=="charge" and s.pressure>.64 and not raising:
            raising=true
            await snap("pour"+index)
        if s.phase=="release" and s.age>.068 and not poured:
            poured=true
            await snap("pop"+index)
        if s.phase=="release" and s.age>.55 and not late:
            late=true
            await snap("uncork"+index)
        if s.phase=="taste" and s.age>.445 and not together:
            await snap("offer"+index)
            together=true
        if s.phase=="taste" and s.age>1.129 and not looking:
            await snap("trade"+index)
            looking=true
        if s.phase=="taste" and s.age>2.304 and not lifted:
            await snap("gift"+index)
            lifted=true
        if s.phase=="taste" and s.age>3.141 and not tasted:
            await snap("taste"+index)
            tasted=true
    if not check(s.phase=="served" and b.cellar[k]==blend and loaded(),"order "+index):return false
    advance(.851)
    await snap("receipt"+index)
    check(s.counter.gap<.0006 and s.counter.samples>8,"reach "+str(s.counter.gap))
    print("Sealed ",index," guest ",s.BUYERS[k]," gap ",s.counter.gap," samples ",s.counter.samples)
    if "price" in flags:
        h.press(KEY_B)
        advance(.144)
        check(s.phase=="notes","notes")
        for j in 3:
            await snap("bill"+index+str(j))
            h.press(KEY_RIGHT)
            advance(.119)
        h.press(KEY_B)
        advance(.496)
        check(s.phase=="served","back to sale")
    if k==6:
        check(b.wing and g.hero.citrus and g.hero.pier_breeze.is_finite(),"summer present")
        check(g.hero.umbrella.name.begins_with("Zest"),"open rind")
        h.press(KEY_V)
        check(not b.wing and not g.hero.citrus,"old canopy")
        h.press(KEY_V)
    if done==0:
        var cash=b.tender
        h.press(KEY_R)
        advance(.78)
        await snap("retry")
        act()
        advance(1.78)
        await snap("repaid")
        check(s.phase=="served" and s.paid==0 and cash==b.tender,"no double sale")
    check(b.tender-initially==Bottle.paid(b.cellar),"purse")
    print("Order ",k+1," · ",s.q," total ",Bottle.total(s.bill())," cash ",b.tender)
    done+=1
    return errors==0
func fly():
    var hero=g.hero
    if not check(hero.citrus and b.wing and b.cellar.size()==7,"can fly"):return
    advance(.408)
    var origin=hero.body.position
    h.keys[KEY_SPACE]=true
    h.press(KEY_SPACE)
    advance(1.016)
    await snap("puff")
    advance(1.387)
    check(hero.glide>.9 and hero.body.position.y>origin.y+6.8,"up in the air")
    print("Sky ",hero.body.position," at ",g.lens.yaw)
    await snap("rise")
    if "turn" in flags:
        var view=g.lens
        view.goal_yaw=.377
        view.goal_pitch=.511
        advance(.93)
        await snap("view")
        view.goal_pitch=.133
        view.goal_yaw=-2.2
        advance(.947)
        await snap("bay")
        view.goal_yaw=.049
        view.goal_pitch=.397
        advance(1.23)
    else:
        g.lens.goal_yaw=.18
        advance(.78)
    h.keys[KEY_W]=true
    advance(1.64)
    await snap("away")
    h.keys.clear()
    advance(3.)
    check(hero.grounded and hero.body.position.distance_to(origin)>3.5,"back on foot")
    await snap("land")
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="foam"
    var order=0
    for k in flags:
        if k.begins_with("prefix="):prefix=k.substr(7)
        if k.begins_with("order="):order=int(k.substr(6))-1
    use_touch="touch" in flags
    use_pad="pad" in flags
    real_taps=not headless and use_touch and "real" in flags
    await enter({})
    a.leave()
    if "lights" in flags:
        for day in 4:earn(day)
    if "morning" in flags:
        if "rain" in flags:earn(0)
        check(b.dawn(),"morning")
        if "apron" in flags:b.clothes=1
        if "sailor" in flags:b.clothes=2
    if "pin" in flags:b.bouquet=[0,[[0,0,144,4],[3,71,91,11],[1,-56,88,8]]]
    if "emblem" in flags:b.emblem=[[0,0,5,0,256,256],[0,3,2,5,352,375]]
    initially=b.tender
    for k in order:
        Bottle.turn_in(b,k,recipe(k))
    g.sync()
    step(.82)
    if await route_in():
        if "improve" in flags:
            if await pour(order):
                h.press(KEY_R)
                advance(.51)
        for k in range(order,7 if "series" in flags else order+1):
            if not await pour(k):break
            if "series" in flags and k<6:act()
        h.press(KEY_ESCAPE)
        advance(.916)
        check(g.mode=="field" and g.hero.body.visible and not s.attached(),"leave")
        await snap("return")
        if "up" in flags:await fly()
        if "pair" in flags:
            var day=b.day
            if b.phase==b.CLOSED:
                check(b.dawn(),"open a new day")
                g.sync()
                step(.91)
                check(b.day==day+1 and loaded(),"next day")
            if b.cellar.size()>=7:
                for letter in [5,6,7]:
                    if not letter in b.letters:g.air.claim(letter-5)
                check(b.ocean and g.hero.ocean and not b.wing,"sky")
                h.invoke("peel")
                check(b.ocean and g.hero.ocean and b.wing and g.hero.citrus,"citrus")
                h.invoke("peel")
                check(b.ocean and g.hero.ocean and not b.wing and not g.hero.citrus,"sky again")
                h.invoke("peel")
                check(loaded(),"second parasol saved")
        if "reload" in flags:
            g.save_game(false)
            var bills=b.cellar.duplicate(true)
            var coins=b.tender
            var save=JSON.parse_string(JSON.stringify(g.saved))
            g.sound.stop_all()
            await create_timer(.13).timeout
            await enter(save)
            advance(.814)
            check(g.mode=="field" and b.cellar==bills and b.tender==coins,"reload")
            check(g.hero.citrus==(b.cellar.size()==7 and b.wing==1),"saved parasol")
            await snap("resumed")
    await process_frame
    g.sound.stop_all()
    await create_timer(.162).timeout
    print("SODA ",count," passed, ",errors," failed")
    quit(int(errors>0))
