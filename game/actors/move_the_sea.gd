extends RefCounted
## Mr Gu makes room for a fifth passenger. One sheet, one brush and a
## shared coordinate frame from the first stroke to the last photograph.
const Seats=preload("res://systems/four_seats.gd")
const Pen=preload("res://actors/penmanship.gd")
const Arm=preload("res://actors/cradle.gd")
const BOOK="res://assets/props/sea_book.glb"
const ART="res://assets/souvenirs/move_the_sea.png"
const PAPER=Vector2(.297,.198)
const PIN=Vector3(.0,-.0001,.00011)
const PAINTER=2
const TURN=11.731
const KEEP="gu:the_sea"
const WRITE=Vector3(1.18115,-.06838,-2.46138)
const SUPPORT=Vector3(-.84828,1.4783,1.62241)
const PIVOT=Vector3(.007,.873,.364)
const GIFT=Vector3(.006,.877,.384)
const TRAY=Vector3(-.0234,-.039,.007)
const PAGE=Basis(Vector3.LEFT,Vector3.BACK,Vector3.UP)
const CLASP=Vector3(-.19390851,-.00740323,-.0168352)
var active=false
var close=false
var pad
var brush
var paper
var mount
var pen=Pen.new()
var clock=.0
var reveal=.0
var wave=.0
var level=Basis.IDENTITY
var unwind=.0
var lower=.0
var stand=.0
var rest=Transform3D.IDENTITY
var seat=Transform3D.IDENTITY
var painter
var finger=-1
var angles=Vector2.ZERO
var yaw=Vector2.ZERO
var contact=.0
var holding=.0
var bristles=.0
var margin=INF
var extension=Vector2.ZERO
var spin=Vector2.ZERO
var near=.047
var quiet=false
var placed=false

var shelf

func make_pad(t,parent):
    active=true
    var kit=t.g.town.kit
    if not kit.parts.has("QuayPad"):kit.read(BOOK)
    mount=Node3D.new()
    mount.name="MovingTheSea"
    parent.add_child(mount)
    pad=kit.make("QuayPad",mount)
    pad.rotation.x=PI*.5
    paper=MeshInstance3D.new()
    var sheet=QuadMesh.new()
    sheet.size=PAPER
    var art=StandardMaterial3D.new()
    art.albedo_texture=load(ART)
    art.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    art.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    paper.mesh=sheet
    paper.material_override=art
    paper.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mount.add_child(paper)
    paper.position=PIN
    quiet=t.g.prefs.reduced
    near=t.g.lens.cam.near
    yaw=Vector2.ZERO
    angles=Vector2.ZERO
    finger=-1
    close=false
    placed=false

func start(t):
    if active or not Seats.invited(t):return
    make_pad(t,t.car.root)
    brush=t.g.town.kit.make("QuayBrush",t.car.root)
    painter=t.people[PAINTER]
    pen.a=painter.body
    pen.write=Pen.axis(WRITE)
    pen.support=Pen.axis(SUPPORT)
    clock=.0
    extension=Vector2.ZERO
    spin=Vector2.ZERO
    reveal=.0
    wave=.0
    contact=.0
    holding=.0
    bristles=.0
    margin=INF
    stage(t,.0)
    hands(t,.0)

func finish(t):
    if not active:return
    if close:
        t.g.moments.iris.release()
        t.g.lens.cam.near=near
    close=false
    finger=-1
    active=false
    for part in [mount,brush,shelf]:
        if is_instance_valid(part):part.queue_free()
    shelf=null
    brush=null
    mount=null
    pad=null
    paper=null
    painter=null
    pen.a=null

static func glide(a,b,v):
    var u=clampf((v-a)/(b-a),.0,1.)
    return u*u*u*(10.+u*(-15.+6.*u))
static func pulse(a,b,c,d,x):
    return glide(a,b,x)*(1.-glide(c,d,x))

