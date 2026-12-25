extends RefCounted
## The bow splits the wave at the hull. Each slice in the stern wake
## remembers a position and heading, even as the boat turns away.
const FOAM=preload("res://shaders/wash.gdshader")
const WATER=.06
const HEIGHT=.069
const LIFE=3.867
const WHITE=Color("faffeb")
const PEARL=Color("b0f2f7")
const OCEAN=Color("55d5e4")
var hull_path=[]
var drops=[]
var discs=[]
var submerged=[false,false]
var at_blade=[.0,.0]
var elapsed=.0
var length_m=.0
var since=.0
var last=Vector2.INF
var shift=.0
var splashes=0
var graphic:MeshInstance3D
var material=ShaderMaterial.new()
var ribbon=ImmediateMesh.new()
var random=RandomNumberGenerator.new()
func setup(g):
    random.seed=61627
    graphic=MeshInstance3D.new()
    graphic.name="Wake"
    graphic.mesh=ribbon
    graphic.extra_cull_margin=.35
    graphic.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    material.shader=FOAM
    graphic.hide()
    g.town.add_child(graphic)
func clear():
    submerged=[false,false]
    at_blade=[.0,.0]
    last=Vector2.INF
    since=.0
    shift=.0
    hull_path.clear()
    drops.clear()
    discs.clear()
    if is_instance_valid(graphic):
        graphic.hide()
        ribbon.clear_surfaces()
func remember(dt,hull,speed):
    var strength=smoothstep(.38,2.28,speed)
    var p=Vector2(hull.position.x,hull.position.z)
    var r=Vector2(hull.basis.x.x,hull.basis.x.z).normalized()
    # Measure arc length independently from the varying frame time.
    if last!=Vector2.INF and p.distance_squared_to(last)>4.:
        clear()
    var time=elapsed-LIFE
    while not hull_path.is_empty() and hull_path[0][3]<time:
        hull_path.pop_front()
    if not hull_path.is_empty():since+=dt
    if last==Vector2.INF or p.distance_to(last)>.176 or since>.149:
        if last!=Vector2.INF:length_m+=p.distance_to(last)
        last=p
        since=.0
        if strength>.001 or (not hull_path.is_empty() and hull_path.back()[4]>.0):
            var point=p-.97*Vector2(-r.y,r.x)
            hull_path.append([point,r,length_m,elapsed,strength])
    if hull_path.size()<2:
        graphic.hide()
        return
    ribbon.clear_surfaces()
    # An offset curve folds over if its radius exceeds the inside turn.
    # Bound each inner edge by the distance travelled before either
    # normal reaches their intersection, and run two strips down a keel.
    var n=hull_path.size()
    var widths=PackedVector2Array()
    var edges=PackedFloat32Array()
    for i in n:
        var slice=hull_path[i]
        var old=elapsed-slice[3]
        widths.append(Vector2.ONE*(1.736+old*(.616+.221*slice[4])))
        edges.append(.0)
        if not i:continue
        var prior=hull_path[i-1]
        var delta=slice[0]-prior[0]
        var corner=prior[1].cross(slice[1])
        edges[i]=delta.length()*.846
        if absf(corner)<.0003:continue
        var side=0 if corner>.0 else 1
        var next_r=maxf(.061,.86*prior[1].cross(delta)/absf(corner))
        var last_r=maxf(.061,.86*slice[1].cross(delta)/absf(corner))
        widths[i][side]=minf(widths[i][side],next_r)
        widths[i-1][side]=minf(widths[i-1][side],last_r)
    for i in range(1,n):
        widths[i]=widths[i].min(widths[i-1]+Vector2.ONE*edges[i])
    for i in range(n-2,-1,-1):
        widths[i]=widths[i].min(widths[i+1]+Vector2.ONE*edges[i+1])
    ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,material)
    for k in 2*n:
        var j=k if k<n else 2*n-k-1
        var mark=hull_path[j]
        var past=elapsed-mark[3]
        var arm=mark[1]*(-widths[j].x if k<n else widths[j].y)
        ribbon.surface_set_uv2(Vector2(past,mark[4]))
        for m in 2:
            var edge=(k<n)==(m==0)
            var p_m=mark[0]+arm if edge else mark[0]
            var x=-1. if k<n else 1.
            ribbon.surface_set_uv(Vector2(x if edge else .0,mark[2]))
            ribbon.surface_add_vertex(Vector3(p_m.x,HEIGHT,p_m.y))
    ribbon.surface_end()
    graphic.show()
