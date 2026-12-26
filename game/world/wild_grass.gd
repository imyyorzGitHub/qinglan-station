extends RefCounted
## A blade has a fixed root. At any display rate ask where the boots
## passed it, including their height over the plant on the way down.
## This clock stops with the town during a photograph.
const BOOTS=[.0,.103,.241,.413,.655]
const COMPANY=[.0,.138,.322,.576]
const PAWS=[.0,.157,.427]
const SLEEP=Vector4(.0,-90.,.0,.0)
var now=.0
var path=PackedVector4Array()
var tracks=[]
var meadow
var petals=preload("res://actors/swept_petals.gd").new()

class Crossing:
    var first:int
    var ages:Array
    var weight:float
    var soles:Array[Vector3]=[]
    var when:Array[float]=[]
    var previous=Vector3.INF
    var touched=-4.
    func _init(offset:int,times:Array,force:float):
        first=offset
        ages=times
        weight=force
    func clear():
        soles.clear()
        when.clear()
        previous=Vector3.INF
        touched=-4.
    func record(to:PackedVector4Array,point:Vector3,clock:float,dt:float,reduced:bool):
        if not point.is_finite():
            if not soles.is_empty():
                for j in ages.size():to[first+j]=SLEEP
                clear()
            return
        if reduced or dt>.193 or (not soles.is_empty() and point.distance_squared_to(soles.back())>pow(.325+dt*9.75,2)):clear()
        previous=soles.back() if not soles.is_empty() else point
        # Two identical endpoints describe a wait of any duration.
        var end=when.size()-1
        if end>=0 and (when[end]==clock or (end>0 and soles[end]==point and soles[end-1]==point)):
            soles[end]=point
            when[end]=clock
        else:
            soles.append(point)
            when.append(clock)
        var earliest=clock-ages.back()
        while when.size()>2 and when[1]<=earliest:
            when.pop_front()
            soles.pop_front()
        var i=when.size()-1
        for j in ages.size():
            var at=clock-ages[j]
            while i>0 and when[i]>at:i-=1
            var here=soles[i]
            if i+1<when.size() and at>when[i]:
                here=here.lerp(soles[i+1],(at-when[i])/(when[i+1]-when[i]))
            var strength=weight*(1.-smoothstep(.01,ages.back(),ages[j]))
            to[first+j]=Vector4(here.x,here.y,here.z,strength*(.611 if reduced else 1.))

func setup(field):
    meadow=field
    path.resize(12)
    petals.setup(field.parent)
    tracks=[Crossing.new(0,BOOTS,1.),Crossing.new(5,COMPANY,.941),Crossing.new(9,PAWS,.681)]
    reset()

func reset():
    now=.0
    petals.reset()
    path.fill(SLEEP)
    for row in tracks:row.clear()
    if meadow and meadow.mat:meadow.mat.set_shader_parameter("footpath",path)

func on_ground(g):
    var child=g.hero.body
    var partner=g.crowd.where("lan") if g.mode=="stroll" or g.rain.together() else g.sands.kid
    var kitten=g.pets.cat
    return [
        child.global_position if child.is_visible_in_tree() else Vector3.INF,
        partner.global_position if partner and partner.is_visible_in_tree() else Vector3.INF,
        kitten.global_position if g.pets.soles.active and kitten.is_visible_in_tree() else Vector3.INF
    ]

func tick(g,dt):
    if not meadow or not meadow.mat:return
    now+=dt
    var people=on_ground(g)
    for i in 3:tracks[i].record(path,people[i],now,dt,g.prefs.reduced)
    meadow.mat.set_shader_parameter("footpath",path)
    meadow.mat.set_shader_parameter("passing_time",g.land.cloud_time)
    petals.tick(g,self,people,dt)
    g.hero.body.flower_glance=petals.glance
