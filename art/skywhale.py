"""A ship with a hundred round windows, stretched over bamboo hoops.

Centimetres in Blender. Z up, the blunt nose at -Y. Points on the shell,
eye sockets, pinstriping and portholes use one common loft. The flippers and
flukes have closed foiled sections. Godot bends all layers at the same phase.
"""
from pathlib import Path
import sys, bisect
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

depth='152745'
belt='0d3c56'
sky='275b8d'
wing='24528a'
edge='61dee0'
rain='57b3d6'
ink='142448'
lapis='203f70'
reef='0e878d'
surf='9bffe5'
leaf='87e8c2'
cream='ffe5ba'
mist='fff9db'
moon='fff494'
paper='ffd285'
light='ffec96'
flame='ff902d'
orange='da5e27'
wine='852840'
ruby='d63a31'
string='672741'
sand='f5b449'
rope='ca723c'
under='d67e40'
white='fdfff7'
gold='ffc857'
dusk='c08490'
copper='9c552d'
teal='188490'
starry='b5fff6'
shadow='0e223c'

# Stations, beam radius, height above and below datum, spring line.
TABLE=curve([(-593,2,1.721,2.23,-22),(-590,29,19,23,-20),(-581,57,37,49,-16),
    (-563,88,59,76,-12),(-532,123,94,103,-8),(-487,155,127,129,-3),
    (-438,178,152,155,0),(-368,199,177,177,3),(-295,208,191,188,6),
    (-199,211,196,189,7),(-105,204,191,180,7),(-10,190,178,163,6),
    (81,173,161,144,5),(161,147,139,119,4),(243,117,110,92,1),(316,87,83,68,-4),
    (369,68,64,53,-7),(422,52,47,43,-6),(472,41,35,35,-2),(532,32,28,26,6),
    (565,23,21,17,10),(589,6,9,8,12)],5)
STATIONS=[r[0] for r in TABLE]

def station(y):
    j=max(1,min(len(TABLE)-1,bisect.bisect_right(STATIONS,y)))
    t=clamp((y-STATIONS[j-1])/(STATIONS[j]-STATIONS[j-1]))
    a,b=TABLE[j-1],TABLE[j]
    return mix(a[1],b[1],t),mix(a[2],b[2],t),mix(a[3],b[3],t),mix(a[4],b[4],t)

def hull(y,a):
    w,u,d,h=station(y)
    x,z=sin(a),cos(a)
    # Shallow creases in the paper covering the baleen plates.
    ridge=1-.0083*step(-564,-484,y)*step(4,-217,y)*step(-.38,-.68,z)*(.5+.5*cos(60*a))
    return V((w*x*ridge,y,h+(u if z>=0 else d)*z*ridge))

def basis(y,a):
    u=(hull(y,a+.003)-hull(y,a-.003)).normalized()
    v=(hull(y+.31,a)-hull(y-.31,a)).normalized()
    n=u.cross(v).normalized()
    return n.cross(u),-u,n

def on(y,a,h=.0):
    p=hull(y,a)
    return p+basis(y,a)[2]*h if h else p

def tea_stain(y,a):
    k=abs((a+pi)%TAU-pi)
    wave=sin(y*.01112-.6)
    waterline=1.72+.061*wave+.092*step(-366,-541,y)
    blaze=.35+.37*sin(y*.0128+3.6*k)+.255*sin(y*.0087+9*k+.54)
    if k<waterline:
        c=pigment(sky,lapis,step(1.,.17,k))
        c=pigment(c,'136b83',.77*step(-.41,.86,blaze))
        c=pigment(c,'2e6eaf',.343*step(.57,.0,k))
        if k>.84:
            c=pigment(c,ink,.82*step(.837,.997,k))
            c=pigment(c,'179896',.51*step(1.331,1.536,k))
        if k>1.57:c=pigment(c,edge,step(1.611,waterline,k))
    else:
        g=step(waterline,2.927,k)
        c=pigment('f4b574',cream,step(.0,.29,g))
        c=pigment(c,'fff2b2',step(.09,.81,g))
        c=pigment(c,'ffbb7c',(.19+.27*blaze)*step(1.69,2.13,k))
    r=.962+.027*sin(.039*y+51*k)+.017*cos(16*k-.025*y)
    return shade(c,r)

