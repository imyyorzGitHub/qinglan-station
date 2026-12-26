extends Node3D
const Tramway=preload("res://world/tramway.gd")
var line=Tramway.new()
const Meadow=preload("res://world/meadow.gd")
var meadow=Meadow.new()
var isle=preload("res://world/lemon.gd").new()
const Kit=preload("res://world/kit.gd")
const Green=preload("res://world/orchard.gd")
var green=Green.new()
const Race=preload("res://world/race.gd")
const Landmarks=preload("res://assets/town/landmarks.glb")
var race=Race.new()
var sails:Node3D
var florist:Node3D
var petal_bench:Node3D
var pushcart=Vector3.ZERO
var cupboard:Node3D
var wheel:Node3D
var jetty:Node3D
var ferry:Node3D
var boats=[]
var mills=[]
var tops=[]
var lamp_bases=PackedVector2Array()
var floats=[]
var sacks=[]
var mill_lift=preload("res://actors/hoist.gd").new()
var signs=[]
var elapsed=0.
var docking=0.
var last_wash=false
var arrived=false
const Things=preload("res://assets/props/things.glb")
var bell:Node3D
var clapper:Node3D
var clockpost:Node3D
const Village=preload("res://assets/town/village.glb")
const Brush=preload("res://assets/fonts/brush.ttf")
var kit=Kit.new()
var land
var graphics=true
var obstacles=[]
var landmarks={}
var camera_bounds=[]
var awning:Node3D
var oven:Node3D
var table:Node3D
var bakery:Node3D
var hatch:Node3D
var stand:Node3D
var smoke_stacks=[]
var flowers=[]
var fronts=[
    ["Coral",13.7,-3.61,-.086,1.02,2.77,2.44,6.3],
    ["Fern",17.4,6.41,-.154,1.07,2.67,2.28,4.7],
    ["Rose",-8.56,14.5,.16,1.,2.88,2.45,4.74],
    ["Blue",9.85,17.27,.031,.84,2.24,2.11,5.76],
    ["Coral",-27.92,10.1,.46,.92,2.71,2.3,6.16],
    ["Blue",-6.22,-21.,.17,1.04,2.59,2.51,5.76],
    ["Fern",26.74,-9.77,-.34,1.07,2.75,2.39,4.79]]
func block(x,z,rx,rz,h=3.,angle=0.,circular=false):
    var base=land.floor_y(x,z)
    var shape=[x,z,rx,rz,h,cos(angle),sin(angle),circular,base]
    obstacles.append(shape)
    if h>1.22:
        camera_bounds.append(shape)
    return shape
# The last entry of a house footprint is its pitched, walkable roof.
# Dimensions in metres correspond to the centimetre plans in art/village.py.
const ROOFS={"Coral":[5.5,4.37,1.91],"Blue":[4.97,4.14,1.62],"Fern":[5.18,2.89,1.89],"Rose":[5.57,3.12,1.66]}
var roofs=[]
func gable(shape,base,width,eave,rise,scale_hint=1.,town_x=INF):
    var high=base+(eave+rise+.205)*scale_hint
    shape.append([high,2.*rise/width,town_x if is_finite(town_x) else shape[0]])
    roofs.append(shape)
    return shape
func post(x,z,r,h=2.):
    return block(x,z,r,r,h,0.,true)
func prop(kind,x,z,angle=0.,scale_hint=1.,height=0.,limit=0.):
    if graphics: return kit.make(kind,self,land.at(x,z,height),angle,scale_hint,limit)
    return null
func setup(ground,visible_world=true,quality=2):
    land=ground
    graphics=visible_world
    kit.detail=quality
    if graphics:
        kit.horizon=ground.horizon
        kit.landscape(preload("res://assets/town/distance.glb"))
        kit.read(preload("res://assets/town/miniatures.glb"))
        kit.read(Village)
        kit.read(Landmarks)
        kit.read(preload("res://assets/props/hamper.glb"))
        kit.read(Things)
        kit.read(preload("res://assets/props/visits.glb"))
        kit.read(preload("res://assets/props/airmail.glb"))
        kit.read(preload("res://assets/nature/companions.glb"))
    houses()
    monuments()
    if graphics:kit.street(self)
    preload("res://actors/proscenium.gd").register(self)
    pushcart=preload("res://actors/spritz.gd").install(self)
    line.setup(self)
    green.setup(self)
    race.setup(self)
    if graphics: meadow.setup(self,quality)
    isle.setup(self)
    # The watercourse crossing is only open at the ends. A short
    # running jump can still clear the side rails.
    for side in [-1,1]:
        block(-16.55,2.36+.913*side,1.688,.086,.838)
        block(-16.55,-5.59+1.0126*side,1.887,.095,.929)
