"""The dam pond. Plumage, gills of leaves and sepals are real surfaces.
All dimensions in cm. The neck bends about a pivot 8 cm above water."""
from props import *

def waterfowl():
    for baby in [False, True]:
        o=Object('Yellow' if baby else 'Drake')
        m=o.Feather
        ink='452224'
        down='ffdb55' if baby else 'fff8e4'
        belly='fff9bf' if baby else 'fffdeb'
        dark='f29221' if baby else 'cbbbbb'
        wing='febe27' if baby else 'ece4d6'
        white='fffef7'
        bill='ec5c25' if baby else 'f68d27'
        daub='ffc434' if baby else 'ffba31'
        def coat(p,t,k):
            light=.41+.57*k+.072*cos(t*4.37+k*2.71)
            return pigment(pigment(dark,down,light),belly,step(4.,-15.,p.y)*.67)
        m.rings([(-9.,4.,5.),(-4.,13.,17.),(1.07,15.677,21.6,.0,1.37),
                (7.1,15.013,22.16,.0,1.35),(13.,11.275,17.13,.0,1.198),
                (16.,5.71,13.26,.0,.48),(16.71,.91,6.)],down,19,2,paint=coat)
        # Light runs down the outer feathers. The points curl above water.
        for s in [-1,1]:
            for j in range(4):
                x=s*(.47+1.83*j)
                m.tube([(x*.5,7.,9.),(x*.9,16.,9.7),(x*1.29,21.,10.81),
                        (x*1.44,25.87-j*1.21,12.61),(x*1.43,29.-j*1.01,16.57-1.1*j)],
                        [(3.01,4.07),(2.99,3.87),(2.15,2.6),(1.1,1.2),.12],down,6,2)
            m.orb((s*10.09,3.06,8.19),(5.963,14.8,7.6),down,13,8,
                    (.251,.0,-s*.089),grad=lambda p,t,z:pigment(wing,down,step(-.54,.68,z)))
            for j in range(4):
                m.orb((s*(14.71-.26*(j-1)**2),5.67+j*1.96,5.26+j*2.276),
                    (1.622,9.11-.59*j,1.71),pigment(wing,down,.21*j),11,5,(.321+.021*j,0.,s*.27))
            for j in range(5):
                m.orb((s*(15.62-.33*abs(j-2)),.5+j*2.7,8.39+j*.63),
                    (1.1,2.49,2.23),pigment(wing,down,.8),8,4,(.19,.0,s*.22))
        o.done()
        v=Object("Pip" if baby else "Waddle")
        m=v.Feather
        head=11.18 if baby else 10.21
        # The nape and cheeks rotate together, ending just inside the breast.
        m.tube([(0,4.,-2.),(0,-1.,3.11),(0,-3.,8.49),(.0,-4.,13.4),
                (.0,-5.31,16.71)],[10.13,9.41,7.24,7.39,8.98],down,15,2,
                paint=lambda p,t,k:pigment(down,belly,step(-5.,-13.,p.y)))
        m.orb((0,-5.93,17.31),(head,head*1.113,head),down,23,13,
          grad=lambda p,t,z:pigment(pigment(down,belly,.71*step(17.,9.,p.z)),white,.198*step(.08,1.24,z)))
        for s in [-1,1]:
            # A turned oval at the lower cheek, glints and a clay-coloured brow.
            m.orb((s*head*.48,-6.241-head*.29,14.961),(head*.509,head*.636,head*.594),
                belly,15,8,grad=lambda p,t,z:pigment(belly,down,step(.0,1.7,z)))
            a=.791*s
            with v.at((s*head*.671,-5.86-head*.808,18.47),a):
                m.orb((0,-.36,-.14),(2.134,.746,2.532),ink,13,8)
                m.orb((0,-.72,-.81),(1.52,.457,1.51),'9d4825',11,5)
                m.orb((0,-.827,.26),(1.81,.511,1.896),'281d26',12,6)
                m.orb((-.483*s,-1.301,.938),.662,white,8,5)
                m.orb((.743*s,-1.124,-1.117),.33,'ffe596',7,4)
                m.orb((s*.392,-.58,-3.63),(1.86,.23,.783),'ffbf69' if baby else 'ffb888',11,5)
                m.tube([(s*-.89,.433,2.92),(s*.0,-.02,3.14),(s*1.1,.367,3.06)],
                    [.09,.32,.06],'e18d3a' if baby else '9f7352',5,2,axis=Z)
        # A double bill, with a darker seam at its smile.
        m.orb((0.,-head-5.9,13.47),(5.39,7.69,1.39),bill,17,7,(-.096,.0,.0))
        m.orb((0.,-head-6.43,14.26),(5.73,7.465,.481),'b0441f',17,5,(-.058,.0,.0))
        m.orb((0.,-head-5.81,15.22),(5.993,8.28,1.71),daub,19,9,
            (.093,.0,.0),power=.846,grad=lambda p,t,z:pigment(bill,daub,step(-.531,.97,z)))
        for s in [-1,1]:
            m.orb((s*2.71,-head-7.89,16.482),(.416,.663,.171),'a95227',8,4,(.18,s*.445,.0))
        for j in range(3 if baby else 2):
            r=-1.68+j*1.81
            a=(.0,2.,-.8)[j]
            m.tube([(r,-5.,16.92+head),(r*1.12,-4.,18.22+head),
                    (r+a,-1.11,19.52+head),(r+a*1.162,2.2,18.22+head)],
                    [1.91,1.84,1.11,.09],pigment(down,belly,.17*j),7,3)
        v.done()

