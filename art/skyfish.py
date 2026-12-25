"""The two silk carp. A hot vermilion skyfish and a smaller indigo one.
Origin at the knot of the bridle, centimetres, fish faces -Y, +Z up.
The split-bamboo frame holds the two leading edges. The tail is unframed.
The two kites use the same cut of cloth and different batches of dye.
"""
from pathlib import Path
import sys, bisect
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

cream='fff6d7'
sun='ffd94a'
plum='682338'
rose='fd8164'
cloud='ffebb0'
amber='ffb123'
ochre='d57935'
cherry='c72830'
scarlet='f5472b'
punch='ff622d'
honey='f38f25'
jade='157d88'
spray='91e7d8'
aqua='25b9b1'
lapis='28487a'
deep='102d4e'
border='4a2432'
straw='f5bc62'
milk='fffcdf'
sand='de9151'

# Longitudinal stations. Both ends are open so the windsock can inflate.
ST=curve([(-50.,11.127,10.961,34.644),(-46.,13.774,13.494,35.428),
         (-38.,18.383,17.428,36.461),(-26.6,21.182,20.143,37.211),
         (-13.624,21.148,21.003,37.452),(.73,19.331,19.181,37.547),
         (16.641,16.975,16.69,37.173),(28.92,13.89,13.961,36.59),
         (41.31,10.118,10.951,35.593),(56.44,6.361,8.23,34.744),
         (65.468,5.691,7.217,34.518),(72.01,7.386,8.239,34.513)],4)
AT=[p[0] for p in ST]

def section(y):
    i=max(0,min(len(AT)-2,bisect.bisect_right(AT,y)-1))
    f=(y-AT[i])/(AT[i+1]-AT[i])
    return [mix(a,b,f) for a,b in zip(ST[i],ST[i+1])][1:]

def sheet(y,t,depth=0.):
    w,h,z=section(y)
    depth+=.154*sin(t*9.+.053*y)*step(-20.,40.,y)
    return V((sin(t)*(w+depth),y,z+cos(t)*(h+depth)))

def tube(m,y,rad,w,c):
    m.tube([sheet(y,t*TAU/41,rad) for t in range(41)],w,c,n=6,axis=Y,loop=True)

def fold(m):
    # A silk ground with the undyed belly curving up into the tail.
    for j,(y,w,h,z) in enumerate(ST):
        row=[]
        for i in range(44):
            t=TAU*i/44
            v=sheet(y,t)
            height=cos(t)
            band=height+.059*sin(y*.209)-.064*sin(t*4.1)
            c=pigment(cherry,scarlet,.611+.381*sin(-.66+.069*y))
            c=pigment(c,punch,.536*step(.819,.0,height))
            c=pigment(c,honey,.878*step(-.093,-.391,band))
            c=pigment(c,cream,step(-.432,-.575,band))
            c=pigment(c,cherry,.621*step(-39.,-47.,y))
            if y>51.:
                c=pigment(c,jade,.83*step(51.,61.,y))
            c=pigment(c,plum,.117*(.45+.55*sin(t*10.+.119*y)))
            row.append(m.pt(v,c,(i/44,y*.007)))
        if j:m.bridge(old,row)
        old=row
    for y,r,w,c in [(-49.86,.411,1.622,plum),(-50.74,1.073,1.11,scarlet),
                    (-50.883,-.617,.543,amber),(-48.51,.563,.433,cloud),
                    (-44.73,.442,.629,sun),(-42.28,.428,.307,plum),
                    (52.61,.297,.59,plum),(54.41,.191,1.349,amber),(56.11,.296,.476,cream),
                    (59.323,.279,.469,amber),(70.97,.28,.918,lapis),(71.59,.43,.405,cream)]:
        tube(m,y,r,w,c)
    # A shaded ochre lining makes the oval mouth quite deep.
    for j,y in enumerate([-49.918,-46.,-37.9,-26.91,-11.,14.,27.87]):
        row=[m.pt(sheet(y,i*TAU/36,-.826),pigment('f8a859','651b23',step(-52.,-23.,y))) for i in range(36)]
        if j:m.bridge(prev,row,True,True)
        prev=row
    # Two dyed belly seams.
    for s in (-1.,1.):
        m.tube([sheet(y,s*(2.168+.164*cos(.068*y)),.313) for y in AT[2:38]],
               .459,amber,5,axis=Z)

