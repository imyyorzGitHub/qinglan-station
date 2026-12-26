extends Node3D
## Continuous height for the feet, discrete survey for the scene and water.
const N=241
const STEP=.4
const WIDTH=96.
const COUNT=58081
const SIDE=40
const GROUND_SHADER=preload("res://shaders/ground.gdshader")
const SEA_SHADER=preload("res://shaders/sea.gdshader")
const SKY_SHADER=preload("res://shaders/sky.gdshader")
const MEADOW=preload("res://assets/textures/meadow.png")
const OCHRE=preload("res://assets/textures/ochre.png")
const MURAL=preload("res://assets/textures/sky.png")
const FOLIAGE=preload("res://assets/textures/canopy.png")
const Palette=preload("res://actors/palette.gd")
var island=preload("res://world/islet.gd").new()
var heights:PackedFloat32Array
var weights:PackedByteArray
var normal:PackedVector3Array
var terrain_image:ImageTexture
var root_sun:DirectionalLight3D
var outside:WorldEnvironment
var sun_dir=Vector3(-.48,.77,.51).normalized()
var time_color=Vector3.ZERO
var color_mat:ShaderMaterial
var sea_mat:ShaderMaterial
var tidal:ImageTexture
var vessels=PackedVector4Array()
var sky_mat:ShaderMaterial
var clouds:ImageTexture
var cloud_time=.0
var brightness=.0
var decks=[]
var soil_light:ImageTexture
var horizon:ImageTexture
var shelter:ImageTexture
const VOLUME=2048*2048
const DIRT=1536*1536
func sky_visibility():
    var file="res://assets/nature/horizon.field"
    if not FileAccess.file_exists(file): return
    var data=FileAccess.get_file_as_bytes(file).decompress(VOLUME+DIRT,FileAccess.COMPRESSION_ZSTD)
    if data.size()!=VOLUME+DIRT: return
    horizon=ImageTexture.create_from_image(Image.create_from_data(2048,2048,false,Image.FORMAT_R8,data.slice(0,VOLUME)))
    var edges=Image.create_from_data(1536,1536,false,Image.FORMAT_R8,data.slice(VOLUME))
    edges.generate_mipmaps()
    shelter=ImageTexture.create_from_image(edges)
# Keep exact ground contacts for movement and pathfinding. The separate
# index buffers affect only the software renderer. Geometry at all levels
# shares the same border samples and the same surface paint.
var terrain_tiles={}
var survey_colors:ImageTexture
var contours=[]
var using_soft=false
func contour_data():
    var source=FileAccess.get_file_as_bytes("res://assets/nature/contours.field")
    var entries=source.decompress_dynamic(8388608,FileAccess.COMPRESSION_GZIP).to_int32_array()
    assert(entries.size()>4 and entries[0]==N and entries[1]==SIDE and entries[2]==4)
    var at=4
    var result={}
    for k in entries[3]:
        var tile=Vector2i(entries[at],entries[at+1])
        at+=2
        var levels=[]
        for t in entries[2]:
            var n=entries[at]
            at+=1
            levels.append(entries.slice(at,at+n))
            at+=n
        result[tile]=levels
    assert(at==entries.size())
    return result
func contour_meshes():
    if contours:return
    var sheets=contour_data()
    survey_colors=ImageTexture.create_from_image(Image.create_from_data(N,N,false,Image.FORMAT_RGBA8,weights))
    for key in terrain_tiles:
        var tile=terrain_tiles[key]
        var arrays=tile.mesh.surface_get_arrays(0)
        var frames=sheets[key]
        arrays[Mesh.ARRAY_INDEX]=frames[0]
        var levels={}
        var index_count=frames[0].size()
        for lod in 3:
            var ids=frames[lod+1]
            if ids.size()>=index_count:continue
            index_count=ids.size()
            levels[[.073,.179,.327][lod]]=ids
        var surface=ArrayMesh.new()
        surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],levels)
        contours.append([tile,tile.mesh,surface])
