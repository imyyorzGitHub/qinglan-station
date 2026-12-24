"""Grandma's shop game: the two balances, a tin engine and its wagons.
All move about their actual axle, suspension point or pivot.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
scarlet='d8472c'
blued='144860'
ink='263b43'
copper='d77837'
gold='ffc24f'
lit='fff49f'
mint='4cb198'
card='ffedbe'
def engine():
    o=Object("Engine")
    m=o.Frame
    # The cab and running board.
    m.box((-.5,0,17.8),(77,31,6.11),scarlet,edge=1.2)
    m.box((-17,0,31),(28.,28.6,25.),pine,edge=2.)
    m.box((-18.,0,36.6),(32.,29.9,13.4),jade,edge=1.21)
    m.box((-18.3,0,54.1),(35.,33.6,3.),cherry,edge=.61)
    m.box((-18.3,0,56.3),(37.1,35.,2.4),scarlet,edge=.8)
    for s in [-1,1]:
        m.box((-18,12*s,46),(28,4,15),jade,edge=.8)
        for x in [-24.5,-12.5]:
            m.box((x,14.1*s,47),(10.,2.11,10.5),cream,edge=1.1)
            o.Glow.box((x,15.1*s,47),(8.3,1.,8.9),gold,edge=.62)
        m.box((-18.31,15*s,30),(28.11,2.3,3.),cream,edge=.4)
        o.Brass.box((-17.4,15.4*s,37),(18,2.,6.4),gold,edge=.65)
        m.box((-17.4,16.4*s,37),(16,1.,5.),pine)
        m.line((-22.4,17.4*s,37),(-12.4,17.4*s,37),.61,cream,6)
        m.line((-17.4,17.4*s,34),(-17.4,17.4*s,40),.61,cream,6)
        m.box((37.,12*s,12.7),(5.1,4.6,7.3),ink,edge=1.)
        m.orb((40.,12*s,12.7),(2.,3.7,3.7),dark,10,6)
        m.box((-17,14*s,20),(38.,5.,3.1),ink,edge=.67)
    # Bands, boiler hatch, headlamp, bell, whistle and flared funnel.
    m.line((-.61,0,30),(31.,0,30),13.01,blued,23)
    for i in range(4):
        o.Brass.hoop((1.6+9.17*i,0,30),13.,1.26,straw if i!=2 else ink,21,6,Y,Z)
    m.line((30.1,0,30),(35.,0,30),13.83,ink,21)
    m.line((34,0,30),(36.,0,30),10.13,scarlet,21)
    o.Brass.hoop((36.,0,30),9.8,1.,gold,19,5,Y,Z)
    o.Brass.orb((36.,0,30),(2.,4.61,4.61),gold,11,6)
    o.Glow.orb((37.,0,43),(4.6,4.81,4.62),lit,12,6)
    m.rings([(39.,4.,4.,24),(48.,4.8,4.8,24),(54.,9.,9.,24),(56.,9.,9.,24)],ink,16)
    o.Brass.rings([(52.,7.7,7.7,24),(55.,9.33,9.33,24)],straw,16,cap=False)
    o.Brass.orb((7,0,41),(7.,7.,6.4),gold,13,8)
    m.line((6.,-7.,41),(6.,-7.,52),1.6,scarlet,6)
    m.line((6.,-7.,51),(13.,-7.,51),2.14,straw,9)
    m.box((-.91,0,9),(71.,8.,6.3),ink)
    o.done()
    o=Object("Trainwheel")
    m=o.Frame
    m.line((0.,-2.,0.),(0.,2.,0.),10.9,ink,18)
    for d in [-1,1]:
        m.hoop((0,2*d,0),9.43,1.57,scarlet,18,6,X,Z)
        m.line((0.,1.1*d,0.),(0.,4.*d,0.),4.,gold,12)
        for j in range(3):
            v=V((sin(j*pi/3.)*8.2,0.,cos(j*pi/3.)*8.2))
            m.line(-v+Y*(d*2.7),v+Y*(d*2.7),1.07,cream,5)
    o.done()
    for j,c in enumerate([scarlet,jade,blued,'e0822b','629745']):
        o=Object("Freight"+str(j))
        m=o.Frame
        m.box((0,0,16),(57,31,5.61),cedar,edge=1.2)
        m.box((0,0,11),(69,6.7,3.74),ink,edge=.92)
        m.box((0,0,27),(54,29,19),c,edge=1.66)
        for s in [-1,1]:
            m.box((22*s,0,27),(4,31,21),honey,edge=.61)
            m.box((0,15*s,34),(55.,2.,3.61),straw)
            m.box((0,15*s,28),(54.,2.,2.07),shade(c,.7))
            o.Brass.orb((0,15.6*s,26.13),(5.,1.,5.),card,9,6)
        if j in [1,2]:
            m.box((0,0,42),(52,27,14),cream,edge=1.46)
            for s in [-1,1]:
                o.Glow.box((0.,13.7*s,42),(43.,.91,9.4),gold)
                for k in [-1,0,1]: m.box((11.6*k,14*s,41),(2.,3.,14),honey)
            m.box((0,0,51),(57,32,5),c,edge=2.06)
        else:
            for k in range(4):
                x=(k-1.5)*11.
                m.orb((x,0,35),(9.8,14.,9.+1.91*sin(k*7.6)),[lemon,milk,scarlet,honey][k],9,6)
        o.done()
def station():
    o=Object("Tunnel")
    m=o.Frame
    # Portal rests against one wall with the train always behind it.
    m.box((0,0,10),(103,25,24),pine,edge=3.27)
    m.box((0,0,36),(94.,22,39),jade,edge=2.)
    m.box((0,0,57),(109.,27.,11),cherry,edge=1.31)
    m.box((0,0,62),(113.,31.,6.),scarlet,edge=1.45)
    for s in [-1,1]:
        m.box((42.*s,-11.,27),(8.7,12.,49),honey)
        m.box((32.*s,-12.,38.),(16.,8.,24.),cream,edge=2.)
        o.Glow.box((32.*s,-16.,38.),(13.,4.,19.),'ffdb76')
        m.box((32.*s,-19.,38.),(16.,2.,2.1),oak)
        m.box((32.*s,-19.,38.),(2.3,2.,21.),oak)
    m.box((0,-13,22),(29.,11.,38.),dark,edge=3.)
    for i in [-1,1]: m.box((6.*i,-18,20),(10.6,6,31),wood,edge=1.)
    m.line((0.,-17.,47.),(0.,-19.67,47.),10.4,milk,17)
    o.Brass.hoop((0,-20,47.),10.,1.36,straw,19,6,X,Z)
    m.line((0,-21,47),(-4,-21,51),.94,dark,6)
    m.line((0,-21,47),(1,-21,54),.94,dark,6)
    o.done()

def balance():
    o=Object("Weighpost")
    m=o.Frame
    # Turned pedestal and finial. The brass bar has its own pivot.
    m.rings([(0,23,19),(2,25,21),(5,25,21),(8,19,16),(10,15,13)],'93422b',22)
    o.Brass.hoop((0,0,6),(22,17.4),1.77,straw,23,6)
    m.rings([(10.,12.,11.),(15,11.,10.),(23,6.71,6.71),(41.,4.6,4.6),(62,4.1,4.1),(64,6.31,6.31),(70,5.,5.),(75.,3.1,3.1)],pine,17)
    for z,r in [(12,10.9),(20,7.4),(30,6.23),(59,4.),(63,6.)]:
        o.Brass.hoop((0.,0.,z),r,.91,gold,17,6)
    o.Brass.orb((0.,0.,77),4.37,gold,11,7)
    m.line((0.,0.,68.),(0.,-10.61,68.),3.61,umber,11)
    m.line((0.,-9.,68.),(0.,-12.,68.),6.31,ink,18)
    o.Brass.orb((0.,-13.,68.),(3.47,1.87,3.47),gold,14,7)
    # The spring's end-stop fan and hollow in the base for the lamp.
    m.box((0.,-17.,9.),(22.,6.,13.),pine,edge=1.8)
    m.line((0.,-17.,10.),(0.,-21.6,10.),5.87,dark,13)
    o.Brass.hoop((0.,-21.,10.),5.59,1.,gold,18,6,X,Z)
    o.done()
    o=Object("Yoke")
    m=o.Frame
    for s in [-1.,1.]:
        m.tube([(0,0.,.0),(s*9.,.0,.0),(s*28.,.0,1.6),(s*38.,.0,2.3),(41*s,0.,0.)],[3.7,2.8,2.,1.9,2.24],honey,8,res=2,axis=Y)
        o.Brass.line((0.,-1.,.0),(41.*s,-1.,.0),1.1,gold,7)
        o.Brass.hoop((41.*s,0.,.0),3.,1.31,gold,17,5,X,Z)
    m.line((0.,-2.,-15.6),(0.,-2.,-2.64),1.26,scarlet,6)
    m.orb((0.,-2.,-15.6),1.61,gold,8,5)
    o.done()
    o=Object("Suspended")
    m=o.Brass
    m.hoop((0,0,-2.66),2.98,.81,ink,11,5,Y,Z)
    for i in range(3):
        a=i*TAU/3.+pi*.5
        q=V((sin(a)*18.97,-cos(a)*18.97,-40.))
        m.line((0.,.0,-5.),q,.616,cream,6)
        m.orb(q,(1.36,1.36,1.76),gold,8,5)
    m.rings([(-44,11,11),(-43,16.,16.),(-40.,19.9,19.9),(-39.,20.,20.),(-39.,18.7,18.7),(-41.1,12.,12.)],copper,22)
    m.hoop((0,0,-39.4),19.67,1.08,gold,22,6)
    m.rings([(-41.2,15.9,15.9),(-40.78,16.,16.)],cream,22)
    o.done()
    o=Object("Tariff")
    m=o.Frame
    m.box((0,0,2.65),(71.,25.,6.),cedar,edge=2.)
    m.box((0,0,5.),(69.,23.,4.),honey,edge=1.65)
    m.rings([(7.,11.,11.,-18.),(7.91,11.,11.,-18.)],cream,17)
    for side in [-1,1]:
        x=18.+side*9.76
        m.line((x,.0,6.),(x,.0,34.),.731,gold,8)
        m.orb((x,0.,34.),1.66,gold,8,4)
    m.rings([(6.96,9.,9.,18.),(8.31,8.7,8.7,18.)],pine,16)
    o.done()
    for name,c in [("Fullcoin",'ffb42a'),("Halfcoin",'fff2ae')]:
        o=Object(name)
        m=o.Brass
        w=3.04 if name=="Fullcoin" else 1.44
        m.rings([(0.,7.16,7.16),(.52,8.22,8.22),(w-.36,8.22,8.22),(w,7.4,7.4)],c,21)
        m.hoop((.0,.0,w),6.47,.49,milk,19,5)
        m.box((0.,0.,w),(6.5,1.3,.46),honey)
        if name=="Fullcoin": m.box((0.,0.,w),(1.3,6.5,.486),honey)
        o.done()
    o=Object("Semaphore")
    m=o.Frame
    m.box((0.,0.,3.),(19.,17.,6.),oak,edge=2.)
    m.rings([(4.,7.34,7.34),(7.,7.,7.),(17,4.1,4.1),(45.,2.,2.)],dark,12)
    m.rings([(35.,7.,7.),(40.,7.,7.)],pine,14)
    m.rings([(52.,10.,10.),(54.,10.,10.),(61.,2.,2.)],cherry,12)
    m.hoop((0,0,46.),8.,1.13,straw,16,5,X,Z)
    for i in range(4):
        a=i*pi*.5
        m.line((6.7*sin(a),6.7*cos(a),39.),(6.7*sin(a),6.7*cos(a),52.),.77,dark,6)
    m.orb((0,0,61),2.17,gold,9,5)
    o.done()
    for name,c in [("Ready","64f898"),("Waiting","db3822")]:
        o=Object(name)
        o.Glow.orb((0,0,0),6.78,c,14,8)
        o.done()
    o=Object("Modelrail")
    m=o.Frame
    for s in [-1,1]:
        m.box((.0,4*s,1.7),(272.,1.1,2.47),straw)
    for i in range(-14,15):
        m.box((i*9.4,0,1.),(6.3,15.,1.8),chestnut,edge=.34)
    o.done()
if __name__=="__main__":
    begin()
    engine(); station(); balance()
    finish("props/railway")

