"""Lan's little sea diary. An ink chart and last summer's pressed daisy.
The left stack swings on its stitched edge. Blue buckram on the covers,
copper corners, one frayed ribbon and a tiny painted tug on the back.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from petals import ray

ivory='f8e7b6'
fox='d29a5d'
papyrus='ecce8e'
moss='767641'
brass='cc8d49'
gold='fbc461'
ox='88382c'
ink='344b54'
hull='285362'
marine='29667a'
navy='193d4d'
chamois='d8af6c'
rust='c0482e'
dune='fff1c4'
aqua='93c1b1'
bay='409b97'
dawn='ffecb0'
def corners(m,p,s,c,h):
    x,y,z=p
    for t in [-1,1]:
        for a in [-1,1]:
            p=V((x+t*s,y+a*c,z))
            m.line(p,p-X*t*1.67,h,brass,6)
            m.line(p,p-Y*a*1.67,h,brass,6)
            m.orb(p-X*t*.553-Y*a*.51,h*1.41,gold,8,4)

def leaf(o,s):
    m=o.Held
    x=6.668*s
    m.box((x,0,-1.222),(13.171,19.666,.713),navy,edge=.239)
    m.box((x,0,-1.477),(12.939,19.413,.361),hull,edge=.168)
    m.box((x,.0,-1.651),(11.977,18.38,.168),marine,edge=.074)
    # Leather patches and saddle stitch, each leaf a single plane of colour.
    corners(m,(x,.0,-1.589),6.223,9.424,.206)
    for n in [-1,1]:
        for j in range(-18,19):
            m.box((x+5.671*n,j*.466,-1.735),(.052,.296,.039),gold)
        for j in range(-11,12):
            m.box((x+j*.498,n*8.72,-1.736),(.327,.051,.038),gold)
    for k in range(7):
        col=choice([fox,papyrus,'deb572',ivory])
        z=-.901+k*.108
        m.box((s*6.494,.0,z),(12.783+rnd(-.081,.061),18.778+rnd(-.065,.071),.154),col)
    m.box((s*6.523,.0,-.1431),(12.823,18.713,.13),ivory,edge=.064)
    # A folded paper hinge, slightly higher than the pages it binds.
    m.box((s*.181,.0,-.597),(.232,19.225,1.367),navy,edge=.087)
    for i in range(14):
        y=i*1.33-8.65
        m.line((s*.213,y,-.36),(s*.218,y,.021),.086,'976348',7)
        m.line((s*.212,y,.021),(s*.622,y,-.041),.053,'83593f',7)
        m.orb((s*.609,y,-.064),(.103,.096,.039),chestnut,7,4)
    for n in [-1,1]:
        m.box((x,n*8.77,-.067),(11.51,.069,.031),fox)
        m.box((x+5.72*n,.0,-.066),(.071,17.497,.041),chamois)
    for j in range(19):
        m.box((s*1.263,j*.879-7.869,-.045),(.537 if j%5==0 else .21,.061,.036),fox)
    for n in range(55):
        m.orb((x+rnd(-5.81,5.81),rnd(-8.91,8.91),-.0674),(.024,.065,.028),'dbbd83',5,3)
def rose(m,p,size):
    m.hoop(p,size,.036,ink,48,4)
    m.hoop(p,size*.736,.031,rust,37,4)
    for i in range(16):
        a=TAU*i/16.
        arc=V((cos(a),sin(a),0.))
        u=V((sin(a),-cos(a),0.))
        stem=V(p)+Z*.021
        tip=stem+arc*size*(1.286 if i%4==0 else .787 if i%2==0 else .42)
        r=size*(.137 if i%2==0 else .098)
        for s in [-1.,1.]:
            m.close([m.pt(v,ox if s==1 and i%4==0 else ink if s==1 else fox)
                for v in (stem+u*s*r*.17,stem+arc*r*1.289+u*s*r,tip)],s<0.)
    m.orb(V(p)+Z*.043,(.123,.123,.037),brass,9,4)
def island(m,p,r,c):
    n=26
    cx,cy=p
    samples=[]
    for j in range(n):
        a=TAU*j/n
        x=cos(a)*r*(1.+.152*cos(a*4.13)+.244*cos(3.*a))
        y=sin(a)*r*(.927+.136*sin(7.13*a))
        samples.append(V((x,y,.0)))
    for k,(width,tone) in enumerate([(1.47,'b0ceae'),(1.139,'6eb1a7'),(.98,'4a9898'),(.927,dune),(.821,c)]):
        origin=V((cx,cy,-.039+k*.011))
        start=m.pt(origin,pigment(tone,gold,.31))
        pts=[m.pt(origin+v*width,tone) for v in samples]
        for i in range(n):
            m.face(start,pts[i-1],pts[i])
    for j in range(5):
        x,y=cx+r*rnd(-.51,.51),cy+r*rnd(-.38,.38)
        m.orb((x,y,.017),(.101,.149,.021),choice([moss,'aa9148','5b9361']),7,3)
def chart(o):
    m=o.Held
    # Clipped meridians, small depth crosses, sandbanks and soundings.
    m.box((-6.684,-.244,-.061),(11.198,14.326,.021),'ebdfaf')
    for x in range(-11,-1):
        m.box((x,-.3,-.044),(.019,14.031,.019),shade(chamois,1.14))
    for j in range(14):
        m.box((-6.692,j-6.855,-.036),(10.98,.026,.018),'ecd29e')
    for i in range(19):
        x=rnd(-11.66,-2.)
        y=rnd(-6.94,6.637)
        m.box((x,y,-.026),(.142,.026,.021),'be9a6b')
        m.box((x,y,-.026),(.026,.142,.021),'be9a6b')
    rose(m,(-10.142,4.977,.031),1.334)
    for loc,r,col in [((-4.036,4.46),1.489,'87aa5f'),((-7.631,.017),1.348,'8fb071'),((-4.847,-5.013),1.061,'809956'),
                     ((-10.714,-2.54),.66,'849e65'),((-9.42,-3.56),.41,'b9b15e'),((-8.824,-4.23),.23,'77844b'),
                     ((-3.68,-2.023),.447,'92ac6a')]:
        island(m,loc,r,col)
    # Lighthouse tower at home. The dashed run comes back to this port.
    with o.at((-4.056,4.619,.084),.12,.668):
        for j in range(4):
            w=.901-j*.091
            m.box((0.,.561*j,.0),(w,.588,.026),[cream,rust][j%2])
        m.box((0.,2.12,.0),(1.06,.216,.026),ink)
        m.box((.0,2.394,.0),(.736,.349,.026),gold)
        m.close([m.pt(v,rust) for v in [(-.622,2.613,.0),(.622,2.613,.0),(.0,3.157,.0)]])
    path=curve([(-4.08,-4.83,.077),(-6.162,-5.73,.077),(-9.891,-6.12,.077),
        (-11.336,-3.72,.077),(-8.37,-1.17,.077),(-5.661,-.461,.077),
        (-5.111,1.14,.077),(-6.673,2.99,.077),(-5.117,4.227,.077)],12)
    for i in range(1,len(path),2):
        m.line(path[i-1],path[i],.043,rust,5)
    for i in (0,29,56,-1):
        m.hoop(path[i],.177,.071,rust,12,4)
        m.orb(path[i],.091,ink,6,3)
    # Morning steamer with deckhouse, red funnel and two puffs.
    with o.at((-8.,-5.793,.136),.287):
        m.close([m.pt(v,navy) for v in [(-.947,-.243,0.),(.837,-.243,.0),(1.237,.243,.0),(-1.177,.243,.0)]])
        m.box((.0,.47,.0),(1.694,.461,.072),dawn)
        m.box((-.26,.98,.0),(.296,.594,.073),rust)
        m.box((.0,.711,.091),(1.7,.11,.131),navy)
        for i in range(2):
            m.orb((-.049+.407*i,1.334+.34*i,.064),(.251,.152,.043),fox,7,3)

def pressed(o):
    m=o.Held
    # An insert, two strips of linen and a single missing petal.
    with o.at((6.612,.231,.0),-.12):
        m.box((-.061,-.024,-.044),(9.4,14.221,.043),'c69c66',edge=.017)
        m.box((0.,0.,-.012),(9.33,14.111,.058),dune,edge=.019)
        for s in (-1,1):
            m.box((s*4.077,.0,.029),(.056,13.1,.037),chamois)
            m.box((.0,6.51*s,.029),(8.24,.063,.037),chamois)
        for i in range(6):
            x=rnd(-2.,2.)
            y=rnd(-5.,5.)
            m.orb((x,y,.027),(.081,.061,.019),'eac78b',7,3)
        herb=[(1.181,-4.267,.079),(.764,-3.41,.083),(-.163,-1.37,.079),(-.378,.761,.079),(-.214,1.847,.089)]
        m.tube(herb,[.071,.091,.087,.062,.103],'6d5627',7,res=3)
        m.tube([(-.19,-1.418,.071),(-1.421,-1.341,.137),(-2.82,-.582,.112),(-3.391,-.13,.068)],
            [(.116,.04),(.497,.027),(.233,.026),(.019,.042)],moss,8,3,axis=Y)
        m.tube([(.289,-2.681,.085),(1.53,-2.138,.081),(2.64,-1.13,.091)],
            [(.111,.051),(.521,.051),(.079,.029)],'979441',8,3,axis=Y)
        for s in [-1.,1.]:
            a=s*.236
            m.box((.284-s*.683,-2.042+s*1.109,.163),(2.734,.584,.046),'e7c585',(0,0,a),edge=.023)
            m.box((.284-s*.683,-2.041+s*1.109,.189),(2.531,.362,.025),'efd398',(0,0,a))
        with o.at((-.217,1.954,.137)):
            for j in range(16):
                if j==2:continue
                angle=TAU*j/16+.024
                colour=choice(['d79247','d97537','dd8937','fa9546','e09243'])
                rad=rnd(2.368,3.11)
                ray(m,angle,.273,rad,.399,.0,.0,colour,'a1491d',.107,.043,.382,6,5,.014,.034)
                u=V((cos(angle),sin(angle),0.))
                m.line(u*.51+Z*.031,u*rad*.78+Z*.061,.019,'faab42',5)
            m.orb((0,0,.061),(.833,.844,.081),'ae5824',13,6)
            for j in range(36):
                a=j*2.39997
                r=.742*sqrt(j/35.)
                m.orb((r*cos(a),r*sin(a),.119),(.108,.117,.068),choice(['e4a42f','ffc641','ffcb67','df8f1d']),6,3)
        # The crescent where the flower fell away has left a thin stain.
        with o.at((1.997,-4.153,.067),.71):
            ray(m,-2.,.01,2.14,.381,.017,.004,'eda23b','eb8d3f',.071,.037,.113,5,5,.01)
    m=o.Turned
    m.tube([(8.11,9.13,-.337),(8.417,9.712,-.063),(8.817,9.327,.117),(8.747,7.135,.133),
        (8.276,6.968,.103),(8.071,7.416,.094),(8.213,8.527,.096)],
         .074,brass,7,res=4,axis=X)
    # Narrow red bookmark, fading to the colour of the evening sky.
    m=o.Held
    m.strap([(1.41,-7.791,-.54),(1.71,-9.777,-.387),(1.873,-10.89,-.307),(1.61,-12.487,-.617)],
          .433,rust,axis=X,thick=.068)
    m.strap([(1.691,-9.782,-.333),(1.854,-10.887,-.236),(1.608,-12.495,-.539)],
          .067,gold,axis=X,thick=.029)
    m.orb((1.617,-12.491,-.567),.316,'be6631',11,6)
    m.hoop((1.623,-12.471,-.614),.409,.086,gold,12,6)

def skipper():
    o=Object("LogPort")
    leaf(o,-1)
    chart(o)
    m=o.Turned
    # A little brass anchor over two waves, readable as the cover turns.
    with o.at((-6.697,-1.961,-1.743)):
        m.hoop((.0,.0,.0),3.514,.066,gold,41,5)
        m.hoop((.0,.0,.0),3.294,.047,gold,39,5)
        m.line((0.,-2.36,0.),(0.,1.597,0.),.169,gold,9)
        m.line((-1.043,.842,0.),(1.043,.842,0.),.113,gold,8)
        m.hoop((.0,1.873,.0),.462,.139,gold,17,6)
        m.tube([(-2.03,-.644,.0),(-1.342,-1.716,.0),(.0,-2.021,.0),(1.342,-1.716,.0),(2.03,-.644,.0)],
            .138,gold,6,res=4)
        for s in [-1.,1.]:
            v=V((2*s,-.647,.0))
            m.line(v,v-X*s*.773-Y*.297,.143,gold,6)
            m.line(v,v+X*s*.074-Y*.861,.137,gold,6)
            m.orb((s*1.027,.846,.0),.184,brass,9,4)
        for y in [-5.61,-4.973]:
            m.tube([(.298*k,y+.177*cos(k*.81),.0) for k in range(-14,15)],.062,gold,6,axis=Z)
    o.done()
    o=Object("LogStarboard")
    leaf(o,1)
    pressed(o)
    o.done()
if __name__=='__main__':
    begin()
    skipper()
    finish("props/lastsummer")
