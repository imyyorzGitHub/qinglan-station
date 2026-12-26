extends Control
## Small illustrations in cream, enamel green and poppy red. All hit areas
## are rebuilt with the live picture so nothing depends on pixel scaling.
const REG=preload("res://assets/fonts/text.otf")
const BOLD=preload("res://assets/fonts/bold.otf")
const SONG=preload("res://assets/fonts/serif.otf")
const PEN=preload("res://assets/fonts/brush.ttf")
const MATH=preload("res://assets/fonts/math.ttf")
const PARCH=Color("#fff6dc")
const IVORY=Color("#fffdef")
const INK=Color("#243e38")
const DARK=Color("#0d3834")
const GREEN=Color("#136053")
const MINT=Color("#7ac485")
const PINE=Color("#13493f")
const RUST=Color("#ab4a2b")
const CARD=Color("#fff9e8")
const SUNNY=Color("#ffd570")
const HONEY=Color("#ec9e3f")
const SCARLET=Color("#d75937")
const BLUE=Color("#368997")
const MUD=Color("#75644a")
const LEAF=Color("#657e40")
const LINE=Color("#d9bf8c")
const PALE=Color("#f3e4c1")
const SHADOW=Color("#212c29a3")
const CLEAR=Color(0,0,0,0)
const LIGHT=Color("#fff9dc")
const UNDER=Color("#153b35db")
const TIDE=Color("#9ccfc4")
const TAU_4=TAU/4.
const ORIGIN=Vector2.ZERO
const CENTER=HORIZONTAL_ALIGNMENT_CENTER
const LEFT=HORIZONTAL_ALIGNMENT_LEFT
const RIGHT=HORIZONTAL_ALIGNMENT_RIGHT
var g
var hands
var hits=[]
var appear=.0
var W=1440.
var H=810.
var cx=720.
var cy=405.
var large=0
var now=.0
var paper={}
var contrast=1.
var modal_pos=Vector2.ZERO
var icons={}
var pad=false
var touch=false
var over=""
func setup(game):
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    set_anchors_and_offsets_preset(PRESET_FULL_RECT)
    g=game
    hands=g.hands
    for f in [REG,BOLD,SONG]: f.fallbacks=[MATH]
    var brush:Font=PEN
    brush.fallbacks=[SONG]
    set_process(false)
func width():
    return get_viewport().get_visible_rect().size.x
func height():
    return get_viewport().get_visible_rect().size.y
func hit_at(p):
    for j in range(hits.size()-1,-1,-1):
        if hits[j][0].has_point(p): return hits[j][1]
    return ""
func available():
    var a=[]
    for row in hits:
        if row[1] not in a and row[1] not in ["fan","jump","block"]: a.append(row[1])
    return a
var drawn_page=""
var drawn_scene=""
func begin():
    drawn_page=g.modal
    drawn_scene=g.mode
    hits.clear()
    W=width()
    H=height()
    cx=W*.5
    cy=H*.5
    large=4 if g.prefs.large else 0
    touch=g.touch
    pad=hands.pad
    now=g.clock
    over=hands.tab if hands.tab!="" else hands.hovering
func register(key,rect:Rect2):
    if key=="": return
    hits.append([rect,key])
func hover(key):
    return key!="" and (over==key or hands.active==key)
func colour(c:Color,a:float):
    return Color(c,clampf(c.a*a,0.,1.))
func box(x,y,w,h,color,radius=0,edge=CLEAR,edge_size=1,shade=0):
    if w<=0 or h<=0: return
    var rect=Rect2(x,y,w,h)
    if radius==0 and edge.a<.001 and shade<=0:
        draw_rect(rect,color)
        return
    var id=[color,radius,edge,edge_size,shade]
    var style=paper.get(id)
    if not style:
        if paper.size()>230: paper.clear()
        style=StyleBoxFlat.new()
        style.bg_color=color
        style.set_corner_radius_all(int(radius))
        style.anti_aliasing_size=1.13
        if edge.a>.001:
            style.set_border_width_all(edge_size)
            style.border_color=edge
        if shade>0:
            style.shadow_color=Color(.032,.069,.056,.25)
            style.shadow_size=shade
            style.shadow_offset=Vector2(0,clampf(shade*.61,1.,6.))
        paper[id]=style
    draw_style_box(style,rect)
