"""Hand cut apricot blossoms. Measurements in centimetres, Z is up.
The flowers are made from the same paper template at three scales."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from fairs import foil, starlet, linen, teal, yellow, white

tones=[('f04958','ffd0ca'),('e88748','fff7d7'),('e4552b','ffc895'),('c53753','fea6ae')]

def corolla(o, color=0, close=False):
    # One petal is faintly heart-shaped, with a pink fold and a notch.
    # Each whole blossom is a little under ten centimetres across.
    m=o.Feather
    c0,c1=tones[color]
    for i in range(5):
        a=i*TAU/5.
        u=V((cos(a),sin(a),0.))
        v=V((-sin(a),cos(a),0.))
        rows=[]
        for t,w in ((.456,.48),(1.8,1.221),(3.41,1.856),(4.27,1.538),(4.803,.794)):
            height=t*t*.061-.14*t+.107*sin(a*3.)
            row=[]
            for j in [-1.,-.49,.0,.49,1.]:
                notch=(.484 if t>4.7 and j==.0 else .0)
                r=t-j*j*.363*t/4.92-notch
                p=u*r+v*w*j+Z*(height+.409*j*j+.234*j)
                row.append(p)
            rows.append(row)
        m.cloth(rows,lambda p,u,v: pigment(c0,c1,.922*v+.148*abs(u-.5)),flip=True,reverse=True)
    m.orb((0.,.0,.32),(1.196,1.196,.81),yellow,11,5)
    for i in range(8 if close else 5):
        a=i*TAU/(8 if close else 5.)
        u=V((sin(a),cos(a),.0))
        p=u*1.348+Z*(1.214+.389*sin(a*3.))
        if close: m.line(u*.46,p,.09,linen,5)
        m.orb(p,(.266,.266,.283),white if i%2 else 'ffca32',7,4)

def petiole(m,base,direction,width,col,up=Z):
    a=V(base); d=V(direction)
    lower=d.cross(up).normalized()*width
    m.cloth([[a+d*t+lower*w*j+up*(.463*sin(pi*t)-.48*abs(j)*w) for j in (-1,0,1)]
        for t,w in ((0.,.01),(.31,.77),(.527,1.),(.8,.593),(1.,.017))],
        lambda p,u,v:pigment(shade(col, .82),col,.58*v+.481*(1.-u)),reverse=True)

def wreath():
    o=Object("Circlet")
    m=o.Feather
    # Two vines tied together, with apricot stones and golden wire.
    for side in [-1.,1.]:
        ring=[]
        for i in range(72):
            a=TAU*i/72.
            z=.469*side*sin(12.*a)
            r=19.62+.438*side*cos(12.*a)
            ring.append(V((sin(a)*r,-cos(a)*r,z)))
        m.tube(ring,.497,'538646' if side>0 else '367342',5,1,axis=Z,loop=True)
    for i in range(24):
        a=i*TAU/24.
        u=V((sin(a),-cos(a),0.))
        s=V((cos(a),sin(a),0.))
        x=19.64*u
        m.orb(x,(.634,.713,.776),yellow if i%4<2 else linen,9,5)
        petiole(m,x,s*5.44+u*2.31+Z*(.74+2.21*(i%2)),1.177,choice(leaves))
        if i%2: continue
        p=u*20.76+Z*(.35+.541*cos(a*4))
        m.orb(p,(.981,.946,.986),coral,9,5)
        with o.at(p,(1.104+.15*sin(i*2.),.0,a),.839 if i%6==0 else .657):
            corolla(o,[0,1,2,3][(i//2)%4])
        with o.at(19.72*u+s*3.32+Z*1.53,(.57,.0,a+.328),.42):
            corolla(o,1)
    o.done()
    for i in range(3):
        o=Object("Catch"+str(i))
        corolla(o,i,True)
        o.done()
    o=Object("Pinstring")
    m=o.Feather
    m.line((.0,.0,.0),(.0,.0,72.),.426,'aa6934',6)
    for z in [9.,24.,61.]:
        m.orb((.0,.0,z),(1.17,1.17,1.77),teal if z==24. else yellow,8,4)
    o.done()
    o=Object("Sigh")
    o.Feather.cloth([[(w*j,y,h+.08*j+.33*j*j) for j in (-1,0,1)]
        for w,y,h in ((.146,.27,.0),(2.183,2.266,.134),(1.768,4.87,.87))],
        lambda p,u,v:pigment('ed5365','ffdce2',v),reverse=True)
    o.done()
    o=Object("Circle")
    m=o.Glow
    for i in range(12):
        a=TAU*i/12.
        m.tube([(cos(t)*38.,sin(t)*38.,.0) for t in (a-.167,a,a+.167)],1.61,'ffd485',5,1,axis=Z)
        m.orb((cos(a+.27)*38.,sin(a+.27)*38.,.0),1.4,linen,6,4)
    o.done()

def gathering():
    o=Object('Trug')
    m=o.Feather
    m.rings([(-6.8,10.4,8.3),(-5.6,11.57,8.69),(.0,14.22,11.1),
        (3.39,15.3,12.),(3.57,14.44,11.39),(-5.1,9.95,7.94)],'d38a46',32)
    for i in range(9):
        ring=[]
        z=-5.76+.994*i
        for j in range(48):
            a=TAU*j/48.
            q=.413*cos(pi*.5*j+i*pi)
            ring.append(((14.52+.44*z+q)*sin(a),-(11.411+.32*z+q)*cos(a),z))
        m.tube(ring,.631,'f4b575' if i%3 else 'da8741',5,1,axis=Z,loop=True)
    for i in range(24):
        a=TAU*i/24.
        m.line((11.56*sin(a),-9.14*cos(a),-6.21),(15.28*sin(a),-11.91*cos(a),2.8),.572,wood,5)
    for j in range(4):
        m.hoop((0.,0.,2.26+j*.68),(15.44,12.37),.68,
                ['d09453',teal,teal,linen][j],32,5)
    for side in [-1.,1.]:
        with o.at((side*15.13,0.,.33),side*pi*.5):
            m.tube([(-4.2,0.,-1.1),(-4.3,-1.6,3.6),(-3.72,-2.,5.2),
                (.0,-2.47,6.19),(3.72,-2.,5.2),(4.3,-1.6,3.6),(4.2,.0,-1.1)],.942,wood,7,3,axis=Y)
    for i in range(3):
        with o.at((-6.4+6.4*i,-11.43+1.247*abs(i-1),-.53),
            (1.87,.0,(i-1)*.411),.7 if i==1 else .45):
            corolla(o,0 if i==1 else 1)
    o.done()

def garland():
    o=Object('Bower')
    m=o.Frame
    for side in [-1.,1.]:
        x=side*249.
        m.line((x,.0,-19.),(x,.0,312.),4.18,'528951',12)
        m.orb((x,.0,312.),7.21,lemon,12,6)
        for j in range(7):
            z=j*46.+19.
            m.hoop((x,.0,z),4.41,1.11,'afc452',13,5)
            m.hoop((x,.0,z+1.64),4.21,.952,'385630',13,5)
        m.rings([(-22.,24.,24.,x,0.),(2.,26.,26.,x,0.),(34.,32.,32.,x,0.),(37.,32.,32.,x,0.)],
            choice(['c95a36','d35236']),22)
        for j in [2.,31.,36.]:
            m.hoop((x,.0,j),26.3+.18*j,1.684,cream,23,6)
        for j in range(11):
            a=TAU*j/11.
            u=V((sin(a),-cos(a),0.))
            p=V((x,.0,29.))+u*19.
            petiole(m,p,u*24.+Z*rnd(15.,39.),9.,choice(leaves))
            with o.at(p+u*5.21+Z*rnd(9.,22.),(.741,.0,a),1.646):
                corolla(o,j%3)
        for j in range(26):
            a=j*.764
            u=V((sin(a),-cos(a),0.))
            p=V((x,.0,69.+j*7.37))+u*4.75
            petiole(m,p,u*14.04+Z*8.,4.4,choice(leaves))
            if j%3:
                with o.at(p+u*5.,(1.02,.0,a),1.66 if j%3==1 else 1.25):
                    corolla(o,j%3)
        for j in range(3):
            m.hoop((x,.0,286.+j*3.),4.82,2.014,linen,13,6)
    def beam(x):
        return V((x,.0,237.+.00082*x*x))
    m.tube([beam(x) for x in range(-250,251,10)],1.815,'9e6e35',9,1,axis=Y)
    for i in range(21):
        x=22.*(i-10)
        p=beam(x)
        a=-.0004*x
        with o.at(p,(.0,a,.0)):
            if i%2==0:
                # Translucent-looking painted wind chimes, each with a
                # wood clapper and a strip cut from an old seed packet.
                m.line((.0,.0,.0),(.0,.0,-36.),.54,cream,5)
                m.orb((.0,.0,-13.),1.84,lemon,7,5)
                m.rings([(-27.,7.68,7.68),(-20.,7.,7.),(-16.,4.63,4.63),(-14.,.81,.81)],['f9a4a7','fff3ce','669a8b'][i%3],12)
                m.hoop((.0,.0,-27.),7.74,.68,lemon,15,5)
                m.orb((.0,.0,-30.),(1.61,1.61,3.4),honey,7,5)
                h=rnd(13.,26.)
                cloth=o.Cloth
                cloth.paint(.586)
                cloth.cloth([[(-5.6,.0,-33.),(5.6,.0,-33.)],[(-3.4,2.2,-33.-h),(7.8,2.2,-33.-h)]],
                    teal if i%3 else coral,reverse=True)
            with o.at((.0,-1.224,1.31),(1.232,.0,.0),1.89 if i%2==0 else 1.32):
                corolla(o,i%4)
            for side in [-1.,1.]:
                petiole(m,(0.,0.,1.),(side*15.,.0,10.22),3.69,choice(leaves),-Y)
    o.done()

if __name__=='__main__':
    begin()
    wreath()
    gathering()
    garland()
    finish('props/pressed')

