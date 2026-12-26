"""A town for the captain's sea chest. Wooden automaton and its barrel.
Centimetres. Every moving part has its own spindle in the Godot scene.
Model in Blender 4; occlusion lives in UV.x, finishes in COLOR.a.
"""
import sys,json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from mathutils.bvhtree import BVHTree

BRASS=.91
WOOD=.74
GLOW=.61
GLAZE=.51
SILK=.36
SURF=.24
DESK=.12
MATTE=1.
wine='8e352d'
seal='bd4533'
scarlet='e14b30'
vermilion='df5b39'
azure='377da0'
ink='253447'
bay='185e65'
lake='258788'
cloud='f2f7df'
crust='f39234'
butter='ffca69'
copper='b95e35'
metal='e3a242'
pale='ffd978'
alloy='fab764'
patina='72422a'
hand='ffcba0'
nut='823b26'
sienna='b1562f'
maple='d87b41'
river='3898ab'
shadow='253836'
lawn='799c45'
apple='a6bd46'
velvet='244c50'
LENGTH=28160

def obj(name,mask=MATTE):
    o=Object('Carillon'+name)
    return o,o.Varnish.paint(mask)

def turn(t,r,z=0.):
    return V((r*sin(t),-r*cos(t),z))
def lathe(m,p,profile,c,n=32):
    m.rings([(h+p[2],r,r,p[0],p[1]) for h,r in profile],c,n)
def wafer(m,x,y,z,r,h,c,n=28,lip=.087):
    e=min(lip,h*.42,r*.21)
    lathe(m,(x,y,z),[(0,r-e),(e,r),(h-e,r),(h,r-e)],c,n)
def dash(m,a,b,w,c,n=6):
    m.line(a,b,w,c,n,axis=(Y if abs((V(a)-V(b)).normalized().dot(X))>.96 else X))
def front(m,x,y,z,r,h,c,n=16):
    m.line((x,y,z),(x,y-h,z),r,c,n)
def ring(m,x,y,z,r,w,c,n=18):
    m.hoop((x,y,z),r,w,c,n,5,u=X,v=Z)
def rivet(m,p,r=.19):
    v=V(p)
    front(m,*v,r,.051,patina,10)
    front(m,*(v-Y*.055),r*.8,.012,alloy,10)
    m.box(v-Y*.082,(1.21*r,.04,.21*r),patina,(0,-.43,0))
def goldstar(m,p,r,c=pale,tips=4):
    v=V(p)
    mid=m.pt(v-Y*r*.087,c)
    rim=[]
    for j in range(tips*2):
        a=j*pi/tips
        rim.append(m.pt(v+(X*cos(a)+Z*sin(a))*r*(1. if j%2==0 else .318),c))
    for j in range(tips*2):m.face(mid,rim[j-1],rim[j])
def bar(m,p,w,h,c,leg=.13):
    m.box(p,(w,.147,h),c,edge=leg)
def bead(m,p,r=.164,c=pale,n=7):
    m.orb(p,r,c,n,4)

def frost(o,m,t,z,r,c,a=1.):
    with o.at(turn(t,r,z),t,a):
        m.tube([(-1.84,0,-.259),(-.89,-.07,-.36),(.0,-.125,.0),(.89,-.07,.36),(1.84,.0,.259)],.083,c,5,2)
        bead(m,(0,-.18,0),.196,c)
        for s in [-1,1]:m.orb((.637*s,-.151,.331*s),(.394,.125,.163),c,7,4,rot=(0,-.752,0))

def case():
    o,m=obj('Foot',WOOD)
    lathe(m,O,[(.58,32.73),(1.24,36.58),(1.82,37.02),(2.7,37.02),(3.47,35.85),(7.92,35.68),(8.53,36.46),(9.18,36.6),(9.69,35.73)],nut,88)
    m.paint(BRASS)
    for z,r,w,c in [(1.397,36.61,.294,metal),(2.91,36.587,.18,alloy),
                      (3.71,35.927,.267,metal),(4.279,35.88,.085,pale),
                      (7.356,35.846,.08,pale),(8.,35.945,.247,metal),(9.49,36.4,.214,pale)]:
        m.hoop((0,0,z),r,w,c,84,6)
    m.paint(GLAZE)
    lathe(m,O,[(3.514,35.793),(8.014,35.793)],bay,96)
    m.paint(BRASS)
    for i in range(48):
        a=i/48*TAU
        if i%4:
            frost(o,m,a,5.82,35.821,pale if i%2 else alloy,1.1)
        else:
            with o.at(turn(a,35.712,5.807),a):
                front(m,0,0,0,1.492,.303,metal,14)
                front(m,0,-.25,0,1.186,.157,wine,12)
                ring(m,0,-.442,0,1.03,.087,alloy,13)
                goldstar(m,(0,-.416,0),.974)
    for a in (-.76,.76,2.38,-2.38):
        with o.at(turn(a,32.23),a):
            lathe(m,O,[(0,2.87),(.221,3.181),(.69,3.052),(1.54,1.983),(1.97,3.15)],metal,19)
    # A crescent apron under the drum. The ornamental brass rails protect
    # the tips, while the teeth and the pins remain in clear view.
    m.paint(WOOD)
    for x,y,z,w,d,h,c,r in [(0,-37.22,2.466,41.6,18.73,3.81,nut,1.47),
                              (0,-37.32,4.206,40.824,18.516,1.06,maple,.427),
                              (0,-37.224,5.437,39.363,17.71,2.44,sienna,.494),
                              (0,-37.563,6.747,39.857,16.938,.834,moss,.259),
                              (0,-37.539,6.923,38.912,15.443,.67,velvet,.23)]:
        m.box((x,y,z),(w,d,h),c,edge=r)
    m.paint(BRASS)
    m.box((0,-46.37,4.616),(39.232,.51,.491),metal,edge=.16)
    m.box((0,-44.157,8.541),(24.,3.4,3.694),patina,edge=.34)
    m.box((0,-44.93,10.51),(25.11,3.14,1.368),metal,edge=.486)
    m.box((0,-45.02,11.307),(24.961,2.881,.442),pale,edge=.15)
    for x in [-11.17,11.17]:
        m.box((x,-38.988,8.711),(1.591,6.637,4.526),metal,edge=.617)
        m.box((x,-39.128,10.92),(1.776,5.382,.652),patina,edge=.183)
        for y in (-41.07,-37.04):bead(m,(x,y,11.273),.284,pale)
        for r,c in [(1.328,bay),(.899,metal),(.455,pale)]:
            wafer(m,x,-44.894,11.514+.21*(1.4-r),r,.117,c,14)
    for x in (-18.562,18.562):
        m.box((x,-39.704,8.686),(1.262,11.43,4.899),metal,edge=.587)
        m.box((x,-39.704,10.72),(1.383,10.74,1.511),alloy,edge=.562)
        for t in (-43.372,-36.032):wafer(m,x,t,11.203,.479,.352,patina,12)
    # The winding stem slopes out of the side, toward us.
    t=.917
    with o.at(turn(t,35.39,5.663),t):
        front(m,0,0,0,3.631,1.24,metal)
        front(m,0,-1.19,0,2.989,1.18,bay)
        front(m,0,-2.176,0,2.296,1.014,alloy)
        front(m,0,-2.99,0,1.109,5.99,metal)
        ring(m,0,-3.623,0,1.323,.41,pale)
    o.done()

