"""Baking in Qinglan. The salt roll is made up of seven overlapping
turns. The pie's two families of strips actually weave over and under.
The glaze, crumbs, seeds and sheen use a second mask in vertex alpha.
No grids or artwork have to be downloaded to reproduce these models.
"""
from props import *

# Pastry mask values. Set a whole group before tessellating it.
BAKE=1.
CARAMEL=.83
FRUIT=.62
CREAM=.43
LINEN=.25
TRAY=.09

def butter(c,w):
    return shade(c,.92+.081*w)

def ceramic(o,center,w,d,h,base='288579'):
    with o.at(center):
        m=o.Frame
        m.rings([(0,w*.58,d*.58),(.27,w*.59,d*.59),(.76,w*.63,d*.63),
                 (1.46,w*.83,d*.84),(h-.3,w*.97,d*.97),(h,w,d),
                 (h+.38,w,d),(h+.48,w-.38,d-.38),(h-.12,w-.89,d-.89),
                 (h-.78,w*.84,d*.84),(1.81,w*.71,d*.71),(1.62,w*.54,d*.54)],
                 milk,32,1,paint=lambda p,t,k:pigment('d6965e','fff7d9',.38+.61*step(.16,.49,k)))
        for scale,dy,r,c in [(1.,.114,.35,base),(.927,-.153,.162,base),(.75,-.953,.088,'db9239')]:
            m.hoop((0,0,h+dy),(w*scale,d*scale),r,c,36,6)
        for j in range(16):
            a=TAU*j/16.
            m.orb((cos(a)*w*.883,sin(a)*d*.883,h-.306),(.27,.44,.168),base if j%2 else 'e96726',8,4,rot=(0,-.28,a))

def breadboard(o):
    # Beech serving board, with a rolled rim and narrow dark inlay.
    m=o.Furnish.paint(TRAY)
    rows=[(-2.8,13.94,9.03),(-2.49,14.95,9.67),(-1.62,15.81,10.06),
          (-.39,16.81,10.79),(.143,17.32,11.11),(.431,17.6,11.3),
          (1.24,17.96,11.551),(1.5,18.03,11.61),(1.73,17.94,11.47),(1.72,17.13,10.88)]
    tint=['8b4934','c77749','cf7542','e38a3d','a34125','e39048','df803a','ffb55f','ffcd7c','da8c4a']
    m.rings(rows,honey,44,1,power=.349,paint=lambda p,t,k:shade(tint[round(k*(len(rows)-1))],1.+.04*sin(18*t+4*k)))
    # Cloth cut from a red gingham napkin. The slightly longer corner at
    # the front falls across the lip. The reverse has a cream hem.
    m=o.Furnish.paint(LINEN)
    def cloth(i,j):
        x=i*1.341
        y=j*1.274
        front=step(-7.9,-10.35,y)
        side=step(13.,16.3,abs(x))
        drop=step(-10.81,-13.75,y)*(.43+.57*step(9.,-14.,x))
        shadow=1.-.42*(1.-step(.4,1.05,(x/16.1)**2+((y-.4)/7.)**2))
        z=2.24+.31*sin(.51*x+.39*y)*(.64*front+side*.43)+.046*cos(1.9*y+.871*x)
        v=(x+.29*front,y+.28*side-.16*cos(i)-.14*front+.34*drop,z-3.54*drop)
        return v,shadow*(1.-.23*drop)
    for j in range(-10,8):
        for i in range(-12,12):
            c=['fff4cd','ffb17c','d94531'][i%2+j%2]
            points=[]
            for u,v in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]:
                p,f=cloth(u,v)
                points.append(m.pt(p,shade(c,f)))
            m.face(*points)
    for j in [-9.94,-9.69]:
        m.tube([cloth(i,j)[0] for i in range(-12,13)],.146 if j< -9.8 else .067,milk,5)
    for i in [-11.82,11.82]:
        m.tube([cloth(i,j)[0] for j in range(-10,9)],.102,milk,5)
    m.paint()

