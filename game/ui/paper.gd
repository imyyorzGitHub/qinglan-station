extends RefCounted
## A 1440×810 logical stage lives inside a full-bleed expanding 3D viewport.
const Ink=preload("res://ui/ink.gd")
const FACE=preload("res://assets/fonts/text.otf")
const BOLD=preload("res://assets/fonts/bold.otf")
const SERIF=preload("res://assets/fonts/serif.otf")
const BRUSH=preload("res://assets/fonts/brush.ttf")
const MATH=preload("res://assets/fonts/math.ttf")
const STAMPS=preload("res://assets/art/stamps.png")
const GUIDE=preload("res://assets/art/guide.png")
const INK:=Color("#233f40")
const BODY:=Color("#354e4b")
const SOFT:=Color("#59716c")
const MOSS:=Color("#196853")
const DEEP:=Color("#114b43")
const PINE:=Color("#174e46")
const GOLD:=Color("#eeb444")
const SUN:=Color("#ffcf72")
const PAPER:=Color("#fff9e9")
const CREAM:=Color("#fffdf5")
const EDGE:=Color("#d7c8a9")
const MIST:=Color("#ecf3e5")
const GREEN:=Color("#24805b")
const RED:=Color("#ac402a")
const RUST:=Color("#ba592c")
const CLEAR:=Color(0,0,0,0)
const MID:=HORIZONTAL_ALIGNMENT_CENTER
const RIGHT:=HORIZONTAL_ALIGNMENT_RIGHT
const LEFT:=HORIZONTAL_ALIGNMENT_LEFT

static func fonts():
    for f in [FACE,BOLD,SERIF]:
        f.fallbacks=[MATH]
    var pen:Font=BRUSH
    pen.fallbacks=[SERIF]

static func node(parent:Node,x:float=0,y:float=0,w:float=1440,h:float=810)->Control:
    var c:=Control.new()
    c.mouse_filter=Control.MOUSE_FILTER_IGNORE
    place(parent,c,x,y,w,h)
    return c

static func place(parent:Node,obj:Control,x:float,y:float,w:float,h:float):
    parent.add_child(obj)
    obj.position=Vector2(x,y)
    obj.size=Vector2(w,h)

static func box(col:Color,r:int=0,stroke:Color=CLEAR,border:int=0,shadow:int=0)->StyleBoxFlat:
    var s:=StyleBoxFlat.new()
    s.bg_color=col
    s.set_corner_radius_all(r)
    s.set_border_width_all(border if stroke.a>0.0 else 0)
    s.border_color=stroke
    s.anti_aliasing=true
    s.anti_aliasing_size=1.
    if shadow>0:
        s.shadow_color=Color(.08,.14,.145,.21)
        s.shadow_size=shadow
        s.shadow_offset=Vector2(0,min(shadow,7))
    return s

static func style_slider(widget:HSlider):
    var grip=preload("res://assets/knob.svg")
    for name in ["grabber","grabber_highlight","grabber_disabled"]:
        widget.add_theme_icon_override(name,grip)
    for key in ["slider","grabber_area","grabber_area_highlight"]:
        var track:=box({"slider":Color("#dcd9bd"),"grabber_area":MOSS,"grabber_area_highlight":Color("#3c886a")}[key],6)
        track.content_margin_top=6.
        track.content_margin_bottom=6.
        widget.add_theme_stylebox_override(key,track)
    widget.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
    widget.add_theme_constant_override("center_grabber",0)

static func panel(parent:Node,x:float,y:float,w:float,h:float,col:Color,r:int=0,stroke:Color=CLEAR,border:int=1,shadow:int=0)->Panel:
    var p:=Panel.new()
    p.mouse_filter=Control.MOUSE_FILTER_IGNORE
    p.add_theme_stylebox_override("panel",box(col,r,stroke,border,shadow))
    place(parent,p,x,y,w,h)
    return p

static func fill(parent:Node,x:float,y:float,w:float,h:float,color:Color)->ColorRect:
    var cr:=ColorRect.new()
    cr.mouse_filter=Control.MOUSE_FILTER_IGNORE
    cr.color=color
    place(parent,cr,x,y,w,h)
    return cr

