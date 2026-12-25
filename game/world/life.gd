extends RefCounted
## One draw for motes, footprints, foam, chimney puffs, guiding motes and
## steam. A second, thin mesh gives upward currents a readable silhouette.
const MAX=776
const BREATH=preload("res://shaders/breath.gdshader")
const LIFE=preload("res://shaders/life.gdshader")
const PAINT=[Color("FFF09E"),Color("FFDB73"),Color("FFFBF0"),Color("FFAB64"),Color("88EBDB")]
const WARM=Color(1.,.846,.473)
const FOAM=Color(.92,.997,.991)
const FLOUR=Color(1.,.974,.871)
const SAND=Color(.994,.824,.564)
const LOVE=Color(1.,.414,.306)
const white=Color(1.,.986,.831)
var town
var hero
var animals
var land
var book
var galley
var lens
var sky
var pool:MultiMesh
var used=0
var floaters=[]
var drafts=[]
var rng=RandomNumberGenerator.new()
var time=.0
var trail=PackedVector3Array()
var guiding=0.
var total=0.
var marks=PackedFloat32Array()
var active=false
var start=Vector3.INF
var casting=[]
var air=[]
var effects=[]
var garden=[]
var point=Vector3.ZERO
var last_step=.0
var carrier=.0
var dusk=.0
var twinkle=Vector3.INF
var sparkle_time=.0
var screen
var quality=2
var show_places=true
var landing=.0
var rings=[]
var shake_tree=-1
var branch_axis=Vector3.UP
var branch_start=Basis.IDENTITY
var shake=.0
var fly=[]
var puffs=[]
var yard
var fruits
func setup(village,player,ledger,camera,pets,kitchen):
    town=village
    hero=player
    animals=pets
    land=town.land
    lens=camera
    galley=kitchen
    book=ledger
    var billboard=MultiMeshInstance3D.new()
    billboard.name="Pollen"
    pool=MultiMesh.new()
    pool.transform_format=MultiMesh.TRANSFORM_3D
    pool.use_colors=true
    pool.use_custom_data=true
    pool.mesh=QuadMesh.new()
    pool.instance_count=MAX
    pool.visible_instance_count=0
    # World-space buffer. Each effect decides its own near/far threshold.
    pool.custom_aabb=AABB(Vector3(-60.,-8.,-60.),Vector3(120.,60.,120.))
    billboard.multimesh=pool
    var mat=ShaderMaterial.new()
    mat.shader=LIFE
    billboard.material_override=mat
    billboard.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    town.add_child(billboard)
    rng.seed=279888
    for j in 94:
        var p=Vector3(rng.randf_range(-10.,10.),rng.randf_range(-1.,6.),rng.randf_range(-10.,10.))
        floaters.append([p,rng.randf_range(.0,TAU),rng.randf_range(.0,2.),rng.randf_range(.024,.069)])
    for v in hero.UPDRAFTS: updraft(v)
    for j in range(3): puffs.append([])
func updraft(p):
    var col=Node3D.new()
    town.add_child(col)
    col.name="Thermal"
    col.position=land.at(p.x,p.z)
    var band=MeshInstance3D.new()
    var mesh=SurfaceTool.new()
    mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
    for j in 3:
        var width=.026-.006*j
        for i in range(76):
            for v in [[0,0],[0,1],[1,0],[0,1],[1,1],[1,0]]:
                var u=(i+v[0])/76.
                mesh.set_uv(Vector2(u,float(j)/3.))
                mesh.add_vertex(Vector3.UP*(v[1]*2.-1.)*width)
    band.mesh=mesh.commit()
    band.extra_cull_margin=6.14
    band.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=BREATH
    band.material_override=mat
    col.add_child(band)
    var flags=[]
    for j in 8: flags.append(town.kit.make("Breeze",col,Vector3.ZERO,0.,1.,28.))
    drafts.append([col,flags])
func mote(pos:Vector3,size:float,color:Color,alpha:float,type:float=.0,spin:float=.0):
    if used>=MAX or alpha<.012: return
    pool.set_instance_transform(used,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),pos))
    pool.set_instance_color(used,Color(color,minf(1.,alpha)))
    pool.set_instance_custom_data(used,Color(type,spin,0.,0.))
    used+=1
