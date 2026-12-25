extends Node2D
## Draw impressions only when the ink or pointer changes. This one texture
## is shared by the paper proof, the cloth at the door and pastry wrappers.
const Plate=preload("res://systems/hallmark.gd")
const ATLAS=preload("res://assets/props/seals.svg")
const PAPER=Color("fff3d7")
var last=-1
var surface
var plate
var preview=[]
var pinned=false
static func region(i):
    return Rect2((i%3)*256.,floori(i/3.)*256.,256.,256.)
static func ink(i):
    return Color(Plate.INKS[i])
func setup(parent,design):
    plate=design
    surface=SubViewport.new()
    surface.name="PrintingPlate"
    surface.size=Vector2i(Plate.SIDE,Plate.SIDE)
    surface.disable_3d=true
    surface.render_target_update_mode=SubViewport.UPDATE_ONCE
    parent.add_child(surface)
    surface.add_child(self)
func paper():
    return surface.get_texture()
func display(proof,pinned_down=false):
    var changed=last!=plate.changed or preview!=proof or pinned_down!=pinned
    if not changed:return
    pinned=pinned_down
    preview=proof
    last=plate.changed
    surface.render_target_update_mode=SubViewport.UPDATE_ONCE
    queue_redraw()
func _draw():
    draw_rect(Rect2(0.,0.,Plate.SIDE,Plate.SIDE),PAPER)
    for rec in plate.marks:impression(rec)
    if plate.line and plate.line[0]==Plate.BRUSH:impression(plate.line)
    if preview:
        impression(preview,.46 if not pinned else .74)
        var r=Plate.WIDTH[preview[2]]*.531 if preview[0]!=Plate.BRUSH else maxf(10.,Plate.NIB[preview[2]]*.5+6.)
        var p=Vector2(preview[4],preview[5])
        var d=TAU*preview[3]/Plate.TURNS
        for i in 4:
            var a=i*PI*.5+d
            draw_arc(p,r,a-.214,a+.214,14,Color("236754"),2.6,true)
            draw_line(p+Vector2.from_angle(a)*(r-4.7),p+Vector2.from_angle(a)*(r+4.7),Color("236754"),2.3,true)
func impression(rec,amount=1.):
    var i=rec[0]
    var c=ink(rec[1])
    c.a=amount
    if i==Plate.BRUSH:
        var pts=PackedVector2Array()
        for k in range(4,rec.size(),2):
            pts.append(Vector2(rec[k],rec[k+1]))
        var w=float(Plate.NIB[rec[2]])
        if pts.size()>1:draw_polyline(pts,c,w,true)
        for p in pts:draw_circle(p,w*.5,c,true,-1.,true)
        return
    var d=float(Plate.WIDTH[rec[2]])
    draw_set_transform(Vector2(rec[4],rec[5]),float(rec[3])*TAU/Plate.TURNS)
    draw_texture_rect_region(ATLAS,Rect2(-d*.5,-d*.5,d,d),region(i),c)
    draw_set_transform(Vector2.ZERO)
