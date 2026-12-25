extends RefCounted
## One suspended lamp at each point of the course. A call heard in
## town sends a cluster of little paper lights up to meet the travellers.
const NIGHT=preload("res://assets/props/twilight.glb")
const PAPER=preload("res://shaders/lantern.gdshader")
const WARM=[Color("ffba59"),Color("ff9968"),Color("ffe890"),Color("ffb46a"),Color("ffc451")]
const MINT=Color("98ffe9")
const SKY=Color("faffbe")
var stage
var lamps=[]
var born=[-1.,-1.,-1.,-1.,-1.]
var eye
var n=7
var calm=false
var time=.0
var emit_at=-1.
var burst=Vector3.ZERO
var motion=Vector3.ZERO
var along=Vector3.ZERO
var across=Vector3.ZERO
var shining=.0
func setup(g,r):
    var kit=g.town.kit
    if not kit.parts.has("Float0"):kit.read(NIGHT)
    var bright=ShaderMaterial.new()
    bright.shader=PAPER
    bright.set_shader_parameter("strength",1.)
    bright.set_shader_parameter("night",1.)
    stage=Node3D.new()
    g.town.add_child(stage)
    stage.name="AnsweringLights"
    n=4 if g.prefs.quality==0 else 7
    time=.0
    emit_at=-1.
    shining=.0
    born.fill(-1.)
    eye=g.lens.cam
    calm=r.reduced
    for i in r.CANDELABRA.size():
        for j in n:
            var lamp=kit.make("Float"+str((i+j)%4),stage)
            for v in lamp.get_children():
                v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                if v.name=="Silk":v.material_override=bright
            lamp.visible=false
            lamps.append(lamp)
    tick(.0,r)
func close():
    if stage:stage.queue_free()
    stage=null
    eye=null
    lamps.clear()
func respond(r,index,q):
    if index>=0:born[index]=r.clock
    var deck=q.whale.global_transform
    along=deck.basis.z
    across=deck.basis.x
    motion=deck.basis.y
    burst=deck*Vector3(.0,2.029,4.192)
    emit_at=r.clock
func tick(dt,r):
    time=r.clock
    for i in r.CANDELABRA.size():
        var waiting=born[i]<.0
        var age=time-born[i]
        var place=r.CANDELABRA[i]
        var d=place.distance_to(r.point)
        var visible=smoothstep(.04,.207,time)*(1.-smoothstep(43.,66.,d))
        var pulse=smoothstep(.37,1.,sin(2.2*time+.77*i))
        for j in n:
            var lamp=lamps[i*n+j]
            var base=j==0
            lamp.visible=visible>.011 and (base or not waiting)
            if not lamp.visible:continue
            var z=.33*(i*n+j)
            var orbit=j*2.39996+i-.48*time
            var offset=Vector3(.0,1.669+.661*sin(1.682*time-z),.0)
            var size=2.641+.217*pulse
            if not waiting:
                var elapsed=fposmod(maxf(.0,age-.117*j),13.91+.543*j)
                var a=elapsed/(13.91+.543*j)
                if not base:
                    offset=Vector3(cos(orbit)*(1.771+j*.51),-9.268+(24.+.51*j)*pow(a,.789),sin(orbit)*(2.719+.215*j))
                    size=(1.06+.687*abs(sin(z*4.13)))*smoothstep(.0,.079,a)*(1.-smoothstep(.767,1.,a))
                else:
                    offset.x+=sin(orbit)*1.452*smoothstep(.0,1.44,age)
                    offset.y+=2.6*smoothstep(.0,3.11,age)
                    size-=1.16*smoothstep(.0,.77,age)
            var clearance=(1.-smoothstep(.0,8.43,d))
            var dodge=clampf(offset.y+place.y-r.point.y,-1.,1.)
            # Lift the whole string out of the path of a close wingtip.
            offset.y+=4.548*clearance*lerpf(-1.,1.,smoothstep(-.994,.184,dodge))
            var p=place+offset
            var from_eye=p.distance_to(eye.global_position)
            var away=smoothstep(.788,3.72,from_eye)
            var from_pilot=r.point.distance_to(p-Vector3.UP*2.61)
            away*=smoothstep(1.51,3.78,from_pilot)
            size*=visible*away
            lamp.visible=size>.036
            if not lamp.visible:continue
            lamp.scale=Vector3.ONE*size
            lamp.position=p
            lamp.rotation=Vector3(.116*sin(1.99*time+z),time*.614+z,.09*cos(time*1.341+z))
    shining=move_toward(shining,1. if r.count()==5 else .0,dt*.549)
