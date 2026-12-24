extends RefCounted
const SHADER=preload("res://shaders/meadow.gdshader")
var land
var town
var kit
var parent
var rng=RandomNumberGenerator.new()
var batch={}
var mat
var library={}
var st
var vertices=0
var shade_a=Color("447b3a")
var shade_b=Color("b6d851")
var palette=[
    ["fff9db","fff5d8","fffbed","fffffb"],
    ["fb583c","e43e2d","ff9838","ef4a2b"],
    ["ffbf26","ffdb49","ffd736","ffb936"],
    ["8f9aea","b892df","ba80c9","e6a4d1"],
    ["fb8e96","ffd8a4","fffddd","fc737d"]]
func v(p:Vector3,c:Color,k:float):
    st.set_color(Color(c.r,c.g,c.b,k))
    st.add_vertex(p)
    vertices+=1
func leaf(p:Vector3,q:Vector3,r:float,tint:Color,start=.18,end=.94):
    var u=(q-p).cross(Vector3.UP).normalized()*r
    var mid=(p+q)*.5+Vector3.UP*.019
    var dark=tint.darkened(.36)
    v(p,dark,start)
    v(mid-u,tint,lerpf(start,end,.52))
    v(mid+u,tint,lerpf(start,end,.52))
    v(mid-u,tint,lerpf(start,end,.52))
    v(mid+u,tint,lerpf(start,end,.52))
    v(q,tint.lightened(.11),end)
func flower(p:Vector3,h:float,direct:Vector3,r:float,tone:Color,petals:int):
    var top=p+Vector3.UP*h+direct*.037
    var off=Vector3(.006,0.,.004)
    v(p-off,shade_a,0.)
    v(p+off,shade_a,0.)
    v(top,Color("82a333"),1.)
    leaf(p+Vector3.UP*.046,p+Vector3.UP*h*.58+direct*.087,.021,Color("719842"),.15,.64)
    leaf(p+Vector3.UP*.071,p+Vector3.UP*h*.69-direct*.094,.018,Color("678f37"),.24,.74)
    var face=(Vector3.UP+direct*rng.randf_range(.18,1.23)).normalized()
    var u=face.cross(Vector3.FORWARD).normalized()
    var z=face.cross(u)
    var sides=TAU/petals
    var warm=Color("ed9b22")
    if tone.g<.57: warm=Color("753d29")
    var heart=top+face*(r*.235)
    for k in petals:
        var a=k*sides
        var stem=u*cos(a)+z*sin(a)
        var edge=-u*sin(a)+z*cos(a)
        var d=stem*r
        var pt=top+d*rng.randf_range(.81,1.17)+face*r*.25
        var tangent=edge*(r*2.48/petals)
        var end1=pt-tangent
        var end2=pt+tangent
        v(top,tone.darkened(.091),1.)
        v(end1,tone,1.)
        v(end2,tone,1.)
        v(heart,warm,1.)
        v(top+d*.42+face*r*.138,warm,1.)
        v(top+(u*cos(a+sides)+z*sin(a+sides))*r*.42+face*r*.138,warm,1.)
func make_mesh(which:int):
    st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var tall=1. if which==0 else .62
    var count=11 if which==0 else 8
    if which==2:
        count=19
        tall=1.76
    elif which>2:
        count=8
        tall=1.
    for k in count:
        var angle=rng.randf()*TAU
        var d=Vector3(cos(angle),0.,sin(angle))
        var p=d*rng.randf_range(.016,.225)-Vector3.UP*.029
        var h=rng.randf_range(.101,.264)*tall
        var q=p+d*rng.randf_range(.013,.111)+Vector3.UP*h
        var t=shade_b.lerp(Color("739e39"),rng.randf()*.91)
        var off=d.cross(Vector3.UP)*rng.randf_range(.009,.024)*minf(1.4,tall)
        v(p-off,shade_a,0.)
        v(p+off,shade_a,0.)
        v(q,t,minf(1.,h*2.72))
    if which>2:
        for k in 5:
            var a=rng.randf()*TAU
            var dir=Vector3(cos(a),0.,sin(a))
            var p=dir*rng.randf_range(.03,.331)-.047*Vector3.UP
            var h=rng.randf_range(.29,.46)
            var r=rng.randf_range(.038,.064)
            var tint=Color(palette[which-3][rng.randi()%4])
            flower(p,h,dir,r,tint,6 if which!=3 else 8)
    st.index()
    var mesh=st.commit()
    library[which]=mesh
