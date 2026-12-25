extends RefCounted
## The same little cut-out from the kneading board to the last
## mouthful of tea. Five landing positions clear the first bite.
const FILE=preload("res://assets/props/frills.glb")
const NAMES=["爪印","杏花","海燕","小鲸鱼"]
# Centre height and slope of the upper dough measured at the cutter.
# The middle one is cut along x = .42 mm with the shared pastry.
const PIE=[Vector3(.094,.142,-.146),Vector3(.094,.138,-.079),Vector3(.095,.0,-.382),Vector3(.094,.023,-.246),Vector3(.094,-.257,-.081)]
const ROLL=[Vector3(.101,.024,-.081),Vector3(.098,.031,-.096),Vector3(.101,.0,-.143),Vector3(.103,-.057,-.2),Vector3(.106,-.351,-.314)]
const ANGLES=[-.91,-.5,.0,.5,.91]
const SHARE=["A","B"]
static func place(kind:int,i:int)->Transform3D:
    var r=.0745 if not kind else .0652
    var a=ANGLES[i]
    var v=PIE[i] if not kind else ROLL[i]
    var up=Vector3(-v.y,1.,-v.z).normalized()
    var m=Basis(Quaternion(Vector3.UP,up))*Basis(Vector3.UP,a*.19)
    return Transform3D(m,Vector3(sin(a)*r,v.x,cos(a)*r))
static func off(bun):
    var raised=bun.get_node_or_null("Trimming")
    if raised:raised.free()
static func tint(bun,paint):
    var obj=bun.get_node_or_null("Trimming")
    if obj:
        for layer in obj.get_children():
            if layer is MeshInstance3D:layer.material_override=paint
static func mount(b,kit,bun,i,paint=null,slice=-1):
    var code=b.trimmings[i] if i>=0 and i<b.tray.size() else 0
    var old=bun.get_node_or_null("Trimming")
    if old:
        if old.get_meta("floret",0)==code and old.get_meta("kind",-1)==b.tray[i]:return old
        old.free()
    if not code:return
    var spot=floori((code-1)*.25)
    var style="Floret"+str(b.flower_at(i))
    if slice>=0:
        if spot==2:style+=SHARE[slice]
        elif (spot<2)!=(slice==0):return
    var obj=kit.make(style,bun)
    obj.name="Trimming"
    obj.set_meta("floret",code)
    obj.set_meta("kind",b.tray[i])
    obj.transform=place(b.tray[i],spot)
    if paint:tint(bun,paint)
    return obj
