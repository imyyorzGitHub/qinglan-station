"""The bakery's folding pad, thread, porcelain kitten and wax-paper clips.
The origin is the centre of the duck-cloth lining. Size in centimetres.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

geranium='dc482f'
lipstick='a93020'
persimmon='ef7d26'
porcelain='fff2d0'
shadow='944223'
pitch='392d2c'
amber='e09b32'
bright='ffdc71'
gold='cc7931'
oats='daac67'
pale='ffe1a0'
bread='cd8951'
cloth='49796f'
tea='305a58'
leaf='79a092'
strap='995331'

def compass(o):
    # A faded, eight-point compass printed directly on the fabric.
    m=o.Furnish
    c='74a292'
    m.paint(.92)
    for r,z,w in [(7.6,.064,.043),(8.169,.064,.092),(6.389,.07,.043)]:
        m.hoop((0,0,z),r,w,c,96,4)
    for k in range(48):
        a=TAU*k/48.
        if k%6:
            p=V((cos(a),sin(a),.0))
            m.line(p*7.107+Z*.074,p*(7.69 if k%2 else 7.498)+Z*.074,.037,c,4)
    for i in range(8):
        with o.at((0,0,.116),pi*.25*i):
            length=11.6 if not i%2 else 5.743
            for x in [-1,1]:
                a=m.pt((.0,.0,.0),tea)
                b=m.pt((1.693*x,1.416,.0),c if x==-1 else tea)
                tip=m.pt((0.,length,.0),leaf if x==-1 else tea)
                if x==1:m.face(a,b,tip)
                else:m.face(b,a,tip)

def board():
    o=Object('Threadboard')
    m=o.Held
    m.paint(.445)
    m.box((0,0,-1.663),(63.8,40.3,2.486),strap,edge=.97)
    m.box((0,0,-.745),(63.15,39.656,1.286),bread,edge=.531)
    m.box((0,0,-.25),(61.674,38.39,.389),shadow,edge=.18)
    m.box((0,0,-.123),(61.,37.71,.217),tea,edge=.102)
    for row in range(74):
        p=-18.25+.5*row
        color=pigment(cloth,leaf,rnd(.01,.111))
        m.box((0,p,.009),(59.97,.502,.056),color,
            paint=lambda q,norm:pigment(color,tea,.389*step(26,30,abs(q.x))+.24*step(15.7,19,abs(q.y))))
    compass(o)
    for side in [-1,1]:
        with o.at((0,0,0),pi if side<0 else 0):
            m.box((0,-19.166,-.18),(59.1,.689,.571),strap,edge=.11)
            m.box((-30.712,0,-.158),(.751,36.426,.697),strap,edge=.147)
            for i in range(52):
                x=-27.8+1.09*i+rnd(-.03,.03)
                m.line((x,-17.913,.048),(x+.598,-17.933,.051),.063,pale,5)
            for i in range(30):
                y=-16.5+i*1.111
                m.line((-29.247,y,.064),(-29.247,y+.688,.061),.058,pale,5)
            # Inlaid brass corners. A slot for a single screw.
            for s in [-1,1]:
                c=V((s*30.46,-18.816,.24))
                m.paint(.77)
                m.orb(c,(1.226,1.207,.264),amber,16,5)
                m.hoop(c+Z*.227,.676,.07,bright,18,6)
                a=V((.391,-.231,.0))
                m.line(c-a+Z*.25,c+a+Z*.25,.069,shadow,6)
                m.box((s*28.09,-19.143,.078),(4.62,.67,.174),gold,edge=.083)
                m.box((s*30.7,-16.692,.099),(.76,4.377,.242),gold,edge=.101)
    for j in range(8):
        with o.at((28.,12.21-3.58*j,.061)):
            m.orb((0,0,0),(.163,.163,.051),tea,8,4)
    o.done()

def spool(o):
    # A spool with unwinding scarlet thread, and three tailor's pins
    # left by the previous owner of the bakery.
    m=o.Held
    m.paint(.47)
    for z in [.11,5.24]:
        m.rings([(z,2.13,2.13),(z+.14,2.44,2.41),(z+.523,2.396,2.426),(z+.73,2.16,2.15)],oats,34,
            paint=lambda p,t,k:pigment(pale,strap,.6*step(.7,.126,k)))
    m.rings([(.712,1.771,1.771),(2.267,1.714,1.716),(3.984,1.888,1.881),(5.312,1.624,1.626)],lipstick,26)
    for i in range(30):
        z=.81+.152*i
        r=1.823+.177*sin(3.395*z*.446)+rnd(-.066,.059)
        m.hoop((.0,.0,z),r,.103,pigment('fd6030',lipstick,rnd(.0,.661)),28,5)
    m.hoop((.0,.0,5.99),1.41,.063,bread,27,5)
    m.rings([(5.88,.616,.616),(6.,.655,.655)],shadow,18)
    m.rings([(5.932,.478,.478),(6.031,.461,.461)],pitch,18)
    line=[(1.629,-.429,2.89),(2.721,-3.448,.711),(4.827,-4.027,.136),(6.682,-3.09,.127),(6.703,-1.34,.116),(5.64,-1.161,.13),(5.119,-2.524,.131),(7.219,-3.37,.102),(9.267,-1.8,.119),(11.34,-2.32,.121)]
    m.tube(line,.066,geranium,n=7,res=4)
    for i,tint in enumerate([geranium,'ffcd44',mint]):
        start=V((2.761+.853*i,1.09,.13))
        end=V((3.214+1.426*i,4.591-.472*i,.285))
        m.line(start,end,.049,'ebd790',5)
        m.orb(end,.335,tint,9,6,grad=lambda p,t,v:pigment(tint,'fff6ca',.26*step(.3,1.,v)))

def ceramic(o):
    # A calico cat curled over a book, made by the little girl on
    # the lighthouse beach. The underside is still bare red clay.
    m=o.Held
    m.paint(.566)
    m.box((.0,.0,.415),(9.17,6.394,.764),lipstick,edge=.316)
    m.box((.0,.0,.486),(9.09,6.249,.428),pale,edge=.161)
    m.box((.0,.0,.789),(9.163,6.394,.34),geranium,edge=.164)
    m.box((-3.864,0,.977),(.211,6.28,.037),gold)
    m.box((-.941,-3.426,.235),(.81,.748,.128),geranium)
    m.paint(.808)
    m.orb((.42,.16,1.23),(3.943,2.883,.411),'b6593b',17,6)
    m.orb((.52,.447,2.281),(3.674,2.385,1.582),porcelain,22,11,
       grad=lambda p,t,v:pigment(straw if p.x>2. else porcelain,shadow,.371*step(2.581,.737,p.z)))
    m.orb((.792,1.01,3.261),(1.117,1.377,.631),pitch,14,7)
    m.orb((2.433,.94,2.936),(1.271,1.236,.867),persimmon,14,7)
    m.orb((-2.,-.271,2.966),(1.836,1.497,1.671),porcelain,23,13,grad=lambda p,t,k:pigment(porcelain,oats,.286*step(3.41,2.36,p.z)))
    for s in [-1,1]:
        x=-2.+s*1.113
        col=pitch if s<0 else persimmon
        m.rings([(3.619,.741,.491,x,.24),(4.091,.646,.473,x,.42),(4.971,.131,.201,x+.28*s,.619),(5.007,.054,.103,x+.28*s,.68)],col,10)
        m.orb((x,.013,4.398),(.265,.091,.351),'fc9c73',9,6,rot=(.282,s*.33,.0))
        m.orb((-2.+s*.873,-1.424,2.15),(.673,.946,.589),porcelain,10,7)
        m.tube([(-2.+s*.951,-1.487,3.766),(-2.+s*.644,-1.642,3.643),(-2.+s*.316,-1.611,3.727)],.072,pitch,n=7,res=2)
        m.orb((-2.+s*.547,-1.368,3.99),(.358,.112,.447),col,11,7,rot=(.421,.0,.0))
    m.orb((-2.,-1.857,3.201),(.204,.103,.154),'d86243',11,4)
    for k in (-1,1):
        m.tube([(-2.,-1.866,3.154),(-2.+.156*k,-1.861,2.986),(-2.+.332*k,-1.786,3.071)],.039,shadow,n=6,res=2)
    m.tube([(3.73,.24,2.39),(3.523,-1.591,2.09),(2.09,-2.368,2.077),(.241,-2.492,2.231),(-.538,-2.124,2.411)],
            [.614,.639,.562,.582,.387],persimmon,12,4,paint=lambda p,t,k:pitch if int(k*7.) in [2,4] else porcelain if k>.8 else persimmon)
    m.orb((-.574,-2.136,2.451),(.366,.572,.564),porcelain,12,7)

def lagoon():
    # For the captain's first evening home. A linen handkerchief with
    # waves sewn into it, tucked just behind the lip of the round table.
    o=Object("Lagoon")
    m=o.Held
    m.paint(.594)
    def xy(u,t,h=0):
        x=18.35*u
        a=25.126+3.411*u*u
        edge=sqrt(39.163**2-x*x)
        y=a+(edge-a)*t
        creases=sin(u*8.21)*cos(t*4.243+u*3.27)
        return V((x,-y,.113+.023*creases+h))
    def line(points,r,col):
        m.tube(points,r,col,n=5,res=1)
    for i in range(-18,18):
        u=i/18.
        patch=[]
        for x in [u,u+1/18.]:
            patch.append([xy(x,j/7.) for j in range(8)])
        m.cloth(patch,pigment("65bca9","8ad5c7",.21+.127*cos(u*6.151)+rnd(.0,.111)),reverse=True)
    for t in [0.,1.]:
        line([xy(i/36.,t,.044) for i in range(-36,37)],.103,"337e79")
        row=.067 if t==.0 else .919
        line([xy(i/54.,row,.047) for i in range(-54,55)],.061,"f4edc6")
        for i in range(-21,21):
            q=i/21.
            line([xy(q+.009,.122 if t==.0 else .86,.061),xy(q+.034,.122 if t==.0 else .86,.065)],.036,"ffe9a1")
    for u in [-1.,1.]:
        line([xy(u,t/8.,.039) for t in range(9)],.11,"34736d")
        line([xy(u*.981,t/8.,.051) for t in range(9)],.067,"e0d9aa")
    for u,t in [(-.833,.62),(-.68,.345),(-.41,.512),(-.216,.277),
                (.716,.419),(.532,.607),(.146,.614),(-.021,.716),(.287,.27),(.893,.635)]:
        for x in [-1.,1.]:
            line([xy(u+x*.069*j/7.,t-.084*sin(pi*j/7.),.041) for j in range(8)],.052,porcelain)
        line([xy(u+.035*j/5.,t+.091,.061) for j in range(-5,6)],.039,"409691")
    o.done()

def workbox():
    o=Object("Porcelain")
    with o.at((-26.026,-4.117,.0),.274):ceramic(o)
    with o.at((26.862,-4.982,.0),2.759):spool(o)
    for side in (-1,1):
        # The folding wings carry the four alternative wrapping papers.
        with o.at((29.19*side,10.186,.0)):
            m=o.Held
            m.paint(.376)
            m.box((0,0,.398),(13.784,16.93,.761),strap,edge=.473)
            m.box((0,0,.712),(13.441,16.719,.413),bread,edge=.46)
            m.box((0,0,.904),(12.953,16.18,.148),shadow,edge=.267)
            for a in (-1,1):
                for b in (-1,1):
                    m.orb((a*6.321,b*7.943,.956),(.243,.243,.127),bright,8,4)
                m.box((-side*1.977,7.819*a,.811),(3.78,.832,.371),amber,edge=.198)
    o.done()
    o=Object("Clippings")
    m=o.Held
    m.paint(.241)
    m.box((.0,.0,.477),(11.338,6.874,.716),oats,edge=.352)
    for i in range(6):
        m.box((.0,.0,.61+i*.099),(10.839,6.574,.17),pale if i%2 else porcelain,(0.,0.,.017*sin(5*i)),edge=.063)
    m.paint(.761)
    m.box((.0,3.386,1.467),(2.644,.663,.441),amber,edge=.061)
    m.line((-1.333,3.51,1.674),(1.333,3.51,1.674),.15,bright,9)
    points=[(-.519,3.484,1.641),(-.597,2.81,1.872),(-.91,2.344,1.847),(-.917,2.069,1.554),(.917,2.069,1.554),(.91,2.344,1.847),(.597,2.81,1.872),(.519,3.484,1.641)]
    m.tube(points,.09,amber,8,res=2)
    o.done()
    # A small gilded clip attaches the original hull to the folded
    # side of the paper tray. Its handle folds up into a pennant.
    o=Object("Keelclip")
    m=o.Held
    m.paint(.664)
    m.box((0,0,-.141),(3.692,.628,.305),geranium,edge=.089)
    for side in (-1,1):
        m.line((side*1.531,.013,-.185),(side*1.531,.023,-1.357),.13,amber,8)
    m.tube([(-1.531,.023,-1.357),(-1.184,.023,-1.722),(1.11,.023,-1.722),(1.531,.023,-1.357)],.117,bright,n=7,res=3)
    m.line((0,.0,.0),(0,.0,6.771),.124,bread,8)
    m.orb((0.,.0,6.829),.236,bright,10,6)
    # A red harbour pennant, and a narrow thread of gold at its foot.
    m.cloth([[(0.,0.,5.042),(0.,0.,6.564)],[(-.922,.139,5.241),(-.923,.139,6.412)],
             [(-2.263,.246,5.648),(-2.263,.246,6.079)],[(-3.167,-.119,5.914),(-3.167,-.119,5.949)]],geranium,reverse=True)
    m.line((0.,0.,5.013),(-.922,.139,5.223),.052,bright,6)
    o.done()
    # A tiny bamboo mast with a linen sail and a gilded tip. The
    # captain fits it to the little wax-paper hull for the mill regatta.
    o=Object('Sailkit')
    m=o.Held
    m.paint(.424)
    m.line((0,0,4.2),(0,0,46.3),.499,bread,11)
    m.orb((0,0,46.5),1.102,amber,13,8)
    for i in range(4):
        m.hoop((.0,.0,26.4+.462*i),.526,.206,lipstick,10,5)
    for side in (-1,1):
        sail=[]
        for i in range(15):
            a=i/14.
            y=side*(1.003-a)*21.381
            row=[]
            for k in range(13):
                t=k/12.
                z=16.31+(3.633 if side<0 else .0)+a*(18.491 if side<0 else 23.21)+abs(1.-a)*t*2.719
                x=4.471*sin(pi*t)*sqrt(a*(1.-a))+.318*sin(pi*t)*(1.-a)+.164
                row.append((x,(t*y+.244*side),z))
            sail.append(row)
        for i in range(14):
            m.cloth(sail[i:i+2],bright if i==11 else geranium if i in [1,2,12] else porcelain,reverse=True)
    m.paint(.793)
    m.line((0,0,45.72),(.0,10.891,45.41),.071,bread)
    o.Cloth.cloth([[(.0,.0,41.214),(.0,.0,45.58)],[(.37,6.,42.846),(.37,6.,45.462)],[(.742,10.669,44.41),(.742,10.694,45.263)]],geranium,reverse=True)
    o.done()

if __name__=="__main__":
    begin()
    random.seed(879)
    board()
    workbox()
    lagoon()
    finish("props/marquetry")