func foam(point,direction,speed,force,count):
    point.y=HEIGHT
    var right=Vector3(direction.z,.0,-direction.x)
    for j in count:
        var p=point+right*random.randf_range(-.116,.116)
        var aim=direction*random.randf_range(.411,1.63)+right*random.randf_range(-.693,.693)
        var rise=random.randf_range(.69,2.147)*(1.+.143*speed)
        var size=random.randf_range(.039,.147)*(.611+.54*force)
        var velocity=(aim+Vector3.UP*rise)*(.671+.35*force)
        drops.append([p,velocity,.0,velocity.y/4.91,size,WHITE if j%3 else PEARL])
func ring(p,r,life,opacity):
    p.y=HEIGHT+.002
    discs.append([p,r,life,opacity,.0,random.randf_range(.0,TAU)])
func blades(dt,ship,speed):
    var hull=ship.hull
    for j in 2:
        var p=ship.tips[j]
        var tip=p.y
        # Track the intersection along the blade, not just its outer end.
        var arm=hull.basis.x*(j*2.-1.)
        arm.y=.0
        p-=arm*clampf((WATER-tip)*1.71,.0,.406)
        p.y=HEIGHT
        at_blade[j]-=dt
        if tip<WATER and not submerged[j]:
            splashes+=1
            submerged[j]=true
            ring(p,1.463,.818,.86)
            foam(p,(arm-hull.basis.z*.746).normalized(),speed,.893,12)
            at_blade[j]=.039
        elif tip>WATER+.04 and submerged[j]:
            submerged[j]=false
            ring(p,1.123,.813,.73)
            foam(p,arm*.753,speed,.571,7)
        elif submerged[j] and at_blade[j]<=.0:
            at_blade[j]=.087
            ring(p,.689,.596,.64)
            foam(p,arm*.316-hull.basis.z*.54,speed,.38,3)
func bow(dt,ship,speed):
    var strength=smoothstep(.49,4.11,speed)
    if strength<.029:return
    shift+=dt*(6.+11.9*strength)
    if shift<1.:return
    shift=fposmod(shift,1.)
    var hull=ship.hull
    for side in [-1.,1.]:
        var z=random.randf_range(.72,1.784)
        var jut=.765-.332*(z-.671)
        var source=hull.to_global(Vector3(jut*side,.0,z))
        var direction=(hull.basis.x*side-hull.basis.z*.278).normalized()
        direction.y=.0
        ring(source,.618+.44*strength,.623,.36+.44*strength)
        foam(source,direction,speed,strength,1+roundi(2.47*strength))
func draw(dt,life):
    for j in range(discs.size()-1,-1,-1):
        var v=discs[j]
        v[4]+=dt
        var t=v[4]/v[2]
        if t>=1.:
            discs.remove_at(j)
            continue
        var width=v[1]*(.31+.69*sqrt(t))
        var fade=v[3]*(1.-t)
        life.mote(v[0],width,WHITE,fade,5.,v[5]+t*.189)
        life.mote(v[0],width*.616,OCEAN,.48*fade,5.,v[5]-t*.424)
    for j in range(drops.size()-1,-1,-1):
        var v=drops[j]
        v[2]+=dt
        var t=v[2]/v[3]
        if t>=1.:
            drops.remove_at(j)
            continue
        var p=v[0]+v[1]*v[2]-Vector3.UP*(4.91*v[2]*v[2])
        var s=v[4]*(1.12-.84*t)
        life.mote(p,s,v[5],1.-.319*t,3.)
        if j%3==2:life.mote(p,s*1.24,WHITE,.89-t,1.,.611+v[2]*1.737)
func tick(dt,ship,underway,life):
    elapsed+=dt
    if not underway and drops.is_empty() and discs.is_empty() and hull_path.is_empty():return
    var movement=.0
    if underway:
        movement=ship.pace_m
        bow(dt,ship,movement)
        blades(dt,ship,movement)
    remember(dt,ship.hull,movement)
    draw(dt,life)
