extends Control
## Drag a production plan through the intersection of both resource half-planes.
signal moved(x:float,y:float)
const U=preload("res://ui/paper.gd")
const L=preload("res://core/linear.gd")
const ORIGIN:=Vector2(50,351)
const UNIT:=72.
const MAX:=4.5
const BUDGET:=Color("#207cb0")
const REACH:=Color("#ac542f")
var dragging:=false
var cursor:=Vector2(1.,1.)
var memory:=Vector2(-1.,-1.)
var weight:=3.
var corners:=L.corners([[1,1,4],[2,1,6]])

func _ready():
    mouse_default_cursor_shape=Control.CURSOR_CROSS
    focus_mode=Control.FOCUS_ALL

func at(v:Vector2)->Vector2:
    return ORIGIN+Vector2(v.x,-v.y)*UNIT
func letter(p:Vector2,s:String,col:Color=U.SOFT,sz:int=15):
    draw_string(U.BOLD,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func line(c:float,k:float,d:float,col:Color,dotted:bool):
    var low:=maxf(0.,(d-k*MAX)/c)
    var high:=minf(MAX,d/c)
    if high<low+.0001:return
    var a:=at(Vector2(low,(d-c*low)/k))
    var b:=at(Vector2(high,(d-c*high)/k))
    if dotted:draw_dashed_line(a,b,col,2.85,9.,true,true)
    else:draw_line(a,b,col,3.2,true)

func _draw():
    var pts:=PackedVector2Array()
    for pt in corners:pts.append(at(pt))
    draw_colored_polygon(pts,Color("#bde3c7"))
    for j in 10:
        var i:=j*.5
        var c:=Color("#879d8e53") if j%2==0 else Color("#99a58932")
        draw_line(at(Vector2(0,i)),at(Vector2(MAX,i)),c,1.1)
        draw_line(at(Vector2(i,0)),at(Vector2(i,MAX)),c,1.1)
        if j%2==0:
            letter(at(Vector2(i,0))+Vector2(-6,23),str(j/2))
            if j>0:letter(at(Vector2(0,i))+Vector2(-24,6),str(j/2))
    letter(at(Vector2(.5,.65)),"可行域",Color("#548768"),17)
    for d in [Vector2.RIGHT,Vector2.UP]:
        var end:Vector2=ORIGIN+d*(UNIT*MAX+13.)
        draw_line(ORIGIN,end,U.BODY,2,true)
        draw_colored_polygon([end+d*3.,end-d*8.+d.orthogonal()*5.,end-d*8.-d.orthogonal()*5.],U.BODY)
    letter(Vector2(397,360),"x",U.INK,21)
    letter(Vector2(25,22),"y",U.INK,21)
    line(1,1,4,BUDGET,false)
    line(2,1,6,REACH,false)
    var amount:=cursor.x*weight+cursor.y*2.
    line(weight,2,amount,Color("#76588c"),true)
    for p in pts:
        draw_circle(p,6,U.MOSS,true,-1,true)
        draw_circle(p,3,U.PAPER,true,-1,true)
    if memory.x>=0:
        draw_circle(at(memory),11,U.RUST,false,3,true)
        draw_circle(at(memory),4,U.RUST,true,-1,true)
    var active:=at(cursor)
    var col:=U.MOSS if cursor.x+cursor.y<=4.00001 and 2*cursor.x+cursor.y<=6.00001 else U.RED
    draw_circle(active,17,Color(col,.18),true,-1,true)
    draw_circle(active,11,col,true,-1,true)
    draw_circle(active,7,U.CREAM,true,-1,true)
    draw_circle(active,3.5,col,true,-1,true)
    if has_focus():draw_circle(active,15,Color("#d2a140"),false,1.7,true)

func locate(p:Vector2,snap:=true):
    var v=(p-ORIGIN)*Vector2(1,-1)/UNIT
    v=v.clamp(Vector2.ZERO,Vector2(MAX,MAX))
    for pt in corners:
        if snap and at(pt).distance_to(p)<8.:
            v=pt
            break
    moved.emit(snappedf(v.x,.1),snappedf(v.y,.1))

func _gui_input(event):
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        dragging=event.pressed
        if dragging:
            grab_focus()
            locate(event.position)
        accept_event()
    if event is InputEventMouseMotion and dragging:
        locate(event.position)
        accept_event()
    if event is InputEventKey and event.pressed:
        var d={KEY_LEFT:Vector2.LEFT,KEY_UP:Vector2.UP,KEY_RIGHT:Vector2.RIGHT,KEY_DOWN:Vector2.DOWN}.get(event.keycode)
        if d!=null:
            locate(at(cursor)+d*UNIT*(1. if event.shift_pressed else .1),false)
            accept_event()
