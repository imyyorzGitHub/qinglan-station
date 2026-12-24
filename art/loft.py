"""The bakery attic. All furniture is solid and built to the actors' scale.
The open theatre wall is on the -Y side. The real town is beyond the glass.
Dimensions in cm. Shared anchors, in metres, are in systems/loft.gd.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

linen='fff2cc'
chiffon='fff6e0'
hull_blue='285166'
chalk='f6daa0'
plaster='f2c585'
rust='c45036'
plum='8a4034'
currant='b42d29'
turquoise='23847c'
babyblue='96c2c0'
forest='245956'
pool='428c90'
tea='88a55b'
rose='ef735c'
pumpkin='ea912c'
book_paint=['914034',hull_blue,'66a87e','b46636','399184','e1ae54','7e5940','678dba','b13f34','eb9767']
def paperbacks(o,x,y,z,count):
    m=o.Furnish
    for j in range(count):
        d=rnd(13.,18.)
        h=rnd(17.,26.)
        w=rnd(3.76,6.89)
        c=choice(book_paint)
        a=x+w*.5
        v=y+rnd(-2.4,2.4)
        m.box((a,v+d*.5,z+h*.5),(w-.91,d-.4,h-.97),linen)
        m.box((a,v,z+h*.5),(w,1.41,h),c,edge=.43)
        for s in [-1,1]:
            m.box((a+(w*.5-.339)*s,v+d*.5,z+h*.5),(.61,d+.52,h),c)
            for f in [.111,.191]:
                m.box((a,v-.81,z+h*(f if s<0 else 1.-f)),(w-.27,.34,.55),cream)
        if j%3: m.box((a,v-.83,z+h*.61),(w*.631,.43,3.76),cream)
        x+=w+.146

def lamp(o,p,size=1.,stand=False,c='ffbe4d'):
    with o.at(p,0.,size):
        if stand:
            o.Brass.rings([(-38,17.7,17.7),(-33,16.,16.),(-29,7.4,7.4),(-26,3.,3.),(1.,2.,2.)],honey,16)
            o.Brass.orb((0,0,-21),(8.67,8.67,9.14),straw,12,7)
        else:
            o.Frame.line((0,0,8),(0,0,199),1.41,dark,6)
            o.Brass.rings([(13,8,8),(18,9,9),(26,3,3)],umber,13)
        o.Glow.orb((0,0,-5),12.,'ffe99c',15,8)
        o.Glow.rings([(-5,26,26),(-2,25,25),(9,13,13),(17,9,9)],c,28,power=.812)
        o.Frame.hoop((0,0,-4),25.7,1.37,chestnut,27,6)
        o.Brass.hoop((0,0,-.3),23.8,1.11,cream,27,5)
        o.Brass.hoop((0,0,13),11.6,1.71,umber,24,5)
        o.Furnish.line((13,5,8),(13,5,-21),.52,umber,5)
        o.Furnish.orb((13,5,-22),(2.3,2.3,3.27),jade,9,5)
def casement(o):
    # Wide curved fanlight. The inner edge is clear for a sea view.
    x=-19.
    y=292.
    h=213.
    r=152.
    m=o.Frame
    for s in [-1,1]:
        w=508.-r-x*s
        cx=x+s*(r+w*.5)
        m.box((cx,y,232),(w,21,464),plaster)
        for k in range(8):
            a=k*pi/16; b=(k+1)*pi/16
            q=x+s*r*cos(a); z=h+r*sin(a)
            u=x+s*r*cos(b); l=h+r*sin(b)
            m.close([m.pt(t,plaster) for t in [(q,y-10.5,z),(q,y-10.5,464),(u,y-10.5,464),(u,y-10.5,l)]],s<0)
        for off,depth,ww,c in [(0,21.,26,oak),(-2.,24.,18.,milk),(7,5.,6.,soft)]:
            m.box((x+s*(r+off),y-depth,151),(ww,12.,126),c,edge=1.8)
        m.box((x+s*79.,y-5,154),(6,15,129),cream,edge=1.1)
    m.box((x,y,49),(328,21,98),plaster)
    arch(m,x,y-12,h,r,16.,oak,25)
    arch(m,x,y-26,h,r,9.,linen,25)
    arch(m,x,y-26,h,r+12.,2.,straw,25)
    m.box((x,y-14,211),(319,19,9),cream,edge=1.34)
    for k in range(1,4):
        a=k*pi*.25
        m.line((x,y-16,h),(x+r*cos(a),y-16,h+r*sin(a)),3.14,linen,8,axis=Y)
    m.line((x,y-14,91),(x,y-14,h+2),5.61,linen,10,axis=Y)
    m.orb((x,y-26,h),10.1,straw,12,6)
    m.box((x,y-32,92),(358,64,10),oak,edge=2.26)
    m.box((x,y-34,98),(364,67,5.2),honey,edge=1.91)
    m.box((x,y-68,94),(357,3.,3),cream)
    m.box((x,y-67,91),(357,5.,4),cedar)
    for s in [-1,1]:
        timber(m,(x+131*s,y-24,41),(x+131*s,y-66,86),9,8,oak)
        m.line((x+148*s,y-52,206),(x+148*s,y-52,346),2.51,umber,7)
    # Curtains with two layers of pin tucks and a scalloped hem.
    m.line((x-206,y-62,351),(x+206,y-62,351),3.76,chestnut,9,axis=Y)
    for s in [-1,1]:
        m.orb((x+204*s,y-62,351),8.,straw,13,7)
        for i in range(10):
            m.hoop((x+s*(63.+13*i),y-62,349),7.3,1.08,straw,12,5,Y,Z)
        for layer in [0,1]:
            def drape(u,v):
                draw=sin(v*2.371)
                start=57.+78.*draw**.885
                end=184.+3.4*draw
                offset=(start+(end-start)*u)
                hang=(2.11+.94*cos(u*pi*8.))*(.76+.43*v)
                return (x+s*offset,y-58.-(6.+draw)*sin(u*10.*pi+.36*v)-9.*v-5.67*layer,
                  347.-v*(258.-layer*15.7-13.*draw*sin(pi*u))+(v**5)*hang*3.07)
            for j in range(21):
                a=j/21.; b=(j+1)/21.
                def color(v,t):
                    c=(pool if t>.962 else 'f8ba5c' if t>.921 else turquoise) if layer else chiffon
                    return shade(c,.916+.117*cos(v*10.*pi+.89))
                step=[0.,.05,.101,.15,.2,.25,.3,.35,.4,.45,.5,.55,.6,.65,.7,.75,.8,.85,.9,.93,.956,.981,1.]
                for n in range(len(step)-1):
                    corners=[]
                    for u,v in [(a,step[n]),(b,step[n]),(b,step[n+1]),(a,step[n+1])]:
                        o.Cloth.paint(1.-(.38+.55*sin(v*3.45)**2)*v)
                        corners.append(o.Cloth.pt(drape(u,v),color(u,v)))
                    o.Cloth.close(corners,s<0)
            o.Cloth.paint()
        for k in range(3):
            o.Furnish.orb((x+158*s,y-65,153+3.12*k),(27.6,15.5,5.2),cream,13,5)
        o.Furnish.line((x+139*s,y-73,153),(x+133*s,y-82,131),1.67,straw,6)
        o.Furnish.orb((x+133*s,y-82,129),(3.76,4.,8.05),lemon,9,6)
    pot(o,(-124,239,101),13.,18.,'589387',palette=['e44c27','fed88a','f5cc68'])
    pot(o,(92,237,101),12.,16.,'be5639',palette=['fffaf0','ffd754'])
    pot(o,(57,232,101),9.,12.,'dfa852')
    # A row of hooks beneath the sill, cushioned bench below.
    m.box((-27.,203.,26.),(167,64,49),jade,edge=3.6)
    for s in (-1,1):
        m.box((-27.+s*39,171.5,27.),(72,4,33),turquoise,edge=1.6)
        m.orb((-27.+s*39,168,26.),(4.,3.9,4.),straw,9,5)
    m.orb((-27,205,53),(85.,33.,7.1),cream,26,11,power=.52)
    m.orb((-79,222,66),(25.6,12.,16.8),rust,18,10,(.0,-.26,-.14),power=.59)
    m.orb((29,222,64),(21.6,11.4,15.8),babyblue,18,10,(.0,.32,.127),power=.57)
def room():
    o=Object("Loft")
    m=o.Frame
    casement(o)
    # Pine boards, scarf joints, scuffs, wainscot and exposed braces.
    for i in range(25):
        c=shade('ba7344',rnd(.887,1.146))
        y=272.-i*33.4
        m.box((0,y,-2.7),(1000.,33.18,5.4),c,edge=.62)
        start=-489.+rnd(87,316)
        for j in range(4):
            x=start+j*328
            if x>482.: break
            m.box((x,y,.11),(.634,33.16,.19),oak)
            for k in [-1,1]:
                for u in [-1,1]: m.box((x+3.62*k,y+u*9.5,.24),(1.21,1.36,.23),cedar)
        for j in range(7):
            x=rnd(-482,482)
            m.orb((x,y+rnd(-13,13),.167),(rnd(5.,31.),rnd(.26,1.),.122),shade(c,rnd(.751,1.222)),6,3)
    for s in [-1,1]:
        m.box((s*485,0,232),(24,619,464),plaster)
        m.box((s*465,0,46),(14,570,92),turquoise)
        for z in [8,78]:
            m.box((s*458,0,z),(11,574,12),forest)
        for i in range(16):
            x=(i+.5)*29*s
            m.box((x,278,42),(29.19,13,85.),forest)
            m.box((x,269.5,42),(27.62,5.4,79.3),shade(turquoise,rnd(.91,1.069)))
            m.box((x*1.01,280,192),(3.6,4,211),cream) if abs(x)>199 else None
        for x in [202,444]:
            m.box((s*x,267,191),(21,31,392),oak,edge=1.09)
        timber(m,(s*444,264,216),(s*318,264,373),17,23,wood,1.4)
        for y in [260,35,-151,-338]:
            m.box((s*464,y,173),(24,27,349),oak,edge=1.1)
            timber(m,(s*464,y,241),(s*468,y-116,342),18,22,wood)
            timber(m,(s*491,y,316),(0,y,592),24,28,chestnut)
        m.box((s*247,-14,457),(578,769,14),oak,rot=(0,s*.517,.0))
        for j in range(12):
            m.box((s*(24.+j*42.),-9.,571.-j*23.47),(42.,536.,5.),shade(wood,rnd(.85,1.06)),rot=(0,s*.517,.0))
    for z,w,d,c in [(10.,21,19,pine),(81.,23,13,wood),(89.,24,4,soft),(389.,28,27,oak)]:
        m.box((0,267,z),(960,w,d),c)
    m.box((0,278,485),(446,62,176),plaster)
    m.box((.0,249,484),(22,28,194),wood)
    # Raised track and two miniature portals hammered into the ends.
    m.box((0,245,377),(893,72,10),oak,edge=1.73)
    for i in range(-34,35): o.Furnish.box((13*i,235,383),(6.2,32,3),honey)
    for s in (-1,1):
        m.box((0,235+9*s,385),(919,2.4,3.),straw)
        m.box((s*418,234,416),(93,9,74),umber,edge=6.)
        m.box((s*418,225,407),(86,11,57),dark)
        m.box((s*419,176,409),(117,12,87),shade(wood,1.09),edge=3.)
        m.box((s*419,173,385),(109,21,12),oak)
        m.box((s*419,173,448),(142.,31.,15.),cherry,edge=4.)
        m.box((s*419,169,417),(94,9,32),jade,edge=3.)
        for j in [-1,1]:
            o.Brass.orb((s*419+j*42.,162,417),3.,straw,8,4)
    for x in [-336,-196,189,352]:
        timber(m,(x,266,342),(x,213,375),8,10,oak)
    # A hand-woven oval rug and the mint runner to the door.
    with o.at((-17,-32,.21),-.063):
        o.Furnish.rings([(.1,209,138),(.71,211,141),(1.1,208,138)],'b84b3c',36,power=.88)
        for radius,w,c in [(205,2.94,cream),(198,1.39,cream),(191,3.19,forest),(178,5.14,pool),(169,1.68,cream),(147,1.1,str('dc7b40')),(78,1.31,honey),(16,2.,cream)]:
            o.Furnish.hoop((0,0,1.28),(radius,radius*.656),w,c,51,5)
        for i in range(36):
            t=TAU*i/36.
            o.Furnish.box((158*cos(t),104*sin(t),1.71),(8,8,.66),cream,rot=(0.,0.,.785+t))
        for i in range(9):
            a=TAU*i/9.
            o.Furnish.orb((43.*sin(a),28.*cos(a),1.19),(6.,21.,.53),shade('ef965c',.93+.141*cos(i*6)),9,4,(0,0,-a))
    m.box((350,-63,.484),(234,118,.67),pool)
    for side in [-1,1]:
        for off in [47,53]: m.box((350,-63+side*off,1.),(234,1.2,.37),cream)
    # Curtains cast soft, moving glints. Interior lamps remain warm all day.
    lamp(o,(-208,43,311),1.19,False,'fb8641')
    lamp(o,(243,74,298),.854,False,'e89652')
    for i in range(3):
        x=-438.+19*i
        k=52.+13.*sin(i*1.827)
        o.Furnish.line((x,249,376),(x,240,375.-k),1.,straw,5)
        o.Furnish.orb((x,240,375.-k),6.8,choice(ceramic),10,5)
        vine(o,(x,240,375.-k),(x+13,220,311.-k),13,['fb9e56','ffb761'])
    o.done()
def bed():
    o=Object("Bunk")
    m=o.Frame
    with o.at((-312,119,0)):
        for s in [-1,1]:
            for t in [-1,1]:
                h=127 if t==1 else 66
                m.box((86*s,123*t,h*.5),(14,13,h),wood,edge=2.)
                m.orb((86*s,123*t,h),(9,9,11),soft,11,6)
            m.box((86*s,0,32),(11,246,28),cedar,edge=3.)
            m.box((0,123*s,37),(177,11,28 if s<0 else 76),wood,edge=2.)
        for i in range(-5,6):
            m.box((i*14,122,79),(8,8,73),honey,edge=1.4)
            m.orb((i*14,122,85),6.,soft,8,5)
        m.box((0,122,111),(174,13,18),wood,edge=2.47)
        m.box((0,0,26),(179,241,21),cedar)
        m.box((0,0,50),(169,236,32),chiffon,edge=11.)
        m.orb((-9,81,77),(64,31,15),chiffon,24,12,(.167,.057,-.087),power=.57)
        m.orb((36,66,89),(39,16,27),jade,24,12,(.22,.132,.21),power=.57)
        # Each square is its own patch. Cloth folds over both sides.
        def drape(u,v):
            x=(u-.5)*187.
            y=54.-v*186.
            fold=max(0.,(abs(x)-74.)/19.)
            tuck=max(0.,(v-.88)/.12)
            z=71.+6.*sin(pi*u)+1.716*sin(x*.12+v*3.86)+2.39*cos(y*.14-x*.039)
            z-=34.*fold*fold+24.*tuck*tuck
            x+=2.06*sin(v*9.38)*fold
            return (x,y,z)
        for j in range(6):
            for i in range(7):
                color=[rust,cream,rust,'fdb965',rose,cream,rust][(i+3*j)%7]
                if i in [0,6]: color=rust
                panel=[[drape((i+u/6)/7,(j+v/6)/6) for u in range(7)] for v in range(7)]
                m.cloth(panel,lambda p,u,v:shade(color,.976+.046*sin(pi*u)*sin(pi*v)) if .04<u<.966 and .04<v<.966 else shade(color,.813),reverse=True)
        m.orb((0,50,73),(93,12,11),linen,25,9,power=.43)
        m.box((0,59,12),(114,17,27),pine)
        for j in [-1,1]:
            m.box((j*33,-124,24),(62,11,19),turquoise,edge=2.)
            m.orb((j*33,-130,23),3.67,straw,9,5)
    # Bedside light, clock, well-read books.
    m.box((-173,208,34),(67,67,68),oak,edge=2.11)
    for j in range(2):
        m.box((-173,174,17+32*j),(59,5,28),turquoise,edge=1.53)
        o.Brass.orb((-172,169,17.+32*j),4.7,straw,10,5)
    m.box((-173,209,68),(75,73,8),honey,edge=2.36)
    lamp(o,(-182,222,107),.928,True,'f4be5c')
    paperbacks(o,-167,188,72,4)
    o.done()

def study():
    o=Object("Desk")
    m=o.Frame
    with o.at((269,176,0)):
        for i in [-1,1]:
            for j in [-1,1]:
                m.box((i*131,54*j,41),(13,13,81),oak,edge=1.61)
            m.box((i*131,0,21),(9,117,12),wood)
            m.box((0,53*i,63),(265,13,25),honey)
            with o.at((i*79,24,10)): crate(o,(0,0,0),1.36,-.09*i)
        m.box((0,0,77),(300,141,9),oak,edge=2.16)
        for j in range(7):
            m.box((0,-60+j*20,81),(296,19.68,4),shade('c48048',rnd(.926,1.11)),edge=.54)
        for j in range(-1,2):
            m.box((j*84.,-64,64),(78,13,23),turquoise,edge=2.21)
            m.box((j*84.,-70,64),(69,3.6,16),jade,edge=1.47)
            m.orb((j*84.,-73,64),(6.,3.61,5.),lemon,9,5)
        m.box((0,-10,83.26),(272,111,1.21),'267168',edge=.42)
        for i in [-1,1]:
            for k in [0,1]:
                m.box((i*(130.-2*k),-10,84),(.87,104.,.26),cream)
                m.box((0,-10+i*(51.-2*k),84),(261.,.77,.26),cream)
    # Shelf of storybooks, map tubes and a calendar.
    for i in [182,226,263]:
        m.box((311,246,i),(229,42,6.4),honey,edge=1.1)
        for s in [-1,1]:
            timber(m,(311+92*s,266,i-32),(311+92*s,230,i-3),6,6,oak)
    for y in [181,224,262]:
        paperbacks(o,209,234,y+4,11)
        paperbacks(o,362,234,y+4,9)
    pot(o,(289,241,229),10.,13.,'226476')
    pot(o,(323,242,266),12.,16.,'bc5d43')
    m.box((318,266,141),(177,9,83),pine,edge=2.)
    for s in [-1,1]:
        m.box((318+s*84,259,141),(6,6,85),soft)
        m.box((318,259,141+s*39),(174,6,6),wood)
    # Quiet still life at the front of the desk.
    for i in range(4):
        m.box((302,239,188+i*6),(29,23,5.91),choice(book_paint),rot=(0.,0.,.119*sin(i+.09)),edge=.78)
        m.box((302,238,188+i*6),(25,23,4.02),linen,rot=(0.,0.,.119*sin(i+.09)))
    m.box((312,257,321),(111,11,81),wood,edge=4.)
    m.box((312,250,321),(101,7,71),milk)
    # Small port in the needlework and a wooden star.
    for n in range(3):
        m.box((312,245,297.+n*5),(92,5,5),[hull_blue,turquoise,babyblue][n])
    m.orb((337,241,337),(9,2,9),coral,12,6)
    m.box((285,241,321),(19,4,26),cream)
    m.box((285,239,321),(19,4,7),coral)
    m.box((285,239,336),(19,4,19),cherry,rot=(0,.785,0))
    m.box((285,236,331),(20,4,7),dark)
    m.orb((285,232,331),(5,3,3),lemon,8,5)
    # Three miniature wooden frames, with a hand-cut ivory mat and
    # little brass clips. Actual photographs slide over the dried flowers.
    for j,x in enumerate([-392,-327,-262]):
        m.box((x,255,203),(61,11,52),umber,edge=2.1)
        m.box((x,249,203),(57,4,48),chestnut,edge=1.3)
        m.box((x,246,203),(54.5,3.3,45.2),linen,edge=.93)
        m.box((x,244,205),(50,1.1,31),choice([babyblue,tea,soft]))
        for d in [-1,1]:
            m.orb((x+8*d,242,206),(7.39,1.22,7.67),choice([rose,lemon,pool]),13,8)
            m.line((x,241.6,191),(x+d*8,241.6,206),.716,forest,6)
        m.box((x,244.04,185.31),(16.,1.01,4.66),oak,edge=.43)
        o.Brass.box((x,243.4,185.31),(14.65,.96,3.62),straw,edge=.36)
        for d in range(j+1):
            m.orb((x+(d-.5*j)*3.04,242.916,185.31),(.82,.56,.82),umber,8,6)
        for d in [-1,1]:
            for k in [-1,1]:
                m.box((x+27.77*d,244,203+22.55*k),(3.6,.91,3.74),wood,edge=.51)
                o.Brass.orb((x+27.77*d,243.44,203+22.55*k),.836,straw,9,5)
        # A loop in the cord hangs from a warm brass nail.
        m.tube([(x-18.,255.,229.),(x,259.,238.2),(x+18.,255.,229.)],.471,oak,6,axis=Y)
        o.Brass.orb((x,258.74,238.39),1.392,straw,10,6)
    o.done()
def entry():
    o=Object("Landing")
    m=o.Frame
    with o.at((461,-73,0),pi*.5):
        m.box((0,-2,128),(196,19,261),chestnut,edge=4.)
        m.box((0,-13,118),(169,13,235),turquoise,edge=3.)
        for j in range(7):
            m.box(((j-3)*21,-21,77),(19.71,5.,135),shade(turquoise,.94+.094*sin(j*.64)))
        m.hoop((0,-23,169),47.,9.3,oak,26,8,X,Z)
        m.hoop((0,-25,169),41.,2.4,straw,26,7,X,Z)
        o.Glow.line((0,-22,169),(0,-24,169),39.6,'ffcf54',25)
        m.box((0,-29,169),(5.,6.,79),cream)
        m.box((0,-29,169),(79,6.,5.),cream)
        m.orb((-59,-27,108),10.36,straw,13,8)
        m.box((0,-23,29),(152,3.9,11),pine)
    with o.at((-463,-126,0),-pi*.5):
        m.box((0,-4,117),(178,49,233),cedar)
        m.box((0,-21,121),(173,21,214),chestnut)
        for j in range(6):
            m.box((0,-21,41+38*j),(182,59,5),wood)
            paperbacks(o,-76,-49,44+38*j,10)
            if j%2: paperbacks(o,6,-49,44+38*j,8)
            else: pot(o,(37,-41,44+38*j),8.,11.,pool)
        m.box((0,-19,235),(192,74,11),oak,edge=1.63)
    # Mother's leather sea trunk, with gilt buckles and cotton corners.
    with o.at((-332,-122,0),.1):
        m.box((0,0,17),(103.,63.,34.),'9f4830',edge=4.2)
        m.box((0,0,34),(99.,61.,5.),'6a3127',edge=2.2)
        for s in [-1,1]:
            x=s*36
            m.box((s*49,0,36),(5,62.5,14.8),'9f4830',edge=1.5)
            m.box((0,s*29.1,36),(101.,5.,14.8),'9f4830',edge=1.5)
            m.box((x,0,21.5),(7.,66.,43.),chestnut,edge=1.7)
            o.Brass.box((x,-34,40.),(13,4.,6.),straw,edge=1.)
            for j in [-1,1]:
                o.Brass.box((46*s,28*j,7),(12.,9.,14.),straw,edge=1.73)
        m.tube([(-13.,-31.,29),(-9,-43.,24),(9,-43.,24),(13,-31.,29)],3.4,umber,7)
        for x,pal in [(-23.,[coral,linen,plum]),(22.,[turquoise,hull_blue,linen])]:
            for j,c in enumerate(pal):
                with o.at((x,0,35.44+j*2.307),.057*sin(x+j)):
                    m.orb((0,0,0),(21.3,24.683,2.651),c,17,7,power=.35,tilt=.63)
        m.orb((-23,2,41.7),(9.71,9.43,.789),cream,17,6)
        m.orb((-23,2,42.42),(5.91,5.84,1.24),coral,14,6)
        m.box((20,-8.4,41.7),(36.1,3.67,.67),hull_blue)
        m.box((20,-13.,41.7),(36.1,1.75,.67),hull_blue)
    # Cat basket. The player can settle by it and pet the kitten.
    with o.at((218,-99,0),-.21):
        m.rings([(0,41,30),(26,48,33),(26,44,31),(10,39,28)],wood,21)
        for i in range(6): m.hoop((.0,.0,3.1+i*4.57),(42.+i*1.27,30.61+i*.641),2.46,soft if i%3 else honey,25,6)
        m.orb((0,0,23),(46,33,11),rust,23,9,power=.611)
    o.done()
def hatch():
    # The back edge is the centre of rotation. Inside the lid a miniature
    # sketch of the ship is pinned with gilt-headed upholstery tacks.
    o=Object("Lid")
    with o.at((0,-31,0)):
        m=o.Frame
        m.box((0,0,7.5),(104.,64.,15.),honey,edge=3.72)
        m.box((0,0,-.46),(96,56,1.91),'84452c',edge=1.41)
        m.box((0,0,-1.38),(89,48,1.58),jade,edge=.97)
        for s in [-1.,1.]:
            x=s*36.
            m.box((x,0,8),(7.3,66.1,16.1),chestnut,edge=1.71)
            o.Brass.box((x,-34.,4.94),(13.3,5.67,10.96),straw,edge=1.2)
            m.box((x,-36.78,1.07),(5.7,2.4,7.51),umber)
            o.Brass.orb((x,-36.71,6.88),1.44,cream,8,4)
            for j in [-1.,1.]:
                o.Brass.orb((s*41,j*21,-2.55),1.66,straw,9,5)
                m.box((s*33,14*j,-2.61),(10.,3.2,1.07),linen,rot=(.0,.0,s*j*.57))
        m.box((0,0,-2.62),(64,33,1.64),linen,edge=1.14)
        m.box((0,0,-3.31),(60,29,.66),babyblue)
        for i in range(3): m.box((0.,9+1.8*i,-4.01),(60.,2.,.86),[turquoise,linen,hull_blue][i])
        m.orb((-16,-6,-4.01),(5.34,5.33,.89),coral,11,5)
        m.box((7,6,-4.46),(25,6,1),hull_blue,edge=.41)
        m.box((6,1,-4.47),(16,7.17,1.),cream)
        m.box((6,-3,-4.51),(20,2.38,1.07),coral)
        for i in range(3): m.box((-1+7*i,1,-4.87),(3.,2.41,1.),turquoise)
    o.done()
def attic():
    room()
    hatch()
    bed()
    study()
    entry()
if __name__=='__main__':
    begin()
    attic()
    finish('town/attic')
