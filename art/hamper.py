"""Xiaoman's picking basket and the little flour bag at the mill.

Centimetres, with the back of the child on the positive Y side. The
basket is modelled from its base. Stays start on the shoulder blades.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

dusk='633425'
light='f4c06b'
brass='e39936'
reed='c17b40'
ginger='d99148'
cloth='127f7b'
seam='f8e3ad'

def at(t,z):
    # Bowed sides, a little wider at the lip, with a higher back.
    w=z/29.
    a=17.59+3.45*w+1.42*sin(w*2.75)
    b=8.27+3.61*w+1.16*sin(w*2.92)
    x=a*signpow(sin(t),.679)
    y=-b*signpow(cos(t),.657)
    return V((x,y,z+w*w*(1.48*sin(t)**2+1.24*cos(t))))
def outward(t):
    return V((signpow(sin(t),1.426),-signpow(cos(t),1.421),.0)).normalized()

def weave():
    o=Object('Pannier')
    m=o.Wicker
    # Dark oilcloth liner, with an extra edge at the bottom.
    m.rings([(.9,17.42,8.39),(11,19.61,9.61),(21.,20.7,11.16),(28.,21.3,11.81),(27.56,20.87,11.43),
             (21.,20.29,10.63),(11.,19.03,9.12),(2.4,16.31,7.91)],'955330',36,power=.679,
             paint=lambda p,t,k:pigment('633224','d39a5e',.526+.304*cos(t*10)+.279*(p.z/31.)))
    # Vertical stakes pass in front of alternate horizontal weavers.
    for j in range(24):
        t=TAU*j/24.
        center=outward(t)
        m.tube([at(t,z)+center*.358 for z in (1.,7.,15.,22.,28.6)],(.813,.624),
               shade(honey,rnd(.867,1.12)),5,axis=V((cos(t),sin(t),.0)))
    for j in range(15):
        z=1.71+1.765*j
        col=choice(['c87b36','dd9345','eca95c','e3944a'])
        if j in (4,5):col=chestnut if j==4 else 'aa4931'
        if j==11: col='b66536'
        tone=rnd(.947,1.036)
        prev=None
        for i in range(97):
            t=TAU*i/96.
            reed_tone=.77+.134*cos(12*t+pi*j)+.091*sin(t*17.37+j*.43)
            gloss=clamp(.68+.46*sin(1.77*t-j*.835))
            c=shade(col,tone*(.92+.175*(z/28.)))
            points=[]
            for dz,bulge,tint in [(-.89,.27,.746),(-.412,.62,.951),(.68,.59,1.064),(.886,.19,1.123)]:
                pos=at(t,z+dz+.094*cos(3*t+j*.73))+outward(t)*(bulge+.444*cos(12*t+j*pi))
                dye=pigment(c,light,.125*gloss)
                points.append(m.pt(pos,shade(dye,tint*(.668+.414*reed_tone))))
            if prev: m.bridge(prev,points,False)
            prev=points
    for k,z,r,c in [(1,.82,.963,chestnut),(2,2.68,.636,ginger),(3,27.61,.757,oak),
                    (4,28.88,1.21,light),(5,29.86,.653,ginger)]:
        ring=[at(i*TAU/48,z)+outward(i*TAU/48)*.12 for i in range(48)]
        m.tube(ring,r,c,7,axis=Z,cap=False,loop=True,paint=lambda p,t,h:shade(c,.922+.105*sin(t+.721)))
    # Wrapped binding on the upper ring, laid in on the bias.
    for j in range(34):
        t=j*TAU/34.
        if abs(t-pi)<.76:continue
        v=outward(t)
        u=Z.cross(v)
        points=[]
        for i in range(7):
            a=-1.61+.66*i
            p=at(t,28.92)+u*(i-3)*.227+v*(.13+cos(a)*1.28)+Z*(.28+sin(a)*1.564)
            points.append(p)
        m.tube(points,.373,reed if j%4 else chestnut,4,axis=u)
    # Lower leather braces and brass rivets.
    for s in [-1.,1.]:
        m.strap([(s*11,-5.,1.),(s*14.74,-8.,3.),(s*14.98,-8.44,9.),(s*15.6,-9.34,14.),(s*16.91,-8.06,21.),(s*16.8,-9.18,28.57)],1.42,umber,n=5,thick=.39)
        m.strap([(s*8.4,-12.,29.),(s*8.8,-10.,26.5),(s*9.3,-9.51,18.),(s*9.03,-8.436,11.3),(s*9.27,-7.,5.)],1.37,oak,n=5,thick=.46)
        for i in range(2):
            m.hoop((s*10.8,-12.41,24.62+i*5.48),(2.63,1.46),.363,brass,11,5,X,Z)
        mid=V((s*20.91,.0,18.42))
        m.strap([mid+Z*y+X*s*(1.1+.021*y) for y in (-7.,-.0,7.46)],1.28,cedar,Y,n=5,thick=.39)
        m.orb(mid+X*1.51*s,(.51,.81,.81),brass,7,4)
    cloth_lip(o)
    o.done()
def cloth_lip(o):
    m=o.Wicker
    # A folded checked tea towel hangs over the outer wall. Give each
    # check its own pigment so it remains legible under mip filtering.
    def pos(a,h):
        t=pi+(a-.5)*1.668
        base=at(t,29.)
        if h<.54:
            rad=mix(-10.58,.06,h/.54)
            point=base+outward(t)*rad
            point.z+=1.712+rad*.739+sin(a*12.)*.527
        elif h<.68:
            w=(h-.54)/.14
            point=base+outward(t)*(.06+sin(w*pi*.5)*1.641)+Z*(1.712*cos(w*pi*.5))
        else:
            w=(h-.68)/.32
            down=(10.671+1.368*cos(2.*pi*a))*w
            point=at(t,29.-down)+outward(t)*(1.718+.381*sin(21*a+3.*w))
            point.z+=w*w*(.641*sin(14.1*a)+.321*cos(5.*a))
        return point
    for k in range(10):
        for j in range(10):
            c=[cloth,'87bba4','79b7a9','ffefcf'][j%2+2*(k%2)]
            rows=[[pos((j+x)/10,(k+y)/10) for x in (0,.5,1)] for y in (0,.45,1.)]
            m.cloth(rows,lambda p,u,v:shade(c,.95+.084*v-.12*clamp((21.-p.z)/12.)),True,True)
    for x in [0,1]:
        m.tube([pos(x,j/21) for j in range(22)],.219,'f7deb1',4,axis=X)
    for k,c,r in [(1,seam,.374),(.974,cloth,.145)]:
        m.tube([pos(i/26,k)+outward(pi+(i/26-.5)*1.668)*.133 for i in range(27)],r,c,5,axis=Z)
    # Buckled tag with a raised wheat sheaf, stitched to the wicker.
    with o.at((0.,12.93,11.67),(.023,.0,pi)):
        m.box((0.,0.,0.),(12.,.721,9.49),'93442c',edge=.261)
        m.box((0.,-.367,.0),(10.76,.32,8.4),'d06836',edge=.136)
        for i in [-1.,1.]:
            m.orb((i*4.56,-.651,.0),(.49,.254,.49),light,7,4)
        for k in (-1,0,1):
            m.line((0.,-.71,-3.),(k*2.33,-.71,2.7-abs(k)*.3),.137,seam,5)
            for j in range(2):
                m.orb(((1.863+j*.384)*k,-.72,j*1.66+.9-abs(k)*.48),(.51,.229,.928),seam,7,4,(.0,k*.432,.0))
def harness():
    o=Object('Braids')
    m=o.Wicker
    # Hooks close over the shoulder webbing of the playsuit, apron or sailor collar.
    for side in (-1.,1.):
        track=[(9.63,-6.69,11.17),(10.44,-4.66,14.),(10.63,-1.,15.8),(10.84,2.7,15.41),
               (10.33,7.11,12.16),(10.08,10.88,7.17),(10.79,15.89,-2.1),(11.24,16.19,-7.32)]
        points=[V((side*x,y,z)) for x,y,z in track]
        m.strap(points,1.37,'934929',n=7,thick=.446)
        for s in [-1,1]:
            m.tube([p+X*s*.977+V((0.,.39 if p.y>2 else -.13,.21)) for p in points],.111,'f6bf77',5,2)
        m.hoop((side*10.28,11.6,5.37),(1.792,.924),.252,brass,10,5,X,Z)
        m.orb(points[1]-Y*.571,(.62,.49,.54),brass,7,4)
        m.orb(points[-2]+Y*.462,(.65,.337,.65),lemon,7,4)
    o.done()
def flour_sack():
    o=Object('Flour')
    m=o.Wicker
    # Sack one can actually lift from the mill window. It changes in
    # size slightly as the little bag compresses to fit in the pannier.
    def folds(p,t,k):
        r=.43*sin(t*8+k*6.4)+.12*cos(t*19-k*4.37)
        if .72<k<.91:r*=.41
        return p+V((sin(t)*r,cos(t)*r,.31*cos(t*9+k)))
    def paint(p,t,k):
        shadow=clamp(.5+.34*sin(t*8.+k*6.4)+.16*cos(t*19.-k*4.37))
        return pigment('d6985f','ffebbd',.379+.62*shadow)
    m.rings([(0.,6.73,5.93),(1.312,9.44,8.21),(8.44,10.531,9.11),(14.7,9.812,8.32),
             (20.1,6.46,5.99),(22.1,3.84,3.91),(23.74,4.09,4.08),(25.329,5.028,4.469),
             (29.12,7.26,6.94),(29.78,6.84,6.776),(28.34,5.271,5.431),(26.84,1.21,1.331)],
             cream,24,smooth=2,warp=folds,paint=paint)
    for i in range(3):
        m.hoop((0.,.0,22.3+.634*i),(4.281,4.268),.683,coral if i>0 else cherry,17,5)
    for s in (-1.,1.):
        m.hoop((s*2.759,5.7,24.71),(2.081,1.411),.601,coral,12,5,V((s*.86,0,.511)),V((-.51*s,.0,.86)))
        m.tube([(0.,4.,23.37),(2.*s,5.21,21.49),(3.071*s,6.76,18.45),(4.21*s,7.19,18.01)],.62,coral,5,res=2)
    for s in (0.,pi):
        with o.at((.0,.0,.0),s):
            for z,r in [(4.21,9.08),(4.91,9.24),(16.421,8.016)]:
                for j in [-1,1]: m.line((j*6.73,-r*.78,z),(.0,-r-.51,z),.237,'dc7840',5)
            m.hoop((0.,-9.16,10.62),(4.88,4.72),.314,cedar,18,5,X,Z)
            for i in (-1,0,1):
                m.line((0.,-9.82,7.29),(i*2.929,-9.82,13.01-.53*abs(i)),.174,cedar,5)
                for j in range(3):
                    m.orb(((1.154+.75*j)*i,-9.94,10.+j*1.597-.471*abs(i)),(.539,.291,.889),oak,7,4,(0.,.472*i,0.))
    o.done()
def water_lift():
    # Twin ropes wind off the drum by the same distance the carrier travels.
    # The carrier is drawn at the upper stop, origin at the foot of the sack.
    o=Object('Sling')
    m=o.Furnish
    for k in range(4):
        m.box(((k-1.5)*8.51,1.,-1.55),(8.47,24.9,3.1),[honey,soft,wood,honey][k],edge=.451)
    for sign in (-1.,1.):
        m.box((14.21*sign,1.,-3.893),(3.612,29.41,3.11),umber,edge=.431)
        m.box((16.29*sign,2.26,-.61),(2.16,25.31,7.26),jade,edge=.37)
        for i in (-1.,1.):
            m.tube([(16.49*sign,1.+i*9.13,1.381),(16.49*sign,1.+i*9.13,4.62),
                    (16.49*sign,3.+i*1.262,19.618),(16.49*sign,3.,21.4)],.823,straw,7,2)
            m.orb((17.23*sign,1.+i*9.13,1.1),(.93,.858,.86),brass,7,5)
        o.Brass.hoop((16.49*sign,3.,22.),2.17,.664,brass,13,5,Y,Z)
        m.line((16.49*sign,3.,18.84),(16.49*sign,3.,21.),1.231,coral,8)
        m.line((14.*sign,-12.,-1.621),(14.*sign,-13.82,-1.621),1.12,brass)
    m.box((0,-11.62,-1.36),(31.34,1.56,5.186),pine,edge=.31)
    m.box((0,-12.481,.233),(31.32,.379,.822),mint,edge=.16)
    m.box((0,-12.481,-2.91),(31.32,.379,.528),brass,edge=.13)
    for i in range(-2,3):
        m.orb((i*5.782,-12.417,-1.33),(.761,.56,.934),lemon if i==0 else cream,7,4)
    o.done()
    o=Object("Laces")
    for sign in (-1.,1.):
        o.Furnish.line((sign*16.49,3.,0),(sign*16.49,3.,-100),.836,'ce8c48',7)
        o.Furnish.line((sign*16.49+.53,2.51,0),(sign*16.49+.53,2.51,-100),.24,'ffca71',5)
    o.done()
    o=Object("Drum")
    m=o.Furnish
    m.line((-33.,0,0),(33.,0,0),3.673,steel,12)
    for s in [-1.,1.]:
        x=s*16.49
        m.line((x-5.97,0,0),(x+5.97,0,0),5.11,cedar,16)
        for i in range(-3,4):
            m.hoop((x+i*1.335,0.,0.),5.418,.812,straw if i%2 else honey,16,6,Y,Z)
        for k in [-1.,1.]:
            o.Brass.line((x+5.12*k,0,0),(x+6.612*k,0,0),6.623,brass,16)
        m.line((28.29*s,0,0),(31.46*s,0,0),3.41,coral,10)
        z=30.619*s
        m.hoop((z,0,0),10.53,1.532,jade,24,6,Y,Z)
        for i in range(6):
            angle=TAU*i/6
            with o.at((z,0.,0.),(angle,0.,0.)):
                m.box((0.,6.36,0.),(2.671,8.16,2.031),jade,edge=.24)
                o.Brass.orb((1.223*s,10.41,0),(.738,.969,.969),lemon,7,4)
        m.line((32.*s,0.,0.),(34.82*s,0.,0.),2.686,brass,10)
    o.done()
    o=Object("Headstock")
    m=o.Frame
    for s in [-1.,1.]:
        x=25.93*s
        m.box((x,44.62,102.78),(7.11,110.32,9.911),wood,edge=.84)
        m.box((x,.0,102.78),(7.39,9.641,10.217),jade,edge=.52)
        m.box((x,9.2,93.49),(5.559,11.,14.89),pine,edge=.78)
        o.Brass.line((x-3.19,9.2,92.11),(x+3.19,9.2,92.11),5.1,brass,12)
        m.box((x,87.92,86.11),(7.32,8.271,41.72),umber,edge=.73)
        m.line((x,83.67,69.21),(x,39.539,101.04),3.8,oak,6)
    m.box((0,59.,101.76),(56.26,9.593,7.838),oak,edge=.59)
    # Scalloped striped sunshade above the tackle.
    for k in range(-4,5):
        x=k*8.592
        tint=cherry if k%2==0 else cream
        hue=coral if k%2==0 else milk
        m.box((x,37.,116.98),(8.62,108.62,2.482),hue,(.149,.0,.0),edge=.46)
        m.box((x,-16.2,106.76),(8.617,2.19,5.923),tint,edge=.48)
        m.orb((x,-16.192,104.24),(4.29,1.121,3.42),tint,11,5)
        m.orb((x,-17.31,104.81),(.801,.47,.791),brass,7,4)
    o.done()
begin()
weave()
harness()
flour_sack()
water_lift()
finish('props/hamper')
