extends RefCounted
## A little leaf follows the water. Model the inlet of every socket. A
## water-filled elbow pointing the wrong way is different from a dry one.
const WATER=preload("res://shaders/aqueduct.gdshader")
const LENGTHS=[1.30831853,1.30831853,1.48]
const MOUTH=.74
const DEPTH=.287
const BEFORE=1.77
const SPEED=1.061
const R=.4
const DIR=[Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK,Vector3.LEFT]
var clock=.0
var feed:MeshInstance3D
var gutters=[]
var sheets=[]
var leaves=[]
var bubble=Vector3.ZERO
var outflow=[]
var cascade:MeshInstance3D
var falling:MeshInstance3D
var leak_at=Vector3.ZERO
var leak_to=Vector3.ZERO
var drop=.0
var spilt=.0
var beyond=false
var begins=[.0,.0,.0]
var depth=[.0,.0,.0]
var aim=[.0,.0,.0]
var reverse_flow=[false,false,false]
var open=0
var distance_down=.0
var head=.0
var pending=true
var last_signature=[]
var reached=false
static func through(turns,i):
    var start=posmod(int(turns[i]),4)
    var end=(start+(2 if i==2 else 1))%4
    var source=3 if i==1 else 0
    if source==start: return end
    return start if end==source else -1
static func along(i:int,t:float,s=.0):
    # Sweep on a 40 cm radius. Positive s is towards the inside wall.
    if i==2: return Vector3(s,DEPTH,-MOUTH+t*1.48)
    var distance=t*LENGTHS[0]
    if distance<=MOUTH-R: return Vector3(s,DEPTH,-MOUTH+distance)
    if distance>=LENGTHS[0]-MOUTH+R: return Vector3(MOUTH-(LENGTHS[0]-distance),DEPTH,-s)
    var a=(distance-MOUTH+R)/R
    return Vector3(R-(R-s)*cos(a),DEPTH,-R+(R-s)*sin(a))
static func point(i:int,t:float,width=.0):
    if i==-1: return Vector3(width,DEPTH+.019*(1.-t),-BEFORE-MOUTH+t*BEFORE)
    if i==-2: return Vector3(width*(1.017-.371*t),-t*t,t)
    return along(i,t,width)
func surface(parent,i):
    var mesh=MeshInstance3D.new()
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var along_count=34 if i<2 and i>=0 else 22
    var bands=10
    for j in along_count+1:
        var t=float(j)/along_count
        for k in bands+1:
            var q=float(k)/bands
            st.set_uv(Vector2(q,t))
            st.add_vertex(point(i,t,(q-.5)*(.481 if i<0 else .467)))
            if j>0 and k>0:
                var high=j*(bands+1)+k
                var low=high-bands-1
                for id in [high-1,high,low,low,low-1,high-1]: st.add_index(id)
    var m=ShaderMaterial.new()
    m.shader=WATER
    m.set_shader_parameter("grain",preload("res://assets/textures/meadow.png"))
    m.set_shader_parameter("path_length",LENGTHS[i] if i>=0 else BEFORE if i==-1 else 1.)
    m.set_shader_parameter("cold_start",1. if i==-1 else .0)
    m.set_shader_parameter("pouring",1. if i==-2 else .0)
    mesh.material_override=m
    mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mesh.mesh=st.commit()
    mesh.name="Current"
    parent.add_child(mesh)
    sheets.append(mesh)
    return mesh
func setup(race):
    feed=surface(race.body,-1)
    var length=BEFORE
    for i in 3:
        begins[i]=length
        var flow=surface(race.blocks[i],i)
        flow.material_override.set_shader_parameter("distance_in",length)
        gutters.append(flow)
        length+=LENGTHS[i]
    cascade=surface(race.body,-2)
    cascade.name="Cascade"
    cascade.position=Vector3(1.48,DEPTH,2.22)
    cascade.scale=Vector3(1.,1.216,.502)
    cascade.material_override.set_shader_parameter("distance_in",length)
    falling=surface(race.body,-2)
    falling.name="Spill"
    for i in 4:
        var leaf=race.town.kit.make("Sorrel",race.body)
        leaf.visible=false
        leaves.append(leaf)
func pipe(race):
    var blocked=race.hand_index if race.hand_active else race.rotating
    var map=[blocked,race.turns[0],race.turns[1],race.turns[2]]
    if map==last_signature:return
    last_signature=map
    outflow=[]
    open=0
    distance_down=BEFORE
    for i in 3:
        var end=through(race.turns,i)
        if i!=open or blocked==i or end<0:
            aim[i]=.0
            continue
        outflow.append(end)
        aim[i]=1.
        reverse_flow[i]=race.turns[i]!=race.INLETS[i]
        gutters[i].material_override.set_shader_parameter("upstream",float(reverse_flow[i]))
        distance_down+=LENGTHS[i]
        if end==race.OUTLETS[i]:open+=1
    reached=open==3
    head=distance_down
    var index=outflow.size()-1
    if reached:
        bubble=race.ROOT+cascade.position+Vector3(.0,-cascade.scale.y,cascade.scale.z)
        leak_to=Vector3.BACK
        drop=cascade.scale.y
        falling.hide()
        beyond=false
        return
    beyond=index>=0 and outflow[index]!=race.OUTLETS[index]
    leak_at=Vector3(.0,DEPTH,-MOUTH)
    leak_to=Vector3.BACK
    if index>=0:
        leak_to=DIR[outflow[index]]
        leak_at=race.CENTRES[index]+leak_to*MOUTH+Vector3.UP*DEPTH
    var range_m=.57 if beyond else .242
    var landing=race.ROOT+leak_at+leak_to*range_m
    drop=DEPTH-.116
    if beyond: drop=clampf(landing.y-race.town.land.floor_y(landing.x,landing.z),.174,1.891)
    spilt=range_m
    falling.position=leak_at
    falling.rotation.y=atan2(leak_to.x,leak_to.z)
    falling.scale=Vector3(.936,drop,range_m)
    falling.material_override.set_shader_parameter("distance_in",distance_down)
    bubble=landing-Vector3.UP*drop
    if index>=0 and depth[index]<.999: falling.hide()
