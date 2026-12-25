"""Pu's uniform. Linen, enamelled swallow wings and an oilcloth satchel."""
from atelier import *

milk='fff4d6'
wheat='fdae38'
marigold='ffca49'
lemon='ffe69c'
gold='f5b945'
latte='edcb8d'
hot='e8411c'
red='d72e1a'
plum='81261d'
deep='224660'
navy='193345'
denim='28677a'
green='59a399'
aqua='b6dfce'
dark='572c21'
cocoa='7b4029'
strap='98542b'
worn='b8783e'

def thatch(a):
    m=a.hairmesh.set("Bob")
    sparks=a.strands.set("Bob")
    def paint(v,t,k):
        return pigment(pigment(a.hair,a.hair_lit,.32*step(.164,.53,k)+.121*abs(sin(t*2.4))),a.hair_dark,.55*step(.64,.99,k))
    for j in range(13):
        t=-1.328+j*.221
        tilt=.47*cos(4.38*j)
        axis=V((cos(t),-sin(t),0))
        face=V((sin(t),cos(t),0))
        def pt(r,h,e):
            return V((0,2.43,h))+r*face+axis*e
        strand=[pt(15.1,144.87,1.7),pt(17.16,139.36,.7),pt(16.613,134.09,tilt*1.6),
                pt(15.821,130.11+tilt*2.,tilt*4.33),pt(16.35+1.51*tilt,127.312-tilt*.928,tilt*2.81),
                pt(17.77+1.449*tilt,126.04-tilt*2.273,.745)]
        widths=[3.122,3.139,2.703,2.433,1.446,.038]
        m.tube(strand,widths,a.hair,10,3,axis=axis,ratio=.76,paint=paint)
        if j%3!=1:
            sparks.tube([p+face*width*.74 for p,width in zip(strand[1:],widths[1:])],
                [.03,.157,.119,.082,.017],a.hair_dark,5,3)
    m.set('Locks')
    for j in (-1,1):
        for k in range(3):
            x=(13.341+.62*k)*j
            y=-5.971+k*1.461
            m.tube([(x*.921,y-1.1,143.21),(1.121*x,y,139.872),(1.14*x,y+.28,136.7),
                    (1.133*x,y+.716,134.08),(1.073*x,y-.914,131.3+.881*k)],
                   [1.628,1.617,1.,.591,.022],a.hair,8,3,axis=Y,ratio=.711,paint=paint)
    for j in range(6):
        x=-12.37+4.367*j
        y=-16.19+.024*x*x
        n=x+.585*cos(j*5.621)
        m.tube([(x-2.21,y+1.88,148.1),(x-1.773,y+.043,144.863),(n-.252,y-.067,142.435),
               (n,y+.213,141.33),(n-.69,y+.14,139.113-.918*cos(j*1.416))],
               [1.71,1.413,1.4,1.01,.031],a.hair,9,3,ratio=.633,paint=paint)
    m.set('Head')

def letter(m,where,across,up,size,enamel=milk):
    x=V(across).normalized()
    z=V(up).normalized()
    y=z.cross(x).normalized()
    mat=Matrix((x,y,z)).transposed()
    def at(i,j,d=.0):
        return V(where)+size*(x*i+z*j-y*d)
    m.box(at(0,0),(size*2.,size*.161,size*1.38),enamel,mat,edge=size*.076)
    for s in (-1.,1.):
        m.line(at(.937*s,-.545,.085),at(.094*s,.09,.085),.041*size,cocoa,6)
        m.line(at(.952*s,.587,.11),at(.0,-.14,.11),.053*size,red,6)
    m.orb(at(0,-.14,.13),(.163*size,.067*size,.159*size),hot,10,5,mat)