func shade(x,y,w,h,c1:Color,c2:Color,horizontal=false):
    var pts=PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)])
    var cols=PackedColorArray([c1,c2,c2,c1] if horizontal else [c1,c1,c2,c2])
    draw_polygon(pts,cols)
func line(a,b,c,w=2.):
    draw_line(a,b,c,w,true)
func stem(points,col,w=2.):
    draw_polyline(PackedVector2Array(points),col,w,true)
func poly(points,col):
    draw_colored_polygon(PackedVector2Array(points),col)
func star(x,y,r,color,angle=.0):
    var ps=PackedVector2Array()
    for j in 8:
        ps.append(Vector2(x,y)+(Vector2.UP*(r if j%2==0 else r*.298)).rotated(angle+TAU*j/8.))
    draw_colored_polygon(ps,color)
func oval(x,y,u,v,col,angle=.0,steps=20):
    var shape=PackedVector2Array()
    var q=Vector2(x,y)
    for j in steps:
        var a=TAU*float(j)/steps
        shape.append(q+Vector2(u*cos(a),v*sin(a)).rotated(angle))
    draw_colored_polygon(shape,col)
func dot(x,y,r,c,edge=0.):
    draw_circle(Vector2(x,y),r,c,edge==.0,-1 if edge==.0 else edge,true)
func measure(s,n,f=BOLD):
    return f.get_string_size(str(s),LEFT,-1,int(n)).x
func word(s,x,y,n,c=IVORY,f=BOLD,centre=LEFT,outline=0,stroke=UNDER,wide=0.):
    var text=str(s)
    if text.is_empty(): return
    var sz=int(n)
    var length=measure(text,sz,f)
    if wide>.0 and length>wide:
        sz=maxi(12,floori(n*wide/length))
        length=measure(text,sz,f)
    var left=x
    if centre==CENTER: left-=length*.5
    elif centre==RIGHT: left-=length
    var baseline=y+(f.get_ascent(sz)-f.get_descent(sz))*.5
    var p=Vector2(roundf(left),roundf(baseline))
    if outline>0: draw_string_outline(f,p,text,LEFT,-1,sz,outline,stroke)
    draw_string(f,p,text,LEFT,-1,sz,c)
func middle(s,x,y,n,c=IVORY,f=BOLD,outline=0,stroke=UNDER,wide=0.):
    word(s,x,y,n,c,f,CENTER,outline,stroke,wide)
func rows(s,limit,n,f=REG):
    var out=[]
    var left=""
    var length=0.
    for chara in str(s):
        if chara=="\n":
            out.append(left)
            left=""
            length=0.
            continue
        var dx=measure(chara,n,f)
        if length+dx>limit and left!="" and not chara in "…。！？），、；：」”":
            if left[-1] in "（「“《":
                out.append(left.left(-1))
                left=left[-1]
                length=measure(left,n,f)
            else:
                out.append(left)
                left=""
                length=.0
        left+=chara
        length+=dx
    if left!="": out.append(left)
    return out
func para(s,x,y,w,n=23,c=INK,f=REG,step=34.):
    for phrase in rows(s,w,n,f):
        word(phrase,x,y,n,c,f)
        y+=step
    return y
func arrow(x,y,r,c,angle=0.,full=false):
    var mid=Vector2(x,y)
    if full:
        poly([mid+Vector2(-.58,-.84).rotated(angle)*r,mid+Vector2(.79,0.).rotated(angle)*r,mid+Vector2(-.58,.84).rotated(angle)*r],c)
        return
    stem([mid+Vector2(-.49,-.87).rotated(angle)*r,mid+Vector2(.41,.0).rotated(angle)*r,mid+Vector2(-.49,.87).rotated(angle)*r],c,maxf(2.,r*.32))