def works():
    o,m=obj('Key',BRASS)
    # A butterfly key with two large finger holes forged in one piece.
    front(m,0,.716,0,1.65,2.35,metal)
    ring(m,0,-1.583,0,1.37,.318,pale)
    for side in [-1,1]:
        u=side
        m.tube([(0,.3,0),(u*1.41,0,1.833),(u*2.978,.0,3.171),(u*5.384,.0,3.426),(u*7.131,.0,2.74),
                (u*7.932,.0,.486),(u*7.761,0,-1.734),(u*6.427,0,-3.212),(u*4.141,0,-3.267),(u*2.11,0,-1.831),(0,.3,0)],
                [.947,.959,1.0,.953,1.,.998,1.013,.973,.976,.947,1.12],alloy,8,3,axis=Y)
        ring(m,u*5.114,-.516,0,(2.60,2.829),.203,metal,18)
        bead(m,(u*2.66,-1.019,.0),.442,patina)
        bead(m,(u*2.66,-1.241,.0),.341,pale)
    m.paint(GLAZE)
    front(m,0,-1.557,0,1.09,.376,scarlet)
    goldstar(m,(0,-1.966,0),.824,cloud)
    o.done()
    o,m=obj('Barrel',BRASS)
    dash(m,(-15.56,0,0),(15.56,0,0),.741,patina,16)
    dash(m,(-10.433,0,0),(10.433,0,0),2.806,metal,44)
    for s in (-1,1):
        for x,r,c in [(10.36,3.116,copper),(10.229,3.047,alloy),(9.742,2.873,pale),(9.55,2.889,pale)]:
            m.hoop((x*s,0,0),r,.126,c,28,6,u=Y,v=Z)
    for i in range(19):
        m.hoop(((i-9)*1.025,0,0),2.803,.032,patina,22,4,u=Y,v=Z)
    notes=json.loads((ASSETS/'props/pins.field').read_text())
    for when,channel,strength in notes:
        phi=.384-TAU*when/LENGTH
        arm=V((0.,-sin(phi),cos(phi)))
        q=X*(channel-8.5)*1.025
        dash(m,q+arm*2.79,q+arm*3.181,.107,shadow,7)
        bead(m,q+arm*3.184,.118,pale)
    o.done()
    o,m=obj('Tine',BRASS)
    m.box((0,2.834,.0),(.826,5.75,.177),'f9d98d',edge=.041)
    m.box((0,.49,.0),(.994,1.214,.393),'f2b564',edge=.082)
    m.box((0,5.468,.029),(.827,.393,.16),cloud)
    o.done()
    # Spur wheels in the two cheeks. Each angular speed in game is
    # inversely proportional to this tooth count.
    for n,r in [(16,2.169),(11,1.493)]:
        o,m=obj('Cog'+str(n),BRASS)
        m.hoop(O,r-.441,.114,metal,n*2,6)
        wafer(m,0,0,-.396,.533,.804,alloy)
        wafer(m,0,0,.371,.347,.17,patina,11)
        for j in range(n):
            a=TAU*j/n
            m.box(turn(a,r-.103),(.361,.689,.427),alloy,(0,0,a),edge=.086)
        for j in range(5):
            a=j*TAU/5
            m.box(turn(a,r*.501),(.207,r*.787,.314),alloy,(0,0,a))
        o.done()

def basepaint(m,root,r,blend='284338'):
    # Painted glaze under a contact edge. No transparent cards.
    xx,yy,z=root
    m.rings([(z+.013,r,r,xx,yy),(z+.025,r*.69,r*.69,xx,yy)],blend,16)

def turning():
    o,m=obj('Table',WOOD)
    lathe(m,O,[(.0,35.066),(.381,37.286),(.717,37.683),(1.22,37.736),(1.79,37.07),(2.056,36.812)],sienna,92)
    m.paint(BRASS)
    m.hoop((0,0,1.736),37.069,.237,alloy,94,7)
    m.hoop((0,0,.644),37.667,.116,pale,92,5)
    for j in range(96):
        a=TAU*j/96
        m.box(turn(a,37.624,1.148),(.491 if j%4 else 1.015,.292,.517),metal,(0,0,a))
    m.paint(SURF)
    wafer(m,0,0,1.879,36.863,.263,river,87)
    m.paint(GLAZE)
    # Inlaid railway embankment around the four bays.
    m.rings([(2.128,34.27,34.27),(2.247,33.917,33.917),(2.265,31.168,31.168),(2.129,30.921,30.921)],velvet,98,cap=False)
    for j in range(108):
        angle=TAU*j/108
        m.box(turn(angle,32.594,2.307),(.506,2.889,.241),honey if j%3 else maple,(0,0,angle))
    m.paint(BRASS)
    for r in (31.55,33.637):m.hoop((0,0,2.542),r,.141,pale,96,5)
    m.hoop((0,0,2.118),36.75,.193,metal,89,6)
    # Starlit dial on top. Four hearts mark the homecoming route.
    for j in range(64):
        a=TAU*j/64
        with o.at(turn(a,35.481,2.21),a):
            if j%16!=0:
                m.box((0,.0,0),(.103,1.41 if j%4==0 else .69,.091),pale)
            else:
                with o.at((0,0,.0),(-pi/2,0,0)):
                    front(m,0,0,0,1.29,.126,metal,15)
                    front(m,0,-.13,0,1.051,.064,bay,13)
                    goldstar(m,(0,-.207,0),.97,cloud)
    # Four little spit islands with golden sand spits and painted ripples.
    m.paint(GLAZE)
    for i in range(4):
        with o.at(O,i*pi*.5):
            for s in (-1,1):
                m.orb((s*10.57,-17.5,2.336),(3.433,2.31,1.193),moss if i%2 else lawn,10,5)
            m.rings([(2.143,13.389,8.98,0,-20.277),(2.634,12.817,8.427,0,-20.277),(2.947,12.61,8.18,0,-20.277)],'f2c879',36,power=.74)
            m.rings([(2.931,12.474,8.123,0,-20.277),(3.546,12.09,7.79,0,-20.277),(3.77,11.676,7.72,0,-20.277)],lawn,36,power=.77)
            for a in (-1,1):
                for j in range(4):
                    q=(a*(8.67+j*1.37),-27.+j*1.71,2.368)
                    m.orb(q,(rnd(.637,1.677),rnd(.643,1.165),rnd(.419,1.116)),choice([apple,moss,lake,cream]),8,4)
            for k in range(4):
                q=turn(.71+rnd(-.094,.094),28.9-k*2.376,2.207)
                m.orb(q,(rnd(.97,1.612),.161,.059),'e1f6ce',9,3,rot=(0,0,-.323))
    m.paint(GLAZE)
    wafer(m,0,0,2.176,13.42,1.26,cream,45,.433)
    wafer(m,0,0,3.342,13.07,1.011,lawn,43,.37)
    wafer(m,0,0,4.283,11.626,.572,oak,43,.19)
    # Four brass bridge planks. A ribbon on each one lights up when
    # that stop really has made a contribution to the bakery.
    for i in range(4):
        with o.at(O,i*pi*.5):
            for n in range(3):
                y=-11.817-n*1.12
                m.box((0,y,4.668-.174*n),(4.025,1.101,.396),soft,(.151,0,0),.059)
    o.done()
    o,m=obj('Rosette',BRASS)
    with o.at(O,(-pi/2,0,0)):
        front(m,0,0,0,1.096,.219,alloy,14)
        ring(m,0,-.277,0,.951,.163,metal)
        m.paint(GLOW)
        front(m,0,-.231,0,.842,.117,'fff7a9',16)
        goldstar(m,(0,-.416,0),.791,scarlet)
    o.done()

def pine_tree(o,m,x,y,z,h,tint=0):
    with o.at((x,y,z),rnd(-.35,.35),h/10.):
        m.paint(WOOD)
        m.line(O,(0,0,3.),.428,oak,7)
        m.paint(GLAZE)
        scheme=[('206661','368357','6a9d45'),('3b7c54','749c45','afbd47'),
                ('a4432e','d16328','ef9b22'),('146674','17827c','45ada2')][tint]
        for j,r in enumerate([2.634,2.184,1.512]):
            z0=1.07+j*2.155
            lathe(m,O,[(z0,r*.476),(z0+.48,r),(z0+.713,r),(z0+4.61,.171)],scheme[j],9)
