"""Long views of the harbour. Keep real gables, gutters, chimney stacks,
counter and clock brackets. Bake the joinery from the matching full-size
Blender collection onto the sloped planes, without any camera billboards.
Input to facades.cpp is in centimetres, Z up.
"""
import sys
from pathlib import Path
from struct import pack
from array import array
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

LAYOUTS=[('Coral',550,471,437,191,35),('Fern',518,415,289,189,35),
         ('Blue',497,481,414,162,35),('Rose',557,469,312,166,35),
         ('Mill',633,553,424,246,35)]
ALL=[v[0] for v in LAYOUTS]+['Bakery']
OUTPUT=ART.parent/'build'
SIZE=2048
HEIGHT=SIZE//2
PAD=5
class Atlas:
    x=y=row=0
    def __init__(self):
        self.panels=[]
    def take(self,w,h):
        if self.x+w+2*PAD>SIZE:
            self.y+=self.row
            self.x=self.row=0
        if self.y+h+2*PAD>HEIGHT:
            raise RuntimeError("Facade atlas overflow: %d, %d, %d"%(self.y,w,h))
        pos=(self.x+PAD,self.y+PAD)
        self.x+=w+2*PAD
        self.row=max(self.row,h+2*PAD)
        return pos
    def collect(self,columns):
        # Taller walls at the top, thin planks of the counter at bottom.
        for p in sorted(self.panels,key=lambda a:-a[1]):
            w,h,c,u,v,near,back,name,m,mapping=p
            x,y=self.take(w,h)
            columns[name].append((x,y,w,h,c,u,v,near,back))
            for model,i,a,b in mapping:
                model.uv[i]=((x+a*w)/SIZE,1.-(y+(1.-b)*h)/HEIGHT)
        print('Atlas extent',self.y+self.row,'of',HEIGHT,len(self.panels),'planes')
atlas=Atlas()
objects={}
def plane(o,c,u,v,depth=65,back=100,rate=.332,profile=None):
    m=o.Front
    n=len(m.v)
    w,h=max(8,round(u.length*rate)),max(8,round(v.length*rate))
    if profile is None:profile=[(0,0),(1,0),(1,1),(0,1)]
    mapping=[]
    for a,b in profile:
        i=m.paint(1.).pt(c+u*a+v*b,milk)
        mapping.append((m,i,a,b))
    m.close([i for _,i,a,b in mapping])
    m.paint(.0)
    atlas.panels.append((w,h,c,u,v,depth,back,o.name,m,mapping))
def wall(o,pos,w,d,h,g,over=35,roof_depth=0,east=False):
    a,b=w*.5,d*.5
    m=o.Front.paint(.0)
    tall=h+g
    bottom=-39.
    base=pos+Z*bottom
    at=(h-bottom)/(tall-bottom)
    profile=[(0,0),(1,0),(1,at),(.5,1.),(0,at)]
    gap=5.13
    plane(o,base-X*(a+gap)-Y*(b+gap),X*(w+2*gap),Z*(tall-bottom),98 if o.name=='Mill' else 78,105,profile=profile)
    plane(o,base+X*(a+gap)+Y*(b+gap),-X*(w+2*gap),Z*(tall-bottom),46,80,profile=profile)
    for s in (-1,1):
        start=base+X*(a+gap)*s-Y*(b+gap)*s
        y=Y*(d+2*gap)*s
        plane(o,start,y,Z*(h-bottom),51,84,.289)
    if east:
        # Separate front for the recessed bakery stall. The hutch and the
        # individual pastries remain animated and in front of this plane.
        m.box(pos+V((.0,-270.,43.)),(w,142.,98.),pine)
        m.box(pos+V((.0,-330.,91.)),(w,119.,12.),honey)
        m.box(pos+V((.0,-276.,317.)),(w,122.,120.),cream)
        plane(o,pos+V((-a,-351.,-41.)),X*w,Z*132.,18,29,.262)
        plane(o,pos+V((-a,-361.,245.)),X*w,Z*(tall-245.),27,152,.373,
              [(0,0),(1,0),(1,(h-245.)/(tall-245.)),(.5,1.),(0,(h-245.)/(tall-245.))])
        for s in (-1,1):
            m.box(pos+V((s*177,-271,188)),(23,141,376),cream)
            m.box(pos+V((s*173,-342,176)),(21,18,352),oak)
        plane(o,pos+V((-161.,-244.,96.)),X*322.,Z*154.,73.,48.,.315)
    # A shallow return at each gable. The wide shadow under the tiles
    # remains visible to a traveller coming over the ridge.
    rz=15.5
    ext=a+over+7.
    length=(roof_depth or d)+1.84*over
    for s in (-1,1):
        apex=pos+V((0,-s*length*.5,tall+rz/cos(atan2(g,a))))
        down=V((s*ext,0,-ext*g/a))
        along=V((0,s*length,0))
        plane(o,apex,down,along,14.,51.,.32)
        points=[apex,apex+along,apex+along+down,apex+down]
        m.close([m.pt(p-Z*18.,umber) for p in points])
        for j in (1,2,3):
            k=(j+1)%4
            q=points[j]
            r=points[k]
            m.close([m.pt(p,color) for p,color in [(q,honey),(r,honey),(r-Z*19.,oak),(q-Z*19.,oak)]])
        for q in [apex,apex+along]:
            timber(m,q-Z*9.13,q+down-Z*9.13,15.,8.6,cedar)
    m.box(pos+V((0,0,tall+20.)),(25.,length+9.,16.),'985132' if o.name not in ('Blue','Fern') else '366473')
    m.box(pos+V((0,0,-42.)),(w+9,d+9,16),mortar)
