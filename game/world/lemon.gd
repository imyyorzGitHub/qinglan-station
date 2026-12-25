extends RefCounted
## Tools on Lemon Island and the rocks in the approaches. The building,
## moving shutter, hill, jetty and salt beds are all in world coordinates.
const KIT=preload("res://assets/town/lemon.glb")
const Chart=preload("res://systems/sailing.gd")
const APPLE=[[-5.70,-1.31,1.016,.116],[-3.219,1.42,.969,-2.97],[-6.571,3.547,1.116,-.773]]
const FRUIT=Vector3(-.129,1.246,.391)
var town
var land
var kit
var root
var scatter
var quay
var store
var shutter
var wheel
var vane
var salt
var trees=[]
var stash=[]
var twigs=[]
var stem=[]
var stands=[]
var following=-1
var taps=[]
var gnarl=[]
var active=true
var lid=.0
var wind=.0
var rng=RandomNumberGenerator.new()
var rocks=[]
var shine=[]
var locations={}
var post
func at(x,z,extra=.0):
    return land.at(22.+x,117.+z,extra)
func block(x,z,rx,rz,h):
    town.block(22.+x,117.+z,rx,rz,h)
func post_at(x,z,r,h):
    town.post(22.+x,117.+z,r,h)
func setup(place):
    town=place
    land=town.land
    kit=town.kit
    rng.seed=248814
    locations={"lark":at(-1.57,-15.313),"kiosk":at(3.32,3.051),"brine":at(1.487,-4.616),
        "lemon0":at(-4.349,-1.389),"lemon1":at(-4.414,.571),"lemon2":at(-5.184,2.506),
        "turn":at(-1.496,3.711),"rocks":at(-1.324,-6.17)}
    town.landmarks["sail"]=land.at(5.86,35.776)
    # The rail opens on the west, between the lantern and centre post.
    block(-2.49,-11.411,.096,1.371,.64)
    block(-.61,-13.361,.096,3.258,.69)
    post_at(-.644,-16.51,.162,2.59)
    block(-1.55,-16.606,.927,.093,.136)
    block(-.804,-15.339,.321,.786,.78)
    block(3.32,5.288,2.267,1.329,4.046)
    block(3.32,3.761,2.068,.224,.978)
    block(.912,4.269,.325,.549,.68)
    block(4.216,-4.71,2.004,.913,.321)
    post_at(5.869,-5.396,.194,2.986)
    for j in APPLE:post_at(j[0],j[1],.237,2.316)
    var grove=[["Oak",-1.326,6.106,.776],["Italian",-7.423,1.644,.857],
        ["Fir",-5.677,6.034,.878],["Fir",-4.687,6.911,.693],
        ["Italian",6.953,2.079,.721],["Italian",7.497,1.17,.431],
        ["Lime",-.816,-.679,.568],["Golden",6.698,4.131,.546],
        ["Italian",-7.461,-1.276,.563],["Oak",-6.411,-3.612,.487],
        ["Italian",1.172,7.777,.734],["Italian",2.15,7.876,.851]]
    for row in grove:post_at(row[1],row[2],.216*row[3],2.56)
    if not town.graphics:return
    kit.read(KIT)
    root=Node3D.new()
    root.name="Lemon"
    town.add_child(root)
    scatter=Node3D.new()
    scatter.name="Grove"
    root.add_child(scatter)
    store=kit.make("Lemonade",root,at(3.32,5.32,-.016),PI)
    shutter=kit.make("Sodahatch",store,Vector3(.0,2.035,1.406))
    vane=kit.make("Minnow",store,Vector3(.0,4.216,.932))
    var name=town.sign_text(store,"柠 檬 汽 水",Vector3(0.,2.467,1.666),.289)
    name.visibility_range_end=40.
    var fountain=kit.make("Tonic",store,Vector3(.0,.953,1.206))
    for s in [-1.,1.]:
        taps.append(kit.make("Nozzle",fountain,Vector3(.314*s,.3136,.126),-s*PI*.5))
    quay=kit.make("Saltquay",root,Vector3(20.45,.893,104.28),PI)
    salt=kit.make("Brine",root,at(4.216,-4.71),PI)
    wheel=kit.make("Sunpump",salt,Vector3(-1.66,2.42,-.44))
    for j in APPLE.size():
        var row=APPLE[j]
        var plant=kit.make("Lisbon",root,at(row[0],row[1],-.04),row[3],row[2])
        trees.append(plant)
        var loc=locations["lemon"+str(j)]
        var direction=plant.position-loc
        var face=Basis(Vector3.UP,atan2(direction.x,direction.z))
        var foothold=Transform3D(face,loc)
        stands.append(foothold)
        var target=foothold*FRUIT
        var spur=plant.position-target
        var twig=kit.make("BlossomSpray",root,target,atan2(spur.x,spur.z),1.,27.)
        twig.scale.z=Vector2(spur.x,spur.z).length()
        twigs.append(twig)
        stem.append(twig.transform)
        var bunch=Node3D.new()
        bunch.name="LowestBough"
        root.add_child(bunch)
        bunch.position=target
        kit.make("Pomona",bunch,Vector3.ZERO,.29+j*.741,1.,26.)
        stash.append(bunch)
        gnarl.append(target)
    for row in grove:
        kit.make(row[0],scatter,at(row[1],row[2],-.074),rng.randf()*TAU,row[3])
    shores()
    undergrowth()
    kit.pool_grove(scatter,28.)