func stage(t,dt):
    if not active:return
    var former=clock
    clock+=dt
    quiet=t.g.prefs.reduced
    lower=glide(TURN-.657,TURN+.176,clock)
    unwind=glide(TURN+.014,TURN+1.013,clock)
    stand=glide(TURN+.895,TURN+1.856,clock)
    reveal=stand
    wave=pulse(4.372,5.437,8.762,10.135,clock)
    var alert=.229 if quiet else 1.
    var tip=.0 if quiet else .006*sin(clock*2.98)
    var pitch=.541+.051*alert*sin(clock*1.831)-.126*wave
    var rock=.027*alert*sin(2.113*clock)+.026*wave
    var high=PIVOT+Vector3(.017*wave,-.034*wave,.0)
    rest=Transform3D(Basis(Vector3.RIGHT,-pitch)*PAGE*Basis(Vector3.BACK,rock),high+Vector3.UP*tip)
    # Level the book first and slide the palm underneath. The cover
    # turns on the open hand before the thumb raises the far edge.
    level=Basis(Vector3.RIGHT,-pitch*(1.-lower))
    var at=high.lerp(Vector3(.032,.837,.361),lower).lerp(GIFT,stand)
    at+=Vector3(.009*sin(unwind*PI),.037*sin(stand*PI)+tip,.013*sin(stand*PI))
    var tilt=Basis(Vector3.RIGHT,-.117+tip)*Basis(Vector3.UP,.134+.034*alert*sin(1.7*clock))*Basis(Vector3.BACK,-.046+.021*alert*cos(2.494*clock))
    var facing=level*PAGE*Basis(Vector3.BACK,rock*(1.-lower)-PI*unwind)
    seat=Transform3D(facing.slerp(tilt,stand),at)
    if former<TURN and clock>=TURN:t.g.sound.play("notepaper",-4.33,.921)
    if reveal>=.994 and not placed:
        placed=true
        t.g.sound.play("letter",-4.851,1.223)

func passenger(t,j,dt,look,speaking,delight):
    var i=j.i
    var who=j.body
    var old=who.reply_pose
    var k=1. if not quiet else .446
    var f=clock
    var smile=.0
    var pose=Vector4.ZERO
    var lean=.0
    var forward=.0
    var bow=pulse(3.768,5.747,10.572,13.52,f)
    if i==PAINTER:
        var thought=pulse(.313,1.138,3.821,5.274,f)
        var study=(.81-.74*thought)*(1.-reveal)
        if study>.11:
            var mark=who.to_global(PIVOT)
            look=mark if look==Vector3.ZERO else look.lerp(mark,study)
        elif reveal>.0:look=t.g.lens.cam.global_position
        lean=.072+.113*wave-.047*reveal
        pose=Vector4(.16*study,-.074*wave,.091*wave-.037*reveal,.0)
        forward=.017+.04*wave
    elif i==6:
        var hurry=pulse(4.556,5.367,6.227,7.36,f)
        var enter=pulse(4.672,5.803,13.524,16.56,f)
        var joy=pulse(10.777,11.66,12.916,14.663,f)
        pose=Vector4(-.125*enter-.087*hurry+.063*joy*cos(11.67*f),-.114*enter,.167*enter+.143*hurry-.06*joy,.0)
        lean=.387*enter+.143*hurry+.061*joy
        forward=.136*enter
        smile=.664*joy+.178*enter
        if enter>.0:look=t.people[2].body.to_global(PIVOT)
    elif i==0:
        var calling=pulse(3.282,4.013,5.754,6.711,f)
        pose=Vector4(.047*calling*sin(f*10.34),.191*calling,-.134*calling,.0)
        lean=.172*calling+.079*bow
        forward=.061*calling
        if calling>.023:look=t.people[6].body.position+Vector3.UP
    elif i==3:
        var mum=pulse(5.136,6.484,8.087,9.626,f)
        pose=Vector4(.057*mum*cos(f*6.433),.032*mum,-.163*mum,.0)
        lean=.143*mum
        smile=.42*mum
        if mum>.0:look=t.people[6].body.position+Vector3.UP
    elif i==4:
        var along=pulse(4.069,4.911,8.654,9.671,f)
        pose=Vector4(.032*along,.098*along,-.113*along,.0)
        smile=.32*along
        lean=-.123*along
        forward=-.034*along
    if i!=6 and reveal>.0 and i!=PAINTER:look=painter.body.to_global(seat.origin)
    var grin=pulse(12.841+i*.061,13.652+i*.079,15.231,16.766,f)
    if delight>.4:look=t.g.lens.cam.global_position
    who.reply_pose=pose*k
    j.ridden(dt,look,speaking,lean*k,forward*k,maxf(delight,maxf(.879*grin,smile)))
    who.reply_pose=old

