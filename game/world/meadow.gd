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
# Flower coordinates belong to the geometry. The simulation only
# queries cells at a boot or paw, never a second guessed planting map.
var blossoms={}
var crowns=[]

class Blossom:
    var base:Vector3
    var head:Vector3
    var shade:Color
    var length:float
    var patch:int
var st
var vertices=0
var shade_a=Color("306235")
var shade_b=Color("b6d65b")
var palette=[
    ["fff9db","fff5d8","fffbed","fffffb"],
    ["fb583c","e43e2d","ff9838","ef4a2b"],
    ["ffbf26","ffdb49","ffd736","ffb936"],
    ["8f9aea","b892df","ba80c9","e6a4d1"],
    ["fb8e96","ffd8a4","fffddd","fc737d"]]
# Shared vertices for the drawing in front of the camera, the near bank
# and the opposite shore. Each excludes its own unnecessary triangles.
var detail=PackedInt32Array()
var bank=PackedInt32Array()
var sky=PackedInt32Array()
func v(p:Vector3,c:Color,k:float)->int:
    st.set_color(Color(c.r,c.g,c.b,k))
    st.add_vertex(p)
    vertices+=1
    return vertices-1
func tri(i:int,j:int,k:int,level=7):
    if level&1:
        detail.append(i)
        detail.append(j)
        detail.append(k)
    if level&2:
        bank.append(i)
        bank.append(j)
        bank.append(k)
    if level&4:
        sky.append(i)
        sky.append(j)
        sky.append(k)

func blade(p,q,off,tone,h):
    st.set_uv(Vector2(p.x,p.z))
    st.set_uv2(Vector2(p.y,h))
    var bow=q-p
    var depth=bow*Vector3(1.,0.,1.)
    var rise=depth.length()
    var mid=p+bow*.568-depth*.293+Vector3.UP*(rise*.227)
    var tip=minf(1.,h*2.72)
    var a=v(p-off,shade_a,0.)
    var b=v(p+off,shade_a,0.)
    var c=v(q,tone,tip)
    var d=v(mid-off*.669,tone.darkened(.251),tip*.384)
    var e=v(mid+off*.581,tone.darkened(.144),tip*.396)
    tri(a,b,d,1)
    tri(d,b,e,1)
    tri(d,e,c,1)
    tri(a,b,c,6)

func leaf(p:Vector3,q:Vector3,r:float,tint:Color,start=.18,end=.94):
    var u=(q-p).cross(Vector3.UP).normalized()*r
    var mid=(p+q)*.5+Vector3.UP*.019
    var dark=tint.darkened(.36)
    var root=v(p,dark,start)
    var a=v(mid-u,tint.darkened(.122),lerpf(start,end,.52))
    var b=v(mid+u,tint,lerpf(start,end,.52))
    var c=v(q,tint.lightened(.145),end)
    var vein=v(mid+Vector3.UP*.005,tint.lightened(.19),lerpf(start,end,.52))
    tri(root,a,vein,1)
    tri(root,vein,b,1)
    tri(a,vein,c,1)
    tri(vein,b,c,1)
    tri(root,a,b,6)
    tri(a,b,c,6)

func flower(p:Vector3,h:float,direct:Vector3,r:float,tone:Color,kind:int):
    var top=p+Vector3.UP*h+direct*.037
    st.set_uv(Vector2(p.x,p.z))
    st.set_uv2(Vector2(p.y,h))
    crowns.back().append([p,top,tone,r])
    var off=Vector3(.0041,0.,.0027)
    var a=v(p-off,shade_a,0.)
    var b=v(p+off,shade_a,0.)
    var c=v(top,Color("82a333"),1.)
    var d=v(top-off*.69,Color("719931"),1.)
    var e=v(top+off*.69,Color("9fb742"),1.)
    tri(a,b,c,4)
    tri(a,b,d,3)
    tri(d,b,e,3)
    var crossbar=off.cross(Vector3.UP)
    tri(v(p-crossbar,shade_a,0.),v(p+crossbar,shade_a,0.),c,1)
    leaf(p+Vector3.UP*.046,p+Vector3.UP*h*.58+direct*.087,.021,Color("719842"),.15,.64)
    leaf(p+Vector3.UP*.071,p+Vector3.UP*h*.69-direct*.094,.018,Color("678f37"),.24,.74)
    var face=(Vector3.UP+direct*rng.randf_range(.18,1.23)).normalized()
    var u=face.cross(Vector3.FORWARD).normalized()
    var z=face.cross(u)
    var petals=8 if kind==3 else 6
    var step=TAU/petals
    var size=[.278,.313,.309,.26,.291][kind-3]
    var warm=Color("ffb622")
    if kind==4:warm=Color("602f32")
    if kind==5:warm=Color("eb791e")
    var heart=v(top+face*(r*.256),warm.lightened(.251),1.)
    var disk=[]
    var under=v(top,tone.darkened(.176),1.)
    for k in petals:
        var t=k*step
        var axis=u*cos(t)+z*sin(t)
        var tangent=-u*sin(t)+z*cos(t)
        # One draw from the original random stream per ray, so changing
        # the number of edge loops never moves a patch or a path.
        var reach=axis*r*rng.randf_range(.83,1.13)
        var up=face*r
        var rim=[.152,.481,.231,.391,.261][kind-3]
        var high=rim+cos(5.*direct.x+k*3.717)*.113
        var width=[.28,.474,.391,.359,.454][kind-3]
        var across=tangent*r*width
        var point=top+reach+up*high
        var centre=top+reach*.704+up*(high*.446)
        var cradle=top+reach*.153+up*.064
        var side=cos(4.*direct.z+2.5*k)
        var paper=tone.lightened(.033*side) if side>.0 else tone.darkened(-.091*side)
        var left=v(centre+across+up*.126,paper,1.)
        var right=v(centre-across+up*.104,paper.lightened(.038),1.)
        var end=v(point,paper.lightened(.117),1.)
        var l=v(point+across*.671-reach*.064+up*.068,paper.lightened(.094),1.)
        var m=v(point-across*.591-reach*.052+up*.027,paper.lightened(.071),1.)
        var trough=v(centre-up*.004,paper.darkened(.029),1.)
        var start=v(cradle,paper.darkened(.191),1.)
        tri(start,left,trough,1)
        tri(start,trough,right,1)
        tri(left,trough,l,1)
        tri(l,trough,end,1)
        tri(end,trough,m,1)
        tri(m,trough,right,1)
        tri(under,left,right,2)
        tri(left,end,right,2)
        tri(under,v(point+across*.93,paper,1.),v(point-across*.93,paper,1.),4)
        var rim_id=v(top+axis*r*size+up*.111,warm.darkened(.109+.064*side),1.)
        disk.append(rim_id)
        if kind==4 or kind==3:
            var bud=top+axis*r*(size*.751)+up*.19
            tri(v(bud-up*.008,warm,1.),v(bud+tangent*.005,warm,1.),v(bud+up*.083,Color("ffe86f"),1.),1)
    for k in petals:tri(heart,disk[k],disk[(k+1)%petals])

