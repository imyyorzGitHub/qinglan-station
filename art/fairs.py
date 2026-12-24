"""Picnic after closing, the mill regatta and the keepsakes from the fairs."""
import sys
import struct
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

linen='fff8da'
red='ea432d'
navy='2b4260'
geranium='f46b58'
tea='9b3e21'
teal='208577'
yellow='ffbc30'
white='fffbea'
water='5398aa'
foils=['c83828','1a8077','f09a16','4b70ac']
trim=['ffefac','82e1b2','ffdf58','cbe5ff']

def foil(m,pts,col,back=None):
    row=[m.pt(p,col) for p in pts]
    m.close(row)
    m.close([m.pt(p,col if back is None else back) for p in pts],True)

def starlet(m,p,size,tint):
    with_n=V(p)
    hi=m.pt(with_n-Y*size*.37,tint)
    lo=m.pt(with_n+Y*size*.37,tint)
    head=[]
    for i in range(10):
        a=i*TAU/10.
        k=(1. if i%2==0 else .51)*size
        head.append(m.pt(with_n+V((-sin(a)*k,.0,cos(a)*k)),shade(tint,.867 if i%2 else 1.18)))
    for i in range(10):
        m.face(hi,head[i-1],head[i])
        m.face(lo,head[i],head[i-1])

def paper_craft():
    for j in range(4):
        o=Object("Fold"+str(j))
        m=o.Feather
        tone=foils[j]
        pale=trim[j]
        # A paper hat folded once more, with the two ends pulled apart.
        # The outward bow faces -Y. A single curl of wrapper wax holds the sail.
        for s in [-1,1]:
            bot=(6.38*s,0.,-2.52)
            peak=(10.749*s,.0,8.)
            foil(m,[(0,-17.2,-1.26),bot,(0.,17.2,-1.26),(0.,0.,-2.87)],pale)
            for k in [-1,1]:
                lower=(0.,17.2*k,-1.26)
                top=(0.,33.4*k,16.86)
                foil(m,[bot,lower,top,peak],tone,linen)
                foil(m,[V(peak)+X*s*.075,top,V(top)+Y*.912*k,(10.87*s,0.,6.68)],pale)
                flap=[bot,(.0,0.,16.31),peak]
                if k==1: foil(m,flap,pale,shade(pale,.91))
                foil(m,[(0.,0.,16.31),bot,(.0,6.67*k,.0)],white)
                foil(m,[(.0,3.22*k,.0),(.0,25.11*k,7.24),top,(1.74*s,7.21*k,8.1)],pale)
                with o.at((8.64*s,8.*k,9.17),s*1.57+k*.28):
                    starlet(m,(0.,-1.211,0.),1.476,linen)
        m.line((0.,-.83,6.),(0.,-.83,42.),.611,honey,8)
        m.orb((0.,-.83,42.1),1.404,yellow,10,6)
        # A curved lateen sail with alternating cloth trim on both faces.
        for side in [-1,1]:
            zlo=12.6
            high=40.341 if side<0 else 34.2
            width=18.97 if side<0 else 12.14
            row=None
            for k in range(9):
                h=k/8.
                w=max(.014,(1.-h)*width)
                now=[]
                color=linen if k not in [1,2,7] else tone
                for i in range(5):
                    a=i/4.
                    p=V((sin(a*pi)*(1.-h)*4.736,.531*side-.83+a*side*w,
                            zlo+(high-zlo)*h+.262*w*(a**1.381)))
                    now.append(m.pt(p,pigment(color,pale,.132+.19*a)))
                if row:
                    m.bridge(row,now,False)
                    m.reverse_strip(row,now)
                row=now
        o.Cloth.paint(.7)
        foil(o.Cloth,[(0.,-.831,42.),(.087,13.2,40.),(.0,-.831,36.74)],tone)
        o.done()
    o=Object("Afloat")
    m=o.Feather
    m.rings([(-3.3,8.,8.),(.0,12.8,12.8),(2.1,12.8,12.8),(4.81,10.2,10.2),(5.3,8.,8.)],coral,18,
        paint=lambda p,t,k:milk if int(t*18./TAU)%4==0 else coral)
    m.hoop((0.,0.,4.7),9.2,1.151,white,17,5)
    m.line((0.,0.,4.),(0.,0.,14.),1.976,honey,8)
    m.orb((.0,.0,12.),(4.3,4.3,2.66),teal,11,6)
    o.done()
    o=Object('Sunstar')
    starlet(o.Glow,(0,0,0),12.43,yellow)
    o.done()
    o=Object('Toypost')
    m=o.Frame
    m.rings([(-21.,5.31,5.31),(.0,5.4,5.4),(26.,5.,5.),(32.,6.66,6.66),(33.,5.42,5.42)],wood,10)
    m.line((0.,0.,22.),(0.,0.,181.),2.01,oak,9)
    m.line((.0,-24.,172.),(.0,24.,172.),1.81,teal,8)
    for y in [-1.,1.]: m.orb((.0,24.*y,172.),2.74,yellow,9,4)
    m.orb((.0,.0,183.),5.33,yellow,13,7)
    with o.at((3.,.0,169.),pi*.5):
        for s in [-1.,1.]:
            m.line((s*15.,.0,-6.),(s*15.,.0,4.),1.327,linen,6)
        m.box((0,0,-29.),(38.,4.,52.),teal,edge=1.34)
        m.box((0.,0.,-29.),(34.,4.92,48.),linen)
        for k in [-1.,1.]:
            for s in [-1.,1.]:
                m.box((.0,2.6*s,22.*k-29.),(33.,1.,2.),red)
                foil(m,[(10.*s,3.1*k,-32.),(-14.*s,3.1*k,-32.),(-8.*s,3.1*k,-39.),(6.*s,3.1*k,-39.)],teal)
                foil(m,[(.0,3.1*k,-29.),(11.*s,3.1*k,-29.),(.0,3.1*k,-13.)],red if s==1 else yellow)
            m.orb((.0,3.*k,-42.),(7.,1.,.83),water,11,4)
    for j in range(3):
        m.hoop((.0,.0,12.+3.11*j),5.9,1.68,straw,12,6)
    o.done()

