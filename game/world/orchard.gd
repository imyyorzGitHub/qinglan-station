extends RefCounted
const Garden=preload("res://assets/nature/orchard.glb")
var town
var land
var kit
var rng=RandomNumberGenerator.new()
var trees=[]
var fruit=[]
var buds=[]
var stages=[]
var ripeness=-1.
var tones=[]
var trunks=[]
var plots=[]
var field=[]
var bushes=[]
var coast=[]
var root:Node3D
var graphics=true
const ORCHARD=[[-13.41,-.14],[-20.41,-.16],[-21.38,5.88]]
const CLOSE_TREES=[
    ["Lime",-10.92,-2.73,1.14],
    ["Oak",1.37,-4.2,1.19],
    ["Italian",1.51,-7.6,.93],
    ["Fir",-11.85,-9.85,1.02],
    ["Lime",8.43,2.1,.96],
    ["Lime",-7.76,6.21,.76],
    ["Golden",9.96,-8.08,1.12],
    ["Fir",10.42,-9.97,.67],
    ["Lime",1.,12.19,.79],
    ["Oak",-10.02,17.61,.86],
    ["Italian",-12.77,15.84,.87],
    ["Oak",13.76,14.,.96],
    ["Golden",15.48,22.,.71],
    ["Lime",6.44,23.42,.54],
    ["Italian",-4.01,-11.11,1.1],
    ["Lime",10.46,-15.73,.87],
    ["Italian",11.19,-19.46,.88],
    ["Fir",12.49,-18.97,.68],
    ["Lime",22.54,-5.73,.94],
    ["Oak",19.85,-15.61,1.11],
    ["Italian",19.39,-12.99,.98],
    ["Golden",7.66,14.04,.88],
    ["Lime",-3.19,14.32,.9],
    ["Fir",-2.79,16.14,.68],
    ["Lime",-14.19,11.24,.84],
    ["Oak",-8.1,-14.1,1.07],
    ["Fir",-9.91,-15.5,.93],
    ["Golden",-12.43,8.02,.91],
    ["Golden",-22.69,-4.4,.78],
    ["Oak",-27.25,2.76,.94],
    ["Italian",21.64,11.83,.71],
    ["Fir",22.18,10.46,.97],
    ["Lime",28.87,18.17,.75],
    ["Oak",-25.77,-14.14,1.1],
    ["Fir",-12.19,-19.47,.99],
    ["Lime",12.6,5.18,.76],
]
func setup(village):
    town=village
    land=town.land
    kit=town.kit
    graphics=town.graphics
    if graphics:
        kit.read(Garden)
        root=Node3D.new()
        root.name="Greenery"
        town.add_child(root)
    rng.seed=648318
    offshore()
    for j in ORCHARD.size():
        var p=ORCHARD[j]
        var t=tree("Apricot",p[0],p[1],1.,j*1.57)
        trees.append(t)
        if graphics:
            kit.make("Fruit",t,Vector3.ZERO,0.,1.,23.)
            kit.make("Limb"+str(j),t,Vector3.ZERO,0.,1.,26.)
            var pair=kit.make("Ripe"+str(j),t,Vector3.ZERO,0.,1.,35.)
            fruit.append(pair)
            for k in 2:
                var stone=pair.get_node("Skin"+str(k))
                var at=stone.get_aabb().get_center()
                stone.lod_bias=1.62
                stone.material_override=kit.paint("Blush")
                buds.append(at)
                stages.append(stone)
            for part in t.get_children():
                if part.name not in ["Canopy","Crown"]: continue
                var mat=part.material_override.duplicate()
                part.material_override=mat
                tones.append(mat)
        town.landmarks["apricot"+str(j)]=land.at(p[0],p[1]+1.23)
    for p in CLOSE_TREES: tree(p[0],p[1],p[2],p[3],rng.randf_range(-PI,PI))
    for _j in 192:
        var x=rng.randf_range(-38.,38.)
        var z=rng.randf_range(-36.,18.)
        if (z>-20.5 and absf(x)<27.5) or land.floor_y(x,z)<1.2: continue
        if not land.good_grass(x,z) or not clear(x,z,1.71): continue
        var s=rng.randf_range(.76,1.41)
        var k=["Italian","Fir","Lime","Oak","Fir","Lime","Golden"][rng.randi()%7]
        tree(k,x,z,s,rng.randf_range(0.,TAU))
    shrubs()
    stones()
    if graphics: kit.pool_grove(root)
