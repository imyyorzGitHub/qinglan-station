extends RefCounted
## Lark. The blade and the grip are ends of the same spar. Each seated
## actor retains all her own bone lengths, hair, costume, eyes and feet.
const Grip=preload("res://actors/cradle.gd")
const MODEL=preload("res://assets/town/dinghy.glb")
const CANVAS=preload("res://shaders/canvas.gdshader")
const FOIL=Vector3(.0,1.86,.96)
const HELM=Vector3(.0,.0,-2.098)
const PIVOT=Vector3(.912,.608,.223)
const ROW=Vector3(.0,-.044,.477)
const SEAT=Vector3(-.294,.031,-1.148)
const BOW=Vector3(.0,.482,1.557)
const PIN=Vector3(-.74,.0,.0)
var hull
var pace_m=.0
var wash=preload("res://world/wash.gd").new()
var g
var captain
var pilot
var cat
var tiller
var boom
var sail
var pennant
var oars=[]
var sheets=[]
var sea_clock=.0
var last_angle=.0
var stand_by=.0
var swing=.0
var shoulder=.0
var catch=.0
var helm=.0
var luff=.0
var pressure=.0
var peek=.0
var peek_at=Vector3.ZERO
var following=.0
var watch_yaw=.0
var tips=[Vector3.ZERO,Vector3.ZERO]
var grips=[Vector3.ZERO,Vector3.ZERO]
var tiller_tip=Vector3.ZERO
var aboard=false
var before=[]
var kept=[]
var family=[]
func setup(game):
    g=game
    wash.setup(g)
    captain=g.crowd.where("lan")
    pilot=g.hero.body
    cat=g.pets
    family=[pilot,captain]
    var kit=g.town.kit
    kit.read(MODEL)
    hull=kit.make("Lark",g.town)
    hull.visible=false
    tiller=kit.make("Helm",hull,HELM)
    boom=kit.make("Boom",hull,FOIL)
    sail=kit.make("Lugsail",boom)
    pennant=kit.make("Burgee",hull,Vector3(.0,4.29,.96))
    for cloth in [sail,pennant]:
        var mesh=cloth.get_child(0)
        var mat=ShaderMaterial.new()
        mat.shader=CANVAS
        mat.set_shader_parameter("linen",kit.A)
        mat.set_shader_parameter("swallow",preload("res://assets/textures/swallow.svg"))
        mat.set_shader_parameter("burgee",cloth==pennant)
        mesh.material_override=mat
        mesh.extra_cull_margin=1.6
        mesh.lod_bias=4.17
        sheets.append(mat)
    for s in [-1.,1.]:
        var pin=kit.make("Rowlock",hull,PIVOT*Vector3(s,1.,1.))
        var stick=kit.make("Oar",pin)
        oars.append([s,pin,stick])
func secure():
    if aboard:return
    aboard=true
    peek=.0
    following=.0
    watch_yaw=.0
    wash.clear()
    before=[g.crowd.people.lan.strolling,cat.hugged,cat.cat.transform,cat.waiting]
    kept.clear()
    for who in family:
        kept.append([who.transform,who.target,who.visible,who.terrain,who.talk,who.hat_angle,who.paused,who.smile_override])
        who.talk=false
        who.terrain=null
        who.paused=false
        who.hat_angle=.0
        who.visible=true
        who.seated=true
        who.sit_blend=1.
        who.pose("",.05)
    if g.book.cat_friend:
        cat.hugged=true
        cat.cat.visible=true
    g.crowd.people.lan.strolling=true
func cast_off():
    if not aboard:return
    for j in 2:
        var who=family[j]
        var data=kept[j]
        who.transform=data[0]
        who.target=data[1]
        who.visible=data[2]
        who.terrain=data[3]
        who.talk=data[4]
        who.hat_angle=data[5]
        who.paused=data[6]
        who.smile_override=data[7]
        who.tea_lean=.0
        who.tea_reach=.0
        who.seated=false
        who.sit_blend=.0
    g.crowd.people.lan.strolling=before[0]
    cat.hugged=before[1]
    cat.cat.transform=before[2]
    cat.waiting=before[3]
    kept.clear()
    before.clear()
    aboard=false