def skin(o):
    m=o.Washi
    count=88
    # Additional rows at the paper edging. The dorsal and ventral colours
    # have separate samples less than a centimetre apart along the seam.
    for j,(y,*_) in enumerate(TABLE):
        row=[]
        crossline=1.72+.061*sin(y*.01112-.6)+.092*step(-366,-541,y)
        angles=[]
        for s in [-1,1]:
            side=[crossline*i/25 for i in range(25)]
            side+= [crossline-.0031,crossline+.0031]
            side+= [mix(crossline,pi,i/18) for i in range(1,18)]
            angles+= [a*s for a in side if s>0 or a>.0001]
        angles=sorted(angles+[pi])
        for a in angles:
            p=hull(y,a)
            row.append(m.pt(p,tea_stain(y,a),((a+pi)/TAU,(593+y)/1182)))
        assert len(row)==count
        if j:m.bridge(last,row)
        else:m.close(row,True)
        last=row
    m.close(last)
    # Bamboo hoops show through the tinted paper like ribs. Narrow painted
    # meridians and vents are continuous even where the body flexes.
    for j,y in enumerate([-576,-547,-509,-463,-417,-368,-304,-238,-167,-95,-23,48,119,190,258,318,368,412,453,498,537]):
        w=station(y)[0]
        t=clamp(w/101,.43,1.)
        path=[on(y,i*TAU/52,.36*t) for i in range(52)]
        o.Frame.tube(path,1.24*t if j not in [4,10,16] else 2.02*t,
             '6e514a',5,loop=True,axis=Y,paint=lambda v,a,k: ink if v.z>-19 else 'cd8043')
    for s in [-1,1]:
        for k,dy,pig in [(.881,1.83,sand),(.924,.88,cream),(1.478,.98,leaf),(1.517,2.61,gold),
                         (1.571,1.26,orange),(1.721,2.32,belt)]:
            trail=[]
            for j in range(68):
                y=-569.+1088.*j/67
                a=k+.061*sin(y*.01112-.6)+.092*step(-366,-541,y)
                trail.append(on(y,s*a,1.121))
            widths=[dy*step(1,8,min(i,len(trail)-1-i))+.013 for i in range(len(trail))]
            o.Frame.tube(trail,widths,pig,6,axis=Z)
        # The gold reliefs under the lip fall away before the tail stock.
        for r in range(11):
            a=2.071+.097*r
            y0=-578.+42.*r/10.
            y1=-279.+284.*r/10.
            points=[on(mix(y0,y1,k/32),s*(a-.135*(1-k/32)**2),.657) for k in range(33)]
            o.Frame.tube(points,[1.17*step(.0,5,min(i,32-i))+.011 for i in range(33)],'ce7942',5,axis=X)
    for y in [-552,-391,-192,24,229,427]:
        points=[on(y,TAU*k/60,1.31) for k in range(60)]
        o.Frame.tube(points,1.27,rope,6,loop=True,axis=Y)

def gem(m,p,u,v,r,c,spin=0.,n=4,size=.227):
    p=V(p)
    q=u.cross(v).normalized()
    t=m.pt(p+q*r*.189,c)
    for j in range(2*n):
        h=spin+j*pi/n
        k=size if j%2 else (1.23 if n==4 and j%4==0 else .92)
        a=m.pt(p+(u*sin(h)+v*cos(h))*r*k,c)
        if j:m.face(t,a,b)
        else:first=a
        b=a
    m.face(t,first,b)
