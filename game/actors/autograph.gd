extends RefCounted
## Each stroke is a ribbon of graphite. Its two edge vertices carry
## the precise time the moving tip crosses that point. No image reveal.
const Hand=preload("res://assets/fonts/posthand.gd")
const FIRST=["这次换我寄给你。","上回的信收到啦！","想换个花样。"]
const PLANS=["给你们留三只甜卷。","杏派和甜卷各一只。","给你们留两只杏派。","给你们留三只杏派。"]
const GLYPH=.01154
const PERIOD={
    "。":[[[240,211],[291,210],[331,163],[351,101],[296,36],[229,28],[166,84],[168,133],[204,192],[241,213]]],
    "，":[[[238,267],[301,222],[282,131],[253,62],[174,-31]]],
    "！":[[[488,764],[513,703],[499,299]],[[503,104],[513,69],[477,65],[483,103],[506,115]]]}
const SIGN=[
    [[.0,.0],[.006,.0069],[.012,.0043],[.014,.0021],[.016,.0039],[.02,.0073],[.026,.0076],[.0243,.0033],[.018,-.0017],[.0137,-.0053],[.007,.0003],[.0,.0]],
    [[.0137,-.0053],[.016,-.0067],[.0127,-.0064],[.0141,-.005]],
    [[.026,.0078],[.03,.0071],[.028,.0049],[.024,.0041]]]
var vert=PackedVector3Array()
var face=PackedInt32Array()
var times=PackedVector2Array()
var ticks=PackedFloat32Array()
var path=PackedVector3Array()
var breaks=PackedFloat32Array()
var lines=[]
var strokes=0
var duration=.0
var cm=.0
var last=Vector2.ZERO
var nonce=.0
var entered=.0

func reset():
    vert.clear()
    face.clear()
    times.clear()
    ticks.clear()
    path.clear()
    breaks.clear()
    lines.clear()
    strokes=0
    cm=.0
    duration=.0
    last=Vector2.ZERO
    entered=.0
    nonce=.0

func set_up(code,early=true,variant=0):
    reset()
    lines=["阿浦，",FIRST[variant],("明早" if early else "今天")+"面包房见！",PLANS[code-1],"小满"]
    for row in lines.size():
        var text1=lines[row]
        for j in text1.length():
            var ch=text1[j]
            var unit=Hand.PATHS.get(ch,PERIOD.get(ch,[]))
            assert(not unit.is_empty(),"Missing pen strokes")
            var x=(-.05936 if row<4 else .0124)+j*.01173
            var y=.03107-.015*row
            # Slightly tilt the paper under the hand. Repeated letters
            # stay individual, as do the two little dots of a signature.
            var p=j*7.781+row*1.593
            var pos=Vector2(x+.00032*cos(p*1.61),y+.00049*sin(p))
            var spin=.069*sin(p*2.27)-.037
            for stroke in unit:
                var q=PackedVector2Array()
                for pair in stroke:
                    var pt=Vector2(pair[0]-512.,pair[1]-393.)/1024.
                    pt.x+=.031*pt.y
                    pt.y*=.987+.033*cos(.872*p)
                    q.append(pos+pt.rotated(spin)*GLYPH*(1.+.054*sin(.942*p)))
                graphite(q,.00039 if row==4 else .000347,1.)
            breaks.append(duration)
            entered+=.018
        entered+=.085
    for j in SIGN.size():
        var v=PackedVector2Array()
        for pair in SIGN[j]:
            v.append(Vector2(.036,-.0287)+Vector2(pair[0],pair[1])*(.885 if j==0 else .884))
        graphite(v,.000373,1.)
    breaks.append(duration)

func moment(p,h=.0):
    ticks.append(duration)
    path.append(Vector3(p.x,p.y,h))

func sharpen(points):
    # Preserve the starts, hooks and terminals. Subdivide long sections,
    # round only the inner portion of each corner.
    var result=PackedVector2Array()
    result.append(points[0])
    for j in range(1,points.size()-1):
        var a=points[j]
        var x=a.lerp(points[j-1],.177)
        var y=a.lerp(points[j+1],.177)
        result.append(x)
        result.append(a.lerp(x.lerp(y,.5),.377))
        result.append(y)
    result.append(points[-1])
    return result

func index_quad(v):
    face.append(v)
    face.append(v+1)
    face.append(v+2)
    face.append(v+2)
    face.append(v+1)
    face.append(v+3)

func edge(at,level,ink):
    vert.append(Vector3(at.x,at.y,.000078))
    times.append(Vector2(level,ink))

func cap(p,tangent,thick,dir,ink):
    var t=vert.size()
    edge(p,duration,ink)
    for i in 7:
        var u=PI*(i/6.-.5)
        edge(p+tangent.rotated(u)*thick*dir,duration,ink)
        if i:
            face.append(t)
            face.append(t+i)
            face.append(t+i+1)

func graphite(points,width1,ink):
    var head=points[0]
    var advance=head.distance_to(last)
    if not path.is_empty():
        var high=minf(.0093,.00104+advance*.217)
        var gap=entered+.0079+advance/.413
        for j in 4:
            duration+=gap*.25
            var z=(j+1.)*.25
            var p=last.lerp(head,smoothstep(.0,1.,z))
            moment(p,high*sin(PI*z))
    else:moment(head)
    strokes+=1
    nonce+=3.111
    var smooth=sharpen(points)
    var tip=Vector2.ZERO
    var prior=Vector2.ZERO
    var index=0
    var radius=.0
    for j in smooth.size():
        var pt=smooth[j]
        if j and pt.distance_to(prior)<.000006:continue
        var prev=smooth[maxi(0,j-1)]
        var next=smooth[mini(smooth.size()-1,j+1)]
        var tangent=(next-prev).normalized()
        if tangent.length_squared()<.0004:tangent=tip if j else Vector2.RIGHT
        tip=tangent
        var turn=tangent.orthogonal()
        var t=j/float(maxi(1,smooth.size()-1))
        radius=width1*(.934+.137*sin(nonce+.83*t)+.092*absf(tangent.y))
        radius*=.813+.187*sin(t*PI)
        if j==0:
            cap(pt,tangent,radius,-1.,ink)
            index=vert.size()
        else:
            var step=prior.distance_to(pt)
            duration+=step/.185+.00029
            cm+=step*100.
            moment(pt)
            index_quad(index)
            index+=2
        edge(pt-turn*radius,duration,ink)
        edge(pt+turn*radius,duration,ink)
        prior=pt
    cap(prior,tip,radius,1.,ink)
    last=prior
    entered=.0

func journey(at):
    if at<=.0:return path[0]
    if at>=duration:return path[-1]
    var i=clampi(ticks.bsearch(at),1,path.size()-1)
    var a=ticks[i-1]
    var t=clampf((at-a)/maxf(.000001,ticks[i]-a),.0,1.)
    return path[i-1].lerp(path[i],t)
