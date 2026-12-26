"""Little ten-shutter counting box from the first summer.

Each turned roundel has a different relief on each side. The axle runs
through the centre of the entire case. The decorative faces are in XY,
up the face of the instrument is +Y. Sizes are centimetres.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

ink='153845'
pool='16746c'
turquoise='36a498'
cream='ffe6a4'
pearl='fff8d9'
red='b93418'
persimmon='ec5019'
gold='e69025'
edge='ffd35c'
sand='ffeab2'
shaft='814221'
brown='632f26'

def button(kind):
    o=Object('Wheatkey' if kind==0 else 'Apricotkey')
    m=o.Held
    m.rings([(-.72,3.75,3.75),(-.6,4.13,4.13),(.56,4.13,4.13),
             (.73,3.75,3.75)],shaft,24)
    # The savings side. The pale four-point star also appears on the
    # shop till and the actual money paid by customers.
    with o.at((0,0,0),(pi,0,0)):
        m.rings([(.53,3.95,3.95),(.81,4.,4.),(1.,3.57,3.57)],edge,24)
        m.hoop(Z,3.72,.215,sand,24,5)
        m.hoop(Z*.982,3.337,.165,gold,24,4)
        m.line(Z*.93,Z*1.041,3.16,'ee8e0f',22)
        for j in range(8):
            a=j*pi/4
            r=3.59
            m.orb((r*cos(a),r*sin(a),1.16),.158,'fff1b2',5,3)
        hub=m.pt((0.,0.,1.67),pearl)
        rim=[]
        for k in range(8):
            a=k*pi*.25
            r=2.806 if k%2==0 else 1.136
            rim.append(m.pt((r*cos(a),r*sin(a),1.082),pearl if k in [0,1,2,3,4] else cream))
        for j in range(8):m.face(hub,rim[j],rim[(j+1)%8])
    m.rings([(.57,3.9,3.9),(.825,3.947,3.947),(.97,3.632,3.632)],turquoise if kind==0 else cream,24)
    m.line((0,0,.946),(0,0,.987),3.633,ink if kind==0 else '652d27',24)
    m.hoop(Z*.972,3.791,.161,'a2d8b1' if kind==0 else 'ffa54e',24,5)
    if kind==0:
        m.tube([(-1.69,-2.51,1.08),(-.53,-.81,1.08),(.59,.921,1.06),(.908,1.381,1.057)],
               [.183,.18,.166,.095],cream,6)
        with o.at((0,0,1.037),-.489):
            for j in range(3):
                for s in [-1,1]:
                    m.orb((s*.783,-1.287+1.034*j,.028),(.478,.951,.441),pearl if s<0 else cream,8,5,
                          (.0,.0,-s*.792))
            m.orb((0,1.953,.031),(.56,1.026,.471),pearl,8,5)
    else:
        # Stone fruit: split lobes, one leaf and a fleck of ivory enamel.
        for s in [-1,1]:
            m.orb((s*.664,-.476,1.03),(1.694,1.921,.78),persimmon,13,6,(0.,.0,.113*s),
                  grad=lambda v,a,b:pigment('d84215','ffbd29',.135+.154*(v.y+2.43)+.169*sin(b)))
        m.line((-.12,1.,1.3),(.47,2.79,1.282),.17,cream,6)
        m.orb((.951,1.871,1.39),(1.403,.556,.389),'97de5b',10,5,(0.,.0,.441))
        m.orb((-1.286,.34,1.74),(.357,.532,.131),pearl,8,4,(0.,.0,-.584))
    o.done()

def woodwork():
    # One extra space between the two rows of shutters to separate
    # the four ivory wheat sheaves from the six orange apricots.
    o=Object('Gullbox')
    m=o.Held
    m.box((.0,.0,-5.17),(104.33,10.83,1.453),brown,edge=.45)
    m.box((.0,.0,-4.72),(101.98,9.29,.89),ink)
    m.line((-48.051,0,0),(48.051,0,0),.467,gold,9)
    for j in range(11):
        x=(j-5)*9.477+(-1.023 if j<4 else 1.023 if j>4 else .0)
        w=2.83 if j==4 else 1.127
        m.box((x,.0,-1.424),(w,10.1,5.738),oak if j!=4 else cedar,edge=.294)
        m.box((x,.0,1.239),(w-.125,8.644,.65),soft,edge=.221)
        m.line((x,.0,1.465),(x,.0,1.712),.306 if j!=4 else .618,gold,8)
        if j==4:
            for s in [-1,1]:m.orb((x,s*2.464,1.619),(.434,1.12,.136),cream,8,4)
    for s in [-1,1]:
        m.box((.0,s*5.19,-1.762),(103.61,1.552,6.97),honey,edge=.376)
        m.box((.0,s*5.352,1.49),(102.92,.943,.758),oak,edge=.28)
        m.line((-50.88,4.81*s,1.632),(50.88,4.81*s,1.632),.147,edge,6,axis=Z)
        m.box((s*50.68,0.,-1.911),(3.893,11.91,7.99),cedar,edge=.635)
        m.box((s*51.992,0.,-1.925),(1.1,11.49,7.681),gold,edge=.316)
        m.box((s*50.618,0.,1.978),(3.538,11.707,.663),pool,edge=.365)
        for end in [-1,1]:
            m.orb((s*50.578,end*4.389,2.316),.46,edge,8,4)
        # A pair of wheeling swallows inlaid in the cheek blocks.
        with o.at((s*50.636,0.,2.32),s*pi*.5,.636):
            m.orb((.0,-.043,.0),(.616,1.744,.14),ink,7,4)
            for t in [-1,1]:
                m.tube([(.0,-.096,.0),(t*2.119,1.087,.0),(t*3.829,.681,.0),(t*5.012,.0,.0)],
                       [.61,.713,.432,.053],pearl,n=6,axis=Z,ratio=.199)
    o.done()

begin()
woodwork()
button(0)
button(1)
finish('props/tallybox')