def posy(o,m,x,y,z,count=8):
    for _ in range(count):
        p=V((x+rnd(-1.951,1.951),y+rnd(-.728,.728),z))
        c=choice([butter,milk,vermilion,cloud,scarlet])
        m.orb(p,(.663,.33,.736),choice([moss,apple,lawn]),7,3,rot=(0,rnd(-1.,1.),0))
        bead(m,p+V((rnd(-.26,.26),-.361,.433)),rnd(.144,.321),c,6)
def window(o,m,x,y,z,w,h,c=bay,pane='ffce76',light=True):
    bar(m,(x,y,z),w+.256,h+.246,c)
    m.paint(GLOW if light else GLAZE)
    bar(m,(x,y-.08,z),w-.213,h-.192,pane)
    m.paint(GLAZE)
    m.box((x,y-.17,z),(.127,.119,h),c)
    m.box((x,y-.16,z+h*.126),(w,.119,.161),c)
    m.box((x,y-.192,z-h*.54),(w+.499,.36,.207),milk,edge=.06)
def roof(o,m,p,w,d,h,clay,under,large=False):
    # Hipped ridge with a warm overhang, curved courses and cap tiles.
    x,y,z=p
    m.paint(WOOD)
    m.box((x,y,z-.07),(w+.06,d,.49),under,edge=.167)
    m.paint(GLAZE)
    m.rings([(z,w*.5,d*.5,x,y),(z+.279,w*.506,d*.505,x,y),(z+h,w*.297,.12,x,y)],
        clay,14,power=.195)
    m.box((x,y,z+h),(w*.714,.603,.513),shade(clay,.821),edge=.192)
    for s in [-1,1]:
        for side in [-1,1]:
            start=V((x+side*w*.35,y,z+h+.026))
            end=V((x+side*w*.5,y+s*d*.5,z+.184))
            m.line(start,end,.159,pale if large else shade(clay,1.214),6)
        for i in range(3 if large else 2):
            t=(i+1)/(4 if large else 3)
            width=w*(1.-t*.33)
            a=V((x-width*.488,y+s*d*.5*(1.-t),z+.149+t*h))
            dash(m,a,a+X*(width*.976),.095,shade(clay,.862),6)
        for j in range(-6,7):
            start=(x+j*w*.052,y,z+h+.016)
            end=(x+j*w*.0763,y+s*d*.501,z+.184)
            col=shade(clay,1.+.133*sin(j*2.314))
            m.line(start,end,.137 if large else .097,col,5)
    dash(m,(x-w*.373,y,z+h+.116),(x+w*.373,y,z+h+.116),.298,shade(clay,1.147),7)
def valance(o,m,p,w,n,c1,c2,span=2.468):
    x,y,z=p
    for i in range(n):
        color=c1 if i%2 else c2
        u=x+(i-(n-1)*.5)*w/n
        m.box((u,y,z),(w/n+.016,span,.226),color,(.421,0,0),.088)
        m.orb((u,y-span*.449,z-.17-span*.192),(w/n*.495,.147,.452),color,8,5,power=.82)

def tiny_pet(o,m,p):
    with o.at(p,-.253):
        m.paint(GLAZE)
        m.orb((0,0,.642),(.516,.648,.737),crust,8,5)
        for s in [-1,1]:m.orb((s*.237,-.426,.197),(.214,.337,.236),milk,8,4)
        m.orb((0,-.257,1.38),(.831,.544,.717),crust,9,6)
        for s in [-1,1]:
            m.line((s*.428,-.327,1.713),(s*.553,-.252,2.379),[.354,.043],crust,6)
            bead(m,(s*.284,-.733,1.483),.114,ink)
        m.orb((0,-.75,1.217),(.398,.142,.219),milk,8,4)
        bead(m,(.0,-.898,1.25),.074,wine)
        m.tube([(0,.23,.36),(.71,.34,.57),(.98,.22,1.143),(1.21,0,1.693)],.174,crust,6,2)
def doll(o,m,cap):
    m.paint(GLAZE)
    for s in [-1,1]:
        m.orb((s*.421,-.134,.362),(.406,.678,.398),umber,7,5)
        m.line((s*.395,0,.31),(s*.364,0,1.483),.271,cream,6)
    color=ink if cap else '407699'
    wig='4d2e27' if cap else nut
    lathe(m,O,[(1.026,.896),(1.492,.92),(1.94,.764),(2.431,.678)],color,10)
    m.hoop((0,0,2.147),.735,.178,scarlet,13)
    for s in (-1,1):
        x=s*.562
        m.line((x,0,1.966),(s*.816,-.57,1.58),[.367,.296],ink if cap else cloud,6)
        bead(m,(s*.782,-.737,1.571),.271,hand)
        m.orb((s*.61,.163,2.684),(.716,.679,1.038),wig,8,6)
    m.orb((0,0,3.113),(1.234,1.,1.26),wig,11,7)
    m.orb((0,-.444,3.086),(1.052,.783,1.017),hand,12,7)
    for s in (-1,1):
        m.orb((s*.391,-1.203,3.),(.113,.058,.169),ink,7,4)
        m.orb((s*.38-.028,-1.255,3.068),(.039,.018,.044),milk,6,4)
        m.orb((s*.662,-1.006,2.817),(.181,.056,.096),'f68766',6,4)
        m.orb((s*.421,-.892,3.784),(.718,.349,.397),wig,8,5,rot=(.0,.374*s,.0))
    if cap:
        for x in [-.184,.184]:bead(m,(x,-.834,1.467),.093,pale)
        m.line((-.632,-.427,1.103),(.477,-.737,2.011),.113,sienna,6)
    m.tube([(-.224,-1.134,2.729),(0,-1.167,2.621),(.214,-1.133,2.727)],.048,wine,5,2)
    if cap:
        wafer(m,0,-.23,3.803,1.227,.227,ink,16)
        m.orb((.0,-.136,4.357),(1.449,1.337,.603),cloud,14,6)
        wafer(m,.0,-.132,3.974,1.214,.289,cloud,16)
        m.paint(BRASS)
        front(m,0,-1.37,4.236,.297,.21,metal,11)
        goldstar(m,(0,-1.599,4.247),.263)
    else:
        m.paint(SILK)
        wafer(m,0,0,3.981,2.052,.168,butter,23)
        lathe(m,O,[(4.022,1.31),(4.662,1.148),(4.991,.81)],'edaa44',17)
        lathe(m,O,[(4.076,1.391),(4.351,1.288)],seal,17)
        m.paint(GLAZE)
        m.orb((0,-1.,1.543),(.88,.51,.422),maple,8,5)
        for i in (-1,0,1):m.orb((i*.384,-1.197,1.83),(.133,.312,.086),cream,6,4)
    m.paint(GLAZE)