# Soft, terrain-aligned contact beneath moving props and shoes. Reuse
# the mote buffer, also on computers without real-time sun shadows.
func contact(p:Vector3,r:float,width:float,angle:float,strength:float):
    if used>=MAX or strength<.011 or p.distance_squared_to(point)>274.: return
    var height=land.floor_y(p.x,p.z)
    if absf(height-p.y)>.49: return
    var x=Vector3.RIGHT.rotated(Vector3.UP,angle)*r
    var z=Vector3.BACK.rotated(Vector3.UP,angle)*width
    x.y=clampf(land.floor_y(p.x+x.x*.46,p.z+x.z*.46)-land.floor_y(p.x-x.x*.46,p.z-x.z*.46),-.27,.27)
    z.y=clampf(land.floor_y(p.x+z.x*.46,p.z+z.z*.46)-land.floor_y(p.x-z.x*.46,p.z-z.z*.46),-.27,.27)
    var center=Vector3(p.x,height+.017,p.z)
    pool.set_instance_transform(used,Transform3D(Basis(x,-z,Vector3.UP),center))
    pool.set_instance_color(used,Color(.168,.116,.173,strength))
    pool.set_instance_custom_data(used,Color(7.,0.,0.,0.))
    used+=1
func beneath(who):
    if not who.visible or who.position.distance_squared_to(point)>224.: return
    var p=who.position
    var size=who.scale.x
    var d=maxf(.0,p.y-land.floor_y(p.x,p.z))
    if d>.47: return
    var pose=who.rotation.y
    contact(p+who.basis.z*(.04+.27*who.sit_blend),.933*size,.613*size,pose,.283*(1.-d*2.))
    if p.distance_squared_to(point)>52.: return
    for foot in ["FootL","FootR"]:
        var sole=who.to_global(who.bone(foot)*Vector3(.0,-.077,.048))
        var off=sole.y-land.floor_y(sole.x,sole.z)
        if off<.101: contact(sole,.273*size,.369*size,pose,.41*(1.-smoothstep(.0,.105,off)))
func route(points):
    trail.clear()
    total=.0
    marks.clear()
    guiding=7.4
    var startpos=hero.body.position
    for b in points:
        var amt=startpos.distance_to(b)
        var count=ceili(amt/.557)
        for j in count:
            var k=j/float(count)
            var p=startpos.lerp(b,k)
            trail.append(land.at(p.x,p.z,.128))
            marks.append(total+amt*k)
        startpos=b
        total+=amt
    trail.append(startpos+Vector3.UP*.088)
    marks.append(total)
func stop_trail():
    guiding=minf(guiding,.59)
func guide(dt):
    if guiding<=0.: return
    if not hero.moving_to or guiding>.9: guiding=maxf(.0,guiding-dt)
    if not show_places: return
    var wet=clampf(guiding,0.,1.)
    var phase=(7.4-guiding)*27.
    var skip=hero.body.position.distance_to(trail[-1])
    for j in trail.size():
        var p=trail[j]
        if p.distance_squared_to(point)>422.: continue
        var d=marks[j]
        var lot=(total-d)-skip
        if lot>2.31: continue
        var q=fposmod((d-time*4.91)*.281,1.)
        var charge=.51+.48*smoothstep(.31,.92,q)
        var k=wet*charge*(1.-smoothstep(phase,phase+.89,d))
        var at=p+Vector3.UP*(.054+.076*sin(q*TAU))
        if at.distance_squared_to(hero.body.position)<.44: continue
        mote(at,.141+k*.076,white,k,1.,.22)
        mote(at,.441,WARM,.54*k)
    var to=trail[-1]+Vector3.UP*.224
    for j in 2:
        var r=fposmod(time*1.04+j*.5,1.)
        mote(to,.38+r*.84,white,(1.-r)*wet,5.,r)
