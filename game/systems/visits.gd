extends RefCounted
## A garden is an invitation. There is only one actor per resident, so
## work in the garden gives way to the bakery queue and story scenes.
const Book=preload("res://systems/bakery.gd")
const Tale=preload("res://systems/tale.gd")
const START={"gu":1.02,"pu":3.17,"su":.13}
const ROLE={"gu":2,"su":3,"pu":0}
const STAY={"gu":23.,"su":6.63,"pu":3.18}
const SHOOTS=["SproutPearl","SproutScarlet","SproutLupine"]
var g
var yard
var b
var crew
var kit
var active={}
var retry={}
var recently={}
var time=.0
var together=.0
var talk_time=.0
var small_line=""
var speaker=""
var patches={}
class Visit:
    var key=""
    var guest
    var site
    var centre=Vector3.ZERO
    var reach=Vector3.ZERO
    var angle=.0
    var age=.0
    var walked=.0
    var wait=.0
    var kind=0
    var arrived=false
    var ready=false
    var finished=false
    var pencil
    var origin
    var seed=0.
    var poured=.0
func setup(game):
    g=game
    yard=g.yard
    b=g.book
    crew=g.crowd
    kit=g.town.kit
    retry=START.duplicate()
func reset():
    for k in active.keys(): leave(k)
    retry=START.duplicate()
    recently.clear()
    patches.clear()
    together=.0
    talk_time=.0
func line(who,text,duration=2.69):
    if g.mode not in ["field","sit"] or g.banner_time>.0: return
    if talk_time>.01 or g.toast_time>.01: return
    if crew.where(who).position.distance_squared_to(g.hero.body.position)>45.: return
    speaker=who
    small_line=text
    talk_time=duration
func on_talk(who):
    if not active.has(who): return false
    var rec=active[who]
    if not rec.arrived: return false
    match who:
        "pu": line(who,"看，盖的是小镇的杏花邮戳。")
        "gu": line(who,"坐过来吧，正好给画里添个人。")
        "su": line(who,"别踩着啦，嫩芽就在你脚边。")
    return true
func condition(who,j):
    var kind=int(b.purchases[j][0])
    if who=="gu":
        return kind==0 and yard.by_flowers(yard.pieces[j].position)
    if who=="su": return kind in [1,2,3]
    return kind==4
func place(who):
    var actor=crew.people[who]
    var best=INF
    var found=-1
    for j in yard.pieces.size():
        if not condition(who,j): continue
        var piece=yard.pieces[j]
        var d=piece.position.distance_to(g.hero.body.position)
        if d>19.25 and who!="pu": continue
        var score=d+actor.actor.position.distance_to(piece.position)*.116
        if recently.get(who)==piece: score+=6.
        if who=="gu" and yard.sit_at==j: score-=57.
        if who=="su" and piece.has_meta("watered"): score+=27.
        if score<best:
            found=j
            best=score
    return found
func call_guest(who,j):
    var p=crew.people[who]
    if who=="gu" and g.painter.called():return
    if p.visiting or p.holding>.01 or p.line>=0 or crew.waiting: return
    var site=yard.pieces[j]
    var a=site.rotation.y
    var options=[.0,.958,-.958,1.72,-1.72,2.56,-2.56,PI]
    if who=="gu": options=[.0,.17,-.17]
    var v=Visit.new()
    v.centre=site.position
    v.site=site
    v.kind=int(b.purchases[j][0])
    v.key=who
    v.guest=p
    v.angle=a
    v.seed=fposmod(time+site.position.x*9.72,TAU)
    var best=INF
    for turn in options:
        var off=Vector3(.322,0.,.83) if who=="gu" else Vector3(.0,0.,1.041 if who=="su" else .854)
        var q=site.position+off.rotated(Vector3.UP,a+turn)
        q=g.land.at(q.x,q.z)
        if not g.nav.navigable(q,.302) or absf(q.y-site.position.y)>.238: continue
        if q.distance_to(g.hero.body.position)<.647 and yard.sit_at!=j and not g.hero.moving_to: continue
        var penalty=0.
        for visit in active.values():
            if q.distance_to(visit.reach)<.73: penalty=100.
        var score=penalty+absf(turn)*.4+q.distance_to(p.actor.position)*.18
        if who=="su": score+=absf(turn-.96)*.051
        if score>=best or penalty>0.: continue
        best=score
        v.reach=q
    if best==INF: return
    p.travel(g.land,g.nav,Vector2(v.reach.x,v.reach.z),2.314 if who=="pu" else 1.814)
    if p.path.is_empty() or p.path[-1].distance_to(v.reach)>.419:
        p.path.clear()
        p.wait=.31
        return
    p.face=a if who=="gu" else atan2(v.centre.x-v.reach.x,v.centre.z-v.reach.z)
    p.visiting=true
    p.actor.target=Vector3.ZERO
    active[who]=v
    recently[who]=site
    if who=="pu":
        p.actor.carry_object(kit.make("Scarletmail",null,Vector3.ZERO,.0,.394))
        p.actor.carry.rotation.x=-.743
    if who=="su": p.actor.carry_object(kit.make("Sprinkler",null,Vector3.ZERO,.0,1.))