def cap(a):
    m=a.weave.set('Hat')
    metal=a.metal.set('Hat')
    def angle(p):
        return V((p.x,p.y,p.z-.132*p.x-.052*p.y))
    def press(v,t,k):
        pull=.39*(1.-.65*cos(k*TAU))*cos(t*8.+.138)
        return angle(V(v)+V((3.37*k+sin(t)*pull,1.463*k-cos(t)*pull,.391*sin(t*4.23+k)*sin(k*pi))))
    def paint(v,t,k):
        scuff=.449*k+.082*cos(8*t)+.065*sin(t*4.+k-.09)
        return pigment(pigment(red,'ff9755',scuff),plum,.27*step(.201,.0,k))
    crown=[(145.01,16.872,17.271),(148.427,18.281,18.804),(150.638,19.731,19.557),
           (153.814,20.172,19.794),(156.77,18.157,17.61),(159.63,11.84,11.776),
           (161.121,5.531,6.036),(161.537,.771,.866)]
    m.rings(crown,red,56,smooth=3,warp=press,paint=paint)
    for j in range(8):
        t=TAU*(j+.46)/8.
        points=[press(V(((x+.061)*sin(t),-(y+.061)*cos(t),z)),t,k/(len(crown)-1)) for k,(z,x,y) in enumerate(crown)]
        m.tube(points,[.091,.113,.151,.152,.13,.119,.102,.053],red,6,3)
    m.rings([(143.88,16.741,16.998),(144.145,17.53,17.651),(145.43,18.122,18.413),
             (147.806,18.582,18.969),(148.241,18.296,18.768)],plum,43,smooth=2,
             warp=lambda p,t,k:angle(p),paint=lambda p,t,k:pigment(plum,hot,.51*k+.116*sin(t)))
    for z,x,y,tint in [(144.89,18.066,18.122,plum),(147.977,18.637,19.037,'ff9849')]:
        m.hoop((0,0,z),(x,y),.214,tint,44,6,warp=lambda p,t:angle(p))
    # Tapered felt peak with a stitched binding and a darker lining.
    def brim(t,r,z):
        return angle(V((r*14.422*sin(t)-.771,-15.172-r*10.979*cos(t),
                        145.097-1.621*r*r*abs(sin(t))-.761*r*cos(t)+z)))
    rows=[[brim(k*TAU/48,r,z) for k in range(49)] for r,z in
            [(.001,-.572),(.327,-.719),(.786,-.663),(.97,-.482),(1.,-.128),(1.,.266),
             (.979,.512),(.855,.622),(.582,.684),(.082,.619),(.001,.519)]]
    m.cloth(rows[:6],navy,reverse=True)
    m.cloth(rows[5:],deep,reverse=True)
    def ribbon(r,z):
        return [brim((j-21)*.074,r,z) for j in range(43)]
    m.tube(ribbon(.998,.243),.188,'9a5731',7,2)
    for j in range(-11,12):
        m.line(brim(j*.116,.937,.582),brim(j*.116+.064,.937,.582),.076,latte,5)
    m.orb(angle(V((3.3,1.75,161.629))),(1.877,1.811,1.244),red,16,8)
    # Brass wing post pin. The upper white line is a tiny paper plane.
    origin=angle(V((.578,-19.891,151.553)))
    n=V((.991,.0,-.136)).normalized()
    up=V((.136,.0,.991)).normalized()
    rot=Euler((0,.136,.0)).to_matrix()
    metal.orb(origin,(3.121,.603,3.164),gold,27,11,rot)
    metal.orb(origin-Y*.391,(2.81,.348,2.797),deep,27,9,rot)
    letter(metal,origin-Y*.726,n,up,1.902)
    for s in (-1,1):
        for j in range(3):
            p=origin+n*(s*2.443)+up*(1.376-1.29*j)
            metal.tube([p,p+n*s*1.538+Y*.014+up*.128,p+n*s*(4.221-j*.851)+Y*.48+up*.936],
                    [.573,.622,.114],gold,8,3,axis=up,ratio=.571)
        t=s*1.102
        pos=angle(V((sin(t)*18.543,-cos(t)*18.846,146.04)))
        metal.orb(pos,(1.341,.661,1.32),gold,16,8,(0,.118,t))
    # One side is slightly frayed where Pu has always held the brim.
    for k in range(4):
        t=.691+.061*k
        m.line(brim(t,.991,-.122),brim(t+.015,.963,.669),.089,'fabb73',5)

