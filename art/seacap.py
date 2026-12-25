"""A white summer cover for the Swallow. The shipwright wears a faded
blue one from his days at sea. Coordinates in centimetres before fitting.
"""
from atelier import V, X, Y, Z, TAU, pi, sin, cos, step, pigment

def shape_hair(x,y,z):
    # Hold the roots underneath the sweatband. Allow the loose ends to
    # follow the separate Bob/Locks bones when the wind swings the hair.
    r=(x*x+y*y)**.5
    if z>136. and r>14.731:
        k=step(137.41,143.5,z)
        f=1.+(14.731/r-1.)*k
        x*=f
        y*=f
    return x,y,z


def cover(a):
    captain=a.name=='Lan'
    navy='213352' if captain else '2c566e'
    twill='394869' if captain else '4b7c90'
    edge='111e40' if captain else '1b364c'
    cloth='fff7dc' if captain else '72a7b0'
    fold='d2cabc' if captain else '3f7790'
    stitch='ebba58' if captain else 'd08d43'
    brass='f5b945' if captain else 'd38b39'
    shine='fff097'
    m=a.weave.set('Hat')
    met=a.metal.set('Hat')
    m.rings([(143.77,15.98,16.31),(143.93,16.96,17.03),
        (144.51,17.61,17.54),(145.61,17.66,17.88),(148.61,17.56,17.95),
        (150.33,17.38,17.86),(151.1,16.84,17.46)],navy,40,
        paint=lambda p,t,k:pigment(edge,twill,.283+.305*step(.25,.37,k)+.084*cos(t*11.1)))
    m.hoop((0,0,144.47),(17.54,17.53),.153,edge,46,6)
    m.hoop((0,0,149.38),(17.61,17.925),.155,twill,46,6)
    def fit(v,t,k):
        pleats=sin(t*16.+2.7*k)+.47*cos(t*23.-2.*k)
        pull=(.36 if not captain else .253)*(1.-step(.31,.845,k))*pleats
        return V((v.x+pull*sin(t)+.864*k*k,v.y-pull*cos(t),
            v.z-.133*v.y+.38*sin(t*3.+k*4.)+.14*cos(t*7.)+.133*pleats))
    def dye(p,t,k):
        return pigment(fold,cloth,.176+.793*step(.09,.663,k)+
            .117*cos(t*16.+2.7*k)+.063*cos(t*23.-2.*k))
    m.rings([(148.3,16.72,16.65,0,.74),(149.44,17.26,17.43,0,.227),
        (150.8,18.94,19.74,0,-.26),(153.93,20.21,21.27,0,-1.21),
        (155.85,20.75,22.035,0,-1.23),(157.21,20.41,21.56,0,-1.08),
        (158.73,18.16,19.32,0,-.53),(159.48,14.13,15.11,0,-.184),
        (159.56,8.92,9.41),(159.26,5.1,5.54),(159.01,.556,.622)],cloth,62,
        smooth=2,warp=fit,paint=dye)
    m.hoop((0.,-1.206,155.85),(20.81,22.08),.159,cloth,80,6,
        warp=lambda p,t:fit(p,t,.4))
    # Rolled leather edge, ochre cotton saddle stitches and dark lining.
    def bill(t,r,z):
        x=14.86*r*sin(t)
        y=-14.67-11.56*r*cos(t)
        h=145.621-.803*r*cos(t)-.672*r*r*sin(t)**2
        return V((x,y,h+z))
    loops=[[bill(t*TAU/46,r,z) for t in range(47)] for r,z in
        [(.004,-.451),(.413,-.562),(.795,-.617),(.958,-.526),(.988,-.377),
         (1.,.039),(.993,.336),(.952,.536),(.808,.654),(.505,.72),(.074,.645),(.004,.62)]]
    m.cloth(loops[:6],edge,reverse=True)
    m.cloth(loops[5:],lambda p,t,k:pigment(navy,twill,.166+.465*k),reverse=True)
    def rim(r,z):return [bill(t*.052,r,z) for t in range(-34,35)]
    m.tube(rim(.998,.066),.161,edge,6)
    m.tube(rim(.986,.384),.117,'71432b',6)
    for j in range(-14,15):
        m.line(bill(.105*j-.028,.932,.611),bill(.105*j+.028,.932,.611),.071,stitch,5)
    # Three physical strands, passing alternately over and under. A single
    # rope in a shadowed channel behind them carries the tension.
    def cord(u):
        t=u*.901
        radial=V((sin(t),-cos(t),0))
        return radial,radial*18.611+Z*(146.83+1.04*u*u)
    met.tube([cord(j/22.)[1] for j in range(-22,23)],.44,'905226',6,axis=Z)
    for j in range(3):
        braid=[]
        for i in range(121):
            u=i/60.-1.
            n,centre=cord(u)
            phase=u*TAU*3.892+j*TAU/3.
            braid.append(centre+n*(.223+.261*sin(phase*2.))+Z*(.395*cos(phase)))
        met.tube(braid,.212,brass,5,axis=Z,
            paint=lambda p,t,k:pigment(brass,shine,.37+.257*cos(t*2.+k*8.)))
    for s in [-1,1]:
        n,c=cord(s)
        east=V((-n.y,n.x,0))
        met.orb(c,(1.57,1.014,1.461),'9e6025',14,8,(0,0,.901*s))
        met.hoop(c+n*.614,1.167,.173,brass,20,5,east,Z)
        met.orb(c+n*.836,(.888,.353,.877),brass,14,8,(0,0,.901*s))
        met.orb(c+n*1.162+Z*.348-east*.176,.156,shine,7,4)
    # The crown carries a small enamel port badge.
    disc=V((0,-23.452,155.79))
    met.orb(disc,(3.57,.756,4.015),navy,24,12)
    met.hoop(disc-Y*.377,(3.227,3.571),.145,brass,32,6,X,Z)
    def on(x,h):return disc+V((x,-.773+.026*(x*x+h*h),h))
    met.hoop(on(0,1.81),.678,.196,brass,18,6,X,Z)
    met.line(on(0,1.146),on(0,-1.76),.25,brass,9)
    met.line(on(-1.48,.484),on(1.48,.484),.189,brass,8)
    met.tube([on(-2.29,-.444),on(-1.756,-1.464),on(0,-2.251),
              on(1.756,-1.464),on(2.29,-.444)],
              [.074,.338,.387,.338,.074],brass,8,3)
    for s in [-1,1]:
        met.orb(on(s*1.464,.484),.239,brass,9,5)
        met.line(on(2.27*s,-.451),on(1.561*s,-.916),.142,brass,6)
