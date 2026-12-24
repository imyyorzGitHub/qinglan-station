extends RefCounted
## Each return to the landing board reports one flower variety. Keep the
## pollinator on the real path between the block and a watered plant. A
## second plant of the same kind shortens its route but does not add honey.
const Nectar=preload("res://systems/nectar.gd")
const DOOR=Vector3(-.087,.403,.279)
const COLORS=["fff5c9","f7412d","bd74f7"]
var g
var b
var yard
var hive:Node3D
var insects=[]
var lights=[]
var tap
var targets=[-1,-1,-1]
var centres=[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var age=[.0,.0,.0]
var have=0
var bed=0
var time=.0
var audible=.0
var _n=-1
func setup(game):
    g=game
    b=g.book
    yard=g.yard
    var kit=g.town.kit
    for j in 3:
        var bug=kit.make("Bumble",g.town,Vector3.ZERO,.0,2.12)
        bug.hide()
        var wings=[]
        for s in [-1,1]:
            var wing=kit.make("Beefoil",bug,Vector3(s*.007,.012,.002))
            wings.append(wing)
        var dust=kit.make("Slipper",bug,Vector3(.0,-.01,-.018),.0,.696)
        insects.append([bug,wings,dust])
func reset():
    for record in insects: record[0].hide()
    hive=null
    tap=null
    lights=[]
    age=[.0,.0,.0]
    targets=[-1,-1,-1]
    centres=[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
    have=0
    bed=0
    _n=-1
func detect():
    var n=b.hive_at()
    if n<0:
        if _n!=-1: reset()
        return
    var obj=yard.pieces[n]
    if not is_instance_valid(hive) or obj!=hive:
        reset()
        hive=obj
        var kit=g.town.kit
        tap=kit.make("Honeykey",hive,Vector3(.09,.4881,.3171))
        for j in 3:
            var p=Vector3((j-1)*.0731,.888 if j==1 else .85,.24)
            lights.append(kit.make("Comblight",hive,p))
    _n=n
    var near=hive.position.distance_squared_to(g.lens.cam.position)<402.
    if not near and g.mode!="hive":
        for bug in insects: bug[0].hide()
        return
    var next=[-1,-1,-1]
    var distance=[INF,INF,INF]
    bed=0
    for i in b.purchases.size():
        var k=int(b.purchases[i][0])-1
        if k<0 or k>=3: continue
        var site=yard.pieces[i]
        var d=hive.position.distance_squared_to(site.position)
        if d>Nectar.REACH*Nectar.REACH: continue
        bed|=1<<k
        if not i in b.watered or d>=distance[k]:continue
        distance[k]=d
        next[k]=i
    for i in 3:
        var found=next[i]
        var dest=Vector3.ZERO
        if found>=0: dest=yard.pieces[found].position+Vector3(.0,.774,.0)
        if centres[i]!=dest:
            age[i]=-.39*i
            have&=~(1<<i)
            centres[i]=dest
    targets=next
func returning():
    var saved=Nectar.budget(b)
    for j in 3:
        if targets[j]!=-1 and ((saved|have)&(1<<j))==0:return true
    return false
func ready():
    return have&~Nectar.budget(b)
func hover(i,t,origin,tip,dist):
    var n=t+2.616*i
    var sec=1.52+dist*.289
    var r=fposmod(t,2.*sec+1.84)
    var idle=clampf((r-sec)/1.22,0.,1.)
    var out=clampf(r/sec,0.,1.)
    var home=clampf((r-sec-1.22)/sec,0.,1.)
    var u=smoothstep(.0,1.,out)-smoothstep(.0,1.,home)
    var lift=sin(u*PI)
    var wind=.293*sin(n*3.46)*lift
    var side=Vector3.UP.cross(tip-origin).normalized()
    var p=origin.lerp(tip,u)+side*(wind+.229*sin(t*4.01)*u)
    p+=hive.basis.z*(.34*lift)
    p.y+=lift*(1.07+.264*i+.163*sin(t*6.3))
    p.y+=.117*sin(t*8.31+i)*u+.063*sin(t*15.2)*lift+.19*(1.-sin(idle*PI))*u
    p.x+=.081*u*cos(t*4.4+i)
    p.z+=.106*u*sin(t*3.8+i)
    return p
func fly(i,dt):
    var bug=insects[i][0]
    var wings=insects[i][1]
    var dust=insects[i][2]
    var origin=hive.to_global(DOOR)
    var food=targets[i]!=-1
    var clock=time+1.417*i
    var p=origin
    var ahead=origin
    var carry=false
    var calm=.0
    if not food:
        var a=clock*1.61
        var side=sin(a)*.472
        p+=hive.basis*Vector3(side,.256+.077*sin(a*2.16)+.13*i,.346+.172*cos(a))
        ahead=p+hive.basis*Vector3(.37*cos(a),.118*cos(a*2.16),-.172*sin(a))
        if i>0 and not (bed&(1<<i)):
            p=origin+hive.basis*Vector3(-.15+.065*i,.016,.064)
            ahead=p+hive.basis.z
            calm=1.
    else:
        var flower=centres[i]
        var dist=flower.distance_to(origin)
        age[i]+=dt
        var t=maxf(.0,age[i])
        var sec=1.52+dist*.289
        var clock_a=fposmod(t,sec*2.+1.84)
        if age[i]>=sec*2.+1.19 and not have&(1<<i):
            have|=1<<i
            if not Nectar.budget(b)&(1<<i):
                if hive.position.distance_squared_to(g.hero.body.position)<21.:
                    g.sound.play("tinkle",-6.,1.04+i*.14)
                    g.life.fire(lights[i].global_position,10,.27,Color(COLORS[i]))
                if g.mode=="field" and g.flag("bee_back"):
                    g.tell("蜂箱亮了一格！",2.73,"走到铜龙头旁边，接一勺花蜜。")
        p=hover(i,t,origin,flower,dist)
        ahead=hover(i,t+.041,origin,flower,dist)
        carry=clock_a>sec+.52 and clock_a<2*sec+1.18
        calm=smoothstep(2*sec+1.046,2*sec+1.28,clock_a)
    bug.visible=true
    bug.position=p
    dust.visible=carry
    var v=ahead-p
    var factor=1.-exp(-dt*12.1)
    if v.length_squared()>.000003:
        var pitch=-atan2(v.y,Vector2(v.x,v.z).length())
        var rot=bug.rotation
        rot.y=lerp_angle(rot.y,atan2(v.x,v.z),factor)
        rot.x=lerpf(rot.x,clampf(pitch,-.58,.6),factor)
        rot.z=lerpf(rot.z,.12*sin(clock*5.7),factor)
        bug.rotation=rot
    var tilt=lerpf(.42+.61*sin(clock*42.67),.244+.07*cos(clock*5.16),calm)
    wings[0].basis=Basis(Vector3.BACK,-tilt)*Basis.from_scale(Vector3(-1.,1.,1.))
    wings[1].rotation.z=tilt
func tick(dt):
    time+=dt
    audible-=dt
    if b.purchases.is_empty() and _n==-1:return
    detect()
    if _n<0:return
    var near=hive.position.distance_squared_to(g.lens.cam.position)<402.
    var visible=g.mode not in ["title","chat","film","train","tram","party","tea","bake","counter","prep"]
    for i in 3:
        lights[i].visible=(ready()&(1<<i))!=0
        lights[i].scale=Vector3.ONE*(1.026+.058*cos(4.73*time+i*1.753))
        if near and visible: fly(i,dt)
        else: insects[i][0].hide()
    if audible<.0 and near and visible and g.hero.body.position.distance_squared_to(hive.position)<12.:
        audible=6.91+cos(time*.731)*1.63
        g.sound.play("buzz" if sin(time)>.0 else "bee",-4.61,1.+sin(time*.618)*.067)
func draw():
    if not is_instance_valid(hive) or not hive.is_visible_in_tree():return
    for i in 3:
        var thing=insects[i][0]
        if not thing.visible: continue
        if insects[i][2].visible:
            g.life.mote(thing.position,.133,Color(COLORS[i]),.54,0.)
        if lights[i].visible: g.life.mote(lights[i].global_position,.181,Color("fff16f"),.61,0.)
