"""Silhouette-preserving distant architecture.

Re-use the full buildings' plan, door, gable, chimney placement and colour
palette. Change the joinery operations so that a cornice needn't consist of
several hundred individual tiles when it is a few pixels wide.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
import village, landmarks

def wall(o,w,d,h,g,c='ffdfaa',base=54,attic=True):
    m=o.Frame
    m.box((0,0,(h-24)*.5),(w,d,h+24),c)
    if attic:
        for s in (-1,1):
            m.close([m.pt((x,s*d*.5,z),c) for x,z in [(-w*.5,h-.1),(w*.5,h-.1),(0,h+g)]],s>0)
    m.box((0,0,(base-29)*.5),(w+12,d+11,base+29),mortar)
    m.box((0,0,base+1),(w+18,d+17,5),'cf9b69')
    for s in (-1,1):
        for t in (-1,1):
            m.box((s*(w*.5-2),t*(d*.5-2),(h+base)*.5),(15,14.5,h-base),oak)
def roof(o,w,d,h,g,palette=None,full=False,over=35,include_beams=True):
    palette=palette or brick
    m=o.Frame
    slope=atan2(g,w*.5)
    length=(w*.5+over)/cos(slope)
    depth=d+over*1.84
    for s in (-1,1):
        with o.at((-s*(w*.5+over),0,h-over*tan(slope)),(0,-slope*s,0)):
            m.box((s*length*.5,0,4),(length+5,depth,13),umber)
            count=8 if full else 6
            for j in range(count):
                m.box((s*(j+.5)*length/count,0,12),(length/count+2.19,depth,7.4),choice(palette),rot=(0,s*.086,0))
            m.box((-s*3,0,4),(10,depth+8,17),oak)
            for t in (-1,1):
                m.box((s*length*.5,depth*.5*t,4),(length+9,11,24),honey)
    m.box((0,0,h+g+13),(31,depth+9,24),palette[0])
def window(o,x,y,z,w=92,h=121,frame=jade,shutters=True,flower=True,arched=False):
    m=o.Frame
    with o.at((x,y,z+h*.5),0.):
        m.box((0,-5,0),(w+15,12,h+15),frame)
        m.box((0,-12,0),(w-6,4,h-6),'365f69')
        m.box((0,-16,0),(w,5,5),milk)
        m.box((0,-16,0),(5,5,h),milk)
        m.box((0,-17,-h*.5),(w+32,24,10),honey)
        if shutters:
            for s in (-1,1):
                m.box(((w*.64+9)*s,-7,0),(w*.26,12,h+9),frame)
        if flower:
            m.box((0,-22,-h*.48),(w+7,23,16),ceramic[1])
            for i,c in enumerate((leaves[0],'eb7d6e',leaves[1],cream,leaves[2])):
                m.box(((i-2)*w*.19,-23,13-h*.48),(w*.21,17,rnd(10,21)),c)
def lantern(o,p,scale=1.):
    with o.at(p,0.,scale):
        m=o.Frame
        m.box((0,-23,-12),(27,27,37),steel)
        m.box((0,-24,-12),(28,28,30),lemon)
        m.box((0,-17,9),(31,47,9),dark)
def pot(o,p,w,h,c=None,plant=True,palette=None):
    with o.at(p):
        o.Frame.rings([(0,w*.7,w*.7),(h,w,w)],c or 'cd6031',7)
        if plant:
            o.Frame.orb((0,0,h*1.11),(w*1.41,w*1.41,h*.61),moss,6,3)
            o.Frame.orb((w*.24,-w*.42,h*1.52),(w*.74,w*.74,h*.36),(palette or blossom)[1],5,3)
def vine(o,p,q,layers=18,color=None):
    for j in range(7):
        v=V(p).lerp(V(q),j/6)
        o.Frame.orb(v,(rnd(9,17),10,rnd(14,23)),choice(leaves),4,3)
        if j==2 or j==4: o.Frame.orb(v-Y*11,(6,5,6),choice(color or blossom),4,2)
def chimney(o,p,width=87,rise=261):
    m=o.Frame
    with o.at(p):
        m.box((0,0,.5*rise),(width,width,rise),ceramic[1])
        m.box((0,0,rise),(width+24,width+24,22),cream)
        m.box((0,0,rise+21),(width,width,21),ceramic[2])
def bakesign(o,p,r=68):
    with o.at(p):
        o.Frame.line((0,11,0),(0,-9,0),r,umber,12)
        o.Frame.line((0,-9,0),(0,-11,0),r*.89,pine,12)
        o.Frame.orb((0,-13,0),(34,8,19),straw,8,4)
def door(o,p,w=115,h=175,panel=jade,trim=oak):
    m=o.Frame
    with o.at(p):
        m.box((0,-4,h*.5),(w+20,18,h),trim)
        m.box((0,-14,h*.5),(w,12,h),panel)
        m.box((0,-21,h*.661),(w*.76,6,h*.4),'315364')
        m.box((0,-25,h*.661),(6,6,h*.4),cream)
        m.box((0,-25,h*.661),(w*.76,6,6),cream)
        m.box((0,-12,7),(w+17,62,14),mortar)
        m.box((0,-9,h+9),(w+31,32,18),trim)
def bread(o,p,scale=1.,yaw=0.,kind='long',rich=True):
    o.Frame.orb(V(p)+Z*4,(14 if kind=='long' else 9,7.5,6.9),'ee9c37',7,4)
def barrel(o,p,scale=1.,color=wood,open_top=False):
    with o.at(p,0.,scale):
        o.Frame.rings([(0,27,27),(39,31,31),(78,26,26)],color,8)
def crate(o,p,scale=1.,yaw=0.,c=wood,filled=False):
    with o.at(p,yaw,scale):
        o.Frame.box((0,0,17),(62,46,34),c)
def coast():
    from shoreline import here, on, level, track, stove, patina, copper, forest, scarlet
    # End points and piers match the full track to within centimetres. One
    # continuous channel of colour takes the place of each series of boards.
    n=round(track.total/.57)
    step=track.total/n
    for section,i in enumerate(range(0,n,23)):
        o=Object("Coast"+str(section))
        m=o.Frame
        stop=min(i+23,n)
        def strip(d,h,d2,h2,c):
            row=None
            for j in [*range(i,stop,3),stop]:
                p=m.pt(here(j*step,d,h),c)
                q=m.pt(here(j*step,d2,h2),c)
                if row: m.face(row[0],p,q,row[1])
                row=(p,q)
        strip(107.,-7.,-107.,-7.,wood)
        strip(-92.,-59.,92.,-59.,umber)
        for side in (-1,1):
            def rim(d,h,h2,c):
                strip(side*d,h if side>0 else h2,side*d,h2 if side>0 else h,c)
            rim(107.,-26.,-7.,stove)
            rim(91.,-62.,-26.,patina)
            strip(56.*side+6.,-.7,56.*side-6.,-.7,steel)
            rim(103.,51.,59.,honey)
            for j in range(i,stop):
                if j%3: continue
                s=(j+.5)*step
                if side>0. and min(abs(s-k) for k in track.markers)<5.9: continue
                with on(o,s):
                    m.box((0.,-101.*side,19.),(9.,9.,75.),patina)
        for j in range(i,stop):
            if j%9: continue
            s=(j+.5)*step
            x,y,z,a=track.pose(s)
            lo=min(level(x+dx*cos(a)+dz*sin(a),z-dx*sin(a)+dz*cos(a))
                for dx in [-.56,.0,.56] for dz in [-1.14,.0,1.14])
            if y-lo<.39: continue
            with on(o,s):
                foot=-max(126.,100*(y+1.34 if lo<.28 else y-lo+1.13))
                m.box((0.,.0,foot*.5-29),(72.,164.,-foot-42),mortar)
                m.box((0.,.0,-72.),(98.,201.,37.),umber)
                if foot<-311.: m.box((0.,.0,foot+86.),(98.,184.,166.),oak)
        o.done()
    o=Object('Platform')
    m=o.Frame
    m.box((0,-225.,-1.),(837.,223.,90.),mortar)
    m.box((0,-226.,41.),(839.,236.,23.),wood)
    m.box((0,-130.,52.),(839.,12.,3.),cream)
    for s in [-1,1]:
        for k in range(3): m.box((408.*s,-126.-k*102.,71.),(13.,13.,132.),pine)
        m.box((408.*s,-229.,128.),(8.,210.,7.),jade)
    o.done()
    o=Object('Stop')
    for s in [-1,1]: o.Frame.box((61.*s,0.,125.),(12.,11.,271.),stove)
    o.Frame.box((.0,.0,198.),(162.,20.,63.),jade)
    o.Frame.box((-.7,.0,113.),(71.,13.,78.),cream)
    o.done()
    o=Object('Waitingroom')
    for s in [-1,1]:
        for t in [-1,1]: o.Frame.box((103*s,44*t,106.),(11.,11.,233.),jade)
        for j in range(7):
            timber(o.Frame,((j-3)*32.,0.,251.),((j-3)*32.,78.*s,216.),32.,10.,scarlet if j%2==0 else cream)
    o.Frame.box((0.,0.,47.),(208.,58.,11.),honey)
    o.done()
    o=Object('Ticketoffice')
    wall(o,391,239,251,114,'ffe4a9',46,True)
    roof(o,391,239,251,114,palette=copper)
    door(o,(-111,-122.,0.),104.,172.,jade)
    window(o,64.,-122.,151.,144.,97.,pine,False,False)
    o.Frame.box((34.,-135.,218.),(219.,11.,48.),forest)
    for s in [-1,1]:
        o.Frame.line((.0,124*s,289.),(.0,137*s,289.),35.,milk,9)
        with o.at((199*s,0,0),s*pi*.5): window(o,0.,-4.,146.,127.,128.,jade,False,False)
    with o.at((0.,123.,.0),pi):
        for s in [-1,1]: window(o,s*89.,-.1,132.,119.,95.,jade,False,False)
        o.Frame.box((0.,-9.,211.),(187.,17.,48.),pine)
    o.done()

def one_surface(o):
    if o.name not in ('Bakery','Coral','Rose','Blue','Fern','Mill','Jetty','Ticketoffice','Platform','Stop','Waitingroom') and not o.name.startswith('Coast'): return
    a=o.Frame
    for k,m in o.layers.items():
        if m==a or k=='Detail':continue
        off=len(a.v)
        a.f.extend(tuple(i+off for i in face) for face in m.f)
        for v in ('v','c','w','uv'):getattr(a,v).extend(getattr(m,v))
    obj=a.object()
    print('Distance:',o.name,sum(len(f)-2 for f in a.f))

if __name__=='__main__':
    begin()
    for mod in (village,landmarks):
        for f in (wall,window,roof,lantern,pot,vine,chimney,bakesign,door,bread,barrel,crate):
            setattr(mod,f.__name__,f)
    Object.done=one_surface
    village.bakery(distant=True)
    village.house('Coral',550,471,437,191,'ecbc86',jade,brick)
    village.house('Fern',518,415,289,189,'fce3ae',pine,['4b8e7d','44887c','609884','4a7e72','467d68'])
    village.house('Blue',497,481,414,162,'f4e1c0',blue,['517a8b','345e72','497182','45718a'])
    village.house('Rose',557,469,312,166,'f5c5a0',cherry,brick,False)
    landmarks.mill()
    landmarks.docks()
    coast()
    import smallworks
    smallworks.bake()
    finish('town/distance',save=False)

