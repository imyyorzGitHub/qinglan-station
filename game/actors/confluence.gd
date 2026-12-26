extends RefCounted
## Inside the soda wagon a steamship telegraph drives two spring pans.
## The six sample cups are a key to the doses, not a second bill. The
## calibrated cylinders behind the pans always show the actual order.
const Scope=preload("res://assets/props/confluence.glb")
const OpenGlass=preload("res://shaders/tumbler.gdshader")
const Hands=preload("res://actors/press_bar.gd")
const Valve=preload("res://systems/coupler.gd")
const Syrup=Valve.Syrup
const PLACE=Vector3(.0,.882,.758)
const HINGE=Vector3(.0,.0699,.0)
const GRIP=Vector3(.0,.17,.14)
const EYE=Vector3(0.,2.276,2.055)
const AIM=Vector3(0.,1.033,.704)
const FOV=31.6
const HALF=.4
const EMPTY=96.
const LOCK=.672
const RETRACT=.354
const ARC=.656
const CENTRE=Vector3(.0,.079,-.013)
var a
var g
var drawer
var lever
var fingers=[]
var hand
var pans=[]
var names=[]
var at_work=[]
var bubbles=[]
var drops=[]
var icing
var shadow
var drive=.0
var since=EMPTY
var acted=0
var shortage=false
var picked=-1
var magnet=.0
var latch=.0
var open_age=EMPTY
var toned=0
var quiet=false
var stamp=EMPTY
var closing=false
var back_age=.0
var places=[]

static func enamel(color1):
    var material=StandardMaterial3D.new()
    material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    material.albedo_color=Color(color1)
    return material

func point_mesh(owner,model,pigment=null):
    var part=MeshInstance3D.new()
    part.mesh=model
    part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if pigment:part.material_override=pigment
    owner.add_child(part)
    return part

func prepare(f):
    if drawer:return
    a=f
    g=a.g
    if not a.kit.parts.has("Telegraph"):a.kit.read(Scope)
    if not a.kit.parts.has("FizzyBottle"):a.kit.read(Hands.Press)
    drawer=a.piece("Telegraph",a.root,PLACE)
    for i in 2:
        var pan=a.piece("LemonScale",drawer,CENTRE+Vector3.RIGHT*HALF*(i*2.-1.))
        pans.append(pan)
        var label=a.line(pan,"",Vector3(.0,.0267,.243),.04,"633626")
        label.rotation.x=-.774
        names.append(label)
    lever=a.piece("TelegraphLever",drawer,HINGE)
    hand=a.piece("PumpPalm",drawer)
    var skin=a.Pigment.paint(2)
    a.Pigment.recolour(hand,skin)
    for k in 5:
        var digit=a.piece("PumpKnuckle"+str(k),hand,Hands.KNUCKLES[k]*.01)
        a.Pigment.recolour(digit,skin)
        fingers.append(digit)
    icing=CylinderMesh.new()
    icing.top_radius=1.
    icing.bottom_radius=1.
    icing.height=.0032
    icing.radial_segments=28
    icing.rings=1
    shadow=enamel("0c3939")
    # Arcs of aerated water trace the direction of each exchange.
    var bead=SphereMesh.new()
    bead.radius=1.
    bead.height=2.
    bead.radial_segments=10
    bead.rings=5
    var paint=[enamel("ffcf18"),enamel("ff8320"),enamel("fffcd6")]
    for j in 4:
        var b=Node3D.new()
        drawer.add_child(b)
        a.piece("CitrusJet",b)
        a.piece("NectarJet",b)
        drops.append(b)
        for k in 4:
            bubbles.append(point_mesh(drawer,bead,paint[2 if k%2==0 else j%2]))
    drawer.hide()

func cup(owner,k,slot,p):
    var here=Node3D.new()
    owner.add_child(here)
    here.position=p
    var mat
    var disc
    var ice
    var mark=point_mesh(here,icing,shadow)
    mark.position.y=.0021
    mark.scale=Vector3(.068,1.,.071)
    var garnish=a.piece("TelegraphTaste"+str(k),here)
    if k<4:
        var cup1=a.piece("TelegraphGlass",here)
        mat=ShaderMaterial.new()
        mat.shader=OpenGlass
        var dye=Color(a.GLOW[k])
        var sun=Color(a.HALO[k])
        mat.set_shader_parameter("syrup",Vector3(dye.r,dye.g,dye.b))
        mat.set_shader_parameter("glow",Vector3(sun.r,sun.g,sun.b))
        mat.set_shader_parameter("seed",.76+3.19*slot)
        for part in cup1.get_children():
            if part is MeshInstance3D and part.name=="Glass":part.material_override=mat
        ice=a.piece("TelegraphIce",here)
        disc=point_mesh(here,icing,enamel(a.HALO[k]))
    return {"root":here,"wall":mat,"top":disc,"ice":ice,"k":k,"anchor":p,"slot":slot,"cover":garnish}