def applique(o):
    for s in [-1,1]:
        # Golden star-dust and two trails of old brass sequins.
        gen=random.Random(1281+19*s)
        for j in range(150):
            y=gen.uniform(-526,445)
            a=gen.uniform(.061,.803)*s
            if abs(a)<.398 and -333.<y<-88.:continue
            p=on(y,a,1.93)
            u,v,n=basis(y,a)
            size=gen.uniform(1.49,4.48)
            if j%7==1:size*=2.362
            k=step(23,128,station(y)[0])
            gem(o.Spec,p,u,v,size*(.49+.51*k),[cream,leaf,surf,white,gold][j%5],rnd(-.91,.68),4)
        # Appliqué constellations on the silk. Irregular groups and knots.
        for raw in [[(-513,.37),(-469,.572),(-430,.349),(-361,.594)],
                    [(-253,.704),(-194,.53),(-144,.701),(-66,.57),(14,.701)],
                    [(31,.138),(64,.373),(137,.251),(159,.554),(197,.419),(244,.649),(321,.44)]]:
            for j,(y,a) in enumerate(raw):
                if j>0:
                    prev,b=raw[j-1]
                    o.Frame.tube([on(mix(prev,y,i/9),s*mix(b,a,i/9),1.81) for i in range(10)],.56,light,5)
                p=on(y,s*a,2.38)
                u,v,n=basis(y,s*a)
                corona(o,p,103)
                gem(o.Spec,p,u,v,6.91 if j%2 else 9.23,light,.1+.31*j)
                o.Frame.hoop(p,10.2 if j%2 else 12.27,.736,sand,15,4,u,v)
        # The keel bends with the back. A little repeated motif on the belly
        # leaves the fine stripes between the ventral grooves visible.
        for i in range(28):
            y=-371+23.8*i
            a=s*(1.896+.054*cos(y*.047))
            u,v,n=basis(y,a)
            p=on(y,a,1.167)
            gem(o.Frame,p,u,v,6.13*(.91+.267*sin(i)),[orange,wine,rope][i%3],.13,4,.42)

def corona(o,p,num):
    m=o.Halo
    m.paint((num+1)/255.)
    quad=[m.pt(p+X*.36*(u-.5)+Z*.36*(v-.5),white,(u,v)) for u,v in [(0,0),(1,0),(1,1),(0,1)]]
    m.face(*quad)
def lamp(m,p,u,v,n,r,num):
    # A shader draws the light behind the glass; a whole cabin is one
    # vertex id, so a half-lit ticket never flickers at polygon seams.
    rows=[]
    for layer,(rad,d,col) in enumerate([(1.,-1.947,belt),(1.,.67,under),(.87,2.,gold),(.737,2.1,cream),
                                       (.711,1.21,depth),(.69,1.399,moon),(.32,2.48,mist)]):
        ring=[]
        for i in range(12):
            a=TAU*i/12
            point=p+(u*cos(a)+v*sin(a))*(r*rad)+d*n
            c=shade(col,.894+.106*sin(a)) if layer<5 else col
            ring.append(m.pt(point,c,(num+.5,1. if layer>=5 else .0)))
        if rows:m.bridge(rows[-1],ring)
        rows.append(ring)
    m.close(rows[-1])
    if num>=98:
        m.hoop(p+n*3.03,r+1.847,1.19,ruby if num==99 else sand,24,6,u,v)
        gem(m,p+n*3.691,u,v,5.844,amber if num==99 else ruby,.0,5,.454)

amber='ff8b28'
def windows(o):
    total=0
    for side in [-1,1]:
        for i in range(25):
            y=-377.+i*27.183
            for j in [0,1]:
                r=10.12-1.524*step(143,297,y)
                a=side*(1.2+.116*(2*j-1)+.061*sin(y*.01112-.6)+.0122*sin(i*.46))
                p=on(y,a,1.39)
                u,v,n=basis(y,a)
                num=total if side<0 else 50+(24-i)*2+j
                lamp(o.Glass,p,u,v,n,r,num)
                corona(o,p+n*2.62,num)
                total+=1
    assert total==100