def chimney_top(o,x,y,top,w=69):
    m=o.Front
    m.box((x,y,top-91),(w,w*.81,182.),'b95e3a')
    m.box((x,y,top-8),(w*1.2,w*.972,15.),cream)
    m.box((x,y,top+3.9),(w*1.11,w*.9,11.),'91412b')
    for i in [-1,1]:
        xx=x+i*w*.238
        m.line((xx,y,top+8),(xx,y,top+33),16.,'9c492b',6)
        points=[m.pt((xx+15*cos(t*pi/3),y+15*sin(t*pi/3),top+34),dark) for t in range(6)]
        m.close(points)
def neighbourhood():
    for name,w,d,h,g,over in LAYOUTS:
        o=objects[name]=Object(name)
        wall(o,O,w,d,h,g,over)
        if name=='Mill':
            chimney_top(o,-187,39,645,71)
            m=o.Front
            m.box((0,-346,585),(18,157,20),oak)
            m.line((-5,-397,583),(-5,-397,326),2.75,straw,5)
            m.box((131,-308,98),(158,76,12),honey)
            m.line((298,2,174),(556,2,174),23.,oak,8)
            m.box((-255,-352,34),(64,62,68),cedar)
            m.line((251,-349,0),(251,-349,87),38.,oak,7)
        else:
            chimney_top(o,-w*.239,d*.19,h+g*.22+210)
            if name!='Rose':
                x,y=-w*.23-106,-d*.5-34
                o.Front.line((x,y,-1),(x,y,44),21.,'b45b32',7)
                o.Front.line((x,y,41),(x,y,58),19.,'688952',6)
    o=objects['Bakery']=Object('Bakery')
    wall(o,V((-173.,.0,.0)),546.,616.,474.,243.,40.)
    chimney_top(o,-296,102,766,88)
    wall(o,V((259.,-6.,.0)),366.,445.,374.,161.,33.,549.,True)
    m=o.Front
    m.line((-173,-238,718),(-173,-238,811),4.1,steel,5)
    m.line((-216,-238,786),(-127,-238,786),4.3,straw,5)
    m.box((-127,-238,786),(21.,6.,22.),straw)
    # The hand-painted sign uses the same location as the dynamic lettering.
    m.box((259,-371,312),(320,6.,56),pine)
    for s in (-1,1): m.box((259,-375,312+s*24),(310,2.,1.3),cream)
def knop(m,p,r,color,n=5):
    if isinstance(r,(float,int)):r=(r,r,r)
    p=V(p)
    top=m.pt(p+Z*r[2],shade(color,1.1))
    bottom=m.pt(p-Z*r[2],shade(color,.81))
    ring=[]
    for k in range(n):
        a=2*pi*k/n
        ring.append(m.pt(p+X*(cos(a)*r[0])+Y*(sin(a)*r[1]),color))
    for i in range(n):
        m.face(ring[i-1],ring[i],top)
        m.face(ring[i],ring[i-1],bottom)
