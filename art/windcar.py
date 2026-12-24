"""Mail car No. 7: two reversible cabs and an open observation bench.
The wheel flanges sit inside the 112 cm gauge. Forward is local +X.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from shoreline import *

def wheel():
    o=Object("Mailwheel")
    m=o.Frame
    m.line((0,-7.61,0),(0.,6.81,.0),21.3,graphite,26)
    m.line((0,-5.11,0),(0,5.41,.0),23.,tin,26)
    for s in [-1.,1.]:
        m.hoop((0.,s*6.93,0),17.4,3.1,scarlet,22,6,X,Z)
        for j in range(9):
            a=j*TAU/9
            m.line((.0,s*7.,.0),(sin(a)*17.,s*7.,cos(a)*17.),1.71,scarlet,5)
        m.line((0,s*6.,0),(0,s*9.,0),6.61,garnet,12)
        o.Brass.line((.0,s*7.,.0),(.0,s*10.,.0),4.73,gold,12)
    o.done()
    o=Object("Bogie")
    m=o.Frame
    m.line((.0,-83.,.0),(.0,83.,.0),4.91,graphite,9)
    for s in [-1.,1.]:
        m.box((.0,49.*s,16.),(89.,12.1,14.1),graphite,edge=1.)
        m.box((.0,70.*s,11.76),(68.,4.1,7.12),ink,edge=.6)
        m.line((.0,s*69.,.0),(.0,s*74.,.0),7.67,indigo,9)
        for i in [-1.,1.]:
            m.line((28.*i,64.*s,19.),(27.*i,64.*s,3.),5.34,graphite,8)
            for j in range(4):
                o.Brass.hoop((28.*i,64.*s,5.+j*3.66),5.8,1.16,bronze,9,5)
    o.done()

def sill(o):
    m=o.Frame
    # Oak floor references the same height as the platforms.
    m.box((.0,.0,44.46),(476.,183.,11.),ink,edge=3.16)
    for i in range(25):
        m.box(((i-12)*18.78,.0,50.234),(18.56,184.,4.94),choice(wooden),edge=.41)
    for s in [-1.,1.]:
        m.box((.0,s*89.41,44.66),(473.4,6.,9.77),garnet)
        m.box((.0,s*92.38,50.3),(469.,4.61,4.38),gold,edge=.41)
        m.box((.0,36.71*s,31.41),(191.,31.,27.61),graphite,edge=1.13)
        for j in range(10):
            o.Detail.box(((j-4.5)*13.32,52.61*s,31.68),(6.41,2.61,17.84),patina)
        # A small fold-down step and a low guard protect the observation seat.
        if s>0:
            o.Frame.box((.0,-99.,43.68),(168.,18.,7.81),pine,edge=1.98)
            o.Frame.box((.0,87.,70.07),(218.,7.1,39.4),scarlet,edge=2.33)
            o.Frame.box((.0,91.,62.07),(215.,2.1,2.81),gold)
            o.Frame.box((.0,91.,81.07),(215.,2.1,1.88),cream)
            o.Frame.box((.0,88.,92.8),(231.,12.6,7.83),oak,edge=1.14)
            for x in [-75.,.0,75.]:
                m.line((x,87.,92.),(x,87.,110.),2.184,pine)
            m.line((-101.,87.,109.91),(101.,87.,109.91),2.671,soft,9)
        for j in range(5):
            m.line((s*238.,20.61*j-41.22,37.82),(s*248.,21.98*j-43.96,24.81),3.4,graphite)
        m.box((s*240.91,0.,28.2),(15.,151.,9.),indigo,edge=2.3)
        for y in [-64.,64.]:
            m.line((s*228.,y,36.),(s*254.,y,36.),9.1,bronze,10)
            m.line((s*252.,y,36.),(s*258.61,y,36.),13.,graphite,12)
    # Fixed shaft. The seat swivels out to the platform for boarding.
    m.rings([(52.4,35.,35.,0.,-4.),(54.,35.,35.,0.,-4.),(55.,21.,21.,0.,-4.),(59.,18.,18.,0.,-4.),(69.46,13.,13.,0.,-4.)],graphite,26)
    o.Brass.hoop((.0,-4.,55.17),21.41,1.6,gold,24,5)
    # Little sun motif pressed into the guard panel.
    with o.at((.0,92.,72.01),pi):
        circle(o.Brass,0.,-.6,.0,13.1,gold)
        circle(m,.0,-1.4,.0,9.56,forest)
        for j in range(6):
            a=j*TAU/6.
            o.Brass.orb((4.32*sin(a),-2.34,4.32*cos(a)),(1.91,.61,3.51),cream,7,4,rot=(.0,a,.0))
        o.Brass.orb((0.,-2.72,.0),3.36,lemon,8,4)

def turntable():
    o=Object('Kitechair')
    m=o.Frame
    m.rings([(67.,15.,14.),(72.,21.,20.),(73.,25.,22.)],pine,26)
    m.hoop((.0,.0,69.1),16.43,1.7,bronze,24,5)
    m.box((.0,.0,72.),(143.,19.,9.29),pine,edge=1.43)
    with o.at((.0,17.,.0)):
        # Slatted seats, padded backs and the first-class cat's cushion.
        for x in [-65.,65.]:
            m.box((x,-16.41,81.046),(8.,38.,25.),forest,edge=1.2)
            timber(m,(x,-38.,88.),(x,-49.76,136.),9.,7.,forest)
        for j in range(4):
            m.box((.0,-36.16+j*11.81,90.),(175.,11.61,5.),wood,edge=1.3)
            m.box((.0,-39.1-j*3.,99.821+j*10.4),(174.36,6.3,9.81),wood,rot=(.24,.0,.0),edge=.9)
        m.box((.0,-18.21,94.1),(162.,45.3,4.721),patina,edge=2.1)
        for s in [-1.,1.]:
            m.box((s*86.,-19.32,109.04),(9.64,51.72,5.8),honey,edge=1.821)
            m.line((s*86.,2.18,88.),(s*86.,2.18,110.),2.91,stove)
            o.Brass.orb((s*86.,1.54,111.),2.31,gold,8,5)
        # Button tufts on a quilted cushion. Inset piping runs along the front.
        for j in range(10):
            for z in (-6.,-25.):
                o.Brass.orb(((j-4.5)*15.,z,96.24),(1.186,1.186,.53),lemon,7,4)
        m.line((-78.,4.56,94.32),(78.,4.56,94.32),.64,lemon,6)
        for k in (-1.,1.):
            for i in range(4):
                o.Brass.orb((74.*k,-35.7-i*3.,99.821+i*10.4),1.96,gold,7,4)
    o.done()

def cab(o,s):
    m=o.Frame
    with o.at((s*163.714,.0,52.47),-pi*.5 if s<0 else pi*.5):
        # The double-ended car has curved enamel corners, a band of gold
        # and porthole headlamps. There is no glass in the side openings.
        m.box((.0,.0,37.53),(182.,132.,82.36),scarlet,edge=7.67)
        m.box((.0,.0,83.36),(182.41,132.36,19.36),cream,edge=6.26)
        for z,c in [(4.21,garnet),(13.2,honey),(17.13,gold),(59.83,gold),(64.,honey),(70.,cream),(91.2,pine)]:
            m.box((.0,.0,z),(184.61,134.61,4.36 if z not in [13.2,64.] else 2.71),c,edge=1.263)
        for sx in [-1,1]:
            m.box((sx*91.13,.0,37.31),(3.,74.,31.73),garnet,edge=1.264)
            m.box((sx*92.81,.0,37.31),(2.,69.,26.91),forest,edge=.913)
            for j in range(6):
                o.Detail.box((sx*94.,-22.+j*8.9,37.31),(2.,3.,19.76),patina)
            # Lamps, hand rails, reversible controls, mirrors.
            m.line((sx*61.,-63.,44.),(sx*61.,-73.,44.),12.48,garnet,16)
            o.Brass.line((sx*61.,-72.,44.),(sx*61.,-74.3,44.),10.67,gold,15)
            o.Glow.orb((sx*61.,-74.72,44.),(8.6,2.96,8.6),'fff0a7',13,6)
            o.Brass.hoop((sx*61.,-75.,44.),9.1,1.55,soft,18,5,X,Z)
            for k in [-1.,1.]:
                m.box((sx*81.,k*56.,139.1),(11.6,12.,105.),pine,edge=2.14)
                m.box((sx*81.,k*56.,135.),(12.4,12.94,78.81),jade,edge=1.76)
                m.box((sx*81.,k*56.,99.47),(15.8,16.,11.7),soft,edge=1.91)
                m.box((sx*81.,k*56.,176.82),(17.4,17.,14.6),soft)
                for a in [-1.,1.]:
                    timber(o.Furnish,(sx*81.,k*56.,146.),(sx*(81.-34.*(.5+.5*a)),k*(56.-34.*(.5-.5*a)),180.),5.4,6.,umber)
            m.box((sx*81.,.0,131.),(7.,114.,4.23),oak)
            m.box((sx*81.,.0,147.86),(7.,111.,3.21),soft)
            o.Brass.tube([(sx*91.,47.,72.),(sx*96.,52.,72.),(sx*96.,52.,108.),(sx*87.,52.,108.)],2.13,gold,7,2)
            # Recessed door on the inner wall.
            m.box((sx*64.,63.,35.),(17.,12.,62.),pine)
            m.box((sx*64.,65.,35.),(13.,11.,51.),jade)
            o.Brass.orb((sx*64.,71.,51.),2.96,gold,7,4)
        m.box((.0,66.41,47.),(82.73,5.66,31.),oak,edge=1.41)
        m.box((.0,69.,47.),(76.,3.4,24.),forest,edge=.92)
        m.box((.0,-67.4,48.31),(60.,4.3,11.),ink,edge=2.03)
        m.box((.0,-69.8,43.),(58.,3.,2.98),bronze)
        o.Furnish.tube([(-77.,-65.,69.32),(-86.,-56.,69.38),(-86.,51.,69.31)],1.213,lemon)
        for i in range(8):
            o.Brass.orb(((i-3.5)*12.,-67.4,10.3),(1.07,.81,1.13),gold,6,4)
        # Front windscreen surrounded by open-air teak frames.
        m.box((.0,-52.4,137.),(156.,3.9,2.5),stove)
        for x in [-27.,27.]:
            m.box((x,-55.7,134.),(4.6,6.41,93.),stove)
            m.box((x,-59.,145.),(2.3,1.11,71.),gold)
        for x in [-54,0,54]:
            o.Windscreen.box((x,-53.1,134.),(48.77,1.44,81.),'6394a4')
            o.Detail.box((x,-54.,147.),(48.77,3.,2.14),pine)
        m.box((.0,35.,107.),(119.,39.,32.31),jade,edge=4.1)
        o.Furnish.box((.0,33.,124.),(117.,37.,5.21),wood,edge=1.1)
        for x in [-33.,31.]:
            o.Brass.line((x,38.,124.),(x+5.,47.,139.),1.821,gold)
            m.orb((x+5.,47.,139.),4.58,garnet,9,6)
        # Cambered roofs and seams.
        m.box((0.,.0,186.),(186.,143.,16.),stove,edge=3.1)
        for y0 in [-74.,0.,74.]:
            pts=[(k*17.32,y0,210.-k*k*.576) for k in range(-6,7)]
            m.tube(pts,4.13,scarlet if y0 else garnet,7,1,axis=Y)
        rows=[[(j*17.33,k*76.1,211.-j*j*.58) for j in range(-6,7)] for k in (-1,1)]
        m.cloth(rows,scarlet,False,True)
        for k in [-1,1]:
            m.box((k*102.,0.,188.71),(8.,159.,9.01),garnet,edge=1.82)
            m.box((.0,k*74.,185.41),(186.,6.,6.),gold)
        m.box((.0,-73.,189.13),(107.,11.,29.),umber,edge=4.1)
        m.box((.0,-79.,189.13),(99.,3.,24.),jade,edge=1.)
        for k in [-1.,1.]:
            m.line((76.*k,44.,183.),(76.*k,44.,163.),1.66,cream,8)
            o.Brass.hoop((76.*k,44.,159.),6.86,1.36,gold,12,5,X,Z)
        if s>0:
            m.rings([(209.,24.,24.),(221.,23.,23.),(226.,12.,12.),(231.,6.,6.),(274.,4.,4.)],pine,13)
            m.orb((.0,.0,275.),9.6,soft,12,6)
        else:
            m.rings([(206.,19.,19.),(217.,23.,23.),(221.,14.,14.)],jade,12)
            m.box((.0,.0,235.),(7.,7.,32.),oak,edge=1.71)
            m.box((.0,.0,263.),(46.,5.,5.),oak,edge=1.16)
            for sx in [-18.,18.]: m.line((sx,.0,259.),(sx,.0,243.),1.53,pine,7)
    # A pair of small flags just inside the railings.
    with o.at((s*121.,-76.,.0)):
        o.Frame.line((0.,.0,133.),(0.,.0,207.),1.61,pine,7)
        o.Brass.orb((0.,.0,208.),3.46,gold,7,4)
        rr=[[(s*(i*6.83),sin(i*1.12)*3.,203.-18.2*j-1.14*i+j*i*2.21) for i in range(8)] for j in range(2)]
        def accent(p,u,v):
            o.Cloth.paint(1.-u*.66)
            return cream if .366<u<.53 else cherry
        o.Cloth.cloth(rr,accent,False,True)
        o.Cloth.paint()

def rotor():
    o=Object("Windshaft")
    m=o.Frame
    m.line((0.,-16.,.0),(0.,46.,.0),4.07,graphite,9)
    m.line((.0,-2.,.0),(.0,-14.,.0),9.61,scarlet,12)
    o.Brass.orb((.0,-14.,0.),6.88,gold,12,7)
    for j in range(6):
        a=j*TAU/6.
        base=V((sin(a),0.,cos(a)))
        edge=V((cos(a),0.,-sin(a)))
        pts=[base*r+edge*f+Y*y for r,f,y in [(2.,.0,.0),(9.,1.,.0),(19.,4.,-1.),(29.,7.,-.3),(36.,8.,1.),(37.9,8.,3.)]]
        m.tube(pts,[1.34,2.67,4.86,6.3,2.34,.14],cream,8,2,axis=edge,ratio=.36,paint=lambda p,t,k:coral if k>.681 else cream)
    o.done()

def bell():
    o=Object("Coachbell")
    o.Brass.rings([(-21.,22.,22.),(-18.,22.,22.),(-13.,16.,16.),(-5.,12.,12.),(-1.,3.22,3.22)],gold,24)
    o.Brass.hoop((.0,.0,-15.44),19.1,1.04,lemon,24,5)
    o.Frame.orb((.0,.0,.0),4.78,stove,9,5)
    o.Frame.line((.0,.0,-9.),(.0,.0,-22.),2.7,garnet,9)
    o.Frame.orb((.0,.0,-24.),5.74,bronze,12,7)
    o.done()

begin()
o=Object("Kite")
sill(o)
cab(o,-1)
cab(o,1)
o.done()
wheel()
bell()
turntable()
rotor()
finish("town/kite")
