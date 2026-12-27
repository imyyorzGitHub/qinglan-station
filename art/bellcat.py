"""Mail-order number 100. A cut-paper portrait on the delivery bag.
Axes follow the bakery: +Z up, -Y towards the shopkeeper. Each hinge,
lid, crease and brass bail has its own pivot (centimetres).
"""
from props import *

FUR="ee8938"
GINGER="e46823"
TEA="a04221"
MOCHA="582b22"
INK="361e21"
MAIZE="ffd273"
IVORY="f5e3bc"
YOLK="f4a72c"
PALE="ffd991"
ROSE="ea8767"
BLUSH="ed6945"
RIM="a34326"
ENAMEL="16655a"
COVE="043e3e"
JADE="22a492"
GILT="f7b445"

def die(m,shape,depth,col,thick=.083,edge=RIM):
    # Keep independent normals on the two leaves and the paper edges.
    shape=list(shape)
    if sum(x*w-y*z for (x,y),(z,w) in zip(shape,shape[1:]+shape[:1]))<0:shape.reverse()
    def p(k,u,c):
        x,z=shape[k]
        return m.pt((x,-u,z),c)
    m.close([p(j,depth,col) for j in range(len(shape))])
    m.close([p(j,depth-thick,edge) for j in range(len(shape))],True)
    for j in range(len(shape)):
        k=(j+1)%len(shape)
        m.face(p(j,depth,edge),p(j,depth-thick,edge),p(k,depth-thick,edge),p(k,depth,edge))

def mirror(points,s):return [(s*x,z) for x,z in points]
def inset(shape,r,x=0.,z=0.):
    return [(x+r*(u-x),z+r*(v-z)) for u,v in shape]
def printline(m,pts,d,c,r,res=2):
    m.tube([(x,-d,z) for x,z in pts],r,c,7,res,axis=Z,ratio=.86)
def button(m,x,z,dx,dz,d,c):
    m.orb((x,-d,z),(dx,.088,dz),c,24,12)

