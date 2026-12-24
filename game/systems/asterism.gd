extends RefCounted
## A pair of stars at opposite ends of the viewing axis, and wires set
## at different depths. The cut-out is legible from exactly one direction.
const DEPTH=37.6
const PIVOT=7.75
const VIEWS=[
    [Vector2(-.836,.69),"小鱼","是我画在妈妈船票背面的小鱼！"],
    [Vector2(.87,-.47),"门铃","原来风铃的声音也会走这么远。"],
    [Vector2(-.943,-.637),"归帆","妈妈，这回我们在同一条船上。"]]
const MAPS=[
    [[-.98,.01],[-.61,.396],[-.12,.52],[.26,.38],[.588,.071],[.94,.474],[.883,.0],[.947,-.431],
     [.56,-.076],[.151,-.369],[-.276,-.441],[-.716,-.279],[-.594,.081],[-.43,.647],[.036,.72]],
    [[.0,.987],[-.181,.811],[-.51,.647],[-.651,.281],[-.647,.0],[.647,.0],
     [.65,.281],[.491,.647],[.181,.811],[-.12,-.21],[.0,-.311],[.119,-.214],
     [.138,-.541],[.254,-.896],[-.009,-.978],[-.132,-.632]],
    [[-.984,-.176],[-.582,-.581],[.582,-.586],[.987,-.184],[.031,-.175],[.021,.81],
     [-.662,.0],[.027,.0],[.667,.0],[.093,.581],[.517,.661],[.089,.444]]]
const THREADS=[
    [[0,1,2,3,4,5,6,7,8,9,10,11,0],[1,13,14,3],[1,11],[4,8]],
    [[0,1,2,3,4,5,6,7,8,0],[1,8],[3,6],[4,9,10,11,5],[10,12,13,14,15,10]],
    [[0,1,2,3,0],[4,5,6,7,8,9,7],[5,10,11,5]]]
const TINT=[Color("a8f7ff"),Color("ffcca3"),Color("fff5b0")]
var game
var centre
var bed
var focus
var zoom
var basis
var points=[]
var positions=[]
var edges=[]
var links=[]
var raw=[]
var beams
var light
var star
var cold
var gold
var part=0
var front=Vector3.ZERO
var rear=Vector3.ZERO
var eye
var emitting=.0
var time=.0
var found=.0
var spin=Vector2.ZERO
var wheel=Vector2.ZERO
var move_to=Vector2.INF
var finger=Vector2.INF
var initial=Vector2.ZERO
var hold=.0
var solved=false
var assist=false
func setup(g,stage,where,look,fov):
    game=g
    eye=where
    focus=look
    zoom=fov
    var view=(focus-eye).normalized()
    centre=eye+view*DEPTH
    basis=Basis.looking_at(view,Vector3.UP)
    bed=Node3D.new()
    bed.name="LanternStars"
    stage.add_child(bed)
    bed.position=centre
    bed.basis=basis
    var beam_mesh=g.town.kit.parts.Nightline[0][1]
    var star_mesh=g.town.kit.parts.Nightpoint[0][1]
    beams=material(Color("77bfe8"))
    light=material(Color("fffcc4"))
    cold=material(Color("65e5ff"))
    gold=material(Color("ffb34a"))
    for k in 20:
        points.append(instance(star_mesh,light))
        positions.append(Vector3.ZERO)
    for k in 22: links.append(instance(beam_mesh,beams))
    star=[instance(star_mesh,gold),instance(star_mesh,cold)]
    bed.hide()
func material(c):
    var mat=StandardMaterial3D.new()
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color=c
    return mat
func instance(mesh,mat):
    var piece=MeshInstance3D.new()
    piece.mesh=mesh
    piece.material_override=mat
    piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    piece.lod_bias=3.2
    piece.visible=false
    bed.add_child(piece)
    return piece
func open(k):
    bed.show()
    part=k
    raw.clear()
    edges.clear()
    spin=VIEWS[part][0]
    time=.0
    hold=.0
    solved=false
    found=.0
    emitting=.0
    assist=false
    finger=Vector2.INF
    move_to=Vector2.INF
    wheel=spin
    var drawing=MAPS[part]
    for j in drawing.size():
        var xy=drawing[j]
        var depth=sin(j*5.291+.761*part)*4.641+cos(j*1.41)*2.718
        var factor=(1.-depth/DEPTH)*(10.672 if part!=1 else 8.833)
        raw.append(Vector3(xy[0]*factor,xy[1]*factor,depth))
    for strip in THREADS[part]:
        for j in range(1,strip.size()): edges.append([strip[j-1],strip[j]])
    for j in points.size(): points[j].visible=j<drawing.size()
    for j in links.size(): links[j].visible=j<edges.size()
    for x in star: x.show()
    update(.0)