def detailing(o):
    """Raised stonework. Windows, lintels, sills and the carved doors
    use the exact swatches they cover on the main wall. This way they
    can simplify at a distance without changing the shape of the glass."""
    walls=[p for p in atlas.panels if p[7]==o.name and p[4].z>0]
    m=o.Trim.paint(0.)
    def facade(n):
        c,u,v=walls[n][2:5]
        for_axis=u.normalized()
        normal=for_axis.cross(Z)
        middle=c+u*.5-Z*c.z
        def pt(x,z,d):return middle+for_axis*x+normal*d+Z*z
        def mount(points,near,color,bottom=-1.):
            # A thin profile extruded in front of the original mesh.
            ll=[]
            for x,z in points:
                i=m.paint(1.).pt(pt(x,z,near),milk)
                walls[n][9].append((m,i,.5+x/u.length,(z-c.z)/v.z))
                ll.append(i)
            m.close(ll)
            m.paint(.0)
            for p,(x,z) in enumerate(points):
                xx,zz=points[(p+1)%len(points)]
                col=color if xx>=x else shade(color,1.16)
                m.close([m.pt(q,col) for q in [pt(x,z,bottom),pt(xx,zz,bottom),pt(xx,zz,near),pt(x,z,near)]])
        def block(x,z,w,h,l,col,bottom=-1.):
            mount([(x-w*.5,z),(x+w*.5,z),(x+w*.5,z+h),(x-w*.5,z+h)],l,col,bottom)
        def archway(x,z,w,h,top,l,col):
            p=[(x-w*.5,z),(x+w*.5,z)]
            p+=[(x+.5*w*cos(t*pi/10),z+h+top*sin(t*pi/10)) for t in range(11)]
            mount(p,l,col)
        def window(x,z,w,h,flowers=False,curve=False):
            if curve: archway(x,z-4,w+12,h+4,.39*w+8,12.,pine)
            else:
                block(x,z-6,w+10,h+12,12.,cream)
                block(x,z+h+6,w+28,16,19.,honey)
            if flowers:
                block(x,z-27,w+16,29,45.,wood)
                block(x,z+1,w+21,6,48.,honey)
                for i in range(6):
                    z0=z+10.+6.*cos(3.7*i)
                    a=x+(i-2.5)*w*.168
                    knop(m,pt(a,z0,31.),(15,13,15.),leaves[i%3],5)
                    knop(m,pt(a+1.6,z0+6,41.),7.23,[coral,milk,lemon][(i+1)%3],5)
            else: block(x,z-14,w+29,11,22.,'ebd8b2')
        def door(x,w=115,h=175):
            archway(x,4.,w+29,h-4.,.5*w+13.,21.,oak)
            block(x,0,w+38,11,56.,mortar)
            block(x,0,w+59,5,82.,mortar)
            knop(m,pt(x+w*.5-13.6,h*.49,29.),6.4,straw,7)
        def ledge(x,z,w,l=15):
            block(x,z-.5*l,w,l,11.,oak)
        return window,door,ledge,pt
    if o.name=='Bakery':
        window,door,ledge,pt=facade(0)
        door(84.,124,171)
        for x in [-108.,108.]:window(x,312,96,114,True)
        window(-140,82,142,117,True,True)
        ledge(0,265,559.,24)
        window,door,ledge,pt=facade(1)
        for x in [-108.,108.]:window(x,312,96,114)
        door(-92.)
        window(112,111,96,111,True)
        ledge(0,265,559.,24)
        for k in [2,3]:
            window,door,ledge,pt=facade(k)
            for x in [-184.,0.,184.]:
                window(x,309,71,108)
                if k==2: window(x,102,76,107,True)
            ledge(0,265,623.,24.)
        window,door,ledge,pt=facade(7)
        window(23.,106,105,121,True,True)
        # Drawers and horizontal returns of the shop counter.
        for z in [106,155,204]:
            m.box((259,-279,z),(285,63,6.),wood)
            m.box((259,-309,z+1.3),(288,6.,6.),honey)
        for x in [117,401]: m.box((x,-283,166),(9,68,167),honey)
        for s in [-1,1]:
            m.box((259+s*173,-357,21),(32,35,58),chestnut)
            m.box((259+s*174,-357,258),(35,32,21),wood)
            timber(m,(259+s*171,-357,228),(259+s*118,-361,273),12,11,cedar)
        m.box((259,-396,88),(361,8.,18),soft)
        m.box((259,-400.6,94),(358,1.4,3.9),cream)
        for x,y,r,h in [(-222,-365,21,34),(-185,-362,12,21),(31,-352,24,46),(-432,-349,26,37),(508,-299,25,44)]:
            bouquet_pot(m,x,y,r,h)
    elif o.name=='Mill':
        window,door,ledge,pt=facade(0)
        door(-115.,136.,163.)
        for x in [-148.,148.]: window(x,291,83,98,True)
        window(128.,92.,127,104)
        ledge(0,246,649,19)
        for k in [2,3]:
            window,door,ledge,pt=facade(k)
            ledge(0,237,572.,19.)
            for s in [-1,1]:
                window(s*192,287,69,93)
                if k==2:window(s*134,84,100,116,True)
    else:
        w,d,h=next(a[1:4] for a in LAYOUTS if a[0]==o.name)
        window,door,ledge,pt=facade(0)
        door(-w*.23,103,173)
        window(w*.211,94,103,110,o.name!='Rose')
        if h>364:
            ledge(0,271,w+7,16.)
            for sign in [-1,1]:window(sign*w*.229,313,82,92)
        window,door,ledge,pt=facade(1)
        for sign in [-1,1]:
            window(sign*w*.208,137.,89,107,sign<0)
            if h>364:window(sign*w*.237,323.,75.,83.,sign>0)
        for k in [2,3]:
            window,door,ledge,pt=facade(k)
            window(.0,107,91,98)
