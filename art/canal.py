"""The ridge aqueduct. Turntables carry bent strips on two iron hoops.
The gutters and their hydraulic mesh use the same centre line in metres.
"""
from props import *

cider='bf6537'
cut='e99b56'
umber='6a3528'
sole='3e454a'
seal='163b3a'
copper='bd6838'
shine='ffbf4d'
bronze='905126'
pickle='37766d'
duck='68a18e'
peel='f78a24'

def profile(bend):
    if not bend:return [(0,73.8,0),(0,0,0),(0,-73.8,0)]
    r=40
    p=[(0,73.8,0)]
    for j in range(17):
        a=.5*pi*j/16
        p.append((r-r*cos(a),r-r*sin(a),a))
    p.append((73.8,0,.5*pi))
    return p

def band(m,route,sx,w,z,d,c,k=.0):
    """Bevel the lip and bottom of each curved plank individually."""
    a=sx-.5*w
    b=sx+.5*w
    h=z+d*.5
    l=z-d*.5
    k=min(k,w*.44,d*.44)
    shape=[(a+k,l),(b-k,l),(b,l+k),(b,h-k),(b-k,h),(a+k,h),(a,h-k),(a,l+k)] if k>.001 else [(a,l),(b,l),(b,h),(a,h)]
    prev=[]
    for j,(x,y,t) in enumerate(route):
        row=[]
        for xx,zz in shape:
            uv=(j/(len(route)-1),xx*.01)
            q=(x+xx*cos(t),y+xx*sin(t),zz)
            color=c if not callable(c) else c(x,y,t,xx-sx,zz-z)
            row.append(m.pt(q,color,uv))
        if prev: m.bridge(prev,row)
        else: m.close(row,True)
        prev=row
    m.close(prev)

def cog(o,hi,face):
    m=o.Frame
    m.rings([(3.,43,43),(6.6,55,55),(10.2,55,55),(11.4,50,50)],seal,36)
    n=24
    for j in range(n):
        with o.at((0,0,0),j*TAU/n):
            m.box((0,55.5,8.14),(8.96,9.,4.6),face,edge=.68)
            if j%2:
                m.box((0.,45.,11.45),(14.2,14.4,3.),hi,edge=.64)
                o.Brass.orb((0.,46.4,13.),(2.443,2.443,.98),shine,9,4)
    m.rings([(9.2,46.1,46.1),(12.5,45.4,45.4),(12.8,42.4,42.4)],face,28)
    m.hoop((0.,0.,12.),40.25,1.58,bronze,32,5)
    m.rings([(12.4,37.,37.),(13.,34.,34.)],umber,28)
    m.hoop((0.,0.,12.99),35.91,.57,shine,32,5)
    for j in range(8):
        with o.at((0,0,0),j*pi*.25):
            m.box((0.,22.7,13.5),(5.8,29.,4.4),bronze,edge=.51)
            m.box((0.,26.,15.7),(1.4,18.3,.92),shine)