func lighting(soft:bool):
    if using_soft==soft: return
    using_soft=soft
    if soft and not soil_light:
        var stream=FileAccess.open_compressed("res://assets/nature/daylight.field",FileAccess.READ,FileAccess.COMPRESSION_ZSTD)
        if stream:
            var light_data=stream.get_buffer(1280*1280*3)
            var colors=Image.create_from_data(1280,1280,false,Image.FORMAT_RGB8,light_data)
            colors.generate_mipmaps()
            soil_light=ImageTexture.create_from_image(colors)
    color_mat.shader=preload("res://shaders/soft_ground.gdshader") if soft else GROUND_SHADER
    sea_mat.shader=preload("res://shaders/soft_sea.gdshader") if soft else SEA_SHADER
    color_mat.set_shader_parameter("meadow",MEADOW)
    color_mat.set_shader_parameter("ochre",OCHRE)
    color_mat.set_shader_parameter("shelter",shelter)
    sea_mat.set_shader_parameter("brush",MEADOW)
    sea_mat.set_shader_parameter("terrain",terrain_image)
    sea_mat.set_shader_parameter("tidal",tidal)
    if island.shoals:sea_mat.set_shader_parameter("citrus",island.shoals)
    if vessels.size()==8: sea_mat.set_shader_parameter("moored",vessels)
    if soft:
        contour_meshes()
        color_mat.set_shader_parameter("day_field",soil_light)
        color_mat.set_shader_parameter("survey_paint",survey_colors)
    for entry in contours:
        entry[0].mesh=entry[2] if soft else entry[1]
        entry[0].lod_bias=.52 if soft else 1.
func setup(graphics=true):
    var buf=FileAccess.get_file_as_bytes("res://assets/nature/hills.field")
    assert(buf.size()==COUNT*8,"The survey file is missing.")
    var elevation=buf.slice(0,COUNT*4)
    heights=elevation.to_float32_array()
    weights=buf.slice(COUNT*4)
    island.survey()
    add_deck(20.45,104.28,1.002,3.973,.893)
    add_deck(3.2,29.56,1.59,7.86,1.073)
    add_deck(3.2,35.48,3.27,2.13,1.074)
    add_deck(-16.55,2.36,1.82,1.061,3.34,.78,.19)
    add_deck(-16.55,-5.59,2.015,1.19,4.02,.75,.10)
    if not graphics: return
    var depth=Image.create_from_data(N,N,false,Image.FORMAT_RF,elevation)
    terrain_image=ImageTexture.create_from_image(depth)
    sky_visibility()
    _weather()
    _mesh()
    _water()
    island.setup(self)
func add_deck(x,z,half_width,half_depth,level,ramp=.0,drop=.0):
    decks.append([x,z,half_width,half_depth,level,ramp,drop])
func deck_height(x,z):
    for b in decks:
        if absf(z-b[1])>=b[3]: continue
        var distance=absf(x-b[0])-b[2]
        if distance<=.0: return b[4]
        if distance<b[5]: return b[4]-distance*b[6]/b[5]
    return -10.
func offset(x,z):
    return clampi(roundi((x+48.)/STEP),0,N-1)+N*clampi(roundi((z+48.)/STEP),0,N-1)
func height(x:float,z:float)->float:
    if z>48.: return island.height(x,z)
    var fx=clampf((x+48.)/STEP,0.,N-1.001)
    var fz=clampf((z+48.)/STEP,0.,N-1.001)
    var idx=int(fx)+int(fz)*N
    fx-=int(fx)
    fz-=int(fz)
    if fx+fz<1.:
        return heights[idx]*(1.-fx-fz)+heights[idx+1]*fx+heights[idx+N]*fz
    return heights[idx+N+1]*(fx+fz-1.)+heights[idx+1]*(1.-fz)+heights[idx+N]*(1.-fx)
func floor_y(x:float,z:float)->float:
    return maxf(height(x,z),deck_height(x,z))
func at(x:float,z:float,extra:float=0.)->Vector3:
    return Vector3(x,floor_y(x,z)+extra,z)
func road(x:float,z:float)->float:
    if z>48.:return island.weight(x,z,0)
    return weights[4*offset(x,z)]/255.
func good_grass(x:float,z:float,border=.25)->bool:
    var k=offset(x,z)
    return heights[k]>.48 and weights[k*4]<border*255. and weights[k*4+1]<80 and weights[k*4+2]<120 and weights[k*4+3]>164
