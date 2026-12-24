"""Festival lanterns, curved copper ribs, the harbour light and a brass
pocket star finder. Keep all pivot points at the real hooks of the wires."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from fairs import foil,starlet,linen,white,teal,yellow
from bloom import petiole

gold='f1a443'
bronze='ac572d'
polish='ffda7e'
navy='193d4d'
cord='723a29'
ivory='fff8d1'
dusk=['ef5035','e89d43','f27762','55a08c','f4dd90']
day=['ff7635','ffbd3b','ff6d55','49b8ab','ffe39e']
lace=['ffe5ad','990f18','ffdb59','fff5c7','fff7cc']

def lamp(j):
    o=Object("Lantern"+str(j))
    c=dusk[j]; k=day[j]; a=lace[j]
    m=o.Feather
    m.hoop((.0,.0,-1.961),2.44,.496,bronze,12,5,X,Z)
    for s in [-1,1]: m.line((.0,.0,-3.16),(4.41*s,.0,-6.22),.43,cord,6)
    m.line((.0,.0,-5.33),(.0,.0,-9.4),7.731,navy,14)
    m.line((.0,.0,-39.21),(.0,.0,-35.),7.822,navy,14)
    for z in [-5.7,-8.047,-36.83,-38.48]: m.hoop((.0,.0,z),7.749,.51,gold,18,4)
    z0=-22.04
    def radii(t):
        return 7.353+7.468*max(.0,1.-t*t)**.691
    # Paper flutes bend between the hoops of the bamboo form.
    rings=[]
    for i in range(25):
        t=i/12.-1.
        r=radii(t)+.316*(i%2)
        rings.append((z0+t*14.81,r,r))
    def squash(p,t,v):
        s=.994+.016*cos(t*12.)
        return V((p.x*s,p.y*s,p.z))
    o.Silk.rings(rings,k,25,cap=False,warp=squash,
        paint=lambda p,t,v:pigment(c,k,.521+.341*cos(t*12.)+.127*cos(24.*pi*v)))
    for i in [1,4,20,23]:
        z,r,_=rings[i]
        o.Silk.hoop((.0,.0,z),r+.172,.431,polish if i in [1,23] else a,24,5)
    for i in range(4):
        with o.at((.0,.0,z0),TAU*i/4.):
            with o.at((.0,-14.92,.0),(.0,.0,.0)):
                starlet(o.Silk,(.0,.0,.0),5.05,ivory)
                for side in [-1.,1.]:
                    o.Silk.orb((side*5.71,.97,2.734),(.724,.364,.724),a,7,4)
    for h,radius in [(-41.43,2.17),(-44.,1.57),(-45.95,1.31)]:
        m.orb((.0,.0,h),radius,gold,8,5)
    for side in [-1,1]:
        tape=o.Cloth
        tape.paint(.724)
        tape.cloth([[(x+.0,side*.263,-45.92) for x in (-1.66,1.66)],
            [(x+1.32*side,.67,-52.4) for x in (-1.4,1.4)],
            [(x+2.11*side,.0,-57.62) for x in (-1.53,1.53)]],
            coral if side==1 else gold,reverse=True)
    o.done()

def strand(name,w,high,sag,joy=False):
    o=Object(name)
    m=o.Frame
    for side in [-1.,1.]:
        x=side*w
        base=-391. if name=='Goldrig' else (-62. if joy else -37.)
        m.line((x,.0,base),(x,.0,high+12.93),4.36 if not joy else 5.87,oak,9)
        if base<-60.:
            m.line((x,.0,base+.4),(x,.0,18.),7.33 if joy else 9.836,chestnut,10)
            for z in [-26.,-.5,4.,17.]:
                m.hoop((x,.0,z),7.86 if joy else 10.22,1.376,gold if z>1. else oak,11,6)
        for i in range(6):
            z=high*i/5.
            m.hoop((x,.0,z),4.672 if not joy else 6.25,1.31,cord if i%2 else gold,9,4)
        m.orb((x,.0,high+17.21),8.91,teal,12,6)
        m.hoop((x,.0,high+13.9),8.32,1.611,gold,14,5)
        if joy:
            for t in [-1.,1.]:
                with o.at((x,.0,high-28.),t*pi*.5):
                    m.line((.0,.0,.0),(39.,.0,27.),2.73,honey,7)
                    foil(o.Feather,[(39.,.0,27.),(15.,.0,8.),(39.,.0,-4.)],teal if side>0 else coral)
    def point(t):
        return (w*t,0.,high-sag*(1.-t*t))
    m.tube([point(t/20.) for t in range(-20,21)],1.442 if joy else 1.11,cord,6,1,axis=Y)
    for j in range(8 if not joy else 12):
        a=(j+.5)*2./(8 if not joy else 12)-1.
        with o.at(point(a),(.0,-.491*a,.0)):
            if joy:
                m.line((.0,.0,.0),(.0,.0,-8.),.81,gold,5)
                o.Silk.orb((.0,.0,-12.),(4.72,4.72,5.691),ivory,10,6)
            else:
                o.Silk.orb((.0,.0,-2.1),2.83,polish,9,5)
    o.done()

def handlamp():
    o=Object('Starlight')
    m=o.Feather
    # Brass hand light with alternating panes of pierced paper.
    m.rings([(.0,9.,9.),(1.79,9.54,9.54),(2.9,8.7,8.7),(4.27,7.46,7.46)],
        navy,16)
    for z in [1.244,3.48,18.4,20.026]:
        m.hoop((.0,.0,z),9.06 if z<3. else 8.14,.794,gold,19,6)
    o.Glow.rings([(4.,7.1,7.1),(17.9,7.16,7.16),(18.414,6.996,6.996)],'ffbb54',8,
        paint=lambda p,t,k:pigment('ff8745',ivory,.331+.342*cos(4.*t)))
    for j in range(8):
        with o.at((.0,.0,.0),j*TAU/8.):
            m.line((.0,-7.487,3.778),(.0,-7.487,18.612),.537,teal,7)
            m.orb((.0,-7.61,17.74),.951,gold,7,4)
            with o.at((.0,.0,11.483),pi/8.):
                if j%2:
                    starlet(m,(.0,-6.987,.0),2.879,ivory)
                else:
                    for s in [-1.,1.]:
                        m.line((.0,-7.,5.39*s),(1.939,-7.,.0),.271,honey,5)
                        m.line((.0,-7.,5.39*s),(-1.939,-7.,.0),.271,honey,5)
    m.rings([(17.63,8.,8.),(18.62,9.2,9.2),(19.88,9.33,9.33),(21.91,6.91,6.91),
        (24.381,4.91,4.91),(25.21,4.61,4.61),(25.341,3.17,3.17)],teal,18)
    for j in range(10):
        a=j*TAU/10.
        m.orb((6.66*sin(a),-6.66*cos(a),22.31),.741,navy,7,4)
    m.tube([(-8.,0.,18.),(-9.6,0.,26.7),(-8.2,0.,31.4),(-4.4,0.,34.14),
            (4.4,0.,34.14),(8.2,0.,31.4),(9.6,0.,26.7),(8.,0.,18.)],.694,gold,7,3,axis=Y)
    m.line((-4.72,.0,34.07),(4.72,.0,34.07),1.297,wood,9)
    o.done()

def planisphere():
    o=Object('Planisphere')
    m=o.Feather
    m.rings([(-.9,14.,14.),(3.,15.,15.),(6.,13.9,13.9),(7.,11.,11.)],navy,30)
    m.hoop((.0,.0,4.),14.21,1.096,gold,27,6)
    for i in range(12):
        with o.at((.0,.0,.0),TAU*i/12.):
            m.line((.0,10.,7.),(.0,13.,7.),.466,ivory,5)
            m.orb((.0,9.3,7.14),.671,teal,7,4)
    m.line((.0,.0,7.),(.0,.0,15.),5.67,gold,16)
    m.orb((.0,.0,11.),6.91,teal,12,6)
    m.hoop((.0,.0,27.),15.22,1.673,bronze,38,6,X,Z)
    m.hoop((.0,.0,27.),16.94,.61,gold,38,5,X,Z)
    for i in range(24):
        with o.at((.0,.0,27.),(.0,TAU*i/24.,.0)):
            m.line((.0,-1.56,14.71),(.0,-1.56,16.89),.236,cream,5)
    for side in [-1.,1.]:
        m.line((.0,-1.96*side,26.),(.0,4.44*side,26.),.69,teal,7)
        m.hoop((.0,-1.42*side,27.),12.02,.79,polish,28,6,X,Z,
            warp=lambda p,t,k=0:V((p.x,side*(p.x*.388-3.4),p.z)))
    starlet(o.Glow,(.0,-1.61,26.),6.41,lemon)
    m.orb((.0,.0,44.9),2.416,teal,11,5)
    o.done()

def starlit():
    # Lamp handles for a small family of festival balloons. These have
    # no flames. Their mica stars are the same as the one in the finder.
    for j in range(4):
        o=Object("Float"+str(j))
        m=o.Feather
        c=[coral,teal,'dc7834','d34954'][j]
        o.Silk.rings([(-19.,13.,13.),(-17.,15.,15.),(13.,17.6,17.6),(19.,14.,14.),
            (21.,8.,8.),(21.4,.1,.1)],c,15,
            paint=lambda p,t,k:pigment(ivory,c,.11+.83*k+.041*cos(t*10)))
        m.hoop((0.,0.,-19.),13.3,.773,wood,15,5)
        m.hoop((0.,0.,13.),17.62,.677,gold,15,5)
        o.Silk.orb((.0,.0,-18.),(12.5,12.5,4.1),ivory,14,4)
        for i in range(4):
            with o.at((.0,.0,.0),TAU*i/4.):
                starlet(o.Silk,(.0,-15.93,1.),5.579,ivory)
        o.done()
    o=Object("Nightline")
    o.Silk.line((.0,.0,.0),(.0,-1.,.0),.5,white,5)
    o.done()
    o=Object("Nightpoint")
    o.Silk.orb((.0,.0,.0),1.,white,11,6)
    o.done()
if __name__=='__main__':
    begin()
    for j in range(5): lamp(j)
    strand('Dockrig',151.,344.,39.)
    strand('Goldrig',292.,369.,52.)
    strand('Avenue',333.,354.,44.,True)
    handlamp()
    planisphere()
    starlit()
    finish("props/twilight")