def cartridge(key,bend):
    o=Object(key)
    cog(o,'2b615b',pickle)
    m=o.Frame
    course=profile(bend)
    band(m,course,0,64.1,15.9,6.34,cider,1.03)
    for j in range(-3,4):
        band(m,course,j*6.737,6.66,19.63,2.286,
             ['604139','7f5845','996647','9e694b','9b6d4d','81553e','65402f'][j+3],.426)
    for sign in [-1,1]:
        s=sign
        def colour(x,y,t,u,h):
            q=.5+.34*cos(t*5.7)+.145*sin(15.*t+37.*s)
            return shade(pigment('7e3722',cider,q),1.11+.147*h/10.-.089*s)
        band(m,course,28.8*s,10.8,27.93,21.26,colour,1.24)
        band(m,course,23.53*s,1.51,23.443,7.02,pickle,.56)
        band(m,course,29.*s,10.43,38.97,2.742,cut,.986)
        band(o.Furnish,course,24.31*s,2.225,40.34,1.14,'f9bf65',.46)
        band(o.Furnish,course,33.81*s,1.51,36.82,2.21,umber,.475)
        band(o.Furnish,course,33.99*s,1.23,29.19,2.53,bronze,.44)
        band(o.Furnish,course,33.91*s,1.65,17.16,2.177,bronze,.51)
        band(o.Furnish,course,30.51*s,1.1,40.365,.39,'d88234',.144)
    for a in [0.,pi*.5 if bend else pi]:
        with o.at((0,0,0),-a):
            m.box((0,69.41,12.88),(70.1,7.8,4.943),seal,edge=.87)
            for s in (-1,1):
                x=29.*s
                m.box((x,68.27,26.96),(13.87,10.7,31.7),seal,edge=1.383)
                m.box((x,66.57,26.96),(14.74,6.57,32.608),pickle,edge=.85)
                o.Brass.box((x,70.91,42.558),(12.18,2.1,1.8),shine,edge=.52)
                o.Brass.hoop((x,65.6,42.99),3.104,.896,seal,12,5)
                o.Brass.rings([(42.,2.65,2.65,x,65.6),(44.8,2.65,2.65,x,65.6),(45.3,2.06,2.06,x,65.6)],shine,6)
                o.Brass.orb((35.9*s,67.71,20.94),(1.22,2.63,2.162),copper,8,5)
                o.Brass.orb((35.9*s,67.71,34.14),(1.22,2.63,2.162),shine,8,5)
                for n in range(3):
                    u=44.+n*4.9
                    o.Brass.line((x-1.6,u,40.31),(x+1.6,u,40.31),.65,umber,5)
    # Red lacquer grips stay above the drive ring when the piece rotates.
    for s in (-1,1):
        if bend and s==1:continue
        with o.at((-.36,.43,0),.7854 if bend else 0.):
            x=50.6*s
            y=0.
            for u in [-1,1]:
                o.Brass.line((x,y+u*11.6,9.),(x,y+u*11.6,32.),2.7,seal,9)
                o.Brass.orb((x,y+u*11.6,32.5),4.63,copper,10,5)
                o.Brass.orb((x,y+u*11.6,34.8),(3.64,3.,3.),shine,8,6)
            o.Brass.tube([(x,y+d,33.6) for d in [-11,-8.5,0,8.5,11]],[3.9,4.12,4.61,4.13,3.91],coral,11,2)
            for u in [-1,1]:
                o.Brass.hoop((x,y+u*7.2,33.6),4.31,.927,cream,12,5,X,Z)
    o.done()

