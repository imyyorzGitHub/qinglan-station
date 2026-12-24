extends SceneTree
## Offline fallback for machines without graphics acceleration. Project each
## stationary shadow caster into three sun-space depth maps, then bake only
## the visibility at ground level. The material blends them by the time of day.
const Island=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const SIZE=1280
const DEPTH=2048
const SCALE=16.
const CENTER=DEPTH/2
var land
var town
var shade=PackedFloat32Array()
var slope:=Vector2.ZERO
var low=PackedVector3Array()
var result=PackedByteArray()
var casters=[]
var faces={}
func _initialize():
    call_deferred("build")
func gather(node):
    if node.name=="Silhouette": return
    if node==town.wheel or node==town.sails or node==town.ferry or node in town.boats: return
    if node is GeometryInstance3D and node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: return
    if node is MeshInstance3D and node.mesh:
        caster(node.mesh,node.global_transform)
    if node is MultiMeshInstance3D:
        var batch=node.multimesh
        for n in batch.instance_count:
            caster(batch.mesh,node.global_transform*batch.get_instance_transform(n))
    for x in node.get_children(): gather(x)
func caster(mesh:Mesh,pose:Transform3D):
    var here=pose.origin
    if absf(here.x)>48. or absf(here.z)>48.: return
    if not faces.has(mesh): faces[mesh]=mesh.get_faces()
    var world:PackedVector3Array=pose*faces[mesh]
    casters.append(world)
func project(p:Vector3)->Vector3:
    return Vector3(CENTER+SCALE*(p.x-slope.x*p.y),CENTER+SCALE*(p.z-slope.y*p.y),p.y)
func triangle(a:Vector3,b:Vector3,c:Vector3):
    var u=b-a
    var v=c-a
    var det=u.x*v.y-u.y*v.x
    if absf(det)<.012: return
    var lo_x=maxi(0,ceili(minf(a.x,minf(b.x,c.x))))
    var lo_y=maxi(0,ceili(minf(a.y,minf(b.y,c.y))))
    var hi_x=mini(DEPTH-1,floori(maxf(a.x,maxf(b.x,c.x))))
    var hi_y=mini(DEPTH-1,floori(maxf(a.y,maxf(b.y,c.y))))
    if lo_x>hi_x or lo_y>hi_y: return
    var t=1./det
    for y in range(lo_y,hi_y+1):
        var dy:float=y-a.y
        var r0=(lo_x-a.x)*v.y-dy*v.x
        var r1=dy*u.x-(lo_x-a.x)*u.y
        var id=y*DEPTH+lo_x
        for _x in range(lo_x,hi_x+1):
            var p=r0*t
            var q=r1*t
            if p>=0. and q>=0. and p+q<=1.:
                shade[id]=maxf(shade[id],a.z+p*u.z+q*v.z)
            id+=1
            r0+=v.y
            r1-=u.y
func build():
    land=Island.new()
    root.add_child(land)
    land.setup()
    town=Town.new()
    land.add_child(town)
    town.setup(land)
    gather(town)
    shade.resize(DEPTH*DEPTH)
    low.resize(SIZE*SIZE)
    result.resize(SIZE*SIZE*3)
    for y in SIZE:
        for x in SIZE:
            var xx=(x+.5-SIZE*.5)/SCALE
            var zz=(y+.5-SIZE*.5)/SCALE
            low[y*SIZE+x]=land.at(xx,zz)
    for band in 3:
        land.daylight([.209,.55,.895][band])
        slope=Vector2(land.sun_dir.x,land.sun_dir.z)/land.sun_dir.y
        print("Projecting ",casters.size()," parts: ",slope)
        shade.fill(-99.)
        for arr:PackedVector3Array in casters:
            for j in range(0,arr.size(),3):
                triangle(project(arr[j]),project(arr[j+1]),project(arr[j+2]))
        var n=0
        for j in low.size():
            var p:Vector3=project(low[j])
            var i=clampi(floori(p.x),0,DEPTH-2)+clampi(floori(p.y),0,DEPTH-2)*DEPTH
            var level=p.z+.081
            var dx:float=p.x-floorf(p.x)
            var dz:float=p.y-floorf(p.y)
            var a=lerpf(1. if shade[i]<level else 0.,1. if shade[i+1]<level else 0.,dx)
            var b=lerpf(1. if shade[i+DEPTH]<level else 0.,1. if shade[i+1+DEPTH]<level else 0.,dx)
            var value=roundi(lerpf(a,b,dz)*255.)
            if value<255: n+=1
            result[3*j+band]=value
        print("Shaded samples: ",n)
    var output=FileAccess.open_compressed("res://assets/nature/daylight.field",FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD)
    output.store_buffer(result)
    output.close()
    quit()
