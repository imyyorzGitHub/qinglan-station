extends Control
const U=preload("res://ui/paper.gd")
const Ornament=preload("res://ui/ornament.gd")
const Book=preload("res://lessons/book.gd")
var app
var logo:Control
var clock:=0.
var headline:Label
func build(game):
    app=game
    var journal=app.journal
    var dark=Color("#102e3c91")
    U.fade(self,-1800,-1150,5040,1150,dark,dark)
    U.fade(self,-1800,0,5040,325,Color("#15345560"),U.CLEAR)
    U.fade(self,-1800,517,5040,321,U.CLEAR,Color("#142f30af"))
    U.fill(self,-1800,838,5040,1280,Color("#142f30af"))
    logo=U.node(self,83,54,550,245)
    var title=U.text(logo,"晴岚小站",0,-20,550,190,126,Color("#fffbe8"),U.BRUSH,U.MID)
    U.shadow(title,.44,2,4,5)
    title.add_theme_color_override("font_outline_color",Color("#23566b44"))
    title.add_theme_constant_override("outline_size",3)
    var oval=U.panel(logo,548,20,43,75,Color("#c5482b"),9,Color("#ffeed3"),1,2)
    oval.rotation=.07
    U.panel(oval,4,4,35,67,U.CLEAR,5,Color("#ffe0ae"),1)
    U.text(oval,"海\n风",3,0,38,74,24,U.PAPER,U.BRUSH,U.MID)
    var deco=Ornament.new()
    deco.mode="title"
    deco.mouse_filter=Control.MOUSE_FILTER_IGNORE
    U.place(logo,deco,14,134,520,61)
    var sub=U.text(logo,"运 筹 学 手 记",130,139,286,56,32,U.CREAM,U.SERIF,U.MID)
    U.shadow(sub,.68,0,2,4)
    var start_y:=637
    var title_msg:="继续旅程" if journal.begun else "开始旅程"
    var primary=U.button(self,"",79,start_y,295,76,func():app.begin(),"milk",26,"",38)
    U.panel(primary,6,6,283,64,U.CLEAR,34,Color("#cfad6b"),1)
    U.icon(primary,"mail",30,22,32,U.PINE,2.3)
    U.text(primary,title_msg,66,5,157,64,26,U.DEEP,U.BOLD,U.MID)
    U.panel(primary,227,13,50,50,U.MOSS,27)
    U.icon(primary,"arrow",238,24,28,U.CREAM,2.5)
    var map_btn=U.button(self,"",391,start_y+4,199,68,func():app.map_screen(),"glass",22,"",34)
    U.icon(map_btn,"map",24,19,31,U.CREAM,2.25)
    U.text(map_btn,"选关地图",65,0,111,68,22,U.PAPER,U.BOLD,U.MID)
    var desc="第一卷    海风集市     /     %d 站   %d 封委托"%[Book.STOPS.size(),app.book.size()]
    if journal.begun:
        desc="上次停在  "+Book.STOPS[app.book[journal.last].site]+"    /    邮戳  %d / %d"%[journal.total(),app.book.size()]
    if journal.total()==app.book.size():desc="海风集市  ·  %d 枚邮戳已集齐"%app.book.size()
    headline=U.text(self,desc,90,start_y+86,667,43,18,U.CREAM,U.BOLD)
    U.shadow(headline,.91,0,2,4)
    U.circle(self,"speaker" if journal.prefs.sound else "silent",1226,39,58,func():app.mute(),"glass","声音")
    U.circle(self,"gear",1300,39,58,func():app.settings(),"glass","设置")
    U.circle(self,"book",1300,688,58,func():app.log_screen(),"glass","学习手记")
    if not journal.prefs.reduced:U.animate(logo,.39,10.)

func key_event(e:InputEventKey)->bool:
    if e.keycode in [KEY_ENTER,KEY_SPACE] and get_viewport().gui_get_focus_owner()==null:
        app.begin()
        return true
    return false