func hands(t,dt):
    if not active:return
    var a=pen.a
    mount.global_transform=a.global_transform*seat
    var retreat=glide(TURN-.681,TURN+.149,clock)
    var coat=pulse(1.217,2.883,4.061,5.135,clock)
    var v=clock
    var s=.34 if quiet else 1.
    var cr=Vector3(.099+.0147*s*cos(v*5.231),-.019+.029*s*sin(v*2.276),.0)
    cr.x+=.013*s*sin(13.483*v)
    cr.y+=.0051*s*cos(11.991*v)
    var touch=smoothstep(.661,.927,sin(4.61*v))
    var lift=.042*coat+.0041*touch
    var n=PIN+cr+Vector3.BACK*(lift+.00031)
    var spin=Basis(Vector3.BACK,-.394-.236*coat+.127*s*sin(v*5.372))
    var place=rest*n
    var hand=rest.basis*spin*pen.write
    var goal=rest.basis*spin*Pen.SHAFT
    var invitation=pulse(TURN-.12,TURN+.33,TURN+.491,TURN+1.317,clock)
    var land=Vector3(-.201,.871+.019*cos(v*3.187)*s,.393)
    land+=Vector3(.112,-.031,-.117)*invitation
    var final=Vector3(-.491,.817,-.289).normalized()
    var swivel=Basis(Quaternion(goal.normalized(),final))
    var turn=Basis.IDENTITY.slerp(swivel,retreat)
    var shaft=(turn*goal).normalized()
    var graphite=place.lerp(land,retreat)
    graphite+=Vector3(-.074,.061,.013)*sin(retreat*PI)
    var bend=Basis(Quaternion(Vector3.UP,shaft))
    brush.global_transform=a.global_transform*Transform3D(bend,graphite)
    pen.fingers(1.)
    var right=graphite+turn*(rest.basis*spin*Pen.TRIPOD)
    Arm.solve(a,-1.,right,turn*hand,Pen.POLE,1.)
    var slip=a.bone("HandR")*(pen.write.inverse()*(-Pen.TRIPOD))
    contact=maxf(contact,slip.distance_to(graphite))
    if retreat<=.0:
        var dr=absf((seat.affine_inverse()*graphite).z)
        bristles=maxf(bristles,absf(dr-lift))
    # While the brass spine is horizontal, the splayed fingers carry
    # its full width. Let them curl again over the bottom edge.
    var release=glide(TURN-.701,TURN-.322,clock)
    var push=glide(.0,.772,stand)
    a.fingers(1.,"L",.531*(1.-release)+.047*release+.617*push,.053)
    var thumb=Vector3(-.441,-.487,-.35).lerp(Vector3(-.126,-.086,-.137),release).lerp(Vector3(.046,-.333,-.119),push)
    var nick=Vector3(.141,-.688,-.454).lerp(Vector3(.01,.0,.087),release).lerp(Vector3(.137,-.231,-.163),push)
    a.rot("ThumbL",thumb.x,thumb.y,thumb.z)
    a.rot("ThumbTipL",nick.x,nick.y,nick.z)
    var slide=glide(.0,.997,lower)
    var heel=rest*(CLASP+pen.support*TRAY)
    var palm=rest.basis*pen.support
    var rim=seat*Vector3(.059,-.110,-.007)
    var ring=seat.origin+level*Vector3(.034,-.013,-.017)
    var angle=lerpf(-.801,-.345,stand)
    var tray=Basis(Vector3.UP,angle)*Arm.LEFT
    var to=heel.lerp(ring,slide).lerp(rim,stand)
    var brace=palm.slerp(level*tray,lower)
    var left=to-brace*TRAY
    Arm.solve(a,1.,left,brace,Vector3(.99,-.83,-.467),1.)
    holding=maxf(holding,(a.bone("HandL")*TRAY).distance_to(to))
    angles_test(a)
    for side in [-1.,1.]:
        for x in [-1.,1.]:
            var corner=mount.to_global(Vector3(.168*x,side*.118,.0))
            margin=minf(margin,corner.y-t.car.world(Vector3(.0,1.254,.0)).y)

func angles_test(a):
    for i in 2:
        var k="R" if i==0 else "L"
        var fore=a.bone("Fore"+k)
        var hand=a.bone("Hand"+k)
        var b=hand.origin-fore.origin
        var aim=hand.basis*a.sk.get_bone_rest(a.index["Hand"+k]).origin
        spin[i]=rad_to_deg(b.angle_to(aim))
        extension[i]=maxf(extension[i],spin[i])
