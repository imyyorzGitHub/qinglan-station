"""Layered sea cliffs for the views from the hill, roofs and mail boat.

The shoreline, terraces and crowns are intentionally separate shapes.
The local negative Y axis faces the island. Facades go toward the sea.
"""
from props import *

def scallop(x,y):
    return (.37*sin(x*.41+.76*y)+.27*cos(x*.82-y*.7)+.18*cos(1.26*y-1.39*x+.4)
            +.12*sin(1.61*y+2.16*x)+.06*cos(3.49*x-2.96*y))

def bluff(m,p,extent,c,axis=0.):
    x,y,z=p
    w,d,h=extent
    s=rnd(.17,.63)
    points=[]
    bottom=[]
    for i in range(6):
        t=i*TAU/6+axis
        r=rnd(.79,1.19)
        u=x+w*r*sin(t)
        v=y-d*r*cos(t)
        top=z+h*(.74+.23*cos(t+.37)+rnd(-.13,.11))
        bottom.append(m.pt((u-.31*w,v-.12*d,z-.43*h),shade(c,rnd(.53,.76))))
        points.append(m.pt((u+(x-u)*s,v+(y-v)*s,top),shade(c,rnd(.93,1.29))))
    m.bridge(bottom,points)
    m.close(points)

def cluster(m,spot,wide,height,palette):
    x,y,z=spot
    c=choice(palette)
    r=rnd(.84,1.26)*wide
    sway=r*rnd(-.33,.26)
    # Contrasting blue-green understorey with a spot of light on each crown.
    lo=[];hi=[]
    for i in range(7):
        a=TAU*(i/7+.047)
        s=rnd(.87,1.17)
        u=r*sin(a)*s
        v=-r*cos(a)*s
        lo.append(m.pt((x+u,y+v,z-.41*height),shade(c,.64-.17*sin(a))))
        hi.append(m.pt((x+u*.83+sway*.55,y+v*.88,z+height*rnd(.59,.83)),shade(c,1.038-.273*sin(a))))
    m.bridge(lo,hi)
    center=m.pt((x+sway,y,z+height),pigment(c,'b7cc65',rnd(.19,.57)))
    for i in range(7):m.face(hi[i],hi[(i+1)%7],center)

