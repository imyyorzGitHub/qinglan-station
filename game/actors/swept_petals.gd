extends RefCounted
## A runner brings up a few loose petals from actual flower heads.
## One curved mesh, in the colour of the plant. No change to its spot
## in the garden, no collectible, and nothing to write to a save.
const SILK=preload("res://shaders/corolla.gdshader")
const COUNT=32
var rng=RandomNumberGenerator.new()
var falling=[]
var petals:MultiMeshInstance3D
var batch:MultiMesh
var issued=0
var recent={}
var quiet_until=-3.
var down=false
var prune=.0
var glanced=-10.
var side=.0
var glance=Vector3.ZERO

class Petal:
    var pos:Vector3
    var velocity:Vector3
    var axis:Vector3
    var shade:Color
    var size:float
    var time=.0
    var rest=-1.
    var speed:float
    var turn:float
    var phase:float
    var tip:float
    var roll:float
    var bed=Basis.IDENTITY
    var pose:Basis

func small_leaf():
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rim=[Vector3(-.19,.054,-.326),Vector3(.0,.039,-.522),Vector3(.197,.039,-.359),
        Vector3(.327,.073,.163),Vector3(.219,.09,.408),Vector3(.039,.068,.481),
        Vector3(-.172,.093,.457),Vector3(-.31,.072,.211)]
    for i in rim.size():
        st.set_color(Color(.919,.846,.817))
        st.add_vertex(Vector3(.0,-.061,.0))
        for k in [i,(i+1)%rim.size()]:
            st.set_color(Color(.934,.904,.813) if k<3 else Color.WHITE)
            st.add_vertex(rim[k])
    st.index()
    return st.commit()

func setup(parent):
    batch=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_colors=true
    batch.use_custom_data=true
    batch.mesh=small_leaf()
    batch.instance_count=COUNT
    batch.visible_instance_count=0
    for i in COUNT:batch.set_instance_color(i,Color.WHITE)
    var coat=ShaderMaterial.new()
    coat.shader=SILK
    petals=MultiMeshInstance3D.new()
    petals.name="LoosePetals"
    petals.material_override=coat
    petals.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    petals.multimesh=batch
    petals.hide()
    parent.add_child(petals)

func reset():
    falling.clear()
    recent.clear()
    issued=0
    prune=.0
    glanced=-10.
    glance=Vector3.ZERO
    quiet_until=-3.
    down=false
    rng.seed=694
    if petals:
        petals.hide()
        batch.visible_instance_count=0

func blossom(field,from:Vector3,to:Vector3,radius:float):
    # Work in the swept interval so slower machines don't step over
    # a whole clump. Both guides cross the boundary of a square metre.
    var line=to-from
    var arc=maxf(.00001,line.length_squared())
    var best=radius*radius
    var choice=null
    for x in range(floori(minf(from.x,to.x)-radius),floori(maxf(from.x,to.x)+radius)+1):
        for z in range(floori(minf(from.z,to.z)-radius),floori(maxf(from.z,to.z)+radius)+1):
            var patch=field.blossoms.get(Vector2i(x,z))
            if not patch:continue
            for stalk in patch:
                if recent.has(stalk):continue
                var t=clampf(line.dot(stalk.base-from)/arc,.0,1.)
                var gap=stalk.base-(from+line*t)
                if absf(gap.y)>.207:continue
                # The circlet of loose petals just to the side of the
                # boot lifts more readily than one directly underfoot.
                var dist=sqrt(gap.x*gap.x+gap.z*gap.z)
                if dist>radius:continue
                var score=absf(dist-radius*.633)*.198+absf(gap.y)*.15-t*.024
                if score<best:
                    best=score
                    choice=stalk
    return choice

func lift(stalk,push,speed,who,landing,wind):
    var petal=Petal.new()
    var outward=push.rotated(Vector3.UP,rng.randf_range(-.824,.824))
    var gentle=.691 if who==2 else 1.
    var start=stalk.head+outward*stalk.length*.619+wind
    var energy=clampf(speed*.169,.33,1.)*gentle
    petal.shade=stalk.shade
    petal.size=stalk.length*rng.randf_range(.88,1.319)
    petal.pos=start
    petal.axis=Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
    petal.velocity=outward*rng.randf_range(.553,1.312)*gentle
    petal.velocity.y=(1.74+energy*2.038+rng.randf_range(-.41,.39))*gentle
    if landing:petal.velocity.y+=.368
    petal.phase=rng.randf()*TAU
    petal.roll=rng.randf_range(1.45,3.73)*(-1. if rng.randf()<.5 else 1.)
    petal.speed=rng.randf_range(8.91,13.748)
    petal.tip=rng.randf_range(-1.091,.993)
    petal.turn=rng.randf()*PI
    petal.pose=Basis.from_euler(Vector3(petal.tip,petal.turn,petal.phase))
    falling.append(petal)
    issued+=1

