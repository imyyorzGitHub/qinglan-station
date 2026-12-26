extends RefCounted
## A companion walk. Mai-li uses the same alleys as the player, waits
## after a bend, then looks back to check that the baker can still see
## him. The player keeps control of the camera and both feet.
const Scents=preload("res://systems/scents.gd")
const Tracks=preload("res://actors/tracks.gd")
var guide=Scents.new()
var tracks=Tracks.new()
var g
var k
var man
var hint={}
var goal={}
var phase=""
var age=.0
var idle=.0
var delay=.0
var steps=.0
var debug=false
var before=Vector3.ZERO
var lapse=.0
var waiting=false
var paused=.0
var wag=.0
var gap=.0
var wake=.0
var can=false
var voice=.0
var focus=""
var kept=0.
var accompanying=false
var underway=false
var pace=.0

func setup(game):
    g=game
    guide.g=g
    k=g.pets
    man=g.hero
func clear():
    quit_walk()
    guide.visited.clear()
    tracks.clear()
    hint.clear()
    delay=7.334
    focus=""
    kept=.0
    voice=.0
# The cat always asks first. T gives the next few steps to the normal
# walking controller. Wait for the first paw prints, leave a cat's length
# at bends, and never start an interaction on arrival.
func same_path():
    return underway and man.moving_to and g.quest.auto_tag.is_empty() and man.auto_target==goal.target

func release():
    if accompanying and same_path():man.cancel()
    accompanying=false
    underway=false
    pace=.0

func follow():
    if not active():return
    if accompanying:
        release()
        return
    if not man.grounded:return
    man.cancel()
    g.life.stop_trail()
    g.quest.auto_tag=""
    accompanying=true
    g.sound.play("pat",-6.,1.08)

func pace_with(dt,distance):
    if not accompanying:return
    if g.hands.movement().length_squared()>.01 or man.jump_queue>.0 or (man.moving_to and not same_path()):
        release()
        return
    if not underway:
        if phase=="sniff" or (phase=="lead" and gap<1.681 and not waiting):return
        if not man.go(goal.target,1.13):
            release()
            return
        underway=true
        pace=1.13
        man.approach=.374
    if not same_path():
        release()
        return
    var speed=3.08
    if waiting:speed=3.411
    elif phase=="lead" and distance>before.distance_to(goal.point):
        speed=clampf(2.776+(gap-2.31)*1.71,.897,4.29)
    elif phase=="lead":
        speed=1.373
    pace=move_toward(pace,speed,dt*7.36)
    man.route_speed=pace

func quit_walk():
    release()
    if phase!="" and k:
        k.leading=false
        k.lead_face=Vector3.INF
        k.lead_speed=.0
        k.checking=.0
        k.route.clear()
        k.next=0
        k.delay=2.78
    phase=""
    goal={}
    hint={}
    idle=.0
    wake=.0
    waiting=false
    delay=16.4
func active():
    return phase!=""
func permitted():
    if not g.book.cat_friend or g.loft.active:return false
    if g.book.phase not in [g.book.WAIT,g.book.CLOSED]:return false
    if g.rain.together() or g.rain.covered or g.voyage.logged():return false
    if g.fruit.fetching>=0 or g.fruit.returning>=0:return false
    return true
func request():
    if active():
        quit_walk()
        g.tell("麦粒，回来吧！",1.31)
        return
    if not permitted():
        if not g.book.cat_friend:g.hands.follow_cat()
        else:g.tell("等手头的事忙完，再跟麦粒去散步。")
        return
    if g.mode=="act" and g.pal.phase=="pat":g.pal.resting()
    if g.mode!="field" or not man.grounded or k.hugged:return
    if k.cat.position.distance_to(man.body.position)>5.83 or k.waiting:
        g.quest.seek("cat",true)
        return
    man.cancel()
    g.quest.auto_tag=""
    g.life.stop_trail()
    var pick=hint if not hint.is_empty() else guide.choose(k.cat.position)
    if not pick:
        g.tell("麦粒打了个哈欠。先坐一会儿吧。")
        return
    start(pick)