func spray(x,y,w,h,c,seed_value=1.):
    var pts=PackedVector2Array()
    for j in 17:
        var r=j/16.
        pts.append(Vector2(x+r*w,y+sin(seed_value*r*23.)*1.1+cos(j*2.7)*1.21+h*.038*sin(4.*r)))
    pts.append(Vector2(x+w+.6,y+h*.23))
    pts.append(Vector2(x+w-6.,y+h*.63))
    pts.append(Vector2(x+w+3.,y+h*.88))
    for j in range(16,-1,-1):
        var r=j/16.
        pts.append(Vector2(x+r*w,y+h+sin(seed_value*r*37.)*1.14+cos(j*1.68)*1.44+h*.054*sin(3.*r)))
    pts.append(Vector2(x-5.,y+h*.88))
    pts.append(Vector2(x+4.,y+h*.34))
    pts.append(Vector2(x-2.,y+h*.16))
    draw_colored_polygon(pts,c)
func ear(x,y,scale,color,side=1):
    var q=Vector2(x,y)
    var path=[]
    for j in 7:
        var t=j/6.
        var p=q+Vector2(64.*t*side,(-9.*t-17.*t*t))*scale
        path.append(p)
        if j>0:
            for offset in [-1.,1.]:
                var a=(-.167-.47*t+.863*offset)*side
                var seed=p+Vector2(side,0).rotated(a)*6.*scale
                oval(seed.x,seed.y,7.98*scale,2.91*scale,color,a,10)
    stem(path,color,1.88*scale)
func flower(x,y,r,c=IVORY,seed_col=SUNNY):
    var o=Vector2(x,y)
    for j in 5:
        var a=TAU*j/5.+.12
        var p=o+Vector2(0.,-.564*r).rotated(a)
        oval(p.x,p.y,r*.322,r*.535,c,a,12)
    dot(o.x,o.y,r*.326,seed_col)