def face(o):
    for side in [-1.,1.]:
        # A shallow three-quarter almond on both sides, with a dark upper
        # lid that blinks independently of the amber rim.
        y=-458.81
        a=side*1.336
        p=on(y,a,3.841)
        u,v,n=basis(y,a)
        xf=Matrix((u,v,n)).transposed()
        height=29.1
        m=o.Blink
        m.orb(p,(37.2,33.5,10.71),belt,26,12,xf)
        m.orb(p+n*3.091,(35.2,31.83,10.69),cream,26,12,xf)
        m.orb(p+n*5.794-u*1.03,(31.92,height,11.1),ink,28,15,xf)
        m.orb(p+n*10.27+v*1.13*side-u*2.712,(26.79,25.82,8.483),shadow,26,12,xf)
        o.Blink.orb(p+n*18.21+v*11.431*side-u*10.,(7.62,8.26,2.52),'fffada',14,7,xf)
        o.Blink.orb(p+n*18.78+v*6.334*side-u*20.5,(2.26,2.74,1.14),'fffadc',8,4,xf)
        o.Blink.orb(p+n*18.38-v*11.261*side+u*6.16,(8.123,4.244,1.054),'3282ac',13,5,xf)
        # The closed lid is a fixed brush stroke just outside the paper.
        o.Frame.tube([on(y+40.*sin(vv*.934),a+side*(.171*vv*vv-.044+.016*vv),3.79) for vv in (-1,-.71,-.4,.0,.41,.72,1)],
                     [1.183,3.88,4.794,4.914,4.73,3.92,1.082],depth,9,4)
        o.Frame.tube([on(y+d,a-side*(.31+.028*cos(.07*d)),2.337) for d in [-24,-11,0,11,21]],
                     [.746,2.731,3.432,2.143,.51],gold,8,3)
        # Smiling seam around the prow and four flecks under the eye.
        line=[]
        for j in range(36):
            t=j/35
            yy=-593.+185.*t
            line.append(on(yy,side*(1.791+.15*sin(1.967*t)-.297*t**4),2.675))
        o.Frame.tube(line,[2.189+1.09*sin(pi*j/35.) for j in range(36)],depth,8)
        for j in range(4):
            y=-473.+j*17.34
            a=side*(1.631+.018*sin(j*1.823))
            u,v,n=basis(y,a)
            p=on(y,a,2.612)
            o.Spec.orb(p,(3.919,2.71,2.32),gold,8,4,Matrix((u,v,n)).transposed())
    for side in [-1,1]:
        for i in range(7):
            y=-571+20.67*i
            a=(.731+.059*sin(1.472*i))*side
            p=on(y,a,1.761)
            o.Frame.orb(p,(5.07,6.14,5.51),rain,8,4)
            o.Spec.orb(on(y,a,6.42),2.228,cream,7,4)

def flipper(o,s,tail=False):
    # Each foil is swept out in chord coordinates. Flexure & pitching are
    # calculated about the common camber line in skywhale.gdshader.
    m=o.Fluke if tail else o.Wing
    trim=o.FlukeGold if tail else o.WingGold
    if tail:
        data=[(0.,494.,638.,4.1,18.77),(27.,494.,661.,3.8,18.58),(52.,484.,667.,2.,18.),
            (83.,474.,659.,1.,16.),(124.,468.,651.,-.63,15.),(172.,472.,649.,-.94,13.),
            (224.,494.,655.,2.,10.),(265.,534.,664.,6.,7.),(302.,582.,676.,13.,4.1),
            (329.,642.,686.,21.,2.24),(341.,683.,688.,26.,.87)]
    else:
        data=[(167.,-223.,-67.,-41.,29.),(201.,-226.,-68.,-47.,30.88),(239.,-229.,-65.,-53.,30.),
            (283.,-219.,-41.,-55.,22.),(346.,-190.,-6.,-42.,19.),(411.,-145.,35.,-25.,17.),
            (453.,-98.,59.,-12.,15.),(499.,-36.,89.,0.,11.),(536.,30.,134.,11.,7.4),
            (562.,96.,161.,20.,4.89),(577.,162.,181.,28.,1.611),(581.,182.,184.,30.,.56)]
    bank=curve(data,5)
    def point(row,coord,up=1,extra=0.):
        x,fore,aft,z,thick=row
        f=(x-data[0][0])/(data[-1][0]-data[0][0])
        # Tubercles are on the leading edge of the pectorals, not the tail.
        billow=sin(f*pi)**.623
        if not tail:
            bump=((.5+.5*sin(f*14.*pi))**2.53)*(1.-coord)**3*billow
            fore-=16.839*bump
            z+=4.183*bump
        else:aft+=(4.7+3.1*sin(51*f))*coord**2.*billow
        h=sin(1.412*pi*coord**.897)*.127*thick
        camber=(max(.0,4*coord*(1.-coord)))**.53*(1.23-.5*coord)
        return V((s*x,mix(fore,aft,coord),z+h+up*(camber*thick+extra)))
    for j,row in enumerate(bank):
        k=j/(len(bank)-1)
        ring=[]
        for i in range(34):
            a=TAU*i/34.
            u=.5-.5*cos(a)
            topside=sin(a)>.0
            p=point(row,u,1. if topside else -1.)
            if topside:
                c=pigment(depth if tail else sky,teal,step(.033,.341,u))
                c=pigment(c,lapis,step(.55,.91,u))
                c=pigment(c,rain,step(.665,.91,k))
                c=pigment(c,mist,step(.81,.997,k))
            else:
                c=pigment(orange if tail else 'ffba72',mist,step(.0,.36,u))
                c=pigment(c,edge,.63*step(.41,.96,k))
            if u<.049 or u>.951:c=sand
            if i in (5,15,29):c=light
            w=.91+.09*cos(k*TAU*(9 if tail else 11))
            ring.append(m.pt(p,shade(c,w),(k,u)))
        if j:m.bridge(last,ring,True,s>0.)
        else:m.close(ring,s<0.)
        last=ring
        if j%5==2 and j<len(bank)-5:
            pts=[point(row,.5-.5*cos(i*TAU/22.),1. if i<11 else -1.,.67) for i in range(22)]
            trim.tube(pts,1.039,sand if j%10==2 else rope,5,loop=True)
    m.close(last,s>0.)
    for c,tint,radius in [(.0,light,2.43),(.112,leaf,1.17),(.919,sand,1.479),(1.,rope,1.53)]:
        trim.tube([point(row,c,1.,.961) for row in bank],radius,tint,5,axis=Z)
    # Contrast patches of little stars, broad on the upper wing, repeated
    # on the underside for a glimpse as she comes out of a dive.
    for j in range(5):
        row=bank[10+j*7]
        h=.476+.131*sin(j*1.942)
        p=point(row,h,1.,2.86)
        gem(trim,p,X,Y,11.71 if j%2 else 18.7,light if j%2==0 else surf,.523+j*.321,4,.34)
        gem(trim,point(row,h,-1.,2.84),X,-Y,11.531,orange,.25+j*.67,4,.41)
    if not tail:
        for j in range(3):
            row=bank[14+j*10]
            p=point(row,.24,1.,2.86)
            gem(trim,p,X,Y,5.27,cream,.475)