def scales(m,s):
    # Sewn scallops. Every other row of scales is offset half a pitch.
    for j in range(6):
        y=-12.4+10.142*j
        w=10.21-j*.657
        h=.312
        for i in range(4):
            centre=.261+.523*i+(.229 if j%2 else .0)
            if centre<.37 or centre>1.989:continue
            tone=[rose,punch,cherry,'fff29c','dd3230'][int((i*2+j*3)%5)]
            if i==3 and j%2:tone='f8ce45'
            border=cream if (i+j)%2 else sun
            def site(t,k):
                a=t*pi
                return sheet(y+w*k*sin(a),s*(centre+h*cos(a)*(.86+.14*k)),.311+.112*k)
            for l in range(3):
                k=l*.5
                row=[m.pt(site(u/9,k),pigment(tone,cream,k*k*.287)) for u in range(10)]
                if l:m.bridge(prior,row,False,s<0)
                prior=row
            m.tube([site(u/9,1.) for u in range(10)],
                   [.1,.29,.532,.573,.596,.588,.554,.48,.293,.13],border,5,axis=X)
            if (j+i)%3==1 and i<3:
                m.orb(site(.5,.37),(.874,.947,.971),cloud,7,4)

def eye(m,s):
    anchor=sheet(-34.426,s*1.28,.566)
    n=V((.838*s,-.538,.241)).normalized()
    u=Z.cross(n).normalized()
    v=n.cross(u)
    # Sew the eye on a slant so it looks ahead as well as down.
    def pupil(d,r,c,x=.0,y=.0):
        p=anchor+n*d+x*u+y*v
        ring=[m.pt(p+r*(sin(t*TAU/28)*u-cos(t*TAU/28)*v),c) for t in range(28)]
        centre=m.pt(p+n*.586,c)
        for j in range(28):m.face(centre,ring[j],ring[(j+1)%28])
    p=anchor
    m.orb(p-n*1.151,(9.26,9.39,1.692),plum,24,8,Z.rotation_difference(n))
    m.hoop(p-.214*n,(8.92,8.99),.784,border,28,6,u,v)
    m.hoop(p+.116*n,(8.117,8.27),.668,amber,28,6,u,v)
    pupil(.348,7.816,cream)
    off=-1.47*s
    pupil(.932,5.68,deep,off,.317)
    pupil(1.111,4.86,lapis,off,.179)
    pupil(1.399,4.494,'112138',off,.826)
    pupil(1.951,1.517,milk,off-1.717*s,2.866)
    pupil(2.102,.674,spray,off+1.361*s,-1.59)
    # Double brow, coral cheek and two gill crescents.
    m.tube([p+n*.24+u*x+v*(10.34-x*x*.051) for x in range(-7,8)],
           [.081+1.088*sin(j*pi/14) for j in range(15)],cloud,5,axis=n)
    for d in range(4):
        a=s*(1.98-.081*d)
        q=sheet(-34.21+d*2.72,a,.423)
        m.orb(q,(1.311,1.22,.933),cream if d in (1,3) else sun,9,5)
    for i,c in enumerate([plum,sun,cream]):
        points=[sheet(-23.881+9.641*sin(t*pi)+i*1.876,s*(.421+1.738*t),.665)
                  for t in (j/16 for j in range(17))]
        m.tube(points,[.089+(.728 if i!=2 else .44)*sin(j*pi/16) for j in range(17)],
               c,5,axis=Y)
    # Long whiskers weighted with amber beads.
    a=sheet(-48.,s*1.547,1.481)
    b=V((24.5*s,-47.29,25.117))
    c=V((34.01*s,-36.847,26.31))
    d=V((37.171*s,-31.631,29.214))
    m.tube([a,b,c,d],[1.148,.812,.535,.377],sun,7,4)
    m.orb(d,1.459,amber,9,5)
    m.orb(d+V((.497,-.769,.617)),.414,cream,7,4)

