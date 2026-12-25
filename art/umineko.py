"""Buoy, a black-tailed gull. A 46 cm bird with a 128 cm span.
The keel, nape, eyelids, scapulars and each remex carry their own weights.
The z-up export keeps all joints aligned to a common frame in Godot.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

snow='fffdf2'
china='e4e6ee'
cool='c3d0da'
base='8ba0b5'
slate='506582'
ocean='394967'
night='182237'
buff='fff6df'
curry='f19923'
sunny='ffcd36'
toast='bd5519'
black='2a2532'
red='e53922'
legs='f6ba29'
shins='df771f'
tea='98431d'

bones=[('Keel','',(0,0,18.6)),('Nape','Keel',(0,-6.7,23.08)),
       ('Brow','Nape',(0,-11.77,27.04)),('Jaw','Brow',(0,-15.2,26.18)),
       ('Eyes','Brow',(0,-14.,27.94)),('Smile','Brow',(0,-14.,27.94)),
       ('Fan','Keel',(0,8.71,19.31))]

m=Model('Umineko','Feather','Keel')
def blend(key,other,k):
    return {key:1.-k,other:k}
def body():
    # The rump transitions from a cool mantle to a narrow white rail.
    def breast(p,t,k):
        return pigment(pigment('bdbacc',snow,step(9.,16.9,p.z)),
            pigment(base,slate,step(12.3,15.1,p.z)),step(18.23,24.65,p.z)*step(-6.,.6,p.y))
    m.tube([(0,-13.8,20.67),(0,-12.,20.23),(0,-10.,19.45),(0,-5.52,18.64),(0,.04,18.11),
        (0,5.21,18.68),(0,10.58,19.31),(0,14.64,19.6),(0,16.47,19.65)],
        [(.03,.03),(3.,3.86),(4.441,5.17),(6.487,7.489),(7.294,7.763),
         (6.438,6.119),(4.336,3.06),(2.54,1.58),(.02,.034)],snow,36,3,paint=breast)
    m.set(lambda p:blend('Keel','Nape',step(18.95,23.41,p.z)))
    m.tube([(0,-6.,17.9),(0,-6.74,20.32),(0,-7.48,22.17),(0,-9.626,24.41),(0,-10.822,26.9)],
          [(4.139,3.8),(5.29,5.61),(5.826,5.618),(5.18,5.354),(4.3,4.334)],snow,32,3,
          paint=lambda p,t,k:pigment(china,snow,.328+.721*step(18.,25.,p.z)))
    # Slightly overhanging dark mantle covers the sliding fan at rest.
    m.set('Keel')
    m.orb((0,4.348,23.316),(5.861,9.622,1.981),slate,24,12,(-.27,0,0),
          grad=lambda p,t,a:pigment(slate,base,.291*step(2.,13.,p.y)))
    for s in (-1,1):
        for j in range(4):
            y=5.286+j*1.383
            m.orb((s*(4.88-.3*j),y,22.346-j*.39),(1.645,5.502,.862),pigment(slate,base,.26+j*.03),
                12,6,(-.31,-s*.172,s*.176))
def face():
    m.set('Brow')
    m.orb((0,-11.77,27.04),(5.86,6.46,5.64),snow,40,23,(-.024,.0,.0),tilt=.95,
          grad=lambda p,t,a:pigment(china,snow,step(21.4,26.51,p.z)))
    for s in (-1,1):
        m.set("Brow")
        for j in range(3):
            m.orb((s*(1.15+1.188*j),-7.364,30.55-.487*j),(1.395,2.436,.724),
                  pigment(china,snow,.96-.119*j),12,6,(-.212,s*.183,-s*.233))
        # Open eyes and closed eye arcs trade places during a blink.
        m.set("Eyes")
        with_eye=Euler((0.,-s*.21,-s*.447)).to_matrix()
        p=V((5.337*s,-14.0,27.94))
        for d,w,c in [(-.061,1.221,'c94826'),(.024,1.073,sunny),(.081,.943,night)]:
            m.orb(p+with_eye@V((s*d,0,0)),(.342,w*.94,w),c,22,12,with_eye)
        m.orb(p+with_eye@V((.435*s,-.239,.311)),(.094,.275,.288),snow,12,7,with_eye)
        m.orb(p+with_eye@V((.421*s,.198,-.256)),(.074,.136,.127),'9bc3c4',9,6,with_eye)
        m.set("Smile")
        m.tube([p+with_eye@V((s*(.239-.12*abs(k)),k*.893,.294-.445*k*k)) for k in (-1.,-.6,0.,.58,1.)],
               [.043,.104,.14,.11,.045],night,7,2)
    m.set("Brow")
    m.tube([(0,-15.3,27.28),(0,-17.75,27.25),(0,-18.698,27.07),(0,-20.136,27.01),
        (0,-20.8,26.97),(0,-21.451,26.93),(0,-22.478,26.659),(0,-22.98,26.1),(0,-22.89,25.82)],
        [(1.26,1.24),(1.071,.92),(.938,.73),(.774,.665),(.733,.681),(.731,.651),
        (.506,.497),(.191,.25),(.04,.03)],sunny,20,4,
        paint=lambda p,t,k:pigment(pigment(sunny,black,step(-20.106,-20.29,p.y)),red,step(-21.063,-21.2,p.y)))
    for s in (-1,1):
        m.orb((s*.838,-19.365,27.202),(.061,.416,.121),toast,9,6,(.064,0.,-.151*s))
    m.set("Jaw")
    m.tube([(0,-15.676,26.16),(0,-17.57,25.99),(0,-19.21,25.97),(0,-21.219,25.959),(0,-22.63,26.05)],
           [(1.14,.81),(1.028,.617),(.865,.359),(.666,.49),(.08,.1)],curry,18,5,
           paint=lambda p,t,k:pigment(pigment(curry,night,step(-20.066,-20.31,p.y)),red,step(-20.968,-21.16,p.y)))
    m.orb((0,-18.94,26.35),(.785,3.42,.085),'8e283b',14,6)
    m.orb((0,-17.965,26.388),(.62,1.654,.162),'ff8b70',12,6)

def feet(s,t):
    b,a,f="Thigh"+t,"Hock"+t,"Foot"+t
    x=s*2.48
    bones.extend([(b,"Keel",(x,0.,14.48)),(a,b,(x,.987,8.322)),(f,a,(x,-.757,1.247))])
    m.set(b)
    m.tube([(x,-1.212,15.3),(x,-.563,13.296),(x,0.,11.61),(x,.36,10.263)],
          [1.4,2.056,1.86,1.174],china,18,2)
    m.tube([(x,.267,11.23),(x,.842,9.2),(x,.987,8.322)],[.69,.528,.713],legs,12)
    m.set(a)
    m.orb((x,.987,8.322),(.728,.794,.972),legs,14,8)
    m.tube([(x,.987,8.322),(x,.327,5.449),(x,-.366,2.53),(x,-.757,1.247)],[.602,.47,.507,.674],legs,14,2,
           paint=lambda p,t,k:pigment(shins,sunny,.311+.632*step(.0,5.4,p.z)))
    # A little vermilion identification band on the right leg.
    if s<0:
        m.line((x,.41,5.657),(x,.038,4.181),.691,'ed3a1d',14)
        m.line((x,.337,5.432),(x,.291,5.225),.721,snow,14)
    m.set(f)
    toes=[]
    for j in [-1,0,1]:
        tip=(x+2.667*j,-6.413+1.321*abs(j),.289)
        mid=(x+1.926*j,-4.73+.948*abs(j),.372)
        near=(x+.589*j,-2.082,.479)
        toes.append((near,mid,tip))
        m.tube([(x,-.757,1.247),near,mid,tip],[.549,.489,.309,.197],legs,10,2)
        m.line(tip,(tip[0]+.163*j,tip[1]-.496,.148),[.167,.032],tea,7)
    m.tube([(x,-.757,1.247),(x,.32,.621),(x,.965,.41)],[.46,.29,.086],shins,9,2)
    for left,right in zip(toes,toes[1:]):
        rows=[]
        for k in (0,.25,.5,.75,1.):
            rows.append([V(p).lerp(V(q),k)+Y*(sin(pi*k)*.613*i)+Z*(.031*sin(pi*k)) for i,(p,q) in enumerate(zip(left,right))])
        m.cloth(rows,shins,reverse=True)
    m.set("Keel")

def remex(start,angle,length,half,main,reflect,shade_to,spot=False):
    # Curved vanes. Ivory terminal bars break up the slate primaries.
    frame=Matrix.Rotation(angle,3,'Z')
    def point(x,y,z):return V(start)+frame@V((x,y,z))
    d=length
    r=half
    path=[(-.14*r,-.014*d,.0),(-.063*r,.05*d,.035*d),(.0,.197*d,.049*d),
          (.0,.513*d,.024*d),(.015*r,.782*d,-.008*d),(.056*r,.896*d,-.021*d),
          (.12*r,.958*d,-.024*d),(.172*r,d,-.014*d)]
    dims=[(.27*r,.327),(.83*r,.551),(1.016*r,.481),(1.06*r,.419),(.978*r,.277),(.853*r,.226),
        (.59*r,.163),(.047*r,.064)]
    def colours(p,t,k):
        tone=pigment(main,reflect,max(.0,sin(t))*.104)
        tone=pigment(tone,shade_to,step(.591,.913,k))
        if spot:tone=pigment(tone,snow,step(.79,.834,k))
        return tone
    m.tube([point(*p) for p in path],dims,main,9,2,axis=frame@X,paint=colours)
    # Narrow shaft on the back and a smaller rounded greater covert.
    m.tube([point(x,y,z+w*.95) for (x,y,z),(_,w) in zip(path[1:-2],dims[1:-2])],[.092,.103,.071,.048,.019],
           pigment(main,snow,.264),5)
    sub=[(.0,-.11*d,.077),(.0,.04*d,.872),(.0,.282*d,.976),(.0,.401*d,.763),(.0,.581*d,.31)]
    tint=pigment(main,reflect,.53)
    m.tube([point(*p) for p in sub],[(.311*r,.348),(.962*r,.712),(1.05*r,.493),(.87*r,.463),(.174*r,.191)],
           tint,10,2,axis=frame@X,paint=lambda p,t,k:pigment(tint,reflect,k*.39))
def wing(s,t):
    # Primaries start at the wrist and overlap the secondaries in a fan.
    for i in range(20):
        u=min(1.,i/10.)
        k=max(.0,(i-10)/9.)
        x=4.59+26.581*u+10.217*k
        y=-4.751-.63*u-.673*sin(pi*u)+.523*k+5.036*k*k
        z=21.164+1.644*u+.775*sin(pi*u)-1.697*k-.03*(i%2)
        p=(s*x,y,z)
        bone='Pen'+t+str(i)
        bones.append((bone,'Keel',p))
        m.set(bone)
        a=-s*(.064+.399*u*u+.823*k)
        length=15.532+1.741*sin(pi*u*.943)+.74*u+7.111*k
        width=2.37-.21*u+.811*sin(pi*k)-.26*k
        main=pigment(base,ocean,.057*i) if i<13 else pigment(slate,night,step(11,17,i))
        other=pigment(cool,base,u*.677)
        tip=night if i>=13 else pigment(snow,cool,step(7,13,i))
        remex(p,a,length,width,main,other,tip,i>=15)
def train():
    for i in range(11):
        a=(i-5)/5
        b='Stern'+str(i)
        p=(2.291*a,8.716,19.336-.168*abs(a))
        bones.append((b,'Fan',p))
        m.set(b)
        # Dark subterminal tail band, visible with the fan open and shut.
        d=14.937-.881*a*a
        s=Matrix.Rotation(-a*.371,3,'Z')
        path=[(.0,y*d,z) for y,z in [(0.,-.121),(.321,.024),(.576,.241),(.643,.34),(.836,.46),(.912,.39),(.98,.33),(1.,.31)]]
        m.tube([V(p)+s@V(q) for q in path],[(r,.271) for r in [.89,1.37,1.72,1.812,1.786,1.626,1.148,.35]],
            snow,8,2,axis=s@X,paint=lambda p,t,k:pigment(snow,night,step(.32,.422,k)*(1.-step(.699,.791,k))))
def shoulders(s,t):
    joint='Root'+t
    bones.append((joint,'Keel',(s*3.495,-1.83,21.606)))
    m.set(joint)
    m.orb((s*5.482,-.321,21.976),(3.068,6.33,2.497),slate,22,12,(-.154,-s*.223,-s*.054),
        grad=lambda p,t,a:pigment(china,slate,step(19.71,22.51,p.z)))
    for k in range(4):
        m.orb((s*(4.983+.355*k),2.502+k*1.632,23.611-k*.714),(1.37,3.64,.591),
              pigment(slate,base,.161+.097*k),11,6,(-.341,.239*s,-.085*s))

if __name__=='__main__':
    begin()
    body()
    face()
    train()
    for s,t in ((1,'L'),(-1,'R')):
        feet(s,t)
        wing(s,t)
        shoulders(s,t)
    m.object(rig('Buoy',bones))
    print("Umineko",sum(len(f)-2 for f in m.f),len(bones),"joints")
    finish('actors/umineko')
