extends RefCounted
## Two faces, one sheet. A turn never replaces the viewport used for the PNG.
const Paper=preload("res://ui/return_ticket.gd")
const DURATION=.595
const RIBS=25
var reverse
var letter=false
var angle=.0
var mesh

func clear():
    if is_instance_valid(reverse):
        reverse.board.queue_free()
    reverse=null
    mesh=null
    letter=false
    angle=.0

func open(f):
    if not f.photo.possible(f) or f.photo.winding:return
    if not is_instance_valid(reverse):
        reverse=Paper.new()
        reverse.build(f.g)
        reverse.print_face(f.before,f.index,-1,f.photo,true)
    letter=not letter
    f.g.sound.play("letter",-4.2,1.083 if letter else .927)
    if f.g.prefs.reduced:angle=1. if letter else .0

func tick(f,dt):
    if not is_instance_valid(reverse):return
    var target=1. if letter else .0
    if f.g.prefs.reduced:angle=target
    else:angle=move_toward(angle,target,dt/DURATION)

static func projection(u,v,size,phi):
    # Rotate the long edge through the lens, holding the spine level.
    var x=(u-.5)*size.x
    var sn=sin(phi)
    var distance=size.x*3.74
    var lift=sn*size.y*.032
    var z=-sn*x
    var scale=distance/(distance-z)
    return Vector2(x*cos(phi),(v-.5)*size.y-lift)*scale

func draw(ui,f,width,height):
    var dims=Vector2(width,height)
    var halfway=angle>=.5
    var face=reverse if halfway else f.printer
    var stock=face.board.get_texture()
    var t=PI*smoothstep(.0,1.,angle)
    if angle<=.0001 or angle>=.9999:
        ui.box(-width*.5+2.,-height*.5+4.,width,height,Color("865633"),19,Color("654427"),3,17)
        ui.draw_texture_rect(stock,Rect2(-dims*.5,dims),false)
        return
    if absf(cos(t))*width<4.:
        var x=.0 if halfway else 1.
        ui.line(Vector2(x,-height*.587),Vector2(x,height*.526),Color("f5d090"),3.)
        return
    var paper=PackedVector2Array()
    var coordinates=PackedVector2Array()
    var ink=PackedColorArray()
    var indices=PackedInt32Array()
    var tilt=sin(t)
    for rib in RIBS+1:
        var u=rib/float(RIBS)
        var highlight=exp(-pow(4.*(u+.36-angle*1.72),2.))
        var gain=1.-(.124+u*.132)*tilt+.17*highlight*tilt
        for v in [0.,1.]:
            paper.append(projection(u,v,dims,t))
            coordinates.append(Vector2(1.-u if halfway else u,v))
            ink.append(Color(gain,gain,gain-.056*tilt))
        if rib<RIBS:
            var i=rib*2
            indices.append_array(PackedInt32Array([i,i+2,i+1,i+1,i+2,i+3]))
    var delta=Vector2(2.+tilt*5.,7.+tilt*13.)
    ui.poly([paper[0]+delta,paper[1]+delta,paper[-1]+delta,paper[-2]+delta],Color("060e0c49"))
    if not mesh:mesh=ArrayMesh.new()
    mesh.clear_surfaces()
    var data=[]
    data.resize(Mesh.ARRAY_MAX)
    data[Mesh.ARRAY_VERTEX]=paper
    data[Mesh.ARRAY_TEX_UV]=coordinates
    data[Mesh.ARRAY_COLOR]=ink
    data[Mesh.ARRAY_INDEX]=indices
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    ui.draw_mesh(mesh,stock)