func clock(dt,center:Vector2,yaw,pace,turn,wind,fill,trim,reef,rowing,cycle,lashed):
    pace_m=pace
    sea_clock+=dt
    var t=sea_clock
    var motion=.483 if g.prefs.reduced else 1.
    var wave=.031*sin(2.12*t+.46*center.y)+.016*cos(3.3*t+.371*center.x)
    var dip=.014*sin(1.6*t+.56*center.y)+.009*cos(3.13*t+.27*center.y)
    var throw=.023*sin(1.74*t+.48*center.x)+.014*cos(t*2.9+center.y*.415)
    var effort=TAU*cycle
    # The boat rises slightly on the bow when making way. A sculling
    # stroke moves the centre of gravity aft just as the oars catch.
    dip+=.033*cos(effort)*rowing-.008*pace
    throw+=-.109*fill-.021*pace*turn
    hull.position=Vector3(center.x,.069+wave*motion,center.y)
    hull.rotation=Vector3(dip*motion,yaw,throw*motion)
    g.land.sea_mat.set_shader_parameter("lark",Vector4(center.x,center.y,yaw,pace))
    g.land.sea_mat.set_shader_parameter("mainsail",Vector2(yaw+trim,reef))
    boom.rotation.y=trim
    last_angle=yaw
    pennant.rotation.y=wind+PI-yaw+.13*sin(t*4.1)
    pressure=fill
    luff=(1.-absf(fill))*.846*reef
    for mat in sheets:
        mat.set_shader_parameter("cloth",Vector4(t,pressure,luff,reef))
    helm=turn*.165
    tiller.rotation.y=helm
    tiller_tip=tiller.to_global(Vector3(.0,.711,1.116))
    # Power stroke over 42 percent of the cycle, with the elbows
    # leading the wrist on recovery and the blade clearing the waves.
    var k=smoothstep(.019,.438,cycle)-smoothstep(.498,1.,cycle)
    catch=smoothstep(.0,.116,cycle)-smoothstep(.357,.54,cycle)
    shoulder=(.415-.764*k)*rowing
    swing=lerpf(.0,lerpf(-.258,.162,k),rowing)
    var pitch=lerpf(.209,.172+.279*catch,rowing)
    var twist=(1.-catch*rowing)*1.48
    for j in 2:
        var info=oars[j]
        var side=info[0]
        info[1].rotation.y=side*lerpf(swing,1.497,lashed)
        # The oarlock moves with the gunwale but the sea does not.
        var dip_tip=pitch+side*1.51*hull.rotation.z+wave*.517*motion
        dip_tip+=.034*catch*rowing
        var level=lerpf(clampf(dip_tip,.046,.568),.011,lashed)
        info[2].basis=Basis(Vector3.BACK,-side*level)*Basis(Vector3.RIGHT,twist*side)*Basis(Vector3.UP,PI if side<.0 else .0)
        tips[j]=info[2].to_global(Vector3(1.704,.0,.0))
        grips[j]=info[2].to_global(Vector3(-.738,.0,.0))