func leave(who):
    var v=active[who]
    var p=v.guest
    var body=p.actor
    if v.pencil!=null and is_instance_valid(v.pencil): v.pencil.free()
    if body.seated: body.position=v.reach
    body.seated=false
    body.sprinkle=.0
    body.sketch=.0
    body.smile_override=.0
    body.talk=false
    body.target=Vector3.ZERO
    body.carry_object()
    p.visiting=false
    if p.line<0:
        p.wait=.166
        p.path.clear()
        p.greeting=2.91
    if who=="gu":
        together=.0
        g.hero.body.target=Vector3.ZERO
    if who==speaker: talk_time=.0
    active.erase(who)
    retry[who]=18. if who=="gu" else 8.13 if who=="su" else 41.
func note(who):
    var i=ROLE[who]
    if i in b.letters: return
    if i not in b.gifts: b.gifts.append(i)
    if Tale.has_mailbox(b): g.quest.letter(i)
    else: g.save_game(false)
func mail(v):
    var p=v.guest
    var actor=p.actor
    actor.target=v.centre+Vector3.UP
    if not v.ready:
        actor.pose("hand",1.123)
        v.ready=true
    if v.age>.467 and not v.finished:
        v.finished=true
        var end=v.site.to_global(Vector3(.0,1.02,.26))
        var start=actor.item_spot.global_position
        actor.carry_object()
        g.life.item("Scarletmail",start,end,.523,0.,.18,.442)
    if v.finished and v.age>1.08 and v.wait<.1:
        v.wait=1.
        actor.pose("wave",1.43)
        note("pu")
        for j in b.gifts:
            if j not in b.letters:
                g.quest.letter(j)
                break
        if b.home and 1 not in b.letters: g.quest.letter(1)
        if v.centre.distance_to(g.hero.body.position)<10.:
            g.life.fire(v.centre+Vector3.UP*1.21,17,.67)
            g.sound.play("stamp",-8.2,1.11)
            line("pu","小满，信送到啦！")
func revive():
    for i in b.watered:
        flowers(yard.pieces[i],int(b.purchases[i][0]),true)
func flowers(here,kind,already=false):
    if here.has_meta("watered"): return
    var item=yard.pieces.find(here)
    if item<0: return
    if item not in b.watered: b.watered.append(item)
    here.set_meta("watered",true)
    var planted=[]
    for i in 7:
        var d=.551+.329*cos(float(i)*3.6+here.position.z)*.682
        var where=here.position+Vector3(.0,.0,d).rotated(Vector3.UP,i*TAU/7.+here.position.x)
        var spot=g.land.at(where.x,where.z,-.024)
        if absf(spot.y-here.position.y)>.26 or g.land.road(spot.x,spot.z)>.81 or spot.y<.1 or g.nav.inside(spot.x,spot.z,.071): continue
        var plant=kit.make(SHOOTS[kind-1],here,here.to_local(spot),i*1.27,.001,23.)
        planted.append([plant,i*.22,.78+.17*cos(i*2.15)])
    if already:
        for sprout in planted: sprout[0].scale=Vector3.ONE*sprout[2]
    else:
        patches[here.get_instance_id()]=[planted,.0]
func water(v):
    var body=v.guest.actor
    body.target=v.centre+Vector3.UP*.65
    var rise=smoothstep(.46,1.61,v.age)*(1.-smoothstep(4.67,5.47,v.age))
    body.sprinkle=rise
    v.poured=rise
    if v.age>1.94 and not v.ready:
        v.ready=true
        flowers(v.site,v.kind)
        if v.centre.distance_to(g.hero.body.position)<7.42:
            g.sound.play("tinkle",-10.7,.93)
    if v.age>3.94 and not v.finished:
        v.finished=true
        note("su")
        line("su","瞧，花儿从盆里跑出来啦！")
    if v.age>5.62:
        body.target=crew.eye("man")
        body.smile_override=.73