def bouquet_pot(m,x,y,r,h):
    m.rings([(0,r*.678,r*.678,x,y),(h,r,r,x,y)],'bb5e41',9)
    m.rings([(h*.89,r+3,r+3,x,y),(h+1,r+3,r+3,x,y)],'e37b48',9)
    knop(m,(x,y,h+7),(r*.911,r*.902,14),leaves[1],7)
    for j in range(8):
        t=2*pi*j/8
        a=x+cos(t)*r*.796
        b=y+sin(t)*r*.764
        z=h+13+7*cos(j*2.87)
        knop(m,(a,b,z),7.52,[coral,milk,lemon,'ff7b67'][j%4],5)

def gather():
    by_name={k:[] for k in ALL}
    for file in ['village','landmarks']:
        with bpy.data.libraries.load(str(ART/'town'/(file+'.blend')),link=False) as (a,b):
            b.objects=[n for n in a.objects if n.split('_')[0] in by_name]
        for obj in b.objects:
            if not obj or obj.type!='MESH':continue
            by_name[obj.name.split('_')[0]].append(obj)
    return by_name
def export(f,meshes,panels):
    # Flatten vertices and sRGB pigments with an extra flag for window light.
    vertices=array('f')
    faces=array('I')
    for actor in meshes:
        m=actor.data
        start=len(vertices)//7
        colour=m.color_attributes.active_color
        glazed=1. if actor.name.endswith(('_Glass','_Glow')) else .0
        for i,v in enumerate(m.vertices):
            q=(actor.matrix_world@v.co)*100.
            c=colour.data[i].color_srgb
            vertices.extend((*q,c[0],c[1],c[2],glazed))
        m.calc_loop_triangles()
        for tri in m.loop_triangles: faces.extend(start+i for i in tri.vertices)
    f.write(pack('<III',len(vertices)//7,len(faces)//3,len(panels)))
    assert len(faces)>0
    vertices.tofile(f)
    faces.tofile(f)
    for x,y,w,h,c,u,v,near,back in panels:
        f.write(pack('<4i11f',x,y,w,h,*c,*u,*v,near,back))

if __name__=="__main__":
    begin()
    data=gather()
    neighbourhood()
    for key in ALL: detailing(objects[key])
    columns={k:[] for k in ALL}
    atlas.collect(columns)
    with (OUTPUT/'walls.bin').open('wb') as f:
        f.write(pack('<iii',SIZE,PAD,len(ALL)))
        for name in ALL:
            export(f,data[name],columns[name])
            objects[name].done()
    finish('town/facades',save=False)