func serve(dt,turn,pace,rowing,stage=1.,boarding=false):
    var t=sea_clock
    var half=.5 if g.prefs.reduced else 1.
    var roll=hull.rotation.z
    var lark=hull.global_transform
    var direction=Basis(Vector3.UP,PI)
    var gentle=clampf(.07*pace,.0,.57)
    if peek>0.:peek=maxf(.0,peek-dt)
    following=lerpf(following,1. if peek>.0 else .0,1.-exp(-dt*7.93))
    if peek>.0:
        var point=hull.to_local(peek_at)-BOW
        var angle=atan2(point.x,point.z)
        watch_yaw=lerpf(watch_yaw,clampf(angle,-1.32,1.32),1.-exp(-dt*6.14))
    # Mother's chest follows the stroke. She looks up at the helmsman.
    captain.transform=Transform3D(lark.basis*direction*Basis(Vector3.BACK,roll*.58),lark*ROW).scaled_local(Vector3.ONE*1.167)
    captain.tea_lean=shoulder*.85+.087
    captain.tea_reach=.122*shoulder
    captain.target=peek_at if peek>.0 else lark*Vector3(SEAT.x+.383*sin(t*.84),1.27,SEAT.z)
    captain.smile_override=lerpf(.714+.286*sin(t*1.19),.563,following)
    captain.tick(dt,.0)
    for j in 2:
        var side=-oars[j][0]
        var aim=Basis(Vector3.UP,-side*swing)
        hold(captain,side,grips[j],aim*Basis(Vector3.BACK,PI)*(Grip.LEFT if side>0. else Grip.RIGHT),Vector3(.78*side,-.649,-.413),stage)
    if boarding:return
    # The tiller has a long arm. She counterbalances it with her right
    # hand on the thwart and looks forward of the turn.
    var balance=-.159*roll+turn*.071
    var lean=.06+smoothstep(.1,.75,absf(turn))*.079
    pilot.transform=Transform3D(lark.basis*Basis(Vector3.BACK,-roll*.61-balance)*Basis(Vector3.UP,.071+.131*turn),
        lark*SEAT)
    pilot.target=peek_at if peek>.0 else lark*Vector3(3.17*turn+1.4*sin(.54*t),1.21+sin(t*.86),4.8)
    pilot.tea_lean=lean
    pilot.tea_reach=.036
    pilot.hat_angle=-half*gentle*.32
    pilot.smile_override=lerpf(.366+.429*smoothstep(.4,.94,sin(t*1.14))+.265*gentle,.54,following)
    pilot.tick(dt,.0)
    steady(stage)
func steady(stage):
    var lark=hull.global_transform
    var over=Basis(Vector3.BACK,.316*PI)*Grip.LEFT
    hold(pilot,1.,tiller_tip,over,Vector3(.7,-1.,-.539),stage)
    hold(pilot,-1.,lark*Vector3(-.559,.611,-1.058),Basis(Vector3.BACK,-2.877)*Grip.RIGHT,Vector3(-.376,.0,-.7),stage)
func hold(who,s,goal:Vector3,fingers:Basis,pole,k):
    var felt=Vector3(-.028*s,-.051,.009)
    var wrist=who.to_local(goal)-fingers*felt
    Grip.solve(who,s,wrist,fingers,pole,k)
func kitten(dt,pace,turn):
    if not g.book.cat_friend:return
    var t=sea_clock
    var a=sin(t*.96)
    var lean=hull.rotation.z
    cat.cat.transform=hull.global_transform*Transform3D(Basis(Vector3.UP,a*.338+turn*.13)*Basis(Vector3.BACK,-lean*.686),BOW)
    cat.back.position.y=.207+.0033*sin(t*2.97)
    cat.back.rotation=Vector3(-.041+.031*sin(t*2.17),.0,.0)
    var swivel=watch_yaw-cat.cat.rotation.y+hull.rotation.y
    var track_turn=lerp_angle(.31*cos(t*.91)+turn*.47,clampf(wrapf(swivel,-PI,PI),-1.03,1.03),following)
    cat.face.rotation=Vector3(-.053+.141*cos(t*1.85),track_turn,-.097*a+.157*following)
    cat.tail.rotation=Vector3(.224+.169*cos(t*2.37)-.04*pace,.682*sin(t*2.17),.39*cos(t*1.77))
    cat.mien.desire=.0
    cat.mien.love=.0
    cat.mien.fleck=.73*following
    cat.mien.attention=Vector3.INF
    for j in cat.ears.size():cat.ears[j].rotation.z=(1. if j==0 else -1.)*(.034+.203*pow(maxf(.0,sin(t*4.17+j*1.3)),9.))
    for j in cat.feet.size():
        cat.feet[j].rotation.x=.0
        cat.feet[j].position.y=.206 if j%2==0 else .21