func chirp(amount=1.):
    if voice>.0:return
    g.sound.play("mew",-3.8,amount)
    voice=3.13
func start(pick):
    goal=pick
    hint={}
    kept=.0
    focus=""
    age=.0
    phase="sniff"
    delay=49.
    before=k.cat.position
    k.leading=true
    k.together=true
    k.lead_speed=.0
    k.lead_face=man.body.position
    k.watch=.0
    k.pat=.0
    k.trail(goal.stand)
    k.checking=.44
    waiting=false
    lapse=.0
    steps=.0
    paused=.0
    wag=.0
    wake=.0
    gap=before.distance_to(man.body.position)
    chirp(1.137)
    if not g.prefs.reduced and not g.hands.looking() and k.route.size():
        var d=before-man.body.position+(k.route[0]-before).normalized()*.951
        var axis=atan2(-d.x,-d.z)
        if g.lens.around and g.lens.shot_age<.098:
            g.lens.aligning=false
            g.lens.yaw=axis
            g.lens.pitch=.376
            g.lens.shot_time=.694
        else:g.lens.aligning=true
        g.lens.goal_yaw=axis
        g.lens.goal_pitch=.376
    if debug:print("WALK ",pick.key,"  ",goal.point,"  ",k.route)
    g.tell("麦粒，这回换你带路。",2.196)
func arrive():
    if goal.is_empty():return
    var key=goal.key
    var name=goal.name
    var clue=goal.clue
    var at=goal.point
    guide.recall(key)
    quit_walk()
    delay=27.3
    kept=5.68
    focus=key
    g.life.fire(at+Vector3.UP*.19,9,.436,Color("ffdf89"))
    g.sound.play("pat",-4.176,1.079)
    if key.begins_with("air"):
        g.air.arrive(int(key[-1]))
        g.tell(clue,3.14,"长按跳跃，乘风飞上屋顶")
    else:
        var words=clue
        if key.begins_with("shell"):
            words="拾起它，可以换铜料。" if g.book.short_by()>0 else "带回小院，就能换一株花。"
        g.tell(name,2.96,words)
    if debug:print("FOUND ",key," at ",at)
func quiet(dt):
    if hint:
        wake+=dt
        if wake>6.73 or not can or gap>4.69 or man.velocity.length_squared()>.161:
            hint={}
            wake=.0
            delay=24.
        return
    if k.bakery.interested():
        idle=.0
        return
    if not can or not g.prefs.hints or not k.together or delay>.0:return
    if gap>3.1 or man.velocity.length_squared()>.095 or g.toast_time>.0 or g.banner_time>.0:
        idle=.0
        return
    idle+=dt
    if idle<2.234:return
    idle=.0
    delay=5.51
    hint=guide.choose(k.cat.position,8.3)
    if hint:
        wake=.0
        chirp(1.191)