func lay(link,restore=false):
    for row in at_work:
        for v in row:v.root.queue_free()
    at_work.clear()
    places.clear()
    for i in 2:
        var drinks=link.sides[i]
        var label=link.caption(i)
        names[i].text=label
        names[i].pixel_size=minf(.042,.338/maxf(1.,names[i].font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,96).x/96.))/96.
        var group=[]
        for j in drinks.size():
            var p=Vector3.ZERO
            if drinks.size()==2:p=Vector3((j-.5)*.171,0.,.004)
            if drinks.size()==3:p=Vector3((j-1.)*.143,.0,.053 if j==1 else -.026)
            var v=cup(pans[i],drinks[j],j,p)
            var axis=1. if drinks.size()==3 and j==1 else 0.
            v.root.rotation.y=(.11-.22*i)+(.5*(drinks.size()-1)-j)*.186+axis*.125
            group.append(v)
        at_work.append(group)
        var run=[]
        for kind in 2:
            for v in group:
                for k in Syrup.BLENDS[v.k][kind]:run.append(Vector3(v.anchor.x,1. if v.k<4 else .0,kind))
        places.append(run)
    stamp=EMPTY if restore else .0
    since=EMPTY
    shortage=false
    drive=.0
    latch=.0

func begin(f,link):
    prepare(f)
    quiet=g.prefs.reduced
    open_age=.0
    closing=false
    lay(link,true)
    drawer.show()
    picked=-1
    g.lens.staging(a.where(EYE),a.where(AIM),FOV,.0 if quiet else .396)
    tick(.0)

func close():
    if not drawer:return
    drawer.hide()
    closing=false
    clear_pull()
    since=EMPTY

func withdraw():
    if g.prefs.reduced or open_age<.313:
        close()
        return
    closing=true
    back_age=.0
    since=EMPTY
    pour_between()
    latch=drive

func return_to_bank(dt):
    back_age+=dt
    if back_age>=RETRACT or g.prefs.reduced:
        close()
        return
    var t=back_age/RETRACT
    drive=latch*(1.-smoothstep(.0,.472,t))
    handle()
    drawer.position=PLACE-Vector3(.0,.349,.477)*smoothstep(.241,1.,t)
    for i in 2:
        for v in at_work[i]:dose(v,i,.0,EMPTY)

func clear_pull():
    picked=-1
    magnet=.0
    latch=.0

func try_turn(side,good):
    since=.0
    shortage=not good
    acted=side
    toned=0
    picked=-1
    magnet=.0
    latch=drive
    stamp=EMPTY
    if not good:
        g.sound.play("notch",-3.,.81)
        g.hands.controller.feel("nut")
    else:
        g.sound.play("cog1",-5.,.944+.066*side)
        g.hands.controller.feel("tap",.86)

func target(p):
    var cp=HINGE+lever.basis*GRIP
    var centre=a.on_screen(drawer.position+cp)
    var radius=a.on_screen(drawer.position+cp+Vector3.RIGHT*.109).distance_to(centre)
    if (p-centre).length()<radius*1.27:return 2
    for i in 2:
        var pos=drawer.position+pans[i].position+Vector3.UP*.071
        centre=a.on_screen(pos)
        radius=a.on_screen(pos+Vector3.RIGHT*.248).distance_to(centre)
        if absf(p.x-centre.x)<radius and absf(p.y-centre.y)<radius*1.18:return i
    return -1

func drag(delta):
    if picked!=2:return
    var amount=a.on_screen(PLACE+HINGE+GRIP+Vector3.RIGHT*.119).distance_to(a.on_screen(PLACE+HINGE+GRIP))
    magnet=clampf(delta/maxf(1.,amount),-1.,1.)

func tilt(t):
    if g.prefs.reduced:return .0
    if picked==2:return magnet
    var dir=2.*acted-1.
    if shortage:return latch*maxf(.0,1.-t*6.)+dir*.203*sin(t*33.)*exp(-t*6.4)
    var s=smoothstep(.071,.277,t)
    var r=smoothstep(.361,.651,t)
    var recoil=sin(maxf(.0,t-.589)*27.)*.067*exp(-maxf(.0,t-.589)*8.3)
    return lerpf(latch,dir,s)*(1.-r)-dir*recoil

func handle():
    lever.rotation.z=-drive*ARC
    var wrist=HINGE+lever.basis*GRIP
    var reaching=smoothstep(.161,.674,open_age)
    if quiet or picked==2 or since<LOCK:reaching=1.
    if closing:reaching=1.-smoothstep(.0,.584,back_age/RETRACT)
    var lift=1.-reaching
    var breath=.0 if quiet else .00094*sin(g.clock*2.036)
    hand.position=wrist+Vector3(.035*lift,.057*lift+breath,.376*lift)
    hand.rotation=Vector3(.256+.044*absf(drive)+.142*lift,-.103*drive,-drive*ARC)
    hand.visible=reaching>.003
    for j in 5:
        var opened=1.-smoothstep(.0,1.-j*.049,reaching)
        fingers[j].rotation.x=(.518 if j==4 else .751)*opened+.042*absf(drive)
        fingers[j].rotation.z=-.148*opened if j==4 else (.139-.099*j)*opened