func art(kind,x,y,r,c=PARCH,second=SUNNY):
    var p=Vector2(x,y)
    var w=maxf(2.,r*.143)
    match kind:
        "plus","minus":
            line(p-Vector2.RIGHT*r*.71,p+Vector2.RIGHT*r*.71,c,w*1.4)
            if kind=="plus":line(p-Vector2.UP*r*.71,p+Vector2.UP*r*.71,c,w*1.4)
        "home":
            stem([p+Vector2(-.931,.061)*r,p+Vector2(.0,-.778)*r,p+Vector2(.931,.061)*r],c,w)
            stem([p+Vector2(-.662,-.133)*r,p+Vector2(-.662,.763)*r,p+Vector2(.662,.763)*r,p+Vector2(.662,-.133)*r],c,w)
            box(x-.21*r,y+.089*r,.42*r,.631*r,c,.061*r)
        "coin":
            dot(x,y+1.1,r*.91,Color("a45329"))
            dot(x,y,r*.881,Color("ffcf58"))
            dot(x,y,r*.71,Color("ffeda6"),r*.113)
            dot(x,y,r*.502,Color("e79837"))
            star(x,y,r*.569,Color("ffdd7c"))
            star(x+r*.6,y-r*.59,r*.308,IVORY)
        "tenant":
            for s in [-1.,1.]:
                var leg=Vector2(x+s*r*.53,y+.16*r)
                for j in 2:
                    var joint=leg+Vector2(r*s*(.36-.14*j),r*(.13+.19*j))
                    line(leg,joint,c,r*.119)
                    line(joint,joint+Vector2(.092*r*s,.238*r),c,r*.134)
                dot(x+r*.86*s,y-r*.21,.257*r,second)
                dot(x+r*.33*s,y-r*.642,.229*r,c)
                dot(x+r*.33*s,y-r*.641,.105*r,Color("522c2a"))
            oval(x,y+.092*r,r*.739,r*.492,second,.0,16)
            oval(x,y+.149*r,r*.457,r*.282,c,.0,14)
        "shell":
            var d=Vector2(x,y+.56*r)
            for i in 9:
                var a=(i-4)*.246
                var t=1.-.22*pow(a,2.)
                var q=d+Vector2(0.,-r*.719*t).rotated(a)
                oval(q.x,q.y,r*.24,r*.82*t,Color("fa997d") if i%2 else Color("ffdfbd"),a,13)
            for i in 9:
                var a=(i-4)*.246
                var q=d+Vector2(.0,-r*1.176*(1.-.22*pow(a,2.))).rotated(a)
                oval(q.x,q.y,r*.16,r*.174,Color("199a98") if i%2 else Color("58ccbd"),a,10)
            oval(x,y+.671*r,.45*r,.23*r,Color("f3794a"))
            dot(x,y+.667*r,r*.158,Color("fff6c7"))
            dot(x,y+.895*r,r*.174,Color("ffd676"),maxf(1.,.114*r))
        "fruit":
            dot(x-.11*r,y+.09*r,.72*r,Color("ce682e"))
            dot(x+.14*r,y+.13*r,.709*r,Color("fda23d"))
            dot(x+.16*r,y+.01*r,.659*r,Color("ffc655"))
            oval(x-.205*r,y-.08*r,.12*r,.218*r,Color("fff4ae"),.62)
            oval(x+.251*r,y-.702*r,.478*r,.205*r,Color("7ead51"),-.5)
            line(p-Vector2(.09,.429)*r,p-Vector2(.26,.92)*r,MUD,w*.7)
        "dough":
            oval(x,y+.17*r,r,.59*r,Color("b97d4a"))
            oval(x,y+.05*r,.947*r,.621*r,Color("f5d9a4"))
            oval(x-.13*r,y-.08*r,.761*r,.472*r,IVORY)
            line(p+Vector2(-.49,-.03)*r,p+Vector2(-.29,-.22)*r,Color("ebcb92"),w*.69)
        "sun":
            dot(x,y,.52*r,c)
            for i in 8:
                var u=Vector2.RIGHT.rotated(TAU*i/8.)*r
                line(p+.69*u,p+.97*u,c,w)
        "map":
            var a=Vector2(x-r*.85,y-r*.52)
            var b=a+Vector2(r*.58,-r*.226)
            var d=p+Vector2(.281,-.512)*r
            var h=d+Vector2(.57,-.237)*r
            var low=Vector2(0.,1.26*r)
            stem([a,b,d,h,h+low,d+low,b+low,a+low,a],c,w*.89)
            line(b,b+low,c,w*.72)
            line(d,d+low,c,w*.72)
        "book":
            var low=Vector2(0.,1.24*r)
            var top=p-Vector2(0,.468*r)
            for sign_x in [-1.,1.]:
                var a=p+Vector2(.452*sign_x,-.68)*r
                var b=p+Vector2(.873*sign_x,-.68)*r
                stem([top,a,b,b+low,a+low,top+low,top],c,w*.88)
        "bag","garden":
            box(x-.69*r,y-.27*r,r*1.38,.98*r,c,4)
            line(p+Vector2(-.821,-.359)*r,p+Vector2(.821,-.359)*r,c,w)
            draw_arc(p-Vector2(0.,.253)*r,r*.46,PI,TAU,15,c,w,true)
            star(x,y+.14*r,r*.39,second)
        "hide":
            var arch=[]
            for i in 17:
                var f=i/8.-1.
                arch.append(p+Vector2(f*.84,.30-.618*f*f)*r)
            stem(arch,c,w*1.16)
            for i in [-1,0,1]:
                var u=arch[8+5*i]
                line(u,u+Vector2(.227*i,.331)*r,c,w*.94)
        "camera":
            box(x-.921*r,y-.59*r,1.842*r,r*1.228,c,5)
            box(x-.366*r,y-.817*r,.782*r,.358*r,c,3)
            dot(x,y,r*.422,second)
            dot(x,y,r*.248,c)
        "iris":
            for i in 6:
                var v=Vector2.RIGHT.rotated(TAU/6.*i)
                var t=v.orthogonal()
                poly([p+r*(v*.402+t*.174),p+r*(v*.406+t*.783),p+r*(v*.911+t*.061),p+r*(v*.66-t*.317)],c)
        "focus":
            for i in [-1.,1.]:
                for j in [-1.,1.]:
                    var corner=p+Vector2(i,j)*r*.793
                    stem([corner-Vector2(.0,.423*j*r),corner,corner-Vector2(.423*i*r,.0)],c,w)
            dot(x,y,.361*r,c,w)
        "pause":
            for sign_x in [-1.,1.]: box(x+(.32*sign_x-.119)*r,y-.704*r,.238*r,r*1.408,c,4)
        "play": arrow(x,y,r,c,.0,true)
        "settings":
            for j in 8:
                var d=Vector2.RIGHT.rotated(j*PI*.25)
                line(p+d*.67*r,p+d*.93*r,c,w*1.74)
            dot(x,y,.591*r,c,w*2.)
        "close":
            for j in [-1.,1.]:
                var a=Vector2(.577,.577*j)*r
                line(p-a,p+a,c,w*1.21)
        "back":
            arrow(x-.34*r,y,.72*r,c,PI)
            line(p-Vector2(.54*r,0.),p+Vector2(.792*r,0.),c,w*1.46)
        "mute","audio":
            box(x-.924*r,y-.282*r,.53*r,.571*r,c,1)
            poly([p+Vector2(-.71,-.229)*r,p+Vector2(-.104,-.721)*r,p+Vector2(-.104,.721)*r,p+Vector2(-.71,.229)*r],c)
            if kind=="audio":
                for j in [.55,.92]: draw_arc(p-Vector2(.13*r,0.),r*j,-.82,.82,16,c,w,true)
            else:
                for j in [-1.,1.]: line(p+Vector2(.2,-.31*j)*r,p+Vector2(.82,.31*j)*r,c,w)
        "mail":
            box(x-r*.884,y-.594*r,r*1.77,r*1.23,c,4)
            stem([p+Vector2(-.823,-.489)*r,p+Vector2(0.,.09)*r,p+Vector2(.82,-.48)*r],second,w)
        "check":
            stem([p+Vector2(-.74,.0)*r,p+Vector2(-.21,.47)*r,p+Vector2(.68,-.573)*r],c,w*1.18)
        "jump":
            arrow(x,y-.14*r,.886*r,c,-PI*.5)
            line(p+Vector2(.0,.61)*r,p-Vector2(.0,.38)*r,c,w*1.52)
            line(p+Vector2(-.65,.78)*r,p+Vector2(.65,.78)*r,c,w)
        "turn":
            draw_arc(p,.71*r,.6,TAU-.462,27,c,w,true)
            var pos=p+Vector2(.732,-.332)*r
            arrow(pos.x,pos.y,r*.51,c,.79,true)
        "pin":
            dot(x,y-.186*r,.613*r,c)
            poly([p+Vector2(-.563,.006)*r,p+Vector2(.563,.006)*r,p+Vector2(.0,.93)*r],c)
            dot(x,y-.237*r,.268*r,second)
        "bell":
            dot(x,y-.751*r,.203*r,c,w)
            dot(x,y-.176*r,.619*r,c)
            poly([p+Vector2(-.618,-.185)*r,p+Vector2(.618,-.185)*r,p+Vector2(.836,.53)*r,p+Vector2(-.836,.53)*r],c)
            oval(x,y+.511*r,.859*r,.162*r,c)
            line(p-Vector2(.651,-.139)*r,p+Vector2(.651,.139)*r,second,w*.993)
            dot(x,y+.721*r,.192*r,c)
        "tea":
            draw_arc(p+Vector2(.547,.0)*r,.314*r,-1.46,1.91,17,c,w,true)
            oval(x,y+.043*r,.658*r,.453*r,c)
            oval(x,y-.197*r,.657*r,.197*r,second)
            line(p+Vector2(-.711,.58)*r,p+Vector2(.721,.58)*r,c,w)
            stem([p+Vector2(.213,-.581)*r,p+Vector2(.147,-.747)*r,p+Vector2(.224,-.948)*r],c,w*.621)
            stem([p+Vector2(-.148,-.552)*r,p+Vector2(-.264,-.778)*r,p+Vector2(-.184,-1.031)*r],c,w*.621)
        "heart":
            dot(x-.331*r,y-.289*r,.492*r,c)
            dot(x+.331*r,y-.289*r,.492*r,c)
            poly([p+Vector2(-.748,-.026)*r,p+Vector2(.748,-.026)*r,p+Vector2(.0,.831)*r],c)
        "cat":
            for side in [1.,-1.]:
                poly([p+Vector2(.649*side,.0)*r,p+Vector2(.756*side,-.89)*r,p+Vector2(.086*side,-.38)*r],c)
            oval(x,y+.067*r,.883*r,.677*r,c)
            for side in [1.,-1.]:
                dot(x+side*.333*r,y,.106*r,second)
            dot(x,y+.181*r,.122*r,second)
        "flower": flower(x,y,r,c,second)
        "sprout":
            line(p+Vector2(-.02,-.096)*r,p-Vector2(.144,-.848)*r,c,w)
            oval(x+.295*r,y-.4*r,.65*r,.298*r,c,-.72)
            oval(x-.426*r,y-.16*r,.518*r,.279*r,c,.68)
        "wind":
            for j in 3:
                var at=p+Vector2(-.796+r*.0,.426*(j-1))*r
                var b=p+Vector2(.391 if j!=1 else .671,.426*(j-1))*r
                line(at,b,c,w*.76)
                var sign_y=-1 if j==0 else 1
                draw_arc(b+Vector2(0.,.18*r*sign_y),.18*r,-1.571*sign_y,1.571*sign_y,10,c,w*.76,true)
        _: star(x,y,r,c)

