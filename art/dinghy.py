"""Lark, a family sailing dinghy built clinker-fashion on steam bent ribs.

Units: centimetres; bow -Y. Each oar has its own pin, gravity-balanced
leather collar and a feathering blade. The sail is marked in sailcloth
coordinates; mast, boom and sail always turn on the same axis.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

random.seed(154)
ink='173e4b'
marine='125061'
teal='017f86'
azure='37a7a5'
flame='e84224'
canvas='fff8dc'
gold='ffbf54'
rope='e4b97e'
patina='b47838'
copper='b26239'
dowel='bc723b'
wine='7e3621'
chalk='fff4d8'
dune='dde7c8'
grid=29
def station(t,a):
    # The planks sweep further fore and aft toward the sheer.
    y=mix(-199.-26.*a,186.+23.*a,t)
    z=mix(-23+17.*(2.*t-1.)**2,46.5+9.*(2.*t-1.1)**2+5.*(1.-t)**7,a)
    w=91.3*(1.-(.719*t+.143)*max(0.,(t-.568)*2.)**3)
    w*=.013+.987*sin(min(t/.567,1.)*pi*.5)**.891
    return V((1.+w*(.13+.87*(1.-(1.-a)**2.02)**.675),y,z))
def place(s,t,a,over=.0,rise=.0):
    p=station(t,clamp(a))
    p.z+=rise
    p.x=(p.x+over)*s
    return p
def row(s,a,over=.0,rise=.0):
    return [place(s,j/grid,a,over,rise) for j in range(grid+1)]

def hull(o):
    m=o.Frame
    b=o.Brass
    f=o.Furnish
    # Strakes, narrow boot-top, seafoam covestripe and a rubbing strake.
    lines=[(.237,wine),(.37,'b43721'),(.402,'ed6241'),(.558,'ffedc0'),
           (.692,'fef5d9'),(.823,chalk),(.872,azure),(.913,dune),(1.,marine)]
    for s in [-1,1]:
        low=0.
        for j,(high,c) in enumerate(lines):
            # +Y cross +Z faces starboard in Blender coordinates.
            m.cloth([row(s,low,.16),row(s,high,2.02)],c,flip=s<0)
            m.cloth([row(s,high,2.02),row(s,high,.16)],shade(c,.64),flip=s<0)
            if j in [4,5,6,8]:
                for k in range(1,grid,2):
                    r=place(s,k/grid,high-.028,1.82)
                    b.orb(r,(.62,.91,.94),gold if j==8 else 'c79469',7,4)
            m.cloth([row(s,low,-1.35),row(s,high,-1.63)],shade(wood,.504+.348*low),flip=s>0)
            low=high
        for h,w,v,c in [(1.,4.73,-.88,chestnut),(1.,4.21,2.33,'dd8948'),(.953,1.09,2.27,gold),(.459,1.,.57,teal)]:
            rail=row(s,h,.286,v)
            m.tube(rail,w,c,9,axis=X,ratio=.63)
        for i in range(2,grid,2):
            line=[place(s,i/grid,j/9,-3.42) for j in range(1,10)]
            f.tube(line,[2.9]*8+[1.77],dowel,6,axis=Y,ratio=.61)
            b.orb(place(s,i/grid,1.,0.,4.87),(.98,.98,.46),patina,8,4)
        # Oarlock seat, drain-hole, socket + bronze U rowlock.
        with o.at((s*91.2,-22.3,49.72)):
            m.box((0.,.0,.03),(13.4,20.,5.47),oak,edge=1.14)
            f.box((0.,.0,2.64),(12.9,11.56,1.88),ink,edge=.52)
            m.line((0.,.0,1.),(.0,.0,9.81),2.32,gold)
            for j in (-4,4):
                for k in (-3.,3.): b.orb((j,k,3.63),.857,gold,6,4)
        # Coil of hemp lies just inside the rail, out of the way of the knees.
        f.line((s*74.,-18.,23.),(s*74.,26.,23.),2.13,wine)
    for t in (0.,1.):
        v=[[(place(s,t,j/12)) for s in (-1.,1.)] for j in range(13)]
        m.cloth(v,teal if t else ink,flip=t==1.)
        m.cloth([[p+V((0.,-2.1 if t else 1.2,.0)) for p in r] for r in v],wood,flip=t==0.)
        m.line(v[-1][0],v[-1][1],3.91,honey)
        m.line(v[-1][0]+Z*2.73,v[-1][1]+Z*2.73,1.38,soft)
    m.tube([V((.0,*station(.0,j/10)[1:])) for j in range(11)]+[(0.,-228.,71.)],3.91,marine,10,axis=X)
    m.tube([(0.,-224.,58.),(0.,-228.,71.)],4.32,gold,10,axis=X)
    for i in range(3):
        f.line((-51.,207.1+i*.72,41.+5.04*i),(51.,207.1+i*.72,41.+5.04*i),1.01,gold if i==1 else azure)
    # Close the keel and floorboards. Board edges catch the morning sun.
    m.cloth([row(-1,0.),row(1,0.)],chestnut,reverse=True)
    m.tube([V((0.,p.y,p.z)) for p in row(1,0.)],5.14,oak,7,axis=X,ratio=.65)
    for j in range(-5,6):
        x=11.*j
        a=181.-abs(j)**1.32*14.5
        d=177.-abs(j)**1.75*5.7
        m.box((x,(d-a)*.5,6.41),(10.87,a+d,5.08),shade(wood,1.-.052*abs(j)),edge=.34)
        for i in range(3):
            y=rnd(16.-a,d-16.)
            b.line((x-1.1,y-14.,8.96),(x-1.5,y+8.,8.96),.14,shade(soft,.84),4)
    # Dry well, just above water even with crew leaning out.
    m.cloth([row(-1.,.446,-.030),row(1.,.446,-.030)],umber,flip=True)
    for s in [-1,1]:
        for y,z,w in [(-40.,41.,79.),(111.,41.,74.)]:
            m.box((s*w,y,z*.59),(5.,21.,38.),oak,edge=.84)
        m.box((s*30.,157.,18.),(9.,14.,27.),teal,edge=.83)
    for y,w in [(-40.,170.),(111.,157.)]:
        for j in [-1,0,1]:
            m.box((0.,y+j*11.4,42.9),(w-j*2.57,11.31,5.),[honey,'d9874b','ed9c57'][j],edge=.65)
            for s in [-1,1]:
                b.orb((s*(w*.5-5.74),y+j*11.4,45.36),(.87,.87,.37),patina,7,4)
        m.box((0.,y,38.),(w-3.,15.,5.12),oak,edge=.7)
    # Triangular foredeck and the cutwater.
    for j in range(7):
        lo=.00042+.031*j
        hi=lo+.0308
        slab=[[place(s,mix(lo,hi,k/2),.92,-.6) for k in range(3)] for s in [-1,1]]
        m.cloth(slab,shade(honey,1.+.057*(j%3)),flip=True)
        timber(m,slab[0][-1]-2.1*Z,slab[1][-1]-2.1*Z,5.,4.,wood)
    # An upholstered bolster inside the gunwale is Xiaoman's hand rest.
    m.box((-57.4,110.,51.7),(18.1,27.,15.3),teal,edge=2.3)
    m.box((-57.4,110.,59.58),(18.4,27.3,2.28),wine,edge=.89)
    for j in [-1,1]:
        f.line((-66.53,110.+9.18*j,58.),(-48.26,110.+9.18*j,58.),.548,gold,5)
    m.box((0.,157.,32.),(101.,32.,4.),honey,edge=.74)
    for i in range(6):
        f.hoop((22.,157.,34.91+i*1.6),12.14,1.064,rope,19,5)
    f.tube([(34.,157.,43.),(36.,149.,39.),(35.,131.,17.),(42.,123.,8.),(57.,117.,9.)],1.06,rope,6,3)
    # Woven bumpers and little teeth on the gunwale.
    for s in (-1,1):
        for t in (.316,.779):
            p=place(s,t,1.,.0,4.5)
            with o.at(p,(-.183 if t<.5 else .179)*s):
                f.tube([(-6.*s,0.,-7.),(-1.*s,0.,1.),(6.*s,0.,-.71),(9.*s,0.,-16.)],.914,dune,6,2)
                f.orb((9.*s,0.,-23.),(6.,6.,13.41),canvas,10,7,power=.8,tilt=.74)
                for j in [-1,1]:
                    f.hoop((9.*s,0.,-23.+j*8.1),5.26,1.11,flame,12,5)
        for t in (.262,.909):
            p=place(s,t,1.,0.,8.)
            f.line(p-Z*6.,p,2.02,patina,8)
            f.line(p-Y*5.21,p+Y*5.21,1.61,gold,8)
    # Recess on the transom and a carved sun with wings.
    for h,r,c in [(2.,11.,ink),(2.66,9.,gold),(3.46,7.71,flame)]:
        f.line((0.,200.,28.),(0.,202.+h,28.),r,c,19)
    for s in (-1,1):
        for i in range(3):
            t=15.-i*5.1
            f.tube([(s*8.,205.7-i*2.1,32.6-5.*i),(s*(10.+t*.6),205.7-i*2.1,33.04-5.*i),(s*(19.+t),205.7-i*2.1,34.-5.*i)],[1.4,1.81,.13],gold,6,2,axis=Z)

def tiller():
    o=Object("Helm")
    m=o.Frame
    m.tube([(0.,8.,-22.),(0.,12.,-8.),(0.,1.,44.),(0.,-.81,58.)],[(1.87,16.6),(2.11,21.),(1.88,5.),(2.,3.5)],marine,11,axis=X)
    m.line((0.,4.,13.),(0.,.0,58.),3.01,wood)
    m.tube([(0.,0.,52.),(0.,-11.,61.),(0.,-49.,69.),(0.,-94.,72.),(0.,-122.,71.)],[3.49,3.,2.5,2.14,2.03],honey,9,3,X)
    for i in range(12):
        o.Brass.hoop((0.,-105.-i*1.45,71.84-.072*i),2.11,.813,chestnut if i in [0,11] else wine,11,4,X,Z)
    m.orb((0.,-123.,71.),2.67,gold,10,6)
    for h in (20.,42.,54.):
        m.hoop((0.,4.01-h*.083,h),4.55,1.13,gold,11,6)
        m.box((0.,-4.,h),(5.,17.,4.),patina,edge=.75)
    o.done()

def oar():
    # +X outboard. The centres of the two hand grips are 74.25 cm
    # inboard of the locks. Sculling through the arc pitches the tips.
    o=Object('Oar')
    m=o.Frame
    m.tube([(-80.,0.,0.),(-66.,0.,0.),(-62.,0.,0.),(0.,0.,0.),(87.,0.,0.),(130.,0.,0.),(169.,0.,0.)],
           [2.03,1.97,3.17,2.96,2.46,1.8,.53],honey,10,axis=Y)
    m.orb((-80.3,.0,.0),2.29,chestnut,8)
    for a,b,c,w in [(-80.,-66.,wine,2.09),(-77.,-75.,patina,2.22),(-11.,11.,oak,3.34),(-9.,-7.,gold,3.65),(-11.,-9.,steel,3.65),(106.,121.,marine,2.66),(109.,114.,lemon,2.74)]:
        m.line((a,.0,.0),(b,.0,.0),w,c,9)
    m.tube([(112.,.0,.0),(130.,.0,.0),(163.,.0,.0),(178.,.73,.0),(182.,.743,.0)],[(1.5,2.31),(1.71,7.41),(1.31,9.71),(1.05,9.34),(.76,7.33)],teal,12,2,Y)
    m.line((146.,.0,.0),(152.,.0,.0),9.38,canvas,12,axis=Z,ratio=.178)
    m.line((154.,.0,.0),(156.,.0,.0),9.61,gold,12,axis=Z,ratio=.181)
    m.line((171.,.57,.0),(179.,.68,.0),9.62,cherry,12,axis=Z,ratio=.145)
    o.done()
    o=Object('Rowlock')
    o.Frame.tube([(0.,-5.27,6.),(0.,-5.29,0.),(0.,-4.,-3.71),(0.,.0,-5.1),(0.,4.,-3.71),(0.,5.27,.0),(0.,5.27,6.)],1.26,gold,8,2,X)
    o.done()

def mast(o):
    m=o.Frame
    with o.at((0.,-96.,0.)):
        m.box((0.,0.,23.),(19.,20.,28.),marine,edge=1.4)
        m.tube([(0.,0.,17.),(0.,0.,176.),(0.,0.,383.),(0.,0.,453.)],[5.77,4.96,3.39,3.02],'b7713a',13,axis=X)
        for a,b,c,w in [(28.,41.,gold,6.74),(39.,51.,wine,6.43),(78.,96.,teal,5.74),(97.,102.,chalk,5.91),(172.,194.,marine,5.56),(419.,438.,flame,3.53),(436.,451.,teal,3.45)]:
            m.line((0.,0.,a),(0.,0.,b),w,c,12)
        for j in range(4):
            o.Brass.hoop((0.,.0,39.+2.4*j),6.75,1.16,rope,12,5)
        for h in [103.,411.,446.]:
            m.hoop((0.,0.,h),5.07,1.43,gold,14,5)
        m.orb((0.,0.,454.),5.17,gold,13,7)
        # Forestay and a belayed halyard.
        o.Furnish.tube([(0.,-129.,63.),(.0,-65.,231.),(.0,-4.,401.)],.683,rope,6,2,axis=X)
        o.Furnish.tube([(0.,-124.,62.),(0.,-116.,82.),(0.,-112.,101.)],1.26,cream,6,axis=X)
        for i in range(3):
            o.Furnish.hoop((6.,-1.,84.+i*.61),9.,1.21,rope,18,5,X,Z)
        o.Furnish.line((8.,.0,86.),(3.,-3.,403.),.637,rope,5)
        o.Furnish.line((3.,.0,408.),(6.,.0,408.),5.38,ink,10)
        o.Brass.line((5.,.0,408.),(7.,.0,408.),2.21,gold)
        # Tiny compass set in a round brass binnacle.
        m.line((0.,.0,79.),(.0,13.,79.),7.13,marine,14)
        m.line((0.,12.,79.),(.0,14.,80.3),6.8,gold,16)
        m.line((0.,14.,80.3),(.0,15.3,81.),5.4,canvas,16)
        m.orb((0.,15.75,81.),(.84,.62,4.86),flame,6,4,(.0,.39,.0))
    o=Object('Boom')
    # The boom is hinged at the mast at 1.86 m clear of both hats.
    m=o.Frame
    m.tube([(0.,.0,.0),(0.,6.,.0),(.0,163.,.0),(0.,236.,.0)],[4.21,4.31,3.15,2.4],dowel,11,axis=X)
    m.line((0.,4.,0.),(0.,11.,0.),4.82,gold,12)
    m.line((0.,226.,0.),(0.,236.,0.),2.97,teal,11)
    for j in range(2,10):
        m.hoop((0.,7.+j*23.,0.),3.98,.759,rope,9,5,X,Z)
    o.done()

def mainsail():
    o=Object('Lugsail')
    m=o.Canvas
    # A loose-footed tanbark-and-ivory sail with scalloped leech,
    # raised high on a varnished gaff; the graphic is pieced in,
    # with subdivided edges that curve with the filled cloth.
    def hem(z):return 221.-99.*z/194.+6.46*sin(pi*z/201.)
    def point(y,z,d=.0):
        return (d,7.12+y,5.4+z*(1.+.29*y/hem(z)))
    def strip(u,v,t,c):
        rows=[[point(y,z,d) for y,d in row] for z,row in [(u,t(u)),(v,t(v))]]
        m.cloth(rows,c,reverse=True)
    def stripe(z0,z1,c):
        n=max(1,ceil((z1-z0)/5.))
        for j in range(n):
            a=mix(z0,z1,j/n)
            b=mix(z0,z1,(j+1)/n)
            strip(a,b,lambda z:[(k*hem(z)/36,.0) for k in range(37)],c)
    stripe(0.,11.,flame)
    stripe(11.,13.,gold)
    stripe(13.,17.,canvas)
    stripe(17.,20.,flame)
    for j in range(7):
        stripe(20.+23.*j,42.13+23.*j,'fff4ce' if j%2==0 else 'fff8d6')
        stripe(42.13+23.*j,43.+23.*j,'edd6a2')
    stripe(181.,185.,lemon)
    stripe(185.,194.,flame)
    # The swallow patch uses the same sail coordinates as this panel.
    # In the engine it is stitched directly to the canvas material so
    # the print still follows the surface with the sail fully reefed.
    m.line(point(.0,196.),point(hem(194.)+3.,196.),2.21,wood,9)
    for j in range(8):
        m.hoop((0.,1.,12.+j*24.56),7.03,.84,rope,13,4)
    o.done()
    o=Object("Burgee")
    x=o.Bunting
    for u,v,c in [(-11.,-8.,canvas),(-8.,8.,flame),(8.,11.,canvas)]:
        x.cloth([[(0.,4.+t*(88.-.767*abs(z)),z*(1.-t)) for t in [j/22 for j in range(23)]] for z in [u,v]],c,reverse=True)
    o.done()

begin()
o=Object('Lark')
hull(o)
mast(o)
o.done()
tiller()
oar()
mainsail()
finish("town/dinghy")
