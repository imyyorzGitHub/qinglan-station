"""The built harbour: a bakehouse, cottages, mill, sails and pier.
All parts are modelled as proportioned 3D pieces in an editable Blender collection.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
def wall(o,w,d,h,g,c='ffdfaa',base=54,attic=True):
    m=o.Frame
    m.box((0,0,(h-18)*.5),(w,d,h+18),c)
    if attic:
        xl=w*.5; yl=d*.5
        for s in (-1,1):
            row=[m.pt((x,yl*s,z),pigment(c,'b87e57',.25*step(h-5,h+g,z))) for x,z in [(-xl,h-.16),(xl,h-.16),(0,h+g)]]
            m.close(row,s>0)
        for s in (-1,1):
            m.cloth([[(xl*s,-yl,h-.22),(xl*s,yl,h-.22)],[(0,-yl,h+g),(0,yl,h+g)]],c,flip=s<0)
    m.box((0,0,(base-44)*.5),(w+12,d+11,base+44),mortar)
    for side in range(4):
        width=w if side%2==0 else d
        length=d if side%2==0 else w
        with o.at((0,0,0),side*pi*.5):
            # Running bond with irregular join positions, sills, drip moulding.
            n=max(2,round(base/23.))
            for j in range(n):
                x=-width*.5-4
                while x<width*.5-4:
                    block=min(rnd(29,57),width*.5+5-x)
                    o.Furnish.box((x+block*.5,-length*.5-6.51,(j+.5)*base/n),(block-1.7,6.72,base/n-1.9),choice(rock))
                    x+=block
            m.box((0,-length*.5-6,base+1.5),(width+14,11,4.6),'d8b984')
            m.box((0,-length*.5-3.7,h-7.41),(width+15,12,13.7),umber)
            for s in (-1,1):
                m.box((s*(width*.5-2),-length*.5-3,(h+base)*.5),(14.6,10.1,h-base),oak)
                for k in range(6):
                    wid=rnd(21,31) if k%2==0 else rnd(37,48)
                    o.Furnish.box((s*(width*.5-wid*.5+7),-length*.5-7,base+13+k*24),(wid,6.,21.4),choice(['db9154','b25d37','ce7741','c17242','e79959']))
            for j in range(int(width*.026)):
                x=rnd(-.46,.46)*width; z=rnd(base+9,h-21)
                a=choice(['d79365','e7a778','b97955'])
                if coin()<.67: a=pigment(a,c,.64)
                o.Detail.box((x,-length*.5-.45,z),(rnd(9,32),1.,rnd(6,13)),a)
                if coin()<.3: o.Detail.box((x-11,-length*.5-.49,z+13),(rnd(12,26),1.,9),a)
def roof(o,w,d,h,g,palette=None,full=False,over=35,include_beams=True):
    palette=palette or brick
    m=o.Frame
    slope=atan2(g,w*.5)
    top=h+g
    reach=w*.5+over
    depth=d+over*1.84
    length=reach/cos(slope)
    count=max(5,round(length/(25 if full else 33)))
    tile=length/count
    span=max(8,round(depth/(25.8 if full else 36)))
    width=depth/span
    for s in (-1,1):
        # In local space eaves at x=0, ridge at x=length.
        with o.at((-s*reach,0,h-over*tan(slope)),(0,-slope*s,0)):
            m.box((s*length*.5,0,3.11),(length+4,depth,12),shade(palette[0],.51))
            for j in range(count):
                for k in range(span):
                    c=choice(palette)
                    x=s*(j+.45)*tile
                    y=(k+.5)*width-depth*.5
                    # Each firing batch catches the light a little differently.
                    m.box((x,y,12.1+rnd(-.49,.49)),(tile+1.92,width-.44,6.01),shade(c,rnd(.88,1.09)),(0,.102*s,0.))
                # Raised leading edge of the overlapping courses.
                if full:
                    o.Furnish.box((s*j*tile,0,16.1),(2.73,depth-1.,1.41),shade(choice(palette),1.09))
            if full:
                for k in range(span+1):
                    y=k*width-depth*.5
                    m.line((-s*3,y,15.),(s*(length+2.),y,15.),3.42,shade(choice(palette),1.14),6,axis=Y)
            m.box((-s*1.51,0,2.),(11.,depth+3,18),umber)
            m.box((-s*5.,0,6.01),(8.,depth+6,9.4),honey)
            for sg in (-1,1):
                m.box((s*length*.5,sg*(depth*.5),2.3),(length+11,16,24.5),oak)
                m.box((s*length*.5,sg*(depth*.5+7),6.2),(length+12,6.16,11.1),shade(soft,.96))
                m.box((s*length*.5,sg*(depth*.5+3),14.92),(length+19,20.42,7.16),shade(palette[2],1.07))
            if include_beams:
                for j in range(0,span,2):
                    y=(j+.5)*width-depth*.5
                    m.box((s*23,y,-6.),(56,10,14),oak)
                    o.Detail.box((s*2.1,y,-7.48),(14.1,11.72,12.9),honey)
    for i in range(span):
        a=i*width-depth*.5
        m.line((0,a-1,top+12),(0,a+width,top+12),12.3,choice(palette),8)
    for s in (-1.,1.):
        m.orb((0,s*(depth*.5+3.),top+12),(13,9,13),shade(palette[1],.93),9,4)
def chimney(o,p,width=87,rise=261):
    with o.at(p):
        m=o.Frame
        m.box((0,0,rise*.41),(width,width*.81,rise*1.18),'b9603d')
        for j in range(2,int(rise//15.)):
            for k in range(4):
                with o.at((0,0,15.*j),k*pi*.5):
                    w=width*(1. if k%2==0 else .811)
                    d=width*(.81 if k%2==0 else 1.)
                    for t in range(3):
                        o.Furnish.box(((t-1)*w*.332,-d*.5-.72,0),(w*.327,3.75,13.36),shade(choice(brick),1.07))
        for z,w,c in [(rise-22,1.08,'e89457'),(rise-10,1.2,cream),(rise,1.11,umber)]:
            m.box((0,0,z),(width*w,width*.81*w,12),c)
        for i in (-1,1):
            x=i*width*.238
            m.rings([(rise,19,19,x),(rise+23,15,15,x),(rise+28,18,18,x),(rise+33,18,18,x)],'a9422c',11)
            m.rings([(rise+33,14.7,14.7,x),(rise+34,14.7,14.7,x)],dark,11)
def glass(o,x,y,z,w,h,frame=jade,sub=milk,arched=False,divisions=(2,2),softlight=True):
    with o.at((x,y,z)):
        o.Frame.box((0,0,h*.5),(w+15,9.46,h+13),frame)
        o.Glass.box((0,-5.12,h*.5),(w-8,4,h-7),'22566a')
        if arched:
            circle(o.Frame,0,-1,h,w*.5+7,frame,24,ry=w*.39+8)
            circle(o.Glass,0,-8,h,w*.5-3,'225f6e',24,ry=w*.39)
            arch(o.Frame,0,-9,h,w*.5+2,6,sub,n=18,deep=w*.39+4)
            for angle in (pi*.25,pi*.5,pi*.75):
                o.Frame.line((0,-10,h),(cos(angle)*w*.5,-10,h+sin(angle)*w*.39),1.9,sub,5)
        if softlight:
            for s in (-1,1):
                o.Furnish.cloth([[(s*w*.21,-9,4),(s*w*.43,-9,4)],[(s*w*.36,-9,h*.47),(s*w*.43,-9,h*.47)],[(s*w*.16,-9,h),(s*w*.43,-9,h)]],pigment(sub,'6b9996',.36),s<0)
        for i in range(divisions[0]+1):
            o.Frame.box(((i/divisions[0]-.5)*w,-10,h*.5),(5.53 if i%divisions[0]==0 else 3.77,7,h+6),sub)
        for i in range(divisions[1]+1):
            o.Frame.box((0,-11,h*i/divisions[1]),(w+6,7,4.8),sub)
        # Dry-brushed diagonal reflection strokes on the glazing.
        for k in range(3):
            a=rnd(-.34,.1)*w; b=rnd(.31,.77)*h
            o.Detail.line((a,-8.36,b),(a+min(.13*w,11.),-8.36,b+.14*h),rnd(.46,1.24),'a1d0cd',4)
def window(o,x,y,z,w=92,h=121,frame=jade,shutters=True,flower=True,arched=False):
    with o.at((x,y,z)):
        m=o.Frame
        glass(o,0,-6,0,w,h,frame,milk,arched)
        m.box((0,-10,-9),(w+29,35,11),'ebd8b2')
        m.box((0,-11,-15),(w+17,21,6),'bb835a')
        if not arched:
            m.box((0,-11,h+11),(w+26,25,11),frame)
            m.box((0,-12,h+18),(w+33,31,7),honey)
        if shutters:
            for s in [-1,1]:
                ww=w*.38
                a=s*(w*.5+ww*.5+12)
                m.box((a,-6,h*.5),(ww,12,h+8),shade(frame,.8))
                for j in range(5):
                    o.Furnish.box((a+ww*(j-2)*.198,-13,h*.5),(ww*.19,4.31,h+7.),shade(frame,rnd(.91,1.19)))
                for k in (-1,1):
                    o.Furnish.box((a,-17,h*(.5+.338*k)),(ww+2,6,7.24),shade(frame,1.17))
                    o.Furnish.box((a-s*ww*.39,-20,h*(.5+.338*k)),(ww*.39,5.1,4.4),dark)
                timber(o.Furnish,(a-s*ww*.39,-16,h*.2),(a+s*ww*.39,-16,h*.81),5.4,4.43,shade(frame,1.08))
        if flower:
            o.Furnish.box((0,-35,-13),(w+13,31,29),wood)
            o.Furnish.box((0,-35,2.33),(w+18,36,7.4),honey)
            for j in range(7): o.Furnish.box(((j-3)*w*.147,-51.5,-12.7),(w*.138,4.3,26.),shade(wood,rnd(.79,1.16)))
            bouquet(o,(0,-35,2),w,32,13,48,[coral,milk,lemon,'ff7b67','e34a55'])
            vine(o,(-w*.37,-52,7),(-w*.31,-59,-54),8)
def door(o,p,w=115,h=175,panel=jade,trim=oak):
    with o.at(p):
        m=o.Frame
        r=w*.5
        m.box((0,-4,h*.5),(w+29,11,h+6),trim)
        circle(m,0,-7,h,r+14,trim,23)
        arch(m,0,-14,h,r+8,10,honey)
        for s in (-1,1):
            m.box((s*(r+8),-14,h*.5),(17,14,h+3),honey)
            m.box((s*(r+8),-14,23),(23,21,49),oak)
        circle(o.Glass,0,-12,h,r-1,'174856')
        for j in range(1,6):
            a=pi*j/6.
            m.line((0,-16,h),(r*cos(a),-16,h+r*sin(a)),2.1,panel,6)
        m.box((0,-16,h*.5),(w-1,9,h),shade(panel,.64))
        for j in range(7):
            slat(o.Furnish,((j-3)*(w-4)/7,-22,h*.5),((w-5)/7-.86,6,h),shade(panel,rnd(.9,1.08)),1)
        for s in (-1,1): m.box((s*(r-5.7),-25,h*.5),(9,8,h),panel)
        for a in (.06,.38,.98): m.box((0,-25,a*h),(w+1,9,10),panel)
        glass(o,0,-25,h*.45,w*.69,h*.445,shade(panel,.86),mint,False,(2,2),False)
        o.Brass.box((r-13.6,-31,h*.476),(9,5,19),soft,edge=1.2)
        o.Brass.orb((r-13.6,-35,h*.492),5.8,straw,10,6)
        m.box((0,-29,5.8),(w+38,65,11.6),'c8b198')
        m.box((0,-68,2.2),(w+59,39,5),'c1a585')
def roof_beams(o,w,d,h,g):
    m=o.Frame
    for s in (-1,1):
        y=s*(d*.5+6)
        m.box((0,y,h),(w+12,16,18),oak)
        m.box((0,y,h+g*.5),(17,17,g+9),oak)
        for j in [-1,1]:
            timber(m,(j*w*.49,y,h),(0,y,h+g),14,16,oak)
            timber(m,(j*w*.34,y,h+g*.016),(j*w*.185,y,h+g*.571),12,15,oak)
def house(name,w,d,h,g,c,panel,palette,flowers=True):
    o=Object(name)
    wall(o,w,d,h,g,c)
    roof(o,w,d,h,g,palette)
    roof_beams(o,w,d,h,g)
    if h>364:
        for s in (-1,1): o.Frame.box((0,s*(d*.5+3),271),(w+7,14,16),oak)
    door(o,(-w*.23,-d*.5,0),103,173,panel)
    lantern(o,(-w*.23+91,-d*.5,222),.97)
    window(o,w*.211,-d*.5,94,103,110,panel,True,flowers)
    for s in (-1,1):
        with o.at((s*w*.5,0,0),s*pi*.5):
            window(o,0,0,107,91,98,panel,True,False)
        if h>364: window(o,s*w*.229,-d*.5,313,82,92,panel,True,False)
    # The tram runs behind the houses. Give neighbours a second face
    # towards the sea without changing the palette of the next cottage.
    state=random.getstate()
    with o.at((0.,d*.5,.0),pi):
        for s in [-1.,1.]:
            window(o,s*w*.208,.0,137.,89.,107.,panel,s==1 or h>350,s<0)
        if h>364:
            for s in [-1.,1.]: window(o,s*w*.237,.0,323.,75.,83.,panel,True,s>0)
        if g>125.:
            circle(o.Glass,0,-13.,h+g*.374,28,dark)
            o.Frame.hoop((.0,-14.,h+g*.374),29,5.62,milk,18,5,X,Z)
            for axis in (X,Z):
                a=V((.0,-16.,h+g*.374))
                o.Frame.line(a-axis*29.,a+axis*29.,2.4,cream,5)
        vine(o,(-w*.437,-18.,h+14.),(-w*.441,-25.,h*.409),14)
        vine(o,(-w*.426,-14.,h+9.),(-.056*w,-19.,h+22.),8)
        pot(o,(.406*w,-33.,0),23.,34.,'ba623b')
    random.setstate(state)
    if g>145:
        y=-d*.5-18
        circle(o.Glass,0,y,h+g*.399,37,dark)
        o.Frame.hoop((0,y,h+g*.399),39,7,milk,18,5,X,Z)
        for axis in (X,Z):
            o.Frame.line(V((0,y-3,h+g*.399))-axis*36,V((0,y-3,h+g*.399))+axis*36,2.4,cream,5)
    chimney(o,(-w*.239,d*.19,h+g*.22),69,210)
    if flowers:
        pot(o,(-w*.23-106,-d*.5-36,0),22,43)
        vine(o,(w*.47,-d*.5-14,h-6),(w*.46,-d*.5-16,h*.44),22)
    o.done()

def bakesign(o,p,r=68):
    with o.at(p,0.,r/68):
        o.Frame.line((0,11,0),(0,-9,0),68,umber,28)
        o.Frame.line((0,-9,0),(0,-10,0),59.8,pine,32)
        for q,t,c in [(68,4.7,honey),(57,1.24,straw)]: o.Furnish.hoop((0,-12,0),q,t,c,32,5,X,Z)
        # A brass loaf between stems of wheat.
        o.Brass.orb((0,-14.41,.11),(33,8.4,18),straw,18,9,(0,-.24,0))
        for j in (-1,0,1):
            x=j*14
            o.Brass.tube([(x-5,-19,j*4+15),(x-1,-22,j*4+8),(x+7,-22.36,j*4-1)],[.18,3.51,.31],milk,n=5,res=2)
        for s in (-1,1):
            o.Brass.tube([(0,-14,-36),(26*s,-14,-30),(42*s,-14,-8),(42*s,-14,25)],1.6,cream,n=5,res=2)
            for j,(x,z) in enumerate([(16,-35),(25,-31),(32,-26),(38,-19),(42,-11),(43,1),(43,12),(42,24)]):
                o.Brass.orb(((x+(2 if j%2 else -3))*s,-15,z),(3.45,1.33,7.9),lemon,7,4,(0,s*((.72 if j%2 else -.44)+.88-.139*j),0))
            o.Brass.line((s*13,-13,25),(s*13,-13,42),2,cream,5)
            o.Brass.line((s*5,-13,33),(s*21,-13,33),1.8,cream,5)
def bakery():
    o=Object('Bakery')
    c='f6deab'; m=o.Frame
    with o.at((-173,0,0)):
        wall(o,546,616,474,243,c)
        roof(o,546,616,474,243,full=True,over=40)
        roof_beams(o,546,616,474,243)
        for side in range(4):
            w,d=(546,616) if side%2==0 else (616,546)
            with o.at((0,0,0),side*pi*.5):
                m.box((0,-d*.5-5,265),(w+14,16,23),oak)
                m.box((0,-d*.5-8,275),(w+18,19,6),honey)
                for s in (-1,1):
                    timber(m,(s*w*.445,-d*.5-9,448),(s*w*.29,-d*.5-9,371),9.9,12,oak)
                if side in (1,3):
                    for x in (-184.,0.,184.):
                        window(o,x,-d*.5,309,71,108,jade,True,False)
                        if side==3: window(o,x,-d*.5,102,76,107,jade,False,True)
                else:
                    for x in (-108,108):
                        window(o,x,-d*.5,312,96,114,jade,True,side==0)
                    m.box((0,-d*.5-7,368),(12,15,194),oak)
                    if side==2:
                        window(o,112,-d*.5,111,96,111,jade,True,True)
                        door(o,(-92,-d*.5,0))
        chimney(o,(-123,102,504),88,262)
        bakesign(o,(0,-333,568),71)
        # A tiny copper weather vane above the gable.
        o.Brass.line((0,-238,719),(0,-238,811),3.8,steel,8)
        o.Brass.orb((0,-238,787),8.9,straw,10,5)
        o.Brass.line((-42,-238,786),(46,-238,786),2.09,straw,6)
        o.Brass.tube([(-52,-238,786),(-26,-238,786)],[(14.,3.1),(.52,2.1)],straw,6,axis=Z)
        o.Brass.tube([(32,-238,786),(55,-238,786)],[(9.,3.5),(.43,.67)],straw,6,axis=Z)
    door(o,(-89,-308,0),124,171,jade)
    lantern(o,(14,-308,229))
    lantern(o,(-189,-308,221))
    window(o,-313,-308,82,142,117,jade,False,True,True)
    for s in [-1,1]:
        m.box((-316+s*92,-320,139),(28,13,120),pine)
        for j in range(9): o.Furnish.box((-316+s*92,-332,88+j*13),(25,12,9.64),jade,rot=(.12,0,0))
    # East wing sits back behind a deep working counter.
    with o.at((259,-6,0)):
        wall(o,366,445,374,161,'f6d398')
        roof(o,366,549,374,161,full=True,over=33)
        for s in (-1,1):
            m.box((s*177,-271,188),(23,141,376),c)
            m.box((s*173,-342,176),(21,18,352),oak)
            m.box((s*173,-351,21),(32,35,58),chestnut)
            m.box((s*174,-351,258),(35,32,21),wood)
            timber(m,(s*171,-351,228),(s*118,-355,273),12,11,cedar)
        m.box((0,-278,314),(366,123,127),c)
        m.box((0,-341,257),(370,22,22),oak)
        m.box((0,-270,45),(342,142,89),pine)
        m.box((0,-326,45),(328,37,77),jade)
        for j in range(10):
            slat(o.Furnish,((j-4.5)*31.8,-349,45),(30.17,12,77),shade(jade,rnd(.91,1.18)),1)
        for z in [8,79]:
            m.box((0,-348,z),(341,22,14),pine)
        m.box((0,-330,91),(354,119,12),cedar,edge=1.2)
        for j in range(5):
            o.Furnish.box((0,-377+j*24,97),(351,23.4,3.7),shade(honey,rnd(.9,1.07)))
        m.box((0,-390,88),(361,8.2,18),soft)
        o.Detail.box((0,-394.6,94),(358,1.4,3.9),cream)
        # Hand-painted shop sign on a sculpted frame. Type is added in engine.
        m.box((0,-351,312),(337,17,73),umber,edge=4)
        m.box((0,-360,312),(327,9,64),honey,edge=2)
        m.box((0,-365,312),(320,6,56),pine,edge=1.5)
        for s in (-1,1):
            o.Detail.box((0,-369,312+s*24),(310,2.4,1.31),straw)
            for t in (-1,1):
                o.Brass.orb((s*149,-369,312+t*18),3.15,straw,7,4)
            with o.at((s*129,-375,314),(0,-s*.46,0)):
                o.Brass.line((0,0,-17),(0,0,17),1,straw,5)
                for j in range(5):
                    d=-1 if j%2==0 else 1
                    o.Brass.orb((d*3,0,-7+j*5),(2.19,1.24,5.1),cream,6,4,(0,.52*d,0))
        # A little attic porthole above a timber triangle.
        m.box((0,-302,368),(375,19,18),cedar)
        for s in (-1,1):
            timber(m,(s*181,-301,373),(0,-303,537),17,18,oak)
        # Fill the shallow gable under the projecting roof.
        m.close([m.pt(p,'f9d397') for p in [(-184,-295,370),(184,-295,370),(0,-295,535)]])
        circle(o.Glass,0,-307,431,41,'244f5a')
        m.hoop((0,-306,431),41,8,jade,22,7,X,Z)
        m.hoop((0,-309,431),36,2,milk,22,5,X,Z)
        m.box((0,-311,431),(4.,5,72),cream)
        m.box((0,-311,431),(72,5,4.),cream)
        with o.at((183,2,0),pi*.5):
            window(o,21,0,106,105,121,jade,True,True,True)
        # Recessed alcove of loaves, jam pots, curtains and the slate board.
        m.box((0,-241,166),(336,15,176),'563529')
        for k in range(15):
            o.Furnish.box(((k-7)*21.9,-250,177),(21.25,11.25,153),shade('643b28',rnd(.87,1.24)))
        for s in (-1,1):
            m.box((s*142,-277,166),(9,68,167),honey)
        for j,z in enumerate([106,155,204]):
            m.box((0,-272,z),(285,58,6.35),oak)
            o.Furnish.box((0,-303,z+1.33),(288,5,6.16),honey)
            for k in range(6):
                x=(k-2.5)*45.
                if (k>3 and j==2) or (k<2 and j==1):
                    o.Furnish.rings([(z+4,11,11,x,-279),(z+22,11,11,x,-279),(z+26,8,8,x,-279)],coral,9)
                    o.Furnish.rings([(z+25,9,9,x,-279),(z+31,10,10,x,-279)],milk,9)
                    o.Furnish.box((x,-290,z+15),(13,1,9),cream)
                else:
                    bread(o,(x,-274,z+9.11),rnd(.86,1.21),rnd(-.43,.31),kind='round' if (k+j)%3==1 else 'long',rich=True)
        for s in (-1,1):
            for j in range(5):
                x=s*(157-j*13)
                h=38+5*sin(j*1.1)
                o.Cloth.paint(.89).box((x,-308+sin(j*1.73)*2,257-h*.5),(13.16,5.52,h),milk if j%2 else coral)
        o.Cloth.paint()
        pot(o,(-140,-350,100),14,21,shade(ceramic[1],1.24),True,[milk,lemon])
        lantern(o,(-173,-351,249))
    # Vines break up the orthogonal masonry.
    for x,y,z,h in [(-419,-327,449,277),(-378,-331,461,363),(52,-327,461,292),(78,-365,354,206),(413,-358,358,303),(447,-352,359,167),(-443,-358,227,165)]:
        vine(o,(x,y,z),(x-14,y-7,h),int((z-h)*.21),['df685e','eba5b2','f5b4a4'])
    for x,y,r,h in [(-222,-365,21,34),(-185,-362,12,21),(31,-352,24,46),(-432,-349,26,37),(508,-299,25,44)]:
        pot(o,(x,y,0),r,h)
    barrel(o,(-467,-261,1),1.06)
    crate(o,(-452,-324,0),.94,.32,filled=True)
    rope(o,(-443,-341,274),(63,-340,276),35,1.26,umber,13)
    o.done()

def awning():
    o=Object('Awning')
    for j in range(13):
        tint=milk if j%2 else 'dd4a34'
        a=(j-6.5)*29.
        # Canvas is curved along the roll and has a scalloped skirt.
        profile=[(0,0),(-29,-1),(-65,-7),(-92,-16),(-118,-27),(-142,-43)]
        rows=[]
        for k,(y,z) in enumerate(profile):
            rows.append([(a+dx,y,z+sin(dx/29.*pi)*2.7) for dx in (0,7.25,14.5,21.75,29.)])
        o.Cloth.paint(.93).cloth(rows,tint,reverse=True)
        rows=[]
        for t in (0.,.5,1.):
            rows.append([(a+29.*k/8,-142.-t*4,-43.-t*(14.+sin(pi*k/8.)*9.66)) for k in range(9)])
        o.Cloth.paint(.5).cloth(rows,shade(tint,.96),reverse=True)
    o.Cloth.paint()
    for s in (-1,1):
        o.Frame.line((s*177,0,-48),(s*177,-147,-48),3.12,oak,6)
        o.Frame.line((s*177,0,-9),(s*177,-127,-46),2.46,honey,6)
    o.Frame.line((-191,-142,-47),(191,-142,-47),3.41,umber)
    o.done()

def oven():
    o=Object('Oven')
    m=o.Frame
    m.box((0,0,36),(181,141,73),'b7845f',edge=4)
    for j in range(4):
        for k in range(6):
            m.box(((k-2.5)*30,-72,j*16+10),(29.06,9,14.63),choice(rock))
    m.box((0,-4,71),(199,163,14),'ddb570',edge=3)
    m.rings([(73,90,75),(92,89,73),(123,78,66),(148,62,60),(161,44,39),(165,31,28)],'ca6538',22,2,paint=lambda p,t,k:pigment('aa4526','eb8b3f',k*.81+.13*sin(t*8.)))
    # chimney and bright lip
    m.rings([(132,34,32,0,24),(153,29,28,0,24),(172,22,21,0,24),(214,19,19,0,24),(218,26,25,0,24),(228,26,26,0,24)],'9c4731',14)
    m.hoop((0,24,227),23,3.4,soft,14,6)
    m.rings([(227,18,18,0,24),(228.3,18,18,0,24)],dark,14)
    o.Furnish.box((0,-75,91),(103,19,37),umber)
    half(o.Furnish,0,-81,102,55,umber)
    half(o.Furnish,0,-82.5,101,42,'39202a')
    o.Furnish.box((0,-83,91),(82,9,25),'34202a')
    o.Furnish.box((0,-88,81),(104,31,5),oak)
    for j in range(11):
        a=(j+.5)*pi/11
        m.box((52*cos(a),-81,101+52*sin(a)),(20,32,14),choice(ceramic),rot=(0,-a,0),edge=1.6)
    for s in (-1,1):
        m.box((s*52,-84,94),(22,26,25),brick[1],edge=2)
    for j in range(4):
        x=(j-1.5)*17
        m.line((x,-95,86),(x,-87,87),7.6,umber,8)
    o.done()
    h=Object('Door')
    h.Frame.box((0,-2,12),(99,12,25),dark,edge=2)
    half(h.Frame,0,-8.1,21,49,dark)
    arch(h.Brass,0,-9,22,42,2.3,steel)
    h.Brass.box((0,-14,22),(39,9,6),honey,edge=1)
    h.Brass.box((0,-20,22),(47,8,7),soft,edge=1)
    for i in (-1,1):
        h.Brass.box((i*21,-19,22),(4,11,8),steel,edge=.65)
        for z in (3,23,40): h.Brass.orb((i*(41 if z<33 else 35),-11,z),2.06,soft,7,4)
    h.Brass.hoop((0,-10,46),8.25,1.32,soft,15,5,X,Z)
    circle(h.Glow,0,-10,46,6.7,'ffae48')
    h.done()
def bench():
    o=Object('Worktable')
    for side in (-1,1):
        for z in (17.,71.):
            o.Frame.box((0,side*34,z),(238,9,13),cedar)
            o.Frame.box((side*111,0,z),(9,84,13),wood)
        for t in (-1,1):
            o.Frame.box((side*111,t*34,39.5),(13,13,79),oak,edge=1.09)
    o.Frame.box((0,0,79),(249,102,11),wood,edge=2)
    for j in range(6):
        o.Frame.box((0,j*17.-42.5,85),(249,16.86,4.11),shade('d89b5c',rnd(.91,1.07)),edge=.46)
    for s in (-1,1):
        o.Furnish.box((0,54*s,83),(251,6,11),cedar,edge=.7)
    o.Frame.box((0,-39.,49),(211,11,38),jade)
    for j in range(6):
        o.Furnish.box((0,j*13.2-33.1,21.3),(223,12.94,4.31),honey)
    for x in [-81,81]:
        crate(o,(x,0,24),.77,.04,filled=True)
    for i in [-1,0,1]:
        o.Furnish.box((i*68.,-46.,49),(66,9,32),mint,edge=1.3)
        o.Brass.orb((i*68.,-51.,49),(4.5,3.7,4.5),lemon,9,6)
    o.Cloth.box((0,0,87.82),(115.,89.8,1.21),milk)
    for s in (-1,1):
        o.Cloth.box((s*52.,0,88.49),(3.,89.6,.16),coral)
        o.Cloth.box((s*49.,0,88.48),(.78,89.6,.16),coral)
    o.done()
def bakehouse_set():
    bakery(); awning(); oven(); bench()
    o=Object('Walk')
    plank_walk(o,330,195,24.36,13.)
    for s in (-1,1):
        for t in (-1,1):
            o.Frame.line((s*149,t*83,-52),(s*149,t*83,78),9.25,oak,8)
            o.Furnish.orb((s*149,t*83,78),10.51,honey,8,4)
        o.Frame.line((-147,s*83,63),(147,s*83,63),6.,wood,8)
        rope(o,(-144,s*83,46),(147,s*83,46),24,2.21,straw)
    o.done()
if __name__=='__main__':
    begin()
    bakehouse_set()
    house('Coral',550,471,437,191,'ecbc86',jade,brick)
    house('Fern',518,415,289,189,'fce3ae',pine,['4b8e7d','44887c','609884','4a7e72','467d68'])
    house('Blue',497,481,414,162,'f4e1c0',blue,['517a8b','345e72','497182','45718a'])
    house('Rose',557,469,312,166,'f5c5a0',cherry,brick,False)
    finish('town/village')