def fin(o):
    m=o.Washi
    base=[(195,94,18,83),(239,92,16,89),(282,84,14,115),
          (325,68,9,127),(362,48,5,122),(371,41,2,114)]
    for i,row in enumerate(curve(base,5)):
        y,z,w,top=row
        loop=[]
        for k in range(20):
            a=TAU*k/20
            u=.5+.5*cos(a)
            p=V((w*sin(a),y+u*u*11.,mix(z,top,u)))
            loop.append(m.pt(p,pigment(sky,edge,u**3)))
        if i:m.bridge(last,loop)
        last=loop
    m.close(last)
    o.Frame.tube([(y*.0,y+11,top) for y,z,w,top in curve(base,4)],1.72,gold,7)
    # Soft taper along the nape and ridge leading into the dorsal fin.
    for s in [-1,1]:
        coords=[on(-79.+438.*i/31,s*.086,1.63) for i in range(32)]
        o.Frame.tube(coords,1.79,gold,6)

def collar(o):
    # Clockwork carriage. The centre of its open seat is also the anchor
    # used by the rider; no rigid part overlaps the flexible zone of the back.
    m=o.Cabin
    d=o.Lamplight
    y=-211.
    for z,w,l,h,tone in [
        (195,211,171,9,depth),(201,214,174,5,gold),(206,204,165,9,teal),
        (211,195,161,4,cream),(213,192,158,4,'bc4e30')]:
        m.box((0,y,z),(w,l,h),tone,edge=2.36)
    for j in range(13):
        m.box((-87.+14.5*j,y,215.),(14.26,152,1.7),shade(cedar,.91+.11*cos(j*1.42)),edge=.41)
    # Thick rug sewn around the bench. Footwell towards the bow.
    for z,w,deep,col in [(216.41,170,137,wine),(216.727,163,129,cream),(217.2,157,124,'277b7f')]:
        m.box((0,y,z),(w,deep,1.02),col,edge=.381)
    for s in [-1.,1.]:
        for j in range(10):gem(m,(65.87*s,y-53.32+11.83*j,218.),X,Y,4.,gold,.0,4,.386)
        for k in range(6):
            z=215.8
            m.line((s*91.,y-75.+30*k,z),(s*91.,y-75.+30*k,263.8),1.74,under,9)
            m.orb((s*91.,y-75.+30*k,263.7),3.092,light,9,5)
        for t,col in [(242.,rope),(264.,sand)]:
            m.line((s*91.,y-75.,t),(s*91.,y+75.,t),1.96,col,9)
        # The rear corners hold the belaying hooks. Small, to leave the
        # rider's silhouette clear against the sky in the follow camera.
        x=s*91.
        post=V((x,y-75.,216.))
        m.line(post,post+Z*103.,3.165,teal,10)
        m.line(post+Z*68.,post+Z*87.,5.81,gold,10)
        m.orb(post+Z*99.,4.471,wine,10,6)
        for dz in [77.,102.]:m.line(post+Z*(dz-1.73),post+Z*(dz+1.73),10.26,gold,16)
        d.orb(post+Z*89.,(9.71,9.71,12.21),mist,13,7)
        corona(o,post+Z*89.,101)
        for q in range(4):
            a=TAU*q/4.
            p=post+V((9.617*sin(a),9.617*cos(a),78))
            m.line(p,p+Z*23.2,1.13,under,6)
        m.orb(post+Z*107.,(6.08,6.08,4.914),teal,8,4)
        m.orb(post+Z*112.,2.784,light,8,4)
        # Buckles and hanging tassels on the saddle bands.
        for yy in [-315.,-123.]:
            pts=[on(yy,s*(.344+i*.0421),4.278) for i in range(15)]
            m.tube(pts,4.21,orange,8,axis=Y,ratio=.59)
            m.tube(pts,1.2,light,7)
            x2=on(yy,s*.862,8.02)
            u,v,n=basis(yy,s*.862)
            m.hoop(x2,10.73,2.19,sand,14,7,u,v)
            gem(d,x2+n*1.89,u,v,8.241,cream)
            m.tube([post-Z*6.34+Y*(0 if yy<y else 151.),pts[4],pts[10]],3.31,ruby,8,3)
    # Low back and navy upholstery with a piping seam. Two seat cushions.
    m.box((0,y+52.81,243),(164,19,51),teal,edge=7.1)
    m.box((0,y+42.1,248),(158,14.38,45),ruby,edge=6.42)
    m.line((-82.2,y+50.,271.),(82.2,y+50.,271.),3.676,gold,9)
    for xx in [-40.,40.]:
        m.box((xx,y+14.,231.),(75.,55.,25.),teal,edge=6.)
        m.box((xx,y+12.,249.),(77.,54.,16.),wine,edge=7.)
        m.box((xx,y+11.,252.),(77.,53.,13.),'e35b2d',edge=6.04)
        m.line((xx-34.,y-15.,251.),(xx+34.,y-15.,251.),1.11,light,7)
    for height,r,tone in [(246,2.14,rope),(259,2.764,sand)]:
        m.line((-90.99,y-74.,height),(90.99,y-74.,height),r,tone,11)
    for x in (-72,-64,-38,-30,30,38,64,72):
        m.line((x,y-74.,216),(x,y-74.,257),1.321,sand,7)
    # A pair of brass belays loop under a leather-taped handhold.
    # The right hand can stay on it even on a steep banking turn.
    for x in (-79.,-59.):
        brace=[(x,-218.,253.),(x,-222.,267.),(x,-225.6,272.1),(x,-226.6,274.2),(x,-226.6,275.6)]
        m.tube(brace,1.324,sand,n=9,res=2)
        m.line((x,-221.,215.),(x,-221.,257.),1.86,under,9)
        m.orb((x,-226.6,275.6),2.38,gold,10,6)
    m.line((-79.,-226.6,275.6),(-59.,-226.6,275.6),1.48,wine,11)
    for k in range(16):
        a=-77.33+k*1.061
        m.line((a,-226.6,275.6),(a+.932,-226.6,275.6),1.58,gold if k in (0,15) else copper,11)
    # The bow vane catches the same crosswind as the paper streamers.
    for z,r,c in [(0,16,copper),(5,12,gold),(9,9,ruby)]:
        m.line((0,-385,168+z),(0,-385,176+z),r,c,15)
    m.line((0,-385,173),(0,-385,252),2.446,teal,11)
    m.orb((0,-385,252),5.941,gold,10,6)
    m.hoop((0,-385,227),15.78,2.33,gold,22,7,X,Z)
    gem(d,V((0,-385,227)),X,Z,14.18,light,.18,4,.277)

def build():
    begin()
    o=Object('Starmaker')
    skin(o)
    applique(o)
    face(o)
    windows(o)
    fin(o)
    for s in [-1.,1.]:
        flipper(o,s)
        flipper(o,s,True)
    collar(o)
    o.done()
    finish('actors/skywhale')

if __name__=='__main__':build()