func make_mesh(which:int):
    crowns.append([])
    vertices=0
    detail.clear()
    bank.clear()
    sky.clear()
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
        blade(p,q,off,t,h)
    if which>2:
        for k in 5:
            var a=rng.randf()*TAU
            var dir=Vector3(cos(a),0.,sin(a))
            var p=dir*rng.randf_range(.03,.331)-.047*Vector3.UP
            var h=rng.randf_range(.29,.46)
            var r=rng.randf_range(.038,.064)
            var tint=Color(palette[which-3][rng.randi()%4])
            flower(p,h,dir,r,tint,which)
    var data=st.commit_to_arrays()
    var mesh=ArrayMesh.new()
    data[Mesh.ARRAY_INDEX]=detail
    var levels={.0038:bank,.0117:sky} if which>2 else {.0036:sky}
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data,[],levels)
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
    # Approximate the local tangent over the diameter of a clump.
    # Each separate stalk then starts on that plane and grows upwards.
    var normal
    if type>=3 or z>48.:
        var reach=.19*scale_hint
        normal=Vector3(land.height(x-reach,z)-land.height(x+reach,z),reach*2.,
            land.height(x,z-reach)-land.height(x,z+reach))
    else:normal=land.normal[land.offset(x,z)]
    var grade=Vector2(-normal.x,-normal.z)/maxf(.01,normal.y)
    grade=grade.limit_length(.91)
    var steep=Vector3(grade.x,.0,grade.y)
    var slope=Vector2(steep.dot(t.basis.x),steep.dot(t.basis.z))/scale_hint
    # The fourth channel varies how far two adjacent tufts can yield.
    var pressure=.914+.083*cos(x*15.31+z*7.06)
    batch[id].append([t,Color(slope.x,slope.y,0.,pressure)])
    if type>=3:
        for bloom in crowns[type]:
            var stalk=Blossom.new()
            var rise=Vector3.UP*slope.dot(Vector2(bloom[0].x,bloom[0].z))
            stalk.base=t*(bloom[0]+rise)
            stalk.head=t*(bloom[1]+rise)
            stalk.shade=bloom[2]
            stalk.length=bloom[3]*scale_hint
            stalk.patch=type
            var cell=Vector2i(floori(stalk.base.x),floori(stalk.base.z))
            if not blossoms.has(cell):blossoms[cell]=[]
            blossoms[cell].append(stalk)
func spawn():
    for key in batch:
        var group=batch[key]
        if group.size()<1: continue
        var buf=MultiMesh.new()
        buf.transform_format=MultiMesh.TRANSFORM_3D
        # Explicit white avoids an implicit black multiplier on vertex
        # colours when packed instance data is enabled under OpenGL.
        buf.use_colors=true
        buf.use_custom_data=true
        buf.mesh=library[key.y]
        buf.instance_count=group.size()
        for i in group.size():
            buf.set_instance_transform(i,group[i][0])
            buf.set_instance_color(i,Color.WHITE)
            buf.set_instance_custom_data(i,group[i][1])
        var node=MultiMeshInstance3D.new()
        node.multimesh=buf
        node.material_override=mat
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.visibility_range_end=26. if key.y<2 else 31.
        if town.kit.detail==0:
            node.visibility_range_end=13.74 if town.kit.software else 22.
        node.extra_cull_margin=.584
        if key.y>=3:node.lod_bias=1.31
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
