extends RefCounted
## Four moving paper creases. The station and shop share the model,
## including the colour of the neighbour who folded this one.
const UP=Vector3.UP
var trunk:Node3D
var left=[]
var right=[]
var phase=.0
var place=Vector3.ZERO
var number=0
func make(kit,parent,i):
    number=i
    phase=PI*i*.613
    trunk=kit.make("PaperFold",parent)
    trunk.hide()
    for side in [-1,1]:
        var pair=left if side==-1 else right
        for part in ["ForeFold","HindFold"]:
            var nest=Node3D.new()
            trunk.add_child(nest)
            if side==-1:nest.scale=Vector3(-1.,1.,1.)
            pair.append(kit.make(part+str(i),nest))

func flutter(dt,tick,quiet,energy,gliding):
    phase+=dt*TAU*(.467+2.713*energy+.83*gliding+.117*number)
    var breathing=.125+.166*sin(tick*1.579+number*.61)
    var a=.277 if quiet else lerpf(breathing,.473+.887*cos(phase),energy)
    # The leading edges meet first. Let the tail fold follow, leaving
    # an air pocket in the middle of the upstroke. Keep the antennae clear.
    var h=.319 if quiet else lerpf(.214,.347+.766*cos(phase-.426),energy)
    for pair in [left,right]:
        pair[0].rotation.y=-a
        pair[1].rotation.y=-h
    return .171+.161*sin(phase)*(.0 if quiet else energy)

func fly(p,turn,size):
    trunk.global_transform=Transform3D(turn*maxf(.011,size),p)
    place=p
