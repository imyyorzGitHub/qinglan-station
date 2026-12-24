"""Cottonseed, a round, chestnut-flanked tit. Articulated carpal folds."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
pearl='fff6dd'
egg='fff8ec'
night='2c3040'
black='21192a'
cap='35425a'
velvet='566079'
rust='cc6239'
red='e48343'
cinnamon='9e442a'
tip='53678c'
leg='704531'

def body():
    o=Object('Cotton')
    m=o.Frame
    # Centres of the feet are directly under the centre of gravity.
    m.tube([(0,-6.92,.92),(0,-5.81,.86),(0,-4.41,.65),(0,-1.7,.03),(0,.56,.21),(0,3.62,.43),(0,6.36,.74),(0,8.1,1.66),(0,9.18,2.13)],
       [(1.45,2.1),(3.52,4.07),(5.31,5.53),(6.36,6.19),(6.46,5.94),(5.86,4.96),(4.34,3.81),(2.78,2.41),(.92,.6)],red,20,2,
       paint=lambda p,t,k:pigment(pigment(red,rust,step(-4.,5.8,p.y)),pearl,step(3.,5.21,-p.z+p.y*.088)))
    m.orb((0.,-3.71,1.49),(5.66,4.44,4.51),rust,17,10,grad=lambda p,t,k:pigment(red,cinnamon,step(2.92,4.52,p.z)))
    # A small line of overlapping feathers at the edge of the bib.
    for i in range(7):
        x=(i-3)*1.34
        m.orb((x,-7.31+.071*x*x,3.+.059*x*x),(1.26,.92,1.81),egg,9,5,rot=(.35,0.,0))
    o.done()
    o=Object('CottonTail')
    for side in [-1,1]:
        for j in range(3):
            a=.42+j*.68
            c=night if j!=2 else tip
            end=10.91-j*.79
            o.Frame.tube([(a*side,-1.,0.),(a*side,3.79,.097),(a*1.72*side,end-2.,-.31),(a*1.74*side,end-.46,-.52),(a*1.8*side,end,-.62)],
                [.83,1.31,1.13,.82,.19],c,6,1,ratio=.369,paint=lambda q,t,k:pigment(c,pearl if j==2 else velvet,step(.74,.94,k)))
    o.done()
    o=Object('CottonToes')
    for side in [-1,1]:
        m=o.Frame
        m.tube([(side*2.07,.11,1.81),(side*2.11,.46,-.1),(side*2.11,.39,-1.53),(side*2.16,-.37,-3.56)],
              [1.12,.61,.271,.246],leg,7,paint=lambda p,t,k:pigment(red,leg,step(.11,.576,k)))
        m.tube([(side*2.16,-.37,-3.58),(side*2.12,.71,-3.73),(side*2.12,1.5,-3.96)],[.273,.209,.031],leg,5)
        for i in range(-1,2):
            a=side*2.16
            m.tube([(a,-.37,-3.56),(a+.52*i,-1.52,-3.69),(a+1.14*i,-2.53+abs(i)*.58,-3.92),(a+1.18*i,-2.61+abs(i)*.58,-4.16)],
                [.181,.237,.098,.021],leg,6)
    o.done()

def face():
    o=Object('CottonCap')
    m=o.Frame
    # The gaze catches a pair of pinprick highlights on both sides.
    m.orb((0.,.12,.61),(6.38,5.85,5.82),cap,22,13,power=.958,
          grad=lambda p,t,k:pigment(night,velvet,step(.32,6.5,p.z)*.64))
    m.orb((0.,-.93,-1.37),(6.16,5.43,4.67),pearl,22,11,
          grad=lambda p,t,k:pigment(pearl,'f9c794',step(-5.2,1.,p.y)*.44))
    # Crown, nape, cheek patches and the small dark bib of a tit.
    for side in [-1,1]:
        m.orb((side*4.67,-1.46,-.86),(1.89,4.53,3.24),egg,13,8,rot=(.21,0.,-.11*side))
        m.orb((side*3.93,-4.39,1.48),(2.02,1.49,2.02),night,16,8)
        m.tube([(1.59*side,-5.14,.21),(4.91*side,-4.21,.88),(5.9*side,-1.83,1.17),(5.92*side,.3,1.29),(5.6*side,2.26,1.02)],
               [.36,1.1,1.17,.85,.11],cap,7,2,axis=Z,ratio=.73)
        m.orb((side*3.89,-5.41,.953),(1.37,.91,1.46),black,13,8)
        m.orb((side*4.03,-6.,.477),(.86,.31,.73),'6a4029',10,6)
        m.orb((side*3.91,-5.99,1.11),(1.12,.44,1.13),black,13,8)
        m.orb((side*4.04-.39,-6.355,1.59),.416,'ffffff',8,4)
        m.orb((side*4.39,-6.31,.44),.194,egg,7,4)
        m.orb((side*4.98,-4.31,-1.26),(1.26,.44,.651),'ffab70',12,6,rot=(0.,0.,.5*side))
    m.orb((0.,-4.43,-2.7),(1.52,1.92,2.61),night,10,7,rot=(.49,0.,0.))
    m.tube([(0.,-5.22,-.05),(0.,-6.21,-.31),(0.,-7.97,-.65),(0.,-8.9,-1.13)],
           [(1.61,1.16),(1.46,1.04),(.74,.54),(.038,.061)],night,10,2,
           paint=lambda p,t,k:pigment('221e28','89613e',step(-1.36,.28,p.z)))
    m.tube([(0.,-6.,-1.13),(0.,-7.61,-1.34),(0.,-8.93,-1.13)],[1.18,.85,.06],soft,8,axis=X,ratio=.39)
    # White blaze and two little wind-swept tufts.
    m.tube([(0.,-5.77,1.14),(0.,-5.21,3.33),(0.,-2.81,5.66),(0.,-.38,6.34)],[.32,1.03,.83,.14],egg,7,2,ratio=.5)
    for i in range(2):
        m.tube([(-1.57+i*2.66,.12,5.64),(-1.72+i*2.67,2.29,6.1),(-1.3+i*2.,4.3,6.66-i*.266)],
             [1.44,.91,.06],velvet,7,2,ratio=.4)
    o.done()

def wings():
    for s in [-1,1]:
        key='L' if s>0 else 'R'
        o=Object('Cotton'+key)
        m=o.Frame
        m.tube([(-1.68*s,.11,.25),(.1*s,.33,.03),(2.2*s,1.17,.12),(4.76*s,1.43,.16),(6.1*s,1.36,.3),(7.18*s,1.11,.4)],
           [(1.91,.49),(3.14,1.32),(4.04,1.52),(3.94,1.09),(3.48,.72),(1.86,.35)],
           velvet,12,2,axis=Y,paint=lambda p,t,k:pigment(rust,cap,step(.0,.67,k)))
        for j in range(5):
            y=j*1.36-1.48
            m.tube([(3.7*s,y,.3),(5.9*s,y+.61,.66),(7.1*s,y+1.44,.28)],
                   [.71,.87,.12],pearl,7,2,axis=Y,ratio=.51)
        o.done()
        o=Object('Quill'+key)
        m=o.Frame
        for j in range(7):
            y=-2.18+j*1.
            x=10.71-j*.884
            c=[velvet,night,cap,velvet,cap,tip,cap][j]
            m.tube([(-1.47*s,y,.0),(2.28*s,y+.45,.09),(.73*x*s,y+1.32+.31*j,.25),(x*s,y+2.+j*.24,.0)],
                [.613,1.19,1.29,.11],c,7,2,axis=Y,ratio=.24,
                paint=lambda p,t,k:pigment(c,pearl if j==0 else velvet,step(.86,.97,k)))
        o.done()

def crumbs():
    o=Object('Crust')
    for j in range(6):
        o.Frame.orb((rnd(-1.41,1.51),rnd(-1.07,.94),rnd(-.06,.46)),
                  (rnd(.41,.89),rnd(.46,1.01),rnd(.41,.68)),choice([milk,lemon,straw]),7,4)
    o.done()

begin()
body();face();wings();crumbs()
finish('nature/tit')