func houses():
    for row in fronts:
        var name=row[0]
        var x=row[1]
        var z=row[2]
        prop(name,x,z,row[3],row[4],-.038)
        var shape=block(x,z,row[5]+.13,row[6]+.12,row[7]*row[4],row[3])
        var plan=ROOFS[name]
        gable(shape,land.floor_y(x,z)-.038,plan[0],plan[1],plan[2],row[4])
    flower_window()
    var bx=-4.26
    var bz=-5.54
    bakery=prop("Bakery",bx,bz)
    var base=land.floor_y(bx,bz)
    gable(block(-5.99,bz,2.79,3.21,6.39),base,5.46,4.74,2.43)
    gable(block(-1.68,bz,1.9,3.48,4.76),base,3.66,3.74,1.61)
    block(-1.68,-1.94,1.82,.42,.98)
    block(-8.29,-1.18,1.,.83,2.08,-.09)
    block(-6.5,.06,1.24,.55,.89)
    post(.17,-2.26,.32,1.42)
    oven=prop("Oven",-8.29,-1.18,.09,.99)
    table=prop("Worktable",-6.5,.06)
    if graphics:
        cupboard=kit.make("Cupboard",bakery,Vector3(2.59,.0,.06),.0,1.,19.)
        hatch=kit.make("Door",oven,Vector3(0,.795,.904))
        awning=kit.make("Awning",bakery,Vector3(2.59,2.81,3.69))
        smoke_stacks.append(bakery.position+Vector3(-2.96,7.99,-1.02))
        clockpost=kit.make("Hook",bakery,Vector3(4.4,2.68,3.24))
        bell=kit.make("Bell",clockpost,Vector3(.544,.074,.71))
        clapper=kit.make("Clapper",bell,Vector3(0.,-.304,.0))
        clapper.visible=false
        sign_text(bakery,"风铃面包房",Vector3(2.59,3.152,3.774),.434)
    prop("Applecross",-16.55,2.36)
    prop("Millcross",-16.55,-5.59)
    landmarks["home"]=land.at(-5.15,-.85)
    # Meeting point shared by insertion, a change of mind and the
    # return from baking. Keep it in the lane outside the workbench.
    landmarks["oven"]=land.at(-8.201,1.107)
    landmarks["table"]=land.at(-6.47,1.37)
    landmarks["counter"]=land.at(-1.67,-.48)
    landmarks["bell"]=land.at(.68,-.99)
func flower_window():
    var shop=fronts[0]
    var a=shop[3]
    var rot=Basis(Vector3.UP,a)
    var base=land.at(shop[1],shop[2],-.038)+rot*Vector3(1.209,.0,2.402)
    var stone=base+rot*Vector3(.0,.0,.873)
    var foot=base+rot*Vector3(.0,.0,1.861)
    block(stone.x,stone.z,1.287,.714,2.371,a)
    landmarks["petals"]=land.at(foot.x,foot.z)
    if not graphics:return
    kit.read(preload("res://assets/props/petals.glb"))
    florist=kit.make("CoralShop",self,base,a,1.,43.)
    kit.miniature("SmallFlorist",florist,11.86,43.)
    sign_text(florist,"珊瑚花铺",Vector3(.0,2.361,1.823),.222)
    petal_bench=kit.make("PetalBench",florist,Vector3(.0,.831,1.083),.0,1.,11.)
func clear_bell(lens):
    if not bell:return
    if lens.style!="follow":
        bell.show()
        return
    var eye=lens.cam.position
    var stem=lens.shot_at-eye
    var d=bell.global_position-Vector3.UP*.387-eye
    var frac=d.dot(stem)/maxf(stem.length_squared(),.001)
    var radius=.543 if bell.visible else .611
    var close=d.length_squared()<.809
    var crossing=frac>.0 and frac<.836 and (d-stem*frac).length_squared()<radius*radius
    bell.visible=not (close or crossing)

