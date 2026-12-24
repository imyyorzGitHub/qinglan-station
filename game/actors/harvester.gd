extends RefCounted
## The approach, two-handed push and release all happen in the field.
## Sample the real nine-sided Blender trunk, including its lean. A wrist
## target follows the point on the actual bark through the tree's recoil.
const Cradle=preload("res://actors/cradle.gd")
const STRIKE=.217
const RELEASE=.477
const SPAN=.693
var bark=[]
var middle=Vector3.ZERO
var branch=-1
var time=.0
var active=false
var struck=false
var hands=[]
var normals=[]
var gap=.0
var start_yaw=.0
var contacts=0
var turns=0
var from_point=Vector3.ZERO

func sample(tree):
    if bark.size(): return
    var src=tree.get_node("Frame").mesh.get_faces()
    var lo=Vector3.INF
    var hi=-Vector3.INF
    for j in range(0,src.size(),3):
        var a:Vector3=src[j]
        var b:Vector3=src[j+1]
        var c:Vector3=src[j+2]
        if minf(a.y,minf(b.y,c.y))>1.34 or maxf(a.y,maxf(b.y,c.y))<.62: continue
        if (a+b+c).length_squared()>21.: continue
        bark.append([a,b,c])
        for p in [a,b,c]:
            if absf(p.y-1.)<.183:
                lo=lo.min(p)
                hi=hi.max(p)
    if lo!=Vector3.INF: middle=Vector3((lo.x+hi.x)*.5,.0,(lo.z+hi.z)*.5)
func center(tree):
    return tree.position+Basis(Vector3.UP,tree.rotation.y)*middle
func stand(g,j):
    var tree=g.town.green.trees[j]
    sample(tree)
    var target=center(tree)
    var axis=g.hero.body.position-target
    axis.y=.0
    if axis.length_squared()<.0001: axis=Vector3.BACK
    axis=axis.normalized()
    for k in [0,1,-1,2,-2,3,-3,4]:
        var dir=axis.rotated(Vector3.UP,k*PI*.25)
        var p=target+dir*.539
        var away=p-tree.position
        if away.length()<.514: p=tree.position+away.normalized()*.514
        if g.nav.navigable(p): return g.land.at(p.x,p.z)
    return g.town.landmarks["apricot"+str(j)]
func guide(g,j):
    var h=g.hero
    var tree=g.town.green.trees[j]
    var p=stand(g,j)
    var v=h.body.position-p
    v.y=0.
    if v.length()<.045: return false
    var dir=(p-center(tree)).normalized()
    var q=p+dir*.29
    q.y=g.land.floor_y(q.x,q.z)
    if not h.go(q,3.93): return false
    if v.length()<.723 and v.dot(p-center(tree))>=-.025:
        h.route=PackedVector3Array([p])
    else:
        h.route.append(p)
    h.approach=.03
    g.quest.cool=.0
    g.quest.auto_tag="apricot"+str(j)
    h.halt=.0
    return true
func contact(a:Vector3,d:Vector3):
    var best=INF
    var point=a+d*.366
    var face=-d
    for tri in bark:
        var found=Geometry3D.ray_intersects_triangle(a,d,tri[0],tri[1],tri[2])
        if found==null: continue
        var dist=a.distance_squared_to(found)
        if dist>=best: continue
        best=dist
        point=found
        face=(tri[1]-tri[0]).cross(tri[2]-tri[0]).normalized()
        if face.dot(d)>.0: face=-face
    return [point,face]
func begin(g,j):
    if active or g.book.fell(j): return
    if guide(g,j): return
    var h=g.hero
    var tree=g.town.green.trees[j]
    h.hold_still(.623)
    h.body.pose("shake",SPAN)
    from_point=h.body.position
    time=.0
    struck=false
    active=true
    branch=j
    start_yaw=h.body.rotation.y
    hands.clear()
    normals.clear()
    g.quest.cool=SPAN
    var axis=center(tree)-from_point
    axis.y=.0
    axis=axis.normalized()
    var left=Vector3.UP.cross(axis)
    for s in [-1.,1.]:
        var origin=from_point+Vector3.UP*(1.003+.041*s)+left*s*.095
        var pair=contact(tree.to_local(origin),tree.basis.inverse()*axis)
        hands.append(pair[0])
        normals.append(pair[1])
    turns+=1
func update(g,dt):
    if not active: return
    var girl=g.hero.body
    if g.mode!="field" or girl.position.distance_squared_to(from_point)>.25:
        active=false
        return
    time+=dt
    var tree=g.town.green.trees[branch]
    var d=center(tree)-girl.position
    girl.rotation.y=lerp_angle(start_yaw,atan2(d.x,d.z),smoothstep(.0,.158,time))
    g.hero.focus=tree.position+Vector3.UP*(1.42+.6*smoothstep(.29,.73,time))
    if time>=STRIKE and not struck:
        struck=true
        g.quest.shake(branch)
    if time>=SPAN: active=false
func press(g):
    if not active: return
    var tree=g.town.green.trees[branch]
    var girl=g.hero.body
    var b=girl.sk
    var reach=smoothstep(.014,STRIKE,time)*(1.-smoothstep(RELEASE,SPAN,time))
    if reach<.0001: return
    var push=smoothstep(.113,.267,time)*(1.-smoothstep(.385,.602,time))
    var give=.5+.5*cos((time-.251)*26.)
    var effort=push*(.81+.19*give)
    var drive=effort*.172-.031*reach
    var pelvis=b.get_bone_pose_position(0)
    b.set_bone_pose_position(0,pelvis+Vector3(.0,-.026*effort,.033*effort))
    for key in ["Spine","Chest"]:
        var idx=girl.index[key]
        b.set_bone_pose_rotation(idx,b.get_bone_pose_rotation(idx)*Quaternion(Vector3.RIGHT,drive*.5))
    var inverse=girl.global_transform.affine_inverse()*tree.global_transform
    for i in 2:
        var side=[-1.,1.][i]
        var suffix="L" if side>0. else "R"
        var pad=Vector3(-.022*side,-.046,.009)
        var spot=inverse*hands[i]
        var through=-(inverse.basis*normals[i]).normalized()
        # Palm faces into the tree. Fingertips point up along the bark.
        var finger=Vector3.UP.slide(through).normalized()
        var u=-through*side
        var v=-finger
        var palm=Basis(u,v,u.cross(v))*Basis(Vector3.RIGHT,-side*.106)
        var lead=Vector3(.0,-.061,-.139)*(1.-smoothstep(.087,STRIKE,time))
        var wrist=spot+lead-palm*pad
        var elbow=Vector3(side*.676,-.821,-.496)
        girl.fingers(side,suffix,.097,.118)
        Cradle.solve(girl,side,wrist,palm,elbow,reach)
        if reach>.9999:
            var at=girl.bone("Hand"+suffix)*pad
            gap=maxf(gap,at.distance_to(spot))
            contacts+=1