def pad(o,r,turn,base,fringe,dy=0.):
    # A radial fan with an open slit to the stem. Slight cupping at rim.
    m=o.Lotus
    core=m.pt((0.,0.,dy+.54),pigment(base,fringe,.43))
    previous=None
    for i in range(19):
        a=i/18.*(TAU-.42)+turn
        k=rnd(.927,1.056)
        u=V((sin(a),-cos(a),0))
        h=.3+.83*sin(3.*a)+.51*abs(sin(2.37*a))
        mid=m.pt(u*(.728*k*r)+Z*(dy+.91+.416*h),base)
        outer=m.pt(u*(k*r)+Z*(dy+1.19+.92*h),fringe)
        if previous:
            m.face(core,previous[0],mid)
            m.face(previous[0],previous[1],outer,mid)
        if i%2==1:
            n=Z.cross(u)*.334
            m.close([m.pt(v,pigment(base,fringe,.72)) for v in
                (-n+Z*(dy+.81),u*(.77*k*r)+Z*(dy+1.06+.49*h),n+Z*(dy+.81))])
        previous=(mid,outer)

def blossom_on_water(o,scale):
    m=o.Lotus
    with o.at((0,0,1.08),.0,scale):
        m.orb((0.,0.,1.6),(4.86,4.86,2.462),'937232',10,5)
        m.orb((0.,0.,3.9),(3.1,3.1,2.11),'ffca23',12,6)
        for j in range(8):
            a=TAU*j/8.
            p=V((sin(a)*2.78,cos(a)*2.78,6.11))
            m.orb(p,(.497,.497,.844),'ffe775',6,4)
        for ring in range(3):
            count=10-ring*2
            for j in range(count):
                angle=TAU*((j+.317*ring)/count)+rnd(-.12,.09)
                with o.at((0.,0.,1.0+ring*.76),angle):
                    pink=['ea587a','fc89a2','ffd9cf'][ring]
                    pearl=['ffd2d4','fff4dd','fffaf3'][ring]
                    y=13.01-ring*3.44
                    z=5.07+ring*2.14+rnd(-1.26,1.34)
                    m.tube([(0.,0.,.11),(0,-.36*y,1.21),(0,-.742*y,.5*z),
                            (0.,-.936*y,z*.787),(0.,-y,z)],
                            [(2.,.94),(3.26,1.11),(2.87,.89),(1.151,.442),.064],
                            pink,6,2,paint=lambda p,t,k:pigment(pink,pearl,step(.0,.72,k+.146*cos(t))))

