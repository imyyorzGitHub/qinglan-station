"""Seams, pintucks, hems and hand-rolled neckerchief for the protagonist."""
from atelier import *

def sleeve(o,m,side):
    # Radial folds twist between the gathered cuff and the shoulder seam.
    # The cloth is shaped in 3D so the shade breaks up as she lifts an arm.
    def ridges(t,k):
        a=t*side+.208+.296*k+.127*sin(t*2.*side+k*3.7)
        f=(.48+.52*cos(a*7.+.243*sin(t*3+k*6)))
        return f*f*(1.-step(.13,.731,k))+.74*(.5+.5*sin(a*9.-k*6.))**3*step(.312,.911,k)
    def pleat(v,t,k):
        hollow=ridges(t,k)
        depth=step(.03,.199,k)*(1.-step(.79,.99,k))
        w=(.437*sin(t*4.0+.42*sin(k*7.1))+.194*cos(t*9.-k*4.1))*depth
        w-=.983*hollow*depth
        return v+V((sin(t)*w,-cos(t)*w,depth*(.412*sin(7*t)+.422*hollow)))
    def tint(p,t,k):
        shade0=.448*step(.38,.13,k)+.47*ridges(t,k)
        return pigment(o.linen,'ba875c',shade0*.756)
    m.rings([(91.75,4.02,4.35,17.42*side,.08),(94.11,4.51,4.97,17.47*side,.12),
        (95.49,6.49,6.61,17.18*side,.12),(98,7.31,7.17,16.91*side,.08),
        (101.8,6.99,6.86,16.4*side,0),(106.6,6.49,6.12,15.5*side,.0),
        (108.71,5.27,5.09,14.73*side,.21),(109.68,3.41,3.92,13.81*side,.13),
        (109.92,1.42,1.82,13.29*side,.0)],o.linen,42,smooth=3,warp=pleat,paint=tint)
    # Twice-turned edge. A thin thread lies inside the fold, with a tiny
    # shell button on the outer arm.
    m.rings([(90.792,4.091,4.23,17.63*side,.06),(91.127,4.986,5.071,17.63*side,.06),
        (91.607,5.032,5.119,17.601*side,.06),(93.42,5.14,5.29,17.515*side,.03),
        (94.114,5.378,5.531,17.432*side,.02),(94.617,5.316,5.43,17.399*side,.02),
        (94.96,4.97,4.97,17.4*side,.11)],o.linen,26,smooth=2,
        paint=lambda p,t,k:pigment('d2a07c',o.linen,step(.0,.443,k)))
    m.hoop((17.506*side,.052,94.013),(5.37,5.5),.119,'d3a07b',24,5)
    m.hoop((17.609*side,.051,91.768),(5.011,5.163),.081,'efd1ad',24,5)
    m.orb((22.582*side,-.06,92.861),(.399,.821,.859),'e3b570',8,5)
    m.orb((22.741*side,-.06,92.973),(.276,.647,.656),'ffdf94',8,5)

def neckerchief(o,m,lines):
    m.set("Chest")
    def drape(p,t,k):
        drop=max(cos(t),.0)**4
        p.z-=3.1*drop+.32*sin(2*t+2.21*k)+.19*cos(t*5.+.76*k)
        ripples=.265*sin(t*3.0+k*2.5)+.113*cos(t*7.-k*3.7)
        return p+V((sin(t)*ripples,-cos(t)*ripples,.0))
    edge=pigment(o.coat,'40151c',.494)
    face=pigment(o.coat,'ffbc79',.207)
    def color(p,t,k):
        f=.713+.169*cos(k*13.74)+.171*sin(t*3.+k*6.183)+.06*sin(t*10.)
        f+=.28*exp(-((k-.51)/.061)**2)-.419*exp(-((k-.4)/.033)**2)
        f-=.121*exp(-((k-.711)/.044)**2)
        return pigment(edge,o.coat,f)
    m.rings([(107.96,8.64,8.32),(108.74,9.741,9.407),(109.54,10.151,9.673),
        (110.21,10.118,9.467),(110.83,9.437,8.711),(111.155,9.552,8.859),
        (112.47,9.284,8.57),(113.161,8.887,8.518),(113.911,8.082,7.411),
        (114.44,7.015,6.356),(114.337,6.079,5.521)],o.coat,34,smooth=2,warp=drape,paint=color)
    # The gathered lines travel with the same bias as the cloth.
    m.set('Scarf')
    m.orb((.051,-9.882,106.413),(2.236,2.071,2.126),o.coat,16,8,(.41,.16,.121))
    m.tube([(-1.71,-10.67,106.36),(-1.11,-11.74,106.291),(.29,-11.952,106.667),(1.64,-11.114,107.654)],
           [.041,.103,.19,.024],face,n=5,res=3,axis=Z,ratio=.52)
    m.tube([(-1.16,-11.493,105.539),(-.411,-11.942,105.299),(.674,-11.941,105.646),(1.739,-11.105,106.079)],
           [.029,.133,.107,.028],edge,n=5,res=3,axis=Z)
    def tail(points,width,tone):
        m.tube(points,width,tone,n=10,res=4,axis=X,ratio=.354,
               paint=lambda p,t,k:pigment(edge,tone,.67+.331*cos(t*2.+k)+.08*sin(t*7.-k*5.)))
    tail([(-.62,-10.217,106.6),(-2.23,-10.863,105),(-3.4,-11.461,102.3),
          (-4.97,-11.55,100.83),(-6.67,-11.707,99.36)],[.82,1.74,1.766,1.216,.02],o.band)
    tail([(.72,-10.291,106.79),(1.36,-11.237,104),(2.76,-11.671,101.53),
          (3.9,-11.769,99.86),(4.446,-12.262,97.019)],[.736,2.194,1.994,1.377,.028],o.coat)
    lines.set("Scarf")
    lines.tube([(-.91,-11.513,105.81),(-1.64,-11.704,104.02),(-3.3,-12.13,102.23)],
               [.06,.125,.016],edge,n=5,res=3)
    lines.tube([(.96,-11.95,105.552),(1.41,-12.039,104.8),(2.73,-12.265,102.2)],
               [.05,.127,.013],edge,n=5,res=3)