def house():
    # Tiny model of the bakery, including a bell that swings inside the arch.
    o,m=obj('Bakery')
    m.box((-.41,.411,4.557),(16.67,10.13,9.296),milk,edge=.213)
    m.paint(WOOD)
    for s in (-1,1):
        x=-.41+s*8.216
        m.box((x,.4,1.114),(.43,10.4,2.11),lake,edge=.096)
        m.box((x,.38,6.815),(.448,10.433,.452),nut)
        for side in [-1,1]:
            m.box((x,.4+side*4.814,4.592),(.601,.614,9.416),sienna,edge=.129)
        with o.at((x,0,.0),s*pi*.5):
            for j in [-1,1]:window(o,m,j*2.132+.24*s,-.173,4.324,2.569,3.74)
    for i in [-1,1]:
        m.box((-.41,i*4.952+.4,1.07),(16.88,.362,2.135),jade,edge=.171)
        m.box((-.41,i*4.978+.4,7.37),(16.768,.317,.513),sienna)
    m.paint(GLAZE)
    window(o,m,-5.224,-4.816,3.268,4.236,6.284,jade,mint,False)
    bar(m,(-5.222,-5.041,1.799),3.566,3.071,bay)
    window(o,m,-5.221,-5.132,4.623,3.,2.527,jade,butter)
    bead(m,(-3.866,-5.343,2.27),.281,pale)
    window(o,m,2.461,-4.834,4.921,8.071,4.163,nut,cream)
    # Raised pie shelf, visible over the baker's broad brim.
    m.box((2.453,-5.213,3.147),(8.284,.984,1.644),bay,edge=.127)
    for s in [-1,1]:
        m.box((2.453+s*3.831,-5.561,3.156),(.292,1.331,1.697),nut)
        m.box((2.453+s*3.831,-5.743,3.497),(.213,1.588,.199),nut,(.571,0,0))
    for i in range(7):goldstar(m,(-.617+1.017*i,-5.739,3.176),.311 if i%2 else .192,pale)
    m.box((2.414,-5.712,4.134),(9.142,2.184,.411),maple,edge=.114)
    valance(o,m,(2.485,-5.76,7.463),10.273,9,cloud,vermilion,2.211)
    for j in [-1,0,1]:
        t=j*4.283
        with o.at((-.423,5.414,0),pi):window(o,m,t,-.312,4.68,2.719,3.796)
    m.paint(GLAZE)
    for s in [-1,1]:
        m.box((-.414,s*5.117+.4,8.527),(16.61,.307,.417),nut)
    for k in range(16):
        m.box((-7.971+k*1.016,-4.761,8.173),(.128,.173,1.413),sienna,(0,.421*(-1 if k%2 else 1),0))
    roof(o,m,(-.441,.361,9.048),18.989,12.473,4.911,scarlet,umber,True)
    m.box((5.497,1.465,13.919),(2.393,2.51,4.419),sienna,edge=.234)
    m.box((5.497,1.465,16.089),(2.816,2.896,.817),milk,edge=.136)
    m.box((5.497,1.465,16.479),(1.987,2.116,.183),dark)
    m.paint(WOOD)
    m.box((-3.81,-1.126,13.794),(5.661,5.483,.504),nut,edge=.142)
    for s in [-1,1]:
        for j in [-1,1]:
            m.box((-3.81+s*2.013,-1.126+j*1.98,16.628),(.628,.637,5.493),jade,edge=.106)
    m.paint(GLAZE)
    m.rings([(19.033,3.038,3.044,-3.81,-1.114),(19.484,3.375,3.386,-3.81,-1.114),
             (21.17,1.517,1.517,-3.81,-1.114),(23.461,.323,.323,-3.81,-1.114)],bay,13,power=.387)
    m.paint(BRASS)
    bead(m,(-3.81,-1.114,23.58),.636,metal)
    m.line((-3.81,-1.114,23.04),(-3.81,-1.114,26.51),.097,metal)
    m.paint(SILK)
    m.cloth([[(-3.806,-1.114,h),(-2.272,-.846,h),(-.371,-1.144,h+.376),(1.221,-1.674,25.85)] for h in [24.726,26.427]],vermilion,reverse=True)
    for i in range(4):
        m.box((-.831,-5.931-i*.749,.148-i*.07),(4.077,.756,.573),soft,edge=.111)
    pine_tree(o,m,8.712,3.484,.0,12.414,0)
    pine_tree(o,m,-8.963,2.013,.0,7.961,1)
    posy(o,m,-6.912,-5.731,.26)
    # The little figures turn independently on pins.
    posy(o,m,8.984,-4.71,.13,6)
    tiny_pet(o,m,(.191,-9.386,.129))
    o.done()
    o,m=obj('Captain',GLAZE)
    with o.at(O,.0,1.119):doll(o,m,True)
    o.done()
    o,m=obj('Baker',GLAZE)
    with o.at(O,.0,.971):doll(o,m,False)
    o.done()
    o,m=obj('Chime',BRASS)
    lathe(m,O,[(-3.364,1.683),(-3.116,1.79),(-2.921,1.496),(-2.449,1.334),(-1.11,1.037),(-.724,.552),(-.412,.279)],alloy,19)
    m.hoop((0,0,-2.743),1.453,.112,wine,18,4)
    ring(m,0,.0,-.376,.446,.137,metal,12)
    m.line((0,0,-2.826),(0,0,-3.814),.109,patina)
    bead(m,(0,.0,-3.741),.341,pale)
    m.tube([(.0,.0,-3.62),(-.262,.189,-4.012),(-.513,.201,-4.41)],.308,vermilion,5,1,axis=X,ratio=.17)
    o.done()
    for j in range(2):
        o,m=obj('Loaf'+str(j))
        if j:
            m.orb((0,0,.35),(.711,.568,.482),maple,11,6)
            for i in (-1,0,1):m.orb((i*.306,-.07,.756),(.096,.269,.091),cream,7,4,rot=(0,0,.314))
        else:
            wafer(m,0,0,0,.783,.424,honey,12)
            wafer(m,0,0,.39,.719,.137,scarlet,12)
            for i in (-1,0,1):
                w=1.201 if i else 1.359
                m.box((i*.351,0,.54),(.17,w,.157),butter)
                m.box((0,i*.351,.563),(w,.17,.157),butter)
        o.done()

def clock(m,x,y,z,r):
    m.paint(BRASS)
    front(m,x,y,z,r,.374,metal,26)
    front(m,x,y-.343,z,r*.816,.08,cream,22)
    ring(m,x,y-.476,z,.864*r,.116,pale,23)
    m.paint(GLAZE)
    for j in range(12):
        ang=j*pi/6
        p=V((x,y-.451,z))+(X*cos(ang)+Z*sin(ang))*.663*r
        m.box(p,(.294*r,.083,.079),wine,(0,-ang,0))
    p=V((x,y-.49,z))
    dash(m,p,p+V((-.426*r,0,.253*r)),.079,shadow)
    dash(m,p,p+V((.174*r,0,.658*r)),.06,shadow)
    bead(m,p,.128,vermilion)

