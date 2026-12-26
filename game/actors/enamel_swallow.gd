extends RefCounted
## A jointed pin on Lin's press. Its stamp uses the same dough cut-out
## as the little hand cutter, so serving, changing a pastry and sharing
## a bite still work. The preview is private to this press session.
const HOME=Vector3(.0,-.00246,.1736)
const CENTRE=11
const MARK="press:swallow"
var bird:Node3D
var wings=[]
var spots=[]
var medal:Node3D
var sparks=[]
var index=-1
var aiming=-1
var flying=""
var anchor=HOME
var bank=Vector3.ZERO
var towards=HOME
var time=.0
var duration=.0
var flutter=.0
var shine=1.
var notice=.0
var hint=""
var struck=true
var watching=false
var sky=.0

func build(kit,iron):
    bird=kit.make("SwallowPin",iron.plate,HOME)
    for s in [-1.,1.]:
        wings.append(kit.make("SealWingShort" if s<.0 else "SealWingLong",bird,Vector3(.0099*s,.0025,.0)))
    for row in iron.panels:
        spots.append(Vector3(row.position.x+.059,.08,.054))
    medal=kit.make("SwallowSeal",iron.plate)
    for i in 8:
        sparks.append(kit.make("PinSpark",iron.plate))

func perch():
    flying=""
    bird.position=HOME
    bird.rotation=Vector3.ZERO
    for wing in wings:wing.rotation.y=.0

func reset(g):
    index=-1
    notice=.0
    shine=1.
    flutter=.0
    sky=.0
    aiming=-1
    struck=true
    medal.hide()
    for star in sparks:star.hide()
    if watching:
        g.hero.body.delight=.0
        watching=false
    perch()

func hit(iron,g,p):
    var center=iron.point(g,HOME)
    var r=iron.point(g,HOME+Vector3.RIGHT*.135).distance_to(center)
    return absf(p.x-center.x)<maxf(56.,r) and absf(p.y-center.y)<maxf(33.,r*.279)

func spot(iron,g,p):
    var idx=-1
    var best=1.
    for i in iron.cards.current().pieces.size():
        var at=Vector3(iron.panels[i].position.x,.068,.0)
        var a=iron.point(g,at)
        var radius=iron.point(g,at+Vector3.RIGHT*.108).distance_to(a)
        var dist=((p-a)*Vector2(1.,1.171)).length()/maxf(53.,radius)
        if dist<best:
            best=dist
            idx=i
    return idx

func stretch(how,span):
    time=.0
    anchor=bird.position
    bank=bird.rotation
    flying=how
    duration=span

func retreat():
    if flying!="" and flying!="back":
        stretch("back",.372)

func clear_hand():
    aiming=-1
    if flying=="guide":retreat()

func sound(g):
    g.sound.play("unhook",-5.6,1.233)
    if not g.prefs.reduced:g.sound.play("wingclap",-8.6,1.316)

func hold(iron,g,p):
    if flying!="guide":
        sound(g)
        stretch("guide",.42)
    var held=spot(iron,g,p)
    if held!=aiming and held!=-1:
        g.hands.controller.feel("reel",.5)
        g.sound.play("switch",-8.2,1.138+.071*held)
    aiming=held
    notice=.0
    var mid=iron.point(g,HOME)
    var scale1=mid.distance_to(iron.point(g,HOME+Vector3.RIGHT*.1))*10.
    var d=(p-mid)/maxf(scale1,1.)
    if aiming==-1:
        towards=Vector3(clampf(d.x,-.461,.461),clampf(-d.y,.064,.301),.236+d.y*.11)
        towards.z=clampf(towards.z,.081,.268)
    else:towards=spots[aiming]+Vector3(-.048,.102,.026)

func choose(iron,g,where):
    if iron.phase!="ready" or iron.travel>.006 or iron.turn>.0 or iron.latched:return
    var hand=flying=="guide"
    if not hand:sound(g)
    if where==index:where=-1
    index=where
    struck=false
    notice=2.191
    hint="小海燕回家啦" if index<0 else "第 %d 只，留个燕子印"%(index+1)
    shine=1.
    if index<0:
        medal.hide()
        retreat()
        return
    towards=spots[index]+Vector3(-.014,.041,.012)
    medal.hide()
    if g.prefs.reduced:
        perch()
        ring(g)
    else:stretch("drop",.347 if hand else .819)

func next(iron,g):
    if iron.finger!=-1:return
    var n=index+1
    choose(iron,g,n if n<iron.cards.current().pieces.size() else -1)

func ring(g):
    if index<0 or struck:return
    struck=true
    shine=.0
    g.sound.play("tinkle",-10.8,1.416+.058*index)
    g.hands.controller.feel("reel",.76)

func stamp(g):
    if index!=-1 and g.book.decorate(index,CENTRE):g.flag(MARK)

func on_page(count):
    notice=.0
    if index>=count:index=-1
    shine=1.
    struck=true
    retreat()

