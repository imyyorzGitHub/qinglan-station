extends "res://ui/ledger.gd"
## The island in the pocket map is coloured from the same height/road
## survey used to walk across the island. Icons follow their real places.
var topo:Texture2D
var topo_centre=Vector2.ZERO
var scale_map=7.65
func bake_atlas():
    var field=g.land
    var d=field.N
    var sheet=Image.create(d,d,false,Image.FORMAT_RGB8)
    var tile=RandomNumberGenerator.new()
    tile.seed=21623
    for j in d:
        for i in d:
            var k=j*d+i
            var h=field.heights[k]
            var c=Color("90c9c2")
            if h<=.097:
                if h>-.4: c=Color("c7e3ca")
                elif h> -1.2: c=Color("a5d9cd")
            else:
                c=Color("cee09b") if h<1.86 else Color("a9cf83") if h<3.3 else Color("85b574") if h<4.63 else Color("689d6a")
                var sand=float(field.weights[k*4+1])/255.
                var rock=float(field.weights[k*4+2])/255.
                var path=float(field.weights[k*4])/255.
                c=c.lerp(Color("a6a974"),rock*.76)
                c=c.lerp(Color("f4d782"),sand)
                c=c.lerp(Color("ffebbc"),smoothstep(.0,.62,path))
                if h<.35: c=c.lerp(Color("ffe7a4"),.64)
                var diff=field.heights[k-1]-field.heights[k+1]
                c*=clampf(1.+.186*diff,.77,1.26)
            sheet.set_pixel(i,j,c*tile.randf_range(.972,1.028))
    topo=ImageTexture.create_from_image(sheet)
func spot(x,z):
    return topo_centre+Vector2(x,z)*scale_map
func coord(p):
    return spot(p.x,p.z)
func house(x,y,roof):
    var p=spot(x,y)
    var r=13.
    box(p.x-11.,p.y-6.,22.,19.,Color("ffedc3"),2,Color("946244"),2)
    poly([p+Vector2(-1.25,.0)*r,p+Vector2(.0,-1.29)*r,p+Vector2(1.25,.0)*r],roof)
    stem([p+Vector2(-1.21,.0)*r,p+Vector2(.0,-1.27)*r,p+Vector2(1.21,.0)*r],Color("874b32"),2.4)
    box(p.x-3.,p.y+4.,6.,9.,MUD,1)
# Keep tap rectangles clear even when the tide pool moves to the opposite
# beach, a festival takes over the pier or both transport buttons are up.
var occupied=[]
func space_for(area:Rect2):
    if not Rect2(topo_centre-Vector2(346.,321.),Vector2(692.,642.)).encloses(area):return false
    var safe=area.grow(4.)
    for earlier in occupied:
        if safe.intersects(earlier):return false
    return true
func lay_out(preferred,span):
    var half=Vector2(span*.5,21.)
    var area=Rect2(preferred-half,half*2.)
    var nearest=preferred
    if not space_for(area):
        var cost=INF
        for j in range(-5,6):
            for i in range(-7,8):
                var shift=Vector2(i*29.,j*24.)
                var score=shift.length_squared()
                if score>=cost:continue
                area.position=preferred-half+shift
                if space_for(area):
                    nearest=preferred+shift
                    cost=score
    occupied.append(Rect2(nearest-half,half*2.))
    return nearest
func pin_at(pos,title,key,dx,dy,main):
    var p=coord(pos)
    var k="station_walk@"+key[-1] if key.begins_with("platform") else "place@"+key
    var r=Vector2(dx,dy)
    var s=20 if main else 18
    var span=measure(title,s)+27.
    var t=lay_out(p+r,span)
    var bg=GREEN if main else CARD
    var c=PARCH if main else DARK
    if hover(k):
        bg=SUNNY
        c=DARK
    line(p,t,PINE,1.72)
    dot(p.x,p.y,6.4,IVORY)
    dot(p.x,p.y,5.4,RUST if not main else HONEY)
    box(t.x-span*.5,t.y-16.,span,32.,bg,16,PINE if main else LINE,1,3)
    middle(title,t.x,t.y-1.,s,c)
    register(k,Rect2(t-Vector2(span*.5,21.),Vector2(span,42.)))