func shortcut(k,j=""):
    if pad:return "  "+j if j!="" else ""
    if touch:return ""
    return "  "+k
func keycap(text,x,y,n=18,light=true,acc=false):
    var a=measure(text,n,BOLD)
    var w=maxf(32.,a+19.)
    var h=maxf(32.,n+10.)
    var bg=SUNNY if acc else IVORY if light else UNDER
    var ink=PINE if light or acc else IVORY
    box(x-w*.5,y-h*.5+2.4,w,h,colour(DARK,.62),8)
    box(x-w*.5,y-h*.5,w,h,bg,8,colour(PARCH,.69) if not light else Color("fae4bb"),1)
    middle(text,x,y-.6,n,ink)
    return w
func icon_button(id,kind,x,y,r=27.,light=false,lab=""):
    var hot=hover(id)
    var fill=SUNNY if hot else PARCH if light else UNDER
    var ink=PINE if light or hot else PARCH
    var bg=PINE if ink==PARCH else SUNNY if hot else PARCH
    var a=r+(2.5 if hot else .0)
    dot(x,y+3.,a+1.5,Color("1f332959"))
    dot(x,y,a,fill)
    dot(x,y,a-.5,Color("ffedb19a") if not light or hot else LINE,1.75)
    art(kind,x,y,a*.612,ink,bg)
    if lab!="": middle(lab,x,y+r+15.,16,IVORY,BOLD,4,UNDER)
    register(id,Rect2(x-r-5.,y-r-5.,r*2+10.,r*2+10.+(16 if lab!="" else 0)))
