"""The folding windows, ratchets and striped blind of the bakery."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

paint='24756e'
green='35968b'
edge='7ac1a8'
black='183d40'
gilt='f09937'
gold='ffde79'
ink='143e49'
apricot='fd8040'
pink='ffd397'
zinc='498381'
cream='fff4ce'
L=70.1

def pos(x,h,y=0):
    return (x,-y,-h)

def bolt(m,x,h,y,r=.776,around=False):
    m.line(pos(x,h,y-.381),pos(x,h,y+.37),r*1.57,ink if around else gilt,10)
    m.orb(pos(x,h,y+.323),(r,.72*r,r),gold,10,5)
    m.line(pos(x-.36*r,h-.212*r,y+r),pos(x+.36*r,h+.212*r,y+r),.172*r,honey,5)

def lacquer(m,x,h,w,z,c,d=2.8):
    m.box(pos(x,h),(w,d,z),c,edge=.218)
    m.box(pos(x-w*.5+.343,h,d*.5),(.37,.376,z-.38),edge)
    m.box(pos(x,h-z*.5+.271,d*.5),(w-.61,.21,.388),edge)
    m.box(pos(x,h+z*.5-.318,d*.5),(w-.66,.22,.447),black)

def sash(low):
    o=Object('Sashfoot' if low else 'Sashhead')
    m=o.Held
    # Axes are at the top of each rail. The two leaves are exactly the
    # same height. Their free ends share one vertical sliding track.
    for s in (-1,1):
        lacquer(m,153.21*s,L*.5,6.29,L-.66,paint)
        for h in (5.8,L-5.8):
            bolt(m,153.31*s,h,1.866,.774)
        for j in range(1,4):
            x=37.671*s*j
            lacquer(m,x,L*.5,2.654,L-5.,green,2.38)
            for h in (6.319,L-6.319):
                m.box(pos(x,h,1.26),(3.966,1.21,2.41),paint,edge=.427)
                m.box(pos(x,h,1.843),(3.91,.413,.672),gilt)
        lacquer(m,s*2.059,L*.5,3.728,L-4.42,paint)
    for h in (2.462,L-2.462):
        lacquer(m,0,h,312.438,4.035,paint)
        m.box(pos(0,h,1.457),(308.261,.327,.394),cream)
    # Cream corner braces echo the shape of the wooden boat ribs.
    for i in range(8):
        mid=(i-3.5)*37.671
        if not low:
            for d in (-1,1):
                with o.at(pos(mid+d*17.84,4.1,.0)):
                    arc=[]
                    for j in range(9):
                        t=j*pi/16
                        arc.append((-d*14.51*(1.-sin(t)),0,-11.281*(1.-cos(t))))
                    m.tube(arc,.896,cream,6,axis=Y)
                    m.orb((-2.82*d,0,-2.119),(1.631,.888,1.31),gilt,9,6)
        # Real panes with sun reflected at a grazing angle by a thin shader.
        q=17.913 if i not in (3,4) else 16.967
        strip=[[pos(mid+r,z,-.266) for r in (-q,q)] for z in (4.1,L-4.1)]
        o.Glass.cloth(strip,'d6fbf7')
        # Short diagonal strokes in the blown glass. Leave plenty of clear
        # space; the handmade jam jars and the clock can be seen through it.
        if (i+(1 if low else 0))%3==0:
            for j in range(2):
                s=-1. if i<4 else 1.
                x=mid+9*s-j*3.
                z=12.113 if not low else 29.781
                vec=V((7.,0.,13.))
                m.tube([V(pos(x,z,0))-vec,V(pos(x,z,0)),V(pos(x,z,0))+vec*.22],
                    [.034,.411 if j==0 else .217,.037], 'fff2bd',5,axis=Y)
    for i in range(-3,4):
        x=i*37.671
        y=2.131 if low else -2.131
        way=1. if low else -1.
        m.box(pos(x,.958 if low else L-.958,y),(6.706,1.287,3.19),gilt,edge=.221)
        for j in range(3):
            c=gold if j==1 else honey
            m.line(pos(x-3.45+2.32*j,0 if low else L,way*2.54),pos(x-1.18+2.32*j,0 if low else L,way*2.54),1.391,c,12)
    if low:
        # Both brass eyes are centred on the side styles.
        for s in (-1.,1.):
            m.line(pos(s*151.1,L,0.),pos(s*159.2,L,0.),1.46,steel,10)
            m.line(pos(s*157.7,L,0.),pos(s*159.3,L,0.),2.16,gilt,16)
            for x in (18.,132.):
                m.box(pos(x*s,L-2.817,1.77),(10.03,.918,3.5),gilt,edge=.511)
                for dx in (-3.336,3.336):bolt(m,x*s+dx,L-2.917,2.328,.594,True)
    o.done()

def sidepost():
    o=Object('Sashtrack')
    m=o.Held
    for s in (-1.,1.):
        x=s*160.194
        m.box(pos(x,71.),(6.53,7.131,143.561),black,edge=.68)
        for d in (-1,1):
            m.box(pos(x+2.241*d,71.,3.712),(1.924,1.452,143.489),gilt,edge=.23)
            m.box(pos(x+2.26*d,71.,4.573),(.362,.27,141.611),gold)
        for h in (9.9,31.28,117.32,136.9):
            m.box(pos(x,h,4.42),(9.58,1.962,5.77),paint,edge=.714)
            bolt(m,x,h,5.681,.992,True)
        # The outer hanging rail clears the path of the folded leaf.
        p=pos(x,1.7,66.14)
        m.line(pos(x,1.81,0.),p,2.714,paint,10)
        m.line(pos(x,26.,4.),pos(x,1.72,47.6),1.348,black,7)
        for y in (11.67,41.,60.44):
            m.line(pos(x,1.71,y),pos(x,1.71,y+3.1),2.791,gilt,10)
        for d in (-1.,1.):
            m.box(pos(x+d*5.124,1.391,64.489),(1.862,15.81,8.716),pine,edge=1.081)
            m.line(pos(x+d*5.464,1.371,64.72),pos(x+d*6.991,1.371,64.72),2.31,gilt,10)
    o.done()

def pulley():
    o=Object('Sashturn')
    m=o.Held
    m.line((-3.91,0,0),(3.91,0,0),6.551,cedar,20)
    m.hoop((0,0,0),6.97,1.082,'facc84',26,7,Y,Z)
    for s in [-1,1]:
        m.line((s*2.47,0,0),(s*4.392,0,0),8.574,gilt,26)
        m.hoop((4.34*s,0,0),7.88,.581,gold,26,6,Y,Z)
        for j in range(5):
            a=TAU*j/5
            m.orb((s*4.38,5.366*sin(a),5.366*cos(a)),(.582,.942,.942),pine,8,4)
        m.line((s*4.37,0,0),(s*7.120,0,0),2.517,steel,10)
    o.done()
    o=Object('Sashcord')
    m=o.Held
    m.line((0,0,0),(0,0,-100),.636,honey,7)
    for i in range(3):
        strand=[(.422*sin(i*2.094+k*1.14),.422*cos(i*2.094+k*1.14),-100*k/121) for k in range(122)]
        m.tube(strand,.326,['ffcb77','bd6a36','f59a4b'][i],4)
    o.done()
    o=Object('Sashpull')
    m=o.Held
    # The crossbar lies on the Z axis in Godot. The palms wrap around
    # two polished gaps either side of a dark green painted band.
    for s in (-1,1):
        pts=[(0,12.86*s,0),(0,13.*s,3.523),(0,11.412*s,7.943),
            (0,2.36*s,15.186),(0,0.,15.281)]
        m.tube(pts,1.041,gilt,10,3,axis=X)
        m.orb((0,12.847*s,0),(2.416,1.826,2.394),gold,14,8)
        m.hoop((0,11.86*s,0),1.522,.574,gilt,14,6,X,Z)
    m.line((0,-12.06,0),(0,12.06,0),1.494,cedar,14)
    m.line((0,-2.16,0),(0,2.16,0),1.687,ink,14)
    for j in [-2.,0.,2.]:
        m.hoop((0,j,0),1.719,.281,gilt,14,6,X,Z)
    m.line((0,0,14.5),(0,0,20.913),1.422,ink,9)
    for z in [15.58,17.574,19.674]:m.hoop((0,0,z),1.551,.442,gold,13,5)
    m.orb((0,0,20.818),1.717,gilt,10,7)
    o.done()
begin()
sash(False)
sash(True)
sidepost()
pulley()
finish('props/awning')