func atlas():
    if topo==null: bake_atlas()
    leaf(1190.,728.)
    var centre=Vector2(cx-215.,cy)
    scale_map=7.92
    topo_centre=centre
    occupied.clear()
    if g.voyage.useful():occupied.append(Rect2(centre+Vector2(-321.,228.),Vector2(257.,67.)))
    if g.milk.offered():occupied.append(Rect2(centre+Vector2(91.,236.),Vector2(242.,65.)))
    var x=cx+186.
    var y=cy-264.
    var r=Rect2(centre-Vector2(350.,327.),Vector2(700.,654.))
    draw_texture_rect_region(topo,r,Rect2(9.5,16.853,221.,206.294))
    var points=[spot(-17.9,-18.63),spot(-16.55,-18.58),spot(-16.55,7.61)]
    var water=BLUE if b.water else Color("bd9a67")
    stem(points,water,10.)
    var lake=points[2]
    oval(lake.x,lake.y,25.,21.,water)
    for j in [2.36,-5.59]:
        var at=spot(-16.55,j)
        box(at.x-16.,at.y-6.,32.,12.,Color("b37840"),3,MUD,1)
    var dock=spot(3.2,21.9)
    box(dock.x-9.,dock.y,18.,110.,Color("ba8345"),1,MUD,2)
    box(dock.x-24.,dock.y+90.,48.,27.,Color("b98243"),2,MUD,2)
    for j in 10: line(dock+Vector2(-8.,j*9.),dock+Vector2(8.,j*9.),PALE,1.)
    var rng=RandomNumberGenerator.new()
    rng.seed=581
    for j in 135:
        var treex=rng.randf_range(-35.6,36.)
        var treez=rng.randf_range(-33.44,28.1)
        var distance=g.land.height(treex,treez)
        if distance<.4 or g.land.road(treex,treez)>.31: continue
        var p=spot(treex,treez)
        var tint=[Color("598c54"),Color("437c56"),Color("91ad54")][j%3]
        box(p.x-1.,p.y-2.,2.,11.,MUD)
        dot(p.x,p.y-5.,rng.randf_range(4.,8.),tint)
    var coast=[]
    var railway=g.town.line
    for i in range(0,railway.points.size(),7): coast.append(coord(railway.points[i]))
    coast.append(coord(railway.points[-1]))
    stem(coast,Color("76583d"),6.)
    stem(coast,Color("f9dab0"),2.)
    for j in range(1,coast.size()-1):
        var d=(coast[j+1]-coast[j-1]).normalized().orthogonal()*4.
        line(coast[j]-d,coast[j]+d,Color("755133"),1.6)
    for f in g.town.fronts: house(f[1],f[2],SCARLET)
    house(-4.39,-3.12,SCARLET)
    house(-21.96,-9.16,HONEY)
    house(6.56,-18.89,Color("a76639"))
    house(25.38,14.42,SCARLET)
    for j in 3:
        var a=spot(g.hero.UPDRAFTS[j].x,g.hero.UPDRAFTS[j].z)
        if b.delivered:
            var wh="wind@"+str(j)
            dot(a.x,a.y,19.,HONEY if hover(wh) else GREEN)
            dot(a.x,a.y,19.,IVORY,2.)
            art("wind",a.x,a.y,12.,IVORY)
            if not (j+5 in b.letters):
                dot(a.x+16.,a.y-16.,6.7,HONEY)
                dot(a.x+16.,a.y-16.,7.,IVORY,1.8)
            var bounds=Rect2(a-Vector2.ONE*24.,Vector2.ONE*48.)
            register(wh,bounds)
            occupied.append(bounds)
        else:
            art("wind",a.x,a.y,14.,IVORY)
    for j in g.yard.pieces.size():
        var p=coord(g.yard.pieces[j].position)
        dot(p.x,p.y,4.,SCARLET)
    for j in g.yard.shells.size():
        if not g.yard.shells[j].visible: continue
        var a=coord(g.yard.places[j])
        art("shell",a.x,a.y,9.)
    var sites=[["source","水闸",-56.,-49.],["tower","风车坡",53.,-55.],["mill","磨坊",-89.,-9.],["apricot1","杏林",-86.,49.],["home","面包房",56.,-44.],["light","灯塔",62.,18.],["dock","晴岚港",2.,32.]]
    sites.append_array([["platform0","杏林口站",-54.,21.],["platform1","风车坡站",-41.,-64.],["platform2","白灯塔站",31.,-58.]])
    if g.sands.available():sites.append(["kite","飞鱼风筝"+("  LB" if pad else "" if touch else "  0"),-134.,64.])
    if g.lantern.available():
        var light="坐灯鲸" if b.lantern>=7 else "第一百扇窗"
        sites.append(["lantern",light+("  R3" if pad else "" if touch else "  9"),91.,21.])
    if g.fizz.available():
        sites.append(["fountain","海风汽水"+("  RB" if pad else "" if touch else "  Z"),-80.,16.])
    if g.blooms.offered():
        var florist="珊瑚花铺" if b.home or b.bouquet else "给妈妈的花"
        sites.append(["petals",florist+("  L3" if pad else "" if touch else "  U"),78.,-17.])
    if g.fairs.announced():
        var off=[Vector2.ZERO,Vector2(11.,72.),Vector2(-61.,88.),Vector2(129.,-2.),Vector2(-96.,-1.)][g.fairs.season]
        sites.append(["fair",g.fairs.label(),off.x,off.y])
    var target=q.goal
    if target in ["table","counter","bell","oven"]: target="home"
    if target.begins_with("apricot"): target="apricot1"
    if target=="ferry": target="dock"
    for s in sites:
        pin_at(g.town.landmarks[s[0]],s[1],s[0],s[2],s[3],s[0]==target)
    if b.delivered:
        var pool=g.cove.target()
        pin_at(pool,"小蟹湾" if b.neighbours==3 else "会走的螺壳","tide",98.*signf(pool.x),10.,false)
    if g.homing.available():pin_at(q.point("pigeon"),"给阿浦的信"+("" if pad or touch else "  7"),"pigeon",69.,64.,false)
    if b.home and not g.hero.body.desired_load:pin_at(q.point("postoffice"),"南风邮局","postoffice",-22.,-51.,false)
    if g.painter.available():pin_at(q.point("say_gu"),"街头写生"+("" if pad or touch else "  8"),"say_gu",74.,47.,false)
    if g.rain.offer(): pin_at(q.point("say_lan"),"雏菊伞", "say_lan",49.,31.,false)
    if q.goal!="":
        var pt=coord(q.point(q.goal))
        dot(pt.x,pt.y,15.+2.7*sin(now*3.82),PARCH,2.)
        star(pt.x,pt.y,12.,HONEY)
    if b.cat_friend:
        var pt=coord(g.pets.cat.position)
        art("cat",pt.x,pt.y,10.,Color("cd782f"),CARD)
    var loc=coord(g.hero.body.position)
    dot(loc.x,loc.y,12.,IVORY)
    dot(loc.x,loc.y,9.63,SCARLET)
    var arrow1=Vector2.UP.rotated(g.hero.body.rotation.y+PI)
    var v=Vector2(sin(g.hero.body.rotation.y),cos(g.hero.body.rotation.y))
    poly([loc+v*19.,loc+v.rotated(.69)*8.71,loc+v.rotated(-.69)*8.71],SCARLET)
    if g.voyage.useful():
        var c=centre+Vector2(-193.,261.)
        var title="和妈妈出海" if b.crates.is_empty() else "做早班船的点心"
        button("canal",title+("  X" if pad else "" if touch else "  O"),c.x,c.y,253.,61.,0,"",22+large)
    if g.milk.offered():
        var u=centre+Vector2(212.,268.)
        var name="骑车送早餐" if g.milk.Mail.open(b) else "骑车逛小镇"
        button("cycle",name+("  Y" if pad or not touch else ""),u.x,u.y,236.,58.,0,"bell",22+large)
    var north=centre+Vector2(-298.,-269.)
    star(north.x,north.y,28.,INK)
    star(north.x,north.y,20.,PARCH)
    dot(north.x,north.y,4.,RUST)
    middle("北",north.x,north.y-36.,17,INK)
    box(r.position.x,r.position.y,700.,654.,CLEAR,3,MUD,2)
    middle("晴岚岛",x+173.,y,51,PINE,PEN)
    for side in [-1.,1.]: ear(x+173.+side*98.,y+7.,.83,HONEY,side)
    middle("第 %d 天    ·    %s"%[b.day,["早晨","上午","午后","傍晚"][clampi(int(g.hour*4.),0,3)]],x+173.,y+58.,22,MUD,SONG)
    field_label(x+2.,y+132.,346.,"今天想做的事")
    word(q.label,x+2.,y+210.,25+large,GREEN,BOLD,LEFT,0,UNDER,352.)
    para(q.hint,x+3.,y+255.,336.,20+large/2,MUD,REG,31.)
    button("itinerary","沿路走过去",x+171.,y+346.,325.,66.,0,"pin",25+large)
    var ky=y+431.
    dot(x+11.,ky,10.,SCARLET)
    word("小满",x+36.,ky,19,PINE)
    star(x+138.,ky,11.,HONEY)
    word("目的地",x+158.,ky,19,PINE)
    art("wind",x+264.,ky,13.,BLUE)
    word("上升气流",x+282.,ky,18,PINE)
    var tip="点地图上的地名可以过去逛一逛。路上随时能停下，换个方向走。"
    if b.delivered and b.wind_mail()<3:
        tip="风里的信  %d / 3　点风纹就能去风口。\n撑伞飞向金色的信，收齐有礼物。"%b.wind_mail()
    if b.day>=2:
        tip="纸鸢号　点站名乘车，半路也能跳下去。\n坐着看海时可以拍照。" if b.wind_car else "风车坡站的车要换风叶，需 8 枚贝币。\n点站名或按 R，去车站看看。"
    if g.fairs.after_close(): tip+="\n"+g.fairs.invitation()+"，点"+g.fairs.label()+"就能出发。"
    para(tip,x,y+487.,361.,19+large/2,MUD,REG,29.)

