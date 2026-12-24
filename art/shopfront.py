"""The little shop till, its two numbered brass drums, and the pastry wrappers."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

ink='143d43'
enamel='27746b'
skyblue='5bb6aa'
ruddy='e65c32'
brass='da9040'
shine='ffdc77'
ochre='d57327'
peach='fdbb61'
ivory='fff1c5'
stamp='bf3946'
warm='e0a875'

def register():
    # +Y faces the baker. The world camera looks out from behind the
    # shop window, so left (tens) is positive X on this side of the till.
    o=Object('Ledgercase')
    m=o.Held
    # Casing, enamel surround and plinth.
    for z,w,d,c,h in [(.8,35,31,ink,1.6),(2,34.7,30.87,brass,1.07),
                      (13.26,34.1,30.71,ink,1.16),(14.55,35.44,31.61,brass,1.77),
                      (15.67,34.81,31.31,shine,.54)]:
        m.box((0,-1,z),(w,d,h),c,edge=.434)
    m.box((0,-10.,8.1),(34.,10.81,11.43),enamel,edge=.92)
    # The two notches form a real aperture for the drums.
    m.box((0,-10.8,26.8),(31.,9.38,22.6),pine,edge=2.381)
    m.box((0,-2.25,38.76),(30.4,21.7,5.73),enamel,edge=2.166)
    m.box((0,8.5,37.985),(29.5,5.36,5.1),ink,edge=1.74)
    m.box((0,10.1,36.19),(28.86,5.54,1.87),brass,edge=.69)
    m.box((0,10.81,16.839),(29.8,10.39,3.25),pine,edge=1.)
    for s in (-1,1):
        m.box((s*15.61,-1.,7.88),(2.94,30.,11.41),jade,edge=1.174)
        m.box((s*12.43,-.4,26.),(6.86,26.92,24.6),enamel,edge=2.36)
        o.Brass.hoop((s*16.07,-1.4,26.),9.7,.81,brass,32,6,Y,Z)
        m.line((s*15.87,-1.4,26.),(s*17.22,-1.4,26.),4.4,ink,16)
        o.Brass.orb((s*17.19,-1.4,26.),(1.3,3.7,3.7),brass)
        for j in range(3):
            y=-8.56+j*7.23
            m.line((s*17.,y,7.86),(s*17.42,y,7.86),1.2,ink,8)
        for h in (18.78,36.12):
            o.Brass.orb((s*12.4,13.12,h),1.,shine,8,5)
    # Merchants' side of the counter, angled to be readable when leaning in.
    with o.at((0,-1.4,26.),(.429,0,0)):
        for s in (-1,1):
            m.box((0,13.15,s*9.13),(23.4,2.09,8.81),enamel,edge=.576)
            m.box((0,12.44,s*7.286),(25.4,3.86,5.06),enamel,edge=.91)
            m.box((0,12.42,s*4.807),(21.3,4.28,1.31),brass,edge=.51)
            m.box((s*10.481,12.36,0),(2.72,4.47,11.59),brass,edge=.51)
            m.box((s*13.383,11.883,0),(3.42,4.73,17.81),enamel,edge=.831)
            m.box((s*14.74,12.31,0),(.681,4.06,16.34),skyblue,edge=.24)
            for k in (-1,1):
                o.Brass.orb((s*10.58,14.489,k*4.913),.587,shine,8,5)
            # Tapered trim below the number window.
            o.Brass.tube([(s*10.01,14.384,-6.111),(s*5.474,14.384,-7.67),
                          (s*2.07,14.384,-7.27),(s*2.8,14.384,-6.16)],
                         [.053,.293,.224,.17],shine,6,res=3)
        m.box((0,13.85,0),(.81,1.21,9.1),ink,edge=.187)
        for i in range(5):
            with o.at((0,14.479,-6.799),(0,i*TAU*.2,0)):
                o.Brass.orb((0,0,1.),(.513,.192,.91),shine,7,4)
    # Large coin embossed on the rear plaque.
    o.Brass.hoop((0,-15.746,27.),9.1,.354,shine,36,6,X,Z)
    for i in range(5):
        with o.at((0,-15.7,27.),(0,i*TAU*.2,0)):
            o.Brass.orb((0,0,4.26),(1.59,.66,3.677),brass,10,5)
    m.orb((0,0,41.55),(10.7,9.23,1.341),ink,21,6)
    m.hoop((0,0,41.66),(10.58,9.141),.511,brass,32,6)
    o.done()

    o=Object('Cashdrawer')
    m=o.Held
    m.box((0,0,3.29),(28.4,27.,1.22),oak,edge=.391)
    m.box((0,6,3.93),(26.,14.,.3),cherry)
    m.box((0,13.68,7.8),(28.7,2.39,10.35),pine,edge=.88)
    m.box((0,14.9,7.8),(26.7,1.2,8.289),brass,edge=.53)
    m.box((0,15.21,7.8),(25.9,.977,7.512),skyblue,edge=.36)
    m.box((0,15.69,7.8),(24.8,.61,6.66),enamel,edge=.26)
    o.Brass.tube([(-5.4,15.71,8.),(-5.36,18.1,8.),(-3.28,19.,8.),
                  (3.28,19.,8.),(5.36,18.1,8.),(5.4,15.71,8.)],.873,brass,9,2,axis=Z)
    for s in (-1,1):
        m.box((s*13.52,-.441,5.973),(1.04,26.4,5.1),cedar,edge=.307)
        m.box((s*4.41,-.34,5.53),(.478,25.65,3.59),honey)
        o.Brass.orb((s*10.937,15.88,7.96),.94,shine)
    o.done()

    glyphs=[
        [(.9,2.9),(1.96,1.74),(1.96,-1.74),(.9,-2.9),(-.9,-2.9),(-1.96,-1.74),(-1.96,1.74),(-.9,2.9),(.9,2.9)],
        [(-1.41,1.87),(.31,2.9),(.31,-2.88)],
        [(-1.92,1.34),(-1.82,2.01),(-.81,2.9),(.9,2.9),(1.87,1.92),(1.87,.84),(-1.88,-2.67),(-1.88,-2.89),(2.,-2.89)],
        [(-1.83,2.9),(1.83,2.9),(1.83,2.67),(-.57,.3),(.76,.3),(1.87,-.73),(1.87,-1.8),(.81,-2.9),(-1.01,-2.9),(-1.95,-1.82)],
        [(1.154,-2.94),(1.154,2.9),(.67,2.9),(-2.1,-.82),(-2.1,-1.08),(2.35,-1.08)],
        [(2.,2.9),(-1.63,2.9),(-1.92,.45),(-1.64,.45),(.9,.45),(1.88,-.62),(1.88,-1.82),(.831,-2.9),(-.85,-2.9),(-1.95,-1.83)],
        [(1.51,2.9),(-.394,2.9),(-1.89,.991),(-1.89,-1.872),(-.86,-2.9),(.95,-2.9),(1.98,-1.872),(1.98,-.69),(.95,.36),(-.84,.36),(-1.89,-.69)],
        [(-2.,1.68),(-2.,2.89),(1.97,2.89),(1.97,2.47),(-.865,-2.94)],
        [(.91,.06),(1.77,1.02),(1.77,1.91),(.873,2.9),(-.873,2.9),(-1.77,1.91),(-1.77,1.02),(-.91,.06),(.91,.06),(1.96,-.83),(1.96,-1.85),(.911,-2.9),(-.911,-2.9),(-1.96,-1.85),(-1.96,-.83),(-.91,.06)],
        [(-1.51,-2.9),(.394,-2.9),(1.89,-.991),(1.89,1.872),(.86,2.9),(-.95,2.9),(-1.98,1.872),(-1.98,.69),(-.95,-.36),(.84,-.36),(1.89,.69)]
        ]
    o=Object('Cipherring')
    m=o.Held
    for i,points in enumerate(glyphs):
        with o.at((0,0,0),(i*TAU*.1,0.,0.)):
            m.box((0,11.65,0),(8.22,1.34,7.947),ivory,edge=.367)
            path=[(-x,12.47,z) for x,z in points]
            m.tube(path,.584,ink,6,1,axis=Y)
            if i==1:m.line((1.62,12.47,-2.88),(-1.96,12.47,-2.88),.584,ink,6)
    o.done()

    o=Object('Giltcat')
    m=o.Held
    # A spring sits under the little orange cat's collar.
    m.orb((0,0,1.3),(6.3,5.91,1.2),ruddy,22,6)
    m.orb((0,0,5.78),(7.6,6.59,5.42),peach,24,14,power=.876)
    m.orb((0,4.12,4.1),(6.23,2.883,3.18),ivory,16,9)
    m.orb((0,6.894,4.473),(.81,.691,.459),chestnut,10,6)
    for s in (-1,1):
        m.orb((s*4.296,1.,9.61),(2.82,3.267,4.515),ochre,12,7,rot=(0,.397*s,0))
        m.orb((s*4.853,2.41,10.741),(1.454,1.432,2.31),'f68f6a',11,7,rot=(0,.325*s,0))
        m.orb((s*3.46,5.79,6.151),(.611,.636,1.22),ink,10,8)
        m.orb((s*3.21,6.401,6.66),.231,milk,7,4)
        m.orb((s*4.91,5.131,4.262),(1.23,.621,.874),'fb8c54',11,6)
        m.tube([(0.,7.024,4.131),(s*.753,7.062,3.446),(s*1.61,6.81,3.849)],.205,chestnut,6,3)
        m.orb((s*4.7,4.2,1.241),(2.581,2.43,1.756),ivory,12,7)
        for j in range(3):
            with o.at((0,0,5.781),(.0,.0,s*(.114+j*.163))):
                m.orb((s*.4,-6.23,1.),(.371,.931,1.956),ochre,7,5,rot=(-.292,0,.0))
    for i in (-1,0,1):
        m.orb((i*1.972,3.92,9.82),(.769,1.957,.857),ochre,8,6,rot=(-.669,i*.21,.0))
    o.done()

def patisserie():
    # Square wax paper with four independent flaps. A short turn of
    # the wrist brings each one up along the crease.
    o=Object('Doily')
    o.Held.box((0,0,0),(23.2,23.2,.43),ivory,edge=.16)
    o.Held.box((0,0,-.162),(21.6,21.6,.293),warm,edge=.12)
    o.done()
    for j,color in enumerate(['368b9a','e95452','20866a','ea8345']):
        o=Object('Folds'+str(j))
        m=o.Held
        p=pigment(color,'fff1c5',.56)
        # A gingham print and a scalloped upper rim. Geometry
        # instead of a repeated UV so that the patterns line up.
        for i in range(11):
            x=(i-5)*2.104
            for k in range(2):
                c=ivory if (i%2+k)==0 else p if i%2+k==1 else color
                m.box((x,0,1.054+k*2.015),(2.11,.22,2.016),c)
            m.orb((x,0,4.131),(1.086,.139,.82),color,9,5)
        m.box((0,-.116,.37),(23.15,.159,.601),color)
        m.box((0,-.113,3.987),(23.2,.166,.346),color)
        # Seal on both visible sides.
        m.line((0,-.143,2.616),(0,-.28,2.616),2.583,ivory,20)
        m.line((0,-.274,2.616),(0,-.404,2.616),2.213,color,20)
        for t in range(5):
            with o.at((0,-.422,2.616),(0,.181+t*TAU*.2,.0)):
                m.orb((0,0,1.066),(.441,.119,.81),ivory,8,5)
        m.orb((0,-.454,2.616),.556,shine,8,5)
        for side in (-1,1):
            m.cloth([[(side*11.56,0.,.029),(side*11.64,0.,.029)],
                  [(side*11.54,.0,4.1),(side*12.931,1.244,4.1)]],p,reverse=True)
        o.done()

begin()
register()
patisserie()
finish('props/shopfront')