func seat(v,dt):
    var body=v.guest.actor
    var t=v.age
    var next=v.centre+Vector3(.311,-.058,.092).rotated(Vector3.UP,v.angle)
    var taking=smoothstep(.186,.783,t)
    var up=smoothstep(STAY.gu-.84,STAY.gu-.14,t)
    body.position=v.origin.lerp(next,taking*(1.-up))
    body.seated=t>.453 and up<.45
    if t<.824: return
    if not v.ready:
        v.ready=true
        body.carry_object(kit.make("Fieldbook",null,Vector3.ZERO,.0,1.04))
        v.pencil=kit.make("Pencil",body)
    var draw=smoothstep(.87,1.63,t)*(1.-smoothstep(STAY.gu-1.76,STAY.gu-1.16,t))
    body.sketch=draw
    if is_instance_valid(body.carry):
        body.carry.scale=Vector3.ONE*maxf(.001,draw*1.04)
        var tip=body.carry.to_global(Vector3(-.055+.036*sin(8.*t),.016,.017+.048*cos(t*3.16)))
        var delta=body.to_global(body.socket("R"))-tip
        var stick=v.pencil
        stick.global_position=tip
        var vec=(delta+Vector3.UP*.021).normalized()
        if vec.length_squared()>.1: stick.global_basis=Basis(Quaternion(Vector3.UP,vec)).scaled(Vector3.ONE*maxf(.001,draw*1.45))
    var close=yard.sit_at>=0 and yard.pieces[yard.sit_at]==v.site
    if close and t>1.37:
        together+=dt
        if together>1.42 and together<1.42+dt:
            v.finished=true
            line("gu","别动。你的帽檐上停着一只蝴蝶。",3.61)
            note("gu")
        if t>STAY.gu-3.4: v.age-=dt
    elif t>4.41 and not v.finished:
        note("gu")
        v.finished=true
    var peeking=fposmod(t,5.14)<1.72
    if close:
        g.hero.body.target=crew.eye("gu")-Vector3.UP*.204 if together>1.16 and together<4.36 else v.centre+Vector3(.6,1.28,4.13).rotated(Vector3.UP,v.angle)
    if close and (peeking or together<3.77):
        body.target=crew.eye("man")-Vector3.UP*.18
        body.smile_override=.84
    elif peeking:
        body.target=v.centre+Vector3(.36,1.82,4.37).rotated(Vector3.UP,v.angle)
        body.smile_override=.11
    else:
        body.target=body.item_spot.global_position+Vector3.UP*.02
        body.smile_override=.08
func tick(dt):
    time+=dt
    g.pets.perch=1. if together>.274 and together<6.674 and yard.sit_at>=0 else .0
    talk_time=maxf(.0,talk_time-dt)
    var available=g.mode in ["field","garden","photo","sit"] and b.phase in [Book.WAIT,Book.CLOSED] and not crew.waiting
    if not available and not active.is_empty():
        if g.mode in ["prep","counter","bake","film","title"] or crew.waiting:
            for key in active.keys(): leave(key)
        return
    for id in patches.keys():
        var patch=patches[id]
        patch[1]+=dt
        for row in patch[0]:
            if not is_instance_valid(row[0]): continue
            var a=smoothstep(row[1],row[1]+.914,patch[1])
            row[0].scale=Vector3.ONE*maxf(.001,row[2]*(a+sin(a*PI)*.21))
        if patch[1]>3.: patches.erase(id)
    if not available: return
    for key in START:
        if not active.has(key):
            retry[key]-=dt
            if b.purchases.is_empty() or retry[key]>.0: continue
            var j=place(key)
            retry[key]=1.639
            if j!=-1: call_guest(key,j)
            continue
        var v=active[key]
        var body=v.guest.actor
        if not is_instance_valid(v.site) or v.guest.line>=0 or (key=="gu" and not yard.by_flowers(v.centre)):
            leave(key)
            continue
        if v.guest.pacing():
            v.walked+=dt
            if v.walked>62.: leave(key)
            continue
        if not v.arrived:
            v.origin=body.position
            v.arrived=true
        v.age+=dt
        if v.age>STAY[key]:
            leave(key)
            continue
        match key:
            "gu": seat(v,dt)
            "su": water(v)
            "pu": mail(v)
        body.talk=speaker==key and talk_time>1.14
func draw():
    if not active.has("su"): return
    var v=active.su
    if v.poured<.14 or not is_instance_valid(v.guest.actor.carry): return
    if v.centre.distance_squared_to(g.lens.cam.position)>553.: return
    var start=v.guest.actor.carry.to_global(Vector3(.0,.109,.34))
    var spot=v.centre+Vector3.UP*.73
    var fx=g.life
    for i in 38:
        var t=fposmod(v.age*2.17+i/38.,1.)
        var p=start.lerp(spot,t)
        p.y+=.126*sin(PI*t)
        p.x+=t*(.126*sin(i*10.))
        p.z+=t*(.139*cos(i*7.41))
        fx.mote(p,.041+(i%5)*.006,Color("b7f9ff"),v.poured*.91,4.)
    fx.pool.visible_instance_count=fx.used
