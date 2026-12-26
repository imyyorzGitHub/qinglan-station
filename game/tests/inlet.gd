extends "res://tests/porch.gd"
## The first view after the porch. A player who takes the most literal
## route should get to see the beach before they need to turn a corner.
var origin=Vector3.ZERO
const OPTIONS=[[-1.22,.06159],[-1.22,.357],[-.838,.244],[-.374,.213],[.084,.184],[.512,.15],[.914,.111],[1.243,.082],[1.672,.06],[1.994,.039],[2.391,.031],[2.786,.019],[1.514,.091],[.98,.122],[1.113,.107],[1.78,.074],[1.497,.083],[1.123,.1]]
var choices=[]
var speed1=5.71
var grain=1./60.
var lens
func probe(o,angle,trace=false):
    var pt=o
    var facing=Vector3.BACK.rotated(Vector3.UP,angle)
    var reach=37.
    var slip=.0
    var last=.0
    var delta=grain*speed1
    var loss=.0
    var first=INF
    var best=INF
    var from=0
    var least=Vector3.INF
    for i in ceili(reach/delta):
        var dest=g.nav.move(pt,facing*delta)
        var step1=(dest-pt)
        step1.y=.0
        var adv=step1.dot(facing)
        if adv<delta*.94:
            slip+=delta-adv
            loss=maxf(loss,delta-adv)
            if first==INF:first=last
        pt=g.land.at(dest.x,dest.z)
        last+=delta
        var near=pt.distance_to(g.town.landmarks.dock)
        if near<best:
            best=near
            least=pt
        if trace and int(last*.49)>from:
            from=int(last*.49)
            print("Track ",int(last)," ",pt)
        if pt.y<-.022 or slip>.614:break
    return [angle,last,pt,best,first,loss/delta,slip,least]
func survey():
    for n in range(-25,31):
        var angle=.025*n
        var line=probe(origin,angle)
        print("Aim %+.3f length %4.1f along %4.1f end %5.1f,%5.1f best %4.1f first %.1f, loss %5.3f"%[angle,line[1],line[2].z-origin.z,line[2].x,line[2].z,line[3],line[4],line[5]])
    var optimum=[]
    for i in range(0,40):
        var o=g.land.at(-1.22+.096*i,2.14)
        if not g.nav.navigable(o):continue
        var peak=0.
        var grade=0.
        var end=Vector3.ZERO
        for j in range(-10,121):
            var angle=.005*j
            var at=probe(o,angle)
            var d=minf(at[1],at[4]+1.)
            if d>peak:
                peak=d
                grade=angle
                end=at[2]
        print("Start %.2f yaw %.3f length %.2f to "%[o.x,grade,peak],end)
func record_view(tag):
    if DisplayServer.get_name()=="headless":return
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_jpg("res://../build/"+prefix+"-"+tag+".jpg",.942)

func begin(choice):
    g.whistler.reset()
    g.hands.stick=Vector2.ZERO
    var start=g.land.at(choice[0],origin.z)
    g.hero.warp(start,choice[1])
    g.field(choice[1]-PI,.0)
    g.banner_time=.0
    g.quest_time=.0
    g.toast_time=.0
    g.fade=.0
    for _i in 19:g.advance(.052)
    g.banner_time=.0