func read_signs(camera,aim,r):
    # The wooden plaque and its two lines of ink have the same occlusion
    # rule as foliage, including in cameras that point away from the girl.
    var axis=aim-camera
    var sq=maxf(axis.length_squared(),.0001)
    for signpost in signs:
        var eye=signpost.position+Vector3.UP*1.37
        var offset=eye-camera
        var t=offset.dot(axis)/sq
        var width=r*clampf(t+.085,.29,1.)+.24 if r>.01 else 1.57/maxf(.65,.68+.74*t)
        signpost.visible=t>=.951 or t<-.28 or (offset.length_squared()>3.41 and (offset-axis*t).length_squared()>width*width)
func sign_text(parent,label,pos,size,angle=0.):
    var text=Label3D.new()
    text.visibility_range_begin=.86
    text.font=Brush
    text.font_size=144
    text.text=label
    text.pixel_size=size/144.
    text.modulate=Color("ffebaa")
    text.outline_size=8
    text.outline_modulate=Color("513525")
    text.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    text.position=pos
    text.rotation.y=angle
    parent.add_child(text)
    return text
func monuments():
    var mill=prop("Mill",-21.99,-10.21)
    gable(block(-21.99,-10.21,3.27,2.91,5.74),land.floor_y(-21.99,-10.21),6.33,4.24,2.46)
    post(-19.51,-6.98,.41,.96)
    block(-20.63,-6.91,.761,.311,1.596)
    block(-16.64,-10.21,.68,1.83,3.69)
    if graphics:
        wheel=kit.make("Wheel",mill,Vector3(5.37,1.74,0.))
        mill_lift.build(self,mill)
        sacks=[kit.make("Sack",mill,Vector3(.89,1.04,3.198),-.326,.912),
                mill_lift.sack,kit.make("Sack",mill,Vector3(1.824,1.04,3.12),.513,.793)]
        smoke_stacks.append(mill.position+Vector3(-1.87,6.89,-.39))
    landmarks["mill"]=land.at(-20.62,-6.29)
    var tower=prop("Windmill",6.56,-18.89,-.19)
    post(6.56,-18.89,2.92,7.81)
    if graphics: sails=kit.make("Sails",tower,Vector3(0.,5.91,3.57))
    landmarks["tower"]=land.at(5.8,-15.22)
    prop("Beacon",25.38,14.42,-.49)
    post(25.38,14.42,2.22,9.14)
    landmarks["light"]=land.at(23.91,17.25)
    if graphics:
        jetty=kit.make("Jetty",self,Vector3(3.2,1.008,29.56))
        sign_text(jetty,"晴 岚 港",Vector3(0.,3.608,-7.624),.361)
        sign_text(jetty,"晴 岚 港",Vector3(0.,3.608,-7.9),.361,PI)
        for p in [["Skiff",-1.42,30.09,-.29,.85],["Skiff",6.94,28.72,.64,.883],["Yacht",12.95,32.36,-.066,1.26],["Yacht",-24.81,36.53,-.81,1.05],
                ["Yacht",38.,46.3,.34,1.16],["Skiff",19.66,26.01,-.67,.96],["Yacht",-41.3,10.2,-.17,.92],["Yacht",41.79,-11.,-.51,.96]]:
            var boat=kit.make(p[0],self,Vector3(p[1],.19,p[2]),p[3],p[4])
            boats.append(boat)
            land.vessels.append(Vector4(p[1],p[2],p[3],p[4] if p[0]=="Yacht" else -p[4]))
        land.sea_mat.set_shader_parameter("moored",land.vessels)
        ferry=kit.make("Ferry",self,Vector3(-68.,.08,71.46),.31)
        ferry.visible=false
        sign_text(ferry,"晴 岚 号",Vector3(-.54,1.674,1.136),.366)
        sign_text(ferry,"晴 岚 号",Vector3(-.54,1.674,-1.136),.366,PI)
    for s in [-1,1]:
        block(3.2+1.5*s,27.18,.134,5.34,1.)
    post(2.18,29.08,.37,.82)
    block(6.02,33.99,.312,.252,.635,.064)
    landmarks["dock"]=land.at(3.19,33.07)
    landmarks["quay"]=land.at(3.19,20.05)
    for p in [[1.24,1.16,.52,"海港","磨坊"],[5.96,7.26,-.76,"灯塔","面包房"],
              [-11.98,-4.1,.88,"水闸","果园"],[1.08,20.65,2.86,"码头","小镇"],
              [4.96,-6.32,-.27,"风车","磨坊"]]:
        var item=prop("Marker",p[0],p[1],p[2])
        post(p[0],p[1],.115,1.87)
        if graphics:
            signs.append(item)
            sign_text(item,p[3],Vector3(.03,1.55,.151),.23)
            sign_text(item,p[4],Vector3(-.03,1.157,.151),.23)
    for p in [[.64,-.26,-1.19],[-9.78,1.56,.94],[6.9,4.65,-.57],[.14,8.73,1.03],
       [2.05,16.2,.96],[5.72,21.48,3.06],[-12.52,-6.24,.88],[13.93,3.11,1.77],
       [13.6,11.93,-1.23],[21.05,16.79,.62],[.67,-11.7,.63],[-22.98,-5.,.9]]:
        prop("Streetlight",p[0],p[1],p[2])
        post(p[0],p[1],.138,3.02)
        lamp_bases.append(Vector2(p[0],p[1]))
        tops.append(land.at(p[0]+.47*sin(p[2]),p[1]+.47*cos(p[2]),2.37))
    # Split rails leave small paths and low jump shortcuts between yards.
    for row in [[-11.3,5.38,3,.42],[-18.16,-3.12,3,.21],
        [-19.72,12.19,3,.06],[7.93,-9.44,4,-.07],[11.31,9.65,3,.17],
        [.75,16.56,2,1.42],[-11.4,18.96,3,.18],[18.9,21.86,3,.37],
        [-4.38,10.89,3,-.11],[23.,-1.07,3,.11],[16.2,-8.91,3,.414],
        [12.9,-16.2,3,-.91],[-25.,-15.72,3,.25],[-1.37,-13.79,2,-.36]]:
        var a=row[3]
        for j in row[2]:
            var x=row[0]+j*1.84*cos(a)
            var z=row[1]-j*1.84*sin(a)
            if land.road(x,z)>.38 or land.floor_y(x,z)<.65: continue
            var angle=atan2(land.height(x+.91*cos(a),z-.91*sin(a))-land.height(x-.91*cos(a),z+.91*sin(a)),1.82)
            var fence=prop("Fence",x,z,a)
            if graphics: fence.rotation.z=angle
            block(x,z,.943,.076,.93,a)
    for rec in [[Vector3(4.23,5.56,-1.84),-.04,.96],[Vector3(4.98,5.09,14.98),.11,1.21]]:
        if graphics: kit.make("Stripes",self,rec[0],rec[1],rec[2])
        for side in [-1,1]:
            var p=rec[0]+Vector3(side*3.54*rec[2],0.,0.).rotated(Vector3.UP,rec[1])
            post(p.x,p.z,.089,3.)
            if graphics:
                var pole=kit.make("Post",self,land.at(p.x,p.z),.0,1.56)
                pole.scale.y=(p.y-pole.position.y)/.916
