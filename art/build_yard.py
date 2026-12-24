"""Blender source for the seaside market and the interactive loading yards."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from gouache import *
rng.seed(7925)
shore=collection("01 · Bay")
rail=collection("02 · Goods train")
items=collection("03 · Parcels")
market=collection("04 · Fair")
locals_=collection("05 · Visitors")
tickets=collection("06 · Coupons")
colors=['ee9d2c','299579','cf502f','6764a8']
lights=['ffcd63','77d6a4','ff8f65','b8a0e0']
places=[-6.,-2.,2.,6.]

start("Seafront",shore)
for i in range(43):
    x=(i-21)*.41
    block((x,1.27,-.136),(.399,7.55,.173),pick(['b37645','ce8e51','d69b55','ce854c','b4703c']))
    for y in [-1.4,1.72,3.28]:
        cyl((x,y,-.051),.023,.01,INK,6)
block((0,3.92,.10),(18,.21,.29),PLANK)
for x in range(-8,9,2):
    block((x,3.92,.437),(.121,.133,.992),WOOD)
    cutstone((x,3.92,.946),(.188,.188,.071),WHITE)
for z in [.775,.411]:block((0,3.92,z),(17.36,.115,.112),PLANK)
for x in [-7.76,-4,0,4,7.76]:
    y=2.72
    block((x,y,1.83),(.113,.12,3.79),DARK)
    block((x,y,1.86),(.066,.146,3.8),PLANK)
    cyl((x,y,3.687),.11,.16,GOLD)
for i in range(4):
    x=places[i]
    def at(t):
        return V((x-2+t*4,2.637,3.395-2.781*t*(1-t)))
    cord([at(j/16) for j in range(17)],.018,INK,5)
    for j in range(10):
        p=at((j+.5)/10)
        B.add([at((j+.1)/10),p+V((.088,-.01,-.323)),at((j+.9)/10)],[(0,1,2)],pick([RED,WHITE,GOLD,TEAL]))
for x in [-8.,-4.,0.,4.,8.]:
    for k in range(19):
        y=R(1.38,3.667)
        xx=x+R(-.895,.895)
        r=R(.28,.57);z=R(.074,.394)
        oval((xx,y,z),(r*1.4,r*1.13,r),pick([['254c41','9dc23c'],['3a7840','e0db43'],['21734e','6fba42']]),9,5,smooth=False)
    for k in range(24):
        xx=x+R(-.911,.911)
        y=R(1.3,2.41)
        z=R(.51,.88)
        tube((xx-.087,y,.13),(xx,y,z),.012,'568939',4)
        disc((xx,y,z),R(.037,.076),.03,pick(['fff9db','ee6842','ffb827','eff87a']),7)
        disc((xx,y-.032,z),.023,.026,GOLD,6)
# Distant sail boats.
for x,y,r in [(-6.31,6.9,.84),(-2.78,6.32,.58),(2.832,7.5,.86),(5.22,6.5,.727)]:
    with local((x,y,.119),scale=(r,r,r)):
        block((0,0,.113),(.821,.169,.146),'99674e')
        tube((0,0,.184),(0,0,1.05),.012,INK,5)
        B.add([(-.056,0,.273),(-.056,0,1.0),(-.47,0,.264)],[(0,1,2)],WHITE)
        B.add([(.03,0,.281),(.417,0,.283),(.03,0,.927)],[(0,1,2)],'fdf4d3')
        block((0,0,-.037),(1.61,.106,.051),'caf2ea')
B.finish()

start("Rails",rail)
for i in range(39):
    block(((i-19)*.45,0,.009),(.271,2.401,.096),pick([DARK,WOOD,'9f613b']))
for y in [-.793,.793]:
    for h,w,c in [(.067,.16,'474046'),(.116,.067,INK),(.168,.129,'938179')]:
        block((0,y,h),(16.6,w,.05),c)
for x in [-8.,-4.,0.,4.,8.]:
    block((x,0,.584),(.894,.331,.179),INK)
    block((x,0,.503),(.433,.328,.39),DARK)
B.finish()
# Detailed rolling stock, one wagon per marketing action.
def wheel(x,y):
    disc((x,y,.479),.302,.139,'2d303e',20)
    disc((x,y-.143,.479),.267,.026,'915541')
    disc((x,y-.179,.479),.217,.025,INK,20)
    for a,b in ring(9):
        beam((x,y-.217,.479),(x+a*.234,y-.217,.479+b*.234),.039,'a36752')
    disc((x,y-.221,.479),.106,.071,'b18765')
    disc((x,y-.31,.479),.057,.029,DEEP)
    disc((x,y-.345,.479),.028,.017,WHITE)
for i,x in enumerate(places):
    start('Wagon'+str(i),rail,(x,0,0))
    edge=colors[i]; trim=lights[i]
    block((0,0,.673),(3.576,1.674,.162),INK)
    block((0,0,.781),(3.767,1.882,.095),DARK)
    for k in range(12):
        block(((k-5.5)*.311,0,.865),(.303,1.917,.116),pick([PLANK,'ca915b','d49657']))
    for u in [-1,1]:
        wheel(u*1.147,-.7)
        wheel(u*1.147,.643)
        block((u*1.63,-.967,.67),(.164,.09,.324),DEEP)
        block((u*1.63,-1.048,.67),(.127,.064,.101),GOLD)
        block((u*1.829,0,1.025),(.084,1.969,.391),edge)
        block((u*1.829,0,1.207),(.124,2.04,.076),trim)
    for s in [-1,1]:
        block((0,s*.956,.841),(3.762,.091,.286),edge)
        for z in [.714,.971]:block((0,s*.96,z),(3.803,.114,.043),trim)
        for j in range(7):
            xx=(j-3)*.594
            block((xx,s*1.026,.85),(.08,.047,.298),shade(edge,.68))
            for z in [.772,.933]:disc((xx,s*1.054,z),.018,.019,CHALK,6)
    # Vintage enamel number plaques.
    block((0,-1.043,.734),(.597,.121,.467),INK)
    block((0,-1.108,.734),(.55,.026,.412),WHITE)
    block((0,-1.134,.734),(.504,.028,.374),edge)
    letters=[
        [(-.107,-.127,0,.133),(.108,-.127,0,.133),(-.066,-.025,.066,-.025)],
        [(-.087,-.125,-.087,.125),(-.087,.0,.045,0),(-.087,.125,.043,.125),(-.087,-.125,.043,-.125),(.043,.125,.104,.061),(.104,.061,.043,.0),(.043,.0,.104,-.065),(.104,-.065,.043,-.125)],
        [(-.09,-.127,-.09,.127),(-.09,-.127,.026,-.127),(-.09,.127,.026,.127),(.026,.127,.10,.051),(.10,.051,.10,-.051),(.10,-.051,.026,-.127)],
        [(-.093,-.125,-.093,.125),(.093,-.125,.093,.125),(-.093,.125,.093,-.125)]]
    for a,b,c,d in letters[i]:
        tube((a,-1.164,.734+b),(c,-1.164,.734+d),.027,WHITE,8)
        for u,v in [(a,b),(c,d)]:oval((u,-1.164,.734+v),.027,WHITE,6,4)
    B.finish()

def parcel(i):
    c=colors[i];trim=lights[i]
    # Wrapped package with side straps and a little cream shipping label.
    cutstone((0,0,.291),(.779,.818,.573),c,.067)
    cutstone((0,0,.546),(.807,.851,.105),trim,.069)
    for x in [-.214,.214]:
        cutstone((x,0,.30),(.078,.875,.624),'ffe8b7',.04)
    block((0,-.434,.266),(.213,.04,.158),WHITE)
    disc((0,-.463,.271),.051,.017,'ad422a',9)
    for s in [-1,1]:
        block((s*.396,0,.299),(.025,.861,.067),shade(trim,.88))
    block((0,.0,.613),(.815,.067,.046),shade(trim,1.22))
for i,x in enumerate(places):
    start('Parcel'+str(i),items,(x,0,.939))
    parcel(i)
    B.finish()

# Four original fairgoers. Each has different clothes, hairstyle and trade.
def person(i):
    shade_h=['6e3723','2c2c36','633725','373443'][i]
    skin=['ffc28a','ffd7ab','edb484','ffcf9c'][i]
    coat=['c8632e','217962','b43b30','30557d'][i]
    fabric=['ffce72','f3f5bf','f4936e','64a7a0'][i]
    for s in [-1,1]:
        cyl((s*.148,0,.105),.115,.69,'3f4353',12,.143)
        oval((s*.148,-.054,.082),(.151,.213,.132),'65362b',12,5)
    lathe((0,0,.426),[(.09,.356,.242),(.42,.34,.251),(.838,.422,.275),(.982,.354,.221),(1.024,.202,.188)],coat,16)
    cyl((0,-.02,1.373),.174,.324,skin,12)
    # Apron, suspender straps, pockets and neckerchief.
    if i in [0,1,2]:
        block((0,-.251,.927),(.475,.056,.616),fabric)
        for s in [-1,1]:
            beam((s*.119,-.27,1.139),(s*.263,-.128,1.432),.093,fabric)
            disc((s*.178,-.295,1.156),.029,.029,coat,9)
        block((0,-.299,.839),(.31,.04,.193),shade(fabric,.85))
        block((0,-.322,.929),(.321,.03,.027),WHITE)
    else:
        for j in range(4):disc((.084,-.258,.801+.156*j),.031,.046,GOLD,10)
        tube((.305,-.179,1.406),(-.301,-.292,.761),.045,PLANK,8)
        block((-.29,-.264,.72),(.307,.169,.298),WOOD)
        disc((-.29,-.371,.717),.031,.032,GOLD)
    for s in [-1,1]:
        l=(s*.356,-.023,1.256)
        r=(s*.496,-.048,.943)
        oval(l,(.154,.198,.176),coat,10,7)
        tube(l,r,.142,coat,12,.111,True)
        tube(r,(s*.469,-.137,.782),.12,fabric,10,.132)
        oval((s*.467,-.161,.735),(.111,.134,.139),skin,10,6)
    lathe((0,-.005,1.393),[(0,.25,.197),(.036,.262,.248),(.124,.24,.212)],'e05d33' if i in [1,3] else WHITE,14)
    # Face, fringe and glints.
    hair=shade_h
    oval((0,.055,2.017),(.512,.455,.552),hair,20,11)
    if i in [0,2]:
        for s in [-1,1]:
            oval((s*.412,.09,1.816),(.158,.268,.317),hair,11,6)
    oval((0,-.065,1.978),(.457,.438,.509),skin,23,13)
    for s in [-1,1]:
        oval((s*.442,-.101,1.951),(.086,.089,.136),skin)
        oval((s*.188,-.465,1.972),(.047,.035,.080),INK,12,8)
        oval((s*.19-.013,-.495,2.004),.015,WHITE,8,5)
        oval((s*.274,-.395,1.855),(.078,.022,.042),'ef8d72',10,6,(0,0,s*.49))
        tube((s*.106,-.462,2.115),(s*.229,-.418,2.131),.012,hair,6)
    oval((0,-.496,1.897),(.031,.022,.021),'e79267')
    cord([(-.088,-.46,1.814),(-.024,-.48,1.786),(.042,-.473,1.794),(.086,-.463,1.819)],.012,'923f36',6)
    for j in range(7):
        xx=(j-3)*.121;z=2.332-.079*abs(j-3)/3+R(-.043,.034)
        oval((xx,-.379+abs(xx)*.369,z),(.129,.10,R(.161,.256)),hair,10,6,(.296,R(-.5,.51),0))
    if i==0:
        with local((0,.019,2.379),-.096,'Y'):
            cyl((0,0,-.01),.697,.062,'ecb547',29)
            cyl((0,0,.038),.677,.023,'ffde7d',29)
            lathe((0,0,.018),[(0,.491),(.202,.415),(.279,.317),(.319,.218),(.329,.038)],'f9ca65',24)
            cyl((0,.0,.062),.5,.096,'cf4b28',24,.47)
            disc((.31,-.41,.112),.073,.06,WHITE)
            disc((.31,-.474,.112),.035,.03,GOLD)
    if i==1:
        oval((.174,.147,2.538),(.27,.22,.236),hair,16,8)
        hoop((.159,.094,2.522),.206,.032,RED)
        for s in [-1,1]:
            hoop((s*.196,-.513,1.991),.139,.017,'75412d',19,True)
        tube((-.057,-.523,1.991),(.057,-.523,1.991),.015,'75412d')
        for j in range(3):oval((-.39+j*.084,-.371,2.269+j*.074),(.096,.055,.037),WHITE)
        disc((-.299,-.405,2.345),.072,.069,GOLD,10)
    if i==2:
        with local((-.041,.023,2.464),-.167,'Y'):
            oval((0,0,.012),(.56,.497,.18),RED,20,8)
            oval((-.127,.028,.137),(.441,.394,.112),'e95527',20,7)
            cyl((-.12,.03,.22),.045,.058,GOLD)
        for s in [-1,1]:
            for j in range(3):
                oval((s*(.394+.037*j),-.10,1.701-j*.128),(.104,.121,.127),hair,11,6)
            oval((s*.493,-.104,1.311),(.123,.137,.071),GOLD)
    if i==3:
        lathe((0,.033,2.332),[(0,.482,.427),(.158,.509,.464),(.231,.582,.473),(.313,.441,.379),(.352,.002,.002)],'2e4964',19)
        cyl((0,0,2.385),.509,.029,GOLD,19)
        oval((0,-.264,2.331),(.479,.387,.037),INK,18,7)
        disc((0,-.492,2.478),.085,.056,GOLD)
        disc((0,-.555,2.478),.04,.043,WHITE)
        for s in [-1,1]:oval((s*.095,-.45,1.808),(.112,.045,.038),hair,10,6,(0,s*.183,0))

for i,x in enumerate(places):
    start("Guest"+str(i),locals_,(x,.19,.009))
    person(i)
    B.finish()
    start("Stall"+str(i),market,(x,0,0))
    # A wooden serving table framing each visitor.
    for s in [-1,1]:
        block((s*1.402,-.894,.364),(.169,.459,.806),DARK)
        block((s*1.434,-.908,.485),(.191,.503,.11),PLANK)
    block((0,-.846,.342),(3.007,.32,.659),WOOD)
    for j in range(13):
        block(((j-6)*.232,-1.043,.344),(.224,.083,.56),pick(['ab673b','bf743c','c48052']))
    block((0,-.893,.684),(3.284,.806,.147),'e6ae61')
    block((0,-1.301,.712),(3.302,.067,.058),'fee2aa')
    for j in range(9):
        col=WHITE if j%2 else [RED,TEAL,'d78c39','375875'][i]
        xx=(j-4)*.357
        block((xx,-1.324,.538),(.356,.071,.168),col)
        disc((xx,-1.299,.45),.177,.082,col,12)
    for s in [-1,1]:
        with local((s*1.167,-.884,.753)):
            if (s>0)==(i%2==0):
                lathe((0,0,0),[(0,.105),(.303,.21),(.348,.23),(.399,.203)],pick([WOOD,TEAL,RED]),10,False)
                for j in range(14):
                    a,b=R(-.166,.159),R(-.158,.173)
                    oval((a*1.23,b,.501),.101,pick(['3a9647','75c942','21735d']))
                    if j<5:disc((a*1.33,b-.022,.565+j*.024),.096,.045,pick([WHITE,GOLD,'f6664f']),7)
            else:
                block((0,0,.104),(.524,.514,.213),PLANK)
                for j in range(3):block((0,-.277,.058+.072*j),(.533,.062,.068),shade('d2924f',R(.91,1.1)))
                for j in range(8):
                    a,b=R(-.165,.143),R(-.132,.155)
                    oval((a,b,.31+j*.021),(.131,.127,.119),pick(['de3921','ff9930','ffd439']))
    B.finish()

for i,c in enumerate(['e78b1d','258298','c64332']):
    start(["SunPass","SeaPass","VoidPass"][i],tickets,(-2.8+2.8*i,-1.04,.803))
    with local((0,0,.316),-.083,'X'):
        block((0,0,0),(1.054,.076,.576),c)
        block((0,-.047,0),(.987,.051,.516),WHITE)
        block((0,-.083,0),(.936,.022,.451),c)
        for s in [-1,1]:
            disc((s*.457,-.105,.0),.033,.051,WHITE,8)
        if i==0:
            disc((0,-.111,0),.114,.046,'fff6bc')
            for a,b in ring(10):tube((a*.144,-.142,b*.144),(a*.18,-.142,b*.18),.011,WHITE,5)
        elif i==1:
            for z in [-.05,-.107]:
                cord([(k*.067,-.124,z+.021*sin(k*1.7)) for k in range(-4,5)],.012,WHITE,6)
            B.add([(-.084,-.123,.016),(.019,-.123,.172),(.019,-.123,.016)],[(0,1,2)],WHITE)
            B.add([(.041,-.123,.019),(.041,-.123,.144),(.151,-.123,.015)],[(0,1,2)],CHALK)
        else:
            for s in [-1,1]:tube((s*.143,-.13,-.143),(-s*.143,-.13,.143),.034,WHITE,8)
    B.finish()

# Separate the two setups in the saved .blend. Exported nodes are re-positioned
# individually when brought to the same pier in Godot.
for col in [rail,items]:
    for ob in col.objects:ob.location.y+=10
data=bpy.data.cameras.new("Survey")
camera=bpy.data.objects.new("Survey",data)
scene.collection.objects.link(camera)
scene.camera=camera
camera.location=(3,-16.4,8.12)
camera.rotation_euler=(V((0,4,1.0))-camera.location).to_track_quat('-Z','Y').to_euler()
data.lens=39.
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            view=area.spaces.active
            view.region_3d.view_perspective="CAMERA"
            view.overlay.show_overlays=False
            view.shading.color_type='VERTEX'
            view.shading.show_cavity=True
            view.shading.show_shadows=True
bpy.context.view_layer.update()
print('TABLEAU',len(objects),sum(len(o.data.vertices) for o in objects.values()),flush=True)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art/Freight.blend'),compress=True)
for col in [rail,items]:
    for ob in col.objects:ob.location.y-=10
bpy.ops.object.select_all(action='DESELECT')
for o in objects.values():o.select_set(True)
bpy.context.view_layer.update()
export_glb("freight")
