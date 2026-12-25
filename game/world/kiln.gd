extends RefCounted
## A lens that can just see over the oven should still see its whole
## silhouette. Only dissolve it when it actually covers Xiaoman. All
## surfaces share a mask, down to the little brass studs on the door.
var level=.0
var obscured=false
var requested=-1.
var shell:TriangleMesh
var count=0
var to_local:Transform3D

func bake(oven:Node3D):
    # Build just once. The lid opens in the fixed baking shot, where
    # there is no chase camera and the stove always stays visible.
    to_local=oven.global_transform.affine_inverse()
    var faces=PackedVector3Array()
    for piece in oven.find_children("*","MeshInstance3D",true,false):
        var pose=to_local*piece.global_transform
        faces.append_array(pose*piece.mesh.get_faces())
    count=faces.size()/3
    shell=TriangleMesh.new()
    shell.create_from_faces(faces)

func crosses(eye:Vector3,stand:Vector3,keep:bool)->bool:
    var from=to_local*eye
    var base=to_local*stand
    var across=Vector3.UP.cross(from-base).normalized()
    # Six samples protect the face and upper body. Widen the window
    # slightly on the way out to avoid flicker on the last brick.
    for high in [1.38,.985]:
        var target=base+Vector3.UP*high
        if shell.intersect_segment(from,target):return true
        var span=across*((.193 if high>1.2 else .117)+(.108 if keep else .0))
        if shell.intersect_segment(from,target+span) or shell.intersect_segment(from,target-span):return true
    return false

func update(lens,dt):
    var town=lens.paths.town
    if not town.oven:return
    var eye=lens.cam.position
    var stand=lens.hero.body.global_position
    if lens.style!="follow" or stand.distance_squared_to(town.oven.global_position)>144.:
        level=.0
        obscured=false
    else:
        if not shell:bake(town.oven)
        obscured=crosses(eye,stand,obscured)
        var target=1. if obscured else .0
        var seconds=.137 if obscured else .245
        level=target if lens.instant else move_toward(level,target,dt/seconds)
    if level!=requested:
        town.kit.shade_oven(smoothstep(.0,1.,level))
        requested=level
