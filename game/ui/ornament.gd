extends Control
## Hand-drawn map marks, dotted postal route, compass and title flourishes.
const U=preload("res://ui/paper.gd")
var mode="map"
var filled:Array=[]
var anchors:=[Vector2(160,236),Vector2(468,180),Vector2(776,243),Vector2(1088,177)]
var water:=Color("#76afaf55")
func line(points:Array,color:Color,width:=2.):
    draw_polyline(PackedVector2Array(points),color,width,true)

func branch(at:Vector2,s:float,ink:Color):
    var path:=[]
    for i in range(30):
        var t=i/29.
        path.append(at+Vector2(t*74*s,-t*t*20))
    line(path,ink,2.6)
    for k in range(5):
        var p:Vector2=path[4+k*5]
        for j in [-1,1]:
            var ray:=Vector2(12.*s,8*j-4.)
            var center:=p+ray*.61
            var offset:=ray.orthogonal().normalized()*2.94
            var poly=PackedVector2Array([p,center+offset,p+ray*1.25,center-offset])
            draw_colored_polygon(poly,ink)

func wave(at:Vector2):
    for j in 3:
        draw_arc(at+Vector2(19*j,0),12.,.669,PI-.669,15,water,1.7,true)

func pine(at:Vector2,scale_f:=1.):
    var ink=Color("#557a566e")
    for j in 3:
        var v=at-Vector2(0,10*j+12)*scale_f
        var w=13-j*2.
        line([v+Vector2(-w,7)*scale_f,v-Vector2(0,10)*scale_f,v+Vector2(w,7)*scale_f],ink,2.0)
    draw_line(at,at-Vector2(0,40)*scale_f,ink,1.8,true)

func _draw():
    if mode=="title":
        branch(Vector2(113,41),-1.,U.PAPER)
        branch(Vector2(408,41),1.,U.PAPER)
        for p in [Vector2(14,12),Vector2(505,15)]:
            draw_circle(p,2.6,U.SUN,true,-1,true)
        return
    if mode=="map":
        # Coastal hatching around a meandering post road.
        var track:=[]
        var coords:=[Vector2(-14,253),Vector2(160,235),Vector2(468,180),Vector2(776,243),Vector2(1088,177),Vector2(1261,188)]
        for i in range(1,coords.size()-2):
            for j in range(81):
                track.append(coords[i].cubic_interpolate(coords[i+1],coords[i-1],coords[i+2],j/80.))
        line(track,Color("#fffdf2"),18.)
        line(track,Color("#dec692"),11.)
        draw_polyline(track,Color("#fff1c9"),6.,true)
        for j in range(0,track.size(),5):
            draw_circle(track[j],2.7,U.RUST,true,-1,true)
        for j in range(5):
            var path:=[]
            for k in range(129):
                var x:float=k*9.5
                var y:float=366.+21*sin(x*.015+.218*j)+11*cos(x*.032+.262*j)+4*j
                path.append(Vector2(10+x,y))
            line(path,Color("#8ab0a32f"),1.8)
        for p in [Vector2(141,48),Vector2(716,55),Vector2(809,31),Vector2(243,387),Vector2(935,383),Vector2(630,379)]:wave(p)
        for p in [Vector2(34,153),Vector2(75,172),Vector2(321,100),Vector2(621,253),Vector2(945,133),Vector2(1198,295)]:
            pine(p,1.05)
            pine(p+Vector2(23,6),.68)
        var rose:=Vector2(1129,333)
        var color:=Color("#9976519a")
        for radius in [34.,39.]:draw_circle(rose,radius,color,false,1.4,true)
        for i in 8:
            var d=Vector2.UP.rotated(i*PI/4.)
            var t=d.orthogonal()
            var r=46 if i%2==0 else 29
            draw_colored_polygon(PackedVector2Array([rose+t*5.,rose+d*r,rose-t*5.]),color)
            draw_line(rose,rose+d*(r-3),U.CREAM,1.05,true)
        draw_string(U.BOLD,rose+Vector2(-6,-50),"N",0,-1,14,U.SOFT)