func plant(type:int,x:float,z:float,scale_hint:float):
    var t=Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scale_hint),land.at(x,z,.006))
    # The footpaths use the top of the planks as their floor. No grass
    # or wildflowers should sprout there, even where the bank is sandy.
    if absf(x+16.55)<3.15 and (absf(z-2.36)<1.36 or absf(z+5.59)<1.47): return
    if z>21.42 and absf(x-3.2)<1.82: return
    if (absf(x)>24. or z< -21.) and (town.line.nearby(x,z,1.4) or town.line.station_zone(x,z,.07)): return
    var width=10.19 if town.kit.detail==0 else 13.
    var id=Vector3i(floori(x/width),type,floori(z/width))
    if not batch.has(id): batch[id]=[]
    batch[id].append(t)
func spawn():
    for key in batch:
        var group=batch[key]
        if group.size()<1: continue
        var buf=MultiMesh.new()
        buf.transform_format=MultiMesh.TRANSFORM_3D
        buf.mesh=library[key.y]
        buf.instance_count=group.size()
        for i in group.size(): buf.set_instance_transform(i,group[i])
        var node=MultiMeshInstance3D.new()
        node.multimesh=buf
        node.material_override=mat
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.visibility_range_end=26. if key.y<2 else 31.
        if town.kit.detail==0:
            node.visibility_range_end=13.74 if town.kit.software else 22.
        node.extra_cull_margin=.35
        parent.add_child(node)
    batch.clear()
func setup(village,quality=2):
    town=village
    land=town.land
    parent=town.green.root
    rng.seed=87533
    mat=ShaderMaterial.new()
    mat.shader=SHADER
    var density=[.31,.68,1.][quality]
    for i in 8: make_mesh(i)
    for i in int(23500*density):
        var x=rng.randf_range(-37.,37.)
        var z=rng.randf_range(-32.,26.)
        if not land.good_grass(x,z,.52): continue
        var noise=.75+.26*sin(x*1.14+z*.34+sin(z*1.27))+.22*cos(z*1.53-x*.33)+.09*sin(x*.59)
        var k=rng.randf_range(.7,1.27)*noise
        if k<.33: continue
        var cut=land.road(x,z)
        var which=0 if k>.66 else 1
        if cut>.23: k*=.68
        if k>1.22 and cut<.12: which=2
        plant(which,x,z,k)
    for i in int(133*density)+63:
        var x=rng.randf_range(-32.,32.)
        var z=rng.randf_range(-28.,22.)
        var k=[3,3,3,4,5,6,7][rng.randi()%7]
        if not land.good_grass(x,z,.27) or not town.green.clear(x,z,.191): continue
        patch(x,z,2.42,k,rng.randi_range(2,6))
    for garden in [
        [-8.8,3.93,1.21,3],[-8.18,4.26,1.07,4],[-8.37,4.57,.9,5],
        [-9.64,-.44,.74,3],[-9.3,-.21,.69,5],[-10.1,-1.2,1.16,7],
        [.73,-1.86,1.06,3],[1.61,-1.92,1.18,5],[1.34,-2.12,1.33,4],
        [2.13,-4.65,.83,6],[2.34,-3.73,.67,3],[.58,1.14,.89,3],
        [7.44,1.08,1.21,7],[8.31,.48,.96,4],[7.12,1.53,1.28,3],
        [7.41,5.65,1.21,4],[8.42,5.59,1.31,3],[9.38,5.32,.92,5],
        [-2.63,7.05,1.34,5],[-2.02,7.97,1.21,3],[.41,6.75,1.08,4],
        [2.01,9.26,.73,5],[2.14,10.83,1.31,3],[6.48,8.43,1.42,7],
        [6.76,12.67,1.34,5],[6.94,13.1,1.04,4],[6.27,12.34,1.26,3],
        [-18.93,6.1,1.16,7],[-21.,6.47,1.41,3],[-14.11,5.21,1.63,4],
        [-11.51,1.15,1.1,5],[-12.49,-1.44,.84,3],[23.1,16.,1.91,5]]:
        patch(garden[0],garden[1],garden[2],garden[3],int(8*density)+3)
    spawn()
func patch(x,z,r,kind,n):
    for j in n:
        var px=x+r*rng.randf_range(-.91,.91)
        var pz=z+r*rng.randf_range(-.76,.87)
        if not land.good_grass(px,pz,.51): continue
        plant(kind,px,pz,rng.randf_range(.71,1.26))
        plant(2,px+.1,pz-.1,rng.randf_range(.61,.94))