def slide(o,p):
    # Tension travels along the back of the shoulder strap. The
    # section under the arm stays close to the waist.
    ring=step(-15.91,-19.23,p.x)*step(-.46,3.14,p.y)
    rear=step(4.13,8.41,p.y)*step(108.26,86.31,p.z)
    follow=max(ring,rear)
    weights={k:w*(1.-follow) for k,w in o.body_weight(p).items()}
    weights['Pouch']=follow
    return weights

def satchel_strap(o,path):
    """The width follows the curvature of the chest, then turns flat across
    the shoulder and back. Stay stitches sit on the actual outside edge."""
    def attached(p):return slide(o,p)
    flat=o.folds.set(attached)
    metal=o.metal.set(attached)
    centres=list(map(V,curve(path,4)))
    edges=[[],[]]
    profile=[(0.,.41),(.69,.393),(.924,.362),(1.,.22),(1.,-.221),(.811,-.31),
             (-.819,-.33),(-1.,-.216),(-1.,.229),(-.924,.362),(-.69,.393)]
    for i,c in enumerate(centres):
        before=centres[max(0,i-1)]
        after=centres[min(len(centres)-1,i+1)]
        along=(after-before).normalized()
        guide=V((c.x*.467,c.y,max(.0,c.z-99.7)*1.238)).normalized()
        side=along.cross(guide).normalized()
        out=side.cross(along).normalized()
        lift=.14+.596*step(97.,103.62,c.z)
        if c.y>0.:lift+=.279
        c=c+lift*out
        loop=[]
        for u,d in profile:
            tint=pigment('57281b','aa5932',step(-.29,.426,d))
            loop.append(flat.pt(c+side*(u*1.803)+out*(d-.097*u*u),tint))
        if i:flat.bridge(prev,loop)
        else:flat.close(loop,True)
        prev=loop
        for j,s in enumerate((-1,1)):
            edges[j].append(c+side*(1.373*s)+out*.366)
        if i in [24,58]:
            metal.set(attached(c))
            # A square brass slide with an inner prong and a leather loop.
            def p(a,b,d=.634):return c+along*a+side*b+out*d
            for s in (-1,1):
                metal.line(p(-2.165,2.067*s),p(2.165,2.067*s),.287,'dd8b36',8)
                metal.line(p(2.165*s,-2.067),p(2.165*s,2.067),.292,'ffa934',8)
                for t in (-1,1):metal.orb(p(2.165*s,2.067*t),.298,'ffc052',8,5)
            metal.line(p(-.816,-2.026),p(-.816,2.026),.231,'d67f2b',6)
            metal.tube([p(-.89,.0),p(-.24,.0,.964),p(1.92,.0,.981),p(2.249,.0,.841)],
                       [.194,.207,.165,.081],'ffb842',n=6,res=2)
            for k in (-4.7,-6.56):
                metal.orb(p(k,.0,.47),(.184,.16,.187),'502b1d',7,4)
    flat.close(prev)
    for edge in edges:
        flat.tube(edge,.046,'edba6c',n=4)