func limit(v):
    return Vector2(clampf(v.x,-1.12,1.12),clampf(v.y,-.907,.907))
func touch(pixel,is_drag):
    if solved or time<.19: return
    if not is_drag:
        finger=pixel
        initial=wheel
        move_to=Vector2.INF
    elif finger.is_finite():
        var h=game.lens.cam.get_viewport().get_visible_rect().size.y
        wheel=limit(initial+(pixel-finger)*2.882/maxf(h,168.))
func release(pixel,cancelled):
    if not finger.is_finite(): return
    if not cancelled and not solved and finger.distance_to(pixel)<13.:
        var camera=game.lens.cam
        var target=camera.unproject_position(rear)
        var shining=camera.unproject_position(front)
        if target.distance_to(pixel)<65.:
            move_to=Vector2.ZERO
        else:
            var height=camera.get_viewport().get_visible_rect().size.y
            move_to=limit(wheel+(pixel-shining)*1.989/maxf(128.,height))
    finger=Vector2.INF
func align_stars():
    if solved: return
    assist=true
    move_to=Vector2.ZERO
    game.sound.play("tinkle",-3.4,.81)
func close():
    finger=Vector2.INF
    move_to=Vector2.INF
    bed.hide()
func update(dt):
    time+=dt
    if solved: found+=dt
    var physical=game.hands.movement()
    if solved:
        wheel=Vector2.ZERO
    elif physical.length_squared()>.023:
        wheel=limit(wheel+physical*dt*(.643+.886*smoothstep(.063,.631,wheel.length())))
        move_to=Vector2.INF
    elif move_to.is_finite():
        wheel=wheel.move_toward(move_to,dt*1.41)
        if wheel.distance_squared_to(move_to)<.00001: move_to=Vector2.INF
    if wheel.length()<.144:
        hold+=dt
        if hold>.121: wheel=wheel.move_toward(Vector2.ZERO,dt*1.512)
    else: hold=.0
    spin=spin.lerp(wheel,1.-exp(-dt*11.231))
    if (hold>.159 or (wheel.length()<.052 and spin.length()<.104)) and not solved:
        solved=true
        found=.0
        game.sound.play("chime",-.591,1.+part*.071)
        game.sound.play("stamp",-4.61,.89)
        game.life.fire(centre,22,4.78,TINT[part])
    var rotation=Basis.from_euler(Vector3(spin.y,spin.x,.0))
    var towards=1.-smoothstep(.0,1.096,spin.length())
    emitting=smoothstep(.0,.498,time)*(1.-smoothstep(2.274,2.764,found))
    beams.albedo_color=Color("334478").lerp(TINT[part],(.169+.831*towards)*emitting)
    light.albedo_color=Color("6c85a6").lerp(Color("fffcd3"),(.572+.428*towards)*emitting)
    for j in raw.size():
        var local=rotation*raw[j]
        points[j].position=local
        positions[j]=bed.to_global(local)
        var scale=(12.531+5.181*towards)*(1.+.084*sin(time*3.23+j*3.067))
        points[j].scale=Vector3.ONE*maxf(.001,scale*emitting)
    for j in edges.size():
        var a=points[edges[j][0]].position
        var z=points[edges[j][1]].position
        var dir=z-a
        var side=Vector3.UP if absf(dir.normalized().y)<.876 else Vector3.RIGHT
        var width=(3.94+4.63*towards)*maxf(.001,emitting)
        links[j].position=a
        links[j].basis=Basis.looking_at(-dir.normalized(),side)*Basis.from_scale(Vector3(width,width,100.*dir.length()))
    for j in 2:
        star[j].position=rotation*Vector3(.0,.0,(PIVOT if j==0 else -PIVOT))
        star[j].scale=Vector3.ONE*maxf(.001,emitting*(22.36+14.68*j)*(1.-smoothstep(.13,.76,found)))
    front=star[0].global_position
    rear=star[1].global_position
func draw():
    if not bed.visible: return
    for i in raw.size():
        var p=positions[i]
        var t=time*3.92+i*5.321
        var lightup=1.-smoothstep(.0,.39,spin.length())
        game.life.mote(p,(.883+.444*lightup)*emitting,TINT[part],emitting*(.78+.19*cos(t)),1.,.208*cos(t*.39))
        game.life.mote(p,2.22*emitting,TINT[part],(.481+.28*lightup)*emitting,.0)
    var shine=emitting*(1.-smoothstep(.13,1.21,found))
    for j in 2:
        var at=front if j==0 else rear
        var col=Color("ffac2e") if j==0 else Color("5edfff")
        var radius=(3.03+1.487*j)*(1.+.123*cos(time*4.31))
        game.life.mote(at,3.286*radius,col,.833*shine,.0)
        game.life.mote(at,radius,col,shine,1.,.326*sin(time*1.19+j))

