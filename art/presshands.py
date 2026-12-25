"""First-person hands for the little bakery's print table.
Centimetres, the cap of the wood block is at z=10.23 and the brush starts
at the writing surface. Independent knuckles make staggered pickup possible.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

skin='ffca98'
rose='f08057'
blush='f49369'
nail='ffdab5'
cuff='f9ead1'
gold='faa52a'
def flesh(p,t,k):
    return pigment(skin,blush,.079+.16*k+.123*cos(t))
def touch(p,t,k):
    return pigment(skin,rose,.08+.369*step(.41,1.,k)+.08*cos(t))
def pad(m,path,widths,aspect=1.,ends=True):
    line=[V(p) for p in path]
    w=list(widths)
    if ends:
        axis=(line[-1]-line[-2]).normalized()
        place=line[-1]
        r=widths[-1]
        for k in range(1,5):
            a=k*pi/8
            line.append(place+axis*(r*sin(a)))
            w.append(max(.026,r*cos(a)))
    basis=(line[-1]-line[0]).normalized()
    m.tube(line,w,skin,12,res=3,ratio=aspect,axis=X if abs(basis.x)<.91 else Y,paint=touch)
def plume(m,pos,normal,rad,dy=.586):
    # Short oval, set just inside the distal joint, plus a narrow band
    # of reflected light across the nail. Work with the hand turned over.
    axis=V(normal).normalized()
    rot=Z.rotation_difference(axis)
    m.orb(V(pos)+axis*rad,(rad*.534,dy,.121),nail,13,7,rot,
          grad=lambda p,t,k:pigment('f7a579','ffdec1',.52+.396*sin(k)))
def mainarm(m,p,angle=.0):
    pos=V(p)
    c,s=cos(angle),sin(angle)
    forward=V((s,-c,.0))
    side=V((c,s,.0))
    def at(x,y,z):return pos+forward*y+side*x+Z*z
    # The forearm broadens towards the elbow then vanishes beneath
    # a puff sleeve. Its upper end is extended past the first-person frustum.
    path=[at(x,y,z) for x,y,z in [(0,-2.664,.0),(0,-1.2,.0),(0,.0,0.),(.05,2.86,.12),(.23,7.69,-.02),
          (.63,15.82,-.92),(1.04,19.82,-1.351),(1.37,22.36,-1.2),(1.82,25.91,-.13),(2.31,29.71,1.99)]]
    m.tube(path,[1.64,2.24,2.535,2.49,2.78,3.531,3.661,3.389,3.617,4.11],skin,17,res=3,axis=side,
           paint=lambda p,a,k:pigment(skin,'bf6c4b',.214*step(.84,.968,k)+.089*sin(a+.31)))
    # A red cord with a tiny apricot bead, matching her hat ribbon.
    for dy,r,color in [(3.151,2.584,'cc4228'),(3.603,2.637,'dc4937')]:
        m.hoop(at(.095,dy,.031),r,.164,color,24,7,side,Z)
    m.orb(at(-.852,3.4,2.603),(.718,.794,.722),gold,13,7)
    m.orb(at(-1.044,3.36,3.219),(.371,.261,.216),'fff4b3',8,5)
    # The cuff continues the three rows on Xiaoman's summer blouse.
    path=[at(x,y,z) for x,y,z in [(1.42,23.81,-.71),(1.57,24.29,-.521),(1.831,25.61,.12),(2.148,27.28,.924),
          (2.48,29.88,2.37),(3.31,32.4,3.92),(4.12,36.197,5.336),(5.43,40.771,6.47),(7.843,47.,8.4),
          (9.381,56.4,11.92),(10.683,70.19,14.973)]]
    m.tube(path,[3.88,4.583,4.536,4.614,5.77,6.62,7.22,7.391,7.136,7.44,8.13],cuff,23,res=2,axis=side,
         paint=lambda p,t,k:pigment('c79980','fff6d9',.691+.157*sin(t*11+k*2.)-.29*step(.182,.0,k)))
    for j in [0,1]:
        center=path[j+1]
        v=(path[j+3]-path[j]).normalized()
        across=(side-side.dot(v)*v).normalized()
        m.hoop(center,4.537,.154,'ffefd1',23,5,across,v.cross(across))

def palm():
    o=Object('BlockPalm')
    m=o.Frame
    mainarm(m,(1.431,-6.487,13.91),.188)
    m.tube([(1.63,-7.941,14.),(1.42,-6.46,13.93),(1.,-4.264,13.597),(.382,-2.184,13.284),(.074,-.226,13.018),(-.22,1.551,12.518),(-.28,2.294,12.246)],
        [(1.8,1.61),(2.52,2.43),(2.691,2.566),(3.146,2.353),(3.396,2.118),(3.18,1.483),(2.56,.417)],skin,19,res=3,paint=flesh)
    m.orb((-.821,-3.661,13.08),(1.798,2.279,1.914),skin,15,8,(.33,-.381,.217),grad=lambda p,t,k:pigment(skin,rose,.076+.064*sin(t)))
    o.done()

def knuckles():
    fingers=[
      [(-2.36,.52,13.32),(-2.544,2.15,12.79),(-2.931,3.739,11.66),(-3.253,4.175,10.264),(-3.12,4.231,8.951),(-2.84,4.067,8.148)],
      [(-.79,.696,13.317),(-.911,2.651,12.672),(-1.118,4.517,11.786),(-1.167,5.136,10.464),(-1.089,5.162,9.057),(-1.,4.84,8.015)],
      [(.78,.51,13.177),(.826,2.573,12.37),(.937,4.387,11.639),(.97,5.06,10.37),(.912,5.142,9.416),(.85,4.94,8.413)],
      [(2.051,.287,13.167),(2.31,1.826,12.341),(2.588,3.541,11.119),(2.663,4.317,10.194),(2.618,4.437,9.37),(2.486,4.33,8.886)],
      [(-.18,-4.461,13.651),(-1.827,-4.214,13.054),(-2.789,-3.827,12.207),(-3.407,-3.816,11.122),(-3.788,-3.762,10.046),(-4.06,-3.43,9.082)]]
    for i,points in enumerate(fingers):
        o=Object("StampGrip"+str(i))
        w=[.912,.971,.87,.802,1.18][i]
        r=V(points[0])
        with o.at(-r):
            m=o.Frame
            pad(m,points,[w*x for x in [.921,1.06,1.021,.96,.875,.786]],.959)
            normal=V(points[-2]);normal.z=.0
            plume(m,V(points[-1]).lerp(V(points[-2]),.541),normal,w*.753,.516 if i<4 else .686)
        # The pivot remains in a common rig. Export a one-point reference
        # through the placement manifest in the caller.
        o.done()

def penhand():
    # The ferrule slopes from (0,0,0) through (2.11,-2.39,5.35).
    o=Object("ScriptPalm")
    m=o.Frame
    mainarm(m,(10.843,-8.831,6.253),.614)
    m.tube([(11.61,-9.387,6.417),(10.639,-8.617,6.242),(8.243,-6.626,6.384),(6.448,-4.427,6.76),(5.346,-2.793,6.783),(5.219,-2.163,6.342)],
           [(2.62,2.206),(2.798,2.34),(3.462,2.872),(3.741,2.518),(3.109,1.65),(2.861,.449)],skin,16,res=3,axis=V((.881,.413,.314)),paint=flesh)
    pad(m,[(5.24,-4.047,8.3),(4.23,-2.55,8.077),(3.81,-1.24,7.736),(2.364,-1.18,7.),(1.462,-1.319,5.87),(1.31,-1.538,5.011)],[1.096,1.,.923,.889,.819,.72])
    pad(m,[(6.27,-5.117,7.71),(4.637,-5.491,6.987),(3.39,-4.966,6.256),(2.393,-4.193,5.091),(2.24,-3.661,4.132)],[1.353,1.24,1.06,.979,.93])
    plume(m,(1.98,-4.431,4.87),(-.69,-.52,.54),.879,.69)
    pad(m,[(7.486,-2.87,6.127),(6.014,-1.422,5.61),(4.791,-1.031,4.633),(3.646,-1.517,3.886),(2.516,-2.118,3.087)],[1.162,1.07,.966,.876,.84])
    pad(m,[(8.36,-3.356,5.29),(7.818,-2.1,4.264),(6.531,-1.371,3.113),(5.246,-1.784,2.733),(4.701,-2.662,2.722)],[1.11,1.,.911,.817,.766])
    pad(m,[(9.002,-4.58,4.229),(8.78,-3.275,3.111),(7.66,-2.673,2.766),(6.442,-3.279,2.061),(6.157,-3.973,1.966)],[.981,.861,.784,.756,.691])
    o.done()

if __name__=='__main__':
    begin()
    palm()
    knuckles()
    penhand()
    finish("props/presshands")