def foil(s,k,t):
    # k along the spar, t along the chord. The split bamboo has a
    # gentle dihedral, then flicks back at the tip.
    span=k*103.
    x=15.3+span
    lead=-18.14+25.*k+31.26*k*k*k
    length=(47.26+48.3*sin(k*pi*.858)-17.6*k)*max(.0001,1.-k*k)**.514
    length*=1.+.068*(.5-.5*cos(k*TAU*7.4))
    y=lead+t*length+1.864*k*t
    z=35.228+10.14*k+18.3*k*k+4.47*sin(t*pi)*sin(k*pi)
    z-=10.3*t*(1.-k*.336)
    z+=2.534*sin(pi*k)*sin(k*TAU*7.4)*t*t
    return V((s*x,y,z))

def wing(m,s):
    m.paint(.246)
    stops=[.0,.036,.041,.071,.079,.143,.277,.428,.592,.711,.72,.762,.772,.881,.89,.972,1.]
    stations=sorted({i/48 for i in range(49)}|{.061,.079,.158,.176,.698,.719,.823,.832,.849,.877,.973})
    for i,k in enumerate(stations):
        row=[]
        for t in stops:
            v=foil(s,k,t)
            c=scarlet
            if k>.826:c=cherry
            if t>.888:c=plum
            elif t>.766:c=cherry if int(k*7.4)%2 else punch
            elif t>.713:c=amber
            elif k>.706:c=pigment(punch,amber,step(.732,.852,k))
            elif k>.168:c=pigment('ff8b37',scarlet,step(.094,.702,t))
            else:c=cherry
            if .031<t<.076:c=cream
            if t>.979:c=amber
            if k>.878:c=jade if t<.89 else deep
            if k>.973:c=lapis
            if t<.02:c=plum
            if (.828<k<.887 or .055<k<.073) and t>.066:c=cream
            c=pigment(c,cloud,.091+.082*sin(t*3.3+k*12.)+.036*cos(t*19.-k*13.))
            row.append(m.pt(v,c,(k,t)))
        if i:m.bridge(old,row,False,s>0)
        old=row
    for t,rad,c in [(.0,.79,ochre),(.077,.374,sun),(.719,.39,cloud),(.887,.47,sun),(1.,.517,amber)]:
        m.tube([foil(s,k,t) for k in stations],rad,c,6,axis=Z)
    for i in range(1,8):
        k=i/7.4
        coords=[foil(s,k,t/13.)-Z*.321 for t in range(14)]
        m.tube(coords,[.69-.424*t/13. for t in range(14)],straw,6,axis=Z)
        if i in [1,5,6]:
            m.orb(coords[0],.927,deep,7,4)
            m.orb(coords[-1],1.118,cloud,7,4)
    # The star motifs on the trailing edge are real inserts in the silk.
    for j in range(5):
        k=(j+.572)/7.4
        p=foil(s,k,.832)
        for side in (-1,1):
            centre=m.pt(p+Z*.527*side,sun)
            tips=[]
            for i in range(8):
                t=i*TAU/8
                point=foil(s,k+sin(t)*(.046 if i%2==0 else .012),.831+cos(t)*(.078 if i%2==0 else .024))
                tips.append(m.pt(point+Z*.427*side,cream))
            for i in range(8):m.face(centre,tips[i],tips[(i+1)%8])
    m.paint()

def fin(m,root,coords):
    # Flat silk scallops pinched together along the centreline.
    base=V((.0,*root))
    for i,(y,z) in enumerate(curve(coords,3)):
        row=[]
        for j,t in enumerate([.002,.212,.481,.563,.623,.651,.701,.911,.941,1.]):
            c=[honey,punch,scarlet,cherry,cherry,sun,cream,amber,plum,plum][j]
            if i%3==1:c=pigment(c,sun,.352)
            v=base.lerp(V((.0,y,z)),t)
            v.x+=sin(i*2.094)*sin(t*pi)*.514
            row.append(m.pt(v,c))
        if i:m.bridge(prev,row,False)
        prev=row
    m.tube([(.0,y,z) for y,z in curve(coords,3)],.627,sun,6,axis=X)
    for p in coords[1:-1]:
        m.line(base,V((.0,*p)),.36,amber,5,axis=X)