def saltbread():
    o=Object("Saltbread")
    breadboard(o)
    m=o.Furnish
    def surface(u,t,layer=1.,extra=0.):
        v=abs(u)
        x=15.89*u
        # The flat part of each layer lies on the cloth.
        r=1.-.685*v**1.78
        r*=step(1.036,.89,v)**.517
        r=max(r,.061)
        y=1.271-5.17*v*v
        section=V((.62*u,1.,0.)).normalized()
        saw=.053*cos(8.*t+.5+u*4.)+.091*sin(t*4.+u*17.)
        h=(5.86*r+saw)*layer
        w=(7.58*r+saw)*layer
        dy=-cos(t)*(w+extra)
        z=2.457+r*4.34-sin(t)*(h+extra)
        z=2.37+.5*(z-2.37+sqrt((z-2.37)**2+.167))
        return V((x,y,z))+section*dy
    # The roll is coiled from the thinner ends towards the central fold.
    edges=[-1.008,-.869,-.635,-.327,.301,.632,.878,1.008]
    def boundary(i,t):
        u=edges[i]
        d=.107*sin(t+.04)+.026*cos(t*2.)
        return u+(1.-u*u)*((.36 if u>=.0 else -.36)*d+.079*cos(t+.31))
    for j in [0,6,1,5,2,4,3]:
        prev=None
        side=abs(3-j)/3.
        for k,r in [(0.,.866),(.053,.974),(.132,1.008),(.279,1.044),(.46,1.061),(.65,1.053),(.847,1.018),(.93,.996),(.97,.967),(1.,.861)]:
            row=[]
            for i in range(41):
                t=TAU*i/41.
                s=mix(boundary(j,t),boundary(j+1,t),k)
                u=s+(k-.5)*(.062+.044*side)
                if j==0 or j==6:u=clamp(u,-1.007,1.007)
                p=surface(u,t,r+.023*(1.-side))
                top=step(.1,1.,-sin(t))
                c=pigment('aa3e1a','ffc45f',.84-.527*top-.36*step(4.,2.36,p.z)+.13*(.5+sin(t*6.-11.*s)*.4))
                c=pigment(c,'ffe494',.31*step(.52,.07,k)+.24*step(.79,.94,k))
                c=pigment(c,'853116',.67*(1.-step(.023,.114,k)+step(.92,1.,k)))
                c=pigment(c,'ffb151',.25*(1.-side))
                c=shade(c,1.+.053*sin(14.*t+8.2*s)+.074*cos(36.*u+.8*t))
                row.append(m.pt(p,c))
            if prev is not None:m.bridge(prev,row)
            else:m.close(row,True)
            prev=row
        m.close(prev)
    # Brush strokes of melted butter over the domed folds.
    m.paint(CREAM)
    for a,b,u,w in [(-2.02,-1.83,-.042,.81),(-2.34,-1.87,-.464,.69),(-2.29,-1.66,.461,.67),
                     (-2.43,-2.12,-.121,.62),(-2.66,-2.48,.519,.276),(-2.41,-2.16,.742,.358)]:
        m.tube([surface(u+sin(k*pi)*.013,mix(a,b,k),1.087,.019) for k in (0,.28,.69,1.)],
               [.028,.267*w,.214*w,.02],'ffd28a',5,2)
    rng=random.Random(7542)
    for i in range(49):
        a=rng.uniform(-2.51,-.72)
        u=rng.uniform(-.691,.691)
        col=rng.choice(['fff9d8','ffedbd','fffef1'])
        p=surface(u,a,1.072,.056)
        d=rng.uniform(.104,.316)
        m.orb(p,(d,d*1.38,d*.894),col,6,4,rot=(a,d*2.,a*3.),power=.434,tilt=.721)
    m.paint(TRAY)
    for cx,cy in [(10.,-8.2),(-6.,-8.3),(11.,6.),(-13.,5.3)]:
        for j in range(4):
            x=cx+rng.uniform(-1.7,1.66)
            y=cy+rng.uniform(-1.11,1.127)
            m.orb((x,y,2.427),(rng.uniform(.11,.46),.196,.197),'be6324' if j%2 else 'ed9a41',6,3)
    o.done()


def flesh(m,p,a,w,d,h,yaw=0.):
    # A segment of fruit, warm orange skin and translucent flesh.
    m.paint(FRUIT)
    m.orb(p,(w,d,h),'e87319',13,7,(0.,a,yaw),.91,lambda v,t,s:pigment('b72814','ffba34',.39+.436*sin(s)+.189*cos(t-yaw)))
    m.paint(CREAM)
    normal=V((cos(yaw)*sin(a),sin(yaw)*sin(a),cos(a)))
    gleam=V(p)+normal*(h-.032)
    m.orb(gleam,(w*.29,d*.138,h*.137),'ffdd82',9,4,(0.,a,yaw))
    m.paint()