def foliage():
    colours=[('328566','8bc25a'),('407e41','c0ce58'),('328065','56af76'),('559746','adcf66')]
    for j,key in enumerate(['Lily','Pad','Lotuspool']):
        o=Object(key)
        for i in range(3 if j!=2 else 1):
            a=i*TAU/3.+.74*j
            p=V((sin(a),cos(a),0.))*(17.83 if i else .0)
            with o.at(p+Z*(.49*(2-i))):
                pad(o,17.83 if not i else 11.673,a,*colours[(i+j)%4])
        if j in [0,2]: blossom_on_water(o,.911 if j==0 else .74)
        o.done()
    for k,key in enumerate(['Reed','Rush']):
        o=Object(key)
        m=o.Rush
        for j in range(5 if k==0 else 2):
            x=rnd(-17.,18.)
            y=rnd(-11.,16.)
            with o.at((x,y,-2.),rnd(0.,TAU),rnd(.687,1.092)):
                tip=V((rnd(-6.,9.),rnd(1.,11.),rnd(49.,89.)))
                m.tube([(0.,0.,-35.),(0.,0.,0.),tip*.54,tip*1.11],[1.01,.973,.567,.21],
                    '789635',6,2,paint=lambda p,t,k:pigment('4e813c','c3d555',k))
                m.tube([tip*.738,tip*.77,tip*.85,tip*.979,tip],
                    [.51,2.098,2.33,1.931,.38],'784126',8,2,
                    paint=lambda p,t,k:pigment('744022','b56532',.51+.423*cos(t)))
                for i in range(5 if k else 7):
                    u=V((cos(2.22*i),sin(2.22*i),0.))
                    q=Z.cross(u)
                    w=rnd(1.31,2.77)
                    h=rnd(34.,76.)*(1. if not k else .786)
                    r=rnd(11.,35.)
                    c=choice(['70a22c','80b33a','6c9728','96b93b'])
                    row=None
                    for v in [-.45,.0,.27,.51,.74,1.]:
                        s=(1.-v*v)*w
                        p=u*(r*max(.0,v)**2)+Z*h*(v-.23*max(.0,v)**3.71)
                        tone=pigment('427142',c,step(-.11,.787,v))
                        now=[m.pt(p-q*s,shade(tone,.812)),m.pt(p-u*(s*.347),shade(tone,1.224)),m.pt(p+q*s,tone)]
                        if row:
                            m.bridge(row,now,False)
                            m.reverse_strip(row,now)
                        row=now
        o.done()
    o=Object('Skimmer')
    m=o.Feather
    m.orb((0.,-.87,.0),(.77,1.39,.72),'f97a1d',10,5)
    m.tube([(.0,-.33,.0),(.0,1.1,.0),(.0,4.13,.0),(.0,6.4,.71)],
        [.701,.511,.349,.072],'c83323',7,2)
    for s in [-1,1]:m.orb((.41*s,-2.,.28),.57,'566237',8,5)
    o.done()
    for s in [-1,1]:
        o=Object("Wingport" if s<0 else "Wingstar")
        for j in range(2):
            u=V((.0,-1.11+1.12*j,.24))
            v=V((6.07*s,-.49+2.*j,.0))
            o.Feather.tube([u,u+.3*v,u+.76*v,u+v],
                [(.14,.21),(.63,.09),(.789,.09),(.063,.041)],'d7f9f5',7,2,axis=Y,
                paint=lambda p,t,k:pigment('cfaa62','bcf5f4',step(.04,.37,k)))
        o.done()