func cloud_at(time:float,amount:float):
    cloud_time=time
    var wind=Vector2(1.36,.59)*time
    wind+=Vector2(1.51*sin(time*.164),1.072*sin(time*.096))
    var dx=fposmod(.5-wind.x/108.,1.)
    var dy=fposmod(.5-wind.y/108.,1.)
    var dusk=1.-smoothstep(.0,.91,time_color.y)
    var value=amount*dusk
    var w=Vector4(dx,dy,value,fposmod(time*.000593,1.))
    RenderingServer.global_shader_parameter_set("trade_wind",w)
    return w

func wind(dt:float,clear:bool,showers:float):
    var strength=.0 if clear else (1.-showers*.938)
    brightness=move_toward(brightness,strength,dt*.317)
    cloud_at(cloud_time+dt*(.071 if clear else 1.),brightness)

func _weather():
    var data=FileAccess.get_file_as_bytes("res://assets/nature/cumulus.field")
    assert(data.size()==320*320,"Missing cumulus field")
    var cover=Image.create_from_data(320,320,false,Image.FORMAT_R8,data)
    cover.generate_mipmaps()
    clouds=ImageTexture.create_from_image(cover)
    RenderingServer.global_shader_parameter_set("cloud_bank",clouds)
    cloud_at(.0,.0)
    outside=WorldEnvironment.new()
    outside.name="Gouache"
    add_child(outside)
    var env=Environment.new()
    var sky=Sky.new()
    sky.radiance_size=Sky.RADIANCE_SIZE_32
    sky_mat=ShaderMaterial.new()
    sky_mat.shader=SKY_SHADER
    sky_mat.set_shader_parameter("mural",MURAL)
    sky_mat.set_shader_parameter("river",preload("res://assets/textures/river.png"))
    sky.sky_material=sky_mat
    env.background_mode=Environment.BG_SKY
    env.sky=sky
    env.ambient_light_source=Environment.AMBIENT_SOURCE_DISABLED
    env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
    outside.environment=env
    root_sun=DirectionalLight3D.new()
    root_sun.name="Sun"
    add_child(root_sun)
    root_sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    root_sun.directional_shadow_split_1=.314
    root_sun.directional_shadow_blend_splits=true
    root_sun.directional_shadow_max_distance=40.
    root_sun.shadow_bias=.049
    root_sun.shadow_normal_bias=.79
    root_sun.shadow_blur=.82
    root_sun.shadow_enabled=true
    root_sun.light_energy=1.
    daylight(.24)
var hour_of_day=.19
func daylight(hour:float):
    hour_of_day=hour
    # The first shift advances with the story. There is no real-time deadline.
    time_color=Vector3(smoothstep(.12,.7,hour),smoothstep(.55,.925,hour),smoothstep(.942,1.,hour))
    var x=lerpf(-.76,-.22,smoothstep(.0,.57,hour))
    x=lerpf(x,-.88,smoothstep(.57,.94,hour))
    sun_dir=Vector3(x,lerpf(.84,.25,time_color.y)+.17*sin(hour*PI),.58).normalized()
    if is_instance_valid(root_sun):
        root_sun.look_at(-sun_dir,Vector3.UP)
    RenderingServer.global_shader_parameter_set("sun_v",sun_dir)
    RenderingServer.global_shader_parameter_set("day_phase",time_color)
    RenderingServer.global_shader_parameter_set("wind_power",.52+.27*time_color.x)
    Palette.light(sun_dir,time_color.y,time_color.z)
func field_indices(stride:int,bank=0)->PackedInt32Array:
    # Every level keeps all vertices that touch another tile. A fan along
    # the shared edge prevents cracks where paths cross a change of LOD.
    var w=SIDE+1
    var idx=PackedInt32Array()
    for j in range(0,SIDE,stride):
        for i in range(0,SIDE,stride):
            var k=i+j*w
            var l=k+stride
            var m=k+stride*w
            var r=m+stride
            # A coarse surface over a narrow bank could expose a rectangle
            # of water on the dry side. Preserve both sides of the mill race.
            if stride>1 and ((bank>0 and i<bank) or (bank<0 and i>=SIDE+bank)):
                for row in stride:
                    for col in stride:
                        var a=k+row*w+col
                        idx.append_array(PackedInt32Array([a,a+1,a+w,a+1,a+w+1,a+w]))
                continue
            var seam_right=i+stride==SIDE or (bank<0 and i+stride==SIDE+bank)
            var seam_left=i==0 or (bank>0 and i==bank)
            if stride==1 or (j>0 and j+stride<SIDE and not seam_left and not seam_right):
                idx.append_array(PackedInt32Array([k,l,m,l,r,m]))
                continue
            var center=k+(stride/2)*(w+1)
            var ring=[]
            for t in range(0,stride,1 if j==0 else stride): ring.append(k+t)
            for t in range(0,stride,1 if seam_right else stride): ring.append(l+t*w)
            for t in range(0,stride,1 if j+stride==SIDE else stride): ring.append(r-t)
            for t in range(0,stride,1 if seam_left else stride): ring.append(m-t*w)
            for t in ring.size():
                idx.append(center)
                idx.append(ring[t-1])
                idx.append(ring[t])
    return idx
