extends RefCounted
## The luminous rake keeps knots in world space, outliving the tail-beat.
## Both this file and the vertex shader use the same bending function.
const BRUSH=preload("res://assets/textures/ochre.png")
const SHADER=preload("res://shaders/shoal.gdshader")
const SALT=Color("97fff6")
const SUN=Color("ffcf72")
const BEAD=Color("ffefbd")
const SPAN=1.617
var path=[[],[],[],[]]
var mesh=ImmediateMesh.new()
var trace
var material
var t=.0
var last=-1.
var amount=.0
var reduced=false
var gap=.041
func setup(host,low=false,calm=false):
    t=.0
    last=-1.
    reduced=calm
    gap=.072 if low else .041
    material=ShaderMaterial.new()
    material.shader=SHADER
    material.set_shader_parameter("brush",BRUSH)
    trace=MeshInstance3D.new()
    host.add_child(trace)
    trace.name="TidalStream"
    trace.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    trace.mesh=mesh
    trace.material_override=material
    mesh.clear_surfaces()
    for strip in path:strip.clear()
func close():
    if trace:trace.queue_free()
    for strip in path:strip.clear()
    mesh.clear_surfaces()
    trace=null
    material=null
static func bend(d,phi):
    return smoothstep(.69,6.43,d)*(sin(phi-d*.415)*1.083+.114*sin(phi*2.-d*.574))
static func edge(i,q):
    var side=-1. if i%2==0 else 1.
    var phi=q.phase
    if i<2:
        var shoulder=Vector3(1.842*side,-.481,1.538)
        var tip=Vector3(5.801*side,.297,-1.829)
        var roll=-.091+.126*sin(phi*.51+.37*side)-.141*cos(phi-.87)*q.weight
        roll-=.225*q.weight*sin(.477*phi-.33)
        roll+=.187*side*q.bank
        var tilt=.031+sin(phi*.518-.39)*.145-q.bank*.176*side
        return shoulder+(tip-shoulder).rotated(Vector3.RIGHT,tilt).rotated(Vector3.BACK,roll*side)
    var d=6.854
    var a=atan((bend(d+.028,phi)-bend(d-.028,phi))*17.85714*q.weight)
    var x=side*3.409+q.bank*.661+.101*sin(phi*.526-1.716)
    var y=.261*cos(a)+q.weight*bend(d,phi)
    y+=.983*q.weight*.465*sin(phi-3.281)-.22*.983*q.bank*side
    return Vector3(x,y,.261*sin(a)-d)
func tick(dt,r,q):
    t+=dt
    amount=smoothstep(.422,6.964,r.speed)*(.384 if reduced else 1.)
    var add=t-last>=gap
    for i in path.size():
        var p=path[i]
        var point=q.whale.to_global(edge(i,q))
        while p.size()>0 and p.front().x<t-SPAN:p.pop_front()
        if add:p.append(Vector4(t,point.x,point.y,point.z))
    if add:last=t
func draw(life,eye,q):
    mesh.clear_surfaces()
    if path[0].size()<2 or amount<.016:return
    mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in path.size():
        var p=path[i]
        var head=q.whale.to_global(edge(i,q))
        var dir=q.whale.global_basis.z
        var prev=head
        var last_left=head
        var last_right=head
        var last_opacity=.0
        var last_age=.0
        var value=1. if i>1 else .0
        var seed=1.13*i
        var every=0
        for j in range(p.size()-1,-1,-1):
            var m=p[j]
            var seconds=t-m.x
            var u=seconds/SPAN
            var tag=m.x*2.481+seed
            var next=Vector3(m.y,m.z,m.w)+u*Vector3(.11*cos(tag),.344+.116*sin(4.56*tag),.032*sin(tag))
            if next.distance_squared_to(prev)<.00001:continue
            var across=dir.cross(eye-next).normalized()
            dir=(prev-next).normalized()
            var width=(.138+.082*value)*(.342+amount)*(.69+.687*u)
            var up=next+across*width
            var down=next-across*width
            var op=(.463+.082*value)*amount*smoothstep(.0,.152,u)*(1.-smoothstep(.481,1.,u))
            vertex(last_left,last_age,.0,last_opacity,value)
            vertex(last_right,last_age,1.,last_opacity,value)
            vertex(up,u,.0,op,value)
            vertex(up,u,.0,op,value)
            vertex(last_right,last_age,1.,last_opacity,value)
            vertex(down,u,1.,op,value)
            if int(m.x*86.+i)%3==1 and every<11:
                var at=next+across*(width*(.43+2.41*u)*sin(m.x*81.96+i))
                var turn=.613+.381*cos(tag*32.-t*2.38)
                var sparkle=SUN if i>1 else SALT
                life.mote(at,.076+turn*.18,sparkle,op*2.02,1.,tag+.273*t)
                every+=1
            last_left=up
            last_right=down
            last_age=u
            last_opacity=op
            prev=next
    mesh.surface_end()
func vertex(point,u,v,alpha,pigment):
    mesh.surface_set_color(Color(pigment,.0,.0,alpha))
    mesh.surface_set_uv(Vector2(u,v))
    mesh.surface_add_vertex(point)