def station():
    o,m=obj('Station')
    m.paint(WOOD)
    m.box((0,.497,.373),(18.862,9.147,.792),sienna,edge=.276)
    for j in range(11):
        m.box((-8.43+1.683*j,.497,.837),(1.657,9.031,.271),honey if j%2 else soft,edge=.073)
    m.paint(GLAZE)
    # A waiting room, a clock tower, an open platform and luggage.
    m.box((-3.988,1.611,3.826),(7.893,5.913,5.957),cream,edge=.149)
    for side in [-1,1]:
        x=side*3.462-3.94
        window(o,m,x*.662-1.271,-1.403,4.041,2.647,3.713,seal)
        m.box((x,1.61,6.61),(.557,6.412,.623),copper)
        m.box((x,-1.417,3.791),(.432,.463,5.853),seal)
        m.box((x,4.594,3.791),(.432,.463,5.853),seal)
    window(o,m,-4.,4.856,4.306,3.254,3.491,nut)
    roof(o,m,(-4.043,1.61,6.77),9.223,7.343,3.027,jade,nut)
    m.paint(GLAZE)
    m.box((1.14,1.43,6.172),(5.,5.892,10.743),seal,edge=.217)
    for z in [1.16,6.77,10.918]:
        m.box((1.14,1.43,z),(5.587,6.194,.511),cream,edge=.129)
    window(o,m,1.146,-1.61,3.598,2.926,4.13,nut)
    clock(m,1.183,-1.56,8.824,2.073)
    m.paint(GLAZE)
    m.rings([(11.426,3.178,3.532,1.14,1.43),(11.734,3.271,3.611,1.14,1.43),
             (13.371,1.476,1.651,1.14,1.43),(15.721,.211,.239,1.14,1.43)],bay,12,power=.35)
    m.paint(BRASS)
    bead(m,(1.14,1.43,15.72),.432,alloy)
    m.paint(WOOD)
    for x in (4.633,8.152):
        m.box((x,-.36,3.291),(.416,.617,5.074),bay,edge=.12)
        for s in [-1,1]:m.box((x+s*.593,-.36,5.056),(.283,.463,1.824),nut,(0,s*.843,0))
    m.box((6.233,.548,5.906),(6.401,4.515,.459),lake,(.129,0,0),.123)
    valance(o,m,(6.29,-1.83,5.413),6.211,5,seal,milk,1.466)
    m.box((6.593,-.43,2.46),(4.991,1.781,.462),sienna,edge=.083)
    for x in (4.842,8.067):m.box((x,-.5,1.637),(.44,1.513,1.394),nut)
    with o.at((6.483,-.71,3.183),.194):
        m.box((0,0,0),(1.946,1.155,1.317),sienna,edge=.164)
        for x in (-.644,.644):m.box((x,0,0),(.178,1.196,1.348),metal)
        ring(m,.0,-.12,.626,(.337,.261),.11,nut,9)
    pine_tree(o,m,-9.218,2.959,.0,10.468,2)
    pine_tree(o,m,9.39,4.491,.0,12.23,1)
    posy(o,m,-7.871,-4.446,.0,7)
    m.paint(WOOD)
    # Five postmarks, one for each distinct set of market prices.
    m.box((.3,-4.668,1.156),(11.19,1.136,1.97),bay,edge=.316)
    m.paint(BRASS)
    for j in range(5):ring(m,-3.932+j*2.133,-5.316,1.154,.729,.106,alloy,11)
    o.done()
    o,m=obj('Market',GLOW)
    front(m,.0,0,.0,.597,.159,lemon,11)
    goldstar(m,(0,-.18,0),.601,cloud)
    o.done()
    o,m=obj('Engine')
    # The locomotive faces +X, joined to a pair of pastry wagons.
    m.box((0,0,.6),(6.09,3.168,.554),seal,edge=.133)
    m.box((-1.87,0,2.316),(2.83,2.866,3.142),seal,edge=.121)
    m.box((-1.87,0,3.944),(3.376,3.614,.616),bay,edge=.214)
    for side in (-1,1):
        m.box((-1.87,side*1.457,2.69),(1.91,.144,1.276),cream,edge=.081)
        m.paint(GLOW)
        m.box((-1.87,side*1.532,2.698),(1.428,.066,.934),butter)
        m.paint(GLAZE)
    dash(m,(-.514,0,1.785),(2.617,0,1.785),1.22,jade,11)
    for x in (.064,.693,2.495):
        m.hoop((x,0,1.785),1.19,.123,pale,12,4,u=Y,v=Z)
    m.paint(BRASS)
    lathe(m,(1.846,0,2.766),[(0,.417),(.77,.387),(1.06,.613),(1.391,.673)],patina,11)
    m.hoop((1.846,0,4.158),.626,.12,alloy,12,5)
    bead(m,(.277,0,3.147),.396,metal)
    m.paint(GLOW)
    bead(m,(2.711,0,1.853),.72,butter)
    o.done()
    o,m=obj('Carriage',WOOD)
    m.box((0,0,1.114),(4.114,3.179,1.236),jade,edge=.171)
    m.box((0,0,.659),(4.373,3.414,.537),seal,edge=.141)
    m.box((0,0,1.641),(4.443,3.452,.481),mint,edge=.124)
    m.paint(GLAZE)
    for s in [-1,1]:
        m.orb((s*.861,0,2.113),(1.145,1.379,.826),butter,8,5)
        m.orb((s*.729,-.323,2.637),(.814,.626,.441),maple,8,4)
    o.done()
    o,m=obj('Wheels',BRASS)
    dash(m,(0,-1.03,0),(0,1.03,0),.178,patina)
    for s in [-1,1]:
        t=.929*s
        m.line((0,t,0),(0,t+.285*s,0),.716,ink,12)
        m.line((0,t+.249*s,0),(0,t+.366*s,0),.524,alloy,11)
        bead(m,(.183,t+.389*s,.0),.202,crust)
    o.done()


def trestle():
    o,m=obj('Trestle',WOOD)
    for x in (-6.941,-1.542,3.824,8.278):
        for s in [-1,1]:
            m.box((x,.757+s*1.337,2.681),(.574,.523,5.444),sienna,edge=.093)
            m.box((x,.757+s*1.337,4.179),(.676,.669,.741),metal,edge=.071)
            a=-1 if x>5. else 1
            m.box((x+1.302*a,.757+s*1.337,3.491),(.419,.473,4.031),wood,(0,a*.757,0))
        m.box((x,.757,4.993),(1.134,4.731,.528),nut,edge=.093)
    for s in (-1,1):
        m.box((0,.757+s*1.518,5.423),(20.841,.547,.659),umber,edge=.113)
        m.box((0,.757+s*1.518,5.794),(20.947,.404,.221),metal)
    for j in range(17):m.box(((j-8)*1.16,.757,5.307),(.536,4.71,.316),maple)
    m.paint(SURF)
    m.orb((-.316,.1,.19),(5.427,7.719,.494),lake,23,6)
    m.paint(GLAZE)
    for _ in range(13):
        q=(rnd(-3.,2.),rnd(-6.21,5.98),.654)
        m.orb(q,(.248,.618,.063),mint,7,3)
    for side in (-1,1):
        for i in range(2):
            m.orb((side*(6.156+i*2.316),.186+i*2.172,.42),(2.616,4.771,1.414),lawn if i else moss,12,5)
    pine_tree(o,m,-9.372,3.449,1.05,12.89,0)
    pine_tree(o,m,9.728,3.36,.887,8.99,2)
    pine_tree(o,m,-7.273,5.581,.97,9.034,1)
    # A tiny keeper's cottage.
    with o.at((5.961,4.567,1.217),-.147,.791):
        m.box((0,0,3.19),(6.651,4.694,6.432),milk,edge=.207)
        window(o,m,0,-2.417,3.418,3.827,2.741)
        roof(o,m,(0,0,6.5),8.437,5.472,2.243,seal,umber)
    for s in (-1,1):
        posy(o,m,s*6.269,-4.17,.482,6)
        for j in range(4):
            m.orb((s*(4.623+.734*j),-4.48-.413*j,.244),(1.112,1.271,.491),choice([moss,lawn,apple]),7,4)
    m.paint(WOOD)
    for x in (-2.4,2.4):m.box((x,-4.71,.95),(.37,2.617,2.094),wood)
    for j in range(8):
        m.box((j*.852-3.022,-4.691,1.794),(.849,2.791,.359),honey if j%2 else maple,edge=.094)
    o.done()

    o,m=obj('Tram',GLAZE)
    m.box((0,0,1.284),(10.332,4.164,1.921),bay,edge=.412)
    m.box((0,0,2.149),(10.391,4.23,.59),seal,edge=.193)
    m.box((0,0,2.452),(10.196,4.284,.218),pale,edge=.091)
    m.box((0,0,5.242),(11.037,4.811,.933),seal,edge=.41)
    m.box((0,0,5.88),(6.723,3.346,.718),bay,edge=.289)
    for x in (-4.163,-2.067,.0,2.067,4.163):
        for s in (-1,1):
            m.box((x,1.783*s,3.416),(.226,.387,2.91),wood)
    # Open sides: little passengers can be added from the actual invitations.
    for x in [-4.869,4.869]:
        m.box((x,0,3.436),(.613,3.526,2.947),cream,edge=.286)
        m.box((x+(.273 if x>0 else -.273),0,3.664),(.179,2.53,1.969),mint,edge=.041)
        bead(m,(x*1.083,0,1.27),.524,butter)
    for s in (-1,1):
        for j in (-1,1):
            front(m,3.278*j,1.62*s,.633,.728,.483*s,ink,10)
            front(m,3.278*j,2.1*s,.633,.412,.144*s,metal,9)
        front(m,0,s*2.16,1.252,.798,s*.183,pale,14)
        goldstar(m,(0,s*2.403,1.252),.616,wine)
    m.paint(BRASS)
    m.line((0,0,6.149),(0,0,8.861),.253,alloy)
    ring(m,0,-.46,8.876,.429,.14,metal,11)
    o.done()
    o,m=obj('Petals')
    for j in range(5):
        a=j*TAU/5
        with o.at(O,(0,-a,0)):
            m.orb((.0,.0,1.644),(.716,.196,1.597),[cream,mint,seal,butter,milk][j],9,4,rot=(.13,.416,.083))
    bead(m,(0,-.263,0),.453,metal)
    o.done()
    for index,c in enumerate((jade,vermilion,azure,ink,moss,butter)):
        o,m=obj('Rider'+str(index))
        hair=['8c776e',nut,umber,'34282b',nut,'6a3731'][index]
        m.orb((0,0,.534),(.65,.512,.697),c,8,5)
        m.orb((0,-.161,1.29),.722,hair,8,5)
        m.orb((0,-.511,1.163),(.583,.521,.617),hand,8,5)
        for s in [-1,1]:
            bead(m,(s*.23,-.97,1.26),.079,dark,6)
        wafer(m,0,-.123,1.727,.747,.279,c,10)
        o.done()