def tails(m,s):
    # Pin the ends to light twill. Shape, weight and phase taper differently
    # on the corner of the wing and on the throat of the windsock.
    for tab in range(2):
        wingtip=tab!=0
        if wingtip:
            anchor=foil(s,.938,.926)
            origin=anchor+Y*7.517
            n=32
            length=98.+s*7.93
            width=2.691
            c1,c2=jade,cream
        else:
            anchor=sheet(70.82,s*1.418,.092)
            origin=anchor+V((3.8*s,7.94,-.13))
            n=47
            length=164.-s*11.27
            width=3.669
            c1,c2=(scarlet,sun) if s<0 else (amber,cherry)
        m.line(anchor,origin,.428,plum,6)
        m.orb(anchor,1.133,sun,8,5)
        m.orb(origin,1.72,amber,8,5)
        m.paint(.432 if wingtip else .61)
        for i in range(n+1):
            t=i/n
            v=origin+V((s*(13.15*t+3.6*t*sin(8.7*t)),length*t,-8.11*t))
            row=[]
            a=.683*s+.677*sin(4.667*t+.28*s)
            for u in [-1.,-.762,.0,.762,1.]:
                p=v+V((cos(a),.0,sin(a)))*(width*u*(.713+.334*sin(t*3.21)))
                p.y-=7.*(1.-abs(u))*step(.971,1.,t)
                p.z+=u*u*.437
                c=c1 if abs(u)<.9 else c2
                if i%8 in (0,1): c=cloud if i%8==0 else c2
                row.append(m.pt(p,c))
            if i:m.bridge(old,row,False)
            old=row
        m.paint()

def stays(m):
    # Four-point bridle, meeting at the ring in the model's origin.
    m.hoop((.0,.0,.0),1.467,.361,ochre,14,5,X,Z)
    m.hoop((.0,.0,.0),1.493,.226,amber,14,5,X,Z)
    for s in (-1.,1.):
        for p in [sheet(-40.2,2.276*s),foil(s,.406,.329),sheet(14.314,2.771*s)]:
            m.line((.0,.0,.98),p,.194,'fff5bc',5)
            m.orb(p,1.02,amber,8,4)
    # Tiny pendant with a porcelain clapper hanging below the bridle.
    m.line((.0,.0,-.71),(.0,.0,-3.11),.28,cherry,6)
    m.rings([(-8.32,2.014,1.936),(-6.62,2.817,2.817),(-4.22,2.654,2.654),
             (-3.14,1.671,1.671),(-2.91,.811,.811)],jade,14,smooth=2)
    for z,r,c in [(-8.471,2.06,cream),(-6.714,2.747,amber),(-3.47,2.011,sun)]:
        m.hoop((.0,.0,z),r,.296,c,15,5)
    m.orb((.0,.0,-9.443),1.328,sun,8,5)

def carp():
    o=Object("Skyfish")
    m=o.Silk
    fold(m)
    for s in (-1.,1.):
        scales(m,s)
        eye(m,s)
        wing(m,s)
        tails(m,s)
    fin(m,(4.62,51.11),[(-22.1,56.1),(-8.,69.16),(.531,72.121),(9.49,67.29),
                         (19.23,63.27),(26.981,58.69),(30.214,49.437)])
    fin(m,(65.71,34.48),[(55.34,39.55),(68.41,48.248),(83.341,55.616),(101.71,60.813),
                        (98.327,56.341),(91.233,46.01),(86.661,34.57),(91.237,23.41),(98.831,13.135),
                        (104.227,5.461),(86.226,11.461),(68.71,20.919),(56.72,30.232)])
    stays(m)
    o.done()