def roll():
    # A continuous, plump spiral lamination. Build a ribbon in polar
    # coordinates so that its seam stays caramel-side up across two turns.
    o=Object("Roll")
    m=o.Furnish
    m.paint(CARAMEL).rings([(.09,7.57,7.74),(.73,8.31,8.22),(2.17,8.56,8.51),
             (6.36,7.53,7.54),(7.57,6.25,6.24),(9.86,3.32,3.01),(10.2,2.01,2.11)],
             'b95823',30,paint=lambda p,t,k:pigment('82260e','ffc563',.12+sin(3.14*k)*.36))
    def pin(t):
        a=1.07+TAU*2.232*t
        length=8.647*(1.-t)+.283
        out=V((cos(a),sin(a),0))
        pos=out*length+V((.193*sin(a*2.),-.146*cos(a),.0))
        width=(2.126+.127*cos(a*3.281)-.234*t)*(.517+.522*step(.0,.061,t))*(1.-.693*step(.949,1.,t))
        top=7.961+5.01*t+.373*cos(a+.41)+.366*sin(t*7.1)+.276*sin(17*t)
        depth=(top-.299)*.5
        return pos,out,width,depth
    def steam(t,a):
        pos,n,w,d=pin(t)
        dr=w*signpow(cos(a),1.051)
        z=.291+d*(1.+signpow(sin(a),.804))+.598*step(.86,.67,t)*cos(a)
        return pos+n*dr+V((.0,.0,max(.161,z)))
    prev=None
    m.paint(BAKE)
    for i in range(101):
        t=i/100
        lid=pin(t)[3]*2.
        row=[]
        for j in range(23):
            a=TAU*j/23
            p=steam(t,a)
            edge=step(-.35,-.81,cos(a))
            hot=step(.36,.891,p.z/lid)
            bump=.053*cos(116.*t+sin(4.1*a))+.056*sin(57.*t-3.*a)
            spots=.033*sin(83.*a-44*t)
            toast=.76-.47*hot-.39*step(2.71,.031,p.z)+bump+spots-.23*edge
            c=pigment('943114','ffc259',toast)
            c=pigment(c,'ffd18d',step(.3,.97,sin(a))*.196)
            c=pigment(c,'822d12',.64*step(.157,.011,t)+.39*step(.841,.24,sin(a))*hot)
            row.append(m.pt(p,c))
        if prev is None: m.close(row)
        else: m.bridge(prev,row,flip=True)
        prev=row
    m.close(prev,True)
    # Marmalade peeks through the hot crust. A narrow loop of sugar
    # follows the highest turn and runs as far as the outside edge.
    m.paint(FRUIT)
    arc=[.074+i*.52/68 for i in range(69)]
    m.tube([steam(t,2.31)+V((0,0,.117)) for t in arc],
           [.364+.119*sin(t*76.) for t in arc],'ba3c0e',7,axis=Z,ratio=2.057,
           paint=lambda p,a,t:pigment('982511','ff8c19',.595+.37*sin(a)+.15*sin(54*t)))
    m.paint(CREAM)
    def icing(t): return steam(t,1.427+sin(t*17.693)*.13)-Z*.013
    for start,end in [(.116,.545),(.591,.934)]:
        arc=[mix(start,end,i/48) for i in range(49)]
        widths=[.443+.133*cos(t*35.)+.093*sin(t*74.) for t in arc]
        m.tube([icing(t) for t in arc],widths,'ffefb5',9,axis=Z,ratio=1.572,
               paint=lambda p,a,t:pigment('ecad57','fff4ce',.612+.43*sin(a)))
        for i in [0,-1]: m.orb(icing(arc[i]),widths[i],'ffefb5',7,4)
    # A little hill of candied apricot, mint, and sliced almonds.
    flesh(m,(-.437,.181,12.249),-.216,3.137,2.867,1.917,.49)
    for j,d in enumerate([(.913,.287,.28),(.368,.868,.241)]):
        p=V((1.211,.772,12.846))
        axis=V(d).normalized()
        loft=Z.cross(axis)
        m.paint(FRUIT)
        m.tube([p,p+axis*1.27+Z*.71,p+axis*2.78+Z*.96,p+axis*4.141+Z*.556],
               [.11,.922,1.166,.022],'80bb32' if j==0 else '498d32',7,2,axis=loft,ratio=.267)
        m.tube([p,p+axis*1.27+Z*.952,p+axis*2.78+Z*1.271,p+axis*4.052+Z*.599],
               [.09,.125,.091,.02],'d6dd59',4,2,axis=loft)
    m.paint()
    rng=random.Random(37)
    for t in [.246,.26,.334,.379,.514,.654,.668,.844,.711]:
        a=1.82+rng.uniform(-.4,.36)
        mid=steam(t,a)
        m.paint(CREAM).orb(mid,(.441,.794,.239),'f8ce8a',8,5,
                          (.29*sin(5.*t),-.24,56.2*t),.71)
    for i in range(28):
        t=rng.uniform(.058,.779)
        a=rng.uniform(.696,2.111)
        r=rng.uniform(.066,.194)
        m.orb(steam(t,a),(r,r*1.26,r*.864),'fff2c0' if i%3 else 'ffca5d',5,3,power=.516)
    m.paint()
    o.done()

