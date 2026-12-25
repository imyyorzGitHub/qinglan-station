"""Lemon Island. A copper still, stained shutters and a glass of lemonade.
All models are built in centimetres from the same coastal workshop.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from village import *
from orchard import branch,crown

random.seed(9321)
gold='ffbc37'
cotton='fff8db'
ginger='d99a50'
tawny='d6853f'
sand='ffdfad'
marine='0f5666'
aqua='258990'
shallow='5db8ad'
sun='ffdc32'
lemonade='f5a12b'
citron='f9da1f'
air='b8dcde'
celadon='b4dfc7'
indigo='233d50'
coralred='e44b2e'
lacquer='803d26'
syrup='b86932'
twig_green='4f7925'
terracotta=['da4f2b','eb6032','d44a28','c55030','bd4729','e26d40','df3e2a']
def peel(o,p,scale=1.,angle=.0,detail=False,leaf=True):
    # A slight point at the flower end. The dimple and the veins of the
    # leaves catch the light even at the close hand camera.
    with o.at(p,angle,scale):
        m=o.Furnish if not detail else o.Frame
        m.rings([(-7.4,1.01,.91),(-6.94,1.73,1.43),(-6.04,2.17,2.04),(-4.44,4.21,3.95),
                 (-.92,5.21,5.11),(2.1,4.97,4.81),(5.14,3.13,3.04),(6.12,1.61,1.56),(6.37,.76,.81)],sun,13 if detail else 9,
                paint=lambda p,t,a:pigment('ea8821','fff939',.131+.838*a+.086*cos(t+1.14)))
        m.line((0.,.0,5.28),(.0,.77,8.63),.684,twig_green,6)
        if leaf:
            twig(m,(0.,.0,6.2),(10.13,.36,12.1),3.43,'5e952f')
            twig(m,(.0,.0,6.6),(-4.,1.,9.),2.61,'377234')
        if detail:
            m.orb((2.37,-3.97,1.49),(.684,.27,1.43),'fff7bf',8,5,(.061,.344,.413))
            m.orb((.795,-4.58,2.04),(.341,.28,.351),'ffef96',7,4)
            for j in range(22):
                a=rnd(.0,TAU)
                b=rnd(-1.1,.863)
                o.Detail.orb((5.12*cos(b)*cos(a),4.97*cos(b)*sin(a),6.4*sin(b)),.13,'e89f2a',5,3)
def wheel(o,p,tint='ffde42',size=1.,front=.0):
    # Segments in the cut lemon, facing -Y.
    with o.at(p,(.0,front,.0),size):
        m=o.Frame
        m.line((.0,-1.4,.0),(.0,1.4,.0),6.93,tint,21)
        m.line((.0,-1.56,.0),(.0,1.56,.0),6.24,cotton,21)
        m.line((.0,-1.69,.0),(.0,1.69,.0),5.76,gold,21)
        for j in [-1.,1.]:
            for i in range(9):
                a=TAU*i/9+.096
                m.line((.0,j*1.686,.0),(5.98*cos(a),j*1.686,5.98*sin(a)),.216,cotton,5)
            m.orb((.0,j*1.718,.0),(1.26,.198,1.21),cotton,8,5)
def soda(o,p,size=1.,wide=False):
    with o.at(p,.0,size):
        m=o.Frame
        m.rings([(.0,3.61,3.61),(.861,4.444,4.444),(10.38,5.18,5.18),(12.66,5.32,5.32)],lemonade,18,paint=lambda v,t,k:pigment('ef8322','ffdd39',k))
        m.rings([(12.63,5.35,5.35),(14.79,5.53,5.53)],'e3f2cc',18)
        m.hoop((.0,.0,14.74),5.31,.443,cotton,18,5)
        m.line((1.6,1.43,14.),(5.37,1.47,24.7),.437,coralred,8)
        for j in range(3):
            m.line((2.01+j*.988,1.431,15.358+j*2.805),(2.313+j*.988,1.434,16.214+j*2.805),.457,cotton,6)
        wheel(o,(-3.64,-3.98,14.981),sun,.591,-.16)
        for j in range(5):
            a=TAU*j/5.
            m.orb((2.54*cos(a),2.54*sin(a),14.39),(.81,.991,.74),sand,6,4)
        for i in range(3):
            a=TAU*i/5.-.06
            m.line((4.48*sin(a),-4.48*cos(a),2.06),(5.265*sin(a),-5.265*cos(a),11.36),.168,'fff4bf',4)
        if wide:
            for i in range(3):
                twig(m,(-4.,.0,14.),(-4.+cos(i*1.01)*5.,-1.79+sin(i*1.21)*3.,18.+i*.931),1.46,'5f9b35')
def bottles(o,y,z):
    m=o.Furnish
    for j in range(12):
        x=-86.+j*15.43
        if j in [3,8]:continue
        with o.at((x,y,z),.0,rnd(.817,1.24)):
            c=choice([marine,shallow,aqua,'b85632','6c942d','f6ab2a'])
            m.rings([(.0,5.3,5.3),(15.,6.12,6.12),(21.,2.3,2.3),(28.,2.23,2.23)],c,9)
            m.rings([(3.,5.87,5.87),(13.,6.16,6.16)],cotton,9)
            m.rings([(26.,2.61,2.61),(29.,2.51,2.51)],choice([gold,coralred,cream]),9)
            m.line((0.,-5.6,8.),(0.,-6.67,8.),3.21,lemonade,7)
            m.line((1.37,-5.76,13.46),(1.37,-5.61,17.78),.513,'c2eff1',4)
def stand():
    o=Object("Lemonade")
    m=o.Frame
    # The store is open to the south. The interior is fully modelled so a
    # lifting shutter reveals the still, pickle jars and chair behind it.
    w=427.
    d=252.
    h=252.
    rise=124.
    m.box((.0,.0,-24.),(w+7.,d+6.,84.),mortar,edge=2.)
    m.box((.0,.0,16.),(w+12.,d+19.,9.6),oak,edge=.83)
    for j in range(12):
        m.box((0.,-119.+j*21.56,22.),(w,21.16,3.29),shade(honey,rnd(.791,.98)))
    m.box((.0,118.,131.),(w,16.,h-21.),'f7cca0')
    for s in [-1,1]:
        m.box((208.*s,.0,128.),(12.,d,246.),'f8d795')
        m.box((163.*s,-113.,125.),(93.,23.,248.),'ffdba3')
        m.box((135.*s,-121.,131.),(12.6,14.,240.),wood)
        # Cypress boards, salt-faded on the south facade.
        for j in range(13):
            x=s*(.0 if j<5 else 1.)
            z=27.4+j*17.46
            c=shade(aqua if j<4 else 'ffdd9f',rnd(.857,1.054))
            m.box((164.2*s,-126.86,z),(91.63,3.84,17.21),c,(.083,.0,.0))
            m.box((s*215.,.0,z),(5.41,d-5.,17.24),shade(c,1.02),(.0,-s*.115,.0))
        for side in [-1.,1.]:
            m.box((s*208.,side*123.,129.),(14.5,19.81,244.),teal_color(),edge=1.29)
        for y in [-124.,124.]:
            row=[m.pt((x,y,z),shade('efc582',.79 if y>0 else .98)) for x,z in [(-213.,247.),(213.,247.),(.0,h+rise)]]
            m.close(row,y>0.)
            # Dovetailed timber at the open gable.
            timber(m,(s*212.,y*1.036,249.),(.0,y*1.036,373.),13.,14.,aqua)
    m.box((0.,0.,245.3),(429.,253.,9.),oak)
    m.box((0.,-127.,242.),(427.,17.,17.),marine,edge=1.17)
    for j in [-1.,1.]:
        m.box((218.*j,0.,239.),(13.,d+18.,16.),marine)
    roof(o,w,d,h,rise,palette=terracotta,full=True,over=33.)
    # A slim flue vents the boiler behind the left-hand bench.
    with o.at((-129.,61.,297.)):
        m.line((.0,.0,-63.),(.0,.0,119.),9.72,steel,12)
        for k in [41.,79.,102.,113.]:
            m.hoop((.0,.0,k),9.84,1.334,marine,14,5)
        m.rings([(118.,17.,17.),(131.,3.41,3.41)],dark,14)
        m.orb((.0,.0,132.),4.,gold)
    for j in range(12):
        m.box((-212.+17.9+j*35.,119.,128.),(7.81,9.,222.),oak)
    for j in [66.,128.,187.]:
        m.box((.0,91.,j),(193.,35.,5.),honey,edge=.77)
        m.box((.0,72.,j),(201.,5.,7.),teal_color())
        bottles(o,90.,j+2.6)
        for a in [-97.,97.]:
            m.box((a,93.,132.),(8.,32.,164.),oak)
    # A copper kettle on a stove, with high brass neck and stopcock.
    with o.at((-124.,31.,17.)):
        m.rings([(0.,32.,32.),(67.,31.,31.)],marine,13)
        m.rings([(64.,23.,23.),(77.,38.,38.),(117.,38.,38.),(131.,32.,32.),(139.,14.,14.),(186.,8.,8.)],'d97233',16,
            paint=lambda p,t,k:shade('d97233',.92+.173*cos(t)+.264*cos(t*4.43)))
        for z in [82.,114.,120.]:
            o.Brass.hoop((0.,.0,z),38.21,2.76,gold,18,6)
        m.tube([(0.,.0,174.),(6.,.0,193.),(35.,.0,197.),(56.,-5.,184.),(69.,-16.,106.),(89.,-21.,91.)],4.854,lemonade,9,3)
        m.line((3.,-37.,88.),(3.,-61.,88.),3.29,gold,8)
        m.line((3.,-61.,91.),(3.,-61.,79.),3.543,gold,8)
        m.hoop((3.,-59.,97.),6.41,1.282,coralred,12,6)
    with o.at((129.,41.,.0)):
        m.box((0.,0.,73.),(79.,77.,104.),'db6e37',edge=2.131)
        m.box((.0,.0,128.),(81.,84.,6.),milk,edge=.76)
        for i in range(3):soda(o,(-21.+i*19.,-18.+sin(i*5.)*3.,132.),.97+i*.09)
        m.orb((7.,23.,152.),(15.,15.,22.),lemonade,12,7,tilt=.653)
        m.line((7.,23.,174.),(7.,23.,177.),9.,teal_color())
    for s in [-1.,1.]:
        m.box((s*119.,-128.,148.),(11.,21.,185.),marine,edge=1.)
    # Counter and folding shutter stop just short of the hatch.
    m.box((.0,-116.,47.),(268.,24.,88.),pine,edge=1.)
    for i in range(15):
        m.box((-126.+18.*i,-130.,45.),(17.66,6.,83.),shade(teal_color(),rnd(.82,1.063)),edge=.53)
    m.box((0.,-135.,87.5),(302.,61.,8.45),lacquer,edge=1.26)
    m.box((0.,-135.,93.),(305.,62.71,4.12),soft,edge=.94)
    f=o.Furnish
    f.tube([(-153.,-165.,92.),(153.,-165.,92.)],1.17,gold,6,axis=Z)
    m.box((.0,-127.,221.),(267.,26.,35.),'f8d57e')
    # The family sign, a lemon wheel framed by arching sprays.
    wheel(o,(0.,-148.,307.),sun,4.99,-.116)
    for s in [-1.,1.]:
        f.tube([(s*37.,-137.,300.),(s*83.,-136.,288.),(s*128.,-136.,277.),(s*151.,-138.,287.)],[2.21,1.74,1.31,.29],twig_green,6,2)
        for i in range(6):
            p=V((s*(44.+i*15.),-137.,297.-i*4.37))
            twig(f,p,p+V((s*23.,-3.,16.+sin(i)*7.)),7.71,choice(leaves))
            twig(f,p,p+V((s*24.,-3.,-7.)),6.79,choice(leaves))
        sunflower(o,V((s*99.,-142.,282.)),7.91,'fffae3',-Y,5)
    m.box((0.,-158.,249.),(247.,12.,42.),marine,edge=5.21)
    for j in [-1.,1.]:
        o.Brass.line((-110.,-164.31,249.+j*16.),(110.,-164.31,249.+j*16.),.961,gold,6)
        o.Brass.orb((j*113.,-165.,249.),3.14,gold,10,5)
    # Sun-faded linen canopy with alternating scallops and fine piping.
    for i in range(17):
        x=-153.+i*18.
        c=choice(['f8b333','faae38','f9b033']) if i%2 else cotton
        f.cloth([[(x,-141.,224.),(x+18.,-141.,224.)],[(x,-178.,214.),(x+18.,-178.,214.)],
            [(x,-211.,209.),(x+18.,-211.,209.)],[(x,-212.,198.),(x+18.,-212.,198.)]],c,reverse=True)
        edge=[(x+9.+cos(a)*9.,-212.1,198.-8.71*sin(a)) for a in [pi*k/10 for k in range(11)]]
        ids=[f.pt(v,c) for v in edge]
        f.close(ids);f.close([f.pt(v,c) for v in edge],True)
    m.line((-159.,-211.,209.),(159.,-211.,209.),2.41,gold,10)
    for s in [-1.,1.]:
        m.line((s*154.,-128.,184.),(s*154.,-211.,209.),1.561,marine)
    # Service door, shutters and borage under the eaves.
    with o.at(angle=pi*.5):
        window(o,31.,-218.,121.,w=88.,h=91.,frame=marine,shutters=True,flower=True)
    with o.at(angle=-pi*.5):
        door(o,(29.,-218.,.0),w=99.,h=176.,panel=teal_color())
    with o.at(angle=pi):
        window(o,64.,-128.,117.,122.,98.,aqua,True,True)
        window(o,-117.,-128.,144.,65.,76.,marine,False,False,True)
    for s in [-1.,1.]:
        pot(o,(168.*s,-146.,.0),21.,32.,'b75537',True,['ff7959','ffe065','fff9da'])
        vine(o,(186.*s,-149.,251.),(165.*s,-151.,141.),24)
    lantern(o,(-163.,-139.,171.),.717)
    barrel(o,(225.,-91.,.0),.887)
    crate(o,(223.,-141.,0.),.79,-.26)
    for j in range(8):
        peel(o,(222.+rnd(-12.,12.),-139.+rnd(-11.,10.),24.+rnd(-1.,9.)),rnd(.79,1.32),(rnd(-1.,1.),rnd(-1.,1.),.0))
    o.done()
def teal_color():return '287e74'

def hinge():
    # The catch is at the bottom. Hinge is the local X axis, 2.03 m up.
    o=Object("Sodahatch")
    m=o.Frame
    for i in range(14):
        y=-.36 if i%3==0 else .0
        m.box((i*16.19-105.,y,-53.46),(15.9,6.,106.),shade(aqua,rnd(.84,1.05)),edge=.626)
    for j in range(2):
        m.box((.0,-3.313,-12.-j*82.),(226.1,5.81,10.14),marine,edge=.761)
    for s in [-1.,1.]:
        m.box((s*109.,-3.61,-53.),(9.,4.76,106.),marine,edge=.434)
        m.line((s*91.,.0,.0),(s*112.,.0,.0),4.33,marine,12)
        for j in range(5):
            o.Brass.orb((s*106.01,-6.76,-13.-19.3*j),1.55,gold,8,5)
        o.Brass.hoop((s*56.,-7.5,-51.),23.71,1.02,shallow,23,5,X,Z)
        m.box((s*54.76,-2.,-98.),(7.,12.3,17.),indigo,edge=.587)
        o.Brass.hoop((s*55.,-11.,-101.),4.67,1.047,gold,14,5,X,Z)
        with o.at((s*56.,-11.,-49.),(.0,.763*s,.0)):
            peel(o,(.0,.0,.0),1.69,.0,True)
    wheel(o,(.0,-11.,-51.),lemon,3.37,.131)
    o.done()
    # Crooked rooftop wind vane. It still turns on the very first visit.
    o=Object("Minnow")
    m=o.Frame
    m.line((.0,.0,-32.),(.0,.0,22.),2.46,marine,8)
    m.line((.0,-43.,1.),(.0,48.,1.),1.94,marine)
    m.orb((.0,.0,18.),(6.,23.,10.),'df7042',16,9)
    for j in [-1.,1.]:
        m.orb((.0,21.,17.+j*5.),(2.81,9.,4.91),coralred,11,6,(.55*j,.0,.0))
        m.orb((j*4.49,-13.16,19.),1.84,cotton,9,5)
        m.orb((j*5.49,-13.16,19.),1.16,indigo,9,5)
        m.orb((.0,-33.,1.+j*4.7),(2.71,13.,2.47),gold,8,5,(j*.459,.0,.0))
        m.box((.0,33.,1.+j*3.91),(2.41,24.,8.63),aqua,(j*.17,.0,.0))
    m.orb((.0,.0,-9.),4.32,gold)
    o.done()
def landing():
    o=Object("Saltquay")
    m=o.Frame
    with o.at((.0,.0,-4.5)):
        plank_walk(o,204.,794.,23.34,9.)
    for s in [-1.,1.]:
        m.box((95.*s,.0,-14.),(11.,795.,15.),cedar)
        for j in range(7):
            # Saltquay faces south. The gap in the rail faces the mooring.
            y=381.-127.*j
            if s==1. and j in (4,5):continue
            rise=-1. if j==0 else (38. if j==6 else 69.4)
            m.line((s*94.,y,-264.),(s*94.,y,rise),10.22,wood,10)
            m.line((s*94.,y,rise-7.7),(s*94.,y,rise+4.),11.76,shallow,12)
            if j>0:
                m.line((s*94.,y,rise-8.),(s*94.,y,rise-4.),12.,cotton,12)
                for k in range(3):
                    o.Furnish.hoop((s*94.,y,rise-22.2+k*3.74),11.,1.98,soft,13,4)
            if j>0 and j<6 and (s<0 or j<3):
                end=rise-18. if j<5 else 20.
                rope(o,(s*94.,y,rise-17.),(s*94.,y-127.,end),19.4,2.53,cream,7 if s<0. and j==4 else 0)
    for i in range(34):
        y=-385.+23.353*i
        for s in [-1.,1.]:
            o.Brass.orb((s*77.,y,.043),(1.127,1.127,.39),steel,7,4)
            for k in range(2):
                x=rnd(14.,53.)
                a=rnd(-7.,1.)
                o.Detail.line((s*x,y+a,.01),(s*(x+rnd(6.,23.)),y+a+.37,.02),.24,choice([honey,lacquer,ginger]),4)
    # The landing beacon is visible while approaching from either side.
    m.line((-91.,-379.,39.),(-91.,-379.,256.),6.21,oak,12)
    m.line((-91.,-379.,107.),(-91.,-379.,119.),6.91,cotton,12)
    m.line((-91.,-379.,122.),(-91.,-379.,154.),6.91,marine,12)
    m.line((-91.,-379.,155.),(-91.,-379.,177.),6.91,coralred,12)
    m.line((-118.,-379.,244.),(-26.,-379.,244.),3.,aqua)
    m.line((-88.,-379.,201.),(-46.,-379.,244.),1.66,milk)
    m.orb((-91.,-379.,259.),8.11,lemon)
    with o.at((-34.,-379.,240.)):
        m.hoop((0.,0.,-11.),10.,1.53,steel,14,5,X,Z)
        m.rings([(-31.,22.,22.),(-20.,12.,12.),(-16.,4.,4.)],coralred,11)
        m.rings([(-71.,18.,18.),(-67.,18.,18.),(-65.,15.,15.)],marine,10)
        o.Glow.rings([(-66.,13.,13.),(-31.,14.,14.)],'ffd14c',10)
        for j in range(5):
            a=j*TAU/5
            m.line((cos(a)*14.,sin(a)*14.,-32.),(cos(a)*14.,sin(a)*14.,-65.),1.28,marine,6)
    crate(o,(-67.,-292.,0.),.864,-.07,honey)
    barrel(o,(-66.,-212.,.0),.811)
    m.hoop((-71.,-168.,12.),16.7,4.,cream,20,5,X,Z)
    o.done()
def lemon_tree():
    o=Object("Lisbon")
    main=[V(a) for a in [(0.,.0,-22.),(.0,.0,41.),(-11.,3.,79.),(-6.,4.,118.),(21.,16.,162.),(21.,18.,223.),(36.,16.,267.)]]
    branch(o,main,[24.,16.1,15.,13.,9.,6.,1.66],'684029')
    for j in range(6):
        a=j*TAU/6+coin()*.36
        v=V((sin(a),cos(a),.0))
        branch(o,[V((4.,1.,26.)),v*19.+Z*4.,v*51.-Z*7.],[10.,9.,2.],oak,True)
    for j in range(8):
        a=j*2.4+.31
        v=V((cos(a),sin(a),.0))
        r=rnd(63.,113.) if j<6 else rnd(23.,68.)
        b=106.+j*16.716+rnd(-16.,11.)+max(0.,66.-j*10.)
        at=v*r+Z*(b+rnd(41.,68.))
        branch(o,[V((1.,.0,b-17.)),v*41.+Z*b,at*.567+v*21.+Z*(b*.406),at],[8.8-j*.43,6.33,4.,1.82],oak)
        drift=V((v.y,-v.x,.0))
        for side in [-1.,1.]:
            point=at+drift*side*rnd(24.,53.)+Z*rnd(-17.,47.)
            branch(o,[at-Z*17.,point],[2.41,.73],oak,True)
            radius=rnd(38.,58.)
            crown(o,point,(radius*1.198,radius,radius*.893),'oak' if j%3 else 'summer',True,.946)
            for n in range(3):
                leaf=point+v*rnd(17.,44.)-Z*rnd(14.,39.)+drift*rnd(-29.,29.)
                color=choice(['789c33','468649','729633','507a34'])
                for k in [-1,1]:
                    twig(o.Leaves,leaf,leaf+drift*k*13.+v*11.+Z*(7.+k*3.),6.83,color)
                if coin()<.633:
                    peel(o,leaf-Z*7.,rnd(.821,1.49),(rnd(-.407,.457),rnd(-.417,.638),.0))
                else:
                    sunflower(o,leaf,4.61,cotton,v,5)
    crown(o,V((16.,6.,281.)),(97.,93.,62.),'summer',False)
    o.done()
def salt_beds():
    o=Object("Brine")
    m=o.Frame
    # Sun on two very shallow evaporation pools. Crystals come from the
    # older pool. The broom and rake are stored away from the fresh water.
    for s in [-1.,1.]:
        with o.at((100.*s,.0,.0)):
            m.box((0.,.0,8.),(192.,167.,22.),oak,edge=1.21)
            m.box((0.,.0,19.671),(181.,154.,8.),'a7cfb6' if s<0 else 'eadbc1',edge=.621)
            for k in [-1.,1.]:
                m.box((k*94.,.0,13.47),(9.,171.,28.),wood,edge=.638)
                m.box((.0,k*81.,16.25),(192.,8.,23.),honey,edge=.734)
                for j in [-1.,1.]:
                    m.box((k*93.,j*81.,9.67),(12.67,12.,41.),oak,edge=1.1)
            for j in range(36):
                x,y=rnd(-73.,73.),rnd(-73.,73.)
                c=choice(['ffeacc',cotton,'c4e7d2','fffdf7'])
                if s>0 and j%4==0:
                    m.orb((x,y,22.),(rnd(9.,19.),rnd(11.,24.),rnd(5.,11.)),c,7,4)
                else:m.orb((x,y,23.731),(rnd(5.,14.),rnd(.656,2.36),.26),c,6,3)
            if s>0.:
                for dx,dy,r in [(27.,19.,31.),(46.,-12.,28.),(-31.,-34.,21.)]:
                    m.rings([(22.,r*1.24,r*1.18,dx,dy),(33.,r,r,dx,dy),(30.+r,5.,6.,dx,dy)],cotton,10,
                        paint=lambda p,t,k:pigment('c3dad3','fff9dc',k*.87+.189*cos(t)))
                    for j in range(11):
                        a=j*TAU/11.
                        m.orb((dx+cos(a)*r,dy+sin(a)*r,27.),(5.,7.,6.),milk,6,3)
    # An old wind pump with a square trough, ratchet, wooden rake and
    # a two-colour wheel turning on an axle above the brine.
    m.line((-166.,68.,-22.),(-166.,68.,286.),7.21,oak,9)
    m.line((-131.,62.,21.),(-166.,68.,130.),4.68,wood,8)
    m.line((-166.,69.,169.),(-166.,69.,233.),7.86,aqua,9)
    m.line((-166.,69.,162.),(-166.,69.,176.),7.94,cotton,9)
    m.line((-166.,78.,242.),(-166.,31.,242.),7.33,marine,12)
    m.orb((-166.,68.,287.),8.17,lemonade)
    m.line((.0,-104.,11.),(81.,64.,43.),2.66,soft,7)
    timber(m,(-19.,-95.,7.),(21.,-113.,7.),6.,12.,oak)
    for j in range(7):
        x=-18.+j*6.
        m.line((x,-104.-x*.462,6.),(x,-110.-x*.462,-1.),.937,wood,5)
    barrel(o,(191.,-113.,.0),.646,ginger,True)
    o.done()
    o=Object("Sunpump")
    m=o.Frame
    for i in range(12):
        with o.at((.0,.0,.0),(.0,TAU*i/12.,.0)):
            m.line((.0,.0,.0),(.0,.0,61.),1.76,oak,6)
            m.tube([(1.,.0,24.),(3.,.0,44.),(4.,.0,65.)],[(4.,1.4),(9.99,1.61),(12.4,1.91)],shallow if i%3 else cotton,6,axis=V((1.,-.439,.0)))
            m.line((-9.,4.,63.),(16.,-6.,63.),1.2,gold,5)
    m.hoop((.0,2.,.0),51.,2.,marine,25,6,X,Z)
    m.line((.0,6.,.0),(.0,-7.,.0),11.,coralred,14)
    m.orb((.0,-8.,.0),7.,gold)
    o.done()

def seltzer():
    # Countertop siphon. The two necks fold in under the shutter at night.
    o=Object("Tonic")
    m=o.Frame
    m.box((.0,1.6,3.39),(98.,29.,6.71),indigo,edge=1.32)
    m.box((.0,1.6,6.4),(97.,28.,1.28),gold,edge=.4)
    m.box((.0,1.6,17.73),(92.,27.,22.64),aqua,edge=5.91)
    m.box((.0,1.6,28.4),(94.,27.4,2.),marine,edge=.77)
    # Two metal-bound, glazed bottles with lemon-yellow syrup.
    for s in [-1.,1.]:
        with o.at((s*31.4,.0,28.96)):
            o.Brass.line((.0,-1.,.0),(.0,-1.,6.77),8.42,gold,14)
            o.Brass.line((.0,-1.,4.),(.0,-1.,8.),5.17,honey,14)
            m.rings([(6.,5.,5.),(9.,6.,6.),(12.,11.,11.),(14.,12.71,12.71),(33.,12.67,12.67),(35.,12.,12.),(36.,9.,9.)],
                    gold,21,paint=lambda p,t,k:pigment('f17018','ffe983',.13+k*.63+.21*sin(t*1.7)))
            o.Brass.hoop((.0,.0,35.2),11.47,1.733,milk,21,5)
            o.Brass.hoop((.0,.0,13.43),11.83,1.61,milk,21,5)
            m.line((.0,.0,35.4),(.0,.0,37.),11.47,aqua,19)
            m.orb((.0,.0,37.),(9.,9.,1.34),marine,16,4)
            for i in range(8):
                a=rnd(-2.76,-.231)
                m.orb((cos(a)*12.59,sin(a)*12.59,rnd(15.,32.)),rnd(.447,1.19),sand,7,4)
            m.line((-8.76,-9.51,17.),(-8.79,-9.46,28.),.466,cotton,7)
            wheel(o,(2.,-12.73,23.15),sun,.937)
            o.Brass.line((.0,.0,2.4),(.0,-12.,2.4),3.03,ginger,10)
            m.line((.0,-11.,2.4),(.0,-13.,2.4),3.45,marine,10)
            m.line((-.92,-10.,3.),(-3.,-9.,13.),1.26,gold,8)
            m.orb((-3.,-9.,13.),3.36,coralred,10,6)
    # A gauge and the maker's sunburst emblem between the two taps.
    for d,r,c in [(11.3,9.,marine),(13.3,8.473,soft),(14.47,7.41,cotton)]:
        m.line((.0,-d,18.1),(.0,-d-2.,18.1),r,c,24)
    for j in range(13):
        q=j*pi/12
        u=V((cos(q),.0,sin(q)))
        m.line(V((.0,-16.64,18.1))+u*5.,V((.0,-16.64,18.1))+u*6.7,.39,marine if j>1 else coralred,6)
    m.line((.0,-16.98,18.1),(3.644,-16.98,22.29),.571,coralred,7)
    m.orb((.0,-17.,18.1),1.46,marine,8,5)
    for s in [-1.,1.]:
        for i in range(7):
            x=s*(14.+i*4.33)
            m.box((x,-11.37,15.973),(1.177,2.843,10.98),marine,edge=.426)
    o.done()
    o=Object("Nozzle")
    m=o.Frame
    # The spouts pivot out towards the waiting glasses.
    m.tube([(.0,.0,.0),(.0,-2.,1.),(.0,-6.,1.),(.0,-10.69,.87),(.0,-12.6,-1.13),(.0,-12.7,-4.683)],
            1.436,gold,10,2)
    m.line((.0,-12.7,-3.),(.0,-12.7,-5.43),1.658,marine,10)
    m.hoop((.0,-12.7,-5.12),1.57,.236,gold,11,4)
    m.orb((.0,.0,.0),2.37,honey,10,6)
    o.done()
    o=Object("Tumbler")
    m=o.Frame
    m.line((.0,.0,.0),(.0,.0,1.14),4.36,shallow,18)
    m.hoop((.0,.0,1.2),4.327,.423,cotton,18,5)
    m.hoop((.0,.0,14.74),5.312,.447,cotton,18,5)
    m.hoop((.0,.0,13.66),5.214,.231,celadon,18,4)
    for i in range(5):
        a=TAU*i/5.-.061
        m.line((4.39*sin(a),-4.39*cos(a),1.03),(5.369*sin(a),-5.369*cos(a),14.56),.161,'fff6de',4)
    o.done()
    o=Object("TonicFill")
    m=o.Frame
    m.rings([(.0,4.212,4.212),(3.01,4.451,4.451),(10.38,5.179,5.179),(12.9,5.307,5.307)],
            sun,21,paint=lambda p,t,k:pigment('ef7620','ffde43',k+.136*sin(t)))
    m.line((0.,.0,12.46),(.0,.0,13.),5.16,cotton,21)
    for i in range(21):
        a=rnd(.0,TAU)
        r=rnd(1.,4.33)
        m.orb((cos(a)*r,sin(a)*r,12.96),rnd(.381,.91),milk,6,4)
    o.done()
    o=Object("Bendy")
    m=o.Frame
    m.line((1.6,1.43,1.4),(1.6,1.43,14.32),.437,coralred,8)
    m.line((1.6,1.43,14.),(5.37,1.47,24.7),.437,coralred,8)
    for j in range(3):
        m.line((2.01+j*.988,1.431,15.358+j*2.805),(2.313+j*.988,1.434,16.214+j*2.805),.457,cotton,6)
        m.line((1.6,1.43,4.361+j*3.147),(1.6,1.43,5.467+j*3.147),.457,cotton,6)
        twig(m,(-4.,.0,14.),(-4.+cos(j*1.01)*5.,-1.79+sin(j*1.21)*3.,18.+j*.931),1.19,'5f9b35')
    o.done()
    o=Object("Rind")
    wheel(o,(.0,.0,.0),sun,.594,-.16)
    o.done()
    o=Object("Jet")
    o.Frame.line((.0,.0,.0),(.0,.0,-10.),.666,sun,10)
    o.Frame.line((-.431,-.431,.0),(-.431,-.431,-10.),.183,cotton,5)
    o.done()
    o=Object("Fizz")
    o.Frame.orb((.0,.0,.0),.513,cotton,7,5)
    o.done()

def picking():
    # A bent spur of last year's wood carries one ripe fruit. It has its
    # own origin at the plucking point so a tug can lift the outer leaves.
    o=Object("BlossomSpray")
    knots=[V(p) for p in [(0,-105,-15),(3,-68,8),(-4,-37,21),(1,-12,21),(0,0,9)]]
    branch(o,knots,[6.4,4.61,3.23,1.58,.54],oak,True)
    for i in range(8):
        side=-1 if i%2 else 1
        p=knots[1+i//3]
        tip=p+V((side*(21.-i*1.17),14.,rnd(-.36,12.)))
        m=o.Furnish
        m.line(p,tip,rnd(.68,1.24),twig_green,6)
        for j in range(4):
            end=tip+V((side*(13.-j*4.2),-6.+6.67*j,rnd(-3.,9.6)))
            c=choice(['307331','518d30','619d28','72a13c'])
            twig(o.Leaves,tip,end,3.33,c)
            stem=end*.931+tip*.069+Z*.186
            o.Detail.line(tip,stem,.211,'aac85d',5)
        if i in [0,3,6]:sunflower(o,tip,4.1,cotton,V((.1,1.,.31)),5)
        elif i in [2,4]:
            peel(o,tip-Z*6.1,.831,(.36,.1*side,.0))
    o.done()
    o=Object("LittleCreel")
    m=o.Frame
    m.rings([(.0,9.4,8.7),(3.1,11.,10.13),(10.68,12.36,11.54)],tawny,16)
    for i in range(5):
        m.hoop((.0,.0,1.44+i*2.37),9.866+i*.526,.944,ginger if i%2 else gold,17,5)
    for i in range(13):
        a=TAU*i/13.
        m.line((9.311*cos(a),9.061*sin(a),.26),(12.74*cos(a),12.39*sin(a),11.3),.52,syrup,5)
    for s in [-1.,1.]:
        peel(o,(4.97*s,3.43,11.3+s*.546),.843,(.692*s,.0,.0),True)
        peel(o,(6.26*s,-4.,10.61),.939,(-.57,.26*s,1.2),True)
    arch(m,.0,.0,10.7,12.74,.937,oak,14,13.12)
    m.line((-4.61,.0,23.19),(4.61,.0,23.19),1.17,honey,10)
    m.hoop((.0,.0,10.42),12.76,.683,marine,17,5)
    o.done()
    # Blue pottery, a wooden scoop and its cap are built separately.
    # The white grains leave the scoop entirely at the lip of the jar.
    o=Object("PotMouth")
    m=o.Frame
    m.rings([(.0,8.4,8.4),(3.26,9.11,9.11),(18.,9.22,9.22),(21.44,7.12,7.12),(21.44,6.41,6.41),
             (19.11,6.91,6.91),(16.2,6.71,6.71)],cotton,16)
    m.hoop((0.,.0,16.6),9.113,.723,marine,16,5)
    m.hoop((0.,.0,3.39),9.071,.749,shallow,16,5)
    m.hoop((0.,.0,21.1),7.13,.611,teal_color(),16,4)
    for j in range(3):
        m.line((.0,-9.01,7.877+2.64*j),(0.,-9.222,7.877+2.64*j),2.68,marine,7)
    m.line((.0,.0,15.6),(.0,.0,17.7),7.7,'cadbd2',14)
    for i in range(27):
        a=TAU*i/27.
        m.orb((5.6*cos(a),4.81*sin(a),rnd(16.,18.19)),rnd(.91,1.76),cotton,6,4)
    o.done()
    o=Object("PotTop")
    m=o.Frame
    m.line((.0,.0,.0),(0.,0.,3.),8.83,teal_color(),14)
    m.hoop((.0,.0,2.),4.68,.914,gold,14,6,X,Z)
    m.hoop((.0,.0,.42),8.877,.47,marine,14,5)
    o.done()
    o=Object("Saltspoon")
    m=o.Frame
    m.line((.0,6.97,.0),(.0,-15.,-3.86),1.43,wood,9)
    m.line((.0,7.03,.0),(.0,4.1,-.55),1.46,teal_color(),9)
    for i in range(4):
        m.line((.0,-4.87-i*1.043,-2.11-i*.192),(.0,-5.341-i*1.043,-2.21-i*.192),1.53,coralred if i%2 else cotton,10)
    m.rings([(-5.,3.43,5.43,.0,-17.11),(-2.31,5.16,7.42,.0,-17.11),(-1.76,4.69,7.,.0,-17.11),
             (-4.27,3.54,5.49,.0,-17.11)],honey,14)
    o.done()
    o=Object("Crystal")
    m=o.Frame
    for i in range(51):
        a=TAU*i/51.
        edge=i*.019
        m.orb((edge*4.67*cos(a),6.67*edge*sin(a),1.73-3.77*edge),rnd(.87,1.39),choice([cotton,milk,'d0efe7']),6,4)
    o.done()

def keep():
    o=Object("Pomona")
    peel(o,(.0,.0,.0),1.28,.0,True)
    o.done()
    o=Object("Citronade")
    soda(o,(.0,.0,.0),1.,True)
    o.done()
    # Transport jars sit inside a wooden collar slung from a handle.
    o=Object("Flake")
    m=o.Frame
    m.rings([(.0,8.4,8.4),(3.26,9.11,9.11),(18.,9.22,9.22),(21.44,7.12,7.12)],cotton,12)
    m.hoop((0.,.0,16.6),9.113,.723,marine,13,5)
    m.hoop((0.,.0,3.39),9.071,.749,shallow,13,5)
    m.line((.0,.0,21.),(0.,0.,24.),8.83,teal_color(),12)
    for j in range(3):
        m.line((.0,-9.01,7.877+2.64*j),(0.,-9.222,7.877+2.64*j),2.68,marine,7)
    m.hoop((.0,.0,23.),4.68,.914,gold,14,6,X,Z)
    o.done()
    o=Object("Lemonbasket")
    m=o.Frame
    m.rings([(-.3,14.,14.),(8.,19.,17.),(17.,20.79,19.)],tawny,15)
    for j in range(6):
        m.hoop((.0,.0,3.+j*2.94),16.+j*1.02,1.08,ginger if j!=5 else soft,14,5)
    for j in range(12):
        a=TAU*j/12
        m.line((15.*cos(a),15.*sin(a),.0),(21.*cos(a),21.*sin(a),17.),.841,syrup,4)
    for j in range(6):
        a=j*TAU/6.
        peel(o,(12.*cos(a),12.*sin(a),19.+2.*sin(a)),1.07,(.43*sin(a),.53*cos(a),a))
    peel(o,(0.,.0,24.71),1.23,(.31,-.591,.0),True)
    arch(m,.0,.0,16.,20.33,1.89,oak,16,29.)
    o.done()

if __name__=='__main__':
    begin()
    stand()
    hinge()
    landing()
    lemon_tree()
    salt_beds()
    keep()
    picking()
    seltzer()
    finish("town/lemon")