def reel():
    # Lacquered axle, single hand grip on the left and a rotating knob
    # on the right. The crook leads the string clear of the player's hands.
    o=Object("Carpstock")
    m=o.Held
    def cylinder(a,b,r,c):
        m.line((a,.0,.0),(b,.0,.0),r,c,17,axis=Y)
    cylinder(4.7,17.598,1.14,plum)
    cylinder(6.671,16.78,1.591,ochre)
    for i in range(10):
        cylinder(6.77+i,7.338+i,1.637,amber if i%2 else straw)
    for x in [5.62,6.21,16.91,17.49]:
        cylinder(x-.319,x+.328,1.91,sun if x>17.11 else deep)
    m.orb((17.71,.0,.0),1.62,'96311e',11,6)
    m.orb((18.432,.0,.0),1.144,sun,11,6)
    p=(.0,-5.18,9.87)
    m.tube([(5.61,.0,.0),(5.718,-2.77,5.136),(5.387,-4.02,8.29),
            (4.517,-4.317,9.071),(1.86,-4.967,9.641),(.9,-5.14,9.71)],
            [.721,.529,.462,.439,.361,.317],deep,8,2,axis=Y)
    m.hoop(p,1.036,.297,sun,16,6,X,V((.0,.789,.614)))
    m.hoop(p,.78,.142,ochre,14,5,X,V((.0,.789,.614)))
    o.done()
    o=Object("Carpwheel")
    m=o.Held
    cylinder(-4.35,4.37,3.923,cream)
    for i in range(-8,9):
        m.hoop((i*.438,.0,.0),3.963,.245,cream if i%3 else cloud,26,5,Y,Z)
    for s in [-1.,1.]:
        cylinder(3.99*s,4.77*s,6.512,'96311e')
        cylinder(4.68*s,4.821*s,5.894,cherry)
        m.hoop((4.752*s,.0,.0),6.421,.273,amber,32,5,Y,Z)
        m.hoop((4.863*s,.0,.0),4.939,.149,cream,28,5,Y,Z)
        cylinder(4.72*s,5.071*s,2.719,jade)
        cylinder(4.981*s,5.377*s,1.65,ochre)
        for i in range(7):
            t=i*TAU/7.
            m.orb((4.85*s,3.77*sin(t),3.77*cos(t)),(.216,.584,.561),sun,7,4)
    m.tube([(-5.1,.0,.0),(-5.621,.0,.0),(-5.761,.0,3.687),(-6.314,.0,4.41)],
           [1.344,1.281,.811,1.341],deep,9,2,axis=X)
    for a,b,r,c in [(-6.1,-15.11,.592,amber),(-6.88,-14.83,1.193,ochre),
                    (-7.2,-7.851,1.42,sun),(-13.84,-14.691,1.381,sun)]:
        m.line((a,.0,4.41),(b,.0,4.41),r,c,11,axis=Y)
    m.orb((-15.142,.0,4.41),1.197,'96311e',9,5)
    o.done()

def mooring():
    # The reel is not the stake. Its two cheeks rest on this small fork
    # at 103 cm so that the player can lift it off without moving the wood.
    o=Object("Fishfork")
    m=o.Joinery
    m.line((.0,.0,-16.),(.0,.0,91.06),4.19,wood,17)
    for j in range(8):
        z=j*10.4
        m.line((.0,.0,z),(.0,.0,z+10.44),4.47,cream if j%2 else scarlet,17)
        for k in [z+.39,z+9.92]:m.hoop((.0,.0,k),4.523,.146,amber,15,5)
    for z in [12.41,17.68,73.916,81.41]:
        m.hoop((.0,.0,z),4.834,.726,deep,18,6)
    m.box((.0,.0,88.49),(14.671,9.317,8.451),jade,edge=1.03)
    m.box((.0,.0,91.961),(18.701,10.321,2.373),ochre,edge=.78)
    for s in (-1.,1.):
        x=s*4.53
        for step in (-1.,1.):
            m.tube([(x,.0,92.),(x,step*3.14,96.02),(x,step*6.43,99.12),
                    (x,step*7.31,103.451)], [2.118,1.381,1.277,1.171],wood,9,2)
            m.orb((x,step*7.31,103.41),1.423,sun,9,5)
        m.tube([(x,6.719*sin(t*pi/22.),103.-6.71*cos(t*pi/22.)) for t in range(-11,12)],
               .721,deep,6,axis=X)
    m.box((.0,.0,62.433),(29.1,10.328,21.837),wood,edge=1.083)
    m.box((.0,.0,62.662),(27.56,11.331,20.421),deep,edge=1.217)
    for sign in (-1.,1.):
        y=sign*5.983
        for h in [-1.,1.]:
            m.box((.0,y,62.687+h*8.962),(25.17,.683,.514),amber,edge=.171)
        m.orb((-.53,y,62.616),(7.374,1.217,4.735),punch,14,8)
        m.orb((-6.218,y,63.011),(2.96,1.282,1.913),punch,11,6)
        m.orb((7.437,y,62.093),(2.834,1.39,5.191),amber,10,6,(.0,.041,.0))
        m.orb((-4.127,y+1.221*sign,63.571),(2.061,.482,2.061),cream,11,6)
        m.orb((-4.418,y+1.634*sign,64.014),(1.097,.466,1.097),deep,9,5)
        m.orb((-4.87,y+2.056*sign,64.597),.364,cream,6,4)
        for i in range(2):
            m.tube([(.87+i*2.33,y+1.11*sign,65.09),(2.+i*2.33,y+1.145*sign,62.71),
                    (.87+i*2.33,y+1.113*sign,60.233)],.426,cloud,5,3)
        for i in range(3):m.orb((-11.,y,64.5+2.*i),.531+.17*i,spray,7,5)
        m.line((.0,.0,29.),(11.771*sign,.0,-5.323),2.09,ochre,9)
    # A spare ring of line and a bead suspended below the sign.
    for j in range(4):
        m.hoop((5.31+j*.81,4.44,35.121+j*.63),(7.44,10.714),.758,
               cloud if j%2 else cream,24,5,X,Z,warp=lambda v,t:v+Y*(sin(3.*t+.661*j)+1.969*cos(.81*t)))
    m.line((.0,3.821,46.521),(7.631,7.34,47.031),.831,plum,7)
    m.orb((8.143,7.636,47.111),1.413,amber,8,5)
    for j in range(6):m.hoop((.0,.0,1.31+j*1.494),6.635,.953,straw,21,6)
    o.done()

