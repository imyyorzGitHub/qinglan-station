"""Granny's broom. Centimetres, Z-up. Hold the cane by the cinnabar bands.
The toe of each tied bundle can lag behind its collar in the animation.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

rattan='cf8239'
tangerine='e86c2a'
umber='703220'
rice='fff2b3'
scarlet='ce2f22'
sunlight='ffcf51'
azure='186869'
vermilion='e44521'
wheat=['f3b94b','e29639','ffdb79','e9aa37','ffc452','fae098','dc8e39']
def wood(v,a,z):
    return shade(rattan,.91+.16*z+.125*sin(a*6.)+.052*cos(17*a+v.z*.156))
def bands(m,z,r,c,size=1.):
    m.rings([(z-size*.5,r,r),(z-size*.403,r+.118,r+.118),
             (z+size*.399,r+.118,r+.118),(z+size*.5,r,r)],c,15)

def build_staff():
    o=Object("Reedstaff")
    m=o.Joinery
    m.rings([(-4.,1.63,1.63),(1.,1.51,1.51),(35.,1.32,1.32),(65.,1.292,1.292),
             (99.,1.26,1.26),(119.,1.32,1.32),(120.,1.1,1.1)],rattan,16,paint=wood)
    # Bamboo nodes, leather patches made from old satchel straps.
    for j,z in enumerate((15.,38.,73.,111.)):
        bands(m,z,1.49-.044*j,umber,.56)
        bands(m,z+.41,1.493-.044*j,'f6b544',.48)
        bands(m,z+1.22,1.36-.04*j,'f6c067',.28)
    for z in (54.6,91.8):
        bands(m,z,1.31,'aa4122',16.71)
        for d in (-1.,1.):
            for j,c in enumerate((azure,rice,scarlet)):
                bands(m,z+d*(8.-.63*j),1.43,c,.72)
        m.tube([(1.438*cos(TAU*j/12),1.438*sin(TAU*j/12),z-6.14+j*.125)
                for j in range(101)],.106,'ed8050',5)
    bands(m,4.76,1.58,azure,6.89)
    for z,c in ((1.86,scarlet),(2.37,scarlet),(3.1,rice),(6.12,rice),(7.44,scarlet),(7.96,scarlet)):
        bands(m,z,1.68,c,.49)
    for j in range(3):
        bands(m,117.17+j,1.34,[scarlet,rice,azure][j])
    m.orb((0.,0.,119.61),(1.35,1.35,1.136),'eb923b',12,6)
    # The loop to hang it from the bakery's blue post.
    m.tube([(0.,1.,118.6),(0.,2.76,122.),(.64,2.78,125.3),(.51,.3,127.6),
            (.2,-2.9,125.37),(.0,-2.22,121.1),(.0,-.91,119.)],.343,vermilion,8,3)
    o.done()

def bundle(m,i,n):
    side=(i-n//2)/(n//2)
    factor=coin()
    x=side*4.42
    tip=side*15.1
    center=[(-30.4,tip,1.519),(-23.,tip*.88,1.62),(-13.,tip*.731,1.303),
            (-7.3,tip*.611,1.152),(-3.41,x*1.41,1.04),(.084,x,.81)]
    base=wheat[(i*3+2)%len(wheat)]
    def streak(v,a,k):
        return shade(base,(.83+.201*step(.47,.0,k)+.096*sin(a*5.+factor*8.))*(1.-.25*step(.66,.962,k)))
    rows=[(h,w,1.676+coin()*.47,x,0.) for h,x,w in center]
    m.rings(rows,base,10,paint=streak)
    # Fold the cut ends over the bundle before wrapping the neck.
    m.orb((x,0,-1.8),(.923,2.183,2.693),rattan,8,7,(0.,-.433*side,0.))
    for d in (-1.,1.):
        for j in range(6):
            c=choice(wheat)
            t=(j-2.5)/3.
            y=(1.9-.593*t*t+rnd(-.05,.23))*d
            curve=[]
            for q,(h,x,w) in enumerate(center):
                if q==0:h+=rnd(-.45,.91)
                curve.append((x+t*w*1.053+rnd(-.21,.21),y+rnd(-.17,.15),h))
            m.tube(curve,[.09,.158,.161,.162,.153,.116],c,4)
    m.tube([(x*.899,2.05,-2.3),(x,1.91,-.3),(x,0.,.617),(x,-2.,-.37),(x*1.22,-2.,-2.6)],
           .289,choice(wheat),6,2)
def sheaf():
    o=Object("Sundaystraw")
    m=o.Joinery
    for i in range(11):bundle(m,i,11)
    for k,(z,span,c,r) in enumerate(((.283,4.649,scarlet,.53),(-.54,5.35,rice,.438),(-1.27,6.,azure,.473),
                (-1.98,6.66,azure,.452),(-2.61,7.23,scarlet,.451),
                (-7.21,10.354,umber,.393),(-7.92,10.613,vermilion,.406),(-8.666,10.924,rice,.387),
                (-13.7,12.29,vermilion,.312),(-14.35,12.53,scarlet,.37))):
        m.tube([(span*signpow(cos(a),.545),2.503*signpow(sin(a),.545),z-.51*abs(cos(a))**3.)
               for a in (TAU*j/36. for j in range(36))],r,c,7,1,Z,loop=True)
    # Crossover stitches draw the eleven individual knots into a flat fan.
    for d in (-1.,1.):
        for i in range(10):
            z1,z2=-7.027,-8.936
            x=(i-4.5)*1.856
            m.tube([(x-.74,d*2.43,z2-.33*abs(x/8.)),(x,2.94*d,-8.23),(x+.43,d*2.45,z1)],
                   .27,azure if i%2 else scarlet,6,2,Z)
        for i in range(8):
            x=(i-3.5)*1.453
            m.tube([(x*.79-.47,d*2.33,.77),(x,2.914*d,-.947),(x*1.267+.41,d*2.49,-2.98)],.261,rice,6,2,Z)
        # Five white petals are a family mark, also visible on the copper.
        for j in range(5):
            t=j*TAU/5.
            m.orb((1.312*sin(t),d*2.823,1.312*cos(t)-4.959),(.633,.291,1.),milk,8,5,(0.,t,0.))
        m.orb((0.,d*2.96,-4.959),(.771,.453,.771),lemon,9,6)
    o.done()

def debris():
    for j,key in enumerate(('Camellia','Calyx','Goldenleaf','Wingseed','Sunleaf')):
        o=Object(key)
        m=o.Joinery
        a,b=[('ff714a','f23136'),('fffbdc','ffb089'),('fec542','d46312'),('9bcd37','30724b'),('ffef83','ff9533')][j]
        if j<2:
            outline=[(-2.96,.114),(-1.68,1.339),(-.36,1.876),(1.14,2.06),(2.319,1.697),(2.76,.798)]
        else:
            outline=[(-4.661,.067),(-3.01,1.212),(-.26,1.812),(1.826,1.66),(3.36,.945),(4.834,.103)]
        prev=None
        for k,(y,w) in enumerate(outline):
            row=[]
            for side in (-1.,-.164,.21,1.):
                x=w*side+.141*y+.073*sin(y*2.)
                z=.154+.038*y*y+.32*side*side+.033*y*side
                col=pigment(b,a,min(.96,(k+.81)/len(outline))-.127*side)
                row.append(m.pt((x,y,z),col))
            if prev:
                m.bridge(prev,row,False)
                m.reverse_strip(prev,row)
            prev=row
        if j>=2:
            m.tube([(-.816,-5.33,.406),(-.423,-3.28,.62),(.0,.26,.207),(.461,3.326,.694)],.081,'edd484',4,axis=Z)
        o.done()

if __name__=='__main__':
    begin()
    random.seed(7204)
    build_staff()
    sheaf()
    debris()
    finish("props/broom")