def kneaded():
    o=Object('Dough')
    m=o.Furnish
    # A low, asymmetrical mound. Keep the top tangent profile in sync
    # with the rolling pin's contact radius in systems/rolling.gd.
    rings=[(.11,5.7,5.22),(.22,7.36,7.02),(.679,8.416,7.936),
           (1.98,9.147,8.431),(3.441,9.003,8.43),(5.1,8.426,7.89),
           (6.56,7.46,6.916),(7.871,5.045,4.637),(8.46,2.811,2.526),(8.59,.431,.472)]
    def hollow(p,t=0,k=0):
        cuts=abs(.761*p.x-.649*p.y-.27*cos(.38*p.x)+.174)
        p.z-=.386*step(6.45,7.,p.z)*step(.857,.013,cuts)
        return p+V((.114*cos(3.71*t),-.135*sin(2.89*t),.065*sin(t*3.)))
    def skin(p,t,k):
        return pigment('ad6126','ffe9ae',.24+.703*step(.0,.561,k)+.077*sin(4.77*t+2.11*k))
    m.paint(BAKE).rings(rings,'f9db94',32,smooth=2,warp=hollow,paint=skin)
    path=[(-4.193,-4.54,7.196),(-2.17,-2.67,8.186),(-.426,-.063,8.373),
        (1.74,2.339,8.253),(3.42,4.36,7.591)]
    m.tube(path,[.023,.443,.572,.472,.017],'c97a32',8,3,axis=Z,ratio=1.41,
           paint=lambda p,t,k:pigment('c4732b','eeaa59',.579+.39*sin(2.6*t)))
    for side in [-1,1]:
        pts=[(x+side*.497,y-side*.362,z+.101*side+.165) for x,y,z in path]
        m.tube(pts,[.043,.321,.348,.417,.036],'ffe8ac',7,3,axis=Z,ratio=1.29)
    o.done()

def pin():
    o=Object("Rolling")
    m=o.Frame
    def grain(a,t,k):
        c=pigment('b05f23','ffd285',.671+.107*sin(6.*t+7.1*k)+.061*sin(17.*t-6.41*k))
        return pigment(c,'b97529',.9*step(.116,.02,k)+.9*step(.886,.96,k))
    q=[(-21.31,.06),(-21.31,3.59),(-21.15,3.89),(-20.78,4.06),
        (-18.66,4.1),(-9.41,4.1),(.0,4.1),(9.41,4.1),(18.66,4.1),(20.78,4.06),
        (21.15,3.89),(21.31,3.59),(21.31,.06)]
    m.tube([(d,0,0) for d,r in q],[r for d,r in q],honey,n=24,axis=Y,paint=grain)
    for s in [-1,1]:
        q=[(20.83,1.318),(21.83,1.406),(22.18,1.974),(23.42,2.08),
            (24.69,1.813),(27.81,1.691),(29.36,1.992),(30.63,1.811),(31.79,.818),(31.91,.084)]
        m.tube([(s*d,0,0) for d,r in q],[r for d,r in q],wood,n=13,axis=Z,
               paint=lambda p,t,k:pigment('7c371e','db8040',.531+.21*sin(7.*t)+.145*cos(19*k)))
        for x,w in [(19.09,.172),(19.71,.084)]:
            m.hoop((s*x,0.,0.),4.073,w,'a95523',25,5,Y,Z)
        m.hoop((s*22.932,.0,.0),2.026,.214,'e6a744',15,5,Y,Z)
        m.hoop((s*30.18,.0,.0),1.934,.175,'efab52',15,5,Y,Z)
    o.done()

