extends Control
## Small vector stamps shared by mouse and touch controls.
var glyph:=""
var ink:=Color.WHITE
var weight:=1.9

func poly(a:Array,closed:=false,fill:=false):
    var path:=PackedVector2Array()
    for v in a:path.append(Vector2(v[0],v[1]))
    if fill:draw_colored_polygon(path,ink)
    if closed:path.append(path[0])
    draw_polyline(path,ink,weight,true)
    if not closed:
        draw_circle(path[0],weight*.49,ink,true,-1,true)
        draw_circle(path[path.size()-1],weight*.49,ink,true,-1,true)
func circ(x:float,y:float,r:float,fill:=false):
    draw_circle(Vector2(x,y),r,ink,fill,-1.0 if fill else weight,true)
func arc(x:float,y:float,r:float,a:float,b:float):
    draw_arc(Vector2(x,y),r,a,b,28,ink,weight,true)
func _draw():
    var d:=minf(size.x,size.y)
    var t:=d/32.
    draw_set_transform((size-Vector2(d,d))*.5,0,Vector2(t,t))
    match glyph:
        "arrow":
            poly([[4,16],[27,16]]);poly([[18,7],[27,16],[18,25]])
        "back":
            poly([[27,16],[5,16]]);poly([[14,7],[5,16],[14,25]])
        "go":
            poly([[12,7],[21,16],[12,25]])
        "close":
            poly([[7,7],[25,25]]);poly([[7,25],[25,7]])
        "pause":
            poly([[11,7],[11,25]]);poly([[21,7],[21,25]])
        "tick":
            poly([[4,17],[12,24],[28,7]])
        "ring":
            circ(16,16,12)
            poly([[10,16],[14,20],[23,11]])
        "map":
            poly([[3,7],[11,4],[21,8],[29,5],[29,25],[21,28],[11,24],[3,27]],true)
            poly([[11,4],[11,24]]);poly([[21,8],[21,28]])
        "mail","mail_fill":
            poly([[3,7],[29,7],[29,25],[3,25]],true)
            poly([[3,8],[16,18],[29,8]])
            poly([[4,24],[12,15]]);poly([[28,24],[20,15]])
        "speaker","silent":
            poly([[4,12],[10,12],[17,6],[17,26],[10,20],[4,20]],true)
            if glyph=="speaker":
                arc(16,16,7,-.88,.88);arc(16,16,12,-.82,.82)
            else:
                poly([[22,12],[29,20]]);poly([[29,12],[22,20]])
        "book":
            poly([[16,8],[10,5],[3,5],[3,24],[10,24],[16,27],[22,24],[29,24],[29,5],[22,5]],true)
            poly([[16,8],[16,27]])
            poly([[7,10],[12,11]]);poly([[20,11],[25,10]])
        "gear":
            circ(16,16,4.8)
            var p:=[]
            for i in 32:
                var a:=TAU*(i+.5)/32.
                var r:=13.15 if (i+1)%4<2 else 10.4
                p.append([16+cos(a)*r,16+sin(a)*r])
            poly(p,true)
        "reset":
            arc(16,16,11.5,-2.82,2.89)
            poly([[4,5],[4,13],[12,13]])
        "home":
            poly([[3,15],[16,4],[29,15]])
            poly([[7,12],[7,27],[13,27],[13,19],[19,19],[19,27],[25,27],[25,12]])
        "tip":
            arc(16,12,9.25,2.23,7.194)
            poly([[10.3,19.3],[12,24],[20,24],[21.7,19.3]])
            poly([[13,28],[19,28]]);poly([[13,14],[16,17],[19,14]])
            poly([[16,17],[16,23]])
        "full":
            poly([[4,12],[4,5],[11,5]]);poly([[21,5],[28,5],[28,12]])
            poly([[4,20],[4,27],[11,27]]);poly([[21,27],[28,27],[28,20]])
        "pin":
            arc(16,13,9.5,2.41,7.016)
            poly([[8.9,19.4],[16,28],[23.1,19.4]])
            circ(16,13,3.2)
        "feather":
            poly([[3,28],[21,10]])
            poly([[7,24],[8,15],[18,5],[27,4],[27,12],[23,16],[18,16],[21,18],[15,23],[7,24]])
        "star":
            poly([[16,2],[19,12],[29,16],[19,19],[16,30],[13,19],[3,16],[13,12]],true,true)
        "leaf":
            poly([[4,27],[21,11]])
            poly([[9,22],[8,15],[12,9],[18,6],[28,4],[26,16],[22,21],[15,23],[9,22]])
        "flag":
            poly([[7,28],[7,5],[14,4],[21,7],[28,5],[28,19],[21,21],[14,18],[7,19]])
        "sun":
            circ(16,16,6.8)
            for i in 8:
                var a:=PI*i/4
                poly([[16+10*cos(a),16+10*sin(a)],[16+13.8*cos(a),16+13.8*sin(a)]])
        "train":
            poly([[6,21],[6,7],[10,4],[22,4],[26,7],[26,21],[23,24],[9,24]],true)
            poly([[6,15],[26,15]]);poly([[16,5],[16,15]])
            circ(11,19.5,1.25,true);circ(21,19.5,1.25,true)
            poly([[9,24],[5,29]]);poly([[23,24],[27,29]])
        "photo":
            poly([[3,9],[9,9],[12,5],[20,5],[23,9],[29,9],[29,26],[3,26]],true);circ(16,17,5.5)
        "plus":
            poly([[5,16],[27,16]]);poly([[16,5],[16,27]])
        "minus":poly([[5,16],[27,16]])
        "save":
            poly([[5,19],[5,26],[27,26],[27,19]])
            poly([[16,4],[16,21]]);poly([[9,14],[16,21],[23,14]])
