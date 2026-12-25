"""A child's lever press and a cold stubby bottle.

Lengths are centimetres. Facing the counter, Y increases away from the
player, Z is up. The spindle and the two hand centres are animation pivots.
The pressure head telescopes. A rack on the right feeds a crimped crown.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from seltzer import *
from presshands import skin,rose,mainarm,flesh,pad,plume

verdigris='408f87'
rind='f69b20'
pale='ffeebe'
cream2='fff6c2'
tile='3e8f9d'
fleck='d2eee5'
steel2='588291'
aqua='75b2bb'
jade3='0a4d55'

def roundel(m,profile,col,n=32,res=1):
    m.rings([(u,v,v) for u,v in profile],col,n,res)
def mould(o,at):
    m=o.Frame
    p=o.Brass
    with o.at(at):
        # Bump at the foot keeps the sides of two empties from touching.
        rows=[(.0,3.517),(.117,3.839),(.539,4.187),(.866,4.193),
              (1.231,4.131),(1.547,4.118),(2.311,4.143),(3.963,4.17),
              (9.038,4.183),(11.697,4.176),(12.51,4.137),(13.112,4.055),
              (13.822,3.812),(14.734,3.302),(15.832,2.454),
              (16.619,1.943),(17.49,1.736),(19.611,1.586),(20.46,1.552),
              (20.984,1.721),(21.241,1.742),(21.411,1.568),(22.484,1.563),
              (22.526,1.726),(22.881,1.744),(23.113,1.51)]
        roundel(o.Glass,rows,ice,44)
        p.hoop((.0,.0,.37),3.934,.132,'549195',38,6)
        p.hoop((.0,.0,1.06),4.151,.097,'b6e7de',38,6)
        p.hoop((.0,.0,1.246),4.111,.068,aqua,38,6)
        for i in range(50):
            a=i*TAU/50.
            d=V((cos(a),sin(a),0))
            m.line(d*4.043+Z*.267,d*4.184+Z*.66,.073,fleck,4)
        # Two registration stars embossed into each shoulder. Neck ring.
        for i in range(4):
            with o.at((0.,0.,0.),i*pi/2):
                for j in range(10):
                    a=(j-5.)*.156
                    center=V((3.959*sin(a),-3.959*cos(a),13.46+.192*sin(pi*j/10.)))
                    m.orb(center,(.124,.114,.126),fleck,6,3)
        for z,r,w,c in [(20.91,1.713,.106,aqua),(21.247,1.743,.087,ice),
                (22.472,1.648,.118,'74a5ad'),(22.937,1.677,.134,fleck)]:
            p.hoop((.0,.0,z),r,w,c,27,6)
        # A thin, sealed strip of paper. Leave a stripe of lit glass below.
        for z,h,r,c in [(2.918,.151,4.171,plate),(3.23,.186,4.207,rind),
                         (3.823,1.23,4.21,jade3),(4.513,.19,4.233,glint)]:
            roundel(m,[(z-h*.5,r),(z+h*.5,r)],c,42)
        for side in [-1.,1.]:
            for i in range(4):
                a=side*(.831+.231*i)
                m.orb((sin(a)*4.204,-cos(a)*4.204,3.876),.121,glint,6,4)
        for z,r,w,c in [(17.72,1.784,.15,rim),(19.07,1.66,.172,glint)]:
            p.hoop((.0,.0,z),r,w,c,24,6)
        roundel(m,[(17.79,1.807),(19.037,1.652)],red,24)
        for j in range(10):
            a=TAU*j/10.
            m.orb((sin(a)*1.726,-cos(a)*1.726,18.4),.164,plate,6,3)
        for i,(r,y,c) in enumerate([(2.711,-4.279,rind),(2.592,-4.362,plate),(2.436,-4.431,jade3),(2.315,-4.472,plate)]):
            m.line((.0,-3.314,.0+6.229),(.0,y,6.229),r,c,42)
        # The printing table's design is mapped onto the disc in Godot.
        for j in range(11):
            a=TAU*j/11.
            stud(m,(2.479*cos(a),-4.467,6.229+2.479*sin(a)),.073,rim)
        p.hoop((.0,-4.447,6.229),2.717,.094,glint,32,6,X,Z)

def sealbottle():
    o=Object("FizzyBottle")
    mould(o,(0,0,0))
    o.done()
    o=Object("CrownLid")
    p=o.Brass
    def pleats(v,t,k):
        factor=.149*step(.956,.071,k)*(.5+.5*cos(t*21.))
        return v+V((sin(t),-cos(t),.0))*factor
    p.rings([(.0,1.823,1.823),(.131,1.84,1.84),(.33,1.744,1.744),
             (.791,1.812,1.812),(1.,1.763,1.763),(1.086,1.539,1.539)],red,126,warp=pleats,
            paint=lambda v,t,k:pigment(ruby,'f25832',.48+.413*k+.27*cos(t*21.+1.8)*(1.-k)))
    p.hoop((.0,.0,1.077),1.474,.109,glint,35,5)
    p.hoop((.0,.0,.087),1.726,.092,'f5d488',33,5)
    roundel(o.Frame,[(1.022,1.432),(1.119,1.431)],pith,36)
    with o.at((0.,0.,1.123),(-pi*.5,0.,0.),.182):
        wheel(o,(.0,.0,.0),rind,.92,.426)
    o.done()

def table():
    o=Object("PressDais")
    m=o.Frame
    p=o.Brass
    m.box((6.331,.191,.881),(33.607,19.73,1.737),night,edge=.73)
    m.box((6.331,.191,1.427),(33.214,19.34,1.121),lagoon,edge=.537)
    m.box((6.331,.191,1.893),(32.019,18.388,.498),peacock,edge=.222)
    m.box((6.331,-9.553,1.24),(29.617,.353,.603),glint,edge=.176)
    for x in [-8.634,21.072]:
        for d in [-1.,1.]:
            p.orb((x,d*8.18,2.137),(.826,.826,.347),brass,14,6)
            m.line((x-.217,d*8.18-.433,2.449),(x+.213,d*8.18+.426,2.449),.082,donut,5)
    with o.at((0.,-.0,2.116)):
        roundel(p,[(0.,7.298),(.349,7.287),(.863,6.43)],brass,36)
        p.hoop((.0,.0,.889),6.022,.221,glint,36,6)
        roundel(m,[(.839,5.913),(1.106,5.483)],jade3,36)
        for j in range(3):m.hoop((.0,.0,1.087),4.11+.511*j,.116,verdigris,32,5)
        for j in range(12):
            a=TAU*j/12.
            d=V((cos(a),sin(a),.0))
            m.line(d*5.723+Z*.942,d*6.839+Z*.73,.137,rim,6)
    with o.at((14.679,2.157,2.11)):
        roundel(m,[(0,7.863),(1.,7.294),(3.2,6.161),(5.22,5.631),
            (14.17,4.26),(18.34,4.193),(21.44,4.913),(23.82,4.095),(28.19,4.095),(31.36,4.11)],lagoon,32)
        for z,r,w,c in [(.39,7.551,.58,brass),(2.36,6.576,.37,glint),(5.05,5.51,.751,brass),
                         (16.13,4.131,.431,glint),(24.02,4.12,.947,brass),(26.37,3.981,.31,glint),
                         (30.12,4.036,.68,brass)]:
            p.hoop((0.,.0,z),r,w,c,28,7)
        for i in range(13):
            u=V((sin(i*TAU/13.),-cos(i*TAU/13.),0.))
            p.line(u*4.23+Z*14.36,u*5.4+Z*5.19,.19,glint,6)
        roundel(p,[(30.6,4.11),(32.139,3.961),(34.44,2.874),(35.431,1.041)],brass,26)
        p.orb((.0,.0,35.861),1.732,pith,19,8)
    # Brass shelf drops on the right end of the cart. The low rim is
    # rolled over to catch drips, with a worn edge of plain wood beneath.
    m.box((5.,2.478,-2.191),(46.628,31.31,3.951),oak,edge=.919)
    for j in range(7):
        x=-14.36+6.47*j
        slat(m,(x,2.361,-.527),(6.392,29.18,1.033),
             [cedar,'c97945','ca8147','a96742','cd7545','b4613a','cf7942'][j],marks=1,h=.065)
    for s in [-1.,1.]:
        m.box((5.23,s*15.386+2.517,-1.163),(47.61,1.723,3.141),ash,edge=.366)
        p.box((5.23,s*15.743+2.517,.23),(47.61,1.132,.74),brass,edge=.246)
        m.box((s*23.41+5.23,2.529,-1.161),(1.23,32.243,3.14),lagoon,edge=.267)
        p.box((s*23.41+5.23,2.512,.223),(1.321,32.136,.74),glint,edge=.171)
        p.line((-12.,s*10.,-3.692),(-25.,s*10.,-21.112),1.962,brass,10)
        p.line((-16.,s*10.,-3.692),(-24.,s*10.,-8.811),1.216,glint,9)
    # Gear cheek and brass toggle at the lever axle.
    p.line((12.,2.157,21.18),(20.961,2.157,21.18),3.611,brass,24)
    p.hoop((20.179,2.157,21.18),3.399,.379,glint,28,6,Y,Z)
    p.line((20.43,2.157,21.18),(22.,2.157,21.18),1.682,night,16)
    # Galvanised line and flexible jacket from the back of the counter.
    p.tube([(14.7,6.113,24.31),(14.7,10.19,24.38),(10.3,12.01,21.09),
            (8.68,12.041,14.4),(6.29,12.67,7.36),(6.227,16.18,4.561)],1.173,brass,12,4)
    m.line((14.71,.0,23.83),(14.71,-4.97,23.83),3.071,brass,20)
    # A plumed maker's badge in the indentation under the manometer.
    with o.at((14.688,-3.278,13.07),(-.122,.0,.0)):
        for k,(s,c) in enumerate([(2.628,jade3),(2.373,brass),(2.166,pale)]):
            m.line((0.,1.177,0.),(0.,-.181*k,0.),s,c,24)
        wheel(o,(.0,-.526,-.468),rind,.193,.44)
        twig(m,(-.11,-.78,.66),(-1.481,-.626,1.471),.403,'65a245')
        twig(m,(0.,-.71,.341),(.981,-.69,1.837),.424,jade2)
    # Painted dial faces the customer independently of the actuator.
    with o.at((14.68,-4.97,23.833),(.0,.0,.0),.884):
        clock(m,.0,.0,.0,4.482)
        p.hoop((0.,-.46,.0),4.566,.327,glint,32,6,X,Z)
    # Cantilever. Sliding seal datum 26.19 from counter.
    p.tube([(-.0,.0,31.121),(.261,.0,34.57),(2.843,.349,36.2),
              (9.33,1.41,36.471),(12.977,2.08,34.337),(14.34,2.11,32.746)],
           1.32,brass,12,4)
    m.box((7.1,1.028,30.673),(14.526,5.848,3.612),lagoon,(0.,.0,.137),edge=1.731)
    p.line((1.41,-2.871,30.69),(13.78,-1.017,30.69),.413,glint,8)
    roundel(m,[(28.91,3.731),(29.43,3.632),(31.887,3.471),(33.49,2.762),
                (34.06,1.216)],jade3,26)
    for z,r,c in [(29.38,3.723,brass),(32.291,3.253,glint),(33.349,2.93,brass)]:
        p.hoop((.0,.0,z),r,.493,c,22,7)
    o.done()
    o=Object("PumpArm")
    m=o.Frame
    p=o.Brass
    m.line((0.,.0,.0),(1.7,.0,.0),2.38,red,22)
    p.line((1.52,.0,.0),(2.17,.0,.0),1.08,glint,6)
    p.line((.963,.0,.0),(.92,-14.,.0),.836,brass,15)
    p.line((.972,-2.07,.0),(.961,-5.21,.0),1.298,glint,16)
    p.line((.921,-12.63,.0),(.922,-13.8,.0),1.19,glint,16)
    m.orb((.95,-14.,.0),1.536,red,17,9)
    p.line((1.08,-14.,0.),(16.57,-14.,.0),.81,glint,12)
    p.line((2.71,-14.,0.),(3.414,-14.,.0),1.731,brass,24)
    p.line((14.79,-14.,0.),(15.491,-14.,.0),1.74,brass,24)
    with o.at((3.387,-14.,.0),(.0,pi*.5,.0)):
        roundel(m,[(.0,1.422),(.6,1.646),(1.134,1.641),(2.263,1.57),
                    (9.424,1.57),(10.487,1.68),(11.162,1.62),(11.46,1.432)],'b5452a',26)
        for k in [1.32,2.015,9.561,10.23]:
            p.hoop((.0,.0,k),1.583,.112,glint,22,6)
        for j in range(14):
            u=V((sin(TAU*j/14),cos(TAU*j/14),0))
            m.line(u*1.563+Z*2.37,u*1.563+Z*9.31,.082,'d06134',5)
        p.orb((0.,0.,12.489),(1.134,1.114,.814),brass,14,8)
    o.done()
    o=Object("PressStem")
    m=o.Frame
    p=o.Brass
    roundel(p,[(.0,2.591),(.217,2.946),(.918,2.966),(1.956,2.149),(8.24,2.193)],brass,24)
    roundel(m,[(.0,2.371),(.514,2.38)],night,24)
    p.hoop((.0,.0,.971),2.773,.241,glint,24,7)
    for j in range(6):
        p.hoop((.0,.0,2.471+j*.711),2.12,.172,'ffda83',22,7)
    o.done()
    o=Object("PressNeedle")
    m=o.Frame
    m.line((0.,0.,-1.03),(0.,0.,3.),.202,red,7)
    m.orb((0.,0.,0.),(.547,.213,.547),ruby,16,7)
    m.orb((0.,-.106,0.),(.236,.214,.236),glint,11,6)
    o.done()

def right_hand():
    o=Object("PumpPalm")
    m=o.Held
    mainarm(m,(1.987,-8.213,3.721),.236)
    m.tube([(2.263,-9.323,3.571),(1.86,-7.91,3.57),(1.273,-5.72,3.726),
            (.863,-3.298,3.581),(.246,-1.226,3.163),(.136,.06,3.027),(.1,.714,2.773)],
           [(2.113,1.91),(2.513,2.437),(2.726,2.269),(3.237,2.11),(3.516,1.83),
            (3.244,1.34),(2.86,.497)],skin,21,4,axis=V((1.,.193,0.)),paint=flesh)
    m.orb((-.84,-4.467,2.738),(1.76,2.546,1.74),skin,17,9,(.34,-.186,.169),
          grad=lambda p,t,k:pigment(skin,rose,.08+.067*sin(t)))
    o.done()
    for j in range(5):
        o=Object("PumpKnuckle"+str(j))
        x=[-2.413,-.679,.986,2.513,-1.19][j]
        w=[.923,.944,.916,.833,1.181][j]
        if j<4:
            pts=[(x,.021,3.378),(x-.099,1.643,2.971),(x-.186,2.637,1.54),
                (x-.211,2.807,.036),(x-.31,2.379,-1.47),(x-.311,1.641,-2.257)]
            if j==3:
                pts[4]=(x-.166,2.615,-1.058)
                pts[5]=(x-.126,2.347,-1.626)
            if j==1:pts[5]=(x-.466,.861,-2.46)
            normal=(0.,.634,-.752)
        else:
            pts=[(x,-5.036,3.573),(-2.553,-4.441,2.214),(-3.273,-3.824,.596),
                 (-3.371,-3.184,-1.019),(-2.841,-2.131,-2.121),(-1.86,-.919,-2.571)]
            normal=(-.64,-.461,-.641)
        with o.at(-V(pts[0])):
            pad(o.Held,pts,[w*q for q in [.963,.987,1.032,.961,.886,.794]],1.032)
            plume(o.Held,V(pts[-1]).lerp(V(pts[-2]),.332),normal,w*.733,.646 if j==4 else .537)
        o.done()

def left_hand():
    # The origin is 9.1 cm above the punt of the bottle. Fingertips
    # meet the far hemisphere before the thumb folds over the shoulder.
    o=Object("BottlePalm")
    m=o.Held
    mainarm(m,(-11.273,-7.615,-.984),-.769)
    m.tube([(-11.532,-8.097,-1.059),(-10.528,-6.63,-.612),(-8.79,-5.017,-.161),
        (-7.34,-3.023,.214),(-6.424,-.438,.512),(-6.083,.862,.641),(-5.761,1.589,.433)],
        [(2.21,2.171),(2.732,2.497),(3.125,2.4),(3.562,2.21),(3.559,1.91),(3.188,1.49),(2.467,.639)],
        skin,21,3,axis=Z,paint=flesh)
    m.orb((-6.628,-3.521,1.396),(1.927,2.376,2.021),skin,17,9,(.1,-.38,-.41),
            grad=lambda p,t,k:pigment(skin,rose,.096+.077*sin(t)))
    for j,w in enumerate([.97,.951,.839,.766]):
        z=[3.11,1.364,-.228,-1.628][j]
        pts=[(-5.936,.493,z),(-5.042,2.243,z+.067),(-3.966,3.967,z+.066),
             (-2.331,4.941,z-.24),(-.686,5.141,z-.52),(1.293,4.927,z-.73)]
        if j==3:pts=pts[:5]
        pad(m,pts,[w*t for t in [.979,1.,.982,.904,.865,.804][:len(pts)]])
        plume(m,V(pts[-1]).lerp(V(pts[-2]),.336),(.234,.981,-.073),w*.786,.456)
    o.done()
    o=Object("BottleThumb")
    pts=[(-7.286,-4.061,1.784),(-6.434,-4.077,2.417),(-5.116,-4.286,2.89),
         (-3.656,-4.607,3.374),(-2.21,-4.87,3.761),(-.854,-5.006,3.99)]
    with o.at(-V(pts[0])):
        pad(o.Held,pts,[1.52,1.446,1.176,1.149,1.05,.955],.972)
        plume(o.Held,V(pts[-1]).lerp(V(pts[-2]),.312),(-.116,-.826,.536),.866,.626)
    o.done()

if __name__=='__main__':
    begin()
    sealbottle()
    table()
    right_hand()
    left_hand()
    finish('props/pressure')