def apricot_pie(braid=False):
    o=Object("Braiding" if braid else "Pie")
    m=o.Furnish
    # The optional workbench copy marks each course in the first UV
    # component. It's the same geometry as the one served at the counter.
    start=0
    def stamp(layer):
        nonlocal start
        if not braid: return
        for q in range(start,len(m.uv)):
            advance=layer(q) if callable(layer) else layer
            m.uv[q]=(advance,0.)
        start=len(m.uv)
    # Twenty crimps, paler along the upper face.
    edge=[(.111,8.94,8.94),(.69,9.54,9.54),(1.45,10.38,10.38),(4.74,11.471,11.471),
            (5.37,11.86,11.86),(6.048,11.85,11.85),(6.67,11.46,11.46),(6.58,10.26,10.26),
            (5.98,9.75,9.75),(5.55,9.36,9.36)]
    def scallop(p,t,k):
        u=cos(20*t+.38*k)*(.183+.397*step(.0,.81,k))
        p.z+=(u*.45+.094*sin(13*t))*step(.089,.27,k)
        p.xy+=V((sin(t)*u,-cos(t)*u))
        return p
    def paint(p,t,k):
        f=.48*step(0.,.36,k)+.139+.27*cos(20*t+.36*k)+.16*step(.53,.833,k)-.21*step(.78,1.,k)
        return pigment('913319','ffbf4a',f)
    m.paint(BAKE).rings(edge,'d68028',80,1,warp=scallop,paint=paint)
    stamp(.0)
    m.paint(FRUIT).orb((0,0,5.746),(10.31,10.31,2.577),'e44512',24,9,
        grad=lambda v,t,a:pigment('b72412','ff8522',.177+.476*cos(8*t)+.277*sin(a)))
    stamp(1.)
    for i in range(9):
        a=i*TAU/9+.94
        flesh(m,(6.7*cos(a),6.7*sin(a),6.838),.244,3.35,2.291,1.616,a)
        stamp(2.+.063*i)
    for i in range(4):
        a=i*TAU/4-.8
        flesh(m,(2.9*cos(a),2.9*sin(a),7.46),.063,2.28,2.132,1.63,a)
        stamp(2.+.063*(i+9))
    m.paint(CARAMEL)
    m.hoop((0,0,6.115),10.97,.481,'ac4519',44,7)
    stamp(.0)
    # Weave perpendicular strips. The two Z curves are complementary
    # between crossings. A little caramel runs down alternate strips.
    for col in (0,1):
        for k in range(-2,3):
            x=4.016*k
            limit=sqrt(11.68**2-x*x)
            def way(y):
                l=(x*x+y*y)**.5
                up=.586*cos(y*pi/4.016+k*pi+col*pi)
                z=9.536-.01841*l*l+up*(1.-step(8.94,11.717,l))-.58*step(10.75,11.686,l)
                return V((x+.08*cos(y*1.09),y,z))
            row=[way(mix(-limit,limit,j/28.)) for j in range(29)]
            def brush(v,t,along):
                ww=.49+.33*(1.-abs(sin(t)))+.08*cos(17*along+k*4.71)
                ww+=.157*step(7.48,8.883,v.z)-.276*step(.39,.489,abs(along-.5))
                return pigment('ab4419','ffc862',ww)
            with o.at((0,0,0),.68+col*pi*.5):
                m.tube(row,[.828+.088*cos(j*4.116+k) for j in range(29)],'ffd665',8,axis=X,ratio=.559,paint=brush)
            def braid_time(i):
                v=V(m.v[i])
                a=.68+col*pi*.5
                along=100.*(v.y*cos(a)-v.x*sin(a))
                u=clamp(.5+along/(2.*limit))
                if (k+col)%2: u=1.-u
                return 3.+col+.104*(k+2)+.375*u
            first=start
            stamp(braid_time)
            if braid:
                # UV0.x is the rapid recipe. The second component is a
                # separate coordinate for drawing strips by hand, going
                # away from the player and then across to the right.
                for j in range(first,len(m.uv)):
                    layer=m.uv[j][0]
                    u=clamp((layer-3.-col-.104*(k+2))/.375)
                    if k%2: u=1.-u
                    m.uv[j]=(layer,k+2+.8125*u)
    # Gold brown twists frame the lattice. Lightly dust the crust with sugar.
    m.paint(BAKE)
    for s in (-1,1):
        row=[]
        for i in range(101):
            t=TAU*i/100.
            r=11.307+s*.46*sin(t*14.)
            row.append((r*cos(t),r*sin(t),6.761+.46*s*cos(t*14.)))
        m.tube(row,.687,'ed862a',7,axis=Z,paint=lambda p,t,k:pigment('b34620','ffc660',.32+.52*step(6.1,7.4,p.z)))
    rng=random.Random(243)
    m.paint(CREAM)
    for j in range(24):
        t=TAU*j/24+.037
        d=rng.uniform(.108,.276)
        m.orb((11.337*cos(t),11.337*sin(t),7.386+.387*abs(cos(t*14.))),(d,.79*d,.56*d),'ffe196',6,3)
    stamp(5.)
    m.paint()
    o.done()