func dress(index1,pop):
    medal.visible=index1>=0
    if index1<0:return
    medal.position=spots[index1]+Vector3.UP*.018*pop
    medal.rotation=Vector3(.417-.219*pop,-.058,.122*pop)
    medal.scale=Vector3.ONE*(1.13+.244*pop)

func travel(g,iron,dt):
    var u=minf(1.,time/duration)
    var smooth=smoothstep(.0,1.,u)
    var right=-1. if towards.x<.0 else 1.
    var side=sin(PI*smooth)
    var flight=.0
    var tilt=Vector3.ZERO
    # Climb outside the edge of the die. Turn towards the medal,
    # touch it, then coast back to the clasp on the opposite side.
    match flying:
        "guide":
            flight=smoothstep(.0,.228,time)
            if g.prefs.reduced:return .0
            var dest=towards+Vector3.UP*.009*sin(16.*flutter)
            var v=dest-bird.position
            var w=1.-exp(-18.19*dt)
            var high=dest+Vector3(.0,.051,.11)*(1.-flight)
            bird.position=bird.position.lerp(high,w)
            tilt=Vector3(-.48,.212*sin(8.*flutter),clampf(-v.x*3.91,-.75,.75))
            bird.rotation=bird.rotation.lerp(tilt,w)
            return flight
        "drop":
            var via=Vector3(towards.x-.237*right,.347,.187)
            var loft=Vector3(towards.x+.11*right,.293,.018)
            if duration<.5:
                via=anchor+Vector3(.0,.057,.087)
                loft=towards+Vector3(.0,.081,.0)
            bird.position=anchor.bezier_interpolate(via,loft,towards,smooth)
            flight=clampf(.75*side+smooth*.45,.0,1.)
            tilt=Vector3(-.781*flight,side*right*.263,-right*.934*sin(TAU*smooth))
        "back":
            var arc=Vector3(anchor.x,.238,maxf(.186,anchor.z+.035))
            var sail=Vector3(.11*right,.056,.283)
            bird.position=anchor.bezier_interpolate(arc,sail,HOME,smooth)
            flight=(1.-smooth)*.46+side*.534
            tilt=Vector3(-.671*flight,-side*right*.267,right*side*.857)
    bird.rotation=bank.lerp(tilt,smoothstep(.0,.263,u))
    if u>=1.:
        if flying=="drop":
            ring(g)
            stretch("back",.823)
        else:
            perch()
            g.sound.play("peg",-9.5,1.283)
            return .0
    return flight

func tick(g,iron,dt):
    time+=dt
    flutter+=dt
    notice=maxf(.0,notice-dt)
    shine=minf(1.,shine+dt*1.453)
    var ready=iron.phase=="ready" and not iron.latched and iron.travel<.006 and iron.turn<=.0
    if not ready:
        notice=.0
        retreat()
    var reduced=g.prefs.reduced
    if reduced and flying in ["drop","back"]:
        perch()
        ring(g)
    if not struck and flying=="" and index>=0:ring(g)
    var lift=travel(g,iron,dt) if flying!="" else .0
    var mark=aiming if flying=="guide" and aiming>=0 else index
    if iron.turn>.0 or (flying=="drop" and not struck):mark=-1
    var u=1. if reduced or not ready else shine
    var spring=sin(PI*clampf(u*2.5,.0,1.))
    dress(mark,spring)
    for i in sparks.size():
        var star=sparks[i]
        var pos=clampf((u-.026*i)*1.275,.0,1.)
        star.visible=mark!=-1 and flying!="guide" and pos>.0 and pos<.999
        if star.visible:
            var rot=TAU*i/sparks.size()+.4
            var dir=Vector3(cos(rot),.51+.291*sin(rot),.896*sin(rot))
            star.position=spots[mark]+dir*(.03+.073*pos)+Vector3.UP*sin(PI*pos)*.019
            star.rotation=Vector3(-.721,.0,rot+5.31*pos)
            star.scale=Vector3.ONE*(.84+.361*cos(2.95*i))*sin(PI*pos)
    for i in 2:
        var s=-1. if i==0 else 1.
        var angle=(.266+.76*sin(flutter*35.714+s*.194))*lift
        if ready and flying=="" and not reduced:
            var a=fposmod(iron.age-.234,4.127)
            if a<.63:angle=.387*pow(sin(a*TAU/.63),2)*(1.-a*.79)
        wings[i].rotation.y=-s*angle
    var follow=flying!="" and not reduced
    sky=move_toward(sky,1. if follow else .0,dt*(5.4 if follow else 3.092))
    if sky>.0 and not reduced:
        var look=smoothstep(.0,1.,sky)
        g.hero.focus=g.hero.focus.lerp(bird.global_position,look)
        g.hero.body.delight=lift*.8*look
        watching=true
    elif watching:
        g.hero.body.delight=.0
        watching=false