def paperface():
    o=Object("LoafKit")
    m=o.Held
    cheek=[(.0,4.74),(1.97,4.68),(3.94,4.14),(5.13,3.41),(6.07,2.11),
        (6.49,.91),(6.72,.18),(7.17,-.29),(6.62,-.33),(6.94,-1.05),
        (6.25,-1.15),(6.21,-1.79),(5.22,-2.96),(3.9,-3.57),(2.05,-4.04),(.0,-4.234)]
    oval=cheek+mirror(cheek[-2:0:-1],-1)
    die(m,oval,.04,RIM,.46,TEA)
    die(m,inset(oval,.98),.136,MAIZE,.092)
    die(m,inset(oval,.957),.215,FUR,.081,FUR)
    bib=[(.0,.15),(.72,.03),(1.73,-.69),(2.49,-1.14),(4.3,-1.62),
        (5.17,-1.71),(5.74,-1.72),(5.12,-2.72),(3.74,-3.4),(1.98,-3.82),(.0,-3.99)]
    die(m,bib+mirror(bib[-2:0:-1],-1),.322,IVORY,.088,PALE)
    for s in [-1,1]:
        for ridge,c in [
            ([(.94,4.47),(1.72,4.39),(1.56,3.62),(1.39,2.66),(1.11,2.27),(.99,3.41)],RIM),
            ([(3.29,3.97),(4.2,3.56),(3.16,2.77),(2.34,2.55)],GINGER),
            ([(6.29,1.351),(6.02,1.98),(4.71,1.4),(4.34,1.22),(5.06,1.11)],TEA),
            ([(6.43,.626),(6.76,.019),(5.14,.16),(4.66,.36)],TEA)]:
            die(m,mirror(ridge,s),.263,c,.055,GINGER)
        button(m,s*4.65,-.971,1.11,.489,.322,ROSE)
        for k in range(3):
            printline(m,mirror([(4.+k*.37,-1.14),(4.23+k*.37,-.79)],s),.418,BLUSH,.064,1)
        for j in range(2):
            p=[(3.51,-1.54-j*.441),(5.25,-1.56-j*.49),(6.83,-1.437-j*.816),(7.81,-1.15-j*1.422)]
            printline(m,mirror(p,s),.48,MOCHA,[.064,.081,.074,.027])
        # A lightly embossed muzzle, bright freckles, and the fold under the nose.
        m.orb((s*.821,-.4,-1.292),(1.447,.17,.826),IVORY,16,9)
        for x,z in [(1.68,-1.2),(1.95,-1.58),(1.46,-1.624)]:
            m.orb((x*s,-.541,z),(.076,.033,.082),"b77148",6,3)
        printline(m,mirror([(0.,-1.067),(.093,-1.578),(.546,-1.864),(1.,-1.817),(1.251,-1.594)],s),.613,MOCHA,[.09,.096,.101,.097,.047],3)
    die(m,[(-.453,4.54),(.453,4.54),(.212,2.922),(0.,2.11),(-.24,2.976)],.269,TEA,.059)
    nose=[(-.689,-.787),(-.52,-.582),(.0,-.528),(.52,-.582),(.689,-.787),(.394,-1.1),(.0,-1.318),(-.394,-1.1)]
    die(m,nose,.744,MOCHA,.209,MOCHA)
    die(m,inset(nose,.837,.0,-.92),.782,"dd5142",.043)
    button(m,-.219,-.767,.187,.074,.792,"fff0ad")
    # The two shoulders rivet raised paws to the paper body. Extend
    # past the collar so the silhouette stays joined through a wave.
    hem=[(-5.42,-3.663),(-4.03,-2.747),(4.03,-2.747),(5.42,-3.663),
        (5.67,-5.29),(5.198,-6.174),(3.8,-7.025),(-3.8,-7.025),
        (-5.198,-6.174),(-5.67,-5.29)]
    die(m,hem,-.071,TEA,.374,MOCHA)
    # Clevis on the reverse of the collar. Leave the tips of all eight
    # pleats behind the printed face at the widest angle of the hinge.
    m.box((.0,1.026,-4.592),(2.841,1.817,2.644),COVE,edge=.281)
    m.box((.0,1.987,-4.721),(3.297,.522,2.862),TEA,edge=.188)
    m.box((.0,2.216,-4.721),(2.499,.214,2.159),MAIZE,edge=.099)
    die(m,inset(hem,.942,.0,-4.21),.03,FUR,.105,GINGER)
    for s in [-1.,1.]:
        # A cream neckerchief behind the arms and glint on its hem.
        die(m,mirror([(.0,-3.7),(3.93,-3.7),(4.89,-5.471),
          (2.372,-6.22),(.0,-5.528)],s),.111,PALE,.089,TEA)
        m.orb((4.841*s,-.082,-4.972),(1.023,.168,1.234),GINGER,14,7)
        die(m,mirror([(3.67,-4.891),(4.477,-5.112),(4.82,-6.342),
            (5.134,-7.981),(4.516,-7.517),(4.061,-8.181),
            (3.803,-6.624)],s),.228,"ce412b",.087,"9a3923")
    # A silk piping under the portrait and a turquoise collar.
    m.box((.0,.15,-4.064),(9.14,.786,1.575),COVE,edge=.358)
    m.box((.0,-.245,-3.944),(9.196,.594,1.376),ENAMEL,edge=.261)
    m.box((.0,-.545,-3.67),(8.624,.122,.226),JADE,edge=.052)
    for i in [-3,-2,-1,0,1,2,3]:
        m.box((i*1.021,-.57,-4.334),(.396,.073,.123),PALE,edge=.041)
    o.done()
    for key in ["LoafGaze","LoafJoy"]:
        o=Object(key)
        m=o.Held
        if key=="LoafGaze":
            button(m,0.,.0,1.128,1.456,.073,IVORY)
            button(m,0.,.087,1.058,1.316,.191,MOCHA)
            button(m,0.,.136,.947,1.227,.307,INK)
            printline(m,[(-.649,-.569),(-.281,-.869),(.21,-.849),(.628,-.517)],.377,"b16b3c",[.055,.123,.103,.042],3)
            button(m,-.364,.622,.363,.413,.416,"fffff5")
            button(m,.454,-.423,.144,.163,.413,MAIZE)
        else:
            printline(m,[(-1.092,.012),(-.669,.48),(-.059,.703),(.518,.603),(1.069,.14)],.231,INK,[.109,.195,.216,.191,.098],3)
        o.done()

def earflaps():
    for s in [-1,1]:
        o=Object("LoafAuricle"+("A" if s<0 else "B"))
        m=o.Held
        top=[(-2.397,.232),(-1.52,1.461),(.409,3.725),(1.619,4.847),(1.934,5.021),(2.26,4.724),(2.59,2.216),(2.632,.912),(2.322,-.763)]
        rim=mirror(top,s)
        die(m,rim,.031,TEA,.282)
        die(m,inset(rim,.933,.47*s,1.727),.105,FUR,.081)
        inner=[(-1.11,.534),(.298,2.368),(1.786,4.034),(2.03,2.213),(2.034,.688),(1.921,.15)]
        die(m,mirror(inner,s),.193,BLUSH,.085,PALE)
        die(m,mirror([(1.786,4.034),(1.834,.383),(.83,.507)],s),.229,"feaa90",.037,ROSE)
        die(m,mirror([(-1.48,.294),(.12,1.346),(.129,.671),(1.293,1.281),(1.017,.658),(1.842,.975),(1.917,.126)],s),.291,IVORY,.071,PALE)
        button(m,0.,0.,.26,.26,.322,GILT)
        o.done()