def supply():
    o=Object('Sluice')
    m=o.Frame
    for x,y in [(0,0),(148,0),(148,-148)]:
        m.rings([(-97.,69,69,x,y),(-41,73,73,x,y),(-10,68,68,x,y)],umber,18)
        for j in range(9):
            u=x+(j-4)*16.489
            d=147.-rnd(.1,1.7)
            m.box((u,y,-4.89),(16.43,d,13.7),shade('b47844',rnd(.83,1.2)),edge=.96)
            m.box((u-4.35,y,1.972),(.571,d-2.54,.32),shade(cider,rnd(.93,1.1)))
            for s in [-1,1]:
                if j%2: o.Furnish.orb((u,y+s*67.3,1.97),(1.971,1.97,.967),sole,7,4)
        m.rings([(-.4,66.8,66.8,x,y),(2.3,66.4,66.4,x,y),(3.1,62.57,62.57,x,y)],sole,34)
        m.hoop((x,y,4.),62.74,2.263,seal,32,6)
        m.hoop((x,y,5.444),63.06,.97,bronze,40,6)
        for j in range(4):
            a=x+59*(1 if j%2 else -1)
            b=y+59*(1 if j>1 else -1)
            m.rings([(1.5,9.7,9.7,a,b),(3.47,9.7,9.7,a,b),(4.79,8.31,8.31,a,b)],seal,10)
            m.rings([(4.36,5.,5.,a,b),(7.76,5.47,5.47,a,b),(8.7,4.181,4.181,a,b)],copper,6)
            o.Brass.hoop((a,b,5.262),6.66,.879,shine,12,6)
        for j in range(4):
            angle=j*pi*.5
            with o.at((x,y,0),angle):
                m.box((0.,72.75,-16.9),(145,4.43,14.77),umber,edge=.74)
                m.box((0.,72.75,-13.62),(139,4.92,4.061),cedar,edge=.82)
    for s in (-1,1):
        for j in range(5):
            a=49.15*s
            b=94+j*41.7
            m.box((a,b,-6.2),(42.87,41.1,114.),choice(rock),edge=3.3)
            m.box((a,b,48.54),(44.1,41.3,8.),'cfb27d',edge=1.69)
            for k in range(5):
                o.Furnish.orb((a+rnd(-19.,18.),b+rnd(-16.,16.),52.21),(rnd(2.,8.),rnd(1.66,5.),1.22),choice(['65773a','819b41','95ac46']),6,3)
        m.box((30.*s,183.,25.),(10.69,214.,40.31),cedar,edge=1.35)
        m.box((29.14*s,183.,44.71),(11.,214.,5.1),honey,edge=.879)
        for j in range(4):
            b=84+j*48.
            m.box((30*s,b,32.),(13.,11.,33.67),seal,edge=1.091)
            m.orb((30*s,b,48.2),3.19,shine,8,5)
        m.box((48*s,269,61),(24,34,197),oak,edge=2.)
        m.box((48*s,269,158),(31,43,15),soft,edge=1.6)
    for j in range(7):
        m.box(((j-3)*17,274,69),(16.7,15,111),shade(oak,rnd(.8,1.1)),edge=1.13)
    m.box((0,256,128),(151,16,15),wood,edge=1.7)
    m.box((0,174,14),(61,203,11),jade,edge=1.37)
    m.box((0,259,44.31),(55,15,56),seal,edge=2.43)
    m.hoop((0,249,38),22.,3.491,bronze,24,7,X,Z)
    m.hoop((0,248,38),18.,2.1,shine,24,6,X,Z)
    m.orb((0,248,38),(18.,1.11,18.),'26434c',16,7)
    for x,y in [(-68,-69),(216,69),(216,-214),(69,69)]:
        m.line((x,y,-71),(x,y,19),7.81,oak,10)
        m.hoop((x,y,11),7.99,1.58,seal,10,5)
        m.orb((x,y,19),(8.65,8.65,3.24),cut,10,4)
    o.done()

def drifting():
    o=Object('Sorrel')
    m=o.Held
    curve=[(-5.,0.,.0),(-3.41,2.69,-.12),(-1.1,4.14,.31),(.36,3.21,.39),(1.31,3.87,.64),
           (3.81,2.95,.47),(5.46,2.93,.84),(8.917,.0,2.371)]
    for s in [-1,1]:
        left=m.pt(curve[0],peel)
        centre=m.pt((curve[0][0],.0,.0),lemon)
        for j,(x,y,z) in enumerate(curve[1:]):
            right=m.pt((x,y*s,z+.075),coral if j<5 else cherry)
            middle=m.pt((x,.0,.211*z),lemon if j<4 else peel)
            if j: m.bridge([centre,left],[middle,right],False,flip=s>0)
            else:m.face(*(([left,right,middle])[::-s]))
            if j in [1,3,4]:
                m.line((x-1.,.0,z*.108),(x,y*.87*s,z*.872),.127,'fff8a1',5)
            left,centre=right,middle
    m.tube([(-8.31,.0,1.17),(-4.91,.0,.15),(-1.2,0,.17),(4.,.0,.374),(8.6,.0,1.42)],.187,lemon,6)
    o.done()