def neck(a):
    m=a.main.set('Neck')
    m.rings([(106.61,6.81,6.012),(109.12,5.727,5.319),(113.703,4.432,4.257),
            (116.213,4.47,4.671,0,-.236),(120.191,5.182,5.149,0,-.735),
            (123.622,6.637,6.91,0,-.776)],a.skin,22,smooth=2,
            paint=lambda p,t,k:pigment(a.skin,a.shade,.087+.427*k+.093*cos(t)))

def sleeve(a,s):
    m=a.main
    tag='Arm'+('L' if s>0 else 'R')
    def knit(p):
        # Pin the inside edge at the shoulder seam. The outer seam is
        # weighted toward the arm so the cuff rises with the upper arm.
        v=.747*step(99.6,109.4,p.z)*step(18.7,10.12,abs(p.x))
        return {tag:1-v,'Chest':v}
    def warp(v,t,k):
        r=(.12+.228*step(.67,.11,k))*(.61*cos(6*t+k*2.)+.36*cos(11*t+k))
        return v+V((sin(t)*r,-cos(t)*r,s*.215*cos(t+.571)))
    m.set(knit)
    m.rings([(89.31,3.95,4.17,s*17.781,.291),(91.67,4.643,4.816,17.746*s,.161),
            (94.76,5.27,5.637,17.48*s,.131),(97.344,5.136,5.521,16.748*s,.09),
            (99.804,5.88,6.01,16.449*s,.0),(104.44,5.868,6.018,15.45*s,.0),
            (107.88,4.836,5.427,s*14.296,.18),(109.903,2.347,2.416,s*12.783,.235),
            (110.11,.387,.611,s*12.27,.313)],a.linen,24,smooth=3,warp=warp,
            paint=lambda p,t,k:pigment(pigment(denim,a.linen,.39+.466*k+.092*cos(7.*t)),deep,.233*exp(-((k-.36)/.044)**2)))
    m.set(tag).rings([(89.422,3.929,4.252,s*18.233,.234),(89.694,4.873,5.23,s*18.094,.343),
             (90.262,5.336,5.84,s*17.916,.327),(93.407,5.633,5.945,s*17.589,.161),
             (94.112,5.764,5.996,s*17.48,.102),(94.515,5.388,5.563,s*17.424,.114)],aqua,22,smooth=2,warp=warp,
             paint=lambda p,t,k:pigment(denim,green,.314+.63*step(.0,.81,k)))
    m.hoop((17.737*s,.26,91.731),(5.71,6.037),.205,milk,25,5)
    m.hoop((17.573*s,.201,92.71),(5.779,6.048),.116,lemon,25,5)
    m.strap([(s*23.211,.4,91.127),(s*23.136,.4,93.2),(s*22.724,.4,95.833),(s*22.424,.4,98.431)],
            [1.183,1.683,1.751,1.18],denim,Y,res=3,thick=.387)
    a.metal.set(tag).orb((s*23.423,.412,94.026),(.388,.922,.911),gold,13,6)