def kiosk():
    o,m=obj('Kiosk')
    m.paint(WOOD)
    m.box((-1.83,.711,.537),(16.973,10.416,.931),sienna,edge=.309)
    for j in range(13):
        m.box((-9.6+j*1.29,.65,1.087),(1.263,10.291,.261),soft if j%2 else honey,edge=.074)
    m.box((-1.82,1.321,3.021),(14.051,6.143,4.256),bay,edge=.396)
    for x in (-9.133,5.731):
        for y in (-1.867,4.197):m.box((x,y,5.723),(.773,.694,10.324),sienna,edge=.221)
    m.box((-1.734,3.912,7.074),(14.496,.709,6.438),milk)
    m.box((-1.79,-1.944,4.941),(15.497,1.447,.59),maple,edge=.173)
    m.paint(GLAZE)
    for j in range(9):
        x=-8.74+j*1.746
        m.tube([(x,-3.87,8.962),(x,-3.297,10.166),(x,-.974,11.737),(x,.852,11.976),(x,3.873,11.215),(x,5.594,9.512)],
            [.931,.943,.926,.914,.94,.923],milk if j%2 else jade,8,2,axis=X,ratio=.361)
        m.orb((x,-3.875,9.012),(.873,.179,.759),cream if j%2 else jade,9,5)
    m.paint(GLAZE)
    for j in range(6):m.box((j*2.156-7.311,-1.857,2.983),(1.994,.316,2.837),lake,edge=.146)
    m.paint(WOOD)
    m.box((-1.729,-4.552,1.807),(15.811,1.37,2.033),sienna,edge=.297)
    m.box((-1.729,-4.739,2.789),(16.366,1.937,.317),honey,edge=.096)
    m.paint(BRASS)
    for i in range(7):wafer(m,(i-3)*2.134-1.724,-4.766,2.914,.865,.173,metal,12)
    for i in range(4):
        x=-8.288+i*1.244
        m.line((x,2.212,5.119),(x,2.212,7.81-.21*i),.264,alloy)
        bead(m,(x,2.212,7.857-.21*i),.391,seal)
    # A big lemon slice with pith and a pair of leaves.
    for x,y,z,r in [(-1.74,-3.647,11.276,2.897),(8.922,-3.212,3.674,1.973)]:
        m.paint(GLAZE)
        front(m,x,y,z,r,.521,lemon,21)
        front(m,x,y-.517,z,r*.853,.087,cream,17)
        front(m,x,y-.624,z,r*.741,.062,'ffc92e',16)
        for i in range(8):
            a=TAU*i/8+.213
            p=V((x,y-.717,z))
            dash(m,p,p+r*.767*(X*cos(a)+Z*sin(a)),.076,'fffacd',5)
        m.orb((x+r*.656,y-.452,z+r*.838),(.848,.577,1.826),moss,7,4,rot=(0,.92,0))
    with o.at((7.83,1.226,.0)):
        lathe(m,O,[(0,2.08),(.42,2.216),(3.971,2.741),(4.426,2.88)],copper,13)
        m.hoop((0,0,4.17),2.681,.363,soft,15,5)
        m.line((0,0,4.),(.36,.0,9.962),.397,umber)
        for j in range(9):
            a=j*2.53
            p=turn(a,2.297,7.969+j*.291)
            m.orb(p,(2.413,2.016,2.611),choice([lawn,moss,apple,'5b9547']),10,5)
            for k in range(2):
                d=turn(a+k*.673-.296,2.036,rnd(-1.31,.719))
                m.orb(p+d,(.519,.637,.721),lemon,8,5)
    posy(o,m,7.227,-3.42,.18)
    pine_tree(o,m,-10.313,3.341,.1,8.719,1)
    o.done()
    for i,tint in enumerate(['e98829','e24c45','ffae36','3fb5ab','de5075','e78928','9ec644']):
        o,m=obj('Bottle'+str(i),GLAZE)
        lathe(m,O,[(0,.593),(.241,.674),(1.847,.703),(2.221,.419),(2.447,.287),(3.143,.296)],tint,11)
        lathe(m,O,[(.679,.727),(1.696,.738)],cream,11)
        m.paint(BRASS)
        lathe(m,O,[(3.074,.323),(3.138,.441),(3.477,.379)],metal,10)
        m.paint(GLOW)
        front(m,0,-.709,1.166,.433,.123,tint,10)
        goldstar(m,(0,-.853,1.18),.354,cream)
        m.paint(GLAZE)
        m.box((-.339,-.629,1.898),(.137,.083,.347),milk)
        o.done()

