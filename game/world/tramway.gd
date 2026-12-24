extends RefCounted
## The geometry, boarding marks, lanterns and rolling stock share distances
## on the survey from art/track.py. x runs along the car, z faces inland.
const MODEL=preload("res://assets/town/coast.glb")
const STOPS=["杏林口","风车坡","白灯塔"]
const FARES=["platform0","platform1","platform2"]
const STEP=.517
const BIN=4.
const EMPTY=[]
var marks=PackedFloat32Array()
var stations=PackedFloat32Array()
var points=PackedVector3Array()
var length=.0
var ranges={}
var platforms=[]
var labels=[]
var signals=[]
var anchor=[]
var desk=[]
var office
var screen=Vector3.INF
var lanterns=[]
var marker=Vector3.INF
func setup(town):
    var data=FileAccess.get_file_as_bytes("res://assets/town/mountain.field").to_float32_array()
    stations=data.slice(0,3)
    for k in range(3,data.size(),4):
        marks.append(data[k])
        points.append(Vector3(data[k+1],data[k+2],data[k+3]))
    length=marks[-1]
    for k in range(0,points.size()-1,3):
        var j=mini(points.size()-1,k+3)
        var a=points[k]
        var d=points[j]-a
        var center=a+d*.5
        var edge=5.6
        var q=Vector2(a.x,a.z)
        var v=Vector2(d.x,d.z)
        var entry=[q,v,1./v.length_squared(),a.y,d.y,marks[k],marks[j]-marks[k]]
        for x in range(floori((center.x-edge)/BIN),floori((center.x+edge)/BIN)+1):
            for z in range(floori((center.z-edge)/BIN),floori((center.z+edge)/BIN)+1):
                var cell=Vector2i(x,z)
                if not ranges.has(cell): ranges[cell]=[]
                ranges[cell].append(entry)
    if town.graphics:
        town.kit.read(MODEL)
        for j in 12: town.kit.make("Coast"+str(j),town)
        for i in 2:
            var d=length-.48 if i else .48
            town.kit.make("Buffer",town,at(d),angle(d)+PI*i)
    for i in 3:
        var s=stations[i]
        var a=angle(s)
        var root=at(s)
        var signpos=local(i,2.876,1.894)-Vector3.UP*.012
        var start=local(i,.271,2.671)
        var side=local(i,-2.39,2.894)
        var shelter=local(i,-2.53,3.27)
        platforms.append(root)
        labels.append(signpos)
        anchor.append(start)
        town.landmarks[FARES[i]]=start
        # Rail-side signs have a little clear space under the two posts.
        town.block(signpos.x,signpos.z,.813,.256,2.71,a)
        for end in [-1.,1.]:
            var edge=local(i,4.083*end,2.263)
            town.block(edge.x,edge.z,.081,1.181,.84,a)
        if i==1:
            var house=local(i,-3.341,4.929)
            office=house
            var pad=town.block(house.x,house.z,2.071,1.34,3.8,a)
            town.gable(pad,house.y,3.91,2.51,1.14)
            if town.graphics:
                var station=town.kit.make("Ticketoffice",town,house-Vector3.UP*.04,a)
                town.sign_text(station,"晴 岚 小 站",Vector3(.34,2.186,1.468),.326)
                town.sign_text(station,"风 车 坡",Vector3(.0,2.112,-1.427),.305,PI)
        else:
            town.block(shelter.x,shelter.z,1.16,.561,2.44,a)
            if town.graphics: town.kit.make("Waitingroom",town,shelter-Vector3.UP*.041,a)
        if not town.graphics: continue
        town.kit.make("Platform",town,root,a)
        var signage=town.kit.make("Stop",town,signpos,a)
        for side_dir in [-1.,1.]:
            town.sign_text(signage,STOPS[i],Vector3(.0,1.986,.126*side_dir),.347,PI if side_dir<0 else .0)
        desk.append(signage)
func at(s:float)->Vector3:
    var j=clampi(marks.bsearch(s),1,points.size()-1)
    var t=(s-marks[j-1])/(marks[j]-marks[j-1])
    return points[j-1].lerp(points[j],t)
func angle(s:float)->float:
    var v=at(s+.12)-at(s-.12)
    return atan2(-v.z,v.x)
func local(i:int,x:float,z:float,elevation:float=.0)->Vector3:
    var s=stations[i]
    return at(s)+Vector3(x,STEP+elevation,z).rotated(Vector3.UP,angle(s))
func nearby(x:float,z:float,r:float)->bool:
    var cell=Vector2i(floori(x/BIN),floori(z/BIN))
    if not ranges.has(cell): return false
    var p=Vector2(x,z)
    for rec in ranges[cell]:
        var u=p-rec[0]
        var t=clampf(u.dot(rec[1])*rec[2],.0,1.)
        if (u-t*rec[1]).length_squared()<r*r: return true
    return false
func deck(x:float,z:float)->Vector2:
    var cell=Vector2i(floori(x/BIN),floori(z/BIN))
    if not ranges.has(cell): return Vector2(-100.,-1.)
    var p=Vector2(x,z)
    var near=1.04*1.04
    var result=Vector2(-100.,-1.)
    for rec in ranges[cell]:
        var u=p-rec[0]
        var t=clampf(u.dot(rec[1])*rec[2],.0,1.)
        var d=(u-rec[1]*t).length_squared()
        if d<near:
            result=Vector2(rec[3]+rec[4]*t-.035,rec[5]+rec[6]*t)
            near=d
    return result
func station_zone(x:float,z:float,r:float)->bool:
    for i in anchor.size():
        var v=Vector3(x-anchor[i].x,.0,z-anchor[i].z).rotated(Vector3.UP,-angle(stations[i]))
        if absf(v.x)<4.593+r and absf(v.z)<1.862+r: return true
    return false
func nearest(s:float):
    return 1 if s>(stations[0]+stations[1])*.5 and s<=(stations[2]+stations[1])*.5 else (0 if s<stations[1] else 2)
