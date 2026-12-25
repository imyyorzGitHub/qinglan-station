extends RefCounted
## Flats, wire clouds, slotted waves and the two painted wooden actors.
## The tender and its passengers use the same moving reference frame.
const PLAY=preload("res://assets/props/windtheatre.glb")
const S=preload("res://systems/spool.gd")
var stage
var pieces
var boat
var windmill
var arms
var tower
var gulls=[]
var clouds=[]
var surf=[]
var steam=[]
var girl
var kitten
var flag
var coin
var flip=.0
var start_bell=.0
var swash=.0
var pulleys=.0
var rolling=.0
var last=.0
var lit=false
func build(v):
    if pieces:return
    stage=weakref(v)
    if not v.kit.parts.has("IslandScreen"):v.kit.read(PLAY)
    pieces=Node3D.new()
    pieces.name="Playhouse"
    v.root.add_child(pieces)
    v.make("IslandScreen",Vector3.ZERO,pieces)
    for j in 3:
        clouds.append(v.make("Cumulus"+str(j),Vector3.ZERO,pieces))
        surf.append(v.make("Wavetop"+str(j),Vector3.ZERO,pieces))
        steam.append(v.make("ToyPuff",Vector3.ZERO,pieces))
    for j in 4:gulls.append(v.make("ReefGull",Vector3.ZERO,pieces))
    windmill=v.make("Cloudmill",Vector3(.381,.944,-.044),pieces)
    arms=v.make("Turnstile",Vector3(.0,.192,.111),windmill)
    windmill.scale=Vector3.ONE*.896
    tower=v.make("Whitepoint",Vector3(-.864,.93,.026),pieces)
    tower.scale=Vector3.ONE*.894
    boat=v.make("BellTender",Vector3.ZERO,pieces)
    flag=v.make("StarPennant",Vector3(-.062,.021,.0),boat)
    coin=v.make("PawFare",Vector3.ZERO,pieces)
    flip=.0
    girl=v.make("PocketGirl",Vector3.ZERO,pieces)
    kitten=v.make("PocketCat",Vector3.ZERO,pieces)
    start_bell=.0
    swash=.0
    last=.0
    pulleys=.0
    rolling=.0
    lit=false
func close():
    if not pieces:return
    pieces.queue_free()
    pieces=null
    gulls.clear()
    clouds.clear()
    surf.clear()
    steam.clear()
    stage=null
