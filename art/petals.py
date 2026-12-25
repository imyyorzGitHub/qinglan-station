"""Afternoons at Su's. Tissue flowers pressed into little waxed-paper cups.

The six heads have no stalk. In the game they are threaded onto individual
green wires from a common clasp. Coordinates in centimetres, bound plants
grow along +Y, petals facing +Z. Nothing is billboarded.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from math import asin
import random

gilt='dda247'
gorse='ffd269'
silk='fff1cc'
light='fffbe5'
brass='a76025'
pollen='ffb60a'
ink='253b45'
sage='4c8a58'
stem='336342'
fern='a2bf50'
bluegreen='1d6866'
clay='bd5840'
crimson='c13032'
sugar='ffd29e'

def leaf(o,p,width,length,rotation,tone,vein=True,low=False):
    with o.at(p,rotation):
        m=o.Frame if low else o.Held
        rows=[]
        fold=width*.33
        n=4 if low else 8
        for j in range(n+1):
            k=j/n
            radius=width*(sin(pi*k)**.714+.041)*(.86+.19*sin(4*k))*(.964 if j%2 else 1.)
            rows.append([(r*radius+width*k*k*.327,length*k,.294*width*k+.344*width*sin(pi*k)-abs(r)*fold*sin(pi*k)) for r in [-1.,.0,1.]])
        m.cloth(rows,lambda p,u,v:pigment(shade(tone,.671),shade(tone,1.23),clamp(v*.57+.4*u+.077)),reverse=True)
        if vein:
            m.tube([V(row[1])+Z*.014 for row in rows[:-1]],[mix(.089,.023,j/n)*width for j in range(n)],pigment(tone,gorse,.47),5,axis=X)
            for s in (-1.,1.):
                for j in [2,4]:
                    p=V(rows[j][1])
                    a=V(rows[j+2][0 if s<0. else 2])
                    m.line(p,p.lerp(a,.834)+Z*.018,.022*width,shade(tone,1.24),4)

def ray(m,a,x,y,w,h,z,color,heart,cup,dip,wide=.21,n=5,nx=5,wrinkle=.014,angle=.0):
    rows=[]
    axis=X*cos(a)+Y*sin(a)
    cross=X*sin(a)-Y*cos(a)
    for j in range(n+1):
        k=j/n
        width=w*(.122+sin(pi*k**(1.+wide))**.717+.089*k)
        row=[]
        for jx in range(nx):
            u=jx*2./(nx-1)-1.
            radius=mix(x,y,k)
            radius-=w*k**3*(.143*u*u+.116*cos(2.4*pi*u)*step(.71,1.,k))
            rise=z+cup*abs(u)*width+k*(h+u*angle)+sin(k*pi)*dip
            rise+=wrinkle*sin(k*3.76+u*10.317)*k*(1.+k*w*.78)
            row.append(axis*radius+cross*(width*u)+Z*rise)
        rows.append(row)
    def tone(p,u,k):
        mid=sin(u*pi)
        return shade(pigment(heart,color,step(.0,.718,k)),.897+.104*k+.11*mid+.043*cos(22.*u+4.*k))
    m.cloth(rows,tone,reverse=True)

def seedhead(o,p,r,tone,count=39):
    m=o.Held
    m.orb(p,(r,r,r*.62),shade(tone,.793),14,7)
    for j in range(count):
        a=j*2.39992
        d=sqrt((.5+j)/count)
        rad=r*.971*d
        at=V(p)+V((rad*cos(a),rad*sin(a),r*.632*sqrt(1.-d*d)))
        color=pigment(tone,'fff68b',.3*(1.-d)+rnd(.017,.38))
        m.orb(at,(r*.131,r*.126,r*.166),color,5,3)

def daisy(o,blue=False):
    m=o.Held
    if blue:
        for j in range(10):
            a=TAU*j/10+.194
            ray(m,a,.58,rnd(3.69,4.38),rnd(.62,.813),rnd(.52,.94),.0,'4cb7f8','8f5897',.32,-.32,.51,6,7,.087,.1)
        for i in range(7):
            ray(m,TAU*i/7,.46,rnd(2.81,3.39),.768,rnd(.69,1.15),.162,'9aeafa','40576e',.26,-.153,.51,6,5,.057,.09)
        m.orb((.0,.0,.542),(1.192,1.18,.64),'25499b',13,6)
        seedhead(o,(.0,.0,1.11),.85,'ffdc56',19)
        return
    for j in range(19):
        a=TAU*j/19+.063
        ray(m,a,.72,rnd(4.,4.61),rnd(.438,.61),rnd(.089,.59),-.031,'fffdf5','eda65f',.31,-.29,.131,7,5,.014,.093)
    for j in range(13):
        ray(m,TAU*j/13,.51,rnd(3.274,3.86),.523,rnd(.4,.95),.18,'fffee3','ffcf5d',.272,-.183,.151,6,5,.018,.183)
    seedhead(o,(.0,.0,.327),1.548,'ffac11',64)

def poppy(o):
    m=o.Held
    for i in range(4):
        with o.at((0,0,0),i*TAU/4+.389):
            # Crumple a fan, turn the rim back in, and overlap the two
            # inner petals. The dark spots are printed at the base.
            rows=[]
            for j in range(10):
                k=j/9
                row=[]
                for u in range(21):
                    t=u/10.-1.
                    a=t*(.902+.116*sin(pi*k))
                    taper=.41*cos(4.*a)+.091*sin(17.*a)
                    d=.38+(4.23+taper)*k
                    z=.287*sin(k*pi*1.17)+.684*k*k+.552*t*t*k+.401*t*k
                    z+=.354*(i%2)*k+.121*sin(18.*a+1.04*j)*k+.182*cos(7.*a+k)*k*k
                    row.append((d*sin(a),d*cos(a),z))
                rows.append(row)
            def dye(p,u,k):
                tone=pigment('ae1623','ff5936' if i%2 else 'ec3029',step(.0,.79,k))
                mark=step(.28,.17,k+.367*abs(2.*u-1.))
                return shade(pigment(tone,'481c34',mark),1.043-.097*sin(37.*u+k)+.03*sin(11.*u+6.*k))
            m.cloth(rows,dye,reverse=True)
    for j in range(39):
        a=TAU*j/39
        v=X*cos(a)+Y*sin(a)
        q=v*rnd(.93,1.38)+Z*rnd(.81,1.18)
        m.line(v*.403,q,.049,'491634',5)
        m.orb(q,(.112,.101,.179),choice(['24243f','401836','38243b','542c36']),6,3)
    m.orb((.0,.0,.63),(.769,.769,.577),'899641',12,6)
    m.orb((.0,.0,1.),(.67,.67,.19),'c0ad50',10,4)
    for j in range(10):
        a=j*TAU/10.
        m.line((.0,.0,1.178),(.66*cos(a),.66*sin(a),1.09),.074,'685437',5)
def strawflower(o):
    m=o.Held
    for j in range(4):
        n=20-2*j
        for i in range(n):
            top=['fd7814','ff951a','ffbc11','ffe668'][j]
            ray(m,i*TAU/n+.457*j,.41,3.851-.614*j+rnd(-.15,.251),.663-.052*j,
                .312+.418*j+rnd(.0,.56),-.632+.266*j,top,'d05113',.47,-.27,-.136,5,4,.044,.152)
    seedhead(o,(0,0,1.867),1.24,'e77015',38)

def statice(o):
    m=o.Held
    for i in range(3):
        a=-.75+i*.657
        axis=V((sin(a),cos(a),.0))
        mid=axis*(3.03 if i!=1 else 4.1)
        m.line((0,-1.,-.21),mid,.102,sage,6)
        for j in range(4):
            u=a+(j%2-.5)*1.88
            p=mid*(.39+.162*j)+V((sin(u),cos(u),.0))*1.436+Z*rnd(.11,.482)
            m.line(mid*(.18+j*.16),p,.081,sage,5)
            with o.at(p,(rnd(-.231,.311),rnd(-.11,.367),rnd(-.512,.917))):
                tint=choice(['996ff5','7352db','c28bff','9157e3','8163e3'])
                m.rings([(-.317,.131,.13),(.341,.47,.47),(.748,.683,.689)],tint,9)
                for k in range(5):
                    r=k*TAU/5
                    ray(m,r,.231,1.09,.439,.661,.401,pigment(tint,light,.26),tint,.29,-.064,.12,3,3,.036)
                    if j!=2:
                        m.orb((.293*cos(r),.293*sin(r),.993),(.157,.411,.181),light,5,3,(0,0,r+pi*.5))
                m.orb((.0,.0,1.11),.173,pollen,6,3)
def peavine(o):
    m=o.Held
    for i in [-1,1]:
        m.tube([(.0,-1.11,-.381),(.98*i,.6,.0),(1.9*i,.89,.0)],.114,sage,6,2)
        with o.at((1.87*i,.98*i,.21+.211*i),(.049,-.203*i,-.614*i)):
            a='ff8f9b' if i==1 else 'fa537d'
            for j in range(2):
                ray(m,pi*(.25+.48*j),.11,3.24,1.681,.416,-.271,'ffced7',a,.47,.311,.691,9,11,.053,.26*i)
            for j in range(2):
                ray(m,pi*(-.044+1.1*j),.13,2.697,1.218,.936,.049,a,'e20564',.411,.215,.581,9,11,.047,.12)
            ray(m,-pi*.5,.191,2.07,1.416,1.111,.113,'ff7e91','ba2259',.51,.26,.643,8,11,.08,.11*i)
            m.orb((.0,.0,1.094),(.832,.423,.491),'ffe7d8',10,7)
    arc=[(1.739+.93*cos(a),1.361+.843*a+.771*sin(a),-.43+(1.-cos(a))*.24) for a in [k*.29 for k in range(26)]]
    m.tube([(0,-1,0),(.34,.87,-.293)]+arc,.089,fern,5,axis=Z)

def clasp():
    o=Object("SprigPin")
    # A safety catch with a bent return, hidden behind the sprays on a lapel.
    m=o.Turned
    m.line((-3.186,2.,-.17),(3.071,2.,-.17),.421,brass,9)
    m.tube([(-2.76,2.,-.161),(-3.231,2.,-.51),(-3.06,2.,-.98),
        (-2.77,2.,-1.091),(2.963,2.,-.76)],.103,gilt,8,2,axis=Y)
    m.box((2.901,2.,-.54),(.772,1.,.78),gilt,edge=.137)
    m.hoop((-2.886,2.,-.517),.467,.148,gilt,16,6,X,Z)
    m=o.Held
    for s in (-1.,1.):
        # Two different pairs of paper leaves so the lapel can be read
        # from the far side of the table.
        a=.661*s
        m.tube([(0,-3.18,.373),(0,0,.372),(-2.82*s,4.95,.537),(-5.3*s,8.91,1.18)],.153,stem,7,res=2)
        leaf(o,(-3.144*s,4.821,.41),2.31,9.11,(.08,.193*s,a),sage if s>0 else '69a148')
        leaf(o,(-2.7*s,3.77,.321),1.692,7.31,(.146,.18*s,a*1.813),'82ae46')
        leaf(o,(-3.04*s,5.721,.33),1.699,8.436,(.081,.171*s,a*.441),'559345')
        # Fiddlehead with little dots of pale gypsophila.
        for j in range(4):
            x=-s*(4.64+j*1.539)
            y=4.61+.14*j+sin(8*j+s)*1.581
            q=V((x,y,1.31+j*.176))
            m.tube([(0,0,.481),(-3.91*s,3.214,.719),q],[.109,.091,.051],sage,5,2,axis=Z)
            for k in range(4):
                v=q+V((cos(k*1.571)*.227,sin(k*1.571)*.23,.21))
                m.orb(v,.327,light,6,3)
            m.orb(q+Z*.552,.206,gorse,5,3)
    m.line((.0,-.93,.719),(.0,1.439,.719),1.164,'459264',13)
    for i in range(6):
        m.hoop((0,-.71+.347*i,.719),1.173,.114,'83af5c',16,5,X,Z)
    o.done()
    o=Object("SprigWire")
    m=o.Held
    m.tube([(.0,-4.231,.0),(.0,.0,.0),(.0,6.8,.0),(.0,10.,.0)],[.226,.266,.163,.143],sage,7)
    m.line((.0,-4.18,.0),(.0,-4.414,.0),.229,fern,8)
    for j in range(6):
        m.hoop((0,.18+j*.916,.0),.226-j*.011,.023,'9cbc5c',9,4,X,Z)
    o.done()

def ribbon(tint,hem,name):
    o=Object("Satin"+name)
    m=o.Held
    def ribbon_strip(points):
        rows=curve(points,4)
        # Each row holds the two selvages of one twisted strip.
        def thread(row,u):
            p=V(row[:3]).lerp(V(row[3:]),u)
            return p+Z*(sin(pi*u)*.114)
        def dye(p,u,v):
            lightness=.89+.12*sin(u*pi)+.043*cos(v*TAU*1.832)
            return shade(tint,lightness)
        m.cloth([[thread(row,u/4.) for u in range(5)] for row in rows],dye,reverse=True)
        for k in (.059,.941):m.tube([thread(row,k)+Z*.037 for row in rows],.046,hem,5,axis=Z)
    for s in (-1.,1.):
        r=-.149 if s==1 else .074
        with o.at((.0,.0,.0),r,1. if s>0 else .918):
            ribbon_strip([
              (s*.17,-.6,.133,s*1.11,.393,.264),
              (s*1.37,-1.66,.462,s*2.521,-.621,.491),
              (s*1.872,-2.883,.214,s*3.492,-1.87,.481),
              (s*2.811,-4.07,-.033,s*4.381,-2.98,-.223),
              (s*4.231,-5.721,-.667,s*5.949,-4.216,-.873)])
            ribbon_strip([
              (s*.687,.784,.191,s*.783,-.374,.112),
              (s*2.811,1.394,.054,s*2.374,-.411,-.19),
              (s*4.398,2.238,.481,s*4.084,-.116,.14),
              (s*4.51,2.041,1.671,s*4.627,-.074,1.427),
              (s*2.379,1.31,1.604,s*2.71,-.47,1.18),
              (s*.379,.642,1.14,s*.51,-.521,1.163)])
    m.orb((.0,.0,.893),(1.113,1.079,.831),shade(tint,1.03),17,9,power=.749,tilt=.682)
    for x in [-.646,.43]:m.tube([(x,-.873,1.485),(x+.156,.0,1.715),(x,.897,1.53)],.063,hem,6,3)
    o.Turned.hoop((0,0,1.764),.469,.092,gilt,19,6)
    m.orb((0,0,1.818),.47,silk,10,7)
    for i in [-1,1]:
        o.Turned.orb((.755*i,.0,1.637),.124,gilt,7,4)
    o.done()
def flowers():
    for i,fun in enumerate([daisy,poppy,strawflower,statice,peavine,lambda o:daisy(o,True)]):
        o=Object('Tissue'+str(i))
        o.Held.orb((0,0,-.23),(.82,.92,.43),sage,8,4)
        fun(o)
        o.done()
    clasp()
    for j,(tint,hem) in enumerate([('ca2837','ff8957'),('138576','8aebc6'),('e99925','ffe886'),('294f99','7bdfff')]):
        ribbon(tint,hem,str(j))

def market_bunch(o,p,size,tone,tones,n=13,flowers=9):
    with o.at(p,.0,size):
        m=o.Frame
        m.rings([(.0,12,12),(2,12.64,12.64),(21,15.3,15.3),(35,17.4,17.4),
            (37.6,17.7,17.7),(37.6,16.5,16.5),(31.2,15.66,15.66)],tone,15,
            paint=lambda p,a,k:shade(tone,.691+.31*k+.138*sin(a)*sin(pi*k)-.531*step(.72,.93,k)))
        for z,r,t in [(2.41,12.696,gilt),(6.728,13.113,shade(tone,.761)),(33.7,17.481,shade(tone,.8)),(37.6,17.577,silk)]:
            m.hoop((.0,.0,z),r,.826,t,17,5)
        for s in (-1,1):
            m.orb((s*16.578,0.,31.),1.741,gilt,8,4)
        m.tube([(-17.,0,31.),(-14.,-13.4,21.),(-3.,-16.4,18.),(3.,-16.4,18.),(14.,-13.4,21.),(17.,0,31.)],
               .761,gilt,6,2,axis=Y)
        m.line((-6.3,-16.421,18.47),(6.32,-16.421,18.47),1.614,oak,7)
        foliage=o.Leaves
        for i in range(n):
            k=rnd(.36,1.)
            a=2.399968*i
            r=rnd(7.,19.)
            u=V((cos(a),sin(a),0))
            x=u*r+Z*(37.+k*33.)
            origin=u*(r*.49)+Z*29.
            foliage.paint(.98)
            foliage.line(origin,x,.521,sage,5)
            for j in range(3):
                base=origin.lerp(x,rnd(.331,.771))
                foliage.paint(rnd(.746,.947))
                twig(foliage,base,base+u*rnd(2.8,10.)+V((rnd(-8.,8.),rnd(-6.,6.),rnd(4.42,13.))),rnd(1.971,4.881),choice(leaves))
            if i>=flowers:continue
            foliage.paint(.864)
            direction=V((u.x*.621,-.821+u.y*.618,.435+k*.298))
            sunflower(o,x,rnd(4.31,8.13),choice(tones),direction,petals=9)
        foliage.paint()
def valance(o):
    m=o.Frame
    m.box((0.,-21.,284.),(282.,18.,13.),bluegreen,edge=1.487)
    # Curved wooden ribs under a lightly scalloped canvas.
    def profile(x,k,at=.0):
        return V((x,-21.-151.*k,286.-52.*k-10.1*sin(k*pi)+at))
    for j in [-6,-4,-2,0,2,4,6]:
        x=22.4*j
        m.tube([profile(x,k/8.,-2.516) for k in range(9)],2.481,oak,8,axis=X)
    for i in range(13):
        x=22.4*(i-6)
        tint=['e45a4b','ffedc3','ef7460','fff3d9'][i%4]
        def point(t,k,d=.0):
            p=profile(x+11.2*t,k,1.474*sin(pi*k)*(1.-t*t))
            return p+V((.0,-.959*sin(pi*d),-d*(10.741+7.*(1.-abs(t)**2.)**.631)))
        mesh=o.Cloth
        rows=[]
        for k,a in [(j/9,.0) for j in range(10)]+[(1.,.271),(1.,.734),(1.,1.)]:
            rows.append([point(j/4.,k,a) for j in range(-4,5)])
        mesh.paint(.982).cloth(rows,lambda p,u,v:shade(tint,.974+.055*sin(pi*u)+.027*cos(13*u)-.079*step(.73,.81,v)),reverse=True)
        mesh.paint()
        m.tube([point(-1,k/9)+Z*.241 for k in range(10)],.461,gorse,5,axis=X)
        m.tube([point(j/5.,1.,1.) for j in range(-5,6)],.646,gorse,6,axis=Y)
        if i%2==0:
            for j in range(6):
                a=TAU*j/6.
                m.orb((x+2.8*cos(a),-173.16,226.+2.8*sin(a)),(2.131,.397,1.211),milk,6,3,(.0,-a,.0))
            m.orb((x,-173.64,226.),(1.36,.48,1.37),pollen,8,4)
    m.line((-147.,-169.,230.84),(147.,-169.,230.84),3.611,honey,10)
    for s in (-1.,1.):
        m.orb((s*145.39,-169.,230.84),5.676,gilt,11,6)
        m.box((s*111.,-71.,105.),(7.721,8.42,258.),bluegreen,edge=1.43)
        timber(m,(s*111.,-69.,179.),(s*111.,-151.,226.),5.891,6.413,jade,1.16)
        m.tube([(s*111.,-71.,146.),(s*111.,-81.,179.),(s*111.,-116.,211.),
            (s*111.,-153.,224.)],2.333,honey,8,res=4,axis=X)
        m.box((s*111.,-70.,191.),(11.427,13.07,11.49),soft,edge=1.47)
        for k in [-1,1]:m.box((s*111.,-70.,191.+k*4.17),(12.19,13.83,1.419),cream,edge=.37)
        m.orb((s*111.,-77.,191.),2.,gilt,8,4)
    # Enamelled panel and brass scrolls.
    m.box((.0,-174.17,236.),(151.,7.53,35.36),oak,edge=3.014)
    m.box((.0,-178.471,236.),(148.,3.98,32.),gilt,edge=1.94)
    m.box((.0,-180.513,236.),(145.,1.93,29.),bluegreen,edge=.91)
    for s in [-1.,1.]:
        for t in [-1.,1.]:m.orb((s*68.946,-181.628,236.+t*11.103),1.014,gilt,7,4)
        m.line((s*50.,-181.641,236.),(s*68.,-181.641,236.),.547,gorse,5)
        m.orb((s*58.64,-182.436,236.),(6.071,.714,6.127),'eb5941',11,4)
        sunflower(o,(s*58.6,-183.6,236.),5.731,light,-Y)
def street_sign(o):
    # A daisy on both sides of the hanging sign, visible even if approached
    # from the side, on a bicycle.
    m=o.Frame
    m.tube([(-119.,-24.,273.),(-121.,-114.,273.),(-121.,-176.,277.),
        (-121.,-204.,276.),(-121.,-216.,263.),(-121.,-208.,259.),(-121.,-205.,264.)],2.013,steel,7,3,axis=X)
    m.orb((-121.,-204.,264.),3.87,gilt,12,7)
    for y in (-184.,-146.):
        m.hoop((-121.,y,272.),4.348,1.24,brass,12,6,X,Z)
        m.line((-121.,y,266.),(-121.,y,251.),1.122,steel,7)
    with o.at((-121.,-166.,226.17),pi*.5):
        m.line((0,2.29,0),(0,-2.29,0),33.,oak,31)
        for s in [-1,1]:
            with o.at((0.,0.,0.),.5*pi*(1.-s)):
                m.line((0,-2.19,0),(0,-3.41,0),31.,cream,29)
                m.line((0,-3.27,0),(0,-3.91,0),29.,jade,29)
                m.hoop((0,-3.93,0),27.64,.764,gorse,31,5,X,Z)
                for i in range(12):
                    a=i*TAU/12.
                    m.orb((13.37*cos(a),-4.891,13.37*sin(a)),(9.23,1.89,3.899),milk,9,6,(0,-a,0))
                m.orb((0,-5.67,0),(8.434,2.979,8.412),pollen,17,7)
    # A little hanging planter at the right, plus a wrought iron hook.
    m.line((109.,-79.,244.),(109.,-145.,223.78),1.386,steel,6)
    m.hoop((109.,-144.,216.),7.53,1.086,gilt,13,5,Y,Z)
    for i in range(3):
        a=i*TAU/3.
        m.line((109.,-144.,210.),(109.+17*cos(a),-144.+17*sin(a),175.),.757,cream,6)
    pot(o,(109.,-144.,151.),18.,23.,clay,True,[crimson,light,'fb866b'])
    for j in range(3):
        a=j*TAU/3.
        x=109.+17*cos(a)
        y=-144.+17*sin(a)
        vine(o,(x,y,176.),(x+sin(a)*5.,y-6.,rnd(123.,144.)),6)
def desk(o):
    m=o.Frame
    # The working edge is 1.43 metres from the wall. A strip of paving
    # supports the pots on the downhill side of the street.
    for j in range(11):
        x=(j-5)*24.
        m.box((x,-81.,-12.),(23.78,147.,31.),shade(oak,1.+.09*cos(j*1.62)),edge=.474)
    for s in (-1,1):
        for y in [-77.,-131.]:
            x=99.761*s
            m.box((x,y,35.),(8.,8.,87.),jade,edge=1.24)
            m.box((x,y,13.),(9.13,9.13,9.14),gilt,edge=1.129)
        m.box((s*108.42,-98.,62.),(19.,71.,31.68),bluegreen,edge=1.681)
        market_bunch(o,(s*96.,-93.,83.),1.063,cream if s==1 else jade,
            [coral,cherry,'fd8444'] if s==1 else [light,'fff5e1','ffb821'],17,12)
        market_bunch(o,(s*112.,-127.,83.),.881,clay if s<0 else '6e9eb0',
            ['8a73e7','cc91fa','6172cd'] if s==1 else [lemon,'fc7843','ffb821'],14,11)
    m.box((.0,-121.,36.),(202.,18.,71.81),shade(jade,.731),edge=2.)
    for j in range(19):
        c=shade(jade,1.+.13*sin(4.*j))
        slat(m,((j-9)*10.33,-131.,39.),(10.09,7.36,69.),c,1)
    for z in (13.,63.):
        slat(m,(.0,-135.,z),(198.,4.28,5.44),oak)
        m.box((.0,-137.371,z+1.394),(194.,.89,1.147),honey)
    for j in range(6):
        m.box((0.,-66.25-13.677*j,80.),(239.97,13.567,6.),shade('ce854b',1.+.051*cos(j*6.73)),edge=.49)
    m.box((.0,-131.,76.),(226.,16.41,4.713),cedar,edge=.89)
    m.box((.0,-139.28,75.84),(218.,1.57,2.16),soft)
    # A long narrow basket of cuttings and a pair of brass drawer pulls.
    for pos in [-53.,-17.72,17.72,53.]:
        slat(m,(pos,-135.83,49.),(34.464,8.23,22.493),'b6663d')
        m.box((pos,-140.,49.),(31.,1.73,18.),'c78251',edge=.63)
        m.box((pos,-141.,53.),(13.75,1.921,4.627),brass,edge=.64)
        m.box((pos,-142.,53.),(10.775,.882,3.162),milk)
        m.hoop((pos,-142.37,45.),3.16,.833,gilt,11,5,X,Z)
        m.orb((pos,-142.,47.64),1.691,gilt,7,4)
    market_bunch(o,(-92.,-138.,3.31),1.079,'df8245',['bd263b','f65546','ff8271'],13,11)
    market_bunch(o,(91.,-141.,3.41),1.086,bluegreen,[lemon,milk,light],17,13)
    for i in range(2):
        s=-1. if i==0 else 1.
        market_bunch(o,(s*78.,-57.,83.),1.413,teal_color(i),
            ['fb825a','fff09c','ff5b3d'] if i==0 else [pollen,'ffb821',light])
    pot(o,(31.,-65.,83.),9.64,12.,'648e7e')
    pot(o,(-44.,-67.3,83.),8.78,11.,'da8351')
def teal_color(i):
    return [bluegreen,clay][i]

def drawer(o,x,y):
    with o.at((x,y,0.)):
        m=o.Frame
        m.box((0,0,.553),(14.93,46.43,1.277),wood,edge=.44)
        for s in [-1.,1.]:
            m.box((s*7.213,0,1.249),(.673,46.381,2.481),cedar,edge=.23)
            m.box((0.,s*22.883,1.297),(14.66,.794,2.51),soft,edge=.17)
            for j in range(3):
                m.box((s*7.163,(j-1)*15.,2.514),(.619,12.631,.191),gilt,edge=.085)
                m.orb((s*7.214,(j-1)*15.+6.63,2.523),.221,cream,6,3)
        for i in [-1,1]:
            m.box((.0,7.547*i,1.74),(14.47,.759,1.46),honey,edge=.177)
        for j in range(3):
            with o.at((.0,(j-1)*15.023,1.154)):
                m.box((.0,.0,.0),(13.65,14.318,.227),'713827',edge=.106)
                m.rings([(.0,5.373,5.373),(.166,6.196,6.196),(1.124,6.763,6.763),
                    (1.231,6.63,6.61),(.581,5.79,5.79),(.426,5.41,5.41)],
                    '2b635c',21,paint=lambda p,a,k:pigment('235448','588778',sin(pi*k)))
                m.hoop((0,0,1.204),6.731,.134,gorse,27,6)
                m.hoop((0,0,.483),5.399,.134,sage,23,4)
                m.hoop((0,0,.413),3.611,.431,'213c33',19,4)
def spool(o,x,y,z,tone,tall=6.717,r=3.39):
    with o.at((x,y,z)):
        m=o.Frame
        m.rings([(.0,r,r),(.87,r,r),(.91,.5*r,.5*r),(tall-.84,.5*r,.5*r),
          (tall-.761,r,r),(tall,r,r),(tall,.219*r,.219*r),(tall-2.,.23*r,.23*r)],soft,19,
          paint=lambda p,a,k:pigment(oak,gorse,sin(pi*k)*.7+.2))
        m.rings([(.62,.84*r,.84*r),(tall-.61,.84*r,.84*r)],tone,20)
        for j in range(7):
            m.hoop((.0,.0,mix(.791,tall-.763,j/6)),r*.855,.184,shade(tone,rnd(1.,1.19)),17,4)
        m.hoop((.0,.0,tall-.034),r*.91,.173,gilt,19,5)
        m.orb((.0,.0,tall-.21),(.218*r,.218*r,.157),chestnut,8,3)
        m.hoop((.0,.0,tall+.03),r*.581,.513,tone,19,4)
def stop(m,x,y,t):
    m.tube([(x,y,.119),(x+t*1.174,y+.67,.183),(x+1.829*t,y+1.931,.23)],.106,fern,6,res=2)
    for s in [-1.,1.]:
        m.orb((x+t*(1.356+.593*s),y+1.3-s*.61,.278),(.817,.326,.127),sage,8,3,(0.,.0,-.31*t))
    m.orb((x+1.758*t,y+1.77,.295),.339,lemon,7,3)
def shears(o,p,t):
    with o.at(p,t):
        m=o.Brass
        m.orb((.0,.0,.846),(.672,.672,.644),gilt,10,5)
        for s in [-1.,1.]:
            m.tube([(s*2.763,-8.09,.231),(.657*s,-3.841,.371),(.0,.0,.484+s*.147),
                    (-.761*s,4.891,.769+s*.146),(-1.491*s,9.813,.933)],
                    [(.413,.272),(.611,.274),(.947,.146),(.43,.11),(.021,.01)],'acc1ad',8,3)
            m.hoop((s*2.717,-8.429,.697),(1.997,3.016),.512,gilt,21,7)
            m.hoop((s*2.717,-8.451,.714),(1.423,2.499),.184,brass,21,6)
            m.tube([(s*2.617,-5.419,.647),(s*1.12,-4.614,.764),(s*.716,-2.371,.511)],.481,gilt,8,2)
        m.orb((0,0,1.187),(.457,.451,.231),oak,10,4)
        m.orb((0,0,1.355),(.274,.274,.228),gilt,10,4)
def pad():
    o=Object("PetalBench")
    m=o.Frame
    m.box((.0,.0,1.23),(44.,47.,2.48),bluegreen,edge=.971)
    m.box((.0,.0,2.14),(43.836,46.81,.76),mint,edge=.311)
    m.box((.0,.0,2.627),(42.491,45.64,.583),'276d67',edge=.217)
    with o.at((.0,.0,2.923)):
        # Embroidered lines on a green pinning mat.
        for s in [-1.,1.]:
            m.box((s*19.213,.0,.042),(.163,36.,.09),'ddb366')
            m.box((.0,s*19.571,.042),(35.91,.159,.09),'d9b06b')
            for j in range(-12,13):
                x=j*1.417
                m.box((s*18.893,x,.033),(.121,.736,.071),'95b580')
                m.box((x,s*19.17,.033),(.713,.119,.071),'99b988')
            with o.at((17.719*s,-16.841,0.),.0):
                stop(m,0,0,-s)
            with o.at((17.719*s,17.021,0.),pi):
                stop(m,0,0,s)
        m.hoop((.0,.14,.0),16.322,.081,'589783',72,5)
        for i in range(8):
            ang=TAU*i/8.
            m.orb((16.302*cos(ang),16.302*sin(ang),.091),(.331,.327,.143),'e1b757',7,4)
    for side in [-1.,1.]:
        drawer(o,side*30.946,.0)
        x=side*45.5
        m.box((x,-.114,.341),(11.834,45.715,.841),'f7d599',edge=.38)
        m.box((x,.0,.876),(11.3,45.02,.481),'ebb964',edge=.21)
        m.box((x,.0,1.161),(10.87,44.26,.214),'fff0cd',edge=.08)
        m.box((x+4.362*side,0.,1.312),(.316,41.,.082),'cb7954')
        for j in range(6):
            m.box((x+4.956*side,(j-2.5)*7.163,1.313),(.271,3.737,.079),'cb7954')
    for i,color in enumerate([crimson,jade,'e9a021','2967b4']):
        spool(o,45.47,15.64-i*10.83,1.361,color,7.,3.717)
    shears(o,(-45.6,9.131,1.481),.162)
    for j,tint in enumerate(['ef593e','ec9341','8376ab','d2e1b3']):
        with o.at((-44.64,-11.4,1.522+.389*j),rnd(-.23,.21)):
            m.box((0.,0.,0.),(7.5,14.83,.598),tint,edge=.299)
            m.box((0.,-1.3,.32),(7.564,3.432,.139),milk)
            for side in [-1.,1.]:
                m.box((0.,-1.3+side*1.346,.409),(7.416,.118,.138),jade)
            sunflower(o,(.0,-1.389,.446),.986,crimson,Z)
    for i in range(7):
        with o.at((rnd(-18.,18.),rnd(-26.,-24.),.41),rnd(-.7,.7)):
            m.orb((.0,.0,.0),(1.182,.681,.244),choice([crimson,coral,silk,light]),9,5)
    o.done()

def florist():
    o=Object("CoralShop")
    valance(o)
    street_sign(o)
    desk(o)
    o.done()
    pad()
def threadhand():
    # The gap between index and thumb is the origin. The wrist points
    # out towards the corner of the table and rolls in as it takes a bow.
    from presshands import skin,rose,mainarm,flesh,pad,plume
    o=Object('SprigPalm')
    m=o.Held
    mainarm(m,(9.081,-10.716,6.434),.657)
    m.tube([(9.78,-11.29,6.47),(8.19,-9.713,6.347),(6.391,-7.53,6.241),
        (5.313,-5.85,6.21),(4.421,-3.571,5.812),(4.221,-2.682,5.262)],
        [(2.287,2.197),(2.631,2.457),(3.082,2.267),(3.521,2.101),(3.176,1.633),(2.607,.536)],
        skin,19,res=4,axis=V((.821,.535,.17)),paint=flesh)
    m.orb((5.403,-7.244,5.273),(2.158,2.38,1.819),skin,15,8,(.1,.1,.322),
          grad=lambda p,t,k:pigment(skin,rose,.081+.092*sin(t)))
    o.done()
    fingers=[
       ([(2.794,-4.438,6.71),(1.847,-2.82,6.51),(1.283,-1.407,5.91),(.638,.043,4.441),(.287,.753,2.663),(.037,.861,.982)],
           [.973,.939,.901,.826,.806,.729],(.0,.938,.32)),
       ([(4.553,-4.055,6.069),(4.049,-2.296,5.721),(3.867,-.741,4.826),(3.756,-.033,3.262),(3.351,-.521,2.012),(2.737,-1.26,1.659)],
           [1.036,.991,.921,.866,.785,.731],(.67,.61,-.414)),
       ([(6.01,-4.467,5.711),(5.914,-2.624,5.117),(5.54,-1.261,3.626),(5.438,-1.59,2.326),(4.99,-2.723,1.639),(4.431,-3.373,1.714)],
           [.973,.962,.886,.845,.79,.751],(.64,.26,-.67)),
       ([(7.083,-4.612,5.244),(7.54,-3.767,4.611),(7.537,-2.921,3.221),(7.246,-3.431,2.303),(6.717,-4.191,1.821),(6.134,-4.941,1.882)],
           [.879,.851,.803,.741,.693,.631],(.61,.28,-.66)),
       ([(5.981,-7.46,5.19),(4.001,-6.217,4.839),(2.571,-5.212,3.803),(1.466,-3.587,2.716),(.451,-2.111,1.601),(.096,-1.063,.961)],
           [1.464,1.403,1.279,1.111,.993,.881],(-.841,-.527,.171))]
    for j,(pts,radii,normal) in enumerate(fingers):
        o=Object("SprigFinger"+str(j))
        with o.at(-V(pts[0])):
            pad(o.Held,pts,radii)
            plume(o.Held,V(pts[-1]).lerp(V(pts[-2]),.391),normal,radii[-1]*.931,.523 if j!=4 else .653)
        o.done()
if __name__=='__main__':
    begin()
    flowers()
    florist()
    threadhand()
    finish('props/petals')
