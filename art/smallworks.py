"""Reduced assemblies for the rotating and waterside landmarks.
The four-moving-part race must have matching pivots at both resolutions.
Dimensions are the same centimetres as landmarks.py and canal.py.
"""
from props import *
import canal

def wheel():
    m=Object('Wheel').Frame
    for s in (-1,1):
        for j in range(20):
            a=TAU*j/20
            m.box((s*48,165*sin(a),165*cos(a)),(12,54.,40.),shade(wood,1.07 if j%2 else .87),rot=(-a,0,0))
        for j in range(8):
            a=TAU*j/8
            m.box((s*39,88*sin(a),88*cos(a)),(13,16,176),cedar,rot=(-a,0,0))
    m.line((-72,0,0),(72,0,0),31,oak,10)
    m.line((72,0,0),(75,0,0),19,steel,9)
    for j in range(20):
        a=j*TAU/20
        wet=shade(honey,.876+.16*sin(a*6+1.15))
        m.box((0,175*sin(a),175*cos(a)),(124.,8.1,50.2),wet,rot=(-a+.18,0,0),
              paint=lambda p,n:pigment(wet,'34585a',.857*step(-12,18,p.z)))
    m.object()

def sluice():
    m=Object('Sluice').Frame
    for x,y in [(0,0),(148,0),(148,-148)]:
        m.box((x,y,-48),(147.,147.,99.),oak)
        m.box((x,y,-7),(148.,148.,17.),canal.cider)
        m.rings([(1.,65.,65.,x,y),(5.,63.,63.,x,y)],canal.sole,12)
    for s in [-1,1]:
        x=49.*s
        m.box((x,178.,-6.),(43.,210.,114.),mortar)
        m.box((x,178.,48.),(44.,210.,8.),'cfb27d')
        m.box((30.*s,183.,25.),(10.69,214.,40.31),cedar)
        m.box((x,269,61),(24,34,197),oak)
        m.box((x,269,158),(31,43,15),soft)
    m.box((0,274.,69.),(119.,15.,111.),oak)
    m.box((0,256.,128.),(151.,16.,15.),wood)
    m.box((0,174.,14.),(61.,203.,11.),jade)
    m.box((0,259.,44.),(55.,15.,56.),canal.seal)
    m.line((0,251,38),(0,246,38),22.,canal.bronze,9)
    m.object()
    for key,bend in [('Chute',False),('Elbow',True)]:
        m=Object(key).Frame
        m.rings([(5.,55,55),(12.5,45.,45.)],canal.pickle,11)
        path=canal.profile(bend)
        path=[path[0],*path[1:-1:4],path[-1]] if bend else [path[0],path[-1]]
        canal.band(m,path,0.,64.1,17.,7.,'856045')
        for s in [-1,1]:
            canal.band(m,path,29.*s,11.,28.,23.,canal.cider)
        m.object()

def windmill():
    o=Object('Windmill')
    m=o.Frame
    m.rings([(-64,296,296),(12,286,286),(131,262,262),(343,231,231),(640,184,184),(689,177,177)],
            milk,15,paint=lambda p,t,k:shade('f6dfb3',.947+.063*k+.033*cos(t*4)))
    for r,z,h,c in [(285,42,91,mortar),(244,258,21,honey),(201,658,62,umber)]:
        m.rings([(z-h*.5,r+5,r+5),(z+h*.5,r+2,r+2)],c,15,cap=False)
    for j in range(4):
        with o.at((0,0,0),j*pi*.5):
            if j==0:
                m.box((0,-274,83),(125,28,174),blue)
            else:
                m.box((0,-262,114),(96,21,109),jade)
                m.box((0,-275,114),(76,6,89),'365f69')
            m.box((0,-226,328),(90,23,91),blue,rot=(-.15,0,0))
            m.box((0,-241,328),(76,15,81),'365f69',rot=(-.15,0,0))
            m.box((0,-251,328),(6,12,81),milk,rot=(-.15,0,0))
    m.rings([(691,222,222),(764,167,167),(843,60,60),(879,9,9),(923,2,2)],brick[0],
        15,paint=lambda p,t,k:shade(brick[int(5*k)],.93+.077*sin(t*7.)+.071*k))
    m.object()

def pier():
    # The intermediate jetty is kept to show the individual ropes,
    # floats and treads from the water. Only a distant view uses this one.
    m=Object('Breakwater').Frame
    # Match the mean level of the solid treads in landmarks.docks.
    # The pier rests 1.008 m above the water, the soles at 1.073 m.
    m.box((0,0,0),(319,1580,13),wood)
    for s in (-1,1):
        m.box((s*242,-584,0),(166,413,13),wood)
        m.box((s*320,-584,-7),(21,420,22),oak)
        for k in range(6):
            y=753-k*222
            x=s*(151 if k<=4 else 292)
            m.line((x,y,-121),(x,y,91),13.1,oak,5)
            if k<4:
                for u in [-1,1]:
                    timber(m,(x,y-111,39),(x,y-111+111*u,73),5.5,5.5,cream)
        for y in [-749,-388]: m.line((s*305,y,-123),(s*305,y,59),13.5,wood,5)
        m.box((s*149,786,182),(18,17,388),oak)
        m.box((s*149,739,312),(33,31,47),lemon)
        timber(m,(s*148,748,91),(s*139,648,390),8.,8.,honey)
    m.box((0,792,353),(358,23,22),wood)
    m.box((0,791,372),(378,56,17),jade)
    m.box((0,777,358),(174,13,57),pine)
    for j in range(8):
        m.box((-128+36*j,648,330+.003*(j*36-126)**2),(19,5,29),cream if j%2 else coral)
    m.object()

def bake():
    wheel()
    sluice()
    windmill()
    pier()