func clear(x,z,margin=0.):
    for item in town.obstacles:
        if absf(item[0]-x)<item[2]+margin and absf(item[1]-z)<item[3]+margin: return false
    return true
func tree(kind,x,z,s,angle):
    if town.line.nearby(x,z,1.95+2.85*s) or town.line.station_zone(x,z,.58+s): return
    trunks.append([x,z,s])
    town.post(x,z,(.25 if kind=="Apricot" else (.23 if kind in ["Fir","Italian"] else .39))*s,2.94*s)
    if graphics:
        return kit.make(kind,root,land.at(x,z,-.04),angle,s)
    return null
func offshore():
    if not graphics: return
    for j in 11:
        var a=TAU*j/11.-.06
        var r=155.+29.*sin(7.76*j)
        var p=Vector3(sin(a)*r,-5.,cos(a)*r)
        if j==0: continue
        var s=.756+.222*cos(a*8.37)
        var shadows=kit.make("Ridge",root,p*1.292+Vector3(.0,1.9,.0),a+PI+.21*cos(a*3.96),s)
        shadows.scale.x*=1.863
        shadows.scale.y*=.938+.269*sin(a*5.4)
        var range_node=kit.make("Ridge",root,p,a+PI+.19*sin(a*5.52),s)
        range_node.scale.x*=1.22+.41*sin(2.81*j)
        range_node.scale.y*=.699+.122*sin(a*3.17)
    var hamlets=["Pigeon","Dockyard","Lido"]
    for row in [
        ["Cape",.861,108.,.88,.813],["Cape",-1.25,94.,.78,.81],["Cape",-2.92,91.,1.03,1.03],
        ["Cliff",1.53,95.,.93,1.35],["Cliff",2.55,91.,1.09,1.29],["Cliff",-1.976,113.,.93,1.55],
        ["Cliff",-2.38,92.,.73,1.41],["Reef",1.26,77.,.58,.85],
        ["Reef",2.051,90.,1.21,.87],["Reef",3.,104.,1.,1.31],["Reef",-.57,104.,.77,1.06],
        ["Reef",-.346,82.,.46,.61],["Reef",-1.61,84.,.72,.82]]:
        var a=row[1]
        var r=row[2]
        var p=Vector3(sin(a)*r,-.11 if row[0]=="Cape" else (-.37 if row[0]=="Reef" else -1.03),cos(a)*r)
        var node=kit.make(row[0],root,p,a+PI,row[3])
        node.scale.y*=row[4]
        if row[0]=="Cape":kit.make(hamlets.pop_front(),node)
func shrubs():
    rng.seed=55218
    for i in trunks.size():
        var p=trunks[i]
        var x=p[0]
        var z=p[1]
        if i<3: continue
        for j in 2:
            var a=rng.randf_range(0.,TAU)
            var d=rng.randf_range(.84,2.28)
            var px=x+sin(a)*d
            var pz=z+cos(a)*d
            if land.good_grass(px,pz,.13): bush(px,pz,rng.randf_range(.43,.96),a)
    for p in [[.95,-3.22,1.02],[.84,-5.96,.91],[-10.1,-2.25,.76],[-9.23,-.31,.47],
            [9.4,-1.5,.81],[-10.1,-5.5,1.31],[-11.4,-4.4,.91],[9.6,1.69,.67],
            [-1.5,13.61,.86],[-1.71,12.,.7],[7.,1.54,.62],[6.41,.43,.64],[.95,-1.85,.44],
            [-7.99,4.65,.48],[6.7,22.82,.79],[-6.92,5.9,.48],[-20.94,6.74,.55]]:
        bush(p[0],p[1],p[2],rng.randf_range(0.,TAU))
func bush(x,z,s,yaw):
    bushes.append([x,z,s])
    var name="Bush" if rng.randf()>.55 else "Brush"
    if town.line.nearby(x,z,1.38+s) or town.line.station_zone(x,z,.35+s): return
    if graphics: kit.make(name,root,land.at(x,z,-.13),yaw,s,33. if s<.74 else 43.)
