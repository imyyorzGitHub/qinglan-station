"""Tao's portable copper shop on the quay. Standing at the bench, the
smith looks towards -Y. Origin at his feet. A polished flat hammer works
over a stake. The enamel in the flower is protected by a recessed pad.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

blue='17656b'
sea='218781'
light='60b6a1'
cotton='fff2ce'
butter='ffe380'
sun='ffb426'
red='dd4624'
mud='642d21'
nut='754029'
darkwood='613326'
plank='bf713c'
ochre='eba14c'
bronze='b75520'
copper='ea7b27'
pale='ffce70'
steel='547481'
slate='335263'
iron='2d3b47'
nickel='acc5c2'
ivory='ffedd1'

def wear(c):
    return lambda v,n:shade(c,.858+.093*n.z+.083*abs(n.y)+.173*(n.length_squared>.3 and max(abs(x) for x in n)<.94)+.081*sin(.217*v.x+.546*v.y+.36*v.z))

def lathe(m,p,contour,col,n=20,**k):
    m.rings([(z,r,r,*p[:2]) for z,r in [(s+p[2],r) for s,r in contour]],col,n,**k)

def pin(m,p,r=.72,col=sun):
    m.orb(p,r,col,7,4)

def apricot(m,p,r):
    for j in range(5):
        a=TAU*j/5
        m.orb(V(p)+V((sin(a),0,cos(a)))*(.506*r),(.27*r,.162*r,.526*r),ivory,7,4,(0,a,0))
    m.orb(V(p)-Y*.16*r,.263*r,sun,8,4)

def drawer(o,offset,span):
    # Stagger the handles very slightly. The little shell silhouettes
    # were stamped on this same anvil and riveted through the drawer.
    m=o.Joinery
    t=o.Turned
    with o.at(offset):
        m.box((0,0,0),(span,3.76,13.5),sea,edge=.51,paint=wear(sea))
        m.box((0,-1.83,0),(span-3.19,.95,10.68),blue,edge=.23)
        m.box((0,-2.23,0),(span-4.41,.97,9.93),jade,edge=.42)
        for s in (-1,1):
            pin(t,(s*(span*.5-4.12),-2.67,0.),.916)
            m.box((s*(span*.5-4.07),-2.731,3.88),(2.86,.066,.25),light)
        t.orb((0,-2.93,.4),(7.52,1.08,3.14),bronze,14,6)
        for s in (-1,1):pin(t,(s*5.68,-3.62,.58),.83,pale)
        t.tube([(-4.08,-3.1,1.11),(-4.73,-5.63,.67),(-3.34,-7.49,-.43),(0.,-7.75,-.86),
                (3.34,-7.49,-.43),(4.73,-5.63,.67),(4.08,-3.1,1.11)],.912,sun,8,2,axis=Z)
        t.orb((0,-7.85,-.92),(2.51,1.64,1.66),sun,9,4)
        for i in (-1,1):t.hoop((i*2.04,-7.78,-.867),1.28,.22,butter,10,4,Y,Z)

def legs(o):
    m=o.Joinery
    t=o.Turned
    for x in (-45.,45.):
        for y in (-18.,18.):
            m.box((x,y,35.7),(9.73,8.38,71.44),nut,edge=.681,paint=wear(cedar))
            for z,c,h in [(4.,blue,8.27),(8.,copper,1.38),(57.,blue,7.31)]:
                m.box((x,y,z),(10.64,9.48,h),c,edge=.317)
            for z in [4.,16.4,55.6]:
                pin(t,(x+5.21*copysign(1,x),y,z),1.04)
                pin(t,(x,y+4.82*copysign(1,y),z),.827)
        m.box((x,0,18.9),(6.19,46.8,7.44),plank,edge=.71,paint=wear(plank))
        m.box((x,0,64.7),(7.52,44.4,18.2),plank,edge=.81,paint=wear(plank))
        # Struts, with a gold lip and a robin's egg blue outer plate.
        s=copysign(1,x)
        for d in [-1,1]:
            a=(x,16.1*d,28.)
            b=(x,.74*d,54.)
            timber(m,a,b,7.46,5.71,nut,.515)
        with o.at((x+s*4.63,0.,63.47),s*pi*.5):
            m.box((0,0,0),(25.53,3.12,14.06),sea,edge=.617,paint=wear(sea))
            for j in [-1,1]:
                pin(t,(j*10.,-1.5,3.87))
                pin(t,(j*10.,-1.5,-3.87))
            apricot(m,(0,-1.79,.29),5.91)
            for j in (-1,1):
                m.orb((j*6.59,-1.64,-1.22),(.97,.5,2.38),light,7,4,(0,.77*j,0))
    for x in [-30.5,0,30.5]:
        m.box((x,0,18.9),(30.,36.72,5.27),plank,edge=.761,paint=wear(plank))
    for d in [-1,1]:
        m.box((0,d*19.2,18.44),(94.2,4.06,6.92),nut,edge=.43)
        m.box((0,d*18.65,63.6),(94.83,7.84,17.03),darkwood,edge=.74)
        m.box((0,d*18.83,54.34),(95.48,8.29,3.77),oak,edge=.43)
        with o.at((0,-d*22.79,64.16),pi if d<0 else .0):
            drawer(o,(0,0,0),32.16)
            for s in [-1,1]:drawer(o,(s*28.24,0,0),23.6)
        m.box((0,d*20.07,75.65),(100.84,8.52,9.26),blue,edge=.9,paint=wear(jade))
        m.box((0,d*23.48,74.52),(102.82,2.93,1.21),light,edge=.316)
    # A coil of rope, packages of copper and a little engine-oil tin
    # on the low shelf. Nothing projects into the player's path.
    with o.at((-23.,-1.,21.44),-.077):
        m.box((0,0,8.71),(30.,26.,16.42),oak,edge=.69)
        for i in (2.,8.78,15.38):
            m.box((0,0,i),(31.34,27.55,5.71),plank,edge=.29,paint=wear(wood))
        for j in range(6):
            col=shade(copper,1.-j*.058)
            m.box((-.31+j*.31,.11,18.63+1.18*j),(26.61,24.24,1.12),col,edge=.215,paint=wear(col))
        for d in (-1,1):
            m.box((d*11.,0.,12.82),(2.,28.,25.93),cream,edge=.157)
    with o.at((29.,-.77,21.54),.167):
        m.rings([(0.,8.9,11.),(18.92,8.9,11.),(21.,6.,7.),(21.6,4.,5.)],red,16,power=.43,paint=lambda p,a,k:shade(red,.896+.154*k))
        m.rings([(6.,9.12,11.21),(14.478,9.12,11.21)],cream,16,power=.43)
        m.tube([(-6,0,20.15),(-6,0,25.),(2.2,0,25.),(2.2,0,21.38)],1.19,blue,6,2)
        m.line((4.7,-5.,20.),(6.,-6.,24.47),2.59,dark,9)
    for k in range(6):
        m.hoop((5.,1.,23.14+2.66*k),(10.42+.93*sin(k),14.39),1.72,choice([cream,'eeb77d','f3cf83']),18,5)

def surface(o):
    m=o.Joinery
    t=o.Turned
    for j,c in enumerate(['bd7241','d68544','ca7840','d58346','d88c48']):
        y=11.16*(j-2)
        m.box((0,y,79.63),(114,11.14,5.74),c,edge=.47,paint=wear(c))
        for s in [-1,1]:
            for a in [0,1]:
                x=53.792*s
                pin(t,(x,y+a*4.-2.,82.242),.628,bronze)
        for k in range(16):
            # Elongated dark/lit fibres. The ends fade into the timber.
            x=rnd(-48.,47.2)
            yy=y+rnd(-4.7,4.7)
            w=min(rnd(3.,22.),56.-abs(x))
            col=shade(c,rnd(.64,.86) if k%3 else 1.23)
            z=82.543+rnd(.0,.082)
            m.close([m.pt((x-w,yy,z),shade(c,.963)),m.pt((x,yy-rnd(.081,.38),z),col),
                m.pt((x+w,yy+rnd(-.27,.14),z),shade(c,.97)),m.pt((x,yy+rnd(.065,.229),z),col)])
    for x in [-54.,54.]:
        m.box((x,0,78.06),(6.68,56.73,4.61),blue,edge=.43,paint=wear(blue))
        for d in (-1,1):
            t.box((x,d*27.89,78.811),(6.94,1.78,6.87),sun,edge=.48,paint=wear(copper))
            pin(t,(x,d*28.78,78.711),.829,pale)
            t.box((x,d*24.26,82.29),(7.016,7.94,.83),copper,edge=.296)
            pin(t,(x,d*23.21,82.663),.751,pale)
    # Small scars cut in three arcs near the anvil.
    for j in range(3):
        x,y=[(-11.,15.4),(-22.,16.8),(5.,12.)][j]
        for k in range(7):
            a=rnd(.447,2.464)
            m.orb((x+3.94*cos(a),y+3.5*sin(a),82.619),(rnd(.27,.39),rnd(.19,.63),.118),shade(oak,rnd(.84,1.21)),6,3,(0.,0.,a))
    # An iron saddle, leather interleaf, stake and slightly raised rim.
    with o.at((-10.5,3.4,82.5)):
        m.box((0,0,.79),(28.,25.9,1.59),mud,edge=.59)
        t.box((0,0,2.28),(25.5,23.9,2.42),iron,edge=.87)
        for x in [-10.27,10.27]:
            for y in [-9.,9.]:
                t.line((x,y,3.28),(x,y,4.37),1.71,steel,9)
                t.line((x,y,4.17),(x,y,4.96),1.38,pale,6)
        lathe(t,O,[(2.1,10.),(3.61,10.3),(4.25,9.77),(5.41,7.9),(6.74,6.72),(10.18,6.91),(11.57,10.),(12.15,11.42)],slate,24,
            paint=lambda q,a,k:pigment(iron,steel,.18+.41*k+.168*sin(a*3.)))
        lathe(t,O,[(11.7,10.83),(12.11,11.63),(13.41,11.63),(14.1,11.08),(14.1,7.52),(13.11,7.13),(13.,.128)],nickel,32,
            paint=lambda q,a,k:pigment(steel,'d2e3dc',.483+.234*sin(4.*a)+.147*sin(7.*a)+.13*k))
        for z,r,a,c in [(5.168,8.9,.54,bronze),(6.1,7.46,.71,sun),(9.62,7.32,.48,bronze),(10.2,7.3,.27,pale)]:
            t.hoop((0,0,z),r,a,c,21,5)
        lathe(m,O,[(13.,7.27),(13.62,7.18)],umber)

def tray(o):
    m=o.Joinery
    t=o.Turned
    with o.at((26.38,-11.93,82.51)):
        # Wool set in a bentwood box. Money lands in two rows of five.
        body=[(.0,16.3,7.71),(.36,16.98,8.23),(.97,17.46,8.63),(2.92,18.17,9.39),(3.49,18.02,9.23),(3.64,17.46,8.96),
              (3.27,16.96,8.35),(1.35,16.62,7.98),(1.13,16.19,7.82)]
        m.rings(body,cedar,n=32,power=.486,paint=lambda q,a,k:pigment(mud,plank,.38+.387*sin(a*3.*2)+.28*k))
        m.rings([(1.1,16.28,7.93),(1.33,16.35,7.82),(1.68,16.17,7.62)],blue,n=28,power=.421,
                paint=lambda q,a,k:pigment(blue,'12555b',(.5-.5*sin(a*4.1))*.66+.25*k))
        for r,d in [(2.43,.183),(2.82,.13)]:
            m.rings([(r,18.13,9.39),(r+d,18.224,9.48)],ochre,32,power=.486,cap=False)
        for s in [-1,1]:
            t.orb((17.68*s,0.,2.94),(1.82,3.77,.471),sun,10,5)
            for j in (-1,1):pin(t,(17.92*s,j*1.86,3.24),.4,cream)
        for j in range(5):
            for s in [-1,1]:
                t.hoop(((j-2)*6.26,s*3.17,1.712),2.64,.132,light,14,4)
    # A block with chisels and burins in it.
    with o.at((46.46,9.78,82.54),.093):
        m.box((0,0,4.5),(12.29,18.47,9.21),oak,edge=.61,paint=wear(cedar))
        m.box((0,0,1.89),(12.72,18.91,1.82),sun,edge=.29)
        for j in range(6):
            x=2.87*(1 if j%2 else -1)
            y=(j//2-1)*5.32
            h=[11.67,8.48,6.72,10.42,5.84,9.71][j]
            t.line((x,y,9.01),(x,y,9.28),2.08,mud,9)
            with o.at((x,y,8.27),(.041*(j-3),.094*x/2,.0)):
                t.line((0,0,.0),(0,0,h+1.7),.83,nickel,8)
                col=choice([red,'ee723c',blue,plank,mud])
                lathe(m,O,[(h,1.2),(h+1.38,1.46),(h+5.9,1.92),(h+6.7,1.72),(h+6.95,1.01)],col,10)
                t.line((0,0,h-.3),(0,0,h+1.41),1.36,sun,10)
                t.line((0,0,h+6.72),(0,0,h+7.11),1.15,pale,9)
    # A spool of brass wire and three curls of waste.
    with o.at((11.33,-19.38,82.54)):
        m.line((0,0,0),(0,0,11.4),2.04,mud,11)
        for z in (.0,9.87):
            m.line((0,0,z),(0,0,z+1.31),4.45,nut,14)
        for k in range(12):
            t.hoop((0,0,1.4+k*.692),3.33+.137*sin(k*2.44),.528,pale if k%3 else ochre,13,4)
    for j in range(3):
        x,y,a=[(-16.6,-17.3,.6),(-22.47,-15.74,-.86),(-3.72,-19.43,1.9)][j]
        with o.at((x,y,82.78),a):
            t.tube([(k*.19,1.46*sin(.71*k),.47+.89*cos(.71*k)+k*.14) for k in range(17)],
                   .196,copper,5,axis=X,ratio=2.99)
    # Stool for the peen. The handle rests between the two leather horns.
    for j,y in enumerate((-4.4,19.)):
        with o.at((-35.9,y,82.5)):
            lathe(m,O,[(0,4.47),(2.,4.47),(3.73,2.68),(4.,2.56),
                        (11.54+j*5.24,2.45),(12.36+j*5.24,3.16)],nut,12)
            t.hoop((0,0,3.66),2.761,.395,sun,12,5)
            if j:
                m.tube([(-3.51,0,19.63),(-2.48,0,17.63),(0,0,16.42),(2.48,0,17.63),(3.51,0,19.63)],1.173,umber,8,2,Y)
            else:lathe(m,O,[(11.47,3.08),(11.93,3.58),(12.48,3.54)],mud,13)
    # A padded cross-rest beneath the pivot of the tongs. They can
    # slip a few centimetres along the rail as the piece turns.
    with o.at((7.65,8.69,82.5),-.428):
        lathe(m,O,[(0,4.534),(1.36,4.547),(4.17,2.21),(11.37,1.954),(13.46,2.27),(13.63,2.41)],nut,14)
        for z,r in [(3.62,2.93),(11.05,2.17)]:
            t.hoop((0,0,z),r,.43,sun,14,5)
        m.box((0,0,14.15),(13.87,6.09,1.91),cedar,edge=.52)
        m.box((0,0,15.009),(13.31,5.37,1.36),darkwood,edge=.474)
    # Narrow sailor's towel over the side, woven in two colours.
    with o.at((56.,-3.4,76.911),pi*.5):
        m.tube([(-14,0,0),(-14,-7.4,0),(14,-7.4,0),(14,0,0)],1.43,nut,8,axis=Z)
        for s in (-1,1):pin(t,(s*14,-7.4,0),1.91)
        z0=[(1.,-4.51),(-3.,-4.41),(-.36,-4.92),(2.41,-5.54),(3.54,-7.17),(3.11,-9.35),(1.29,-10.71),
            (-1.3,-10.72),(-5.,-10.31),(-16.,-9.11),(-18.,-9.41),(-19.,-9.51),(-22.,-9.81),(-26.,-10.21),(-28.,-10.31),(-29.,-10.54),(-30.,-10.59),(-32.,-10.73)]
        z0=z0[1:]
        xs=[-10.91,-10.02,-7.38,-6.28,-3.67,-2.6,0.,1.09,3.84,4.92,7.62,8.76,10.36]
        rows=[]
        for j,(z,y) in enumerate(z0):
            r=[]
            for i,x in enumerate(xs):
                wave=(.26+.81*j/len(z0))*sin(x*.81+j*.26)
                r.append((x+.13*j,y+wave,z+.26*sin(x*.53-j*.47)))
            rows.append(r)
        shadecloth=lambda q,u,v:ivory if v>.882 else (sea if (round(u*(len(xs)-1))//2+round(v*(len(z0)-1))//2)%2 else '85ccbc')
        m.cloth(rows,shadecloth,reverse=True)

def handle():
    # Diameter just under 4 cm. An egg-section ash shaft and a leather
    # loop. Origin: centre of the flat, contacting underside of the head.
    o=Object("Peen")
    t=o.Turned
    m=o.Held
    with o.at((0,0,7.27),(-pi*.5,0,0)):
        m.rings([(-4.42,1.66,1.87),(-3.8,1.93,2.17),(3.4,1.9,2.11),(6.,1.69,2.04),
                (14.,1.16,1.48),(21.,1.57,1.86),(27.71,1.82,2.14),(31.81,2.29,2.47),
                (33.14,2.04,2.41),(34.44,1.24,1.77),(34.64,.61,.93)],oak,15,smooth=2,
                paint=lambda q,a,k:pigment(nut,ochre,.431+.27*cos(4.*a+.345*q.z)+.11*sin(a*7)+.14*k))
        for z,r in [(4.4,2.27),(5.73,2.17),(14.75,1.717),(30.3,2.319),(31.06,2.394)]:
            t.hoop((0,0,z),(r*.861,r),.362,pale if z>5.12 else copper,16,5)
        t.rings([(3.93,2.06,2.45),(6.46,1.85,2.04)],bronze,16)
        for i in range(17):
            w=1.29+.037*i
            a=13.98+i*.974
            r=[(w,w+.27),(w+.19,w+.336),(w+.17,w+.28)]
            m.rings([(a+j*.571,*rad) for j,rad in enumerate(r)],choice(['cb4422','c7391e','d33c1b','e25028']),12,
                warp=lambda q,t,k:q+Z*cos(t)*.296)
        pin(t,(1.94,0,32.1),.86)
        pin(t,(-1.94,0,32.1),.86)
        m.tube([(-1.9,0.,32.1),(-2.49,-.53,35.),(-1.67,-.38,37.91),(.53,0,39.14),
                (2.84,0.,36.76),(1.99,0.,32.1)],.52,nut,6,2,Y)
    lathe(t,O,[(0.,3.073),(.397,3.49),(1.34,3.53),(1.91,3.39),(3.57,2.76),(4.14,2.77),(5.66,3.44),
              (9.16,3.49),(9.73,3.),(10.74,2.37),(11.89,2.68),(12.68,3.07),(13.07,3.07),(13.54,2.67),(13.9,1.76),(14.01,.717)],
        steel,24,paint=lambda q,a,k:pigment(iron,'d6ded3',.214+.253*cos(a*3.)+.71*(1.-step(1.46,3.17,q.z)+step(11.47,13.17,q.z))))
    t.rings([(4.97,3.31,3.14),(5.82,3.68,3.58),(8.866,3.64,3.49),(9.74,3.16,3.04)],slate,20)
    for z,r,c in [(1.72,3.46,nickel),(4.93,3.26,copper),(5.44,3.62,pale),(9.42,3.36,pale),(9.94,3.,bronze),(11.86,2.68,nickel)]:
        t.hoop((0,0,z),r,.262,c,22,5)
    for s in (-1,1):
        with o.at((s*3.508,0,7.226),s*pi*.5):
            t.orb((0,0,0),(1.75,.49,1.73),copper,14,6)
            apricot(t,(0,-.53,.04),1.273)
    o.done()

def spar(o):
    # A bent brass crook hanging from the mizzen of a retired dinghy.
    m=o.Joinery
    t=o.Turned
    with o.at((-49.,-20.,82.49)):
        m.rings([(-31.,3.04,3.04),(4.,3.04,3.04),(9.,2.738,2.738),(91.,2.1,2.1),(111.,1.798,1.798)],
            nut,12,paint=lambda q,a,k:pigment(nut,ochre,.329+sin(a*4.)*.173+.21*k))
        lathe(m,O,[(0,4.84),(2.,4.84),(4.,3.84),(13.,3.84),(15.3,2.99)],blue,13)
        for z,r in [(2.,4.31),(12.81,3.78),(15.,3.03),(82.,2.24),(84.,2.24),(95.,2.34),(104.56,2.39),(109.,2.13)]:
            t.hoop((0,0,z),r,.622,sun if z!=12.81 else copper,13,5)
        m.line((0,0,83.),(0,0,97.),2.48,blue,12)
        t.tube([(-6.42,0,92.),(0,0,92.),(14.43,0,92.),(23.17,0,92.),
                (29.8,0,92.1),(32.86,0,96.44),(29.76,0,99.72),(27.49,0,97.42)],1.438,ochre,9,3,Y)
        t.tube([(.0,0,78.),(7.95,0,79.21),(13.68,0,85.78),(14.17,0,91.8)],1.02,bronze,9,3,Y)
        t.orb((-6.17,.0,92.),2.12,pale,10,5)
        t.hoop((23.,0.,91.),3.16,.91,sun,14,6,Y,Z)
        # Two pieces of torn sailcloth lash the bar to the upright.
        for j in [-1,1]:
            m.tube([(j*5.,-1.46,92.),(j*1.24,-2.75,95.96),(j*.84,-3.,96.43),
                    (-j*1.8,-2.66,91.24),(-j*3.32,-1.7,89.45),(-j*4.21,.0,90.93)],1.037,cream,7,axis=Y)
        # A small fulmar carved in the round and painted to catch the light.
        lathe(t,O,[(109.,1.92),(111.,3.45),(112.,3.16),(112.2,1.34),(114.,1.08)],sun,12)
        with o.at((0,0,117.42),.364):
            m.orb((0,0,0),(7.91,5.94,5.02),cotton,16,8,(0,.123,.0))
            m.orb((5.4,0,3.37),(5.11,4.86,4.69),ivory,16,9)
            m.tube([(8.,0,3.42),(10.7,0,2.9),(14.72,0,2.41)],[1.91,1.72,.431],sun,9,axis=Y,ratio=.71)
            for s in [-1,1]:
                m.orb((7.87,3.976*s,4.51),.9,dark,8,5)
                m.orb((8.36,4.421*s,4.81),.36,milk,7,4)
                m.orb((7.41,4.139*s,2.47),(1.68,.692,.818),'ffa671',8,5)
                m.tube([(2.,3.3*s,.07),(-4.27,4.79*s,1.03),(-9.4,4.92*s,3.01)],
                       [(2.18,1.63),(3.67,1.31),(.37,.36)],steel,8,axis=Z,
                       paint=lambda q,a,k:pigment('80acb2',blue,k))
                m.tube([(-4.6,s*1.8,1.4),(-8.94,s*2.1,2.14),(-12.21,s*2.05,4.71)],
                       [2.18,1.91,.31],slate,6,axis=Y,ratio=.72)
            for s in [-1,1]:
                m.tube([(3.46,0.,6.41),(1.71,1.28*s,8.117),(-.28,1.37*s,8.984)], [1.58,1.25,.11],cream,7,axis=Y)
            m.hoop((3.64,0.,-.362),(5.38,4.538),.906,red,14,6,Y,Z)
            m.tube([(4.,-2.67,-2.3),(2.18,-6.31,-.466),(-2.31,-6.8,-2.51),(-8.02,-7.91,-2.43)],[.71,1.3,1.38,.411],red,6,axis=Z,ratio=.36)

def chime():
    # The wind can rotate the whole assembly from this point. Two spare
    # hooks underneath the cup take the little clay seashells.
    o=Object("Handbell")
    m=o.Held
    t=o.Turned
    t.hoop((0,0,-2.06),2.49,.63,pale,14,5,X,Z)
    m.line((0,0,-3.7),(0,0,-34.),.46,red,6)
    for z,r,c in [(-5.,1.23,red),(-7.71,1.69,sun),(-10.,2.35,sea),(-12.,2.02,copper),(-30.,1.71,copper),(-37.,2.31,sea),(-40.,1.4,copper)]:
        lathe(t,O,[(z-r*.9,r*.62),(z,r),(z+r*.9,r*.62)],c,11)
    lathe(t,O,[(-24.96,9.42),(-25.51,9.83),(-25.61,10.46),(-24.46,10.92),(-23.71,10.61),
               (-21.4,8.88),(-19.4,8.17),(-16.81,7.46),(-14.92,6.07),(-13.59,3.86),(-12.6,.036)],
          copper,25,paint=lambda q,a,k:pigment(bronze,pale,.23+.27*sin(a*4+.03*q.z)+.21*k))
    for z,r,c,w in [(-24.08,10.66,sun,.59),(-22.89,10.14,cream,.219),(-18.42,7.93,sun,.621),(-17.47,7.816,pale,.187),(-14.01,4.629,sun,.48)]:
        t.hoop((0,0,z),r,w,c,26,6)
    m.rings([(-22.38,9.821,9.821),(-20.73,8.989,8.989),(-18.83,8.218,8.218)],blue,26,cap=False)
    for i in range(11):
        a=TAU*i/11
        with o.at((0,0,0),a):
            with o.at((0,-8.99,-20.61),(-.398,0,0)):
                apricot(t,(0.,0.,.0),1.51)
    t.orb((0,0,-26.11),3.91,sun,12,6)
    t.line((-9.83,0,-33.62),(9.83,.0,-33.62),.71,bronze,8,axis=Y)
    for s in [-1,1]:
        t.hoop((s*8.,0,-34.62),2.272,.48,sun,15,5,Y,Z)
        t.orb((s*9.94,0,-33.61),1.19,sea,9,4)
    m.line((0,0,-33.4),(0,0,-45.),.48,red,6)
    for j in range(9):
        a=TAU*j/9.
        m.tube([(.0,0,-42.),(sin(a)*1.6,cos(a)*1.6,-46.),(1.36+sin(a)*2.44,cos(a)*2.44,-53.94+cos(a*4.))],
               [.417,.66,1.14],red if j%3 else coral,5)
    t.hoop((0.,0.,-44.46),1.41,.527,pale,14,5)
    o.done()

def pliers():
    # The jaws of the duckbill tongs come to rest over the gilded rim.
    # Origin, centre of the rim in his left hand. Grip at (17, 14, 2).
    o=Object("Flatjaw")
    t=o.Turned
    m=o.Held
    for s in [-1,1]:
        t.tube([(-1.066,0,s*3.39),(1.19,.44,s*3.33),(2.31,.88,s*2.21),
            (4.23,2.47,s*.86),(6.41,3.76,-s*1.11),(9.04,6.4,-s*2.11),
            (13.61,11.23,-s*1.4),(20.36,16.72,-s*1.13)],
            [(1.39,.44),(1.48,.61),(1.43,.84),(1.18,1.26),(.89,1.27),
            (1.07,1.12),(1.01,1.08),(.86,.87)],steel if s==1 else slate,9,2,Y)
        m.tube([(9.04,6.4,-s*2.11),(11.12,8.72,-s*1.6),(16.92,13.98,-s*1.2),
            (20.14,16.83,-s*1.02),(22.33,17.14,-s*1.1)],
            [1.06,1.39,1.143,1.31,.78],blue if s==1 else sea,9,2,Z)
        t.tube([(8.77,6.13,-s*2.11),(9.72,7.16,-s*1.93)],[1.34,1.49],sun,9,axis=Z)
        t.tube([(20.84,16.92,-s*1.1),(21.42,17.,-s*1.1)],1.34,pale,8,axis=Z)
    p=V((5.184,2.98,0.))
    axis=V((-.546,.838,0.))
    t.line(p-axis*2.16,p+axis*2.16,1.66,sun,11,axis=Z)
    for s in [-1,1]:t.orb(p+axis*2.1*s,1.24,bronze,9,4)
    o.done()
    # A spare deck-light cap. While the girl is away we see the
    # craftsman dress the high spots all the way around this piece.
    o=Object("Portlid")
    t=o.Turned
    lathe(t,O,[(-3.48,7.74),(-3.2,8.99),(-2.76,9.07),(1.97,9.07),(3.48,8.73),(3.48,5.41),(1.86,5.18),(1.78,.071)],copper,32,
        paint=lambda q,a,k:pigment(bronze,'ffb54c',.35+.291*cos(a*8.2)+.39*k))
    t.hoop((0,0,.477),9.087,.321,sun,32,6)
    t.hoop((0,0,1.97),4.83,.375,pale,20,6)
    lathe(o.Held,O,[(1.68,4.69),(2.13,4.48),(2.36,3.32),(2.47,.229)],sea)
    for j in range(6):
        with o.at((0.,0.,0.),TAU*j/6):
            t.orb((0,-7.19,3.44),(.713,.766,.074),bronze,8,4)
            t.orb((0,-2.7,2.4),(.62,1.73,.26),ivory,8,4)
    t.orb((0,0,2.53),1.14,sun,9,5)
    o.done()
    o=Object("Bail")
    t=o.Turned
    t.line((-21,0.,0.),(9,0.,0.),1.38,chestnut,10,axis=Y)
    t.hoop((-21.,0.,0.),3.18,1.,sun,19,6)
    t.hoop((10.1,0.,0.),2.,.7,sun,16,6)
    for x in [-17.,-15.82,-14.61,-10.31,-9.74]:
        t.hoop((x,0,0),1.39,.377,pale,12,4,Y,Z)
    o.done()
    o=Object("Keeper")
    t=o.Turned
    lathe(t,O,[(.0,.81),(.64,.85),(1.,1.14),(1.35,.987),(1.58,.5)],pale,12)
    o.done()

def purse():
    # A small kiss-lock purse. Granny bound the two frames with yellow
    # thread. The scallops echo the rim of the apricot pies.
    o=Object("Moneypurse")
    t=o.Turned
    m=o.Held
    body=[(-4.2,6.17,3.43),(-3.9,8.53,4.36),(-3.32,9.29,4.95),(-.14,10.32,5.71),(2.1,10.122,5.81),
            (4.477,9.17,5.29),(5.6,8.43,4.46),(7.41,7.536,3.21),(8.22,7.031,2.385),(9.15,6.12,1.621)]
    def ripple(q,a,k):
        w=1.+(.012+.033*k)*cos(9.*a+.71*k)+.012*sin(a*6.-.713*k)
        return V((q.x*w,q.y*(w+.026*sin(7.*a)),q.z+.056*sin(7*a+k)))
    m.rings(body,red,36,2,power=.792,warp=ripple,
        paint=lambda q,a,k:pigment('842124','ec5834',.45+.21*cos(a*4.)+.26*sin(a*8.+.71*q.z)+.17*sin(pi*k)))
    m.rings([(-4.229,6.51,3.76),(-4.,8.633,4.4),(-3.51,9.28,4.99),(-2.21,9.947,5.46)],cherry,36,power=.79,
        warp=ripple,paint=lambda q,a,k:shade('82292a',.71+.23*k+.108*sin(a*7.)))
    def seam(a):
        return ripple(V((10.37*signpow(sin(a),.792),-5.79*signpow(cos(a),.792),-1.47+.481*cos(a*17.))),a,.31)
    m.tube([seam(TAU*j/91.) for j in range(91)],.234,'ffb964',6,loop=True,axis=Z)
    for j in range(22):
        a=TAU*j/22.
        m.tube([seam(a)+Z*.548,seam(a+.079)+Z*.552,seam(a+.144)+Z*.536],.118,milk,4,axis=Z)
    for s in (-1,1):
        with o.at(angle=pi if s<0 else .0):
            for k in [-1,1]:
                t.orb((k*8.01,-.067,6.56),1.36,bronze,9,5)
                t.orb((k*8.39,-.339,6.61),1.08,sun,10,4)
            t.tube([(-8.21,.0,6.29),(-7.41,-1.419,8.48),(-6.08,-1.561,9.19),(-3.64,-1.53,9.46),
                   (4.81,-1.63,9.391),(6.87,-1.56,8.83),(8.05,-.09,6.271)],.717,sun,9,3,Z)
            t.tube([(-3.01,-1.56,9.427),(-2.12,-1.,10.43),(-1.46,.061,11.36)],.71,bronze,9,2,X)
            t.orb((-1.46,.066,11.6),1.427,sun,13,7)
            t.orb((-1.93,-.933,12.367),.259,cotton,8,4)
            m.orb((0,-5.74,2.845),(3.59,.77,3.37),blue,16,7)
            m.hoop((0,-6.066,2.84),3.23,.276,cream,20,5,X,Z)
            apricot(m,(0,-6.58,2.853),2.537)
            for j in [-1,1]:
                m.orb((j*4.981,-5.69,3.46),(1.31,.451,.619),sun,8,5,(0,-j*.474,0))
                m.orb((j*4.671,-5.76,1.68),(.946,.34,.514),cotton,8,5,(0,j*.344,0))
    t.hoop((-9.045,.0,5.3),1.72,.329,sun,10,5,X,Z)
    m.tube([(-10.,.0,5.23),(-11.697,-1.6,4.73),(-11.43,-2.22,2.6)],.42,cream,5)
    t.orb((-11.396,-2.21,2.431),1.316,sea,10,7)
    m.tube([(-11.396,-2.21,1.6),(-11.427,-2.31,.38),(-11.06,-2.57,-1.461)],[.681,.97,1.42],sun,7)
    o.done()

def build():
    begin()
    o=Object("Tinbench")
    with o.at((0.,-56.,0.)):
        legs(o)
        surface(o)
        tray(o)
        spar(o)
    o.done()
    handle()
    chime()
    pliers()
    purse()
    finish("props/planish")

if __name__=='__main__':build()
