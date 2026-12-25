"""Barn swallows above the roofs. Deeply forked tail, iridescent crown,
russet bib and the small white lunules exposed when braking. Centimetres."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

ink='1d213b'
black='180f26'
lapis='254271'
sky='306394'
cobalt='4a82b3'
flour='fff3d8'
sun='fdae5c'
tawny='e65d29'
throat='be421e'
straw='ffbe54'
bones=[('Sail','',(0,0,0)),('Cheek','Sail',(0,-2.34,.13)),('Fork','Sail',(0,3.23,-.103))]
m=Model("Courier","Pennon","Sail")
def belly(p,t,u):
    band=step(-1.9,-.861,p.y)
    chest=step(.887,-.216,p.z+sin(3.6*p.y)*.128-.74*step(1.,3.,p.y))
    back=pigment(ink,lapis,step(-.196,1.92,p.z))
    china=pigment(flour,'ffe2a9',.816*step(-.283,-1.97,p.y))
    return pigment(back,china,band*chest)
def trunk():
    m.tube([(0,-4.,.698),(0,-2.61,.113),(0,-1.232,-.151),(0,.376,-.103),
            (0,2.718,-.048),(0,4.31,-.12),(0,5.998,-.349)],
           [(.813,1.),(2.011,1.913),(2.221,2.287),(2.08,2.091),
            (1.416,1.292),(1.121,.743),(.21,.077)],lapis,17,2,paint=belly)
    m.orb((0,.248,1.477),(1.921,3.472,.814),lapis,14,8,(-.237,0,0),
          grad=lambda p,t,u:pigment(ink,sky,.686*step(.733,2.31,p.z)))
    for i in range(5):
        x=.537*(i-2)
        m.orb((x,2.382+abs(x)*.476,1.37-.336*x*x),(.613,1.957-.227*x*x,.243),lapis if i%2 else ink,
              8,4,(-.449,.16*x,.059*x))
def face():
    m.set('Cheek')
    def crown(p,t,u):
        cheek=step(-2.541,-3.63,p.y)*step(.868,-.28,p.z)
        brow=step(-4.42,-5.27,p.y-.31*p.z+.34*abs(p.x))*step(1.31,2.22,p.z)
        hue=pigment(ink,sky,step(.35,2.893,p.z))
        return pigment(hue,pigment(throat,tawny,step(.262,-1.317,p.z)),max(cheek,brow))
    m.orb((0,-3.348,.641),(2.136,2.301,2.136),ink,22,14,grad=crown)
    for s in [-1.,1.]:
        r=Euler((.0,-s*.087,-s*.781)).to_matrix()
        p=V((s*1.482,-4.752,1.024))
        m.orb(p,(.264,.714,.753),ink,12,7,r)
        m.orb(p+r@V((s*.049,0,0)),(.274,.62,.664),'984725',12,7,r)
        m.orb(p+r@V((s*.087,0,.058)),(.297,.592,.592),black,13,7,r)
        m.orb(p+r@V((s*.361,-.158,.244)),(.077,.167,.173),'fffced',9,5,r)
        m.orb(p+r@V((s*.329,.219,-.239)),(.051,.083,.09),'82c2f1',7,4,r)
        m.tube([(s*.111,-5.065,.151),(s*1.083,-4.961,.379),(s*1.624,-4.43,.289)],
              [.227,.269,.031],tawny,7)
    for j in range(2):
        m.tube([(0,-5.18,.576),(0,-5.811,.649+.074*j),(0,-6.769,.412+.068*j)],
               [(.96-.13*j,.19+.173*j),(.574,.263),(.018,.043)],
               straw if not j else ink,9,2)
def plume(s,idx):
    t=idx/4.
    x=.067+.357*idx
    u=.179+.466*t
    y=9.0+1.6*t+3.898*t**8
    tip=s*(1.05*x+2.16*t+.66*t**8)
    def mark(p,a,k):
        spot=step(6.83,7.317,p.y-.239*abs(p.x))
        spot*=1.-step(7.821,8.751,p.y-.243*abs(p.x))
        tone=pigment(ink,lapis,.11+.12*cos(2.*a))
        return pigment(tone,flour,spot if idx<4 else .0)
    m.tube([(s*x*.47,2.84,-.01),(s*x,5.861,-.119-.106*t),
            (tip*.847,8.53,-.19-.16*t),(tip,y-.362,-.245-.256*t),(tip,y,-.258-.247*t)],
            [(.426,.129),(.806,.114),(.73-.14*t,.078),(.532-.382*t,.07),(.113,.036)],ink,
            7,2,paint=mark)
def train(s,side):
    key='Sickle'+side
    bones.append((key,'Fork',(s*.622,3.887,-.21)))
    m.set(key)
    for i in range(5):plume(s,i)
def wing(s,side):
    pivot='Bow'+side
    wrist='Wrist'+side
    pin='Quill'+side
    bones.extend([(pivot,'Sail',(1.351*s,-.783,.668)),(wrist,pivot,(6.918*s,-1.61,1.07)),
                  (pin,wrist,(11.455*s,-.987,1.079))])
    def key(p):
        a=step(5.818,8.244,abs(p.x))
        b=step(10.14,13.48,abs(p.x))
        return {pivot:1.-a,wrist:a*(1.-b),pin:b}
    def point(x,y,z):return (s*x,y,z)
    m.set(key)
    m.tube([point(1.211,-.047,.923),point(3.842,-.481,1.138),
            point(6.9,-1.003,1.183),point(10.531,-.434,1.119),
            point(14.76,1.08,.819),point(18.74,4.33,.204)],
        [(1.294,.659),(2.09,.722),(1.81,.481),(1.62,.368),(1.113,.201),(.113,.06)],
        ink,11,2,axis=Y,paint=lambda p,a,t:pigment(ink,sky,.734*step(.717,1.64,p.z)))
    for i in range(13):
        t=i/12
        u=step(5.,13.,i)
        root=1.518+10.412*t
        edge=1.849+12.791*t+4.621*u*u
        ey=4.673-1.316*sin(pi*t)+.143*t
        sy=-.144-.839*sin(pi*t)
        sz=.787+.323*sin(pi*t)-.19*u
        w=.926-.096*u
        # convex lead, tapered outer primaries
        points=[point(root,sy,sz),point(root+.317*(edge-root),sy+.289*(ey-sy),sz+.097),
                point(edge-.343-.728*u,ey-.677,sz-.411),point(edge,ey,sz-.812+.259*u)]
        def vane(p,a,k):
            hue=pigment(ink,lapis,.167+.241*cos(2*a))
            return pigment(hue,'758fa6',.239*step(.721,1.,k))
        m.tube(points,[(.663,.122),(w,.164),(w*.878,.123),(.18-.129*u,.051)],
              ink,7,2,axis=X,paint=vane)
        m.tube([V(q)+Z*.116 for q in points[1:]],[.049,.036,.008],lapis,4)
        m.orb((s*(root+.337*(edge-root)),sy+1.376,sz+.347),(.942,1.729-.438*u,.208),
              lapis if i%3 else sky,8,4,(-.28,.08*s,-s*t**1.9*.97))
    m.set(pivot)
    m.orb(point(2.328,-.011,1.273),(1.247,2.154,.846),lapis,12,7,(-.191,-s*.18,.0))
    for i in range(4):
        m.orb(point(2.16+.708*i,.334,1.956-.052*i),(.677,1.231,.121),sky if i%2 else lapis,
              7,4,(-.312,.0,.0))
if __name__=='__main__':
    begin()
    trunk()
    face()
    for s,side in [(1.,'L'),(-1.,'R')]:
        train(s,side)
        wing(s,side)
    m.object(rig('BarnSwallow',bones))
    print("Hirundo",sum(len(f)-2 for f in m.f),"triangles",len(bones),"joints")
    finish('actors/swallow')