func stones():
    rng.seed=52780
    for i in 273:
        var a=i*TAU/273.
        var x=sin(a)
        var z=cos(a)
        if absf(x)<.59 and z>0.: continue
        var r=40.
        while r>20. and land.height(x*r,z*r)<.19: r-=.46
        r+=rng.randf_range(-1.47,3.79)
        x*=r
        z*=r
        var h=land.height(x,z)
        var k=rng.randf_range(.57,2.14)
        if z>19. and absf(x)<19.: k*=.36
        var kind="Rock"+str(rng.randi()%4)
        var pose=Vector3(x,maxf(-.6,h-.44*k),z)
        var angle=rng.randf_range(0.,TAU)
        if town.line.nearby(x,z,1.454+1.057*k) or town.line.station_zone(x,z,k): continue
        if h>.1 and k>1.3: town.post(x,z,k*.71,k*.6)
        if graphics: kit.make(kind,root,pose,angle,k,50.)
    for i in 169:
        var a=rng.randf_range(-38.,38.)
        var b=rng.randf_range(-25.,22.)
        if not land.good_grass(a,b) or not clear(a,b,.29): continue
        if (a>-9 and a<11 and b>-9 and b<10): continue
        var k=rng.randf_range(.18,.74)
        var kind="Rock"+str(rng.randi()%4)
        var angle=rng.randf_range(0.,TAU)
        if town.line.nearby(a,b,1.275+k) or town.line.station_zone(a,b,k): continue
        if graphics: kit.make(kind,root,land.at(a,b,-k*.48),angle,k,25.)
    if graphics: paving()
func paving():
    # A line of flat stones to the door, with loose offcuts either side.
    # Follow the grade at each point so soft slopes do not eat the stones.
    rng.seed=945713
    var routes=[[-4.91,-1.676,.133,1.04,6],[-3.77,1.95,1.374,.87,4],[1.56,3.286,.965,.84,4],
              [4.883,10.56,-.202,.88,6],[3.28,18.57,-.036,1.06,6],[-13.09,-4.286,1.145,.85,4],
              [-21.24,-5.966,.84,1.,4],[11.32,2.186,1.912,.88,5],[5.09,-13.96,2.96,.86,5]]
    for row in routes:
        var t=Vector2(row[0],row[1])
        var a=row[2]
        var n=Vector2(cos(a),-sin(a))
        var v=Vector2(sin(a),cos(a))
        var turn=rng.randf_range(-.19,.19)
        for j in row[4]:
            var k=row[3]*rng.randf_range(.77,1.171)
            var q=t+n*(rng.randf_range(-.112,.128)+turn*sin(j*1.42)+.118*(-1 if j%2==0 else 1))
            var angle=a+rng.randf_range(-.358,.47)
            var type="Pave"+str(rng.randi()%5)
            var y=lerpf(-.049,-.021,rng.randf())*k
            if j==0 or j==row[4]-1 or rng.randf()>.1:
                flagstone(type,q,k,y,angle)
                if rng.randf()<.51:
                    var p=q+n*(.548*k)*(-1 if j%2 else 1)+v*.16
                    flagstone("Pave"+str(rng.randi()%5),p,k*.388,-.019*k,angle+1.02)
            t+=v*rng.randf_range(.571,.678)*row[3]
    # Small pools of gravel on worn edges of the paths, never an even grid.
    for j in 7216:
        var p=Vector2(rng.randf_range(-28.,27.),rng.randf_range(-23.,23.))
        var path=land.road(p.x,p.y)
        if path<.12 or (path>.82 and rng.randf()>.216): continue
        if land.floor_y(p.x,p.y)<.92 or land.deck_height(p.x,p.y)>.0: continue
        var a=rng.randf()*TAU
        for i in rng.randi_range(1,3):
            var u=p+Vector2(cos(a),sin(a))*i*rng.randf_range(.11,.31)
            var k=rng.randf_range(.39,.963)
            flagstone("Gravel"+str(rng.randi()%3),u,k,.0,a+rng.randf_range(-1.,1.),14.7)
func flagstone(kind,p,k,y,a,far=32.):
    if town.line.nearby(p.x,p.y,1.26) or town.line.station_zone(p.x,p.y,.21): return
    var slab=kit.make(kind,root,land.at(p.x,p.y,y),a,k,far)
    var normal=Vector3(land.height(p.x-.23,p.y)-land.height(p.x+.23,p.y),.46,land.height(p.x,p.y-.23)-land.height(p.x,p.y+.23)).normalized()
    slab.basis=Basis(Quaternion(Vector3.UP,normal))*slab.basis
    for n in slab.get_children():
        n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func irrigate(water):
    for m in tones: m.set_shader_parameter("dry",.79*(1.-water))
    if is_equal_approx(water,ripeness): return
    ripeness=water
    for i in stages.size():
        var base=buds[i]+Vector3.UP*.118
        var bloom=.074+.926*smoothstep(.11+.027*i,.87+.024*i,water)
        stages[i].scale=Vector3.ONE*bloom
        stages[i].position=base*(1.-bloom)