func clockwork(dt,s):
    var v=stage.get_ref()
    var t=v.t
    var turns=s.crank
    var wave=1.-exp(-dt*9.37)
    var speed=(turns-last)/maxf(.004,dt)
    last=turns
    rolling=lerpf(rolling,smoothstep(.0,.49,absf(speed)),wave)
    pulleys=TAU*turns
    swash+=dt*(.583+rolling*.918)
    arms.rotation.z=-pulleys*.624-.327*t
    for j in 3:
        var y=.972-.0183*j+.0036*sin(1.561*t+1.485*j)
        var a=sin(swash*1.977+j*1.417+pulleys*.37)
        surf[j].position=Vector3(-.25+.043*a,y,-.024+j*.077)
        var time=t*.374+j*2.391+pulleys*.245
        clouds[j].position=Vector3(-.551+.414*j+.077*cos(time),1.423+.094*(j%2)-.012*sin(time),-.181+.046*j)
        clouds[j].scale=Vector3.ONE*(.796-.163*j)
    for i in gulls.size():
        var angle=1.51*i+.441*t+pulleys*.174
        var centre=.31*cos(.77*t+pulleys*.221)-.26
        var at=Vector3(centre+.087*(i-2),1.466+.024*sin(2.84*angle)+i*.019,-.083+.041*sin(angle))
        gulls[i].position=at
        gulls[i].rotation=Vector3(.263*sin(angle*3.31),.412*sin(angle),.151*cos(2.568*angle))
        gulls[i].scale=Vector3.ONE*(1.046-i*.067)
    var last_show=s.part>=S.HAT
    var anchor=Vector3(-.531,1.034,.119)
    if not last_show:
        anchor.x=-.482+.272*cos(.684*t-.413+pulleys*.39)
        if s.part in [S.LOOP,S.PEG,S.OIL]:
            anchor.x=-.266+.377*cos(.634+pulleys*.519)
    anchor.y+=.012*sin(t*2.617)+.006*cos(t*3.211+pulleys*.59)
    boat.position=anchor
    boat.rotation=Vector3(.0,.131*sin(.991*t),.055*sin(t*1.81-.63+pulleys*.413))
    flag.visible=s.part in [S.LOOP,S.PEG]
    flag.rotation.y=.146*sin(t*2.77)
    for j in steam.size():
        var u=fposmod(j/3.+t*.55,.9999)
        steam[j].position=anchor+Vector3(.079+.089*u+.022*cos(u*7.291),.126+.131*u,.0)
        steam[j].scale=Vector3.ONE*maxf(.001,(.142+.647*u)*sin(PI*u))
    var accepted=clampf(s.x/S.BOARD,.0,1.) if last_show else .0
    coin.visible=last_show
    if last_show:
        var u=1. if s.part==S.HAT or s.paid else .0
        flip=move_toward(flip,u,dt*2.452)
        var a=smoothstep(.0,1.,flip)
        var jump=sin(PI*a)
        coin.position=Vector3(.192+.039*cos(t*1.673),1.454+.011*sin(t*3.178)+.071*jump,.084)
        coin.rotation=Vector3(.138*cos(t*2.894),PI*(1.-a)+.254*cos(t*2.273),.161*sin(t*2.357))
    girl.visible=last_show
    kitten.visible=s.part>=S.CAT
    if last_show:
        var ship=v.q.whale
        var deck=ship.transform
        var from=boat.transform*Vector3(-.059,.017,.0)
        var onto=deck*v.q.PILOT
        var portion=1. if s.part>S.HAT else accepted
        var bob=sin(PI*portion)
        var p=from.lerp(onto,portion)+Vector3(.0,.193*bob,.061*bob)
        var r=.816+.074*bob-.213*portion
        girl.transform=Transform3D(Basis.from_euler(Vector3(.0,.311-.663*portion,-.199*bob)).scaled(Vector3.ONE*r),p)
        var cat=smoothstep(.294,.936,accepted) if s.part==S.CAT else (1. if s.part>S.CAT else .0)
        var leap=sin(PI*cat)
        var paws=from.lerp(deck*v.q.GUEST,cat)+Vector3(.0,.187*leap,.083*leap)
        var size=1.64-.556*cat
        kitten.transform=Transform3D(Basis.from_euler(Vector3(.0,.093+.43*cat,-.264*leap+.041*sin(4.292*t))).scaled(Vector3.ONE*size),paws)
        if s.part>=S.DEPART and not lit:
            start_bell=t
            lit=true
func glow(life,s):
    if not pieces:return
    var v=stage.get_ref()
    var t=v.t
    var beam=tower.to_global(Vector3(.0,.346,.0))
    life.mote(beam,.476,Color("ffc76d"),.443*v.lit)
    life.mote(beam,.174,Color("fff7bc"),.912*v.lit,1.,.414*t)
    for j in range(9):
        var u=fposmod(.113*j+t*.18,1.)
        var q=Vector3(1.027*cos(.988*t+.836*j),.039*sin(j+t),.914*sin(.943*t+.743*j))
        var p=boat.global_position+q*.092+Vector3.UP*(.047+.133*u)
        life.mote(p,.026,Color("ffffae"),.617*sin(PI*u)*v.lit,1.,t*1.71)
    if lit:
        var d=t-start_bell
        var center=v.q.whale.to_global(Vector3(1.897,.47,3.68))
        if d<2.731:
            for j in 30:
                var u=clampf(d*.61-j*.012,.0,1.)
                var at=j*2.39991
                var spread=.373+.111*sin(j*6.78)
                var p=center+v.root.global_basis*Vector3(spread*u*cos(at),u*spread*sin(at)-.33*u*u+.12*u,.121*u)
                life.mote(p,.043,Color("fff79a"),sin(PI*pow(u,.72)),1.,t*3.131+at)