def mossbank():
    """Pebbles, cut stones, arrowhead leaves and irises. This model has the
    same dry floor on both sides of the first surge. Relative to the rack."""
    o=Object('Mossbank')
    m=o.Frame
    # A single 18 m strip would keep every tiny petal at full detail
    # when crossing either bridge. Split it into four shelves so that
    # the irises in front of the camera remain proper individual meshes.
    banks=[Object('Shoal%d'%i) for i in range(4)]
    shadows=[Object('Shoal%dMini'%i) for i in range(4)]
    def part(p):
        return int(max(0,min(3,(-p.y-205.)/449.)))
    hearths=[(-17.2,5.7),(-15.,5.30),(-12.,4.6),(-8.,4.16),(-4.,3.50),(-1.70,3.15),(.0,3.11),(3.81,3.11)]
    def top(z):
        for a,b in zip(hearths,hearths[1:]):
            if z<b[0]:return mix(a[1],b[1],(z-a[0])/(b[0]-a[0]))
        return 3.11
    def at(z,across=0,h=0):
        return V((148+14*sin(.63*z)+across,-1858-100*z,(top(z)-6.29)*100+h-7.1))
    slate=['797657','827c67','978566','8b786a','515553','776c58','73675c']
    jade=['365d44','46824c','4f7849','6a8139','95a549']
    def rockfall(x,z,w,k,bare=False):
        p=at(z,x,k)
        hue=choice(slate)
        h=w*rnd(.47,.93)
        a=rnd(-.841,.71)
        def patina(v,t,q):
            u=.41+.292*sin(3*t+.74)+.116*cos(q*14.)
            green=step(.231,.92,q+.29*u) if not bare else .0
            return shade(pigment(hue,'729341',green),.631+u*.16+.347*step(-.91,.719,q))
        n=part(p)
        span=(w*.97,w*rnd(1.053,1.57),h)
        rocks=banks[n]
        rocks.Frame.orb(p,span,hue,9,5,(.113,.114,a),power=.74,grad=patina,tilt=.74)
        # The submerged grit doesn't cast onto the path. The larger
        # stones keep their original outline and their individual moss.
        if k+h>-.1:
            shadows[n].Frame.orb(p,span,hue,5,3,(.113,.114,a),power=.74,grad=patina,tilt=.74)
        if not bare and w>=18:
            d=rocks.Furnish
            leaf=choice(jade[1:])
            for i in range(6):
                t=i*2.42
                q=p+V((.61*w*cos(t),.64*w*sin(t),h*.841))
                d.orb(q,(w*.481,w*.399,h*.267),leaf,7,4,rot=(.0,.171,t))
    def flax(p,k,flower):
        o=banks[part(p)]
        d=o.Furnish
        with o.at(p,rnd(0.,TAU),k):
            for j in range(11):
                a=2.392*j
                dist=rnd(9.,29.1)
                height=rnd(5.,28.)+5.
                hue=choice(jade)
                tip=pigment(hue,'c6d75f',rnd(.13,.71))
                with o.at((0,0,0),a):
                    prev=[]
                    for x,y,r in [(0,-2,.6),(dist*.31,height*.81,2.9),(dist*.81,height,1.91),(dist,height*.83,.06)]:
                        row=[d.pt((x,.931*r*s,y+(1-abs(s))*.861),pigment(hue,tip,step(0,height,y))) for s in [-1,0,1]]
                        if prev:
                            d.bridge(prev,row,False)
                            d.reverse_strip(prev,row)
                        prev=row
            if flower:
                for i in range(3):
                    with o.at((0.,0.,0.),2.41*i):
                        x=rnd(2.,14.)
                        z=rnd(27.,52.)
                        d.tube([(0.,0.,.0),(x*.41,0.,z*.64),(x,0.,z)],.684,jade[1],5,2)
                        d.orb((x,0,z),(3.,3.,2.),lemon,8,4)
                        for j in range(5):
                            with o.at((x,0,z),j*TAU/5):
                                d.orb((4.,0.,-.024),(3.1,1.79,1.244),milk if i!=2 else 'c3a4f6',6,3,(0.,-.279,.0))
    for s in [-1.,1.]:
        z=-16.46
        j=0
        while z<.913:
            w=rnd(17.,33.1)
            gap=abs(z+5.64)<1.01 or abs(z+2.02)<.57
            if not gap:
                h=rnd(-9.,1.8)
                x=s*rnd(98.,115.)
                rockfall(x,z,w,h,j%3==0)
                if j%4==1:
                    rockfall(x+s*7.,z+.33,w*.612,h+2.14)
                if j%3:
                    flax(at(z,x+13*s,h+7.),rnd(.63,1.17),j%6==1)
                if j%5==4:rockfall(x*.56,z+.14,w*.48,-3.)
            for k in range(4):
                rockfall(s*rnd(18.,91.),z+rnd(-.19,.19),rnd(5.,14.),rnd(-28.3,-19.),True)
            j+=1
            z+=.0256*w
    for s in [-1,1]:
        for j in range(5):
            rockfall(s*(41.+j*13.),-16.36+.122*j,23.+j,10.-j*.851)
        flax(at(-16.2,69.*s,21.),1.17,True)
    # Tongue and lip of the waterfall where the moving gate locks.
    m.box((148.,-226.,10.8),(63.,16.,9.66),oak,edge=.97)
    for s in [-1,1]:
        m.line((148.+s*32.,-227.,-69.),(148.+s*32.,-227.,11.9),4.653,umber,8)
        m.box((148.+s*31.,-227.,14.16),(10.,18.,9.62),seal,edge=1.63)
        m.hoop((148.+s*32.,-227.,-.87),4.609,1.38,copper,10,5)
    o.done()
    for section in banks+shadows: section.done()