func refresh(race):
    last_signature=[]
    pipe(race)
    for i in 3:
        depth[i]=aim[i]
    tick(race,.0)
func tick(race,dt):
    clock+=dt
    for m in sheets:
        if m.visible or pending: m.material_override.set_shader_parameter("age",clock)
    pending=false
    var can_fill=true
    head=BEFORE
    for i in 3:
        var on=aim[i]>.5 and can_fill
        depth[i]=move_toward(depth[i],1. if on else .0,dt*(3.617 if on else 7.116))
        can_fill=on and depth[i]>=1.
        if aim[i]>.5:
            head+=depth[i]*LENGTHS[i]
        var active=depth[i]>.008
        if active!=gutters[i].visible:
            gutters[i].visible=active
            pending=true
        if active:
            gutters[i].material_override.set_shader_parameter("supplied",depth[i])
            gutters[i].material_override.set_shader_parameter("age",clock)
    cascade.visible=reached and race.rush>.041
    if cascade.visible:
        cascade.material_override.set_shader_parameter("age",clock)
        cascade.material_override.set_shader_parameter("supplied",clampf((race.rush-.041)/.284,.0,1.))
    var spill=head>distance_down-.014 and not reached
    if falling.visible!=spill:
        falling.visible=spill
        pending=true
    if spill: falling.material_override.set_shader_parameter("age",clock)
    drift(race)
func path(race,d:float,s=.0):
    if d<=BEFORE: return point(-1,d/BEFORE,s)
    for i in outflow.size():
        var q=(d-begins[i])/LENGTHS[i]
        if q<=1.:
            var place=point(i,1.-q if reverse_flow[i] else q,-s if reverse_flow[i] else s)
            return race.CENTRES[i]+place.rotated(Vector3.UP,-race.turns[i]*PI*.5)
    var along_end=d-distance_down
    if not reached:
        var t=clampf(along_end/spilt,.0,1.)
        return leak_at+leak_to*along_end-Vector3.UP*(t*t*drop)+leak_to.rotated(Vector3.UP,PI*.5)*s
    var z=-16.36+along_end
    if along_end<cascade.scale.z:
        var ratio=along_end/cascade.scale.z
        return cascade.position+Vector3(s,-cascade.scale.y*ratio*ratio,along_end)
    return Vector3(-16.55+s+.14*sin(.63*z)*smoothstep(.5,.94,along_end),race.level(z)-.048,z)-race.ROOT
func drift(race):
    for i in leaves.size():
        var leaf=leaves[i]
        var t=fposmod(clock*SPEED+1.92*i+.718,7.68)
        var limit=distance_down+(.93 if reached else spilt)
        var size=smoothstep(.0,.171,t)*(1.-smoothstep(limit-.137,limit,t))
        if head<distance_down-.017 and t>head: size=.0
        if i==0 and reached and race.rush<3.61:
            size=maxf(.0,1.-smoothstep(2.77,3.29,race.rush))
            var downhill=maxf(.0,race.rush-.71)
            var accelerated=downhill-.169*(1.-exp(-downhill*5.917))
            t=distance_down-.96+race.rush*2.076+accelerated*2.961
        leaf.visible=size>.018
        if not leaf.visible: continue
        var ripple=sin(3.117*clock+i*1.296)
        var s=.067*ripple
        var p=path(race,t,s)
        var tangent=path(race,t+.017,s)-p
        leaf.position=p+Vector3.UP*(.021+.005*ripple)
        leaf.rotation=Vector3(.09*ripple,atan2(-tangent.z,tangent.x)+.511*sin(3.227*i+clock*2.73),clampf(atan2(tangent.y,.017),-.961,.416))
        leaf.scale=Vector3.ONE*((1.37 if i==0 else 1.026)*size)
func droplets(fx):
    if bubble.distance_squared_to(fx.point)>218.:return
    if not (falling.visible or (cascade.visible and cascade.material_override.get_shader_parameter("supplied")>.85)):return
    var pressure=clampf(drop*2.881,.19,1.)
    if reached:
        for i in 16:
            var age=fposmod(.831*clock+.1274*i,1.)
            var width=.37*sin(i*16.32)
            var p=bubble+Vector3(width*(.63+.647*age),.133-.169*age,.135+.63*age)
            fx.mote(p,.19+.126*sin(i*4.73),fx.FOAM,.733*sin(PI*age),3.)
    var across=leak_to.rotated(Vector3.UP,PI*.5)
    for i in 17:
        var t=fposmod(i*.377+clock*(1.88+.631*sin(i*6.58)),1.)
        var v=(i%3)*.41+1.74
        var kick=.21*pressure+.103
        var d=across*(.137*sin(i*2.81)+.165*t*cos(i*3.847))
        var w=leak_to*(.052*cos(i*7.29)+.17*t*sin(i*4.94))
        var p=bubble+d+w+Vector3.UP*t*(1.-t)*4.*kick*(.846+sin(i*7.12)*.632)
        fx.mote(p,.047*v,fx.FOAM,.767*sin(t*PI),3.)
    for j in 8:
        var t=fposmod(j*.28+clock*3.06,1.)
        fx.mote(bubble+across*(.214*sin(j*4.13))+.073*t*leak_to,.19+.061*t,fx.FOAM,.69*sin(t*PI),.0)