def theatre():
    o,m=obj('Theatre',SURF)
    m.rings([(.0,11.151,7.419),(.431,11.453,7.419),(.876,11.116,7.156)],azure,33,power=.796)
    m.paint(GLAZE)
    for j in range(2):
        for k in range(5):
            x=k*3.925-7.877+(-.5 if j else .46)
            y=-5.761+j*1.874
            m.orb((x,y,1.194), (2.184,1.257,1.464-.14*j),mint if j else lake,9,5)
            m.tube([(x-1.764,y-.734,1.142),(x-.211,y-.937,2.157),(x+.643,y-.743,2.047),
                (x+.952,y-.541,2.516)],[.147,.247,.33,.043],cloud,6,3,axis=Y)
    # Eight lamps in the back of the shadow theatre.
    m.paint(BRASS)
    a=[]
    for i in range(29):
        t=-1.397+2.794*i/28.
        a.append((9.384*sin(t),1.67,1.474+10.681*cos(t)))
    m.tube(a,.347,metal,7,axis=Y)
    m.tube([(x,y+.104,z+.724) for x,y,z in a],.137,pale,6,axis=Y)
    for i in range(8):
        t=-1.266+2.532*i/7
        ring(m,9.384*sin(t),1.391,1.879+10.681*cos(t),.769,.189,alloy,13)
    # Tapered, red-striped beacon on the headland.
    with o.at((-7.613,2.572,.0)):
        m.paint(GLAZE)
        for j in range(4):
            lathe(m,O,[(j*2.729,3.348-j*.315),((j+1)*2.729,3.04-j*.315)],milk if j%2 else scarlet,14)
        for i in range(5):front(m,.0,-3.162+i*.217,1.679+i*1.823,.442,.157,bay,9)
        wafer(m,0,0,10.87,3.146,.713,ink,18)
        m.paint(GLOW)
        wafer(m,0,0,11.572,2.174,3.363,'ffdd7b',17)
        m.paint(BRASS)
        for i in range(8):m.line(turn(i*TAU/8,2.173,11.55),turn(i*TAU/8,2.173,14.927),.107,ink,5)
        lathe(m,O,[(14.842,2.771),(15.136,2.873),(16.938,.311)],bay,18)
        bead(m,(0,0,17.13),.413,metal)
    with o.at((8.91,-.75,.0)):
        pine_tree(o,m,.0,2.86,.12,7.699,0)
        pine_tree(o,m,1.76,.07,0,4.12,1)
        for j in range(4):
            m.orb((rnd(-1.213,1.52),rnd(-3.18,.187),.48),(1.332,1.379,rnd(.611,1.342)),moss,7,4)
    o.done()
    o,m=obj('Whale',GLAZE)
    m.orb((-1.164,0,.335),(4.497,2.233,2.609),azure,17,10,power=.894)
    m.orb((-1.56,-.079,-.547),(4.093,2.266,1.977),cream,18,9)
    m.tube([(.0,.0,.342),(2.63,.0,.07),(4.734,0,.252),(6.071,.0,2.341)], [1.794,1.132,.71,.39],azure,9,3,axis=Y)
    m.orb((5.973,.0,2.573),(1.968,.791,.892),azure,10,6,rot=(.0,.484,.0))
    m.orb((6.672,.0,2.788),(1.614,.61,.842),mint,10,6,rot=(.0,-.442,.0))
    for s in [-1,1]:
        m.orb((-2.564,2.116*s,.426),(.51,.172,.549),ink,10,5)
        bead(m,(-2.752,2.271*s,.656),.157,milk)
        m.orb((-3.442,1.973*s,-.014),(.453,.141,.223),'f28a67',8,5)
        m.orb((.337,1.967*s,-.674),(1.872,.427,.827),lake,10,6,rot=(0,.599,.0))
        for j in range(4):
            bead(m,(.198+j*.519,s*(2.09-.26*j),.926+.118*sin(j*2.7)),.129,cream)
    m.paint(BRASS)
    m.hoop((-1.671,0,2.74),.806,.27,metal,13,5)
    m.tube([(-1.682,0,2.698),(-1.57,-.176,4.063),(-.753,-.213,4.764),(-.33,.0,4.633)],[.176,.143,.107,.063],mint,6,3)
    m.tube([(-1.661,0,2.698),(-2.044,.127,4.24),(-2.856,.147,4.558),(-3.241,0,4.113)],[.186,.169,.143,.116],milk,5,3)
    m.paint(GLOW)
    bead(m,(-3.383,0,4.123),.397,butter)
    bead(m,(-.264,0,4.491),.331,mint)
    o.done()
    o,m=obj('Lamp',GLOW)
    bead(m,O,.621,butter,11)
    goldstar(m,(0,-.644,0),.609,cloud)
    o.done()

def deck():
    o,m=obj('Chart',DESK)
    for i in range(-11,13):
        m.box((0,12.842*i,-1.806),(622.,12.817,2.589),shade('835135',rnd(.867,1.119)),edge=.063)
    # The captain's padded table cover. Piping and a tiny repeating
    # rope stitch around the embroidered compass ring.
    m.paint(SILK)
    lathe(m,O,[(-.551,52.017),(-.41,52.367),(-.11,52.423),(-.021,51.189)],velvet,113)
    m.hoop((0,0,-.038),51.872,.191,'bd7744',117,5)
    m.hoop((0,0,-.013),49.807,.168,'be8c56',114,5)
    m.hoop((0,0,-.035),48.944,.091,'bca164',113,4)
    for i in range(145):
        a=TAU*i/145
        m.box(turn(a,50.894,-.014),(1.327,.147,.078),cream,(0,0,a+.369))
    m.paint(GLAZE)
    for i in range(32):
        a=i*pi/16
        with o.at(turn(a,46.64,.031),a):
            with o.at((0,0,0),(-pi/2,0,0)):
                goldstar(m,O,1.547 if i%4==0 else .617,'b49554' if i%4==0 else '49786e')
    # A cream letter, ruled by hand in blue, sealed in vermilion wax.
    with o.at((-55.,-10.342,.23),.241):
        m.paint(SILK)
        m.box((0,0,0),(27.36,20.79,.49),'e3bd84',edge=.17)
        m.box((0,.0,.32),(26.71,20.17,.211),cream,edge=.096)
        m.box((0,.0,.493),(25.81,19.861,.129),milk,edge=.041)
        for side in (-1,1):dash(m,(side*12.724,9.639,.576),(.0,-1.992,.576),.079,honey)
        for i in range(12):
            x=-11.591+2.073*i
            m.box((x,-9.311,.614),(.966,.619,.071),azure if i%2 else seal,(0,0,-.193))
        m.paint(GLAZE)
        wafer(m,.0,-1.911,.619,2.696,.61,seal,13,.274)
        m.hoop((0,-1.911,1.193),2.068,.131,wine,17,5)
        with o.at((0,-1.911,1.247),(-pi/2,0,0)):goldstar(m,O,1.836,vermilion)
    # Navigational dividers, a straightedge and an old, rolled sea chart.
    with o.at((56.377,-2.642,.434),-.34):
        m.paint(SILK)
        m.box((3,7,0),(28.,42.,.198),cream)
        for r in (8.711,9.481):
            m.hoop((4.,4.,.114),r,.06,'a9613c',37,4)
        for j in range(16):
            a=j*pi/8
            dash(m,turn(a,2.483,.11)+V((4,4,0)),turn(a,10.531 if j%2 else 14.39,.11)+V((4,4,0)),.061,oak)
        m.line((15.343,-14,2.435),(15.343,28,2.435),2.417,'f3e0ab',17)
        m.line((15.343,-14.072,2.435),(15.343,-13,2.435),1.791,oak,15)
        m.line((15.343,1.,2.437),(15.343,4.,2.437),2.486,wine,15)
        m.paint(BRASS)
        for s in [-1,1]:
            p=V((s*7.14,-12.,.89))
            q=V((0,10.,.89))
            m.line(p,q,[.207,.89],alloy,8)
            m.line(p,p*.83+q*.17,[.083,.45],steel,7)
        wafer(m,0,10.,.121,1.761,1.852,metal,17)
        wafer(m,0,10.,1.947,1.038,.281,patina,14)
        m.box((0,10.,2.264),(1.341,.279,.141),pale,(0,0,.387))
    with o.at((-52.541,18.816,0),.24):
        m.paint(GLAZE)
        lathe(m,O,[(0,5.37),(.63,5.67),(5.764,5.46),(7.697,3.397),(8.764,2.531),(9.912,2.773)],ink,13)
        m.hoop((0,0,9.413),2.803,.419,metal,17,5)
        wafer(m,0,0,9.891,2.486,.313,dark,13)
        start=V((0,0,9.41))
        upper=V((-4.63,5.29,25.56))
        dash(m,start,upper,.296,cream)
        for s in (-1,1):
            for j in range(13):
                t=j/13.
                a=upper.lerp(start,t*.736+.064)
                b=a+V((s*3.453*sin(2.79*t),-.163,3.376))
                m.line(a,b,[.814,.341],cream if j%3 else milk,6,axis=Y,ratio=1.2)
    o.done()


