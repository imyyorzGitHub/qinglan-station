"""Moving scenery, characters and the miniature night harbour for the box."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from magiclantern import *

leaf='1c4858'
ice='8aebee'
pool='5596b0'
depth='132b4b'
ink='171f3d'
forest='33746e'
skyblue='6297b1'
sun='ffec8c'
ringlight='ffe298'
plum='72364c'

def tree(o,x,y,z,h,lit):
    m=o.Card
    m.line((x,y,z),(x,y,z+.76*h),h*.046,umber,6)
    for j in range(3):
        low=.173+.203*j
        w=h*(.268-.049*j)
        m.rings([(z+low*h,w,w*.584,x,y),(z+h*(low+.441),.042,.042,x,y)],
                pigment(lit,'7cc5ae',j*.111),8)

def paper_house(o,x,y,z,width,h,col,roof,tall=False):
    m=o.Card
    w=width
    d=.247*w
    m.box((x,y,z+h*.5),(w,2*d,h),col,edge=.17)
    for s in [-1,1]:
        t=-sin(s*.974)*.668
        m.box((x+.295*s*w,y,z+h+.139*w),(.728*w,2.421*d,.108*w),roof,
              rot=(0.,-t,0.),edge=.053)
        m.line((x+s*.583*w,y-d*1.199,z+h-.031*w),(x,y-d*1.199,z+h+.321*w),.034*w,polish,6)
    m.close([m.pt(pos,col) for pos in [(x-w*.5,y-d,z+h),(x+w*.5,y-d,z+h),(x,y-d,z+h+.311*w)]])
    m.box((x+.292*w,y+.43*d,z+h+.301*w),(.119*w,.136*w,.386*w),pigment(garnet,col,.431),edge=.097)
    for a in [-1.,1.]:
        for b in range(2 if tall else 1):
            u=x+w*.254*a
            v=y-d-.154
            q=z+h*(.51 if not tall else .282+.428*b)
            m.box((u,v,q),(.245*w,.259,.39*w),deep)
            o.Wax.box((u,v-.142,q),(.171*w,.043,.281*w),sun)
            m.box((u,v-.174,q+.03*w),(.183*w,.039,.032*w),roof)
    o.Wax.orb((x,y-1.118*d,z+h+.143*w),.072*w,candle,8,5)

def scenery():
    o=Object("IslandScreen")
    m=o.Card
    # Frame return. Keep the folds of the mountains visible from the
    # side. The actors can pause in profile even at the edge of the box.
    for side in [-1.,1.]:
        for j in range(4):
            x=FRAME+side*(76.821-.667*j)
            y=26.-10.722*j
            tone=pigment(indigo,forest,(3.-j)/4.)
            high=37.816+7.263*cos(.976*j+side*.346)
            with o.at((x,y,93.),side*.697):
                tree(o,.0,.0,.0,high,tone)
                tree(o,4.256,-1.19,.0,high*.773,leaf)
                m.line((-.3,.0,.0),(-.241,.0,38.412),.47,deep,6)
                for k in range(4):
                    v=V((-1.-k*.32,-.54,22.12+k*3.072))
                    burst(o.Wax,v,.766,polish,4)
    # A series of foothills, painted darker at the bottom.
    for k in range(3):
        y=30.42-.787*k
        low=[]
        high=[]
        tone=['54719a','39597d','264769'][k]
        for i in range(73):
            f=i/72.
            x=FRAME+(f-.5)*158.2
            h=122.-5.57*k+3.661*sin(18.1*f+1.311*k)+2.177*cos(53.17*f-.718*k)+.427*cos(89.*f)
            h+=4.6*cos(6.281*f)
            low.append(m.pt((x,y,94.1),indigo))
            high.append(m.pt((x,y-.312,h),tone))
        m.bridge(low,high,False)
    for k in range(29):
        x=FRAME-73.+5.217*k
        y=25.41-.82*sin(k*.83)
        z=104.31+2.554*cos(k*.669)
        if k%3==0:
            tree(o,x,y,z,8.38+2.66*cos(k),forest if k%2 else leaf)
        else:
            a=6.572+.883*cos(k*2.49)
            t=5.212+3.7*abs(sin(k*4.311))
            b=[skyblue,'63517b','746595','945569','3a7b8a'][k%5]
            paper_house(o,x,y,z,a,t,b,pigment(plum,ink,.36*cos(k)+.32),t>8.)
    for k in range(14):
        x=FRAME-72.+11.*k
        n=k%3
        t=10.22+3.77*sin(1.+k*5.124)
        if n==1:tree(o,x,19.3,97.8,t,leaf)
        else:paper_house(o,x,19.3,99.478,8.447,t,['729aa7','633354','645782'][n],garnet,t>9.)
    # Little folds of foam around the painted shoreline.
    for j in range(43):
        x=FRAME-74.+3.513*j
        h=1.923+.911*sin(x*1.91)
        m.orb((x,16.,98.123),(3.291,1.779,h),pigment(depth,water,.47+.37*cos(j*2.)),8,6)
    # Gilded constellation on fine wire. The whole chain hangs in front
    # of the cyclorama, with a few reflective pins on the star points.
    for a in [(-86.,144.,1.),(-62.,155.5,.72),(-20.,157.,1.27),(6.,147.3,1.),(33.,151.,.62)]:
        x,z,r=a
        o.Brass.line((x,25.1,172.6),(x,25.1,z+1.38*r),.123,rope,6)
        ring(o.Brass,(x,25.1,z),2.442*r,.148,polish,21,5)
        burst(o.Wax,(x,25.1,z),2.141*r,candle,5,.33*x)
    crescent(o.Wax,(-73.64,27.31,147.63),9.824,ivory)
    burst(o.Wax,(-70.,26.74,146.46),3.78,sun,5,.073)
    o.done()

def cloudbanks():
    # Small cloud flurries on runners. The colour falls away towards
    # the lower edge so the brass contour can catch a grazing light.
    for i in range(3):
        o=Object("Cumulus"+str(i))
        m=o.Card
        line=[]
        for j in range(24):
            f=j/23.
            x=24.*(f-.5)
            h=1.74+1.564*sin(pi*f)+2.364*sin(2.92*pi*f)**2
            line.append((x,.0,h))
        m.close([m.pt(p,'96c4c3') for p in line+[(12.,0.,1.03),(-12.,0.,1.03)]])
        m.tube(line,.24,cream,6,axis=Y)
        m.line((-12.,.0,1.03),(12.,.0,1.03),.186,ice,6)
        for k in range(i+1):
            x=7.2*cos(k*2.43-i)
            m.line((x-3.,.0,-1.327*k),(x+3.,.0,-1.327*k),.434,cloud,7)
        o.done()
    # Three bands at staggered depths. A little overlap at the ends is
    # hidden by the pillars, so the spool really can turn without end.
    for band in range(3):
        o=Object("Wavetop"+str(band))
        m=o.Ribbon
        width=13.1667
        count=12
        route=[]
        for j in range(count):
            x=width*(j-count*.5)
            a=2.384+band*.674
            for i in range(12):
                f=i/12.
                h=a*(.5+.5*sin(f*TAU))
                route.append((x+width*f,.0,4.1+h))
        route.append((width*count*.5,.0,4.1+a*.5))
        hue=['62b2bf','157189','114269'][band]
        high=[m.pt(p,hue) for p in route]
        low=[m.pt((p[0],.0,-.989),pigment(hue,depth,.63)) for p in route]
        m.bridge(low,high,False)
        m.tube(route,.253,ice if band!=1 else sun,6,axis=Y)
        for j in range(count):
            x=width*(j-count*.5)
            p=V((x+width*.253,-.145,4.1+a))
            m.orb(p,(1.741,.332,.521),cream,10,4)
            m.line((x+3.2,-.11,2.43),(x+8.74,-.11,2.43),.192,ice if band==1 else pool,5)
            m.orb((x+9.4,-.113,2.43),.224,ice,6,4)
        o.done()

def wheels():
    # The lamp itself has an empty oil niche. Change the paper colour
    # and the length of the wick in the engine rather than swapping mesh.
    o=Object("Whitepoint")
    m=o.Card; w=o.Wax
    for j in range(9):
        a=TAU*j/9
        m.orb((cos(a)*7.71,sin(a)*6.1,2.57),(3.43,3.286,3.12+.54*cos(a*2)),leaf,8,5)
    m.rings([(.0,7.11,7.11),(5.1,7.32,7.32),(30.,4.47,4.47)],ivory,16)
    for k in range(2):
        z=7.77+11.437*k
        r=7.017-.11*(z-7.77)
        m.rings([(z,r,r),(z+5.436,r-.535,r-.535)],rose,16)
    for z,r,c in [(29.,5.,garnet),(29.82,6.124,brass),(31.,6.112,teal),(31.71,5.,metal),
                  (37.,4.54,metal),(37.88,5.82,brass),(38.71,5.37,rose)]:
        m.line((.0,.0,z-.59),(.0,.0,z+.59),r,c,16)
    w.line((.0,.0,31.91),(.0,.0,36.982),4.18,candle,16)
    m.rings([(38.,5.24,5.24),(41.922,.86,.86),(45.07,.46,.46)],garnet,16)
    for j in range(8):
        t=j*TAU/8
        x=4.216*sin(t);y=4.216*cos(t)
        m.line((x,y,31.27),(x,y,38.19),.267,metal,6)
        m.line((1.317*x,1.317*y,30.),(1.317*x,1.317*y,33.67),.16,deep,6)
    m.hoop((0.,0.,33.67),5.624,.171,deep)
    burst(w,(.0,.0,44.717),2.66,polish,4)
    for j in range(3):
        z=9.21+6.63*j
        y=-7.39+.115*(z-4.)
        w.box((.017,y,z),(1.767,.451,2.663),candle,edge=.162)
    o.done()
    o=Object("Cloudmill")
    m=o.Card
    m.rings([(.0,8.74,8.74),(4.63,8.71,8.71),(24.,4.63,4.63),(26.,1.62,1.62)],'d49068',12)
    m.rings([(20.,6.74,6.74),(21.,6.74,6.74),(30.65,.06,.06)],deep,12)
    m.tube([(.0,.0,28.),(.0,.0,33.)],.377,brass,6)
    m.close([m.pt(p,rose) for p in [(0.,.0,33.),(5.,.0,31.7),(.0,.0,30.4)]])
    for s in [-1.,1.]:o.Wax.box((s*3.16,-6.14,10.),(1.743,1.713,3.051),ivory)
    o.done()
    o=Object("Turnstile")
    m=o.Card
    for j in range(4):
        with o.at((.0,.0,.0),(.0,TAU*j/4.,.0)):
            m.line((.0,.0,.0),(.0,.0,12.154),.311,cedar,6)
            m.box((1.634,.0,8.163),(3.279,.531,7.614),ivory,edge=.141)
            for i in range(5):m.box((1.61,-.311,4.471+i*1.826),(3.181,.089,.119),metal)
            m.box((1.627,-.29,8.111),(.183,.177,7.501),brass)
    disc(m,O,1.783,1.432,garnet,13)
    m.orb((.0,-.793,.0),1.177,polish)
    o.done()
    o=Object("BellTender")
    m=o.Card
    hull=[(-4.667,7.29,3.67),(-3.7,11.184,4.177),(-.52,14.26,4.826),(.0,14.43,4.918)]
    for i,(col,r,z) in enumerate([(teal,1.,.0),(brass,1.02,.26),(ruby,1.01,.351)]):
        if i==0:m.rings(hull,col,28,power=.773)
        else:
            x=14.431*r; y=4.921*r
            m.rings([(z-1.374+.594*i,x,y),(z+.452*i,x,y)],col,28,power=.773)
    m.box((1.,.0,1.214),(20.778,8.221,1.164),honey,edge=.364)
    m.box((5.61,-.24,4.77),(7.411,5.631,6.329),teal,edge=.61)
    for j in [-1.,1.]:
        o.Wax.box((5.61+j*1.81,-3.071,6.1),(2.83,.32,2.341),sun)
    m.box((5.61,-.24,8.088),(8.711,6.82,1.311),ivory,edge=.48)
    m.line((7.915,.0,8.1),(7.915,.0,12.),1.526,rose,13)
    m.line((7.915,.0,11.1),(7.915,.0,12.735),1.873,deep,13)
    # The brass tiller doubles as the ticket drum on the last reel.
    ring(m,(-9.846,-3.267,2.01),2.451,.473,brass,18,6)
    for i in range(7):
        disc(o.Wax,(-8.1+i*2.583,-4.846,-1.11),.49,.335,polish,9)
    o.done()
    o=Object("StarPennant")
    m=o.Card
    m.line((.0,.0,-2.),(.0,.0,14.),.246,brass)
    m.box((6.486,.0,9.71),(12.92,.523,8.416),rose,edge=.151)
    ring(m,(6.541,-.413,9.67),2.935,.327,cream,24)
    burst(o.Wax,(6.541,-.684,9.67),2.39,polish,5,.164)
    o.done()
    o=Object("ToyPuff")
    o.Wax.orb(O,(1.36,1.,1.322),ivory,9,5)
    o.done()
    o=Object("ReefGull")
    m=o.Card
    m.orb(O,(1.319,1.,.674),ivory,10,5)
    m.orb((-1.,-.112,.612),.674,ivory,8,5)
    m.orb((-1.343,-.713,.731),.111,deep,6,4)
    m.tube([(-1.251,-.113,.381),(-2.63,-.149,.192)],[.422,.081],brass,6)
    for side in [-1.,1.]:
        m.tube([(.0,.0,.0),(.64,side*1.423,.717),(.962,side*3.174,1.741),(1.126,side*4.872,.782)],
               [.522,.614,.517,.083],milk,6,res=3,ratio=.441)
    o.done()

def players():
    o=Object("PocketGirl")
    m=o.Card
    face='ffbf89'
    for s in [-1.,1.]:
        m.line((s*.791,.0,1.),(s*.791,.0,4.781),.531,face,9)
        m.orb((s*.789,-.184,.761),(.724,.943,.816),chestnut,10,6)
        m.orb((s*1.91,-.08,6.311),(.827,1.031,1.211),ivory,9,6)
        m.line((s*1.861,.0,6.962),(s*2.648,-.211,5.134),.417,face,9)
        m.orb((s*2.648,-.211,5.134),.483,face,9,5)
    m.rings([(2.861,2.414,1.911),(5.3,1.897,1.447),(6.69,1.458,1.411),(7.181,1.061,.911)],'31618d',16)
    m.box((.0,1.767,5.31),(3.267,1.621,3.047),honey,edge=.621)
    m.hoop((.0,1.671,5.92),(1.493,.873),.154,brass)
    m.hoop((.0,.0,6.786),(1.564,1.492),.383,ruby)
    m.tube([(.0,-1.533,6.88),(.192,-1.612,6.44),(-.649,-1.782,5.382)],[.372,.473,.212],rose,7)
    for i in range(2):
        m.line((-.911+i*1.822,-1.11,6.992),(-.863+i*1.726,-1.331,5.442),.231,brass,7)
        m.orb((-.863+i*1.726,-1.344,5.421),.193,lemon,8,5)
    m.orb((.0,.31,8.621),(2.791,2.237,2.575),umber,16,9)
    m.orb((.0,-.927,8.982),(2.347,1.747,2.21),face,16,9)
    for i in range(7):
        x=(i-3)*.732
        m.orb((x,-2.097+.142*x*x,10.387+.131*sin(i*2.43)+.037*x*x),(.571,.464,.874),chestnut,8,6,rot=(.0,.266,.0))
    for s in [-1.,1.]:
        m.orb((s*.924,-2.536,8.986),(.235,.159,.33),ink,9,6)
        m.orb((s*.924-.063,-2.663,9.117),.081,ivory,6,4)
        m.orb((s*1.379,-2.312,8.59),(.417,.111,.211),'ec805e',9,5)
        m.orb((s*2.349,-.978,8.8),(.441,.552,1.68),chestnut,9,6,rot=(.0,s*.122,.0))
    m.tube([(-.46,-2.512,8.283),(.0,-2.537,8.147),(.46,-2.512,8.283)],.108,rose,7,3)
    m.rings([(10.788,4.61,4.),(11.127,4.714,4.11),(11.336,2.793,2.741),(12.466,2.422,2.361),(13.21,1.333,1.24),(13.419,.31,.37)],'eda848',24)
    m.line((.0,.0,11.433),(.0,.0,12.041),2.786,ruby,24)
    flower(m,(-1.924,-2.143,11.867),.683,milk,lemon,6)
    o.done()
    o=Object("PocketCat")
    m=o.Card
    orange='de7b27'
    for x in [-.831,.831]:
        for y in [-1.11,1.07]:
            m.orb((x,y,.896),(.472,.541,.873),milk,8,5)
    m.orb((.0,.0,1.941),(1.371,2.331,1.489),orange,14,8)
    m.orb((.0,-1.489,2.863),(1.761,1.43,1.394),orange,14,8)
    for x in [-1.,1.]:
        m.rings([(3.487,.716,.59,x*1.141,-1.537),(5.031,.021,.021,x*1.341,-1.522)],orange,8)
        m.orb((x*.716,-2.801,3.092),.211,ink,8,5)
        m.orb((x*.365,-2.838,2.532),(.494,.321,.424),ivory,9,5)
    m.orb((.0,-3.223,2.788),.174,rose,8,5)
    m.hoop((.0,-1.342,1.619),(1.286,1.131),.184,teal)
    o.Wax.orb((.0,-2.416,1.43),.353,brass)
    m.tube([(.0,1.447,1.917),(.961,2.611,2.962),(1.593,3.30,4.77),(1.41,3.121,5.39)],
           [.366,.391,.351,.271],orange,8,3)
    m.orb((1.41,3.121,5.39),.287,ivory,8,5)
    o.done()

def token():
    # A fare with two faces. The pressed paw can be exchanged for a seat.
    o=Object('PawFare')
    m=o.Brass; c=o.Card
    disc(m,(0.,0.,0.),6.04,.861,polish,36)
    for hand in [-1,1]:
        ring(m,(0.,hand*.427,0.),5.73,.411,brass)
        ring(m,(0.,hand*.581,0.),4.42,.158,polish)
        for k in range(22):
            t=pi*k/11.
            m.orb((5.1*sin(t),hand*.441,5.1*cos(t)),.213,ivory,7,4)
    disc(c,(.0,.449,.0),4.354,.256,teal)
    c.orb((.0,.641,-1.082),(2.087,.271,1.604),ivory,16,9)
    for x in (-1.5,-.5,.5,1.5):
        c.orb((x*1.511,.668,2.036-.491*x*x),(.649,.33,.911),
            ivory,11,8,rot=(.0,x*.365,.0))
    disc(m,(.0,-.481,.0),4.347,.235,copper)
    burst(m,(.0,-.609,.0),3.967,ivory,ratio=.48)
    o.done()
    o=Object('WindowHook')
    m=o.Brass
    m.box((.0,29.,.0),(4.32,2.47,14.13),metal,edge=.544)
    m.tube([(.0,28.,-4.43),(.0,18.65,-.12),(.0,8.28,-.17),(.0,.0,-.17)],
           1.022,brass,9,4)
    m.orb((.0,.0,.0),2.22,copper,12,7)
    m.line((.0,.0,.0),(.0,.0,-25.2),.237,polish,6)
    ring(m,(.0,.0,-24.911),1.539,.318,brass,16)
    for z in (-18.37,-5.43):
        m.orb((.0,.0,z),1.178,teal,9,6)
    burst(o.Wax,(.0,.0,-10.244),3.66,polish)
    o.done()

if __name__=='__main__':
    begin()
    scenery()
    cloudbanks()
    wheels()
    players()
    token()
    finish('props/windtheatre')
