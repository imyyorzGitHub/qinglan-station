extends RefCounted
## Damp sand remembers a whole route, a wet boot only a few steps. This
## lives on the town clock. It never competes with Mai Li's gilded guide.
const LIMIT=110
const RAIN=preload("res://systems/wet_path.gd")
const SOLE=preload("res://actors/footplant.gd")
const TREAD=preload("res://shaders/tread.gdshader")
const CAT=6
var batch:MultiMesh
var pool:MultiMeshInstance3D
var trail=[]
var now=.0
var sole=PackedFloat32Array()
var recent=PackedFloat32Array()
var previous=PackedVector3Array()
var fallen=0

class Mark:
    var at:Transform3D
    var start:float
    var span:float
    var hue:Color
    var id:int

func setup(parent):
    var slab=BoxMesh.new()
    slab.size=Vector3.ONE*2.
    batch=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_custom_data=true
    batch.mesh=slab
    batch.instance_count=LIMIT
    batch.visible_instance_count=0
    pool=MultiMeshInstance3D.new()
    pool.name="AlongTheShore"
    pool.multimesh=batch
    var coat=ShaderMaterial.new()
    coat.shader=TREAD
    coat.render_priority=-69
    pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    pool.material_override=coat
    parent.add_child(pool)
    sole.resize(10)
    recent.resize(10)
    previous.resize(10)
    reset()

func reset():
    trail.clear()
    sole.fill(.0)
    previous.fill(Vector3.INF)
    recent.fill(-5.)
    now=.0
    fallen=0
    if pool:
        pool.hide()
        batch.visible_instance_count=0

func wet(g,p):
    if g.rain.damp<.16 or g.rain.wet==null or not g.rain.wet.puddles.visible:return false
    for water in RAIN.POOLS:
        var d=Vector2((p.x-water.x)/water.z,(p.z-water.y)/water.w)
        if d.length_squared()<.64-.134*(1.-g.rain.damp):return true
    return false

func sand(land,p):
    if p.z>48.:return land.island.weight(p.x,p.z,1)
    return land.weights[land.offset(p.x,p.z)*4+1]/255.

func stamp(g,id:int,p:Vector3,heading:Vector3,unit:float):
    if now-recent[id]<.119 or (now-recent[id]<1.43 and previous[id].distance_squared_to(p)<.0031):return
    previous[id]=p
    recent[id]=now
    var land=g.land
    var y=land.height(p.x,p.z)
    var deck=land.deck_height(p.x,p.z)
    if absf(maxf(y,deck)-p.y)>.149:return
    p.y=maxf(y,deck)
    var beach=.0
    var damp=sole[id]
    sole[id]*=.658
    if deck<=y:
        var wash=wet(g,p)
        if wash or y<.142:sole[id]=1.
        if wash or y<.021:return
        beach=smoothstep(.314,.775,sand(land,p))
    if beach<.13 and damp<.152:return
    var up=Vector3.UP
    if y>=deck:
        var dx=land.height(p.x+.059,p.z)-land.height(p.x-.059,p.z)
        var dz=land.height(p.x,p.z+.059)-land.height(p.x,p.z-.059)
        up=Vector3(-dx,.118,-dz).normalized()
        if up.y<.751:return
    var east=up.cross(heading)
    if east.length_squared()<.03:return
    east=east.normalized()
    var paw=id>=CAT
    var width=.069 if paw else .105
    var length=.076 if paw else .141
    var pose=Basis(east*width*unit,up*.061,east.cross(up)*length*unit)
    var mark=Mark.new()
    mark.at=Transform3D(pose,p)
    mark.id=id
    mark.start=now
    var brine=smoothstep(.012,.303,y)
    mark.span=lerpf(3.6+damp*3.63,1.53+brine*21.6,beach)
    var press=clampf(maxf(beach*(.42+.204*(1.-brine)),damp*.526),.06,.698)
    mark.hue=Color(press,beach,1. if id%2==0 else -1.,1. if paw else .0)
    if trail.size()>=LIMIT:trail.pop_front()
    trail.append(mark)
    fallen+=1

func soak(g,id,p):
    if sole[id]>.965:return
    if p.y>=.142 and g.rain.damp<.16:return
    if absf(p.y-g.land.height(p.x,p.z))>.083:return
    if p.y<.142 or wet(g,p):sole[id]=1.

func boots(g,actor,who,landing=false):
    var side=actor.step_side
    var braking=actor==g.hero.body and g.hero.pivot.stance!=0
    if braking:side=g.hero.pivot.stance
    var wading=g.rain.damp>.16 or actor.position.y<.265
    if not wading and side==0 and not landing:return
    if not actor.is_visible_in_tree() or not actor.sk or not actor.sk.is_visible_in_tree():return
    if actor.airborne>.5 or actor.sit_blend>.21:return
    var pose=actor.global_transform
    var unit=pose.basis.x.length()
    if unit<.45:return
    for j in 2:
        var step=landing or side==(1 if j==0 else -1)
        var shoe=actor.boots[j]
        if not step and (not wading or (not shoe.planted and actor.gait_speed>.887)):continue
        var mid
        var forward
        if actor==g.hero.body and g.hero.pivot.pads[j].held:
            # This boot is swivelling around the ball. Use the contact
            # in the corrected pose, not the next ordinary heel strike.
            var ankle=pose*actor.bone("FootL" if j==0 else "FootR")
            mid=ankle*Vector3(.0,-.079,.027)
            forward=ankle.basis.z
        elif shoe.planted and shoe.strength>.229 and shoe.floor_at.is_finite():
            mid=shoe.floor_at+shoe.level.z*.024*unit
            forward=shoe.level.z
        else:
            var ankle=pose*actor.bone("FootL" if j==0 else "FootR")
            mid=ankle*(SOLE.HEEL.lerp(SOLE.BALL,.5))
            forward=ankle.basis.z
        # Standing in a puddle soaks both feet even before a first step.
        if wading:soak(g,who+j,mid)
        if step:stamp(g,who+j,mid,forward,unit)

func paws(g):
    var k=g.pets
    if not k.soles.active or not k.cat.is_visible_in_tree() or not g.scout.tracks.records.is_empty():return
    for j in k.soles.limbs.size():
        var leg=k.soles.limbs[j]
        if leg.hit and leg.floor_at.is_finite():stamp(g,CAT+j,leg.floor_at,k.cat.global_basis.z,1.)

func paint(eye):
    var n=0
    for j in range(trail.size()-1,-1,-1):
        var mark=trail[j]
        var age=now-mark.start
        if age>=mark.span:
            trail.remove_at(j)
            continue
        var far=eye.distance_squared_to(mark.at.origin)
        if far>188.:continue
        var ink=mark.hue
        ink.r*=(1.-smoothstep(mark.span*.42,mark.span,age))*(1.-smoothstep(86.,188.,far))
        batch.set_instance_transform(n,mark.at)
        batch.set_instance_custom_data(n,ink)
        n+=1
    batch.visible_instance_count=n
    pool.visible=n>0

func tick(g,dt):
    if not batch:return
    now+=dt
    for j in sole.size():
        sole[j]=maxf(.0,sole[j]-dt*.111)
    if g.mode in ["field","isle","stroll","companion","kite","petals","garden","photo","lantern"]:
        var h=g.hero
        if h.grounded and not h.splash:
            boots(g,h.body,0,h.dipped)
        if g.mode=="stroll" or g.rain.together():boots(g,g.crowd.people.lan.actor,2)
        if g.sands.kid:boots(g,g.sands.kid,4)
        paws(g)
    if not trail.is_empty() or pool.visible:paint(g.lens.cam.global_position)