def neckerchief(a):
    m=a.main.set("Chest")
    d=a.folds.set('Chest')
    def fold(p,t,k):
        q=cos(t+.67)
        v=.47*sin(2.48*k*pi+q*2.16+.31)+.18*sin(5*t+.73*k)
        return p+V((sin(t)*v,-cos(t)*v,-1.5*cos(t)+.621*sin(2*t+.74*k)-.46*abs(q)))
    def rayon(v,t,k):
        tone=pigment(wheat,marigold,.594*step(.0,.531,k)+.174*(1.+cos(t*4.64)))
        return pigment(tone,'c9581c',.184+.188*sin(3.23*k*pi+2.37*cos(t+.67)+.91))
    m.rings([(107.823,8.141,8.536),(109.51,9.611,9.311),(111.91,9.715,9.27),
             (114.641,8.585,8.707),(116.468,7.443,7.011),(116.672,5.994,5.787),(115.41,4.54,4.99)],
            marigold,32,smooth=3,warp=fold,paint=rayon)
    # White bias tape along the fold and the long loose end of the knot.
    for j in [.0,.711]:
        def line(t):
            return fold(V((sin(t)*(9.893+.16*j),-cos(t)*(9.531+.119*j),110.857+j)),t,.28+.04*j)
        m.tube([line(k*TAU/38.) for k in range(38)],.168 if j else .103,lemon,n=5,loop=True)
    for s in [-1.,1.]:
        d.set("Scarf")
        paths=[(-.93,-8.971,107.963),(-.337,-10.526,104.917),
            (1.041*s-.974,-11.054,102.894),(2.672*s-.114,-11.583,99.843+.391*(1.-s)),
            (4.427*s+.336,-11.233,97.436+(1.-s)*.942),(5.131*s+.546,-10.814,94.885+(1.-s)*1.243)]
        d.tube(paths,[(1.063,.457),(1.619,.693),(2.008,.882),(2.391,.637),(1.916,.408),(.113,.061)],
                marigold,12,3,axis=V((.866,.0,s*.491)),paint=lambda p,t,k:pigment(wheat,lemon,.34+.26*sin(t)+.191*k))
    d.set('Chest').orb((-.721,-9.994,106.021),(2.543,1.921,2.334),marigold,16,9,(.153,.476,.037),
            grad=lambda v,t,k:pigment(wheat,lemon,.47+.193*sin(t*2.474)+.16*cos(t+3.16*k)))
    m.hoop((-.69,-10.201,105.951),(2.388,1.832),.136,lemon,24,6,V((.92,0,.344)),Y)

def uniform(a):
    d=a.folds.set(a.body_weight)
    # Tin buttons, pleated placket and a narrow pocket with a red pencil.
    d.strap([(0,-9.37,81.),(.0,-9.442,87.626),(.0,-9.52,91.374),(.0,-9.86,96.113),(.0,-9.969,99.931),(.0,-9.209,104.21)],
            1.022,denim,res=2,thick=.183)
    for j in range(5):
        a.stud(a.metal.set(a.body_weight),(0.,-9.681-.137*max(0,j-2),82.82+j*4.61),.761,latte)
    def pocket(u,v,depth):
        return V((-8.517+3.321*u,-8.486-1.596*u+.127*v-depth,91.652+7.877*v+.925*abs(u)))
    rows=[[pocket(u,v,.264+.116*sin(v*pi)) for u in [-1.,-.5,.0,.5,1.]] for v in [.0,.31,.71,1.]]
    d.cloth(rows,denim,reverse=True)
    for z in [.831,1.]:
        d.tube([pocket(u,z,.432) for u in [-1.,-.21,.341,1.]],.134,green,6,2)
    d.line(pocket(-.263,.974,.071),pocket(-.117,1.563,.051),.331,'c43a24',8)
    d.line(pocket(-.122,1.473,.052),pocket(-.097,1.589,.051),.334,gold,8)
    d.line(pocket(-.097,1.589,.051),pocket(-.08,1.647,.041),[.329,.269],milk,8)
    a.metal.set(a.body_weight)
    letter(a.metal,pocket(.0,.536,.703),(1.,-.436,.0),Z,1.447)
    # Abbreviated twin row of saddle stitching on an actual load strap.
    path=[(11.,2.931,109.7),(10.27,-1.,110.761),(9.03,-6.491,107.937),
        (6.179,-8.906,103.01),(3.049,-10.116,98.3),(-1.461,-10.433,92.868),
        (-6.904,-8.926,86.863),(-10.441,-7.652,83.091),(-14.84,-6.52,79.941)]
    d.strap(path,1.716,strap,axis=X,res=3,thick=.512,paint=lambda p,t,k:pigment(cocoa,worn,.414+.216*cos(3.*t)))
    for s in (-1.,1.):
        for k in range(2,8):
            P=V(path[k])
            Q=V(path[k+1])
            w=V((.783,.0,-.616))*(1.114*s)
            for j in range(3):
                r=P.lerp(Q,(j+.33)/3.)+w-Y*.457
                d.line(r,r+.103*(Q-P),.067,latte,5)
    d.strap([(11.,.111,109.841),(9.711,6.851,107.451),(5.911,9.61,101.741),(-.469,9.935,95.056),
             (-7.754,8.619,87.909),(-13.788,7.246,81.269)],1.676,cocoa,axis=X,res=3,thick=.39)
    met=a.metal.set('Chest')
    met.hoop((-.761,-10.894,93.594),(1.827,1.664),.316,gold,16,6,V((.768,0,-.64)),V((.64,0,.768)))
    met.line((-2.018,-11.094,94.449),(.381,-11.094,92.468),.166,'ffd177',7)

