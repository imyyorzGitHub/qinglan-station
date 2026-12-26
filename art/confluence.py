"""A second life for the ship's telegraph, under the soda gauges.

A pair of spring pans on a sliding till. The two feed lines and the
enamel thumb grip all operate in both directions. Dimensions are in cm.
The pivots of the little tumblers are on the surface of their saucer.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from seltzer import *

pewter='356675'
jade3='123d41'
pale='ffe193'
walnut='823929'
rind='fff026'
kelp='235b51'
apricot='fc8c28'

def turn(m,rows,tone,n=28,**kw):
    m.rings([(a,b,b) for a,b in rows],tone,n,**kw)

def flower(o,x,y,z,r):
    # A carved six-petal blossom. The cream filling sits in the channel.
    with o.at((x,y,z),.0,r):
        m=o.Frame
        for i in range(6):
            k=TAU*i/6.
            u=X*sin(k)-Y*cos(k)
            m.orb(u*.677,(.248,.48,.078),plate,6,4,(0,0,k))
        m.orb((0.,0.,.034),(.31,.31,.13),gold,8,5)

def console():
    o=Object("Telegraph")
    m=o.Frame
    p=o.Brass
    m.box((0.,0.,-1.741),(148.,52.6,3.732),night,edge=1.842)
    m.box((0.,0.,-.973),(148.594,53.18,1.316),brass,edge=.619)
    m.box((0.,0.,-.167),(148.227,52.731,1.421),peacock,edge=.614)
    m.box((.0,.0,.699),(145.226,49.811,1.711),lagoon,edge=.688)
    for s in [-1.,1.]:
        # Stops and inlaid outlines around the balancing springs.
        m.box((s*72.19,.0,-.269),(4.799,50.654,5.287),night,edge=1.279)
        p.box((s*72.192,.0,2.111),(5.171,49.346,.969),glint,edge=.391)
        m.box((s*72.192,.0,2.311),(3.644,47.941,.988),peacock,edge=.478)
        for v in [-1.,1.]:
            p.orb((s*72.192,v*21.89,2.819),(1.248,1.248,.454),glint,8,5)
            m.box((s*72.192,v*21.89,3.259),(1.159,.243,.141),donut,(0.,0.,s*.34))
            flower(o,s*65.742,v*16.61,1.634,2.295)
            for k in range(3):
                m.orb((s*(65.3-.7*k),v*(20.617+1.649*k),1.61),.26+.072*k,cream,6,3)
            m.box((.0,v*25.54,-.112),(139.747,3.124,3.814),night,edge=.744)
            p.box((.0,v*25.31,1.776),(139.751,1.34,.731),glint,edge=.313)
            p.box((.0,v*26.99,-1.124),(139.741,.447,.529),brass,edge=.231)
        for x in (31.,55.):
            m.box((s*x,-6.4,-5.06),(4.751,37.768,3.354),cedar,edge=.883)
            m.box((s*x,-20.,-3.92),(4.82,8.,3.768),brass,edge=.374)
        for i in (0.,1.,2.):
            m.orb((s*72.2,i*4.309-4.31,2.827),(1.054,1.619,.309),glint,12,4)
        # The fitted saucer can depress 14 mm, enough to move the
        # water in the feed pipes, without touching the retaining ring.
        with o.at((s*40.,1.3,.0)):
            turn(m,[(1.52,21.6),(1.863,21.202),(2.137,19.7),(2.183,18.341)],night,44)
            p.hoop((0.,0.,1.766),22.687,.451,brass,48,6)
            turn(p,[(2.176,14.92),(2.477,14.74),(2.946,13.14),(3.793,9.471)],brass,32)
            for j in range(3):
                p.hoop((.0,.0,3.885+j*.773),9.281,.436,glint if j==1 else brass,22,6)
        # Double-acting loops at the head of the cabinet. Lock nuts
        # stay on the frame when the little tray is depressed.
        p.tube([(s*58.,1.3,3.),(s*64.,1.3,3.),(s*67.,4.,3.37),
                (s*67.,11.977,3.55),(s*68.,17.,1.99),(s*68.,20.,-.41)],1.226,brass,10,3)
        p.line((s*67.,7.,3.568),(s*67.,9.671,3.568),1.691,glint,8)
        for v in [-1.,1.]:
            p.tube([(s*23.,v*7.,3.188),(s*17.,v*7.,3.168),(s*11.,v*7.,4.433),
                    (s*7.,v*5.,4.431),(s*5.,v*3.,4.327)],1.377,brass,12,4)
            p.line((s*17.191,v*7.,3.157),(s*19.,v*7.,3.157),1.884,glint,10)
            p.line((s*10.387,v*7.,4.37),(s*12.042,v*7.,4.271),1.913,glint,10)
            flower(o,s*13.451,v*19.171,1.63,1.983)
        # Dotted travellers alongside the glass tube.
        for j in range(5):
            x=s*(9.388+j*2.248)
            p.orb((x,.0,1.61),(.539,.539,.236),glint,6,3)
    # Selector and lever housing, with a slot in a graduated brass arc.
    m.box((0.,1.281,3.848),(15.841,35.116,5.027),night,edge=2.11)
    p.box((.0,.731,5.917),(15.846,34.672,1.557),brass,edge=.651)
    m.box((.0,.518,6.209),(14.424,33.371,1.851),peacock,edge=.753)
    for s in [-1.,1.]:
        p.line((s*6.19,-13.878,7.094),(s*6.19,13.67,7.094),.317,glint,7)
    p.line((.0,-9.612,6.99),(.0,9.351,6.99),7.913,brass,38)
    m.line((.0,-9.884,6.99),(.0,9.54,6.99),7.019,night,34)
    for s in [-1.,1.]:
        with o.at((.0,5.477*s,6.99)):
            m.hoop((.0,.0,.0),7.791,.329,glint,28,6,X,Z)
    for i in range(11):
        a=-1.169+2.338*i/10.
        u=X*sin(a)+Z*cos(a)
        v=V((.0,-9.972,6.99))
        p.line(v+u*6.64,v+u*(5.331 if i in (0,5,10) else 5.956),.201,plate,5)
    # The two little semaphore arrows behind the thumb grip.
    for s in [-1.,1.]:
        for d in (1.,-1.):
            p.line((s*2.481,-20.43,1.74),(s*5.96,-20.43,1.74),.52,sand,7)
            p.line((s*4.34,-20.43+1.639*d,1.74),(s*6.112,-20.43,1.74),.586,glint,7)
    o.done()

def pan():
    o=Object("LemonScale")
    m=o.Frame
    p=o.Brass
    # Origin at fluted edge. Central hollow and contact patch below each cup.
    turn(m,[(-4.002,8.6),(-3.499,14.376),(-2.493,18.91),(-1.327,20.09),
            (-.559,20.981),(.557,21.801),(1.77,22.194),(2.011,21.813),
            (1.689,21.132),(.387,19.657),(.106,18.533),(.0,17.621)],'307670',52,
         paint=lambda v,t,k:pigment(kelp,'56bac0',.043+.79*k+.091*cos(t*26)))
    for r,d,h,c in [(22.16,.605,1.878,glint),(21.03,.256,1.616,cream),(18.657,.208,.117,sand)]:
        p.hoop((.0,.0,h),r,d,c,60,6)
    turn(m,[(.0,17.26),(.093,17.26)],jade2,52)
    for i in range(34):
        a=TAU*i/34.
        x=19.411*sin(a)
        y=-19.411*cos(a)
        m.orb((x,y,.521),(.37,.612,.18),sand,6,3,(.0,.0,a))
    # Curved brackets under the sloping ivory name strip.
    for s in [-1.,1.]:
        p.tube([(s*12.,-13.6,-1.477),(s*12.,-18.532,1.24),
                (s*12.,-20.871,2.462),(s*12.,-23.,1.861)],.833,brass,8,3)
    with o.at((0.,-23.61,1.983),(-.797,.0,.0)):
        enamel(m,.0,.0,.0,39.119,6.218,plate,glint,.629)
    o.done()

def lever():
    o=Object("TelegraphLever")
    p=o.Brass
    m=o.Frame
    # Lever rolls in the X-Z plane. Thumb bar 17 cm from the main axle.
    m.line((0.,-9.72,.0),(.0,-10.317,.0),4.08,ruby,24)
    p.line((0.,-10.32,.0),(.0,-10.86,.0),3.356,glint,12)
    p.line((0.,-10.83,.0),(.0,-11.68,.0),2.38,brass,6)
    m.line((0.,-11.617,.0),(.0,-11.731,.0),1.22,night,6)
    m.tube([(.0,-10.48,.0),(.0,-10.42,3.461),(.0,-10.32,8.146),
            (.0,-12.134,12.21),(.0,-13.97,17.)],1.252,peacock,14,5)
    p.line((.0,-10.479,4.321),(.0,-10.411,7.66),1.672,glint,14)
    for s in [-1.,1.]:
        p.line((s*7.43,-14.,17.),(s*6.19,-14.,17.),1.76,glint,18)
        p.orb((s*7.522,-14.,17.),(1.02,1.39,1.39),brass,15,7)
    with o.at((0.,-14.,17.),(0.,pi*.5,.0)):
        turn(m,[(-6.42,1.37),(-6.196,1.85),(-5.35,1.901),(-4.519,1.654),(-3.94,1.613),
                (3.947,1.61),(4.479,1.654),(5.371,1.894),(6.181,1.841),(6.411,1.365)],red,24,
            paint=lambda v,t,k:pigment(ruby,'f2402b',.53+.37*sin(t+.671)))
        for v in [-5.71,-4.414,4.414,5.71]:
            p.hoop((.0,.0,v),1.849 if abs(v)>5. else 1.684,.147,pale,18,6)
    o.done()

def glass():
    # The liquid and the shell render on separate materials. A floating
    # island of ice crystals sits at the actual meniscus, below the rim.
    o=Object("TelegraphGlass")
    m=o.Frame
    turn(m,[(.0,4.476),(.46,5.138),(.86,5.321),(1.416,5.268)],'73aaa1',34)
    m.hoop((.0,.0,1.372),5.147,.292,'e7fff4',36,6)
    m.hoop((.0,.0,.416),4.917,.124,plate,32,6)
    turn(o.Glass,[(1.352,5.202),(4.,5.509),(9.76,5.974),(15.862,6.436),(16.183,6.413)],
         'ffeb99',36,cap=False)
    m.hoop((.0,.0,16.18),6.338,.374,'d0f2db',36,7)
    m.hoop((.0,.0,16.26),6.441,.147,salt,36,5)
    for s in [-1.,1.]:
        a=.738*s
        v=X*sin(a)-Y*cos(a)
        for j in range(3):
            p=Z*(3.84+j*3.963)+v*(5.578+j*.329)
            m.line(p+X*s*.054,p-X*s*.592+Y*(-.37),.109,salt,5)
    o.done()
    o=Object("TelegraphIce")
    m=o.Frame
    for j in range(5):
        a=TAU*j/5.+.372
        p=V((3.181*sin(a),-3.071*cos(a),-.453+rnd(-.1,.5)))
        with o.at(p,(rnd(-.427,.617),rnd(-.34,.48),a+.391)):
            m.box((0.,0.,0.),(3.361,3.341,3.372),choice(['b6d6bc','cadfc6','dbebc9','d7ebd0']),edge=.845)
            m.box((-.124,-1.371,1.053),(1.29,.429,.427),'fffce3',(-.71,.0,.0),edge=.181)
    for j in range(18):
        a=TAU*j/18.
        r=rnd(4.881,5.867)
        m.orb((r*sin(a),-r*cos(a),.07),rnd(.144,.568),'fff3c5',6,3)
    o.done()

def straw(o,k):
    m=o.Frame
    top='c12c24' if k in (0,3) else '0d7167' if k==1 else 'dc5e19'
    a=V((2.472,1.285,9.241))
    b=V((5.182,1.484,22.163))
    c=V((8.52,1.752,24.388))
    m.tube([a,a.lerp(b,.42),a.lerp(b,.86),b,c],.433,plate,10,4)
    # Diagonal candy stripe.
    for j in range(5):
        v=a.lerp(b,.096+j*.184)
        m.tube([v+V((.464*sin(t*.414),-.45*cos(t*.414),.171*t)) for t in range(15)],.123,top,5)
    d=(c-b).normalized()
    m.line(b.lerp(c,.461),c,.439,top,10)
    m.line(c,c+d*.037,.318,chestnut,9)

def sweet(o,p,scale=1.):
    with o.at(p,.0,scale):
        m=o.Frame
        pts=[]
        widths=[]
        for i in range(46):
            t=i/45.
            a=t*15.12+2.12
            r=4.2*(1.-t**1.392)
            pts.append((r*sin(a)+.636*t**7,r*cos(a),.371+t*5.771+3.19*t**8))
            widths.append(1.346*(1.-.926*t**5))
        m.tube(pts,widths,'ef7316',12,2,axis=Z,
               paint=lambda v,a,t:pigment('dd5508','ffe543',.38+.201*cos(a-.64)+.331*t))
        for i in range(4):
            x=-1.78+.461*i
            m.orb((x,-5.081+.804*i,1.188+1.732*i),(.681-.073*i,.514,.323),pith,8,4,(.0,.0,-.34))

def topping(k):
    o=Object("TelegraphTaste"+str(k))
    m=o.Frame
    straw(o,k)
    # Two limes, a star flower or slices of the island lemons. Distinct
    # rims and fronts remain readable together at three drinks per pan.
    c=tints[k]
    turn(m,[(5.421,5.777),(8.877,6.036)],deep[k],28,cap=False)
    for d in (5.491,8.786):
        m.hoop((.0,.0,d),5.766+(d-5.49)*.081,.163,pale,28,5)
    if k!=2:
        x=-4.994
        with o.at((x,-2.317,16.56),(-.43,-.181,-.81)):
            wheel(o,(.0,.0,.0),['ffbd29','9adb4a','ffbd3a','ffbb1e'][k],.655,.179)
            if k==3:wheel(o,(3.34,1.287,.821),'f9dc34',.605,.846)
        twig(m,(-1.174,1.476,14.917),(-5.661,4.193,19.938),1.829,'31894c')
        twig(m,(-1.174,1.476,15.047),(1.212,3.86,20.555),1.674,'78b12f')
    else:
        sweet(o,(.0,.0,13.93),.862)
        twig(m,(-2.074,1.376,15.017),(-7.12,2.856,18.555),1.947,'419847')
        sunflower(o,(-4.295,-1.77,17.799),2.913,'fff6e9',V((-.51,-.681,.903)),6)
    # Enamel badge with one dot per position on the parent bank.
    with o.at((0.,-6.028,7.21),(-.112,.0,.0)):
        bead(m,.0,.044,.0,3.071,glint,22)
        bead(m,.0,-.122,.0,2.639,c,22)
        if k==2:
            sunflower(o,(.0,-.312,.0),2.31,'fffbe8',V((0.,-1.,.0)),6)
        else:
            wheel(o,(0.,-.212,.0),'ffb413' if k==0 else pith,.291,.131)
            if k==3:wheel(o,(.788,-.651,.362),rim,.241,.638)
        twig(m,(.0,-.69,1.523),(2.214,-.419,2.499),.678,'3b8e48')
    o.done()

def ladle(k):
    # Unused ingredients stay in a wooden measure. Twin pouring lips,
    # a short turned handle and a circular hole for the rack hook.
    o=Object("TelegraphTaste"+str(k))
    m=o.Frame
    p=o.Brass
    turn(m,[(.0,4.414),(.51,5.118),(1.878,6.193),(3.716,6.671),
            (5.267,6.791),(5.743,6.36),(5.441,5.909),(3.194,5.139),(1.821,3.19)],
         honey,32,paint=lambda v,a,t:pigment(ash,'eeae53',.426+.193*cos(a*15.)+.291*t))
    m.hoop((0.,0.,5.584),6.463,.314,cream,27,6)
    p.hoop((0.,0.,3.361),6.554,.423,brass,30,7)
    m.hoop((0.,.0,1.319),5.661,.236,pale,29,6)
    m.tube([(.0,5.,3.842),(.0,7.241,5.268),(.0,8.792,7.553),
            (.0,10.363,10.207),(.0,11.833,12.667)],[1.614,1.444,1.353,1.464,1.649],honey,13,3)
    p.line((.0,7.974,6.433),(.0,8.873,7.978),1.736,glint,16)
    p.hoop((0.,12.117,13.223),1.608,.664,brass,17,7,X,V((0.,.45,.893)))
    for v in [-1,1]:
        stud(m,(v*2.782,-5.961,3.431),.719,glint)
    if k==4:
        peel(o,(.0,.0,8.857),.957,(-.518,.271,.44),True)
    else:
        turn(m,[(3.83,5.773),(5.632,6.037),(6.268,4.415)],apricot,27)
        sweet(o,(0.,0.,5.786),1.096)
        m.tube([(-2.891,-3.732,6.563),(-3.239,-5.269,6.136),(-3.297,-5.94,5.889),
                (-3.421,-6.231,4.594),(-3.298,-6.427,2.982)],[.877,.781,.817,.658,.524],
               'ffac0f',9,3)
        m.orb((-3.298,-6.47,2.831),(.769,.713,.957),'ffa50d',10,7)
        m.orb((-3.647,-6.917,3.211),.241,'fff292',7,4)
    o.done()

def essence():
    # One airborne token per scoop. They leave different glasses and
    # follow separate arcs, so their count survives all four gear changes.
    o=Object("CitrusJet")
    with o.at((0.,.0,.0),(-.663,.0,.0)):
        wheel(o,(0.,0.,0.),'ffe718',.501)
        twig(o.Frame,(1.377,-.464,2.518),(4.494,-.324,3.714),1.071,'70ab3f')
        twig(o.Frame,(1.219,-.431,2.612),(1.429,-.71,4.613),.689,'367a3f')
    o.done()
    o=Object("NectarJet")
    m=o.Frame
    turn(m,[(-3.213,.785),(-2.713,1.751),(-1.99,2.516),(-.832,2.927),
            (.235,2.775),(1.348,2.126),(2.408,1.426),(4.782,.322)],gold,17,
         warp=lambda v,t,k:v+X*.784*k**4,
         paint=lambda v,t,k:pigment('f46d0f','ffe33a',.05+.917*k+.1*cos(t*2.37)))
    m.orb((-1.483,-2.148,.521),(.451,.411,1.15),'fffce8',9,7,(-.372,.482,.697))
    m.orb((.951,-2.429,-1.893),(.903,.294,.389),'ffd84c',8,5,(.412,-.142,.184))
    o.done()

if __name__=='__main__':
    begin()
    console()
    pan()
    lever()
    glass()
    essence()
    for k in range(4):topping(k)
    for k in (4,5):ladle(k)
    finish('props/confluence')
