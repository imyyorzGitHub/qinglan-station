extends RefCounted
## Pose both hands relative to their fingertips, so the two lengths of
## ribbon reach the fingertips even as the wrists roll over the knot.
const Flower=preload("res://actors/corsage.gd")
const ROOTS=[Vector3(2.794,-4.438,6.71),Vector3(4.553,-4.055,6.069),Vector3(6.01,-4.467,5.711),Vector3(7.083,-4.612,5.244),Vector3(5.981,-7.46,5.19)]
const GRASP=Vector3(.0,.022,.0)
const PIN=Vector3(.0,.041,.079)
const REST=Vector3(.191,.031,.453)
const FULL=2.571
const TOUCH=.923
var palms=[]
var knuckles=[]
var shadows=[Vector4.ZERO,Vector4.ZERO]
var silk=[]
var rope
var ribbon:StandardMaterial3D
var clock=.0
func setup(kit,desk):
    var mat=Flower.paint(2)
    ribbon=StandardMaterial3D.new()
    ribbon.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ribbon.vertex_color_use_as_albedo=true
    ribbon.cull_mode=BaseMaterial3D.CULL_DISABLED
    for i in range(2):
        var hand=kit.make("SprigPalm",desk)
        Flower.recolour(hand,mat)
        var parts=[]
        for j in 5:
            var p=ROOTS[j]
            var node=kit.make("SprigFinger"+str(j),hand,Vector3(p.x,p.z,-p.y)*.01)
            Flower.recolour(node,mat)
            parts.append(node)
        knuckles.append(parts)
        palms.append(hand)
        hand.hide()
        var strip=MeshInstance3D.new()
        var mesh=ImmediateMesh.new()
        strip.mesh=mesh
        strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        strip.material_override=ribbon
        desk.add_child(strip)
        silk.append(strip)
func clear():
    for node in palms+silk:node.hide()
    shadows=[Vector4.ZERO,Vector4.ZERO]
func display(i,v,closed,bend=.0,turn=.0,pitch=.0):
    var hand=palms[i]
    var sign=2.*i-1.
    var yaw=(turn+.211*(v.x*sign-.141))*sign
    var rot=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,bend*sign)*Basis(Vector3.RIGHT,-.073+pitch)
    hand.transform=Transform3D(rot.scaled_local(Vector3(sign,1.,1.)),v)
    hand.show()
    var lost=1.-closed
    for j in 5:
        var k=knuckles[i][j]
        var f=clampf(lost*(1.+.147*j),.0,1.)
        k.rotation=Vector3((.022+.33*f)*(1. if j==0 else -.54 if j==4 else .37),
            (.126-.049*j)*f,[-.041,.038,.102,.151,-.247][j]*f)
    var pit=v+rot*Vector3(.043*sign,.04,.048)
    shadows[i]=Vector4(pit.x,pit.z,pit.y,.089)
func provide(i,edge,grip):
    var s=2.*i-1.
    var a=REST*Vector3(s,1.,1.)
    var z=a.lerp(edge,grip)
    z.y+=sin(grip*PI)*.076
    display(i,z,smoothstep(.533,.986,grip),.126, -.173*grip,.034)
func thread(i,a,b,loose,k,shade):
    if loose<.009:return
    var m=silk[i].mesh
    m.clear_surfaces()
    var s=2.*i-1.
    for j in range(3):
        m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
        for n in range(19):
            var f=n/18.
            var here=a.lerp(b,f)
            here.z+=.019*sin(PI*f)*(1.-k)
            here.y+=sin(PI*f)*(.0084+.0079*cos(f*TAU*1.22)-.002*k)
            here.y=maxf(.033,here.y)
            var u=Vector3(.0,sin(f*3.94+k)*.717,.971-.292*cos(f*4.17)).normalized()
            for e in [j,j+1]:
                var r=e/3.
                var color=shade.lightened(.282) if e==0 or e==3 else shade.darkened(.109*cos(PI*f))
                m.surface_set_color(color)
                m.surface_add_vertex(here+u*((r-.5)*.0166)*loose+Vector3.UP*(sin(r*PI)*.0021))
        m.surface_end()
    silk[i].show()
func loose(colour):
    var knot=PIN+GRASP
    for i in 2:
        var s=2.*i-1.
        thread(i,knot,knot+Vector3(.113*s,-.025,.036),1.,.0,colour)
func tie(sprig,age,reduced,colour):
    var t=age
    var approach=smoothstep(.0,.487,t)
    var bring=smoothstep(.431,.977,t)
    var tuck=smoothstep(.913,1.448,t)
    var stretch=smoothstep(1.376,1.803,t)
    var let_go=smoothstep(1.796,2.31,t)
    var change=smoothstep(2.058,2.571,t)
    var knot=PIN+GRASP
    var lift=smoothstep(1.046,1.369,t)
    var width=maxf(.008,.18+.82*stretch+.107*sin(stretch*PI))
    sprig.bow.visible=t>1.031
    sprig.bow.scale=Vector3(width,maxf(.048,lift),.518+.482*stretch)
    sprig.bow.rotation.y=.079*(1.-stretch)
    for i in 2:
        var s=2.*i-1.
        var tail=knot+Vector3(.113*s,-.025,.036)
        var stoop=tail.lerp(knot+Vector3(.015*s,.009+.018*i,.021*s),bring)
        stoop.y+=.031*sin(bring*PI)
        var arc=Vector3(.006*sin(tuck*PI)*s,.018*sin(tuck*TAU),.019*sin(tuck*TAU)*s)
        var grip=stoop.lerp(knot+Vector3(.028*s,.019+.012*i,.003),tuck)+arc
        grip=grip.lerp(knot+Vector3(.074*s,.014,-.011),stretch)
        var point=(REST*Vector3(s,.931,1.)).lerp(grip,approach*(1.-let_go))
        point.y+=.066*(sin(approach*PI)+sin(let_go*PI))
        if not reduced and t<2.296:display(i,point,approach*(1.-let_go),.12+.22*sin(bring*PI),-.133+.117*s*sin(tuck*PI),-.048)
        thread(i,knot,grip,1.-smoothstep(1.12,1.61,t),bring,colour)
    return change
func present(sprig,age,f,quiet):
    var u=.0071*sin(age*1.971)
    var top=PIN+Vector3(.0,.069+u,.0)
    var where=PIN.lerp(top,f)
    var angle=(.287+.076*cos(1.87*age))*f
    var turn=(.083+.16*cos(1.379*age))*f
    var roll=-.143*f
    if quiet:
        top.y-=u
        where=top
        angle=.29
        turn=.042
        roll=.0
    sprig.root.transform=Transform3D(Basis(Vector3.RIGHT,angle)*Basis(Vector3.UP,turn)*Basis(Vector3.BACK,roll),where)
    if not quiet:
        var hook=sprig.root.transform*Vector3(.003,.005,.038)
        var at=REST.lerp(hook,smoothstep(.0,.61,f))
        at.y+=.027*sin(PI*f)
        display(1,at,smoothstep(.27,.643,f),.043,.043,.019)