func pour_between():
    # Launch each scoop from the cup that supplied it. A lemon slice
    # travels to a lemon slot even if the composition has three cups.
    var t=(since-.091)*2.228
    for j in 4:
        var w=t-.171*j
        var active=j<places[0].size() and w>.0 and w<1. and not quiet and not shortage
        drops[j].visible=active
        for k in 4:bubbles[j*4+k].visible=active
        if not active:continue
        var token=places[0][j].z
        var a1=places[1-acted][j]
        var b1=places[acted][j]
        var start=pans[1-acted].position+Vector3(a1.x,.104+.047*a1.y,.0)
        var end=pans[acted].position+Vector3(b1.x,.102+.047*b1.y,.0)
        var peak=.175+.056*(j%2)+.028*token
        var natural=1. if acted==0 else -1.
        drops[j].get_child(0).visible=token==0.
        drops[j].get_child(1).visible=token==1.
        drops[j].rotation=Vector3(.286*sin(TAU*w),.493*cos(PI*w),natural*(.812*sin(TAU*w) if token==0. else .942*cos(PI*w)))
        for k in 5:
            var f=clampf(w-.024*k,.0,1.)
            var target1=drops[j] if k==0 else bubbles[j*4+k-1]
            var arch=4.*f*(1.-f)
            var z=.017*arch*sin(f*PI*2.+j)
            var r=maxf(.0001,(1. if k==0 else .0103/sqrt(float(k)))*smoothstep(.0,.413,arch))
            target1.position=start.lerp(end,f)+Vector3(.0,peak*arch,z)
            target1.scale=Vector3(1.,1.-.107*cos(f*TAU),1.)*r

func dose(v,side,pulse,t):
    var source=side!=acted
    var micro=(t-v.slot*.043)
    var splash=smoothstep(.033,.203,micro)*(1.-smoothstep(.307,.594,micro))
    if not source:splash=smoothstep(.041,.362,micro)*(1.-smoothstep(.412,.62,micro))
    var wet=.89-.737*splash
    var slope=sin(t*22.181)*pulse*.103
    v.root.rotation.z=slope*.34
    var turn=1.-smoothstep(.0,.369,stamp)
    if quiet:turn=.0
    v.root.position=v.anchor+Vector3.UP*(.073*sin(turn*PI))
    var contraction=1.-.465*turn
    v.root.scale=Vector3.ONE*contraction
    if v.k>=4:
        var pass1=smoothstep(.0,.38,micro)*(1.-smoothstep(.357,.563,micro))
        v.root.rotation.x=-.49*pass1
        v.root.position.y+=.057*pass1
        return
    var y=.0151+.139*wet
    var r=.0509+y*.0781
    v.wall.set_shader_parameter("clock",.0 if quiet else g.clock)
    v.wall.set_shader_parameter("head",y)
    v.wall.set_shader_parameter("current",pulse)
    v.top.position.y=y
    v.top.rotation.z=slope*.713
    v.top.scale=Vector3(r,1.,r)
    v.ice.position.y=y+(.0 if quiet else .0016*sin(3.317*g.clock+.71*v.slot))
    v.ice.scale=Vector3.ONE*(.752+.232*wet)
    v.ice.rotation.z=slope*1.88
    v.ice.rotation.y=0. if quiet else .113*sin(.736*g.clock+v.slot)+pulse*.72
    if v.k==2:v.cover.position.y=-.051*splash

func tick(dt):
    quiet=g.prefs.reduced
    since+=dt
    open_age+=dt
    stamp+=dt
    var slider=1.-smoothstep(.0,.45,open_age) if not quiet else .0
    drawer.position=PLACE-Vector3(.0,.298*slider,.482*slider)
    drive=tilt(since)
    handle()
    var t=since
    if not shortage:
        if t>=.141 and toned==0 and t<1.4:
            g.sound.play("glug",-9.,1.41)
            toned=1
        if t>=.534 and toned==1 and t<1.4:
            g.hands.controller.feel("glass",1.058)
            g.sound.play("tinkle",-7.,1.22+acted*.079)
            if not quiet:g.life.fire(pans[acted].to_global(Vector3.UP*.161),8,.173,Color("fff1a7"))
            toned=2
    pour_between()
    if shortage or quiet:t=EMPTY
    var pulse=smoothstep(.0,.126,t)*(1.-smoothstep(.529,.874,t))
    for i in 2:
        var spring=sin(PI*smoothstep(.123,.754,t))*(1. if i==acted else -1.)
        var returning=.007*sin(1.537*t*PI*6.)*pulse
        pans[i].position.y=CENTRE.y-.014*spring+returning
        for v in at_work[i]:dose(v,i,pulse,t)
    a.shot(EYE,AIM,FOV)
