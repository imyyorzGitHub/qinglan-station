"""小鲸鱼。A school satchel and the little enamel charm Granny calls her by.
Centimetres in the satchel frame. The flap looks toward positive Y.
"""
from atelier import *
from workwear import seam,pattern

origin=(-13.12,11.14,76.56)
tilt=(.02,-.21,.58)
pin=V((-6.016,6.192,2.792))
pivot=V(origin)+Euler(tilt).to_matrix()@pin
gold='ffc050'
brass='c47629'
raw='f1b461'
chestnut='874321'
thread='ffcd85'

def make(o):
    def local(mesh):
        return mesh.set('Pouch').transform(origin,tilt)
    m=local(o.main)
    met=local(o.metal)
    ink=local(o.strands)
    folded=local(o.folds)
    def start():return len(m.v),len(m.f)
    def burnish(p,t,a):
        # Warm colour on the grain, darkened at the turned corners.
        q=.42+.48*cos(t*2.+.17)+.121*sin(3.17*a+t*3.)
        return pigment('733622','a55328',q)
    m.orb((0,0,0),(9.51,4.32,7.75),chestnut,24,12,power=.48,tilt=.47,grad=burnish)
    # A thin, pleated gusset at each side. The straps are held by
    # rivets through folded loops, just outside the piping.
    for side in [-1.,1.]:
        for k in [-1,1]:
            path=[(9.042*side,2.263*k,5.321),(9.338*side,2.674*k,3.69),
                  (9.337*side,2.641*k,-.041),(9.213*side,2.543*k,-4.517),
                  (8.684*side,2.164*k,-6.142),(7.131*side,1.914*k,-7.192)]
            folded.tube(path,.17,'612d1b',n=6,axis=Y,res=2)
            seam(ink,[V(j)+X*(.168*side)+Y*(.168*k) for j in path],raw,.057,.723,X*side)
        folded.tube([(9.271*side,.0,-2.891),(9.457*side,.0,.0),(8.991*side,.0,3.892),
            (9.141*side,-.182,5.526)],[(1.16,.197),(1.33,.387),(1.329,.61),(1.272,.45)],
            'a25129',n=10,axis=Y,res=2)
        met.hoop((8.785*side,.0,5.804),(1.621,1.394),.242,gold,n=14,m=6,u=Y,v=Z)
        met.orb((9.716*side,0,-.417),(.36,.584,.584),gold,9,6)
        met.orb((9.726*side,.0,2.687),(.342,.536,.536),brass,8,6)
    corner=start()
    m.orb((0,.63,-.45),(9.24,4.37,7.07),'bd693b',24,12,power=.43,tilt=.45,
          grad=lambda p,t,a:pigment('70331e','c9773c',.62+.31*cos(2.*t+.18)+.117*sin(3.*a-3.*t)))
    wall=pattern(m,*corner)
    bottom=[(-8.563,.0,.0),(-8.571,.0,-2.241),(-8.487,.0,-4.169),
            (-8.116,.0,-5.631),(-7.291,.0,-6.567),(-5.316,.0,-6.981),
            (-2.983,.0,-7.07),(.0,.0,-7.107)]
    lower=curve(bottom+[(-x,y,z) for x,y,z in bottom[-2::-1]],3)
    folded.tube([wall(p,Y) for p in lower],.116,chestnut,n=5,axis=Y)
    seam(ink,[wall((x*.95,.0,z+.379),Y,.073) for x,y,z in lower],raw,.051,.807,Y)
    # The flap is worn smooth at its lip. A contrasting line rolls
    # around the corners, set just below the running stitch.
    corner=start()
    def flap(p,t,a):
        shade=.42+.34*cos(t*2.)+.113*cos(2.173*t-3.177*a)-.287*a
        return pigment('844125','c57235',shade)
    m.orb((0,1.59,3.34),(9.41,4.37,4.39),'af6133',28,14,power=.41,tilt=.45,grad=flap)
    leather=pattern(m,*corner)
    left=[(-8.94,0,4.77),(-8.976,0,3.488),(-8.765,0,2.123),(-8.428,0,1.127),
          (-7.521,0,.461),(-5.414,0,.078),(-2.712,0,-.169),(.0,.0,-.302)]
    curved=curve(left+[(-x,y,z) for x,y,z in left[-2::-1]],3)
    folded.tube([leather(p,Y,.063) for p in curved],.148,chestnut,n=6,axis=Y)
    folded.tube([leather(p,Y,.137)+Z*.017 for p in curved],.088,raw,n=4,axis=Y)
    seam(ink,[leather((x*.939,.0,z+.493),Y,.092) for x,y,z in curved],thread,.066,.776,Y)
    for side in [-1.,1.]:
        p=leather((7.791*side,0.,1.979),Y,.078)
        o.stud(met,p,.371,brass,True)
    # Give the clasp a real pass-through and pressed holes.
    corner=start()
    m.orb((.0,5.777,1.319),(1.693,.751,4.462),'863e21',16,9,power=.46,tilt=.518)
    tab=pattern(m,*corner)
    for depth,col in [(.0,'55281d'),(.271,'cf7642')]:
        m.orb((.0,5.904+depth,-1.34),(1.982,.47,1.954),col,14,8,power=.573,tilt=.56)
    for side in [-1.,1.]:
        seam(ink,[tab((1.134*side,.0,z),Y,.064) for z in [.06,1.89,3.574,4.982]],
             raw,.051,.67,Y)
    for z in [1.453,2.41,3.461]:
        ink.orb(tab((.0,.0,z),Y),(.157,.091,.243),'542718',7,4)
    o.stud(met,(.0,6.693,-1.147),1.024,gold,True)
    # A small embossed return address: a letter with a red wax seal.
    def stamp(u,v):
        return leather((4.784+u,.0,3.366+v+.144*u),Y,.107)
    edges=[(-2.218,-1.48),(-2.218,1.49),(2.218,1.49),(2.218,-1.48),(-2.218,-1.48)]
    for a,b in zip(edges,edges[1:]):
        ink.tube([stamp(mix(a[0],b[0],j*.2),mix(a[1],b[1],j*.2)) for j in range(6)],.114,'eaa85d',n=5,axis=Y)
    for s in [-1.,1.]:
        ink.tube([stamp(2.162*s,1.417),stamp(1.11*s,.606),stamp(.0,-.23)],.119,raw,n=5,axis=Y)
    met.orb(stamp(.0,-.291),(.544,.273,.533),'c52a1f',9,6)
    met.orb(stamp(.0,-.291)+Y*.183,(.329,.13,.33),'ff6240',8,5)
    # The hinge stays attached. A second oval link and the pendant
    # swing from it in the moving frame of the bag.
    boss=leather(pin,Y,.178)
    o.stud(met,boss,.687,brass,True)
    met.hoop(pin+Z*.532,(.659,.763),.165,gold,n=14,m=6,u=Y,v=Z)
    charm(met,ink)
    for mesh in (ink,met,m,folded): mesh.transform()