def pouch(a):
    # Broad face slightly turned towards the street. Letters are separate
    # sheets rising above the clasp and move with the bag during a walk.
    m=a.folds.set("Pouch")
    met=a.metal.set("Pouch")
    angle=-1.123
    origin=V((-15.976,.644,72.387))
    def local(layer):
        layer.transform(origin,(.016,-.061,angle))
    local(m)
    local(met)
    m.rings([(-7.87,7.041,3.327),(-7.456,8.487,4.128),(-6.782,8.995,4.639),
             (-3.712,9.26,4.937),(3.41,9.391,4.811),(6.491,9.392,4.573),
             (7.661,9.189,4.381),(7.782,8.431,3.624)],strap,26,smooth=2,power=.491,
            paint=lambda p,t,k:pigment(cocoa,worn,.266+.37*k+.109*cos(7.*t)))
    for k in range(3):
        p=V((-1.+.922*k,-.872+1.002*k,5.341+.538*k))
        upright=Matrix.Rotation(.12+.108*k,3,'Y')@Z
        cross=Matrix.Rotation(.12+.108*k,3,'Y')@X
        letter(m,p,cross,upright,6.447-.317*k,[milk,'89b7c1','f9d2af'][k])
    m.box((0.,-4.224,3.831),(17.912,2.016,8.901),cocoa,(.11,.0,.0),edge=.854)
    for s in (-1.,1.):
        m.line((s*7.957,-5.041,7.11),(s*7.957,-5.678,.126),.134,worn,6)
        m.line((.0,-5.809,.062),(s*8.071,-5.678,.276),.113,worn,6)
        m.box((s*6.533,-5.677,-1.184),(1.644,.492,7.271),worn,(.069,.0,.0),edge=.23)
        met.box((s*6.532,-6.177,-.774),(1.902,.458,1.969),gold,edge=.237)
        met.box((s*6.532,-6.466,-.732),(1.02,.276,1.123),strap)
        met.orb((s*6.659,-5.917,1.786),(.383,.391,.39),gold,10,6)
        met.hoop((s*7.61,-3.44,7.741),(1.411,1.67),.342,gold,15,6,Y,Z)
    m.orb((0,-5.379,3.26),(3.428,.681,3.539),deep,22,7)
    met.hoop((0,-5.857,3.244),3.167,.146,gold,25,5,X,Z)
    letter(m,(0,-6.003,3.2),X,Z,1.993)
    m.transform()
    met.transform()

def laces(a,s,tag):
    m=a.folds.set('Foot'+tag)
    x=7.298*s
    for i in range(3):
        q=V((x,-10.161+1.944*i,7.113+1.027*i))
        for sign in [-1.,1.]:
            p=q+V((sign*2.352,.0,-.391))
            m.tube([p,q+V((.0,.464,.346)),q+V((-sign*2.357,.937,.062))],.241,milk,7,2)
            a.metal.set('Foot'+tag).orb(p,(.401,.409,.219),gold,9,5,(.51,.0,.0))
    m.hoop((x,.0,12.647),(4.609,5.146),.337,'b96c35',19,6)
    m.rings([(1.952,5.706,10.894,x,-4.442),(2.644,5.767,10.887,x,-4.429)],worn,18,power=.74)