def signal():
    # A split-bamboo staff on the left verge of the roof. Two eyelets
    # slide along the halyard, each just large enough to pass a knot.
    o=Object("Fishpole")
    m=o.Joinery
    for i in range(6):
        r=2.51-.126*i
        b=-9.+i*33.
        m.line((0,0,b),(0,0,b+33.12),r,'dc912e' if i%2 else 'f3ac48',13)
        m.hoop((0,0,b+1.03),r,.447,'a85628',13,6)
        m.hoop((0,0,b+2.81),r,.212,'ffd76f',13,5)
    for z in [.0,19.]:
        m.box((.0,-9.07,z),(10.31,18.7,7.317),border,edge=1.4)
        m.line((.0,.0,z-4.21),(.0,.0,z+4.21),4.012,deep,15)
        for j in (-3.38,2.97):m.hoop((0,0,z+j),4.14,.66,amber,15,5)
        m.orb((.0,4.19,z),1.32,cream,9,4)
    m.line((.0,.0,179.),(.0,.0,192.),3.116,jade,15)
    for z in [179.21,182.13,191.1]:m.hoop((0,0,z),3.081,.633,amber,18,5)
    m.orb((.0,.0,195.81),6.07,amber,16,10)
    m.orb((-2.29,-4.41,198.34),1.76,cream,8,6)
    for z in [10.,183.81]:
        m.line((0,0,z),(10.11,0,z),1.468,ochre,11,axis=Y)
        m.hoop((10.11,0,z),2.373,.961,deep,14,6)
    for x in [8.54,10.9]:
        m.line((x,0,10.),(x,0,183.81),.631,cloud,6)
    o.done()
    o=Object("Fishloop")
    m=o.Joinery
    m.hoop((.0,.0,.0),2.181,.773,ochre,14,6)
    m.line((.0,.0,-3.71),(.0,.0,3.71),1.994,cherry,11)
    m.line((1.1,0,0),(3.474,0,0),1.04,cream,9,axis=Z)
    m.hoop((3.95,0,0),1.761,.638,sun,13,5,X,Z)
    # A light cord runs to the swivel ring, 30.4 cm from the halyard.
    m.tube([(5.+i*2.54,.0,i*.281-1.279*sin(pi*i/10.)) for i in range(11)],
           .44,cream,6,2)
    m.orb((30.4,.0,2.81),1.243,rose,9,5)
    o.done()

def build():
    begin()
    carp()
    reel()
    mooring()
    signal()
    finish("props/skyfish")

if __name__=='__main__':build()