def hillside(o,spot,r,h,index=-1):
    # A stand of trees curves along the local contour of a distant island.
    # The patch wraps the shaded, solid mound. Its top edge follows the
    # silhouette of the individual tree crowns, even in a grazing view.
    x,y,z=spot
    a=-.86*atan2(x,9200.+y)+rnd(-.241,.241)
    tile=index if index>=0 else choice([0,0,2,2,2,3,1] if x*.37+scallop(x,y)>0 else [0,2,1,1,3,3])
    if tile==1:r*=.938;h*=1.094
    elif tile==3: r*=1.126;h*=.951
    elif tile==2: r*=1.017;h*=.931
    h=min(h,r*1.44)
    r*=1.076
    tint=choice(['f9fbdf','e5f6fc','fdebc4','fcffdb','deeddf','e2fef1'])
    m=o.Woods
    base=V((x,y,z))
    sweep=V((cos(a),sin(a),.0))
    out=V((sin(a),-cos(a),.0))
    ratio=rnd(.961,1.155)
    pale=step(-80.,1700.,z)
    dye=pigment('ace2ec',tint,rnd(.49,.92)+pale*.123)
    stem=rnd(-.351,.32)*r
    row=None
    if o.name.endswith("Mini"):
        # A single painted grove at distance. Keep the slope, taper, dye
        # and silhouette of the full mesh without its solid inner layers.
        for t in (.0,1.):
            now=[]
            for u in (-1.,1.):
                d=base+sweep*(r*u*ratio+t*stem)+out*(r*.251)+Z*h*(t*1.871-.683)
                uv=((tile%2+.5+u*.493)*.5,(1-tile//2+.5+(t-.5)*.987)*.5)
                now.append(m.pt(d,shade(dye,.74+.28*t),uv))
            if row: m.bridge(row,now,False)
            row=now
        return
    with o.at(spot,a):
        core=choice(['2c704f','326c5b','386847','3a7159','4e8240'])
        # The furthest grove is many crowns deep. Give each crown a solid
        # core for grazing views but omit rings hidden by its own leaves.
        solid=o.Far
        foot=solid.pt((0,0,-.686*h),shade(core,.698))
        crown=solid.pt((stem*.57,0,.917*h),shade(core,1.19))
        ring=[]
        for j in range(5):
            b=TAU*j/5
            ring.append(solid.pt((r*.788*sin(b)+stem*.171,-r*.598*cos(b),.258*h),shade(core,.911-.071*cos(b))))
        for j in range(5):
            solid.face(foot,ring[j],ring[j-1])
            solid.face(crown,ring[j-1],ring[j])
    for t in (.0,.471,1.):
        now=[]
        for u in (-1.,0.,1.):
            d=base+sweep*(r*u*ratio+t*stem)+out*(r*(.713-.403*u*u-.351*(2*t-1.)**2))+Z*h*(t*1.871-.683)
            uv=((tile%2+.5+u*.493)*.5,(1-tile//2+.5+(t-.5)*.987)*.5)
            now.append(m.pt(d,shade(dye,.74+.28*t),uv))
        if row: m.bridge(row,now,False)
        row=now

from coves import Harbour,coves

def village(o,name):
    if name!='Cliff':return
    boat=Harbour('Pigeon',o.name.endswith('Mini'),hillside,cluster)
    boat.o=o
    boat.m=o.Far
    previous=boat.m.flag
    boat.m.flag=.467
    # Two small dwellings partly screened by the cliff.
    for j in range(3):
        boat.cottage(-2673+302*j,-759,241.+38*j,274,259,246+(j%2)*111,.18-.223*j,eves=j==1)
    boat.m.flag=previous
    for j in range(7):
        x=1343+204*j
        hillside(o,(x,-1134,221),rnd(124,191),rnd(165,329),1)

def island(name,lite=False):
    o=Object(name+("Mini" if lite else ""))
    m=o.Far
    # Height fields in metres. Each sample is a weighted sum of ridges,
    # shelves, stone buttresses and a narrow beach fringe.
    if name=='Cape':
        lobes=[(-20.1,5.7,13.4,15.,12.71),(-5.,10.1,16.6,12.,10.),(10.4,7.7,16.1,11.7,9.7),(25.4,3.,16.3,12.1,8.2),(30.5,-6.3,8.,9.,5.6)]
        side=44.;depth=28.;size=1.47
    elif name=='Cliff':
        lobes=[(-31.8,6.4,15.,14.7,8.),(-13.7,.9,17.2,18.3,12.96),(6.4,2.,19.6,16.8,10.43),(22.4,-3.1,16.3,14.4,6.7),(36.2,-.73,12.4,10.6,4.5)]
        side=54.;depth=28.;size=1.68
    else:
        lobes=[(-23.,2.5,12.7,8.1,2.7),(-5.,.0,13.,9.4,5.84),(8.,-.5,9.,8.5,4.1),(20.1,-1.4,9.6,10.,3.3),(34.1,1.,7.4,8.3,2.)]
        side=46.;depth=16.;size=1.68
    if lite: size=3.682 if name!="Reef" else 3.94
    def sample(x,y):
        score=-28.
        best=0.
        for ax,ay,w,d,h in lobes:
            off=(x-ax)/w; along=(y-ay)/d
            rad=sqrt(off*off+along*along)
            if 1.-rad>score: score=1.-rad
            if rad<1.1: best=max(best,h*max(0.,1.-rad*rad)**.92)
        jag=scallop(x*.65,y*.54)
        score+=.074*jag+.052*sin(x*.41-y*.33)
        if score<-.23:return -2.,score
        top=best*(.914+.118*jag)+.53*scallop(x*.97,y)+.563*sin(x*.4-y*.31)
        if name=='Reef':top*=.715
        lift=2.13 if name=='Cape' else 2.54 if name=='Cliff' else 1.67
        terrain=-1.31+step(-.201,-.032,score)*1.87+step(-.021,.193,score)*lift+top*step(.0,.6,score)
        if name=='Cape':
            # Cut a sheltered basin. The streets that follow the old sea
            # wall are fitted separately so each headland has a skyline.
            aperture=step(20.11,15.47,abs(x-.34))*step(6.7,.5,y)
            terrain=mix(terrain,min(terrain,max(-1.67,3.36+y*.556)),aperture)
        return terrain,score
    green=['458455','5e994f','3e7449','298057','779849','639449','296850']
    coast=['b5a28f','aa7c69','ae915e','c9ba8e','655751','8b805e']
    previous=None
    for iy in range(ceil(2*depth/size)+1):
        y=iy*size-depth
        current=[]
        for ix in range(ceil(2*side/size)+1):
            x=ix*size-side
            xx=x+rnd(-.32,.32)
            yy=y+rnd(-.32,.32)
            z,r=sample(xx,yy)
            splash=.37*scallop(x,.81*y)+.54
            if r<-.096:c='8b7961'
            elif r<-.018:c='e9cf86'
            elif r<.146:c=pigment('ebc998','84695f',splash)
            elif r<.33:c=pigment('89a34c','2d7151',splash)
            else:
                light=clamp(.6*scallop(x*.44,.42*y)+.4*scallop(.19*x,.28*y)+.6)
                c=pigment('326550','69964c',light)
                if light>.79:c=pigment(c,'b8bd52',step(.79,1.,light)*.68)
            current.append((m.pt((xx*100,yy*100,z*100),shade(c,rnd(.93,1.09))),z))
            if previous and ix:
                a,b,d,e=previous[ix-1],previous[ix],current[ix-1],current[ix]
                if max(a[1],b[1],d[1],e[1])>-.3:
                    m.face(a[0],b[0],e[0]);m.face(a[0],e[0],d[0])
        previous=current
    for _ in range((124 if name=="Reef" else 348) if lite else (212 if name=="Reef" else 719)):
        x=rnd(-side,side);y=rnd(-depth*.73,depth*.84)
        z,s=sample(x,y)
        if s<-.132:continue
        if name=='Cape' and -17.1<x<18.3 and -17.<y<1.67: continue
        if s<.073:
            if lite and coin()<.42: continue
            r=rnd(76.,260.)
            bluff(m,(100*x,100*y,-67.),(r,r*.83,rnd(158,463)*max(.411,s*6.+.761)),choice(coast),rnd(.0,.91))
        elif s>.154:
            r=rnd(112,233)*(1.16 if lite else 1.)
            if name=='Reef':r*=.653
            hillside(o,(x*100,y*100,z*100-28),r,r*rnd(.764,1.357))
            if coin()<.097: hillside(o,(x*100+57,y*100+74,z*100-3),r*.591,r*rnd(1.36,1.95),1)
            if not lite and coin()<.514: hillside(o,(x*100+127,y*100-49,z*100-62),r*.631,r*.84)
        elif s>.03 and coin()<.74:
            hillside(o,(x*100,y*100,z*100-48.),rnd(112.,176.),rnd(121.,201.))
    village(o,name)
    o.done()

def ridge(lite=False):
    o=Object("RidgeMini" if lite else "Ridge")
    m=o.Far
    # Mid and back slopes have different folds, with a single broken crest.
    tops=[(-60.,13.,6.1,18.),(-50.,14.,6.6,23.),(-36.,12.,7.,15.6),
          (-14.,15.,11.,26.5),(8.,16.,5.7,15.),(19.,17.,6.7,20.2),
          (37.,19.,7.8,26.),(54.,16.,9.3,21.7)]
    row=None
    for j in range(0,17,2 if lite else 1):
        line=[]
        for i in range(0,169,4 if lite else 1):
            x=i-84.+rnd(-.36,.36)
            y=(j-8.)*3.2+rnd(-.82,.82)
            dy=y+sin(.22*x)*3.41+cos(.16*x)*1.72
            base=sum(h*exp(-((x-u)/w)**2-((dy-k)/14.71)**2) for u,w,k,h in tops)
            edge=step(-83.,-51.,x)*step(84.,49.,x)
            side=x+y*.251+sin(y*.27)
            rough=1.77*scallop(side,.13*y)+1.91*scallop(.46*side,.17*y)
            z=-5.7+edge*(6.+base+rough)*step(-22.,-6.,y)*step(25.,13.,y)
            z+=step(3.,11.,z)*(.417*sin(1.63*x+.2*y)+rnd(-.391,.412))
            c=pigment('316b62','414c82',clamp(z/42.)*.89+.084)
            c=shade(c,.87+.17*sin(.54*side+.237)+.21*scallop(.51*side,-.174*y))
            if z>18. and rough>1.91:c=pigment(c,'7590af',.29)
            line.append(m.pt((100*x,100*y,z*100),c))
        if row:m.bridge(row,line,False)
        row=line
    o.done()
def offshore():
    for name in ['Cliff','Reef','Cape']:island(name)
    ridge()
    coves(False,hillside,cluster)

def light_offshore():
    for name in ['Cliff','Reef','Cape']:island(name,True)
    ridge(True)
    coves(True,hillside,cluster)