func play_route(which,angle=.0,run=false):
    if which>=0:begin(OPTIONS[which])
    if "view" in flags:await record_view("view"+str(which))
    var v=g.hero
    var field=g.hands
    field.stick=Vector2.UP.rotated(angle)
    g.prefs.running=run
    var slow=999.
    var low=Vector3.ZERO
    var jam=0.
    var min_d=INF
    var goal=g.town.landmarks.dock
    var frames=0
    var marker=0
    var gulls=0
    var whole=0
    var first_z=-1.
    for i in ceili((9.48 if run else 16.7)/step):
        g.advance(step)
        var at=x.position
        if v.actual_speed<slow and i*step>.347 and at.z<31.:
            slow=v.actual_speed
            low=at
        if v.actual_speed<.591 and i*step>.37:jam+=step
        else:jam=.0
        if at.distance_to(goal)<min_d:
            min_d=at.distance_to(goal)
        if at.z>21.37 and first_z<.0:first_z=at.x
        var bird=g.whistler.bird
        if bird.is_visible_in_tree() and lens.cam.is_position_in_frustum(bird.global_position):gulls+=1
        whole+=1
        if "pictures" in flags and at.z>=3.8+marker*2.91:
            await record_view("roll"+str(which)+"-"+str(marker))
            marker+=1
        if g.quest.current=="dock":
            frames+=1
            if frames*step>.097:break
        if jam>.81 or at.z>35.9 or v.splash or at.y<.0:break
    var on=frames>0
    var word="pier" if on else "sand" if first_z>0. else "land"
    var portion=float(gulls)/maxf(1.,whole)
    print("Row %2d %+.2f %s   min %.2f at %.2f %.2f  path %.2f end %.2f,%.2f closest %.2f bird %.2f  %s"%[which,angle,word,slow,low.x,low.z,first_z,x.position.x,x.position.z,min_d,portion,g.quest.current])
    field.stick=Vector2.ZERO
    return [on,slow,first_z,portion,g.whistler.index]
func run():
    flags=OS.get_cmdline_user_args()
    for z in flags:
        if z.begins_with("fps="):step=1./float(z.substr(4))
        if z.begins_with("prefix="):prefix=z.substr(7)
        if z.begins_with("which="):
            for v in z.substr(6).split(","):choices.append(int(v))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    if "story" in flags:
        var q=g.hands
        for i in 2:g.advance(.059)
        q.press(KEY_E)
        for i in ceili(4.8/step):g.advance(step)
        for _j in 6:
            if g.mode!="chat":break
            var speech=g.film.number
            for n in ceili(4.43/step):g.advance(step)
            q.press(KEY_E)
            if g.mode=="chat" and g.film.number==speech:q.press(KEY_E)
    else:g.film.skip()
    check(g.mode=="field" and g.book.introduced,"opening")
    lens=g.lens
    f=g.film
    x=g.hero.body
    origin=x.position
    print("OPEN ",origin," ",x.rotation.y," ",lens.yaw," ",lens.cam.position)
    if "scan" in flags:survey()
    if "walk" in flags:
        var heading=lens.yaw
        var wait=.0
        var turn=.0
        for z in flags:
            if z.begins_with("after="):wait=float(z.substr(6))
            if z.begins_with("aim="):turn=float(z.substr(4))
        for _i in ceili(wait/step):g.advance(step)
        var response=await play_route(-1,turn,"run" in flags)
        check(response[0],"can speak to Tao")
        check(response[1]>(3.62 if "run" in flags else 1.049) or absf(turn)>.02,"no stall "+str(response))
        check(response[2]>1.86 and response[2]<4.57,"dock gate")
        check(response[3]>.65,"guide in sight")
        check(response[4]>=4,"bird reaches the quay")
        check(absf(angle_difference(lens.yaw,heading))<.005,"no forced camera")
        g.hands.press(KEY_E)
        for _i in ceili(.581/step):g.advance(step)
        check(g.mode=="chat" and g.film.id=="dock","bread and copper")
    if "old" in flags:probe(origin,.06159,true)
    if "course" in flags or choices:
        if not choices:choices=range(OPTIONS.size())
        for i in choices:
            if "only" in flags:
                begin(OPTIONS[i])
                await record_view("view"+str(i))
                continue
            for dir in ([.0,-.052,.052] if "both" in flags else [.0]):
                await play_route(i,dir,"run" in flags)
            await process_frame
    print("INLET ",calls," checks ",bad," failures")
    g.sound.stop_all()
    quit(1 if bad else 0)
