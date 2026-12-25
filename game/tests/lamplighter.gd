extends "res://tests/porcelain.gd"
const Walk=preload("res://actors/innkeeper.gd")
var light=Walk.new()
var lower=.0
var count=0
var below=[]
var fastest=.0
var crossings=0
var contact=0
var scenes={}
var current=0
var previous=Vector3.ZERO
var aisle=.0
var at_wall=[]

func inspect(source,target,slot):
    var s=room.service
    var lamp=s.lamps[slot]
    var base=lamp.position
    var moved=base.distance_to(previous)
    previous=base
    if moved/dt>fastest:
        fastest=moved/dt
        print("speed ",source," » ",target," ",snappedf(fastest,.01)," ",light.task," ",snappedf(light.age,.01)," ",base)
    var ledge=absf(base.x)>1.708 or base.z<-.637
    var angle=sqrt(maxf(.0,1.-lamp.basis.y.y*lamp.basis.y.y))
    var cart=base.x<-.022 and base.x>-1.53 and base.z>1.801 and base.z<2.458
    var gap=base.y-angle*.092-(.765 if ledge else .686 if cart else .0)
    if lower>gap:
        lower=gap
        below=[source,target,light.task,light.age,base,h.body.position]
    var p=light.loc(h.body.position)
    check(p.distance_to(light.clamp_point(p))<.001,"feet are clear of the table")
    count+=1
    if light.hand>=0:
        var where=h.body.transform.affine_inverse()*(lamp.transform*(Vector3.UP*.214))
        var overlap=.291-Vector2(where.x,where.z).length()
        if overlap>aisle:
            aisle=overlap
            at_wall=[source,target,light.task,light.age,where,base,h.body.position]

func close_up(when,goal,slot):
    if DisplayServer.get_name()=="headless" or when in scenes:return
    if "all" not in flags and when not in flags:return
    scenes[when]=true
    var v=h.body
    var lamp=room.service.lamps[slot]
    var seat=lamp.transform*(Vector3.UP*.203)
    var frame=v.transform.basis
    var at=seat*.53+(v.position+Vector3.UP*1.139)*.47
    var eye=at+frame*Vector3(-1.36,.18,.343)
    var fov=44.
    if when=="grip":
        at=lamp.transform*(Vector3.UP*.398)
        eye=at+frame*Vector3(-.374,.132,.256)
        fov=39.
    if when=="top":
        eye=Vector3(.0,5.736,4.711)
        at=Vector3(.0,.95,.183)
        fov=46.
    if when=="lift" or when=="cross":
        fov=52.
        eye=at+Vector3(1.48,1.41,2.24)
    if when.begins_with("pad"):
        at=lamp.transform*(Vector3.UP*.364)
        eye=at+Vector3(.127,.594,1.12)
        if goal==0 or goal==1:eye=at+Vector3(.373,.537,.956)
        fov=47.
    room.light(.15,v.position)
    await lens(when,eye,at,fov)

func trip(slot,source,target):
    var s=room.service
    light.fetch(slot,source,target)
    var laps=0
    var picked=false
    var put=false
    previous=s.lamps[slot].position
    var start=h.body.position
    while light.task!="" and laps*dt<9.:
        var event=light.animate(dt,s)
        inspect(source,target,slot)
        if event=="lift":
            check(light.hand==slot and not picked,"grab exactly once")
            picked=true
            contact+=1
            await close_up("grip",target,slot)
            await close_up("take",target,slot)
        if light.task=="reach" and light.age>light.delay+.583:await close_up("lift",target,slot)
        if light.task=="carry" and light.age>.396:
            await close_up("cross",target,slot)
            await close_up("top",target,slot)
        if event=="set":
            check(light.hand==-1 and picked and not put,"set exactly once")
            put=true
            await close_up("pad"+str(target),target,slot)
        laps+=1
    check(laps*dt<=9. and put,"reached destination "+str([source,target,start,h.body.position]))
    check(s.lamps[slot].position.distance_to(Walk.coord(target,slot))<.00037,"lamp on the pad")
    crossings+=1

func run():
    await prepare()
    var v=h.body
    v.reparent(room.root,false)
    v.position=Plan.xyz(Walk.LOBBY,.009)
    v.rotation=Vector3.ZERO
    v.terrain=room
    v.carry_object()
    v.gesture=""
    v.hold=.0
    v.wind=.145
    v.show()
    light.setup(g)
    room.service.arrange([])
    for i in 8:light.animate(dt,room.service)
    var before=-1
    if "pairs" in flags:
        for i in range(-1,9):
            if i!=before:
                await trip(0,before,i)
                before=i
            for j in range(-1,9):
                if i==j:continue
                await trip(0,i,j)
                await trip(0,j,i)
    else:
        for index in ([0,1,2] if "three" in flags else [0]):
            for i in [2,6,7,1,4,3,5,0,8,-1]:
                await trip(index,before,i)
                before=i
    for key in light.err:
        var record=light.err[key]
        if record[0]>.0009:print("Hand ",key," ",record)
    print("Lamp foot ",lower," ",below,". Dress ",aisle," ",at_wall)
    print("Passed ",crossings," carries ",count," frames, handle ",light.worst,", speed ",fastest,". ",checks," checks")
    if "observe" not in flags:
        check(light.worst<.008,"centred grip")
        check(lower>-.009,"above the table")
        check(aisle<.041,"away from the skirt")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(failures>0))