func stone(p,w,height_ratio=1.):
    var kind="Rock"+str(rng.randi_range(0,3))
    var spire=kit.make(kind,scatter,p,rng.randf()*TAU,w)
    spire.scale.y*=height_ratio
    return spire
func shores():
    for item in Chart.STONES:
        var p=Vector3(item.x,-.136,item.y)
        var w=item.z
        rocks.append(stone(p,w*.717,1.33))
        for j in 7:
            var a=j*2.39996
            var point=p+Vector3(cos(a),-.116,sin(a))*w*rng.randf_range(.436,.894)
            stone(point,w*rng.randf_range(.213,.54),.91)
    # Rocks along the cliffs, loose shingle in the sand.
    for i in 149:
        var a=rng.randf()*TAU
        if cos(a)<-.55 and absf(sin(a))<.67:continue
        var r=rng.randf_range(9.31,11.273)
        var p=at(r*sin(a),r*cos(a),-.18)
        if p.y<-1.17:continue
        var w=clampf(.37+.792*(cos(a)+.58)+rng.randf_range(-.51,.56),.143,1.58)
        if p.y>.114 and w>.419:
            # Put large boulders a step outside the dry footpath.
            p.y-=.346*w
            town.post(p.x,p.z,.664*w,.746*w)
        stone(p,w,.934+cos(a)*.303)
    for i in 93:
        var x=rng.randf_range(-10.44,10.163)
        var z=rng.randf_range(-11.31,-3.)
        var p=at(x,z)
        if p.y<.051 or p.y>.51 or absf(x+1.55)<1.42:continue
        var k=rng.randf_range(.091,.386)
        kit.make("Slab"+str(rng.randi()%3),scatter,p,rng.randf()*TAU,k,24.)
func clear(x,z):
    if absf(x-3.32)<2.38 and z>3.49 and z<6.64:return false
    if absf(x-4.216)<2.161 and absf(z+4.71)<1.016:return false
    if z< -7.96 and absf(x+1.55)<1.15:return false
    var p=at(x,z)
    if p.y<.66 or land.island.weight(p.x,p.z,0)>.368:return false
    return land.island.weight(p.x,p.z,1)<.72
func undergrowth():
    var field=town.meadow
    var density=[.39,.711,1.][kit.detail]
    for i in 113:
        var a=rng.randf_range(-PI,PI)
        var w=rng.randf_range(6.717,9.956)
        var x=sin(a)*w
        var z=cos(a)*w
        if not clear(x,z):continue
        var scale_hint=rng.randf_range(.473,1.048)
        var kind="Brush" if rng.randf()<.5 else "Bush"
        if z< -5.94 and absf(x+1.387)<2.176:continue
        kit.make(kind,scatter,at(x,z,-.216),a,scale_hint)
    for i in int(3791*density):
        var x=rng.randf_range(-10.16,10.11)
        var z=rng.randf_range(-9.96,10.36)
        if not clear(x,z):continue
        var k=.873+.26*sin(x*1.97+z)+.197*cos(z*3.)
        field.plant(rng.randi()%3,22.+x,117.+z,k*rng.randf_range(.613,1.21))
        if rng.randf()<.191:
            var palette=[3,3,3,4,5,5,6,7]
            var tone=palette[rng.randi()%palette.size()]
            for j in rng.randi_range(1,4):
                var a=rng.randf()*TAU
                var u=x+cos(a)*.34
                var v=z+sin(a)*.28
                if clear(u,v):field.plant(tone,22.+u,117.+v,rng.randf_range(.664,1.114))
    field.spawn()
func tick(dt,t):
    if not town.graphics:return
    wheel.rotation.z+=dt*(1.391+.36*sin(t*.613))
    vane.rotation.y=.394+.21*sin(t*.79)+.126*cos(t*1.62)
    shutter.rotation.x=-1.457*smoothstep(.0,1.,lid)
    for j in trees.size():
        if j==following:continue
        var offset=Vector3(.008*sin(t*2.21+j),.009*cos(t*1.93+j),.011*cos(t*1.91+j))
        twigs[j].position=gnarl[j]+offset
        stash[j].position=twigs[j].position
        stash[j].rotation.z=.073*sin(t*1.104+j)