grid=struct.unpack('<58081f',(ASSETS/'nature/hills.field').read_bytes()[:58081*4])
def terrain(x,z):
    s=(x+48.)*2.5
    t=(z+48.)*2.5
    i=int(s)+241*int(t)
    u=s%1.;v=t%1.
    if u+v<1.: return grid[i]*(1.-u-v)+grid[i+1]*u+grid[i+241]*v
    return grid[i+242]*(u+v-1)+grid[i+241]*(1.-u)+grid[i+1]*(1.-v)

def picnic():
    o=Object("School")
    m=o.Feather
    x0=-21.98
    z0=7.7
    low=terrain(x0,z0)
    def h(x,y):
        return 100*(terrain(x0+.01*x,z0-.01*y)-low)+2.831+.53*cos(.123*x)*sin(.198*y)
    # A gingham cloth lies along the actual slope, with loose tassels
    # on both selvedges. Each square has two different thread directions.
    for i in range(-10,10):
        for j in range(-10,10):
            c=[linen,'ffae84','d54b36'][i%2+j%2]
            if min(i,j)<-9 or max(i,j)>=9: c=red
            a,b=i*9.,j*9.
            m.close([m.pt((x,y,h(x,y)),c) for x,y in [(a,b),(a+9,b),(a+9,b+9),(a,b+9)]])
    for s in [-1,1]:
        for j in range(34):
            y=(j-16.5)*5.18
            a=V((89.*s,y,h(89*s,y)-.36))
            b=V((96.56*s,y+1.36,h(96.56*s,y+1.36)-.78))
            o.Detail.line(a,b,1.121,linen if j%2 else straw,5)
        for dim in [0,1]:
            line=[]
            for j in range(-10,11):
                x=(87.21 if dim else j*9.)*s
                y=(j*9. if dim else 87.21)*s
                line.append(V((x,y,h(x,y)+.318)))
            m.tube(line,.91,linen,4,1,axis=Z)
    a,b=-46.,14.
    with o.at((a,b,h(a,b)+4.),(.03,.184,-.231)):
        m=o.Frame
        # Basket in two-tone willow with a bent beech handle.
        m.rings([(-2.,28.,18.),(2.,29.,19.),(23.,33.,22.),(27.,33.,22.),
            (27.,29.,19.),(9.,28.,16.)],honey,21,power=.607,paint=lambda p,t,k:choice([honey,wood,straw]))
        for i in range(8):
            z=i*3.07+1.2
            ring=[]
            for j in range(32):
                a=j*TAU/32.
                r=.74*cos(j*pi+pi*i)
                ring.append(V(((29.+z*.153+r)*signpow(sin(a),.603),-(19.+z*.128+r)*signpow(cos(a),.603),z)))
            m.tube(ring,1.41,choice(['e9924e','d78941','d6974b','edb457']),5,1,axis=Z,loop=True)
        for j in range(28):
            a=j*TAU/28.
            u=signpow(sin(a),.603);v=-signpow(cos(a),.603)
            o.Furnish.line((29.71*u,19.97*v,.0),(33.846*u,23.411*v,26.32),1.067,soft,5)
        for s in [-1,1]:
            m.orb((s*34.,.0,19.),(2.,3.91,3.91),oak,9,5)
        m.tube([(-32.,.0,17.),(-33.,.0,31.),(-26.,.0,53.),(0.,.0,58.),
                (25.,.0,52.),(34.,.0,31.),(32.,.0,17.)],
                [(1.32,2.51),(1.36,2.51),(1.73,2.61),(1.5,2.31),(1.76,2.72),(1.4,2.19),(1.51,2.71)],
                oak,8,4,axis=Y)
        m.orb((.0,.0,25.),(32.,22.,6.),linen,19,6)
        for j in range(4):
            x=-17.+11.76*j
            y=-6.+15.*(j%2)
            m.orb((x,y,28.),(7.6,7.9,7.47),['f25c21','fcbc21','e88429','ffa52f'][j],10,6)
            m.orb((x+2.31,y,35.),(5.,2.21,1.1),leaves[j],8,4,rot=(.23,-.53,j*.32))
        for j in [-1,1]:
            bread(o,(3*j,11.*j,31.),1.12,.43)
    for j in range(4):
        x=36.+21.*(j%2)
        y=-52.+21.*(j//2)
        with o.at((x,y,h(x,y)+1.394),j*.729):
            m.rings([(0.,6.9,6.9),(12.,7.68,7.68),(12.,6.9,6.9),(6.,6.13,6.13)],foils[j],14)
            m.hoop((0.,0.,12.),7.49,.83,linen,15,5)
            m.hoop((7.55,0.,6.1),3.741,.864,foils[j],10,5,X,Z)
            m.line((0.,0.,6.),(0.,0.,9.69),6.86,tea,13)
    with o.at((-33.,-51.,h(-33.,-51.)),(.0,.177,-.43)):
        m.rings([(.0,12.,12.),(4.,13.,13.),(31.,12.6,12.6),(35.,9.,9.)],teal,19)
        for z in [3,27,32.]: m.hoop((0.,0.,z),12.64,1.24,cream,18,6)
        m.line((0.,0.,34.),(0.,0.,39.),9.4,straw,15)
        m.line((0.,0.,39.),(0.,0.,48.),11.31,red,15)
        m.hoop((-12.48,.0,18.),10.,1.761,oak,12,5,X,Z)
        starlet(m,(0.,-12.87,17.),6.,linen)
    o.done()

if __name__=='__main__':
    begin()
    paper_craft()
    picnic()
    finish('props/summer')

