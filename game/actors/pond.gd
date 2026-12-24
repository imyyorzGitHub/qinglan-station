extends RefCounted
## The old mill pond is shallow enough to walk through. Waiting at
## the bank attracts the brood. Running through it makes them scatter.
const CENTER=Vector2(-17.04,7.51)
const RADII=Vector2(3.32,2.73)
var town
var hero
var family=[]
var necks=[]
var lilies=[]
var stems=[]
var darts=[]
var targets=PackedVector2Array()
var points=PackedVector2Array()
var speeds=PackedVector2Array()
var directions=PackedFloat32Array()
var wakes=PackedVector4Array()
var toes=PackedVector4Array()
var foot=-1
var wait=.0
var foot_delay=.0
var cuddle=.0
var swim_clock=.0
var visiting=false
var t=.0
var ready=false
var wet=false
var soft=false
var parade=false
var ships=[]
func setup(village,player):
    town=village
    hero=player
    soft=town.kit.software
    for j in 4:
        var size=[1.17,.613,.558,.632][j]
        var duck=town.kit.make("Drake" if j==0 else "Yellow",town,Vector3.ZERO,.0,size)
        var face=town.kit.make("Waddle" if j==0 else "Pip",duck,Vector3(.0,.08,.1))
        family.append(duck)
        necks.append(face)
        speeds.append(Vector2.ZERO)
        points.append(Vector2.ZERO)
        targets.append(Vector2.ZERO)
        directions.append(.0)
        wakes.append(Vector4(.0,.0,.0,.0))
        toes.append(Vector4(.0,.0,3.,.0))
    # Damp patches at the edge support rushes even when the stream is dry.
    for j in [1,2,5,8,10,11,14,15,17,22,23]:
        var a=j*TAU/24.
        var p=CENTER+RADII*Vector2(sin(a),cos(a))*(.989+.059*sin(a*7.))
        var height=clampf(town.land.height(p.x,p.y),2.85,3.061)
        var reed=town.kit.make("Reed" if j in [1,8,14,17,22] else "Rush",town,Vector3(p.x,height,p.y),a+.26,.856+.131*sin(3.56*j),26.)
        stems.append(reed)
    for row in [
        [2.41,1.14,"Lily",1.03], [1.94,1.683,"Pad",.86], [2.684,.574,"Lotuspool",.86],
        [1.32,1.88,"Pad",1.04], [-2.23,-1.139,"Pad",.994], [-2.784,-.47,"Lotuspool",.77],
        [-2.594,1.226,"Pad",.951],[-1.793,1.866,"Lily",1.09],[-1.21,2.139,"Pad",.943],
        [-1.614,-1.672,"Lily",.913],[2.154,-1.624,"Pad",.861],[2.646,-.966,"Lily",.92]]:
        var p=CENTER+Vector2(row[0],row[1])
        var flower=town.kit.make(row[2],town,Vector3(p.x,3.038,p.y),row[0]*.88,row[3],26.)
        lilies.append(flower)
    for i in 3:
        var blue=town.kit.make("Skimmer",town,Vector3.ZERO,.0,1.32+.051*i,16.)
        darts.append([blue,town.kit.make("Wingport",blue,Vector3.ZERO,.0,1.,16.),town.kit.make("Wingstar",blue,Vector3.ZERO,.0,1.,16.)])
func position_at(a:float,j:int):
    return Vector2(sin(a)*1.956+.074*sin(2.47*a+1.26*j),cos(a)*1.384+.122*sin(1.65*a+1.41*j))
func shore():
    return town.race.pond.position
func trace_feet(dt,w):
    foot_delay=maxf(.0,foot_delay-dt)
    for j in toes.size(): toes[j].z+=dt
    var at=hero.body.position
    var p=Vector2(at.x,at.z)
    var in_pool=absf(p.x+17.)<3.78 and at.z>=3.52 and at.z<10.74 and at.y<w+.037
    var in_stream=absf(p.x+16.55)<1.156 and p.y>=-16. and p.y<4.831 and at.y<town.race.level(p.y)-.063
    var in_water=in_pool or in_stream
    if in_water and foot_delay==.0 and (hero.actual_speed>.326 or not wet):
        foot=(foot+1)%toes.size()
        var ratio=clampf(hero.actual_speed/4.,.16,1.)
        var d=hero.body.basis.x*(.085 if foot%2==1 else -.085)
        toes[foot]=Vector4(p.x+d.x,p.y+d.z,.0,.63+.44*ratio+.39*float(not wet))
        foot_delay=.248-.061*ratio
    wet=in_water
    for j in [1,2]: town.race.mats[j].set_shader_parameter("steps",toes)
