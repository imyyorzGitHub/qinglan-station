"""Tools for the first ferry's provisions. Centimetres. The flywheel,
press head, body, fruit, waffle iron, face, bell and hands all move separately.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from citron import wheel,peel
from market import cast

teal='147c7a'
deep='174857'
shell='ffedc2'
rim='e6a334'
sun='ffcf46'
warm='e7532b'
steel='334751'
iron='25313b'
sand='fae2af'
bluegrey='699da0'
brass='c87025'
spruce='7e4424'
grip='913b24'
leaf='679537'
poppy='e63d20'
cool='bdbca8'

def disk(m,p,r,w,c,n=24):
    m.line(V(p)-Z*w,V(p),r,c,n)

def press():
    # A wide, flared cast-iron foot. A wooden board protects the worktop.
    o=Object("Leverpress")
    m=o.Frame
    m.box((.0,1.36,1.44),(58.,48.,2.913),oak,edge=1.12)
    m.box((-6.7,-25.1,1.43),(26.,27.,2.9),wood,edge=.83)
    m.box((-6.7,-25.1,2.66),(25.7,26.3,1.),teal,edge=.72)
    for j in range(6):
        m.box((j*3.196-14.69,-27.3,3.167),(1.26,14.,.294),deep,edge=.111)
    m.hoop((-6.7,-27.4,3.189),9.652,.362,rim,30,5)
    for s in [-1.,1.]:
        for k in [-1.,1.]:
            o.Brass.orb((s*25.7,k*18.61,3.),(1.316,1.316,.833),brass,8,4)
    m.rings([(2.81,26.,20.,.0,3.),(5.1,26.,20.,.0,3.),(7.61,23.66,18.1,.0,3.),
             (8.,21.61,15.88,.0,3.)],teal,32,power=.564)
    for j in range(5):
        m.box((j*7.81-15.6,-17.25,5.13),(4.64,1.,2.),deep,edge=.381)
    # Pedestal, fluted collecting bowl and enamel filter.
    with o.at((-6.7,5.1,.0)):
        m.rings([(7.,12.,12.),(9.,12.61,12.61),(13.,6.681,6.681),(21.,6.71,6.71),(24.,9.,9.)],
            deep,19,paint=lambda p,t,k:shade(teal,.84+.226*cos(t*4.07)))
        for z,r in [(9.,11.7),(12.,7.6),(21.1,7.66)]:
            m.hoop((.0,.0,z),r,.88,rim,24,5)
        m.rings([(22.14,7.,7.),(24.,12.,12.),(27.,16.6,16.6),(30.88,17.,17.),(31.3,16.23,16.23),
                 (31.15,14.,14.),(29.1,12.33,12.33),(27.9,10.,10.)],shell,32,
                paint=lambda p,t,k:shade(shell,.943+.086*cos(t*12.43)))
        m.hoop((.0,.0,31.),16.64,.974,deep,32,6)
        m.hoop((.0,.0,26.),15.99,.413,teal,32,5)
        disk(m,(.0,.0,29.74),12.,1.61,bluegrey,24)
        for j in range(30):
            a=TAU*j/30.
            m.line((8.*cos(a),8.*sin(a),29.94),(11.*cos(a),11.*sin(a),29.94),.339,deep,5)
        disk(m,(.0,.0,30.886),8.946,1.13,rim)
        m.rings([(29.4,5.,5.),(31.,7.32,7.32),(35.,5.143,5.143),(37.,2.91,2.91),(37.9,.34,.34)],'edc653',24,
                warp=lambda v,t,q:v*.999+V((sin(t),-cos(t),.0))*.756*cos(t*8.)*sin(pi*q))
    # Gravity tube. Its endpoint is the top of the liquid stream.
    m.tube([(-6.7,-9.,26.),(-6.7,-13.,26.),(-6.7,-17.,27.6),(-6.7,-24.33,27.6),
            (-6.7,-27.26,26.69),(-6.7,-27.4,23.98)],1.893,'d78833',13,3)
    m.hoop((-6.7,-27.4,24.39),1.93,.39,deep,14,5)
    # Cast arch and a guide for the rising screw.
    for x in [-23.92,10.58]:
        m.tube([(x,13.3,6.),(x,13.3,13.),(x,12.9,42.),(x,11.,50.6),
                (mix(x,-6.7,.49),5.1,54.3),(-6.7,5.1,54.43)],[5.64,3.729,3.4,4.191,3.943,4.6],
                teal,12,3)
        for z in [12.,43.]:
            m.hoop((x,13.01,z),3.61,.76,rim,13,6)
        m.line((x,9.6,13.),(x,9.6,43.),.794,deep,7)
    disk(m,(-6.7,5.1,59.3),6.64,10.94,deep,19)
    for z in [48.4,58.89]:
        m.hoop((-6.7,5.1,z),6.441,.648,rim,23,6)
    m.line((10.,11.,28.966),(21.1,21.7,29.7),4.63,deep,13)
    m.tube([(10.49,13.2,13.),(10.49,13.2,22.),(14.,19.,31.),(18.4,21.6,29.7)],3.44,rim,10,2)
    wheel(o,(10.58,9.07,40.1),sun,.61,.167)
    # Maker's sign in front, just above the arch.
    with o.at((-6.7,-1.24,54.41)):
        m.line((.0,-1.9,.0),(.0,.99,.0),5.81,deep,19)
        wheel(o,(.0,-2.,.0),rim,.766,-.1461)
        for s in [-1.,1.]:
            twig(o.Furnish,(.0,.0,3.),(7.17*s,.41,8.),1.989,leaf)
    o.done()
    o=Object("Rotor")
    m=o.Frame
    # The zero position of the wooden handle is on the right rim.
    with o.at((.0,-1.627,.0),size=.738):
        cast(o,"Brass",brass,rim,shell)
    for j in range(6):
        a=TAU*(j+.5)/6.
        dx=cos(a);dz=sin(a)
        m.line((dx*2.,.0,dz*2.),(dx*14.6,.0,dz*14.6),1.122,deep,9)
        m.orb((dx*14.2,.0,dz*14.2),1.73,teal,9,4)
        m.orb((dx*14.2,-1.416,dz*14.2),.716,cream,8,5)
    for d,r,col in [(0.,14.84,teal),(-1.467,14.61,shell),(1.47,14.61,brass)]:
        m.hoop((.0,d,.0),r,1.673 if d==.0 else .421,col,37,6,X,Z)
    m.line((.0,-4.384,.0),(.0,2.936,.0),3.67,deep,18)
    m.line((.0,-4.547,.0),(.0,-4.42,.0),2.147,rim,11)
    m.line((.0,.0,.0),(14.2,.0,.0),1.863,brass,11)
    m.line((14.2,-1.,.0),(14.2,27.013,.0),1.231,rim,10)
    m.line((14.2,11.6,.0),(14.2,26.1,.0),2.097,grip,12)
    for y in [11.7,13.,24.7,26.]:
        m.hoop((14.2,y,.0),2.04,.432,shell,13,5,X,Z)
    m.orb((14.2,27.,.0),2.21,rim,10,6)
    o.done()
    o=Object("Piston")
    m=o.Frame
    # Descends 7.6 cm along a left-handed screw.
    m.rings([(.0,9.17,9.17),(.97,10.8,10.8),(2.27,10.8,10.8),(2.39,8.21,8.21),(5.641,5.77,5.77)],teal,26)
    m.hoop((.0,.0,.74),10.7,.427,rim,28,5)
    disk(m,(.0,.0,28.),2.58,23.49,bluegrey,18)
    m.tube([(2.62*cos(a*.309),2.62*sin(a*.309),5.83+a*.112) for a in range(196)],.407,deep,6)
    disk(m,(.0,.0,30.95),3.79,3.639,deep,14)
    m.hoop((.0,.0,30.1),3.77,.538,rim,15,6)
    o.done()
    o=Object("Skin")
    m=o.Frame
    m.rings([(.0,7.326,7.326),(1.149,7.151,7.151),(4.3,6.192,6.192),(6.57,4.46,4.465),(8.14,2.13,2.13),(8.63,.461,.461)],
            sun,22,paint=lambda p,t,k:pigment('ef7d14','fff751',.38+.59*k+.143*sin(t*2.51)))
    m.hoop((.0,.0,.0),6.883,.543,'fdf6b1',26,6)
    m.orb((.0,.0,8.5),.767,leaf,8,5)
    o.done()

def scallop(m,p,sz=1.,angle=.0,tone=0):
    # Fluted, shell-shaped butter biscuits. The lip is more toasted than
    # the springy centre. Each ridge widens as it fans away from the heel.
    dark_edge,centre=[('8b3915','ffcb61'),('dca652','fff4c2'),('202f3e','5b6a68'),('a45021','f9bb53')][tone]
    def colour(x,y,h):
        rate=.31+.45*h+.176*cos(y*.49)+.061*sin(x*1.881)
        return pigment(dark_edge,centre,rate)
    with m.at(p,angle,sz):
        f=m.Frame
        def emboss(v,a,t):
            return V((v.x*(1.+.213*cos(a)),v.y*(1.+.049*cos(7.*a)),v.z))
        f.rings([(.0,3.946,5.94),(.513,5.41,7.13),(1.621,5.761,7.469),(2.416,5.63,7.19),
                 (3.,4.606,6.3),(3.633,2.799,4.11),(3.846,.214,2.74)],dark_edge,32,1,
                warp=emboss,paint=lambda v,a,t:colour(v.x,v.y,t))
        for j in range(-3,4):
            a=j*.303
            spine=[]
            for i in range(7):
                k=i/6.
                x=5.33*sin(a)*(.216+.931*k)
                y=mix(4.697,-6.923*cos(a),k)
                z=2.921-.733*abs(a)+1.191*sin(pi*k)-.66*k*k
                spine.append((x,y,z))
            f.tube(spine,[.231,.416,.566,.717,.763,.732,.566],centre,7,2,
                   paint=lambda v,a,t:colour(v.x,v.y,.43+.54*cos(a)-.193*t))
        if tone==0:
            for j in range(19):
                x,y=rnd(-3.876,3.876),rnd(-4.78,4.7)
                z=4.287-.054*x*x-.043*y*y
                if j%4:
                    f.box((x,y,z),(rnd(.237,.666),rnd(.33,.641),.376),choice([milk,cream,'fffbe1']),
                          (rnd(-.54,.46),rnd(-.371,.649),rnd(.0,pi)),.061)
                else:
                    f.orb((x,y,z-.113),(.4,.58,.221),rim,6,4)
    return
def cluster(o,y=.0,r=8.961,z=.0,tone=0):
    for j in range(3):
        a=j*TAU/3.
        scallop(o,(sin(a)*r,y-cos(a)*r,z),1.,a,tone)
def iron_cast():
    o=Object("CastIron")
    m=o.Frame
    # Red enamel oven with a miniature pressure dial and a brass bell.
    m.box((.0,.0,1.493),(55.,48.,3.036),oak,edge=1.079)
    m.box((.0,.0,3.33),(51.31,44.,1.893),deep,edge=.689)
    m.rings([(3.679,24.32,20.),(4.06,24.72,20.669),(8.36,24.173,20.279),
             (10.1,22.147,18.96)],warm,32,power=.51,paint=lambda p,t,k:shade(warm,.961+.146*cos(t*2)))
    for s in [-1.,1.]:
        for j in range(4):
            x=(7.793+3.5*j)*s
            y=-20.39+.231*j*j
            m.box((x,y,6.683),(1.42,1.,3.169),iron,(.0,.0,s*j*.192),.286)
    disk(m,(.0,.0,11.44),20.161,2.21,deep,36)
    m.hoop((.0,.0,10.7),20.61,.751,rim,36,6)
    disk(m,(.0,.0,13.86),18.491,2.631,steel,36)
    disk(m,(.0,.0,14.),17.14,.473,iron,36)
    m.hoop((.0,.0,14.13),17.74,.761,bluegrey,36,6)
    for j in range(3):
        a=(j+.5)*TAU/3
        m.line((.0,.0,14.2),(17.76*sin(a),-17.76*cos(a),14.2),.967,steel,7)
    for j in range(2):
        m.box((19.,-9.+j*18.,12.),(6.34,5.6,6.02),deep,edge=1.26)
        m.line((19.6,-13.+j*18.,16.),(19.6,-6.13+j*18.,16.),2.149,brass,14)
    # Front timer in the cook's line of sight when facing the oven.
    with o.at((.0,-21.69,8.13)):
        for r,yy,c in [(6.181,.0,deep),(5.76,-1.436,rim),(5.139,-1.79,shell)]:
            m.line((.0,yy+1.,.0),(.0,yy-1.07,.0),r,c,26)
        for j in range(17):
            a=-2.19+4.38*j/16.
            d=V((sin(a),.0,cos(a)))
            m.line(V((.0,-2.88,.0))+d*(3.301 if j%4==0 else 3.998),V((.0,-2.88,.0))+d*4.872,.217,
                   warm if j>12 else deep,6)
        o.Brass.hoop((.0,-2.881,.0),5.22,.237,cream,22,5,X,Z)
    with o.at((-21.194,-12.36,10.411)):
        disk(m,(.0,.0,9.168),2.41,10.92,deep,13)
        m.rings([(7.371,5.61,5.61),(9.18,5.363,5.363),(12.37,4.821,4.821),(14.091,2.479,2.479),
                 (14.466,1.64,1.64)],rim,18,paint=lambda p,t,k:shade(rim,.91+.193*sin(4.02*t)+.24*k))
        m.hoop((.0,.0,7.983),5.431,.657,brass,19,6)
        m.orb((.0,.0,14.642),1.627,brass,9,5)
        m.line((-1.67,.0,2.718),(-9.17,.0,9.011),.83,steel,7)
        m.orb((-8.91,.0,9.376),2.12,deep,9,5)
    o.done()
    o=Object("Redhand")
    m=o.Frame
    m.line((.0,.0,-1.2),(.0,.0,4.12),.291,poppy,6)
    m.orb((.0,.0,.0),.812,brass,10,6)
    o.done()
    o=Object("CastTop")
    m=o.Frame
    with o.at((-19.6,.0,.0)):
        disk(m,(.0,.0,.1),18.799,1.236,iron,36)
        m.rings([(.0,19.86,19.86),(1.986,19.616,19.616),(5.,17.284,17.284),
                 (7.411,12.68,12.68),(8.327,5.384,5.384)],warm,36,
                 paint=lambda p,t,k:shade(warm,.84+.176*cos(t*2.15)+.153*k))
        m.hoop((.0,.0,1.081),19.86,.612,rim,36,5)
        m.hoop((.0,.0,6.461),14.631,.459,cream,36,6)
        m.hoop((.0,.0,6.748),14.012,.246,rim,36,5)
        # Inlaid shell icon and two little wheat sprays in the enamel.
        scallop(o,(.0,.0,7.714),1.371,.0,3)
        for s in [-1.,1.]:
            for i in range(4):
                a=.441*i-.317
                m.orb((11.68*s*cos(a),11.68*sin(a),7.667),(.816,2.095,.291),cream,9,4,(.0,.0,s*(.313+a)))
        m.line((.0,.0,-.6),(.0,.0,-1.71),17.63,steel,36)
        with o.at((.0,.0,-1.642),(pi,.0,.0)):
            cluster(o,z=-1.906,tone=2)
        m.line((19.,-5.,.0),(19.,5.,.0),2.27,bluegrey,12)
        # Heatproof turned handle pointing towards the baker.
        m.tube([(.0,14.,3.6),(.0,17.081,3.1),(.0,24.,.0),(.0,36.,-.0)],2.3,steel,10,3)
        m.line((.0,26.61,.0),(.0,46.52,.0),2.721,grip,14)
        m.orb((.0,46.74,.0),2.933,grip,14,6)
        for y in [26.671,28.,43.816,45.146]:
            m.hoop((.0,y,.0),2.725,.467,rim,14,5,X,Z)
    o.done()
    for name,color in [("Rawbutter",1),("Seacake",0)]:
        o=Object(name)
        cluster(o,tone=color)
        o.done()
    o=Object("Cakebell")
    scallop(o,(.0,.0,.0),1.721)
    o.done()

def cabin():
    # Woven board, runner, oilcloth and three recessed coasters. A tray
    # changes hands at the end of the order without losing the cups.
    o=Object("Lunchbox")
    m=o.Frame
    m.box((.0,.0,2.),(73.,36.,3.41),oak,edge=1.34)
    for j in range(5):
        m.box((.0,j*6.46-12.91,3.497),(71.81,6.4,.71),shade('e5ad66',.883+.138*coin()),edge=.29)
    for s in [-1.,1.]:
        m.box((.0,17.144*s,3.197),(73.,2.217,5.85),honey,edge=.782)
        m.box((.0,17.144*s,5.94),(72.6,1.917,.719),teal,edge=.328)
        m.box((36.1*s,.0,3.52),(2.36,36.,5.891),deep,edge=.937)
        m.tube([(36.*s,-7.,3.),(39.*s,-7.,3.),(41.3*s,-5.,3.),
                (41.3*s,5.,3.),(39.*s,7.,3.),(36.*s,7.,3.)],.967,rim,9,2)
        for i in range(4):
            x=-29.671+i*21.266
            m.orb((x,18.1*s,3.183),.84,rim,9,4)
    m.box((.0,.0,4.),(66.7,26.149,.337),shell,edge=.147)
    for j in range(9):
        m.box((j*8.-32.,.0,4.163),(2.613,26.09,.184),cream)
    for j in [-1.,1.]:
        for i in range(2):
            m.box((.0,(9.53+2.1*i)*j,4.344),(66.689,.693,.111),coral)
    for j in range(3):
        x=(j-1)*22.
        m.hoop((x,.0,4.47),9.71,.412,deep,28,5)
        m.hoop((x,.0,4.48),8.83,.21,rim,26,4)
        disk(m,(x,.0,4.46),8.66,.297,cream,28)
        # A little enamel swallow at the bottom of each cup ring.
        for s in [-1.,1.]:
            ids=[m.pt((x+v.x*s,v.y,4.61),teal) for v in map(V,[(.0,3.),(3.46,2.36),(6.621,-1.481),(2.11,.0),(.0,-2.12)])]
            m.close(ids,s>0.)
        for i in range(8):
            a=TAU*i/8.
            m.orb((x+7.107*sin(a),7.107*cos(a),4.398),.44,brass,7,5)
    m.box((.0,-18.236,3.07),(19.,1.071,5.08),teal,edge=1.)
    m.orb((.0,-18.812,3.),(1.754,.43,1.754),rim,10,5)
    o.done()
    o=Object("Scallopplate")
    m=o.Frame
    m.rings([(.0,7.,7.),(.53,8.,8.),(1.64,10.61,10.61),(2.13,10.63,10.63),
             (2.16,9.67,9.67),(1.23,8.37,8.37),(.986,7.731,7.731)],shell,24)
    m.hoop((.0,.0,2.),10.46,.513,deep,28,6)
    m.hoop((.0,.0,1.694),9.31,.361,rim,28,5)
    o.done()
    o=Object("Doily")
    m=o.Frame
    # The checked cloth lies over the communal kneading board.
    m.box((.0,.0,.19),(239.,105.,.637),shell,edge=.214)
    for j in range(25):
        x=(j-12)*9.459
        m.box((x,.0,.571),(4.729,104.98,.071),'fad899')
    for i in range(11):
        y=(i-5.)*9.459
        m.box((.0,y,.616),(238.93,4.729,.081),'fcd89b')
        for j in range(25):
            x=(j-12)*9.459
            m.box((x,y,.676),(4.729,4.729,.061),'f7c978')
    for s in [-1.,1.]:
        for i in range(2):
            y=s*(48.3+i*2.1)
            m.box((.0,y,.722),(239.,.927,.14),teal)
        m.box((119.*s,.0,.29),(2.17,105.,.997),deep,edge=.39)
        m.box((.0,52.49*s,-3.716),(239.,1.82,9.1),warm,edge=.79)
        m.box((.0,53.43*s,-5.),(238.67,.143,1.571),milk)
    o.done()
    o=Object("Ticket")
    m=o.Frame
    m.box((.0,.0,.61),(22.,16.,1.19),honey,edge=.41)
    m.box((.0,.0,1.39),(19.7,14.31,.497),shell,edge=.17)
    for i in range(4):
        m.box((-1.41,-4.36+i*2.763,1.618),(10.-i*.913,.483,.191),bluegrey,edge=.079)
    m.line((-7.4,5.,1.871),(-7.4,-4.8,1.871),.23,poppy,5)
    disk(m,(6.43,-3.79,2.),2.417,.711,coral,13)
    m.hoop((6.43,-3.79,2.17),1.34,.184,poppy,14,5)
    m.box((.0,7.,2.381),(8.,2.11,1.913),deep,edge=.341)
    o.done()
    o=Object("Ferrycrate")
    m=o.Frame
    # The mainland parcels wait under a striped oilcloth on the porch.
    m.box((.0,.0,12.27),(69.,35.,22.33),chestnut,edge=.793)
    for s in [-1.,1.]:
        for j in range(3):
            m.box((.0,17.834*s,5.1+8.16*j),(69.,2.49,7.79),shade(honey,.967+.087*coin()),edge=.61)
            m.box((34.7*s,.0,5.1+8.16*j),(3.2,38.,7.79),shade(wood,.94+.06*coin()),edge=.61)
        for d in [-1.,1.]:
            m.box((31.*s,18.28*d,12.441),(6.01,3.97,25.013),oak,edge=.676)
            for z in [4.71,20.86]: m.orb((31.*s,20.422*d,z),.878,steel,7,5)
        m.box((.0,17.46*s,24.41),(72.,3.46,3.31),deep,edge=.763)
    m.box((.0,-19.944,12.26),(33.19,1.65,15.383),teal,edge=1.46)
    for s in [-1.,1.]:
        m.orb((14.16*s,-20.841,12.7),.852,rim,8,6)
    for j in range(16):
        a=-31.46+j*3.933
        m.box((a,.0,23.53),(3.922,32.37,1.516),shell if j%2 else cream,edge=.387)
    o.done()
if __name__=='__main__':
    begin()
    press()
    iron_cast()
    cabin()
    finish('props/firstferry')
