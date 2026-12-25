"""Distant views of shops and vehicles with their original pivots.
Preserve roofs, signs, wheel spacing and bright patches. The carp uses
the same silk shader, sections, bridle and leading edge as the full sail.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
import skyfish as fish
import facades
from struct import pack

facades.SIZE=1024
facades.HEIGHT=512
facades.PAD=4
shops={}
parts={
    'SmallSoda':('props/seltzer',('Spritz','SpritzWorks')),
    'SmallTheatre':('props/magiclantern',('PepperCart','WonderShow')),
    'SmallFlorist':('props/petals',('CoralShop',)),
    'SmallTram':('town/kite',('Kite','Kitechair')),
    'SmallBench':('props/planish',('Tinbench',))
}

def panel(o,p,u,v,d=17,b=29,r=.638,outline=None):
    facades.plane(o,V(p),V(u),V(v),d,b,r,outline)

def bake():
    columns={k:[] for k in parts}
    facades.atlas.collect(columns)
    with (facades.OUTPUT/'counters.bin').open('wb') as fp:
        fp.write(pack('<iii',facades.SIZE,facades.PAD,len(parts)))
        for key,(path,keys) in parts.items():
            with bpy.data.libraries.load(str(ART/(path+'.blend')),link=False) as (a,b):
                b.objects=[n for n in a.objects if n.split('_')[0] in keys]
            pieces=[p for p in b.objects if p and p.type=='MESH']
            facades.export(fp,pieces,columns[key])
            for obj in pieces:bpy.data.objects.remove(obj)
            shops[key].done()

def awning(m,n,width,profile,red,white):
    pitch=width/n
    for i in range(n):
        row=[]
        x=-.5*width+i*pitch
        for y,z in profile:
            row.append([(x,y,z),(x+pitch,y,z)])
        m.cloth(row,red if i%2==0 else white,reverse=True)

def soda():
    o=Object("SmallSoda")
    m=o.Front.paint(.0)
    m.box((0.,0.,-8.),(260.,131.,20.),'79462a')
    m.box((0,0,47),(222,93,61),'208884')
    m.box((0,0,20),(222,96,5),dark)
    m.box((0,0,81),(245,112,9),honey)
    for s in [-1.,1.]:
        for x in [-58.,66.]:
            rings=[]
            for y,radius,color in [(s*46.,29.,'6d341c'),(s*55.,29.,'5d3227'),(s*55.,22.,'a76736'),(s*46.,22.,'633221')]:
                r=[m.pt((x+radius*cos(a*TAU/10.),y,32.+radius*sin(a*TAU/10.)),color) for a in range(10)]
                if rings:m.bridge(rings[-1],r,True,s<0)
                rings.append(r)
        for y in [-36.,38.]:
            m.box((113.*s,y,154.),(6.,6.,146.),pine)
        m.box((75.*s,0.,122.),(29.,29.,60.),'86c6bb')
        m.box((75.*s,0.,153.),(32.,32.,9.),straw)
    m.box((0.,.0,93.),(180.,43.,16.),'114754')
    m.box((0.,7.,128.),(115.,14.,72.),jade)
    for i in range(4):
        m.box((28.*(i-1.5),-4.,127.),(19.,18.,61.),[lemon,'fbe894',cream,coral][i])
    m.box((0.,-40.,221.),(238.,89.,9.),'ba3e24')
    for s in [-1.,1.]:
        m.line((s*102.,-41.,83.),(s*143.,-42.,88.),3.,oak,4)
        m.line((s*143.,-42.,88.),(s*154.,-41.,101.),2.6,straw,4)
    for s in [-1.,1.]:
        panel(o,(-111.*s,-47.*s,17.),(222.*s,0.,0.),(0.,0.,60.),18.,17.)
        panel(o,(112.*s,-43.*s,17.),(0.,86.*s,0.),(0.,0.,60.),11.,13.,.447)
        panel(o,(59.*s,-15.,95.),(32.*s,0.,0.),(0.,0.,65.),14.,27.)
    panel(o,(-58.,-14.1,96.),(116.,0.,0.),(0.,0.,72.),18.,31.)
    panel(o,(-119.,-55.,85.9),(238.,0.,0.),(0.,109.,0.),7.,19.,.439)
    awning(m,15,289.,[(-82.,211.),(-82.,227.),(-42.,247.),(.0,254.),(42.,246.),(81.,227.),(81.,213.)],
           'dd4233','fff0c7')
    shops[o.name]=o

def theatre():
    o=Object('SmallTheatre')
    m=o.Front.paint(.0)
    sea='17616b'
    m.box((-4.,10.,49.),(204.,49.,76.),sea)
    for s in [-1.,1.]:
        x=-4.+106.*s
        m.line((x-3.,11.,33.),(x+3.,11.,33.),32.,'684131',10)
        m.box((x-24.*s,-19.,12.),(8.,8.,24.),umber)
        m.box((x-9.*s,-15.,47.),(9.,9.,72.),oak)
        m.line((x-11.*s,21.,52.),(x-11.*s,73.,65.),3.,honey,4)
    for h in (18.,80.,89.):
        m.box((-4.,7.,h),(220.,62.,5.),straw if h>76 else honey)
    m.box((-4.,36.,132.),(218.,7.,88.),sea)
    m.box((-25.,9.,132.),(152.,43.,82.),'8b2730')
    for s in [-1.,1.]:
        m.box((-25.+80.*s,6.,132.),(12.,60.,82.),sea)
        m.box((-25.+80.*s,-23.,132.),(10.,8.,76.),cedar)
    panel(o,(-105.,-19.,92.),(160.,0.,0.),(0.,0.,81.),20.,49.,.836)
    for j in range(11):
        m.box((-25.+(j-5)*13.,-18.,132.),(5.,4.,79.),'be3229')
    m.box((-25.,6.,175.),(178.,62.,7.),'d4993e')
    m.box((-25.,9.,180.),(162.,49.,7.),sea)
    m.box((-25.,-18.,186.),(63.,4.,14.),'b34130')
    for s in [-1.,1.]:
        panel(o,(-4.-101.*s,-26.5*s+9.,13.),(202.*s,0.,0.),(0.,0.,67.),28.,26.,.718)
    panel(o,(-114.,-26.1,80.),(220.,0.,0.),(0.,0.,14.),13.,28.)
    panel(o,(-113.,-25.,170.),(176.,0.,0.),(0.,0.,33.),14.,27.,.89,[(0.,0.),(1.,0.),(1.,.373),(.74,.429),(.592,.677),(.548,.998),(.463,.998),(.414,.677),(.193,.405),(.0,.364)])
    m.box((82.,9.,129.),(39.,52.,87.),sea)
    m.box((82.,-17.,128.),(39.,5.,79.),'102741')
    for z,r in [(148.,14.),(104.,12.),(122.,10.)]:
        m.line((80.,-19.,z),(80.,-23.,z),r,straw if z>140. else honey,8)
        m.line((80.,-23.,z),(80.,-24.,z),r*.56,oak,8)
        m.line((80.,-24.,z),(80.,-25.,z),r*.227,straw,5)
    shops[o.name]=o

def florist():
    o=Object('SmallFlorist')
    m=o.Front.paint(.0)
    m.box((0.,-81.,-12.),(264.,147.,31.),oak)
    m.box((0.,-118.,40.),(202.,29.,69.),'236b60')
    for x in [-99.,99.]:
        m.box((x,-87.,40.),(9.,31.,72.),jade)
    panel(o,(-101.,-135.,5.),(202.,0.,0.),(0.,0.,72.),15.,24.,.642)
    panel(o,(-119.,-140.,83.7),(238.,0.,0.),(0.,86.,0.),10.,24.,.532)
    m.box((0.,-99.,79.),(239.,85.,9.),'ce854b')
    for i,x in enumerate([-107.,-92.,89.,111.]):
        y=-122. if i in (0,3) else -81.
        m.box((x,y,98.),(27.,23.,33.),[cedar,jade,cream,blue][i])
        tone=[lemon,'fff0ce',coral,'9572cb'][i]
        m.orb((x,y,128.),(25.,21.,22.),'418351',5,3)
        m.orb((x,y-4.,143.),(23.,18.,16.),tone,6,3)
        outline=[(.06,.13),(.38,.0),(.82,.087),(1.,.46),(.833,.86),(.487,1.),(.109,.79),(.0,.437)]
        panel(o,(x-19.,y-8.,108.),(39.,0.,0.),(0.,21.,34.),19.,31.,1.17,outline)
        panel(o,(x-18.,y-32.,140.),(37.,0.,0.),(0.,33.,28.),9.,48.,1.117,outline)
    m.box((0.,-77.,98.),(152.,33.,27.),'4a8347')
    panel(o,(-76.,-97.,84.),(152.,0.,0.),(0.,0.,33.),7.,52.,.798)
    panel(o,(-76.,-98.,112.),(152.,0.,0.),(0.,38.,0.),29.,52.,.798)
    for s in [-1.,1.]:
        y=-139.
        x=s*92.
        m.rings([(2.,13.,12.,x,y),(31.,19.,17.,x,y)],ceramic[3] if s<0 else jade,7)
        m.orb((x,y,43.),(20.,18.,17.),'406d48',6,3)
        panel(o,(x-19.,y-25.,44.),(38.,0.,0.),(0.,32.,20.),21.,42.,1.07,outline)
    for s in [-1.,1.]:
        m.line((121.*s,-19.,272.),(121.*s,-171.,232.),3.,oak,4)
    m.line((-124.,-166.,227.),(-118.,-166.,227.),31.,jade,9)
    m.box((0.,-179.,237.),(147.,6.,34.),'276d63')
    awning(m,13,291.,[(-21.,286.),(-96.,250.),(-172.,234.),(-172.,216.)],'ed6755','ffefd0')
    shops[o.name]=o

def bench():
    o=Object('SmallBench')
    m=o.Front.paint(.0)
    m.box((0.,-56.,76.),(114.,55.,12.),honey)
    panel(o,(-56.,-83.,82.61),(113.,0.,0.),(0.,54.,0.),12.,13.,1.27)
    for s in [-1.,1.]:
        for t in [-1.,1.]:
            m.box((s*45.,-56.+17.*t,36.),(8.,8.,75.),oak)
        m.box((s*42.,-56.,22.),(16.,48.,6.),umber)
    m.box((0.,-56.,20.),(98.,44.,6.),cedar)
    m.box((0.,-56.,39.),(81.,31.,34.),'d89c62')
    for s in [-1.,1.]:
        panel(o,(-41.*s,-56.-17.*s,22.),(82.*s,0.,0.),(0.,0.,30.),14.,47.,1.17)
    m.box((-48.,-76.,126.),(5.,6.,136.),oak)
    m.box((0.,-56.,64.),(96.,45.,16.),'288684')
    for s in [-1.,1.]:
        panel(o,(-50.*s,-56.-23.*s,55.),(100.*s,0.,0.),(0.,0.,19.),13.,19.,1.107)
        panel(o,(-48.*s,-56.-25.*s,17.),(96.*s,0.,0.),(0.,0.,11.),10.,18.,1.099)
    m.box((-37.,-76.,185.),(33.,7.,6.),honey)
    m.box((-26.,-76.,164.),(14.,13.,24.),straw)
    m.box((21.,-54.,84.),(43.,39.,5.),umber)
    panel(o,(.0,-72.,87.1),(42.,0.,0.),(0.,36.,0.),16.,14.,1.4)
    m.box((-40.,-67.,91.),(14.,16.,19.),oak)
    m.line((-45.,-66.,92.),(-46.,-68.,114.),3.,straw,4)
    m.line((4.,-83.,84.),(48.,-82.,84.),3.,jade,5)
    m.box((-10.,-53.,87.),(22.,18.,19.),'515568')
    m.orb((-10.,-52.,98.),(19.,15.4,5.),'d27942',7,3)
    shops[o.name]=o

def car():
    o=Object("SmallTram")
    m=o.Front.paint(.0)
    ink='304454'
    red='d7492d'
    m.box((0.,.0,45.),(476.,184.,16.),ink)
    m.box((.0,.0,52.),(471.,189.,6.),straw)
    m.box((0.,87.,72.),(219.,8.,43.),red)
    m.box((0.,.0,96.),(122.,26.,37.),'974830')
    for s in [-1.,1.]:
        x=164.*s
        m.box((x,0.,90.),(134.,182.,79.),red)
        m.box((x,0.,119.),(136.,184.,6.),straw)
        m.box((x,0.,136.),(135.,184.,20.),milk)
        m.box((x,0.,237.),(144.,192.,17.),'265e5a')
        m.box((x,0.,248.),(149.,201.,11.),'92251e')
        top=[(-103.,241.),(-83.,252.),(-52.,263.),(0.,269.),(52.,263.),(83.,252.),(103.,241.)]
        m.cloth([[(x-76.,y,z),(x+76.,y,z)] for y,z in top],red,reverse=True)
        m.box((x,0.,143.),(116.,157.,21.),jade)
        m.box((x-41.*s,0.,159.),(31.,113.,36.),'2a6d68')
        m.box((x-41.*s,0.,177.),(37.,113.,5.),honey)
        m.box((x+56.*s,0.,195.),(9.,168.,4.),pine)
        m.box((x,0.,320.),(6.,45.,6.),oak)
        m.orb((x,0.,328.),(7.,8.,8.),straw,8,4)
        for side in [-1.,1.]:
            panel(o,(x-67.*side,-95.*side,53.),(134.*side,0.,0.),(0.,0.,93.),19.,27.)
            panel(o,(x+69.*side,-90.*side,53.),(0.,180.*side,0.),(0.,0.,89.),16.,31.)
            for edge in [-1.,1.]:
                m.box((x+edge*56.,side*81.,183.),(14.,13.,90.),pine)
            m.line((222.*s,61.*side,94.),(237.*s,61.*side,94.),13.,cream,6)
            m.line((s*146.,side*48.,22.),(s*146.,side*65.,22.),21.,ink,8)
            m.box((x+60.*s,side*27.,186.),(6.,6.,81.),pine)
        m.box((x+78.*s,.0,241.),(12.,99.,28.),pine)
        m.box((x,0.,277.),(32.,34.,42.),pine)
        m.box((x,0.,308.),(7.,7.,34.),steel)
    shops[o.name]=o

def kite():
    o=Object("SmallCarp")
    m=o.Silk
    for j,y in enumerate((-51.,-41.,-26.,-6.,21.,44.,61.,72.)):
        row=[]
        for i in range(10):
            a=i*TAU/10.
            color=[fish.cherry,fish.scarlet,fish.punch,fish.scarlet,fish.punch,fish.amber,fish.jade,fish.jade][j]
            if cos(a)<-.36 and j<6:color=fish.cream
            row.append(m.pt(fish.sheet(y,a),color))
        if j:m.bridge(old,row)
        old=row
    for s in (-1.,1.):
        m.orb((s*20.4,-27.,41.),(2.7,9.,9.),fish.cloud,6,3)
        m.orb((s*22.,-29.,41.),(2.6,6.8,6.8),fish.plum,6,3)
        m.paint(.246)
        for i,k in enumerate((.0,.083,.262,.51,.741,.879,.982,.999)):
            row=[]
            for t in (.0,.38,.77,1.):
                color=fish.punch if t<.713 else fish.cherry
                if k>.731:color=fish.amber
                if k>.847:color=fish.jade
                if k<.092 or k>.982:color=fish.cream
                row.append(m.pt(fish.foil(s,k,t),color))
            if i:m.bridge(old,row,False,s>0)
            old=row
        for wing in [False,True]:
            m.paint(.432 if wing else .61)
            anchor=fish.foil(s,.938,.926) if wing else fish.sheet(70.82,s*1.418,.092)
            length=98.+s*7.93 if wing else 164.-s*11.27
            width=2.763 if wing else 3.748
            for j in range(12):
                t=j/11.
                p=anchor+V((s*(13.15*t+3.61*t*sin(8.7*t)),(length+7.31)*t,-8.1*t))
                a=.683*s+.677*sin(4.667*t+.28*s)
                color=fish.jade if wing else fish.scarlet if s<0 else fish.amber
                if not j%4:color=fish.cream
                across=V((cos(a),0.,sin(a)))*width
                row=[m.pt(p-across,color),m.pt(p+across,color)]
                if j:m.bridge(old,row,False)
                old=row
        m.paint()
    for center,contour in [((0.,54.),[(-23.,53.),(-6.,70.),(9.,66.),(28.,51.)]),
                           ((67.,35.),[(57.,40.),(101.,60.),(87.,34.),(104.,6.),(60.,23.)])]:
        a=m.pt((0.,*center),fish.jade)
        outline=[m.pt((0.,*p),fish.amber if i%2 else fish.cherry) for i,p in enumerate(contour)]
        for b,c in zip(outline,outline[1:]):m.face(a,b,c)
    o.done()

if __name__=='__main__':
    begin()
    soda()
    theatre()
    bench()
    florist()
    car()
    kite()
    bake()
    finish("town/miniatures")
