"""Grandmother's spare oak offcut. Four spaces between the little columns.
A tiny brass scene remains behind each object after it is taken down."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from fairs import starlet

ink='264b4c'
bay='2d726b'
tile='317f78'
leather='723326'
copper='da833d'
sun='ffd275'
gold='efae42'
ivory='fff1c0'
red='cf4930'
night='1e4555'
pages=['f4d691','ecc983','ebbe78','f3c580']

def peg(m,at,size,c):
    m.orb(at,(size,.48*size,size),c,9,5)
    x,y,z=at
    m.box((x,y-.48*size,z),(size*1.33,.14*size,.21*size),shade(c,.61),rot=(.0,sin(x+z)*.78,.0))

def pane(o,x,k):
    f=o.Frame
    b=o.Brass
    with o.at((x,-14.,.0)):
        f.box((0,14.,22.),(37.95,1.57,42.),ink,edge=.64)
        f.box((0,13.,21.),(35.6,1.16,40.),[bay,'337260','296967',night][k],edge=.55)
        # A pair of brass fillets fitted by hand.
        for side in (-1.,1.):
            b.box((side*16.11,12.02,21.),(.29,.22,36.45),straw)
            b.box((0.,12.02,21.+side*18.157),(32.24,.24,.26),straw)
            for n in (-1.,1.): peg(b,(side*16.11,12.,21.+18.11*n),.566,gold)
        # Same shape as a ship's cabin window.
        f.box((.0,11.98,16.42),(29.43,.62,27.31),shade(ink,1.02))
        f.line((.0,12.21,27.4),(.0,11.78,27.4),10.616,shade(ink,1.05),22)
        for s in [-1,1]:
            starlet(b,(s*12.69,11.556,35.86),1.582,straw)
        # The inlay can be seen while the slot stands empty.
        for d in [-1.,1.]:
            for n in range(3):
                x=d*(3.7+n*3.12)
                f.line((x,11.55,5.48),(x-d*1.93,11.56,6.34+n*.97),.37,shade(tile,1.05),6)
        b.hoop((0.,11.51,21.88),9.361,.213,honey,27,4,X,Z)
        for n in range(8):
            ang=n*TAU/8.
            p=(sin(ang)*8.32,11.59,21.88+cos(ang)*8.32)
            f.orb(p,.328,straw,6,3)
        # Stamp dates use I through IIII as on the harbour clock.
        for i in range(1+k): b.box(((i-.5*k)*1.19,11.53,22.),(.78,.195,4.386),gold)
        f.box((0.,-.17,.473),(26.47,13.872,.722),leather,edge=.331)
        f.box((0.,-.17,.897),(25.43,12.84,.525),['855230',red,'407574','233e53'][k],edge=.171)
        f.box((0.,-9.894,-2.61),(14.5,2.131,4.69),leather,edge=.64)
        b.box((0.,-11.,-2.61),(13.82,.64,3.95),gold,edge=.291)
        for side in [-1,1]: peg(b,(side*5.893,-11.33,-2.57),.347,honey)
        for i in range(1+k):
            u=(i-.5*k)*1.894
            b.line((u,-11.34,-1.362),(u,-11.34,-3.85),.297,ink,6)

def cabinet():
    o=Object("Curios")
    f=o.Frame
    b=o.Brass
    f.box((0.,-10.,-2.5),(163.,25.,5.),chestnut,edge=1.)
    f.box((0.,-11.,-2.26),(163.1,25.31,3.671),wood,edge=.843)
    f.box((0.,-9.821,.0),(166.51,26.,1.31),soft,edge=.611)
    f.box((.0,-10.,42.),(162.,21.,4.3),cedar,edge=.74)
    f.box((.0,-11.,44.368),(164.,21.,2.36),wood,edge=.773)
    b.box((.0,-20.34,42.),(162.,1.43,.88),honey)
    for j in range(4):
        pane(o,(j-1.5)*38.61,j)
    for j in range(5):
        x=(j-2)*38.61
        with o.at((x,-15.85,0.)):
            f.rings([(.0,2.782,2.782),(3.03,2.49,2.49),(5.427,1.064,1.064),(10.,1.264,1.264),
                     (32.773,.99,.99),(35.,2.364,2.364),(38.93,1.878,1.878),(40.56,3.187,3.187)],honey,10)
            for z,r in [(3.4,2.42),(8.5,1.29),(32.,1.29),(35.,2.3),(38.72,2.184)]:
                b.hoop((.0,.0,z),r,.34,gold,12,4)
            f.box((0.,.0,39.24),(6.,6.,2.56),cedar,edge=.52)
    # Ornamental garland stamped from brass.
    for i in range(4):
        x=(i-1.5)*38.61
        peg(b,(x,-21.3,42.),1.376,straw)
        for side in [-1.,1.]:
            for j in range(3):
                b.orb((x+side*(6.+3.44*j),-21.37,42.),(2.1,.222,.617),straw,8,5,rot=(0.,side*.253,.0))
    o.done()

def badge():
    o=Object("Gilt")
    m=o.Frame
    for k in [-1.,1.]:
        m.box((k*1.53,.38,-2.42),(2.7,.54,6.51),red,rot=(0.,-.23*k,.0))
        m.box((k*1.96,.09,-4.62),(2.61,.25,.43),cream,rot=(.0,-.23*k,.0))
    m.line((0.,.0,.0),(0.,-.71,.0),3.329,leather,18)
    b=o.Brass
    b.hoop((.0,-.78,.0),3.17,.516,sun,17,6,X,Z)
    b.line((.0,-.71,.0),(.0,-1.17,.0),2.96,gold,17)
    starlet(b,(.0,-1.526,.0),2.382,ivory)
    o.done()

def sparkle():
    o=Object("Duststar")
    starlet(o.Glow,(.0,.0,.0),1.64,sun)
    o.done()

if __name__=='__main__':
    begin()
    cabinet()
    badge()
    sparkle()
    finish("props/cabinet")