def dais():
    # The tower carries a fixed brass gallery, independent of the four
    # islands rotating below it. The deck is 4.73 cm above the turntable.
    o,m=obj("Stairs",WOOD)
    lathe(m,O,[(.06,10.981),(.387,11.283),(.68,11.177),(.936,10.741),(3.857,10.632),(4.417,11.018)],nut,48)
    m.paint(GLAZE)
    wafer(m,0,0,.837,10.983,3.117,bay,56)
    m.paint(BRASS)
    for z in [.491,.771,3.97]:m.hoop((0,0,z),11.026,.164,metal,57,5)
    for i in range(23):
        a=TAU*i/23
        with o.at(turn(a,10.894,2.416),a):
            if i%2:
                ring(m,0,0,0,1.014,.114,alloy,11)
                front(m,0,0,0,.891,.124,velvet,12)
                goldstar(m,(0,-.177,0),.821,cream,5)
            else:
                m.box((0,0,0),(.177,.276,3.21),alloy)
                bead(m,(0,-.03,0),.323,pale)
    m.paint(WOOD)
    wafer(m,0,0,4.13,11.786,.556,oak,41,.164)
    m.paint(BRASS)
    m.hoop((0,0,4.319),11.729,.122,pale,61,5)
    m.hoop((0,0,4.677),11.282,.066,honey,60,5)
    m.paint(WOOD)
    # Shallow radial planking at the landing.
    for i in range(38):
        a=TAU*i/38
        m.box(turn(a,10.37,4.679),(.043,1.816,.044),sienna,(0,0,a))
    o.done()
    o,m=obj("Link",BRASS)
    for s in (-1,1):
        m.box((0,s*.561,.638),(4.387,.174,.216),patina)
        for j in [-1,1]:
            wafer(m,j*1.263,s*.561,.719,.227,.142,alloy,8)
    m.box((0,0,.614),(.381,1.02,.514),pale)
    o.done()
    o,m=obj("Steam",GLAZE)
    m.orb(O,(.636,.614,.658),'fff0d4',9,6)
    m.orb((.241,.18,.23),(.632,.574,.611),cloud,9,6)
    m.orb((-.464,-.222,.027),(.426,.312,.376),milk,8,4)
    o.done()

def voyage():
    # Sea Swallow: profile and two wheelhouse roofs of the ferry in
    # the harbour. A gilt arm runs round the very rim of the music box.
    o,m=obj("Foam",BRASS)
    m.line((0,2.717,-3.73),(0,2.717,-1.706),.471,metal,9)
    m.box((0,1.274,-1.861),(1.446,3.027,.611),metal,edge=.137)
    wafer(m,0,2.732,-1.78,.725,.39,alloy,13)
    m.hoop((0,2.73,-1.36),.464,.112,seal,12,4)
    m.paint(SURF)
    m.orb((-.791,.0,-1.394),(7.834,2.639,.71),lake,20,6)
    for s in [-1,1]:
        for j in range(3):
            tx=-5.126+j*3.774
            m.orb((tx,s*(1.73+.44*sin(j*1.637)),-1.018),(2.477,.713,.883),mint,9,5)
            m.tube([(tx-2.114,2.182*s,-.836),(tx-.616,2.651*s,-.641),(tx+.721,2.811*s,-.086),(tx+1.369,2.441*s,-.418)],
                   [.073,.193,.297,.073],milk,6,2,axis=Y)
        for j in range(3):bead(m,(-6.232-.698*j,s*(1.826-.4*j),-.421-.077*j),.381-.071*j,milk)
    o.done()
    o,m=obj("Swallow",GLAZE)
    def flare(v,t,k):
        v.z+=.696*abs(v.x/6.227)**3+.021*v.x
        v.y*=1.-.119*v.x/6.331
        return v
    m.rings([(-1.311,4.571,1.709),(-.513,5.942,2.062),(.0,6.241,2.266),
             (1.035,6.435,2.413),(1.243,6.621,2.481),(1.38,6.674,2.487),(1.409,6.219,2.217),(.81,5.912,2.11)],
            milk,27,power=.78,warp=flare,paint=lambda p,t,k:[lake,jade,milk,milk,seal,oak,nut,soft][round(k*7)])
    for z,r,dep,colour in [(-.029,6.256,2.266,seal),(1.34,6.636,2.457,maple)]:
        w=[]
        for j in range(29):
            a=TAU*j/29
            w.append(flare(V((r*signpow(sin(a),.78),-dep*signpow(cos(a),.78),z)),a,1.))
        m.tube(w,.132,colour,6,loop=True,axis=Z)
    m.box((-.611,0,2.263),(5.914,3.286,2.596),milk,edge=.203)
    m.box((-.611,0,1.683),(5.947,3.317,1.226),bay,edge=.107)
    m.box((-.611,0,3.63),(6.727,3.883,.422),seal,edge=.101)
    m.box((-.192,0,4.381),(3.512,2.716,1.247),cream,edge=.171)
    m.box((-.192,0,5.146),(3.964,3.198,.476),scarlet,edge=.136)
    m.paint(BRASS)
    for s in (-1,1):
        for i in range(4):
            for x,y,z,w,h in [(-2.753+i*1.424,1.674,2.916,1.201,.841),(-1.479+i*.84,1.399,4.38,.657,.764)]:
                m.paint(WOOD)
                m.box((x,y*s,z),(w+.073,.143,h+.123),ink,edge=.051)
                m.paint(GLOW)
                m.box((x,(y+.089)*s,z),(w,.096,h),pale,edge=.034)
        m.paint(BRASS)
        m.hoop((2.897,s*2.241,1.226),.695,.191,scarlet,18,5,u=X,v=Z)
        for j in range(4):
            a=TAU*j/4+.775
            m.box((2.897+.69*sin(a),s*2.247,1.226+.69*cos(a)),(.411,.4,.437),milk,(0,a,0),edge=.087)
        goldstar(m,(-.652,1.817*s,1.711),.457,pale)
    m.paint(GLAZE)
    lathe(m,(-2.727,0,3.799),[(.0,.528),(.743,.514),(1.063,.588),(1.26,.567)],bay,13)
    wafer(m,-2.727,0,4.897,.632,.41,scarlet,14)
    wafer(m,-2.727,0,5.284,.656,.196,ink,13)
    m.paint(BRASS)
    dash(m,(1.046,.0,5.312),(1.046,0,7.232),.084,metal,6)
    bead(m,(1.046,.0,7.251),.212,pale)
    m.cloth([[(1.046,0,h),(-.273,.251,h+.276),(-1.517,-.121,6.823)] for h in [6.136,7.011]],scarlet,reverse=True)
    dash(m,(1.046,0,6.22),(6.146,0,2.14),.047,nut,5)
    for i in range(5):
        x=1.804+i*.846
        z=6.217-.8*(x-1.046)
        m.cloth([[(x+j,0,z-j*.786),(x-.581,-.257,z-.957)] for j in [-.326,.316]],
                [scarlet,pale,bay,pale,vermilion][i],reverse=True)
    o.done()

def ao():
    # Local self-shadowing on the carvings. A cost on rebuild only.
    # The game adds moving contact shadows on the desk, wheels and track.
    directions=[]
    for j in range(34):
        z=(j+.5)/17.-1.
        a=j*2.399963
        s=sqrt(1.-z*z)
        directions.append(V((s*cos(a),s*sin(a),z)))
    total=0
    for item in bpy.context.scene.objects:
        if item.type!='MESH':continue
        mesh=item.data
        total+=len(mesh.vertices)
        uv=mesh.uv_layers.active.data
        local=BVHTree.FromPolygons([v.co for v in mesh.vertices],[tuple(f.vertices) for f in mesh.polygons])
        values=[]
        cast=local.ray_cast
        clamp0=.0
        for pt in mesh.vertices:
            s=.0
            n=pt.normal
            p=pt.co+n*.000191
            for axis in directions:
                a=axis.dot(n)
                if a<=.047:continue
                d=cast(p,axis,.042)[3]
                if d is not None:s+=a*(.042-d)
            values.append(1.-min(.59,s*1.91))
        for loop in mesh.loops:
            uv[loop.index].uv.x=values[loop.vertex_index]
    print('Polished',total,'vertices')

def assemble():
    begin()
    case()
    works()
    turning()
    house()
    station()
    trestle()
    kiosk()
    theatre()
    deck()
    dais()
    voyage()
    if 'rough' not in sys.argv:ao()
    else:
        for ob in bpy.context.scene.objects:
            if ob.type=='MESH':
                for uv in ob.data.uv_layers.active.data:uv.uv.x=1.
    finish('props/keepsakecity')

assemble()
