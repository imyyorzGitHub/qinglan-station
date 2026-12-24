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
    o=Object("Roll")
    m=o.Furnish
    base=[(.04,7.4,7.6),(.46,8.9,8.7),(1.23,9.3,9.7),(3.81,9.75,10.06),(5.5,9.4,9.7),
        (7.34,8.8,8.91),(8.2,8.05,8.1),(8.86,7.19,7.36),(9.29,5.31,5.5),(9.76,2.13,2.41)]
    def crust(p,t,k):
        v=.68*step(.0,.35,k)+.04+.09*cos(t*7.+k*6.)-.39*step(.517,1.,k)
        return pigment('8e3216','ffbb57',v)
    def lopsided(p,t,k):
        f=.197*sin(t*3.91+1.7*k)+.087*sin(t*9.-.749)
        p.z+=step(.32,.61,k)*cos(t*2.13)*.37
        return p+V((sin(t)*f,-cos(t)*f,.0))
    m.rings(base,'bf4921',36,2,warp=lopsided,paint=crust)
    # A continuous spiral tucked into itself. Each seam casts a baked-in
    # ochre shadow into the preceding one. The cut side is a little paler.
    def center(t):
        a=t*TAU*2.171+.85
        rad=(1.-t)*8.842
        return V((rad*cos(a),rad*sin(a),5.81+t*5.25+sin(t*pi)*1.49-.53*cos(14*t)))
    def width(t): return 2.634*(1.-.426*t)*(.61+.39*step(.0,.063,t))
    def baked(p,t,k):
        f=.36+.394*step(.0,.86,sin(t))+.21*step(.0,.39,-cos(t))
        f-=.57*step(.847,1.,sin(t-1.11))
        f+=.108*sin(31.*k)
        return pigment('883315','ffba4c',f)
    m.paint(CARAMEL)
    parts=[i/88 for i in range(89)]
    m.tube([center(t) for t in parts],[width(t) for t in parts],'fda73e',14,axis=Z,ratio=1.117,paint=baked)
    # Drizzle that follows the spiral, with a little run at the edge.
    ys=[.092+.789*i/57. for i in range(58)]
    def sugar(t):
        return center(t)+Z*(width(t)*.96)+V((.237*cos(23*t),.172*sin(22*t),.0))
    m.paint(CREAM)
    glaze=[.497+.135*sin(35*t)+.12*cos(53*t)+.11*cos(11.*t) for t in ys]
    m.tube([sugar(t) for t in ys],glaze,'fff0bd',8,axis=Z,ratio=1.53)
    for i in [0,-1]:
        m.orb(sugar(ys[i]),(.74,.63,glaze[i]),'fff0bd',8,5)
    for j in [0,1,3]:
        a=-1.5+.353*j-.21*j*j
        start=V((8.84*cos(a),9.07*sin(a),7.07))
        middle=V((9.29*cos(a),9.58*sin(a),6.54))
        end=V((9.68*cos(a-.021),10.*sin(a-.021),4.84-.533*j))
        m.tube([start,middle,end],[.27,.362,.217],'ffdb93',6)
        m.orb(end,(.311,.323,.422),'ffe5a2',7,4)
    # Candied half and paper-thin toasted almonds.
    flesh(m,(-.361,-.282,12.02),-.07,2.878,2.622,1.774,.53)
    for x,y,z,t in [(3.46,-1.498,11.32,.75),(-3.424,1.903,11.88,-.61),(-4.237,1.02,11.53,.22),
                    (1.913,-3.586,11.617,-.98),(-.918,-4.333,11.18,.16)]:
        m.paint(CREAM).orb((x,y,z),(.73,1.243,.194),'ffdf93',9,5,(.16,.244,t),.867)
    m.paint()
    o.done()

def apricot_pie():
    o=Object("Pie")
    m=o.Furnish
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
    m.paint(FRUIT).orb((0,0,5.746),(10.31,10.31,2.577),'e44512',24,9,
        grad=lambda v,t,a:pigment('b72412','ff8522',.177+.476*cos(8*t)+.277*sin(a)))
    for i in range(9):
        a=i*TAU/9+.94
        flesh(m,(6.7*cos(a),6.7*sin(a),6.838),.244,3.35,2.291,1.616,a)
    for i in range(4):
        a=i*TAU/4-.8
        flesh(m,(2.9*cos(a),2.9*sin(a),7.46),.063,2.28,2.132,1.63,a)
    m.paint(CARAMEL)
    m.hoop((0,0,6.115),10.97,.481,'ac4519',44,7)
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
    m.paint()
    o.done()