func _mesh():
    color_mat=ShaderMaterial.new()
    color_mat.shader=GROUND_SHADER
    color_mat.set_shader_parameter("meadow",MEADOW)
    color_mat.set_shader_parameter("ochre",OCHRE)
    color_mat.set_shader_parameter("shelter",shelter)
    normal.resize(COUNT)
    for k in COUNT:
        var dn=heights[maxi(0,k-1)]-heights[mini(COUNT-1,k+1)]
        var dv=heights[maxi(0,k-N)]-heights[mini(COUNT-1,k+N)]
        normal[k]=Vector3(dn,2.*STEP,dv).normalized()
    var idx=field_indices(1)
    var levels={}
    for margin in [0,8,-8,12,-12]:
        levels[margin]={.073:field_indices(2,margin),.214:field_indices(4,margin)}
    for j in range(0,N-1,SIDE):
        for i in range(0,N-1,SIDE):
            var vs=PackedVector3Array()
            var ns=PackedVector3Array()
            var cs=PackedColorArray()
            var high=-20.
            for b in range(j,j+SIDE+1):
                for a in range(i,i+SIDE+1):
                    var k=b*N+a
                    var y=heights[k]
                    high=maxf(y,high)
                    vs.append(Vector3(a*STEP-48.,y,b*STEP-48.))
                    ns.append(normal[k])
                    cs.append(Color8(weights[k*4],weights[k*4+1],weights[k*4+2],weights[k*4+3]))
            if high<-.2: continue
            var surfaces=[]
            surfaces.resize(Mesh.ARRAY_MAX)
            surfaces[Mesh.ARRAY_VERTEX]=vs
            surfaces[Mesh.ARRAY_NORMAL]=ns
            surfaces[Mesh.ARRAY_COLOR]=cs
            surfaces[Mesh.ARRAY_INDEX]=idx
            var mesh=ArrayMesh.new()
            var strip=0
            if i in [40,80] and j in [40,80,120]:
                strip=(12 if j==120 else 8)*(-1 if i==40 else 1)
            mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surfaces,[],levels[strip])
            var node=MeshInstance3D.new()
            node.name="Ridge_%s_%s"%[i,j]
            terrain_tiles[Vector2i(i,j)]=node
            node.mesh=mesh
            node.material_override=color_mat
            node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            add_child(node)
func _water():
    var ocean=MeshInstance3D.new()
    var plane=PlaneMesh.new()
    plane.size=Vector2(600.,600.)
    # The displacement and brush strokes are all in world space.
    plane.subdivide_depth=7
    plane.subdivide_width=7
    ocean.name="Midsummer"
    ocean.mesh=plane
    ocean.position.y=.06
    sea_mat=ShaderMaterial.new()
    sea_mat.shader=SEA_SHADER
    sea_mat.set_shader_parameter("terrain",terrain_image)
    sea_mat.set_shader_parameter("brush",MEADOW)
    if FileAccess.file_exists("res://assets/nature/tide.field"):
        var packet=FileAccess.get_file_as_bytes("res://assets/nature/tide.field").decompress(1536*1536*4,FileAccess.COMPRESSION_ZSTD)
        if packet.size()==1536*1536*4:
            var shelves=Image.create_from_data(1536,1536,false,Image.FORMAT_RGBA8,packet)
            shelves.generate_mipmaps()
            tidal=ImageTexture.create_from_image(shelves)
            sea_mat.set_shader_parameter("tidal",tidal)
    ocean.material_override=sea_mat
    ocean.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(ocean)