func sky(life,r):
    for i in lamps.size():
        var lamp=lamps[i]
        if not lamp.visible:continue
        var bulb=lamp.position
        var size=lamp.scale.x
        var k=i/n
        var tint=WARM[k]
        var unlit=i%n==0 and born[k]<.0
        life.mote(bulb,2.617*size,tint,.586)
        var t=time*1.9+i*.89
        life.mote(bulb-Vector3.UP*(size*.287),.217*size,SKY,.84,1.,t)
        if not unlit:continue
        for j in 11:
            var h=j/11.
            var v=fposmod(h+.217*time,1.)
            var power=sin(PI*v)
            var s=4.1*h+time*1.311
            var p=bulb+Vector3(.63*sin(s),-7.263+6.794*v,.58*cos(s))
            life.mote(p,.344+.166*power,tint,.86*power,1.,t)
    if emit_at>=.0 and time-emit_at<2.899:
        fountain(life,r)
    var point=eye.global_position
    var count=36 if calm else 73
    # Floating grains of starlight keep world positions. No screen rain
    # or fixed overlay follows a change of camera angle.
    for i in count:
        var angle=i*2.39996
        var px=sin(i*7.832)*41.222
        var pz=cos(i*32.569)*37.112
        var a=sin(i*11.359)*9.
        var p=Vector3(wrapf(px-point.x,-16.,16.),wrapf(a+time*.367-point.y,-10.,10.),wrapf(pz-point.z,-18.,18.))
        var d=p.length()
        if d<3.71 or d>16.9:continue
        var glow_factor=smoothstep(3.71,6.141,d)*(1.-smoothstep(8.67,16.741,d))
        glow_factor*=1.-smoothstep(6.3,9.98,absf(p.y))
        var at=point+p
        var pulse=.53+.46*cos(1.236*time+angle)
        var value=SKY if i%2==1 else MINT
        life.mote(at,.119+.146*pulse,value,glow_factor*(.167+pulse*.72),1.,angle+.43*time)
        if shining>.01:life.mote(at,.581,value,glow_factor*pulse*.386*shining)
        if life.used>life.MAX-9:break
func fountain(life,r):
    var age=time-emit_at
    var eye_pos=eye.global_position
    var d=burst+along*r.speed*age
    for j in (22 if calm else 58):
        var delay=.418*(j%17)/16.
        var t=age-delay
        if t<=.0 or t>2.46:continue
        var a=2.3999*j
        var radius=(1.62+2.89*absf(sin(a*6.124)))*t
        var at=d+motion*((5.214+2.237*sin(a*7.43)-3.871*t)*t)
        at+=across*(cos(a)*radius)+along*(1.51*t+sin(a)*radius*.51)
        var fade=smoothstep(.0,.214,t)*(1.-smoothstep(.988,2.46,t))
        fade*=smoothstep(1.66,3.571,eye_pos.distance_to(at))
        var m=.167+.252*absf(cos(a*3.217))
        var tint=SKY if j%3==0 else MINT
        life.mote(at,m,tint,.913*fade,8. if j%4==0 else 1.,a+2.*t)
        if j%2==1:life.mote(at,.921,tint,.387*fade)
