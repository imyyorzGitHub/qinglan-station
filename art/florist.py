"""Su's flower round. Model space is centimetres. The origin is the
wooden handle of the zinc pail and the pinch point on the stalk. Loose
fruits use an upright rest pose, with the heavy achene below the pappus.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

bone='ffedbe'
pearl='fffcdf'
tea='764023'
bronze='b2602a'
sun='ffd35c'
candle='fa9d23'
heart='ac4931'
rim='ffe4a3'
ink='1b4951'
viridian='18787a'
sage='5c8c43'
fern='45834c'
lime='b2c554'
denim='225772'

def handle(o):
    m=o.Imari
    m.paint(.763)
    # The bail turns in the two brass eyes. A walnut sleeve sits on the
    # metal wire, its turned collars keep fingers off the two clamps.
    m.tube([(.0,-13.,-23.7),(.0,-13.763,-17.31),(.0,-11.931,-5.71),
            (.0,-9.268,-1.86),(.0,-6.428,-.266),(.0,-4.17,.0),
            (.0,4.17,.0),(.0,6.428,-.266),(.0,9.268,-1.86),
            (.0,11.931,-5.71),(.0,13.763,-17.31),(.0,13.,-23.7)],.37,bronze,9,3)
    for s in (-1.,1.):
        with o.at((.0,-13.05*s,-23.731),(-pi/2*s,.0,.0)):
            m.orb((0,0,0),(1.732,1.76,.94),ink,12,6)
            m.orb((0,0,.827),(.985,.985,.659),sun,12,6)
            m.hoop((0,0,.782),1.527,.149,bronze,15,5)
    m.tube([(.0,y,0.) for y in [-5.127,-4.81,-4.53,-3.6,2.31,4.52,4.91,5.19]],
        [.517,1.147,1.294,1.195,1.225,1.287,1.133,.531],'9d481d',13,2,
        paint=lambda p,t,q:pigment('7e391b','dd883d',.363+.19*cos(t*2.6)+.1*p.z+.19*sin(p.y*1.913+t*3.1)))
    for y in (-4.517,-3.971,3.971,4.517):m.hoop((0.,y,0.),1.272,.158,sun if abs(y)>4.11 else tea,18,6,u=X,v=Z)

def pail(o):
    m=o.Imari
    m.paint(.721)
    def enamel(p,a,k):
        x,y,z=p
        copper=pigment('0d424b','1f9187',step(-39.,-19.,z))
        ambient=.932+.054*sin(a*9.+.67*sin(3*a))+.02*sin(z*3.)
        return shade(copper,ambient if k<.824 else ambient*.621)
    m.rings([(-41.31,9.081,9.081),(-41.131,10.,10.),(-40.35,10.527,10.527),(-22.51,12.764,12.764),
             (-21.531,13.135,13.135),(-21.347,12.687,12.687),(-24.712,11.751,11.751),(-29.336,11.451,11.451)],
             viridian,44,2,paint=enamel)
    for z,r,w,tone in [(-41.1,10.118,.541,bronze),(-39.387,10.647,.211,ink),(-38.6,10.73,.223,bone),
                        (-37.923,10.881,.107,rim),(-25.421,12.419,.306,ink),(-24.714,12.433,.256,rim),(-21.43,12.986,.591,bone)]:
        m.hoop((0.,0.,z),r,w,tone,42,6)
    # A daisy, with heart-shaped petals picked out in warm enamel.
    for a in [0.,pi*.5,pi,-pi*.5]:
        with o.at((0.,0.,0.),a):
            with o.at((.0,-11.862,-31.484),(.122,.0,.0)):
                for i in range(9):
                    with o.at((0.,0.,0.),(.0,TAU*i/9.,.0)):
                        m.orb((0.,.19,2.687),(.81,.276,1.561),pearl,9,5)
                m.orb((0.,-.281,0.),(1.364,.371,1.37),sun,11,6)
                m.orb((-.39,-.59,.337),(.341,.063,.22),bone,7,3)
            for i in (-1,1):
                m.orb((6.681*i,-9.629,-31.247),.473,candle,6,3)

def bract(m,o,x,y,w,c,bend=.22):
    p=V(o)
    along=V(x)
    across=V(y).normalized()
    normal=along.cross(across).normalized()
    for j in range(7):
        q=j/6
        point=p+along*q+normal*(bend*q*q-.087*q)*along.length
        a=w*pow(max(.0004,sin(q*pi)),.66)*(.53+.74*q)
        row=[]
        for u in (-1.,0.,1.):
            r=point+across*u*a+normal*abs(u)*a*.371
            row.append(m.pt(r,shade(c,1.052-.21*(1.-q)-.05*abs(u))))
        if j:m.bridge(old,row,False)
        old=row

def blossom(m,where,direction,r,shade_a,shade_b,count):
    up=V(direction).normalized()
    a=up.orthogonal().normalized()
    b=up.cross(a)
    for j in range(count):
        angle=TAU*j/count
        axis=a*cos(angle)+b*sin(angle)
        ray=axis*r*(.937+.177*sin(j*36.257))
        vertical=up.cross(axis)
        last=None
        for k in range(6):
            t=k/5
            curl=.295*t+.231*sin(pi*t)+.211*t*t*sin(6.84*j)
            pos=where+ray*t+up*curl*r
            width=r*min(.388,3.982/count)*(.041+.95*pow(max(.0,sin(pi*(t*.91+.025))),.697)*(.433+.77*t))
            color=pigment(shade_a,shade_b,step(.137,.939,t))
            row=[m.pt(pos+vertical*width*i+up*r*(.081*(abs(i)-.51)*t+.041*sin(j*28.+t*4.+i*1.37)),color)
                 for i in (-1.,.0,1.)]
            if last:m.bridge(last,row,False)
            last=row
    m.orb(where+up*r*.211,(r*.273,r*.273,r*.133),candle,9,5,Z.rotation_difference(up))
    for j in range(9):
        t=j*TAU/9
        m.orb(where+up*r*.324+(a*sin(t)+b*cos(t))*r*.161,.181*r**.44,sun,5,3)

def armful(o):
    m=o.Imari
    m.paint(.516)
    tones=[('c54023','ff7848',7),('feb94e','fffaaf',13),('e9c2a5','fff9e4',11),('75355d','ff7e8b',7),
           ('3e76b1','a0cdef',7)]
    for j in range(19):
        yaw=j*2.3999+.7
        x=V((sin(yaw),cos(yaw),.0))
        y=V((-cos(yaw),sin(yaw),.0))
        spread=rnd(4.472,12.071)
        p=x*spread*.355-Z*29.49+X*1.4
        middle=x*spread*.724-Z*19.89+X*4.316
        q=x*(spread+3.07)+V((13.762+rnd(-4.671,5.14),rnd(-2.93,2.471),rnd(-10.27,4.23)))
        m.tube([p,middle,q-Z*2.77,q],[.31,.236,.219,.167],choice([sage,fern]),6,2)
        for n in range(2):
            l=middle.lerp(q,rnd(.201,.665))
            along=(x*(3.+rnd(-3.,5.))+y*(4.37 if n==0 else -3.484)+Z*rnd(3.,7.))*.783
            bract(m,l,along,y+Z*.127+x*.27,rnd(1.2,2.27),choice([lime,'53a054','8eb740','3c8542']))
        if j<16:
            d=(x*.571+Z*.691+X*.181-Y*rnd(.016,1.)).normalized()
            ca,cb,n=tones[j%len(tones)]
            blossom(m,q,d,rnd(2.71,4.284),ca,cb,n)
        else:
            for l in range(5):
                v=q-Z*l*1.577+y*cos(3.*l)
                m.orb(v,(1.52,.991,1.991),choice(['5974c4','8ba3cc','8c68af']),7,4)
    m.paint(.116)
    # A single ribbon is tied around one stem.
    for s in (-1.,1.):
        p=V((12.943,-6.07,-12.84))
        m.tube([p,p+V((2.741,3.17*s,3.92)),p+V((4.,5.*s,2.2)),p+V((2.34,3.14*s,-.639)),p],
               [.492,1.412,1.391,1.097,.523],'ff7659',8,4,ratio=.18)
        m.tube([p,p+V((3.811,1.711*s,-5.311)),p+V((4.281,4.813*s,-9.9)),p+V((3.661,6.914*s,-13.1))],
               [1.13,1.397,1.36,.319],'ee5136',8,4,axis=Y,ratio=.137)
    m.orb(p,1.449,'ff6141',9,4)

def fruit():
    # The origin is the junction of the achene and the bare stalk. Each
    # hair has a real taper so the sun can find it against a dark tree.
    o=Object('Silkparachute')
    m=o.Imari
    m.paint(.894)
    m.orb((0.,0.,.343),(.148,.144,.437),'99552b',5,3)
    m.line((.0,.0,.415),(.0,.0,2.543),.066,'ffe9bc',4)
    m.paint(.982)
    m.orb((.0,.0,2.569),(.327,.358,.237),pearl,6,3)
    for j in range(16):
        a=(j+.136*sin(5.743*j))*TAU/16
        r=1.743+.421*sin(31.347+j*2.41)
        w=V((cos(a),sin(a),.0))
        t=V((-sin(a),cos(a),.0))*.076
        bottom=Z*2.53
        middle=Z*2.791+w*(r*.581)
        top=Z*(3.591+.403*cos(12.1*j))+w*r
        row=[m.pt(bottom-u*t*.427,pearl) for u in (-1,1)]
        upper=[m.pt(middle-u*t,'fffaff') for u in (-1,1)]
        end=[m.pt(top-u*t*.149,'fffbdf') for u in (-1,1)]
        for pts in [[row[0],row[1],upper[1],upper[0]],[upper[0],upper[1],end[1],end[0]]]:
            m.face(*pts)
    o.done()

def stem(ground):
    o=Object('KnaveRoot' if ground else 'Whistleclock')
    m=o.Imari
    m.paint(.61)
    if ground:
        m.tube([(.0,.0,-4.1),(.1,.0,2.62),(.617,1.6,9.37),(1.271,.732,17.92),(1.,.0,32.071)],
               [.711,.591,.452,.426,.313],fern,8,3,paint=lambda p,t,k:pigment('588332','c0c95a',step(.13,.92,k)))
        tip=V((1.,0.,32.01))
        for i in range(11):
            a=i*2.399
            radial=V((cos(a),sin(a),0))
            across=V((-sin(a),cos(a),0))
            start=Z*1.671
            tone=choice(['67913e','639c3d','348348','91aa3b'])
            old=None
            for j in range(15):
                t=j/14.
                mid=start+radial*(11.+6.*sin(a*2.81))*t+Z*(7.1*t+4.451*sin(t*pi)+2.671*t*sin(i))
                w=(.14+.71*t)*(.166 if j%2 else 3.4)*sin(pi*t)
                row=[m.pt(mid+across*u*w+Z*.461*abs(u)-radial*abs(u)*w,shade(tone,.83+.31*t+.196*(1-abs(u))))
                      for u in (-1,0,1)]
                if old:m.bridge(old,row,False)
                old=row
        side=V((-8.73,4.317,18.216))
        m.tube([(0.,0.,0.),(-2.,1.71,9.41),side],.326,sage,7,2)
        m.paint(.511)
        blossom(m,side,(-.413,.32,.791),3.946,candle,'ffd92a',21)
        blossom(m,side+Z*.47,(-.413,.32,.791),2.471,'f5830e',sun,14)
    else:
        m.tube([(1.11,.63,-9.83),(.34,.21,-4.71),(.0,.0,.0),(-.311,.0,6.88),(-.642,-.817,12.47),(.0,.0,17.487)],
               [.147,.282,.321,.293,.268,.224],fern,8,4,paint=lambda p,t,k:pigment('427641','cadb63',k))
        bract(m,(.0,.0,1.71),(-3.,-.19,6.4),(.0,-1.,0.),1.131,lime)
        tip=V((.0,.0,17.48))
    m.paint(.629)
    m.orb(tip,(1.371,1.361,1.46),'e3cd82',10,5,grad=lambda p,t,k:pigment('71882a','fff2be',step(-1.,.71,p.z-tip.z)))
    for j in range(9):
        a=j*TAU/9
        d=V((sin(a),cos(a),0))
        m.tube([tip-Z*1.133,tip-Z*1.381+d*1.064,tip-Z*2.396+d*2.031],
               [.19,.469,.062],sage,5,2,axis=V((-cos(a),sin(a),.0)),ratio=.34)
    o.done()

if __name__=='__main__':
    begin()
    random.seed(533614)
    o=Object('BluebellCan')
    handle(o)
    pail(o)
    armful(o)
    o.done()
    fruit()
    stem(False)
    stem(True)
    finish('props/florist')
