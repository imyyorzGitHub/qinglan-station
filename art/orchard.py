"""Tree skeletons, layered crowns, flower meadows, and the outer archipelago."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from math import acos

def branch(o,points,width,c='72503a',twiggy=False):
    axis=(points[-1]-points[0]).normalized()
    accent=V((-.73,-.64,.1))
    def bark(p,t,k):
        return shade(c,.89+.15*cos(t*3.41+k*.47)+.074*sin(t*9.03)+.13*k)
    m=o.Frame
    m.tube(points,width,c,n=6 if twiggy else 9,res=1 if twiggy else 2,axis=X,paint=bark)
    if not twiggy:
        for j in range(3):
            a=TAU*.333*j
            v=V((sin(a),cos(a),0))
            o.Detail.tube([p+w*.954*v for p,w in zip(points,width)], [w*.083 for w in width],shade(c,.69 if j%2 else 1.27),4,res=2)

def cluster(m,p,rad,angle,bias,c,tile):
    # Each canopy consists of many spatially distinct, tilted, bent leaflets.
    # Spherical lighting is stored independently of the atlas coordinates.
    u=V((cos(angle),sin(angle),0))
    v=V((-sin(angle)*sin(bias),cos(angle)*sin(bias),cos(bias)))
    n=u.cross(v)
    spin=rnd(-.58,.58)
    u,v=u*cos(spin)+v*sin(spin),v*cos(spin)-u*sin(spin)
    w,h=rad*rnd(.96,1.12),rad*rnd(.79,1.07)
    pp=V(p)+n*rad*.095
    row=[]
    for a,b in [(-1,-1),(1,-1),(1,1),(-1,1)]:
        q=p+u*w*a+v*h*b
        uv=((tile%2+.5+a*.488)*.5, (1-tile//2+.5+b*.488)*.5)
        row.append(m.pt(q,shade(c,1.+b*.043),uv))
    m.close(row)

def crown(o,p,r,mode='summer',small=False,density=1.):
    # Each bough has a solid painted core and a layer of individual textured sprays.
    p=V(p)
    direct=V((-.58,-.41,.79)).normalized()
    tint={'summer':'f3ecb7','pear':'fff1ae','oak':'d3e4ca','cypress':'8eb6a5','blue':'91b7b9','gold':'ffe58f'}[mode]
    darkc={'summer':'548744','pear':'83a939','oak':'42744a','cypress':'2a684f','blue':'396c68','gold':'a6a23c'}[mode]
    if type(r) in (float,int): r=V((r,r*.94,r*.83))
    else: r=V(r)
    def grad(q,t,a):
        ray=(q-p).normalized()
        return shade(darkc,.76+.26*max(-.6,ray.dot(direct))+.06*math_wave(t,a))
    o.Crown.orb(p,r*.74,darkc,8,5,grad=grad)
    many=round((11 if small else 21)*density)
    start=rnd(0,TAU)
    for i in range(many):
        t=start+2.39996*i+rnd(-.19,.19)
        fac=(i+.5)/many
        elev=1.-2.*fac
        a=acos(elev)
        d=V((cos(t)*sin(a),sin(t)*sin(a),elev))
        q=p+(r*d)*rnd(.71,.89)
        rad=(r.x+r.y+r.z)*.333*rnd(.53,.78)*(1.12 if small else 1.)
        # Tilt around the surface rather than facing the camera.
        tilt=max(-.97,min(.89,pi*.5-a+rnd(-.37,.36)))
        value=.82+.17*d.dot(direct)+.068*d.z+rnd(-.043,.069)
        color=shade(tint,value)
        if mode in ['cypress','blue']: tile=choice([1,2,3,3])
        elif mode in ['pear','gold']: tile=choice([0,0,1,2])
        else: tile=choice([0,1,2,3])
        cluster(o.Canopy,q,rad,t+pi*.5+rnd(-.37,.37),tilt,color,tile)
def math_wave(t,a):
    return sin(t*3+a)+.4*sin(t*7.-a*1.5)
def hardwood(name,height=650,radius=266,mode='summer',low=False):
    o=Object(name)
    base=height*.047
    length=height*.436
    bend=rnd(-24,18)
    def at(z): return V((bend*z*sin(1.68*z),.36*bend*z,z*length))
    trunk=[V((0,0,-55)),at(.0),at(.18),at(.5),at(.74),at(1.),at(1.3),at(1.64)]
    bark='744c32' if mode in ['pear','gold'] else '6c503b'
    branch(o,trunk,[base*1.42,base*1.35,base,base*.87,base*.8,base*.71,base*.45,base*.07],bark)
    for i in range(6):
        u=V((cos(i*1.047),sin(i*1.047),0))
        branch(o,[at(.22),u*(base*.87)+Z*.1*base,u*base*2.11-Z*10.,u*base*3.23-Z*21.7],[base*.57,base*.49,base*.24,.4],bark,True)
    centre=V((0.,0.,height*.78))
    n=6 if low else 8
    fruits=[]
    for j in range(n):
        a=2.4*j+(.8 if low else 0.)
        u=V((cos(a),sin(a),0))
        per=(j+.5)/n
        r=radius*rnd(.51,.86)*(1.-per*.26)
        bre=length*(.63+.61*per)+rnd(-28,18)
        end=centre+u*r+Z*height*(-.226+.21*per+rnd(-.049,.053))
        joints=[at(bre/length),at(bre/length)+u*(r*.42)+Z*21,end-u*.31*r-Z*59,end-Z*6]
        branch(o,joints,[base*.48,base*.39,base*.25,base*.087],bark,low)
        tip=end+V((u.y,-u.x,.27))*r*.42
        branch(o,[joints[2],tip-u*26-Z*32,tip],[base*.224,base*.141,.76],bark,True)
        rr=radius*rnd(.453,.646)
        crown(o,end,(rr,rr*.89,rr*.82),mode,density=.93)
        if j%2==0:
            crown(o,tip+u*(.21*r),rr*.65,mode,True)
        fruits.append((end,rr))
    crown(o,centre+Z*18,radius*.627,mode)
    crown(o,centre-Z*(.139*height),radius*.57,mode)
    if low:
        leaves_obj=Object('Fruit')
        for k,(p,r) in enumerate(fruits):
            for j in range(4):
                a=k*2.4+.8+(j-1.5)*.56
                q=p+V((cos(a)*.794,sin(a)*.794,-.53-rnd(.01,.29)))*r
                q.z=max(168,q.z)
                m=leaves_obj.Furnish
                m.orb(q,(7.98,7.811,8.31),lemon,8,5,grad=lambda v,t,a:pigment('749434','e7df71',.41+.41*sin(a)+.14*cos(t)))
                m.line(q+Z*6,q+Z*29,1.09,umber,4)
                twig(leaves_obj.Leaves,q+Z*10.,q+Z*18.+X*rnd(11,18)+Y*5.,4.5,'659032')
        leaves_obj.done()
    o.done()
def ready_apricots():
    # Pairs on lower branches. Their two independent skins can be ripened
    # from the stem as water reaches the tree. The centre of each is the
    # launch point used by Godot, including when the delivery duck helps.
    for n,pair in enumerate([[(56,-96,197),(120,82,186)],
                             [(-121,-21,210),(68,119,216)],
                             [(26,110,206),(126,-48,217)]]):
        o=Object('Limb'+str(n))
        bowl=Object('Ripe'+str(n))
        for k,where in enumerate(pair):
            q=V(where)
            d=V((q.x,q.y,0.)).normalized()
            w=V((-d.y,d.x,.0))
            hook=q+Z*28.
            fork=hook-d*31.+Z*16.
            start=-X*6.+Z*(q.z-38.)
            branch(o,[start,start+d*29+Z*34.,fork-d*22.+w*10.,fork,hook],
                   [6.83,5.1,3.07,2.31,1.39],'80543a',True)
            o.Frame.tube([hook,q+Z*18.+X*1.5,q+Z*9.7],[1.51,.911,.68],'6a532c',6,res=2)
            for s in [-1.,1.]:
                tip=hook+w*s*36.+d*13.+Z*6.
                branch(o,[fork,hook+w*s*11.+Z*5.,tip],[1.9,1.42,.42],'645731',True)
                for t in range(7):
                    a=tip.lerp(hook,t/8.)
                    b=a+d*(14. if t%2 else -15.)+w*s*13.+Z*(7-t*2.3)
                    o.Leaves.paint(.789).tube([a,a.lerp(b,.45)+Z*1.9,b],[.39,7.,.4],
                        choice(['63923c','89ac4c','549241','7baa44']),5,res=2,axis=w,ratio=.188)
            m=getattr(bowl,'Skin'+str(k))
            m.orb(q,(12.61,12.13,12.42),lemon,16,10,
                  grad=lambda p,t,a:pigment('ec5920','ffce3a',.537+.392*sin(a+.24)+.18*cos(t+1.19)))
            o.Leaves.paint(.64).tube([hook-Z*8.,hook+d*12.+w*6.-Z*1.,hook+d*21.+w*10.-Z*7.],[.7,6.6,.4],
                                    '83a43a',5,res=2,axis=w,ratio=.248)
        o.done()
        bowl.done()

def cypress(name,ht,mode):
    o=Object(name)
    branch(o,[V((0,0,-42)),V((0,0,11)),V((2,4,ht*.22)),V((-2,6,ht*.76))],[22,18,14,6.1],'67503e',True)
    o.Crown.rings([(ht*.115,ht*.079,ht*.075),(ht*.246,ht*.098,ht*.097),(ht*.62,ht*.065,ht*.065),(ht*.9,ht*.027,ht*.027),(ht*.975,1,1)],'376646',9)
    for i in range(8):
        k=i/7.
        rr=ht*(.124-.079*k)
        crown(o,(rnd(-16,14),rnd(-11,12),ht*(.24+.71*k)),(rr,rr,rr*1.43),mode,True,.86)
    o.done()
def shrub(name,mode):
    o=Object(name)
    for j in range(3):
        k=j-1
        crown(o,(k*51,rnd(-15,15),32+24*(j%2)),rnd(52,74),mode,True)
    o.done()
def stone(name,slab=False):
    o=Object(name)
    c=choice(['baaa93','b6ab91','988984','b1a187','9d9383'])
    n=9 if slab else 7
    angles=[rnd(-.14,.14) for j in range(n)]
    r=[rnd(.86,1.15) for j in range(n)]
    sx,sy=rnd(-21,21),rnd(-14,16)
    def irregular(p,t,k):
        idx=round(n*t/TAU)%n
        f=r[idx]
        p.x=p.x*f+k*sx; p.y=p.y*f+k*sy
        p.z+=angles[idx]*(.21 if slab else 1.)*(k*76+7)
        return p
    def pick(p,t,k):
        return pigment(shade(c,.68),shade(c,1.17),k*.78+.143*sin(2.13*t)+.1)
    if slab:
        rows=[(-7,46,38),(0,51,38),(6.5,46,34),(7.6,26,22)]
    else:
        rows=[(-49,85,77),(0,108,82),(47,94,69),(74,72,53),(82,43,31),(82,16,12)]
    o.Frame.rings(rows,c,n,power=.79,warp=irregular,paint=pick)
    o.done()

def paving():
    # Tide-worn sandstone. Avoid a straight-edged chain across the square.
    random.seed(12)
    colours=['ad9175','a58871','a98e7b','968677','b1997c']
    for i,c in enumerate(colours):
        o=Object('Pave'+str(i))
        a=[rnd(.83,1.12) for _ in range(11)]
        b=[rnd(-.87,.79) for _ in a]
        def crumbled(p,t,k):
            j=round(11*t/TAU)%11
            p.x=p.x*a[j]+2.1*k
            p.y=p.y*a[j]-.8*k
            p.z+=b[j]*((1.-k)**.67)*1.189
            return p
        def sun(p,t,k):
            return shade(c,.66+.36*step(.22,.8,k)+.131*k+.05*sin(3.*t+k))
        o.Frame.rings([(-7.,43,29),(-.7,47,31),(3.,45.4,28.7),(5.1,40.3,25.8),(5.81,29.7,17.6),(5.96,11.3,6.2)],
                     c,11,power=.74 if i%2 else .91,warp=crumbled,paint=sun)
        for j in range(11):
            x,y=rnd(-26.,26.),rnd(-13.,13.)
            tint=shade(c,1.32 if j%4==0 else rnd(.83,1.))
            o.Frame.orb((x,y,5.65),(rnd(.7,3.5),rnd(.48,1.21),.48),tint,n=4,m=2)
        o.done()
    for i in range(3):
        o=Object('Gravel'+str(i))
        for k in range(6):
            r=6.8-(k**.92)*1.02
            c=choice(['ae936d','b29672','aa865f','c4a077','baa37c','c8af85'])
            x=(k-2.5)*6.+rnd(-11,11)
            y=rnd(-9,8)
            o.Frame.orb((x,y,-.81),(r*1.24,r,rnd(.31,.66)*r+.66),c,n=6,m=3,
                         grad=lambda p,t,a:shade(c,.63+.56*a),power=.79)
        o.done()
from archipelago import offshore,light_offshore

def build():
    begin()
    hardwood('Lime',641,276,'summer')
    hardwood('Oak',718,331,'oak')
    hardwood('Golden',574,264,'gold')
    hardwood('Apricot',443,187,'pear',True)
    cypress('Fir',630,'cypress')
    cypress('Italian',786,'blue')
    shrub('Brush','summer')
    shrub('Bush','oak')
    for j in range(4): stone('Rock'+str(j))
    for j in range(3): stone('Slab'+str(j),True)
    offshore()
    paving()
    light_offshore()
    ready_apricots()
    finish('nature/orchard')

if __name__=='__main__':
    build()
