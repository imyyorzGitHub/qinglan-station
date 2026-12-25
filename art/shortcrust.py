"""The worktop, in cm. Each slice of the sweet roll remembers the
amount of dough ahead of it. The shader winds it up in arc-length
order. For the pie, use the actual crimp and lattice from the bakery."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from boulangerie import apricot_pie,BAKE,CREAM,FRUIT

# Keep in step with shortcrust.gdshader. A 23 cm strip wraps 1.32 turns.
def extent(u):
    return 8.31*u*(1.3+1.50*u)-11.63

def log():
    o=Object('Spiral')
    m=o.Furnish
    rng=random.Random(6572)
    def ribbon(height,depth,width,power,material,lo,hi):
        m.paint(material)
        prev=None
        for k in range(87):
            r=k/86
            t=mix(lo,hi,r)
            s=extent(t)
            end=min(r,1.-r)
            fall=step(.0,.048,end)
            w=width*(.921+.061*fall)+.179*cos(r*8.42)+.137*sin(28.*r)
            h=depth*(.361+.639*fall)
            row=[]
            for j in range(36):
                a=TAU*j/36
                x=w*signpow(cos(a),power)
                z=height+h*signpow(sin(a),power)
                z+=.044*sin(x*1.75-21*t)*fall+.034*cos(9.*x*t+.6)
                d=.16*cos(a*4.+t*13.)+.083*sin(2.3*t+1.7*x)
                if material==BAKE:
                    c=pigment('ac5523','ffcc63',.597+d+.251*sin(a))
                else:
                    c=pigment('ad200e','ff9b22',.412+d+.11*sin(a))
                row.append(m.pt((x-.058*cos(17*t),-s,z),c,(t,0)))
            if prev is not None: m.bridge(prev,row)
            else: m.close(row,True)
            prev=row
        m.close(prev)
    ribbon(.87,.806,9.13,.298,BAKE,.0,1.)
    ribbon(1.731,.232,8.877,.351,FRUIT,.024,.945)
    # Spatula trails, translucent shreds and small uneven chunks of fruit.
    # Leave a strip free at the far end to seal the seam.
    def follow(start):
        for q in range(start,len(m.uv)):
            z=max(.0,-100*m.v[q][1]+11.63)
            u=clamp((sqrt(1.69+6.*z/8.31)-1.3)/3.)
            m.uv[q]=(u,.0)
    for side in (-1,1):
        for j in range(4):
            start=len(m.uv)
            x=side*(1.24+2.112*j)
            m.paint(FRUIT)
            pts=[(x+.622*sin(i*.47+j*1.392)+.34*side*cos(i*1.2),-extent(.164+.046*i),1.941) for i in range(17)]
            m.tube(pts,[.041+.421*step(0,5,min(i,16-i)) for i in range(17)],
                'ef5110' if j%2==0 else 'ffc42d',7,2,axis=X,ratio=.253)
            follow(start)
    for i in range(31):
        t=rng.uniform(.112,.891)
        x=rng.uniform(-7.39,7.41)
        center=extent(t)+rng.uniform(-.42,.37)
        w=rng.uniform(.57,1.66)
        depth=rng.uniform(.19,.844)
        h=rng.uniform(.136,.459)
        a=rng.uniform(-1.27,1.13)
        start=len(m.uv)
        with o.at((x,-center,1.948),a):
            path=[]
            for q in range(9):
                u=(q-4)*.25
                path.append((w*u,depth*(u*u-.5),.06*cos(pi*u)))
            m.paint(FRUIT)
            m.tube(path,[.016+.721*max(.0,1.-((q-3.8)/4.1)**2)**.522 for q in range(9)],
                ['ff7a13','e74811','ffbb23'][i%3],9,axis=Y,ratio=h*1.628,
                paint=lambda p,t,k:pigment('ca3511','ffb92d',.528+.282*sin(t)+.124*sin(k*4.56)+.174*cos(i*.862)))
            if i%3!=2:
                m.paint(CREAM)
                m.orb((.04,-depth*.33,h+.025),(.249,.092,.061),'ffeaab',7,4)
        follow(start)
    m.paint()
    o.done()

def flour():
    # Small partially coincident groups separate into individual motes
    # around a moving roller. No camera-facing quad.
    o=Object("PinDust")
    m=o.Furnish
    rng=random.Random(822)
    for i in range(73):
        a=i*2.414
        x=6.91*sin(a)*rng.uniform(.453,1.078)
        y=3.01*cos(a)
        z=.16+.22*sin(a+.73)
        r=rng.uniform(.052,.231) if i>17 else rng.uniform(.198,.437)
        n=len(m.uv)
        m.orb((x,y,z),(r,r*.86,r*.55),'fff6dc' if i%4 else 'ffe5bd',5,3,power=.66)
        for j in range(n,len(m.uv)):
            m.uv[j]=(i*.0136,.0)
    o.done()

def block():
    # A butcher block with a hard maple border. Inlaid ticks and a pair
    # of burnt-in wheat ears frame the shallow well in the middle.
    o=Object("Rollboard")
    m=o.Worktop
    m.box((0.,0.,-.77),(84.74,35.44,1.48),'954420',edge=.59)
    for i in range(6):
        x=(i-2.5)*13.74
        m.box((x,0.,-.553),(13.74,35.01,1.045),['d28348','da9351','d48446'][i%3],edge=.137)
    for side in (-1,1):
        for x in (39.71,40.38):
            m.box((side*x,0.,.0),(.187,33.82,.056),'9a431f')
        for i in range(15):
            d=1.19 if i%5 else 2.14
            m.box((side*(38.77-d*.5),-14+i*2,.0),(d,.095,.052),'8c391c')
        with o.at((side*32.,.0,.027),side*-.42):
            m.tube([(1.,-7.,0),(.0,-3.,.0),(-.3,1.8,.0),(.0,5.87,.0)],
                   [.036,.124,.116,.05],'a2451f',5,2,axis=X,ratio=.35)
            for j in range(4):
                for s in (-1,1):
                    x=-.127+j*.04
                    y=j*1.79-2.727
                    m.tube([(x,y,.0),(x+s*.967,y+.829,.0),(x+s*1.484,y+2.737,.0)],
                         [.109,.551,.021],'a64a21',5,2,axis=X,ratio=.116)
    o.done()
if __name__=='__main__':
    begin()
    apricot_pie(True)
    log()
    flour()
    block()
    finish('props/shortcrust')