func fire(pos:Vector3,n=14,size=.86,tint=null):
    for j in n:
        var h=rng.randf_range(0.,TAU)
        var speed=rng.randf_range(.41,1.56)*size
        var dir=Vector3(sin(h),rng.randf_range(.88,2.2),cos(h))*speed
        var c=PAINT[rng.randi()%PAINT.size()] if tint==null else tint
        var type=1. if j%3 else 3.
        effects.append([pos,dir,c,.0,rng.randf_range(.38,.81),rng.randf_range(.056,.221)*size,type,2.83])
func impact(pos,n=5,running=false,c=FLOUR):
    for j in n:
        var t=rng.randf_range(-PI,PI)
        var dir=Vector3(sin(t),rng.randf_range(.34,.84),cos(t))*rng.randf_range(.12,.62)
        var size=rng.randf_range(.083,.253)*(.69 if running else 1.)
        effects.append([pos,dir,c,.0,rng.randf_range(.29,.622),size,.0,.03])
func item(key,from,to,duration,delay=.0,rise=.64,unit=1.,landing=[]):
    var thing=town.kit.make(key,town,from,0.,unit)
    thing.visible=false
    for obj in landing: obj.hide()
    fly.append([thing,from,to,duration,-delay,rise,unit,landing])
func harvest(j):
    if shake_tree>=0: town.green.trees[shake_tree].basis=branch_start
    shake=.0
    shake_tree=j
    var tree=town.green.trees[j]
    branch_start=tree.basis
    branch_axis=Vector3.UP.cross(tree.position-hero.body.position).normalized()
    if branch_axis.length_squared()<.5: branch_axis=Vector3.FORWARD
    for k in 18:
        var pos=tree.position+Vector3(rng.randf_range(-1.,1.),rng.randf_range(2.01,2.83),rng.randf_range(-1.,1.))
        var vel=Vector3(rng.randf_range(-1.,1.),rng.randf_range(-.36,.71),rng.randf_range(-1.,1.))
        effects.append([pos,vel,Color(.77,.81,.24) if k%3 else WARM,.0,rng.randf_range(1.03,1.73),.149,2.,1.54])
func spin_items(dt):
    if shake_tree>=0:
        shake+=dt
        var tree=town.green.trees[shake_tree]
        var sway=.038*(1.-smoothstep(.163,1.19,shake))*sin(shake*26.)
        tree.basis=Basis(branch_axis,sway)*branch_start
        if shake>1.19: shake_tree=-1
    for e in fly.duplicate():
        e[4]+=dt
        var t=clampf(e[4]/e[3],.0,1.)
        var p=e[0]
        if not e[7].is_empty() and not is_instance_valid(e[7][0]):
            # The player has already stepped up to the worktop.
            fly.erase(e)
            p.free()
            continue
        if t<.01: continue
        p.visible=true
        var pos=e[1].lerp(e[2],smoothstep(0.,1.,t))+Vector3.UP*e[5]*sin(t*PI)
        p.position=pos
        p.rotation.y=t*TAU*1.23
        p.rotation.z=.36*cos(t*9.2)
        p.scale=Vector3.ONE*e[6]*maxf(.01,smoothstep(.0,.16,t)*(1.-smoothstep(.7,1.,t)))
        mote(pos,e[6]*.39,white,.5*sin(PI*t),.0)
        if t>=.856:
            for obj in e[7]: obj.show()
            e[7]=[]
        if t>=1.:
            fire(e[2],7,.56)
            fly.erase(e)
            p.free()
func wind():
    for a in drafts:
        var dist=a[0].position.distance_squared_to(point)
        a[0].visible=dist<1600.
        if dist>760.: continue
        for j in a[1].size():
            var obj=a[1][j]
            var t=time*.227+j*.167
            var z=fposmod(j*.133+time*.192,1.)
            var r=.32+.72*absf(sin(t*1.31))
            var angle=t*11.26
            obj.position=Vector3(sin(angle)*r,.13+z*4.76,cos(angle)*r)
            obj.rotation=Vector3(-.27*sin(t*7.),angle+PI*.5,.27+t*4.6)
            obj.scale=Vector3.ONE*(.037+sin(PI*z))
        for k in 13:
            var t=fposmod(k*.071+time*.28,1.)
            var angle=t*14.36+k*.137
            var p=a[0].position+Vector3(sin(angle),t*3.64,cos(angle))
            mote(p,.131,white,sin(t*PI),4.)