static func fade(parent:Node,x:float,y:float,w:float,h:float,top:Color,bottom:Color,horizontal:=false)->TextureRect:
    var gr:=Gradient.new()
    gr.colors=PackedColorArray([top,bottom])
    var tex:=GradientTexture2D.new()
    tex.gradient=gr
    tex.width=128
    tex.height=128
    tex.fill_from=Vector2.ZERO
    tex.fill_to=Vector2.RIGHT if horizontal else Vector2.DOWN
    return image(parent,tex,x,y,w,h,true)

static func text(parent:Node,s:String,x:float,y:float,w:float,h:float,sz:int=20,col:Color=INK,font:Font=FACE,align:int=LEFT,wrap:=false)->Label:
    var l:=Label.new()
    l.mouse_filter=Control.MOUSE_FILTER_IGNORE
    l.add_theme_font_override("font",font)
    l.add_theme_font_size_override("font_size",sz)
    l.add_theme_color_override("font_color",col)
    l.add_theme_constant_override("line_spacing",4)
    l.add_theme_constant_override("outline_size",0)
    l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    l.horizontal_alignment=align
    place(parent,l,x,y,w,h)
    l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
    l.text=s
    l.set_meta("target",Vector2(w,h))
    l.size=Vector2(w,h)
    return l

static func shadow(l:Label,alpha:=.68,dx:=1,dy:=3,outline:=4):
    l.add_theme_color_override("font_shadow_color",Color(.04,.135,.17,alpha))
    l.add_theme_constant_override("shadow_offset_x",dx)
    l.add_theme_constant_override("shadow_offset_y",dy)
    l.add_theme_constant_override("shadow_outline_size",outline)

static func note(parent:Node,s:String,x:float,y:float,w:float,h:float,sz:int=19,col:Color=BODY,font:Font=FACE,align:int=LEFT)->Label:
    var l:=text(parent,s,x,y,w,h,sz,col,font,align,true)
    l.vertical_alignment=VERTICAL_ALIGNMENT_TOP
    return l

static func line(parent:Node,x:float,y:float,w:float,color:Color=EDGE,height:float=1.0):
    return fill(parent,x,y,w,height,color)

static func icon(parent:Node,id:String,x:float,y:float,d:float,col:Color=INK,weight:=2.0)->Control:
    var obj:=Ink.new()
    obj.glyph=id
    obj.weight=weight
    obj.ink=col
    obj.mouse_filter=Control.MOUSE_FILTER_IGNORE
    place(parent,obj,x,y,d,d)
    return obj

static func image(parent:Node,texture:Texture2D,x:float,y:float,w:float,h:float,stretch:=false)->TextureRect:
    var rect:=TextureRect.new()
    rect.texture=texture
    rect.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    rect.stretch_mode=TextureRect.STRETCH_SCALE if stretch else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
    place(parent,rect,x,y,w,h)
    return rect

static func stamp(parent:Node,index:int,x:float,y:float,w:float,h:float)->TextureRect:
    var tile:=AtlasTexture.new()
    tile.atlas=STAMPS
    var xy=Vector2(STAMPS.get_size()/2)
    tile.region=Rect2(Vector2(index%2,int(index/2.))*xy,xy)
    tile.filter_clip=true
    return image(parent,tile,x,y,w,h)