def coin_and_paws():
    o=Object("LoafTicket")
    m=o.Held
    sh=[(-4.52,.0),(-3.83,1.777),(-2.,2.031),(2.,2.031),(3.83,1.777),(4.52,.0),(3.83,-1.777),(2.,-2.031),(-2.,-2.031),(-3.83,-1.777)]
    die(m,sh,.077,COVE,.261,COVE)
    die(m,inset(sh,.937),.132,PALE,.056,GILT)
    die(m,inset(sh,.865),.192,"b72b19",.063,RIM)
    for x in [-3.38,3.38]:
        die(m,[(x-.237,.0),(x,.417),(x+.237,.0),(x,-.417)],.266,MAIZE,.081)
    one=[(-2.804,.847),(-2.034,1.309),(-1.697,1.309),(-1.697,-.932),
        (-1.181,-.932),(-1.181,-1.308),(-2.734,-1.308),(-2.734,-.932),
        (-2.152,-.932),(-2.152,.789),(-2.621,.508)]
    die(m,one,.465,"ffecc7",.237,"eaa650")
    for x in [.097,2.077]:
        m.hoop((x,-.326,.0),(.711,1.151),.224,IVORY,24,7,u=X,v=Z)
    o.done()
    o=Object("LoafChime")
    m=o.Turned
    m.hoop((0.,.0,-.156),.37,.125,GILT,12,6,u=X,v=Z)
    m.orb((.0,.0,-1.431),(1.19,1.188,1.116),GILT,17,11)
    m.hoop((.0,.0,-1.502),1.16,.083,MAIZE,18,5)
    for x in [-.411,.411]:
        m.orb((x,-.969,-1.834),(.177,.147,.162),MOCHA,9,5)
    m.tube([(-.409,-.986,-1.837),(0.,-1.067,-1.849),(.409,-.986,-1.837)],.066,MOCHA,6,3)
    m.orb((-.352,-1.049,-1.057),(.251,.089,.197),IVORY,12,6)
    o.done()
    o=Object("LoafPaw")
    m=o.Held
    foot=[(-.92,.0),(-.666,-.668),(.0,-.937),(.666,-.668),(.92,.0),
        (.957,1.786),(.881,2.471),(-.881,2.471),(-.957,1.786)]
    die(m,foot,-.106,RIM,.432,GINGER)
    die(m,inset(foot,.927,.0,.733),.012,FUR,.146,GINGER)
    die(m,[(-.819,1.15),(.692,.974),(.817,1.53),(-.817,1.825)],.11,GINGER,.1)
    button(m,.0,.0,.397,.397,.11,TEA)
    button(m,.0,.038,.299,.299,.196,GILT)
    button(m,-.093,.114,.109,.101,.266,MAIZE)
    m.orb((.0,.015,2.793),(1.343,.372,1.451),IVORY,16,7)
    for i in [-1,0,1]:
        x=i*.818
        z=3.916-.342*abs(i)
        m.orb((x,-.02,z),(.611,.376,.691),IVORY,11,7)
        button(m,x,z,.316,.383,.366,ROSE)
    button(m,0.,2.607,.684,.584,.426,ROSE)
    o.done()

def pop_up():
    # Eight alternating mountain and valley folds. The printed band and
    # the glowing edges continue through the bends. The reusable bridge
    # travels on a local +Z axis in Blender (up in Godot).
    o=Object("LoafPleat")
    m=o.Held
    for j in range(8):
        a=V((0.,.93*(-1 if j%2 else 1) if j else 0.,1.25*j))
        b=V((0.,.93*(1 if j%2 else -1) if j!=7 else 0.,1.25*(j+1)))
        turn=Z.rotation_difference((b-a).normalized())
        m.box((a+b)*.5,(3.014,.207,(b-a).length+.101),["dc4b29","f99b36"][j%2],
               rot=turn,edge=.043)
        for x in (-1.431,1.431):
            m.box((a+b)*.5+X*x,(.211,.241,(b-a).length+.122),
              ["ffa940","fbd167"][j%2],rot=turn,edge=.038)
        for x in (-.264,.264):
            m.box((a+b)*.5+X*x,(.152,.242,(b-a).length),IVORY,rot=turn,edge=.034)
        m.line(a-X*1.417,a+X*1.417,.154,"f6bc41",9)
    o.done()
    o=Object("LoafLatch")
    m=o.Held
    # A little wax flower where the fold is fixed to the carrier.
    for i in range(6):
        a=TAU*i/6
        m.orb((1.083*sin(a),-.146,1.083*cos(a)),(.734,.416,.734),RIM,9,6)
        m.orb((1.083*sin(a),-.296,1.083*cos(a)),(.616,.376,.616),"d4472b",9,6)
    m.orb((.0,-.331,.0),(.972,.677,.972),MAIZE,15,7)
    o.done()

def paper_cat():
    pop_up()
    paperface()
    earflaps()
    coin_and_paws()