func steam(origin,age,count,size=.61,tint=FLOUR):
    for i in count:
        var p=fposmod(age+i/float(count),1.)
        var r=sin(PI*p)
        var st=origin+Vector3(p*p*.371+.03*sin(i*3.1+age*4.),p*.91,.009*cos(i*11.373)+.07*sin(p*8.89))*size
        mote(st,(.15+.66*p)*size,tint,r*.264)
func living():
    town.race.channel.droplets(self)
    var morning=.14+land.time_color.y*.75
    for j in town.smoke_stacks.size():
        var x=town.smoke_stacks[j]
        if j==1 and town.race.drive<.11: continue
        steam(x,time*.174+j*.43,8,2.43)
    if galley.working:
        steam(town.oven.position+Vector3(.0,2.28,-.24),time*.65,9,.97)
    if hero.body.desired_load and (not book.delivered or book.phase==book.BAKED):
        steam(hero.body.item_spot.global_position+Vector3.UP*.09,time*1.2,5,.41)
    if book.phase==book.OPEN:
        for g in galley.bread_slots:
            if g.visible: steam(g.global_position+Vector3.UP*.09,time*.86+g.position.x,5,.27)
    if morning>.2:
        for top in town.tops:
            if top.distance_squared_to(point)>1369.: continue
            mote(top,2.1,Color(1.,.67,.21),morning*.66)
            mote(top,.84,WARM,morning*.53)
    if town.race.drive>.22:
        var centre=town.wheel.global_position
        if centre.distance_squared_to(point)<391.:
            mill_spray(centre)
    if town.ferry.visible:
        arrival()
func mill_spray(centre):
    var strength=town.race.drive
    var beat=town.race.beat
    # A brief arc as each vane lifts, followed by droplets leaking
    # from its rim. The plume inherits the velocity of the timber.
    for i in 36:
        var near_hit=i%4==0
        var speed=1.01+.49*sin(i*18.679)
        var phase=fposmod(beat-.053*i+.377*float(near_hit),1.)
        var t=phase*.455304
        var side=.59*sin(i*3.931)
        var dz=-.906 if near_hit else .507
        var vy=1.83*speed if not near_hit else 1.367*speed
        var vz=.782+sin(i*1.132)*.55 if not near_hit else -.339+cos(i)*.916
        var rise=t*(vy-4.91*t)
        if rise<-.018:continue
        var pos=centre+Vector3(side*(1.+t*.451),-1.878-.11*dz+rise,dz+t*vz)
        var size=.071+sin(i*6.89)*.046
        var colour=FOAM.lerp(Color(.477,.892,.868),.5+.5*sin(i))
        var a=.97*smoothstep(-.017,.049,rise)*(1.-smoothstep(.73,1.,phase))
        mote(pos,size,colour,a*strength,3.)
    if quality==0:return
    for j in 3:
        var theta=.256+(beat+j)*TAU*.05
        var arc=Vector3(.0,-2.*cos(theta),2.*sin(theta))
        for i in 6:
            var t=fposmod(.161*i+beat*.91,1.)*.28
            var droplet=centre+arc+Vector3(.534*cos(3.69*i+.342),-4.908*t*t,.26*t)
            var fade=.83*(1.-smoothstep(.13,.28,t))*(1.-smoothstep(.317,1.167,theta))
            mote(droplet,.037+.016*sin(i*8.74),FOAM,strength*fade,3.)