func button(id,title,x,y,w=206.,h=56.,mode=0,symbol="",n=24):
    var hot=hover(id) and mode!=4
    var dy=-1.57 if hot else .0
    if hands.active==id: dy=2.1
    var top=y-h*.5+dy
    var bg=[GREEN,PARCH,UNDER,SUNNY,Color("614d3ce0"),SCARLET,Color("efe1c0")][mode]
    var pen=[PARCH,INK,IVORY,DARK,Color("f4e7ca"),IVORY,RUST][mode]
    var edge=[Color("f2c575"),Color("e2c492"),Color("fff2be91"),PARCH,Color("f9e7b86b"),Color("ffe3a7"),Color("d1b888")][mode]
    if hot:
        bg=Color("ffe18a") if mode!=3 else Color("fff1ba")
        pen=PINE
        edge=IVORY
    var r=int(h*.5)
    box(x-w*.5,top+3.,w,h,Color("203a3291"),r)
    box(x-w*.5,top,w,h,bg,r,edge,2)
    if mode in [0,3,5] and h>56:
        box(x-w*.5+5.,top+5.,w-10.,h-10.,CLEAR,r-4,colour(edge,.46),1)
    var start=x
    var space=w-31.
    if symbol!="":
        var sw=clampf(h*.29,10.,21.)
        var tw=minf(measure(title,n),w-48.-sw*2.)
        art(symbol,x-tw*.5-sw-.6*sw,y+dy,sw,pen,bg)
        start+=sw+7.
        space-=sw*2.+13.
    middle(title,start,y+dy-1.,n,pen,BOLD,0,UNDER,space)
    register(id,Rect2(x-w*.5-2.,y-h*.5-4.,w+4.,h+8.))