def charm(m,ink):
    m.set("Whale")
    ink.set("Whale")
    m.hoop(pin-Z*.411,(.617,.814),.148,gold,n=14,m=6,u=X,v=Z)
    m.hoop(pin-Z*1.541,(.522,.761),.134,brass,n=12,m=5,u=Y,v=Z)
    c=pin-Z*3.677+Y*.247
    m.orb(c,(2.423,.781,1.763),gold,15,8)
    m.orb(c+Y*.151,(2.279,.808,1.612),'3d9197',15,8)
    m.orb(c+V((.316,.28,-.72)),(1.742,.697,.817),'ffefc2',12,6)
    m.orb(c+V((.013,.969,-.021)),(.662,.211,.354),'266579',10,5,(.0,-.398,.0))
    ink.orb(c+V((1.269,.867,.189)),.212,'312227',8,4)
    ink.orb(c+V((1.229,.998,.286)),.086,'fff8d7',6,3)
    points=[c+V(j) for j in [(-1.31,.06,-.53),(-2.291,.0,-.362),(-2.989,.0,.403),(-3.048,.0,1.267)]]
    m.tube(points,[.928,.766,.491,.27],'267481',n=9,axis=Y,res=2)
    for s in [-1.,1.]:
        a=c+V((-3.051+.623*s,.0,1.575))
        m.orb(a,(1.061,.394,.529),gold,9,5,(.0,-.742*s,.0))
        m.orb(a+Y*.091,(.94,.396,.431),'60b1a8',9,5,(.0,-.742*s,.0))
