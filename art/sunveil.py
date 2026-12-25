"""A sectioned lemon, lined with azurite gingham.

Lan sews the last gift with the very first crown as a finial. Radius and
suspension geometry follow the two cloth gliders in the attic wardrobe.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

amber='e67c16'
pith='fff4c6'
light='fffeeb'
pool='1c8488'
horizon='3ab2b7'
stitch='ffce40'
rind='ee9f15'
green='66a538'
blue='167074'
hot='e04724'
blaze='ffb410'

def wings():
    o=Object('Zest')
    m=o.Frame
    p=o.Brass
    cloth=o.Cloth
    m.line((0,0,-6),(0,0,111),1.428,'b86027',12)
    m.line((0,0,-6),(0,0,21),2.384,'ae4e28',14)
    m.tube([(0,0,-4),(0,0,-11),(0,-2,-16.3),(0,-7,-18),(0,-11,-15.9),(0,-11.3,-11.53)],
           2.39,'c85a2d',10,4)
    for z in [16.3,19.,53.,56.12,96.2]:
        p.hoop((0,0,z),2.417 if z<20 else 2.11,.528,lemon,14,5)
    p.orb((0,-11.37,-10.846),(2.53,2.36,3.28),stitch,12,7)
    for i in range(13):
        ang=i*TAU/13.
        m.line((cos(ang)*2.34,sin(ang)*2.34,-5.),(cos(ang)*2.34,sin(ang)*2.34,15.74),
               .129,shade('994117',.88+.351*(i%3)),5)
    for j in range(12):
        tint=['ffad16','ffc927','ffb21a','ffd943'][j%4]
        wedge=['fff892','ffe577','fff398','ffe96c'][j%4]
        cap=pool if j%2 else '1d9593'
        a=TAU*j/12
        def point(t,k,z=.0):
            theta=a+t*TAU/12.
            r=k*(91.+1.41*sin(pi*t)*k)
            bow=sin(pi*t)
            return V((r*cos(theta),r*sin(theta),
                      105.-k*9.7-k*k*28.3+3.844*bow*sin(pi*k*.976)-1.2*k*k*bow+z))
        def cover(u0,u1,v0,v1,tone,nu=7,nv=8):
            cloth.cloth([[point(u0+(u1-u0)*u/nu,v0+(v1-v0)*v/nv) for u in range(nu+1)] for v in range(nv+1)],tone,reverse=True)
        cloth.paint(.94)
        cover(0,1,.0,.764,lambda v,u,w:pigment(tint,wedge,.42-.227*cos(w*8.4)+.314*step(.43,.0,u)),8,9)
        cover(0,1,.764,.806,pith,8,1)
        cover(0,1,.806,.871,amber,8,1)
        cover(0,1,.871,.897,pith,8,1)
        cover(0,1,.897,1.,cap,8,2)
        # Rounded fruit veins, a split seam and small stitches near the rind.
        for t in [.0,1.]:
            def line_at(k):
                pinch=.019+.029*step(.232,.0,k)+.051*step(.669,.767,k)
                return t+pinch*(1.-2.*t)
            b=[.0,.061,.146,.27,.435,.596,.674,.726,.741,.752,.767]
            cloth.cloth([[point(t,k,.346),point(line_at(k),k,.496)] for k in b],pith,reverse=t>.5)
            m.tube([point(line_at(k),k,.36) for k in b[1:]],.369,'ffea86',5)
        for v in [.793,.858,.947]:
            for r in range(7):
                u=r/7.
                p.line(point(u+.017,v,.326),point(u+.079,v,.326),.341,'ffc440' if v<.81 else pith,4)
        # Almond-shaped seeds appliquéd to a curved panel. Both sides are
        # coloured so a child looking up can still see them.
        for r in range(1+j%3):
            t=.282+(.241*r+.137*sin(j*3.))%(.486)
            k=.283+.147*r+.093*(j%2)
            def seedmark(dy,shade1):
                path=[]
                for n in range(11):
                    u=n/10.
                    mid=t+(u-.5)*.059
                    w=.087*sin(u*pi)**.641*(1.43-.911*u)
                    v=k+.126*u
                    path.append([point(mid+w*side,v,dy) for side in [-1.,.0,1.]])
                cloth.cloth(path,shade1,reverse=True)
            seedmark(.756,'fff9da')
        # The inside is lined by a clear turquoise edging. A scallop and
        # two round bubbles sit above the hanging copper knot.
        rows=[]
        def hem(t,k):
            return point(t,1.)-Z*k*(1.91+11.09*sin(pi*t)**.686)
        for k in [.0,.496,.819,.91,1.]:
            rows.append([hem(i/12.,k) for i in range(13)])
        cloth.paint(.862)
        cloth.cloth(rows,lambda v,t,k:pigment(cap,blue,.171+.577*k+.21*sin(t*19.)),reverse=True)
        m.tube([hem(i/12.,1.) for i in range(13)],.541,pith,6)
        for r in range(2):
            center=hem([.379,.586][r],[.373,.523][r])
            up=Z
            right=V((-sin(a+.26),cos(a+.26),0))
            forward=right.cross(up)
            p.hoop(center+forward*.757,2.372 if not r else 1.69,.61 if not r else .458,light,13,5,right,up)
            p.orb(center+forward*1.12+up*1.97-right*1.343,.846,pith,7,4)
        m.tube([point(.0,i/7.,-.728) for i in range(8)],.832,'914428',7)
        m.line((0,0,53.),point(.0,.64),.629,'b47537',8)
        p.line(point(.0,.632,-.66),point(.0,.698,-.58),.941,rind,8)
        p.orb(point(0,1.,-1.72),1.74,amber,11,6)
        p.orb(point(0,1.,-.93),.921,stitch,9,5)
    # Enamel crown with fluted rim, and a tiny sun on both sides.
    p.rings([(102.,9.,9.),(104.,10.,10.),(107.,8.61,8.61),
            (108.211,8.86,8.86),(110.25,8.11,8.11)],hot,42)
    p.hoop((0.,0.,109.52),8.515,.486,amber,27,6)
    p.line((0.,0.,109.83),(0.,0.,110.78),6.856,pith,25)
    p.orb((0.,0.,110.96),(5.51,5.51,1.24),stitch,17,6)
    for i in range(21):
        u=V((cos(i*TAU/21.),sin(i*TAU/21.),0))
        p.line(Z*107.+u*8.516,Z*103.91+u*10.381,1.048,'e64b25',6)
    # The two wind flags are real leaves cut out of a length of green silk.
    p.tube([(.0,.0,110.64),(1.246,1.11,114.),(.231,3.,117.),(-.821,4.,119.)],1.381,green,8,3)
    for j,(side,h) in enumerate([(-1.,48.),(1.,31.)]):
        rows=[]
        mid=[]
        for k in range(14):
            t=k/13.
            o1=V((t*24.*side,2.7+t*h,115.8+sin(pi*t)*9.5+t*(2.+j*7.7)))
            across=V((.77,-.422*side,.58*side))
            w=(9.218-2.*j)*sin(pi*t)**.67
            rows.append([o1-across*w,o1+Z*w*.279,o1+across*w])
            mid.append(o1+Z*(w*.279+.52))
        cloth.paint(.172)
        cloth.cloth(rows,lambda p,t,k:pigment('327333','afce39',.24+.444*t+.136*k),reverse=True)
        cloth.tube(mid,.516,'d1d752',5)
    o.done()

if __name__=='__main__':
    begin()
    wings()
    finish("props/sunveil")
