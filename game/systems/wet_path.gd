extends RefCounted
## Rain in world space, following the camera. The wet ground, unlike
## the raindrops, lives in the village and remembers a footprint.
const POOLS=[
    Vector4(-4.51,1.41,1.39,1.),Vector4(-8.37,1.63,1.21,.69),
    Vector4(-20.57,-1.77,.99,.73),Vector4(-19.2,2.77,1.35,.787),
    Vector4(-13.8,2.26,.764,.52),Vector4(-3.,3.87,1.4,.84),
    Vector4(-1.08,5.51,.7,.56),Vector4(.029,1.924,1.53,.857),
    Vector4(3.18,4.63,.94,1.19),Vector4(5.7,7.77,1.,1.),
    Vector4(3.,18.44,.95,1.24),Vector4(3.59,22.,.82,.73),
    Vector4(-2.079,-.311,.679,.464),Vector4(-.574,-.19,.656,.579),
    Vector4(23.,16.1,.61,.8)]
const COUNT=5500
const BUBBLE=Color("d2fcff")
var g
var land
var drops:MultiMeshInstance3D
var drizzle:ShaderMaterial
var puddles:MeshInstance3D
var mirror:ShaderMaterial
var footprints=PackedVector4Array()
var touched=0
var delay=.0
var burst=[]
var rng=RandomNumberGenerator.new()
var visitor=.0
func setup(game):
    g=game
    land=g.land
    rng.seed=21816
    var part=MultiMesh.new()
    part.transform_format=MultiMesh.TRANSFORM_3D
    part.use_custom_data=true
    part.mesh=QuadMesh.new()
    part.instance_count=COUNT
    part.custom_aabb=AABB(-Vector3.ONE*82.,Vector3.ONE*164.)
    for i in COUNT:
        part.set_instance_transform(i,Transform3D.IDENTITY)
        part.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
    drops=MultiMeshInstance3D.new()
    drops.name="OnTheRoof"
    drops.multimesh=part
    drops.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    drops.ignore_occlusion_culling=true
    drizzle=ShaderMaterial.new()
    drizzle.shader=preload("res://shaders/rain.gdshader")
    drizzle.set_shader_parameter("roofs",land.tidal)
    drizzle.render_priority=5
    drops.material_override=drizzle
    g.town.add_child(drops)
    puddles=MeshInstance3D.new()
    puddles.name="PocketMirrors"
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var start=0
    var n=9
    for pool in POOLS:
        var ink=Color(rng.randf(),.0,.0,1.)
        for j in n+1:
            for i in n+1:
                var uv=Vector2(i,j)*(2./n)-Vector2.ONE
                var at=Vector2(pool.x,pool.y)+uv*Vector2(pool.z,pool.w)
                st.set_uv(uv)
                st.set_color(ink)
                st.add_vertex(Vector3(at.x,land.height(at.x,at.y)+.021,at.y))
                if j==0 or i==0: continue
                var q=start+j*(n+1)+i
                for k in [q-n-2,q-n-1,q-1,q,q-1,q-n-1]: st.add_index(k)
        start+=(n+1)*(n+1)
    puddles.mesh=st.commit()
    puddles.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mirror=ShaderMaterial.new()
    mirror.shader=preload("res://shaders/puddle.gdshader")
    mirror.set_shader_parameter("mural",land.MURAL)
    puddles.material_override=mirror
    g.town.add_child(puddles)
    footprints.resize(6)
    stop()
func stop():
    drops.hide()
    puddles.hide()
    burst.clear()
    footprints.fill(Vector4.ZERO)
    mirror.set_shader_parameter("prints",footprints)
    visitor=.0
    touched=0
    delay=.0
func sync(intensity,wet):
    drops.visible=intensity>.014
    puddles.visible=wet>.014
    if drops.visible:
        var alpha=smoothstep(.02,.92,intensity)
        drops.multimesh.visible_instance_count=roundi(COUNT*alpha*(.444 if g.prefs.quality==0 else 1.))
    if puddles.visible:
        mirror.set_shader_parameter("detail",g.prefs.quality>0 and not g.soft)
func roof(key,at,radius):
    drizzle.set_shader_parameter(key,Vector4(at.x,at.y,at.z,radius))
func cover(key,umbrella):
    var at=Vector4.ZERO
    if is_instance_valid(umbrella) and umbrella.visible:
        var p=umbrella.to_global(Vector3.UP*.946)
        at=Vector4(p.x,p.y,p.z,.881*umbrella.scale.x)
    drizzle.set_shader_parameter(key,at)
func step(q,big,time,guest=false):
    if absf(q.y-land.height(q.x,q.z))>.31: return false
    for pool in POOLS:
        var d=Vector2((q.x-pool.x)/pool.z,(q.z-pool.y)/pool.w)
        if d.length_squared()>.71: continue
        var radius=.82 if big else (.377 if guest else .456)
        footprints[touched%6]=Vector4(q.x,q.z,time,radius)
        mirror.set_shader_parameter("prints",footprints)
        touched+=1
        if delay<=.0 and not guest or big:
            var pitch=rng.randf_range(.927,1.134)
            g.sound.play("splash3" if big else ("splash2" if touched%2 else "splash1"),.0 if big else -4.6,pitch)
            delay=.127
        if guest and delay<=.0:
            g.sound.play("splash1",-12.,.899)
            delay=.116
        var count=(41 if big else (12 if guest else 18)) if not g.prefs.reduced else (16 if big else 7)
        q.y=land.height(q.x,q.z)+.057
        for i in count:
            var a=TAU*(rng.randf()+i)/count
            var direction=Vector3(sin(a),.0,cos(a))
            var out=rng.randf_range(.75,1.45)
            var up=rng.randf_range(.87,2.46)
            var launch=direction*out+Vector3.UP*up
            if big: launch*=1.43
            var origin=q+direction*(.154 if big else .073)
            var s=rng.randf_range(.024,.079)*(.71 if guest else 1.)
            burst.append([origin,launch,s,.0])
        return true
    return false
func update(dt,time,also_mom):
    if not puddles.visible: return false
    delay-=dt
    visitor-=dt
    var h=g.hero
    var jump=false
    if g.mode=="field" and h.grounded and (h.stepped!=0 or h.dipped):
        var p=h.body.position
        if not h.dipped: p+=h.body.basis*Vector3(.092*h.stepped,.0,.123)
        jump=step(p,h.dipped,time) and h.dipped
    if also_mom:
        var v=g.crowd.people.lan.actor
        if v.step_side!=0 and visitor<=.0:
            step(v.position,false,time,true)
            visitor=.161
    for j in range(burst.size()-1,-1,-1):
        var splash=burst[j]
        var age=splash[3]
        var at=splash[0]+age*splash[1]-Vector3.UP*(6.61*age*age)
        if at.y<splash[0].y:
            burst.remove_at(j)
        else:
            g.life.mote(at,splash[2],BUBBLE,.92,3.,1.1+age)
            splash[3]+=dt
    return jump
