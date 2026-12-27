"""The artist's field kit, a spiral sketchbook and one working round brush.
All dimensions cm. Board face at z=0, lettering and art fitted in Godot.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from airletter import lip,flower

INDIGO='184456'
NIGHT='132938'
BOTTLE='146460'
BIND='883f27'
RED='c03722'
EMBOSS='ffd474'
CANVAS='fff0ce'
CUT='c89763'

def cover():
    o=Object("QuayPad")
    m=o.Held
    # Bound in dark blue cloth. Leather spine and brass edge protectors.
    m.box((0,.32,-.774),(33.443,23.212,.594),NIGHT,edge=.30)
    m.box((0,.32,-.707),(33.393,23.202,.655),INDIGO,edge=.293)
    m.box((0,11.24,-.794),(33.489,1.316,.684),BIND,edge=.176)
    for i in range(25):
        m.box(((i-12)*1.263,10.988,-1.142),(.674,.083,.061),CUT,edge=.026)
    for i in range(8):
        m.box((.041*sin(i*2.29),.216+.036*sin(i),-.547+i*.067),(32.086,22.42,.081),[CUT,'e8c992',cream,'f7e6c6'][i%4],edge=.026)
    m.box((0,.246,-.057),(32.278,22.395,.091),CANVAS,edge=.051)
    # Iron oxide marks where the paper came off its block.
    for s in [-1.,1.]:
        for k in range(16):
            m.box((s*16.102,(k-7.5)*1.29+.192,-.019),(.081,.19+.47*sin(k)**2,.028),cream)
        m.box((s*15.812,-10.818,-.738),(1.691,1.037,.731),honey,edge=.171)
        m.box((s*16.298,-10.431,-.728),(.841,1.717,.715),straw,edge=.171)
        m.line((s*15.917,-10.378,-1.132),(s*15.917,-10.378,-1.24),.148,EMBOSS,11)
    # Pairs of rings. Each passes through a punched hole in the leaf.
    for i in range(-6,7):
        for d in [-.243,.243]:
            x=i*2.373+d
            m.line((x,10.677,.0),(x,10.677,.036),.208,BIND,11)
            m.hoop((x,11.622,-.404),1.076,.091,honey,19,7,u=Y,v=Z)
            m.hoop((x,11.623,-.405),1.108,.064,EMBOSS,19,5,u=Y,v=Z)
    for s in [-1.,1.]:
        m.box((s*16.386,1.27,-.19),(.424,7.311,1.797),BIND,edge=.139)
        m.box((s*16.051,1.27,.219),(1.091,7.447,.244),honey,edge=.111)
        m.line((s*15.612,-2.364,.279),(s*15.612,4.846,.279),.118,EMBOSS,9)
        m.line((s*16.043,-1.51,.33),(s*16.043,-1.51,.413),.192,RED,13)
        m.line((s*16.043,4.076,.33),(s*16.043,4.076,.413),.192,RED,13)
    # The strip of scarf is used to find this page again.
    for j in range(2):
        m.box((10.79+1.04*j,-11.697,-.585),(1.023,3.757,.137),RED,rot=(.0,.0,.032),edge=.06)
        m.box((10.84+1.16*j,-13.412,-.582),(1.028,.927,.143),RED,rot=(.0,.0,.32 if j else -.32),edge=.056)
        m.box((10.306+j*1.963,-12.743,-.504),(.11,1.817,.049),EMBOSS)
    # On the verso a gull over two whitecaps, an old label and daisy.
    with o.at((.0,-.14,-1.116),(.0,pi,.0)):
        lip(m,0.,.0,.0,15.321,9.794,.926,.071,CUT)
        lip(m,0.,.0,.012,15.038,9.546,.774,.038,EMBOSS)
        m.line((.0,.294,.0),(.0,.294,.048),6.74,BOTTLE,32)
        m.hoop((.0,.294,.042),6.838,.093,EMBOSS,44,6)
        m.line((-1.991,2.901,.047),(-1.991,2.901,.094),2.349,straw,28)
        for s in [-1.,1.]:
            m.tube([(.0,.731,.157),(s*.913,1.963,.163),(s*2.774,2.172,.169),(s*4.952,1.718,.183)],[.223,.374,.277,.03],CANVAS,9,4,axis=Z)
        for j in range(3):
            w=[5.462,4.671,3.319][j]
            m.tube([((i-6)*w/6.,-1.462-j*1.319+.327*sin(i*1.11+j),.167) for i in range(13)],
                [.027+.145*sin(i*pi/12.) for i in range(13)],[EMBOSS,'72c9ba','55a9af'][j],7,3,axis=Z)
        for s in [-1.,1.]:
            flower(o,10.826*s,.217,.122,2.056)
        for j in range(5):
            flower(o,1.479*(j-2),8.114,.033,.72)
    o.done()

def brush():
    # Position zero is the wet tip. The shaft lies along the paper's +X
    # when its local +Y axis is laid down after the glTF conversion.
    o=Object("QuayBrush")
    m=o.Held
    m.rings([(-.021,.026,.026),(.244,.112,.112),(.648,.268,.268),(1.419,.438,.438),(2.16,.373,.373)],
        BIND,15,paint=lambda p,t,k:pigment('184763','e5983d',k+.079*cos(5.*t)))
    for j in range(9):
        a=j*TAU/9.
        v=V((cos(a),sin(a),.0))
        m.tube([v*.078+Z*.199,v*.343+Z*.971,v*.424+Z*1.536,v*.317+Z*2.093],[.014,.021,.024,.026],cedar if j%2 else honey,5,2)
    m.rings([(1.953,.416,.416),(2.166,.454,.454),(4.129,.579,.579),(4.474,.464,.464)],steel,16)
    for z in [2.081,2.294,3.871,4.097,4.366]:
        m.hoop((.0,.0,z),.451 if z<3. else .561,.067,EMBOSS,18,6)
    m.rings([(4.373,.486,.486),(6.162,.546,.546),(12.639,.464,.464),(18.43,.311,.311),(21.349,.187,.187),(21.562,.083,.083)],
        umber,13,paint=lambda p,t,k:pigment('782f1e','cc6632',.147+.636*sin(k*pi)+.174*sin(3.*t)))
    m.line((0,0,20.19),(0,0,21.572),[.261,.173],RED,13)
    m.orb((.0,.0,21.55),(.176,.176,.179),EMBOSS,12,6)
    for z in [7.416,7.624,13.451,19.987]:
        m.hoop((.0,.0,z),.529 if z<8. else (.454 if z<15. else .269),.066,EMBOSS,16,6)
    o.done()

def counter_stand():
    """Folding travel easel propped up on the right of the wooden train.
    The stops and support rails line up with the book at -0.426 radians.
    """
    o=Object("QuayEasel")
    m=o.Held
    # Axes are station X, height and depth. Centre of the ring binding at
    # y = 25.17, depth = -7.2. The near board edge sits in the shallow tray.
    def pt(x,y,z):
        return (x,-z,y)
    for s in [-1.,1.]:
        x=s*10.67
        m.box(pt(x,.84,-4.61),(2.98,18.247,1.72),BIND,edge=.344)
        for y in [-12.18,3.04]:
            m.box(pt(x,1.67,y),(2.83,1.936,.183),CUT,edge=.065)
            m.line(pt(x,1.64,y),pt(x,1.881,y),.293,EMBOSS,12)
        m.line(pt(x,1.715,-12.168),pt(x,20.444,-6.862),.672,cedar,11)
        m.line(pt(x,1.712,1.61),pt(x,22.612,-7.877),.784,BIND,12)
        for t in [-1.,1.]:
            m.line(pt(x,20.44,-6.89),pt(x+.856*t,20.44,-6.89),.889,honey,11)
            m.line(pt(x+.85*t,20.44,-6.89),pt(x+.961*t,20.44,-6.89),.571,EMBOSS,11)
    m.box(pt(.0,2.98,2.46),(31.259,4.74,1.32),INDIGO,edge=.318)
    m.box(pt(.0,2.221,4.39),(32.146,.691,.567),BOTTLE,edge=.188)
    m.box(pt(.0,3.647,3.932),(31.581,1.086,1.465),BIND,edge=.211)
    m.box(pt(.0,3.517,4.493),(31.236,.067,.126),EMBOSS)
    for x in [-14.021,-8.651,8.651,14.021]:
        m.box(pt(x,4.471,3.67),(1.431,1.19,3.48),honey,edge=.214)
        m.box(pt(x,6.048,3.515),(1.481,1.138,.526),EMBOSS,edge=.17)
        m.line(pt(x,4.477,4.194),pt(x,4.477,4.333),.296,BIND,13)
        m.line(pt(x,4.477,4.271),pt(x,4.477,4.519),.192,EMBOSS,12)
    m.line(pt(-12.728,20.163,-7.115),pt(12.728,20.163,-7.115),.741,INDIGO,16)
    # Enamel ticket with a little flower, or today's bakery seal.
    with o.at(pt(-12.643,3.061,4.741),(pi*.5,.0,.0)):
        m.box((.0,.0,.134),(5.48,5.48,.424),BIND,edge=.193)
        m.box((.0,.0,.37),(5.142,5.142,.284),BOTTLE,edge=.126)
        lip(m,.0,.0,.462,2.56,2.56,.473,.133,EMBOSS)
        lip(m,.0,.0,.53,2.278,2.278,.288,.044,CANVAS)
        flower(o,.0,.0,.526,2.216)
    o.done()

if __name__=="__main__":
    begin()
    cover()
    brush()
    counter_stand()
    finish("props/sea_book")
