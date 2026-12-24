extends RefCounted
## An elastic ribbon follows a metal spout or a moving honey dipper.
static func make(parent):
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://shaders/syrup.gdshader")
    var tube=CylinderMesh.new()
    tube.top_radius=1.
    tube.bottom_radius=.796
    tube.height=1.
    tube.radial_segments=14
    var strand=MeshInstance3D.new()
    strand.name="RibbonOfHoney"
    strand.mesh=tube
    strand.material_override=mat
    strand.hide()
    parent.add_child(strand)
    return strand
static func pour(strand,a:Vector3,b:Vector3,r:float):
    var length_value=a.distance_to(b)
    if length_value<.001 or r<.00003:
        strand.hide()
        return
    var axis=(a-b)/length_value
    var spin=Basis(Quaternion(Vector3.UP,axis))
    strand.global_transform=Transform3D(spin*Basis.from_scale(Vector3(r,length_value,r)),a.lerp(b,.5))
    strand.show()