func arrival():
    var boat=town.ferry
    var speed=1.-smoothstep(.41,.989,town.docking)
    var funnel=boat.to_global(Vector3(-1.81,3.98,.0))
    var wind=boat.basis.x
    var steam_strength=lerpf(.17*(1.-land.time_color.z),1.,speed)
    for i in 13:
        if steam_strength<.01: break
        var a=fposmod(time*.51+i/13.,1.)
        var soot=funnel-wind*((.76+speed*7.)*a)
        soot.y+=.16+1.941*sqrt(a)
        soot.z+=sin(a*8.11-time*3.19)*.264*a
        var fade=smoothstep(.0,.063,a)*(1.-smoothstep(.17,1.,a))
        mote(soot,.61+1.49*sqrt(a),Color(.98,.889,.79),fade*.463*steam_strength,.0)
    for k in [-1,1]:
        var light=boat.to_global(Vector3(.98,2.841,.83*k))
        mote(light,.96,WARM,.44)
        mote(light,.48,white,.61)
        if speed<.001: continue
        for i in 26:
            var a=fposmod(time*(1.86+.22*sin(i))+i*.38,1.)
            var x=3.12-(1.84+a*2.06)*a+sin(i*12.1)*.253
            var z=k*(.781+.948*a+.214*sin(i*12.7))
            var off=boat.to_global(Vector3(x,.0,z))
            off.y=.067+speed*(.16+.173*sin(i*4.1))*sin(a*PI)
            mote(off,.093+.264*absf(sin(i*1.88)),FOAM,.83*sin(a*PI)*speed,4.)
func pollen():
    var light=land.time_color.y+land.time_color.z
    var count=89 if quality>0 else 28
    for j in count:
        var f=floaters[j]
        var dist=14.6
        var offset=f[0]
        var y=fposmod(f[1]*5.71-time*(.2+.13*sin(j))+.6*sin(time*.71+j),5.19)
        var x=point.x+fposmod(offset.x+time*.55+.63*cos(f[2]*7.62+time)-point.x+dist*.5,dist)-dist*.5
        var z=point.z+fposmod(offset.z+.46*sin(f[1]*6.64+time*1.41)-point.z+dist*.5,dist)-dist*.5
        var p=land.at(x,z,y)
        var fade=(1.-smoothstep(4.69,7.1,point.distance_to(p)))*smoothstep(.0,.76,y)*(1.-smoothstep(4.71,5.19,y))
        var a=fade*(.66+.33*sin(time*3.71+f[1]))
        if j%5==0 and p.y>1.2 and light<.64:
            mote(p,f[3]*1.37,Color(1.,.833,.677),a*.82,2.,time*2.66+j*.321)
        elif light>.41:
            mote(p,f[3]*1.76,WARM,a*.92,4.)
            mote(p,f[3]*4.6,WARM,a*.42)
        else: mote(p,f[3],white,a*.69,4.)
func tick(dt,where):
    point=where
    used=0
    time+=dt
    last_step-=dt
    if hero.stepped!=0 and hero.actual_speed>1.41 and last_step<0. and hero.grounded:
        var pos=hero.body.to_global(Vector3(-hero.stepped*.12,.04,-.064))
        if land.deck_height(pos.x,pos.z)<0.:
            impact(pos,3,true,SAND)
        last_step=.13
    if hero.dipped and hero.landing_speed>2.22: impact(hero.body.position+Vector3.UP*.061,10,false,SAND)
    spin_items(dt)
    for i in range(effects.size()-1,-1,-1):
        var e=effects[i]
        e[3]+=dt
        var t=e[3]
        var age=t/e[4]
        if age>=1.:
            effects.remove_at(i)
            continue
        var p=e[0]+t*e[1]-Vector3.UP*(e[7]*t*t)
        var shape=(.53+age*1.21) if e[6]<.5 else sin(PI*pow(age,.71))
        mote(p,e[5]*shape,e[2],(1.-age)*(.38 if e[6]<.5 else 1.29),e[6],e[5]*12.+t*2.87)
    beneath(hero.body)
    var cat=animals.cat
    if cat.visible:
        var feet=animals.soles
        var hop=maxf(.0,animals.back.position.y-.215)
        contact(cat.position,.596,.826,cat.rotation.y,.436*(1.-.733*smoothstep(.074,.339,hop)))
        if feet.active and cat.position.distance_squared_to(point)<21.:
            for f in feet.limbs:
                if f.lift<.069:contact(f.floor_at,.134,.181,cat.rotation.y,.558*(1.-smoothstep(.0,.069,f.lift)))
    guide(dt)
    wind()
    living()
    if show_places: pollen()
    if yard and yard.get_ref(): yard.get_ref().lights(self)
    if fruits and fruits.get_ref(): fruits.get_ref().lights(self)
    pool.visible_instance_count=used