func toast_label(s,x,y,n=21,accent=false):
    var span=measure(s,n)
    var w=span+50.
    box(x-w*.5,y-23.,w,46.,UNDER,23,Color("ffe8ad77"),1,5)
    middle(s,x,y-1.,n,SUNNY if accent else IVORY)
func tagged(h,s,x,y,n=20,r=0):
    var k=minf(274.,measure(s,n)+38.)
    var c=SUNNY if hover(h) else UNDER
    var pen=GREEN if hover(h) else IVORY
    box(x-k*.5,y-19.,k,38.,c,19,colour(IVORY,.38),1,4)
    middle(s,x,y-1.,n,pen,BOLD,0,UNDER,k-21.)
    register(h,Rect2(x-k*.5,y-24.,k,48.))
func edge_buttons():
    icon_button("back","back",54.,52.,29.)
func canvas_reset():
    draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)


func treacle(x,y,r,c=HONEY):
    var base=Vector2(x,y)
    var shape=[]
    for j in 24:
        var a=TAU*j/24.
        var w=sin(a)*(.64+.26*cos(a))
        shape.append(base+r*Vector2(w,.954*cos(a)))
    poly(shape,c)
    oval(x-r*.235,y+r*.057,r*.085,r*.236,Color("fff5ce"),.374)
func rosette(x,y,r,tint=SCARLET):
    var p=Vector2(x,y)
    for side in [-1.,1.]:
        poly([p+Vector2(-.087,.0)*r,p+Vector2(.641*side,.0)*r,
            p+Vector2(.866*side,1.349)*r,p+Vector2(.581*side,1.133)*r,
            p+Vector2(.309*side,1.464)*r],RUST)
    flower(x,y-.086*r,r,tint,SUNNY)
    dot(x,y-.086*r,.51*r,colour(PARCH,.934),maxf(1.,.087*r))

# Pick a neighbour by where it was actually drawn. A big button across
# both columns can be reached from either side. When the close icon and
# a full-sized Back button coexist, use the latter for the focus path.
func across(id,dir):
    var areas={}
    for row in hits:
        var key=row[1]
        if key in ["fan","jump","block",""]:continue
        if not key in areas or row[0].get_area()>areas[key].get_area():
            areas[key]=row[0]
    if id not in areas:return ""
    var src=areas[id]
    var over_axis=Vector2(absf(dir.y),absf(dir.x))
    var best=""
    var score=INF
    for key in areas:
        if key==id:continue
        var dst=areas[key]
        var diff=dst.get_center()-src.get_center()
        var along=diff.dot(dir)
        if along<10.:continue
        var offset=absf(diff.dot(over_axis))
        var slack=(dst.size+src.size).dot(over_axis)*.5
        var shift=maxf(.0,offset-slack)
        var gap=maxf(.0,along-(dst.size+src.size).dot(dir.abs())*.5)
        var cost=along*.011+gap+.151*offset+2.7*shift+shift*shift/(16.+along)
        # Prefer the button on this row before jumping to a wide one
        # straddling the next two columns.
        if shift>2.:cost+=109.
        if cost<score:
            score=cost
            best=key
    return best