def handwheel():
    # World X is the spindle axis. The copper drum at the opposite end
    # passes drive to a short rack. The palm grips are 36 cm apart.
    o=Object('Ratchet')
    m=o.Frame
    m.box((-18.5,0,-37.),(10.89,34.,18.5),oak,edge=1.5)
    for i in (-1,1):
        m.box((-18.5,i*11.5,-14.),(8.4,6.9,48.8),cedar,edge=1.)
        m.box((-18.5,i*11.5,9.76),(8.99,7.5,4.91),seal,edge=.94)
        o.Brass.line((-23.38,i*11.5,7.73),(-13.7,i*11.5,7.73),1.87,shine,8)
    m.line((-18.5,-11.5,-34.),(-18.5,11.5,-11.),3.7,seal,8)
    m.box((-18.5,0,11.),(11.06,29.5,5.),copper,edge=1.4)
    m.line((-22.,0,0),(-6.1,0,0),9.71,seal,16)
    for k in range(2):
        m.hoop((-8.-k*10.,0,0),9.35,1.35,shine,18,6,Y,Z)
    o.done()
    o=Object("SluiceWheel")
    m=o.Held
    m.line((-13.,0,0),(1.,0,0),4.49,pickle,16)
    m.hoop((.0,.0,.0),18.2,1.959,coral,42,9,Y,Z)
    m.hoop((.14,.0,.0),16.67,.539,cherry,36,5,Y,Z)
    for j in range(6):
        with o.at((.0,.0,.0),(j*TAU/6,.0,.0)):
            m.tube([(-1.,0,.0),(-1.1,6.,.0),(-.617,13.,.0),(.0,17.,.0)],
                   [2.3,1.717,1.462,1.843],copper,8,2)
            m.orb((.0,18.2,0.),(2.341,2.371,2.296),shine,10,6)
            if j in (0,3):
                m.line((.731,18.2,0.),(8.6,18.2,0.),1.34,seal,9)
                m.tube([(2.42,18.2,0.),(4.271,18.2,0.),(6.1,18.2,0.),(8.61,18.2,0.)],
                       [1.912,2.033,1.891,1.771],cherry,10,2,axis=Y)
                m.orb((8.91,18.2,0.),(1.29,1.936,2.01),shine,10,5)
    m.hoop((1.1,.0,.0),4.25,1.26,bronze,18,6,Y,Z)
    m.orb((1.69,.0,.0),(1.69,3.291,3.291),shine,10,5)
    o.done()