func tick(dt):
    elapsed+=dt
    var turned=race.tick(dt)
    isle.tick(dt,elapsed)
    if not graphics: return turned
    var t=elapsed
    clapper.rotation.z=.127*sin(t*3.86)+.06*cos(t*2.1)
    bell.rotation.z=.048*sin(t*2.53)
    sails.rotation.z+=dt*(.271+.047*sin(t*.926))
    # The current runs south (+Z). At the bottom the tips move south.
    if race.drive>.0:
        wheel.rotation.x-=dt*race.drive*.69
        race.paddle(-wheel.rotation.x)
    for i in boats.size():
        var boat=boats[i]
        boat.position.y=.162+.083*sin(1.74*t+1.31*i)
        boat.rotation.z=.05*sin(t*1.42+i*.83)
        boat.rotation.x=.051*sin(t*1.62+i*2.7)
    if ferry and ferry.visible:
        # Align with the tangent of the approach. Coast to a stop with
        # the starboard rail parallel to the pier. Keep the wash behind.
        var k=docking*(1.6-docking*(.2+.4*docking))
        var off=maxf(.0,1.-k)
        ferry.position=Vector3(3.47-45.47*off,.131+.066*sin(t*1.23),39.6+31.4*pow(off,1.534))
        ferry.rotation.y=atan2(48.17*pow(off,.534),45.47)
        ferry.rotation.z=.014*sin(1.35*t)
        ferry.rotation.x=.019*sin(1.62*t)
        if land.sea_mat:
            land.sea_mat.set_shader_parameter("packet",Vector4(ferry.position.x,ferry.position.z,ferry.rotation.y,1.-smoothstep(.41,.989,docking)))
    elif land.sea_mat and last_wash:
        land.sea_mat.set_shader_parameter("packet",Vector4(0.,0.,0.,-1.))
    last_wash=ferry and ferry.visible
    return turned