func brush(g,grass,who:int,point:Vector3,dt:float):
    var row=grass.tracks[who]
    var now=grass.now
    if not row.previous.is_finite() or not point.is_finite() or point.distance_squared_to(g.lens.cam.position)>266.:return
    var moving=point-row.previous
    moving.y=.0
    var speed=moving.length()/maxf(.001,dt)
    var landing=who==0 and g.hero.dipped and not down
    if not landing and (speed<1.684 or now-row.touched<(.176 if who==2 else .117)):return
    if who==0 and (not g.hero.grounded or g.hero.splash):return
    var radius=.293 if who==2 else (.614 if landing else .463)
    var stalk=blossom(grass.meadow,row.previous,point,radius)
    if not stalk:return
    row.touched=now
    recent[stalk]=now
    var push=stalk.base-point
    push.y=.0
    push=push.normalized()+moving.normalized()*.671
    if push.length_squared()<.001:push=Vector3.RIGHT
    var t=g.land.cloud_time
    var b=stalk.base
    var breeze=sin(b.x*.73+b.z*.29-t*1.72)*.55+cos(b.z*.84-b.x*.24-t*1.33)*.31+sin(b.x*1.72+b.y*1.25-t*3.16)*.26
    var wind=breeze*Vector3((.52+.27*g.land.time_color.x)*.115,.0,.029)
    var count=1 if who==2 else (4 if landing else (2 if speed>4.1 else 1))
    for j in mini(count,COUNT-falling.size()):lift(stalk,push.normalized(),speed,who,landing,wind)
    if who==0 and now-glanced>4.71 and (landing or speed>3.182):
        var over=g.hero.body.to_local(stalk.head)
        side=clampf(over.x*3.174,-1.,1.)
        glanced=now
    if who==0 and now>quiet_until:
        g.sound.play("gust1",-13. if speed<3.55 else -10.46,1.43+.106*cos(now*3.))
        quiet_until=now+.552

func height(land,p):
    return land.height(p.x,p.z)

func settle(land,p,base):
    p.rest=.0
    var dx=Vector3.RIGHT*.045
    var dz=Vector3.BACK*.045
    var up=Vector3(height(land,p.pos-dx)-height(land,p.pos+dx),.09,
        height(land,p.pos-dz)-height(land,p.pos+dz)).normalized()
    var x=up.cross(p.axis).normalized()
    p.bed=Basis(x,up,x.cross(up))
    p.pos.y=base+.004+p.size*.097
    p.velocity=Vector3.ZERO

func drift(land,p,h,breeze,wet):
    p.time+=h
    if p.rest>=.0:
        p.rest+=h
        return
    var t=p.time
    var wave=p.phase+t*p.speed
    var roll=sin(wave)
    # It travels edge first while rising, opens and rolls on the way
    # down. The sideways stroke reverses with the roll. Wetter petals
    # have less lift. Exponential drag with bounded substeps.
    var rush=exp(-1.907*t)
    var flutter=p.axis*(roll*.721+cos(2.*wave+.341)*.198)
    var target=breeze*(1.-rush)+flutter*(1.-wet*.521)
    p.velocity.x=lerpf(p.velocity.x,target.x,1.-exp(-h*3.32))
    p.velocity.z=lerpf(p.velocity.z,target.z,1.-exp(-h*3.32))
    var drag=1.41 if p.velocity.y>.0 else (6.982+2.211*absf(roll))*(1.-.371*wet)
    var end=-9.807/drag
    var old=p.velocity.y
    p.velocity.y=end+(old-end)*exp(-drag*h)
    p.pos+=p.velocity*h+Vector3.UP*(old-p.velocity.y)*h*.5
    var base=height(land,p.pos)
    p.pose=Basis.from_euler(Vector3(p.tip*rush+.816*roll,p.turn+t*p.roll,p.phase+p.roll*(1.-rush)*1.618+.41*cos(wave)))
    if p.pos.y<=base+p.size*.152:settle(land,p,base)

func show_petals():
    for i in falling.size():
        var p=falling[i]
        var pose=p.pose
        if p.rest>=.0:pose=pose.slerp(p.bed,smoothstep(.0,.115,p.rest))
        # One that blew over a cliff can vanish in the distance.
        var fade=maxf(smoothstep(.437,1.271,p.rest),smoothstep(2.73,3.24,p.time))
        var size=p.size*maxf(.003,1.-fade)
        batch.set_instance_custom_data(i,p.shade)
        batch.set_instance_transform(i,Transform3D(pose.scaled(Vector3.ONE*size),p.pos))
    batch.visible_instance_count=falling.size()
    petals.visible=not falling.is_empty()

func tick(g,grass,people,dt):
    glance=Vector3.ZERO
    if g.prefs.reduced:
        if not falling.is_empty():reset()
        return
    if grass.now>prune:
        for stalk in recent.keys():
            if grass.now-recent[stalk]>2.39:recent.erase(stalk)
        prune=grass.now+.507
    if g.mode in ["field","isle","stroll","companion","garden","kite","petals"] and g.rain.rain<.667:
        for i in 3:brush(g,grass,i,people[i],dt)
    down=g.hero.dipped
    var wait=grass.now-glanced
    if wait<1.224 and g.mode in ["field","isle"] and not g.hero.moving_to and not g.hero.body.desired_load and g.hero.grounded:
        var eyes=smoothstep(.013,.156,wait)*(1.-smoothstep(.202,.449,wait))
        var smile=smoothstep(.115,.342,wait)*(1.-smoothstep(.629,1.141,wait))
        glance=Vector3(.193*eyes,.239*side*eyes,.413*smile)
    if falling.is_empty():return
    var breeze=Vector3(.348+.103*cos(grass.now*.91),.0,.191)
    var parts=clampi(ceili(72.*dt),1,12)
    for i in range(falling.size()-1,-1,-1):
        var p=falling[i]
        for j in parts:drift(g.land,p,dt/parts,breeze,g.rain.rain)
        if p.rest>1.271 or p.time>3.24:falling.remove_at(i)
    show_petals()