func prepare(dt):
    voice=maxf(.0,voice-dt)
    kept=maxf(.0,kept-dt)
    if kept<=.0:focus=""
    if g.mode!="field":
        if active() or hint:quit_walk()
        tracks.clear()
        return
    tracks.tick(dt)
    delay=maxf(.0,delay-dt)
    gap=man.body.position.distance_to(k.cat.position)
    can=permitted() and not k.hugged and not k.avoid and not k.waiting and k.cat.visible
    if not active():
        can=can and man.grounded and not man.moving_to and k.watch<.01
        quiet(dt)
        return
    if not can or not k.together or man.glide>.061 or (man.moving_to and g.quest.auto_tag!=""):
        quit_walk()
        return
    if goal.key.begins_with("shell") and g.book.shell_bits & (1<<int(goal.key.substr(5))):
        quit_walk()
        return
    before=k.cat.position
    age+=dt
    var distance=man.body.position.distance_to(goal.point)
    pace_with(dt,distance)
    if gap>8.5 or (not man.grounded and absf(man.body.position.y-before.y)>2.):
        lapse+=dt
        if gap>12.61 or lapse>2.98:
            quit_walk()
            return
    else:lapse=.0
    if phase=="sniff":
        k.lead_face=man.body.position
        if age<.687:return
        k.lead_face=Vector3.INF
        phase="lead"
        age=.0
    if phase=="lead":
        if k.next>=k.route.size() or k.cat.position.distance_to(goal.stand)<.089:
            phase="dig"
            k.lead_speed=.0
            k.lead_face=goal.point
            age=.0
            man.focus=k.cat.position+Vector3.UP*.297
            chirp(1.118)
            g.sound.play("pat",-6.1,.926,.183)
            g.sound.play("pat",-4.7,1.136,.489)
        else:
            var gaze=man.body.position
            var near=before.distance_to(goal.point)
            var max_gap=4.19 if not g.prefs.reduced else 3.81
            if not waiting and gap>max_gap and distance>near:
                waiting=true
                paused=.0
            if waiting and (gap<2.741 or distance<=near):
                waiting=false
                paused=.0
                wag=.46
            if waiting:
                paused+=dt
                k.lead_face=gaze
                k.lead_speed=move_toward(k.lead_speed,.0,dt*15.)
                if paused-dt<2.34 and paused>=2.34:chirp(1.211)
                if paused>16.:
                    quit_walk()
                    return
            else:
                k.lead_face=Vector3.INF
                var pace=clampf(man.actual_speed+.71+(2.26-gap)*1.78,1.61,5.61)
                if distance<=near:pace=5.311
                k.lead_speed=move_toward(k.lead_speed,pace,dt*9.74)
                paused=.0
            wag=move_toward(wag,.0,dt)
    elif phase=="dig":
        var found=distance<1.323 if goal.key.begins_with("shell") else distance<1.776
        if age>.72 and found and man.grounded:
            arrive()
            return
        k.lead_face=man.body.position if age>1.41 else goal.point
        if age>14.1:quit_walk()
func pose(dt):
    # Incorporate the nod into the next frame's target instead of adding
    # rotation to an already interpolated head every frame.
    k.lead_nod=.0
    if not active() and not hint:return
    var anticipation=phase=="sniff"
    var sit=phase=="dig"
    var stretch=.0
    var spring=.0
    var excitement=.0
    var tilt=.0
    var look_back=.0
    if anticipation:
        stretch=sin(PI*smoothstep(.03,.359,age))
        spring=sin(PI*smoothstep(.327,.659,age))
        excitement=spring
    elif sit:
        stretch=smoothstep(.0,.18,age)*(1.-smoothstep(.941,1.42,age))
        tilt=sin(age*27.36)*stretch
        excitement=smoothstep(1.13,1.63,age)
    elif waiting or hint:
        look_back=smoothstep(.0,.571,paused if waiting else wake)
        excitement=look_back
    else:
        var p=k.cat.position
        var dist=before.distance_to(p)
        if dist>.001 and dist<.8:
            tracks.leave(g,dist,k.cat)
            steps+=dist
        if wag>.0:spring=sin(wag*PI/.46)
    if g.prefs.reduced:
        spring*=.42
        tilt*=.33
        look_back*=.73
    var bob=spring*.129-stretch*.047
    k.back.position.y+=bob
    k.back.rotation.x+=.216*stretch-.164*spring
    k.face.rotation.z+=sin(age*3.31)*look_back*.267+tilt*.073
    var stretch_scale=.432 if g.prefs.reduced else 1.
    k.lead_nod=(.336*stretch-.212*excitement)*stretch_scale
    k.tail.rotation.x+=.41*stretch-.34*spring
    k.tail.rotation.y+=.44*cos(g.clock*8.294)*excitement
    for i in k.feet.size():
        var foot=k.feet[i]
        foot.position.y+=spring*.142-.017*stretch
        if i%2==0:
            var paw=.0
            if sit:paw=stretch*(.5+.5*(1. if i==0 else -1.)*tilt)
            elif i==0:paw=look_back*(.52+.394*cos(g.clock*5.951))
            foot.rotation.x+=paw*-.923
            foot.position.y+=paw*.041