static func btn_style(b:Button,kind:String="paper",r:int=11):
    var bg:=CREAM
    var stroke:=EDGE
    var color:=INK
    var hover:=MIST
    var sh:=0
    var edge_width=1
    match kind:
        "primary":
            bg=MOSS;stroke=DEEP;color=CREAM;hover=Color("#288264");sh=3
        "chosen":
            bg=Color("#d9edd9");stroke=MOSS;color=DEEP;hover=Color("#c8e4ce");edge_width=2
        "alert":
            bg=Color("#ffeadb");stroke=Color("#db7753");color=RED;hover=Color("#fff2d9");edge_width=2
        "gold":
            bg=SUN;stroke=Color("#ffe6a6");color=Color("#412d21");hover=Color("#ffde92");sh=3
        "glass":
            bg=Color("#153f42df");stroke=Color("#ffefc98c");color=CREAM;hover=Color("#246356ee");sh=3
        "dark":
            bg=Color("#15493f");stroke=Color("#518174");color=CREAM;hover=Color("#206350")
        "milk":
            bg=Color("#fff8e8fa");stroke=PAPER;color=DEEP;hover=Color.WHITE;sh=3
        "soft":
            bg=Color("#f6eedb");stroke=Color("#e0cfac");color=INK;hover=PAPER
        "ghost":
            bg=CLEAR;stroke=CLEAR;color=MOSS;hover=Color("#175d4825")
        "invisible":
            bg=CLEAR;stroke=CLEAR;color=CREAM;hover=Color("#ffffff22")
        "red":
            bg=RED;stroke=RED;color=CREAM;hover=Color("#c45036")
    b.add_theme_stylebox_override("normal",box(bg,r,stroke,edge_width,sh))
    b.add_theme_stylebox_override("hover",box(hover,r,(MOSS if kind in ["paper","soft","chosen"] else stroke),edge_width,sh))
    b.add_theme_stylebox_override("pressed",box(hover.darkened(.09),r,stroke,edge_width,0))
    b.add_theme_stylebox_override("disabled",box(Color("#e7e2d5"),r,Color("#ddd6c3"),1))
    b.add_theme_stylebox_override("focus",box(CLEAR,r,Color("#e29e34"),3))
    for attr in ["font_color","font_pressed_color","font_hover_color","font_focus_color","font_hover_pressed_color"]:
        b.add_theme_color_override(attr,color)
    b.add_theme_color_override("font_disabled_color",Color("#8a9386"))
    for child in b.get_children():
        if child is Ink:
            child.ink=color
            child.queue_redraw()
    b.set_meta("color",color)
    b.set_meta("kind",kind)

static func button(parent:Node,s:String,x:float,y:float,w:float,h:float,cb:Callable,kind:String="paper",sz:int=19,glyph:String="",r:int=12)->Button:
    var b:=Button.new()
    b.text=s
    b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
    b.focus_mode=Control.FOCUS_ALL
    b.add_theme_font_override("font",BOLD)
    b.add_theme_font_size_override("font_size",sz)
    b.set_meta("target",Vector2(w,h))
    btn_style(b,kind,r)
    if not glyph.is_empty():
        var d:=minf(h*.62,sz*1.24)
        var left:=(w-d)*.5
        if s!="":
            var width:=BOLD.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
            left=(w-width-d-9)*.5
            b.text="　 "+s
            b.add_theme_constant_override("h_separation",2)
        icon(b,glyph,left,(h-d)/2.,d,b.get_meta("color"),2.25)
    if cb.is_valid():b.pressed.connect(cb)
    place(parent,b,x,y,w,h)
    return b

static func circle(parent:Node,glyph:String,x:float,y:float,d:float,cb:Callable,kind:="glass",tip:="")->Button:
    var b:=button(parent,"",x,y,d,d,cb,kind,int(d*.446),glyph,roundi(d/2))
    b.tooltip_text=tip
    return b

static func clear(parent:Node):
    for item in parent.get_children():
        parent.remove_child(item)
        item.queue_free()

static func animate(c:Control,duration:=.2,slide:=10.):
    c.modulate.a=0
    var to:=c.position.y
    c.position.y+=slide
    var tween:=c.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tween.tween_property(c,"position:y",to,duration)
    tween.tween_property(c,"modulate:a",1.,duration)
    return tween

static func bar(parent:Node,x:float,y:float,w:float,h:float,value:float,col:Color=GREEN,base:Color=Color("#d9dfce"))->Panel:
    var bar_bg=panel(parent,x,y,w,h,base,roundi(h/2))
    var fg=panel(bar_bg,0,0,w*clampf(value,0.,1.),h,col,roundi(h/2))
    fg.visible=value>.001
    return fg

static func set_bar(fg:Control,fraction:float,col:Color):
    fg.visible=fraction>.00001
    fg.size.x=fg.get_parent().size.x*clampf(fraction,0.,1.)
    fg.add_theme_stylebox_override("panel",box(col,roundi(fg.size.y/2)))

static func mark(parent:Node,x:float,y:float,label:String,col:Color,sz:=19):
    var d:=float(sz)*2.28
    var n=panel(parent,x,y,d,d,CLEAR,8,col,2)
    panel(n,4,4,d-8,d-8,CLEAR,5,col,1)
    text(n,label,0,-1,d,d,sz+4,col,BRUSH,MID)
    n.pivot_offset=n.size*.5
    n.rotation=-.147
    return n