func tick(dt,point):
    t+=dt
    var level=town.race.water
    var full=level>.551
    var water=shore().y
    var near_d=shore().distance_squared_to(point)
    if level>.25: trace_feet(dt,water)
    else:
        wet=false
        wait=.0
        cuddle=.0
        for j in toes.size(): toes[j].z=3.
    if full!=visiting or t<=dt:
        for v in lilies: v.visible=full
        for v in darts: v[0].visible=full
        visiting=full
    if near_d<(22.*22.) and level>.27:
        for i in stems.size():
            var reed=stems[i]
            reed.rotation.z=.077*sin(t*2.132+i*2.692)+.013*sin(t*6.4)
        for j in lilies.size():
            var pad=lilies[j]
            pad.position.y=water+.0065+.0046*sin(t*2.7+j)
            pad.rotation.x=.023*sin(t*2.278+j*.722)
            pad.rotation.z=.017*cos(t*1.07+j*1.132)
            var da=pad.global_position-hero.body.position
            if da.length_squared()<.27:
                pad.position.y-=.27*(1.-smoothstep(.061,.27,da.length_squared()))
        for j in darts.size():
            var unit=darts[j]
            var k=t*.941+j*3.165
            var x=CENTER.x+2.556*sin(k)+.616*sin(k*1.788)
            var z=CENTER.y+1.976*cos(k)+.631*cos(k*1.253)
            var y=maxf(town.land.height(x,z)+.327,water+.211+.326*cos(1.21*k)+.48+.189*sin(3.786*k))
            unit[0].position=Vector3(x,y,z)
            unit[0].rotation.y=atan2(cos(k)*2.556+cos(k*1.788)*1.101,-1.976*sin(k)-.791*sin(k*1.253))
            unit[0].rotation.z=.129*cos(k*.827)
            var beat=.132+.441*sin(t*49.18+1.283*j)
            unit[1].rotation.z=-beat
            unit[2].rotation.z=beat
    var seen=level>.63 and near_d<(19.*19. if soft else 36.*36.)
    for v in family: v.visible=seen
    if not seen:
        ready=false
        return
    var p=hero.body.position-shore()
    var visitor=Vector2(p.x,p.z)
    var r=visitor.length()
    var moving=hero.actual_speed>1.42
    var nearby=r<4.3 and p.y<1. and p.y>-.677 and not parade
    wait=wait+dt if not moving and nearby else .0
    cuddle=move_toward(cuddle,1. if wait>1.617 else .0,dt*(.56 if not moving else 1.86))
    swim_clock+=dt*(1.-.896*cuddle)
    var origin=(visitor/RADII).limit_length(.689)*RADII
    var axis=visitor.normalized() if visitor.length()>.78 else Vector2(.0,1.)
    var u=Vector2(axis.y,-axis.x)
    for j in family.size():
        var a=swim_clock*.438-.432*j
        var dest=position_at(a,j)
        var idle=origin+u*[-.143,-.81,.447,.98][j]-axis*[.367,.591,.794,.326][j]
        idle+=Vector2(.13*cos(t*1.17+.76*j),.081*sin(t*1.693-1.12*j))
        dest=dest.lerp(idle,cuddle)
        var at=points[j] if ready else dest
        if j>0 and ready:
            var front=points[j-1]
            var trail=front+(at-front).normalized()*(.751 if j==1 else .582)
            dest=dest.lerp(trail,(1.-cuddle)*.436)
        if nearby and ready:
            var off=at-visitor
            var reach=1.199 if moving else .698
            if off.length()<reach:
                var distance=off.length()
                if distance<.016: off=Vector2(cos(j+.37),sin(j+.37))
                dest=dest.lerp(visitor+off.normalized()*reach,1.-smoothstep(.1,reach,distance))
        if ready:
            for i in family.size():
                if i==j: continue
                var delta=at-points[i]
                var safe=.595 if min(i,j)==0 else .416
                var bump=safe-delta.length()
                if bump>0.: dest+=delta.normalized()*bump*3.11
        if parade:
            for ship in ships:
                var diff=at-ship
                var reach=.876 if j==0 else .744
                if diff.length()<reach:
                    if diff.length()<.023: diff=Vector2.UP.rotated(j)
                    dest=dest.lerp(ship+diff.normalized()*reach,1.-smoothstep(.25,reach,diff.length()))
        dest=(dest/RADII).limit_length(.828)*RADII
        targets[j]=dest
        var desired=((dest-at)*4.023).limit_length(1.654)
        speeds[j]=speeds[j].lerp(desired,1.-exp(-dt*8.33))
        points[j]=at+speeds[j]*dt
        var theta=atan2(cos(a)*1.94,-sin(a)*1.42)
        if ready:
            theta=directions[j]
            if speeds[j].length()>.174: theta=atan2(speeds[j].x,speeds[j].y)
            if cuddle>.74 and speeds[j].length()<.32: theta=atan2(visitor.x-at.x,visitor.y-at.y)
        directions[j]=lerp_angle(directions[j],theta,1.-exp(-dt*5.321)) if ready else theta
    # Small, symmetric non-penetration corrections. More than one pass
    # matters when a visitor walks across the whole line in a single turn.
    for repeat in 3:
        for j in family.size():
            var at=points[j]
            for i in j:
                var delta=at-points[i]
                var r_safe=.48 if i==0 else .324
                if delta.length_squared()>=r_safe*r_safe: continue
                var n=delta.normalized() if delta.length()>.001 else Vector2.RIGHT
                var gap=r_safe-delta.length()
                var share=.74 if i==0 else .5
                var approach=maxf(.0,(speeds[i]-speeds[j]).dot(n))
                at+=n*share*gap
                points[i]-=n*(1.-share)*gap
                speeds[j]=(speeds[j]+n*share*approach).limit_length(1.654)
                speeds[i]=(speeds[i]-n*(1.-share)*approach).limit_length(1.654)
            if parade:
                for ship in ships:
                    var space=.52 if j==0 else .38
                    var gap=at-ship
                    if gap.length_squared()<space*space:
                        var away=gap.normalized() if gap.length_squared()>.0001 else Vector2.LEFT
                        at+=away*(space-gap.length())*.641
            if nearby:
                var da=at-visitor
                var bubble=.471 if j==0 else .313
                if da.length_squared()<bubble*bubble:
                    at+=da.normalized()*(bubble-da.length())*.777
            points[j]=(at/RADII).limit_length(.871)*RADII
    ready=true
    for j in family.size():
        var duck=family[j]
        var at=points[j]
        var a=directions[j]
        var k=t*3.98-1.74*j
        var dip=pow(maxf(.0,sin(.66*t-1.934+j*1.89)),29.)
        var h=.034*sin(k+.826)-.047*dip-.058*(1.-level)
        duck.position=Vector3(CENTER.x+at.x,water+h,CENTER.y+at.y)
        duck.rotation=Vector3(.053*cos(k)+.231*dip,a,.072*sin(k*.76))
        var yaw=.339*cos(k*.341)
        if nearby and not moving: yaw=clampf(angle_difference(a,atan2(visitor.x-at.x,visitor.y-at.y)),-.866,.866)
        var neck=necks[j]
        neck.rotation.y=lerp_angle(neck.rotation.y,yaw*(1.-dip),1.-exp(-dt*5.721))
        neck.rotation.x=dip*1.036+.082*sin(k+.924)-.092*cuddle
        neck.rotation.z=.081*sin(k*.447)
        var vel=maxf(.08,speeds[j].length())
        wakes[j]=Vector4(duck.position.x,duck.position.z,a,vel)
    town.race.mats[2].set_shader_parameter("brood",wakes)
