"""Windward tower, mill race, sluice puzzle, working piers and boats."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from village import *
def mill():
    o=Object("Mill")
    m=o.Frame
    wall(o,633,553,424,246,'f4d594')
    roof(o,633,553,424,246,full=True)
    roof_beams(o,633,553,424,246)
    for s in (-1,1):
        m.box((0,s*281,246),(649,21,19),umber)
        window(o,148*s,-277,291,83,98,jade,True,True)
        with o.at((s*317,0,0),s*pi*.5):
            m.box((0,-7,237),(579,19,18),umber)
            for j in (-1,1):
                m.box((j*142,-7,212),(19,13,424),oak)
                window(o,192*j,0,287,69,93,blue,False,False)
                if s<0: window(o,134*j,0,84,100,116,blue,True,True)
    door(o,(-115,-277,0),136,163,'9d492b')
    chimney(o,(-187,39,421),71,224)
    # Sack window, suspended beam, harness and hoist.
    window(o,128,-277,92,127,104,pine,False,False)
    m.box((131,-308,98),(158,76,12),honey,edge=2)
    for i in (-1,1):
        timber(m,(131+i*56,-282,55),(131+i*56,-333,92),11,9,oak)
    for s in (-1,1):
        m.box((s*43,-275,510),(24,17,119),cedar)
    m.box((0,-276,511),(79,18,108),chestnut)
    m.box((0,-346,585),(18,157,20),oak)
    timber(m,(0,-275,508),(0,-395,586),12,12,wood)
    o.Furnish.line((-5,-397,583),(-5,-397,326),2.,straw,6)
    o.Furnish.hoop((-5,-397,313),13.,2.,dark,14,5,X,Z)
    lantern(o,(-211,-279,222))
    lantern(o,(251,-279,234))
    pot(o,(-259,-313,0),32,47)
    barrel(o,(254,-331,0),1.2)
    barrel(o,(270,-402,0),.75)
    crate(o,(-252,-377,0),1.07,.15)
    m.line((285,2,174),(581,2,174),23,oak,10)
    m.line((389,2,174),(573,2,174),17,steel,10)
    for s in (-1,1):
        vine(o,(s*295,-295,429),(s*275,-302,221),31,[milk,'9cbcc2'])
    o.done()
    # Axis along +X, two independently fastened rims.
    o=Object("Wheel")
    m=o.Frame
    for s in (-1,1):
        x=s*48
        for j in range(20):
            a=TAU*j/20
            p=V((x,174*sin(a),174*cos(a)))
            m.box(p,(12,56.,21),shade(wood,1.07 if j%2 else .87),rot=(-a,0,0),edge=1.4)
            p=V((x,146*sin(a),146*cos(a)))
            m.box(p,(11,48,11),oak,rot=(-a,0,0))
            p=V((s*57,174*sin(a),174*cos(a)))
            o.Brass.orb(p,4.1,steel,6,4)
        for j in range(8):
            a=TAU*j/8
            m.box((x*.82,88*sin(a),88*cos(a)),(13,16,176),cedar,rot=(-a,0,0))
        m.hoop((x,0,0),185.,2.27,umber,40,4,Y,Z)
        m.line((s*30,0,0),(s*69,0,0),31,oak,14)
        m.line((s*69,0,0),(s*72,0,0),22,steel,14)
    for j in range(20):
        a=j*TAU/20
        # Slightly cupped boards extend past the iron tyres. Water stains
        # stay with each piece as it rises out of the stream.
        with o.at((0,172*sin(a),172*cos(a)),(-a+.18,0,0)):
            paint=shade(honey,.876+.16*sin(a*6+1.15))
            for z in range(3):
                m.box((0,0,(z-1)*16+3),(122,6.87,15.93),paint,edge=.67,
                      paint=lambda p,n: pigment(paint,'45594d',.73*step(-1,26,p.z)))
            m.box((0,1.87,26.5),(124,9.2,3.1),'34585a',edge=.51)
            for s in (-1,1):
                m.box((s*57.6,-.03,2),(4.67,8.68,50.2),'395053',edge=.67)
                for z in (19,-17):
                    o.Brass.line((s*57.61,3.98,z),(s*57.61,5.67,z),1.7,'dfad64',6)
        with o.at((0,0,0),(-a,0,0)):
            o.Brass.box((55.6,0,173.7),(3.36,12.61,22.5),'4b7874',edge=.73)
            o.Brass.line((57.93,0,173.77),(60.92,0,173.77),3.47,'d19c53',6)
            m.box((53.85,0,145.74),(2.13,11.6,14.7),'345557',edge=.39)
            o.Brass.orb((55.23,0,145.74),2.82,'c28a45',6,4)
    for j in range(8):
        with o.at((0,0,0),(-TAU*j/8,0,0)):
            for t in (-1,1):
                timber(m,(40,t*4,69),(40,t*38,142),7.6,7.6,wood,edge=1.18)
            m.box((46.81,0,74.),(4.1,17.,18.2),steel,edge=1.24)
            o.Brass.orb((49.41,0,74.),3.02,'e4a24c',8,4)
            o.Brass.line((68.,0,26.),(73.,0,26.),2.47,'dfa459',6)
    for x,r,w,c in [(70,31,2.31,'456565'),(72.1,21.1,1.41,'dea259'),(72.61,16,1.12,'345453')]:
        m.hoop((x,0,0),r,w,c,36,5,Y,Z)
    o.Brass.line((71.,0,0),(75.4,0,0),10.8,'ab632f',10)
    for j in range(6):
        with o.at((0,0,0),(-TAU*j/6,0,0)):
            o.Brass.orb((75.,0,7.41),(1.6,2.25,4.07),'ffcf6c',8,5)
    o.Brass.orb((75.,0,0),4.37,'ffecb6',8,5)
    o.done()
    o=Object('Sack')
    m=o.Furnish
    def wrinkle(q,t,k):
        return q+V((sin(t)*sin(7*t+k)*2,cos(t)*cos(t*7-k)*2,.96*cos(t*6+k)))
    m.rings([(0,15,14),(3,23,21),(21,26,24),(39,23,22),(53,17,16),(59,8,8),(62,11,10),(69,14,13),(68,4,4)],cream,16,smooth=2,warp=wrinkle,
             paint=lambda p,t,k:shade('eed59b',.79+.14*sin(t*7+k*.3)+.18*sin(k*pi)))
    for j in range(3): m.hoop((0,0,58+j*1.36),9.41,1.41,cedar,13,4)
    for j in (-1,0,1):
        m.line((0,-26,13),(8*j,-25.2,41-4*abs(j)),1.1,'936337',4)
        for h in range(3):
            m.orb((j*(h+3.1),-25.8,29+h*4-abs(j)*4),(1.5,.96,2.65),wood,5,3,(0,j*.34,0))
    o.done()
def windmill():
    o=Object('Windmill')
    m=o.Frame
    m.rings([(-64,296,296),(12,286,286),(131,262,262),(343,231,231),(640,184,184),(689,177,177)],
        milk,26,paint=lambda p,t,k:shade('f6dfb3',.947+.063*k+.033*cos(t*4)))
    for r,z,h,c in [(285,18,41,mortar),(279,65,22,rock[1]),(244,258,21,honey),(194,638,31,umber),(206,658,15,honey),(206,683,23,oak)]:
        m.rings([(z-h*.5,r+5,r+5),(z+h*.5,r+2,r+2)],c,28,cap=False)
    for j in range(28):
        with o.at((0,0,0),j*TAU/28):
            for k in range(3):
                o.Furnish.box((0.,-286+k*3.2,18+k*22.1),(61.6-k*.8,12,21.1),choice(rock))
            for k in range(4):
                z=rnd(98,625)
                r=281.-z*.155
                o.Detail.box((rnd(-11,17),-r-1,z),(rnd(16,31),12.,14.4),choice(['d28b57','e6bf85','c7744f']))
    for j in range(4):
        with o.at((0,0,0),j*pi*.5):
            if j==0:
                door(o,(0,-274,0),125,172,blue)
                lantern(o,(-103,-266,221))
            else:
                window(o,0,-262,101,86,106,jade,True,False)
            window(o,0,-228,328,84,91,blue,False,False,True)
            for side in (-1,1): timber(m,(side*56,-246,306),(side*56,-197,381),13,11,oak)
    for k in range(12):
        t=k/12
        r=222*(1.-t)**.78
        rr=222*(1.-(k+1)/12.)**.78
        m.rings([(692+k*14.,r,r),(710+k*14.,max(8.,rr),max(8.,rr))],brick[k%6],29,cap=False,
                paint=lambda p,a,b:shade(brick[k%6],.93+.077*sin(a*7.)+.071*b))
    m.rings([(848,26,26),(879,7,7),(923,2,2)],steel,13)
    m.orb((0,0,914),10,straw,9,4)
    m.line((0,-143,591),(0,-319,591),29.,oak,15)
    m.line((0,-219,591),(0,-349,591),21.,steel,15)
    o.done()
    o=Object('Sails')
    for s in range(4):
        with o.at((0,0,0),(0,s*pi*.5,0)):
            m=o.Frame
            m.box((0,0,246),(16,16,507),oak)
            m.box((91,0,323),(8,11,361),honey)
            for j in range(9):
                m.box((51,0,146+j*44.6),(108,10,6.4),wood)
            for i in range(7):
                k=i*44.6
                o.Cloth.paint(.85)
                o.Cloth.cloth([[(6,-4,147+k),(48,-16,147+k),(91,-3,147+k)],[(6,-4,190+k),(48,-19,190+k),(91,-3,190+k)]],shade(milk,.97+.046*sin(i)),reverse=True)
                o.Cloth.paint()
            o.Cloth.paint(.8).box((49,-7,481),(84,5,40),coral)
            o.Cloth.paint()
            m.line((0,-1,35),(85,0,146),3.9,cedar,6)
    o.Frame.line((0,15,0),(0,-21,0),38.,oak,14)
    o.Brass.line((0,-22,0),(0,-35,0),27.,straw,14)
    o.Brass.orb((0,-38,0),18.,umber,11,5)
    o.done()
def lighthouse():
    o=Object("Beacon")
    m=o.Frame
    for j,(z,r,c) in enumerate([(-85,239,'b6a392'),(96,213,milk),(306,178,coral),(496,155,milk),(712,130,coral)]):
        z2,r2=[(96,213),(306,178),(496,155),(712,130),(798,121)][j]
        m.rings([(z,r,r),(z2,r2,r2)],c,26,paint=lambda p,t,k:shade(c,.93+.072*k+.025*sin(6*t)))
    m.rings([(787,121,121),(823,166,166),(851,178,178),(864,171,171)],dark,30)
    m.hoop((0,0,836),175,7,milk,30,6)
    for j in range(22):
        a=j*TAU/22
        m.line((166*sin(a),166*cos(a),852),(166*sin(a),166*cos(a),939),3.61,steel,5)
    for z in (892,937): m.hoop((0,0,z),167.,3.56,dark,32,5)
    for j in range(10):
        a=j*TAU/10
        m.line((106*sin(a),106*cos(a),859),(106*sin(a),106*cos(a),1013),6.9,dark,6)
    o.Glass.rings([(864,94,94),(1004,95,95)],'ffcb67',10)
    for z in (911,963): m.hoop((0,0,z),108.,3.37,dark,12,4)
    m.rings([(1002,133,133),(1019,139,139),(1053,103,103),(1087,56,56),(1097,11,11)],'38565b',22)
    m.line((0,0,1079),(0,0,1166),4.73,steel,7)
    m.orb((0,0,1156),11,straw,8,5)
    for j in range(7):
        with o.at((0,0,0),j*1.54):
            if j==0: door(o,(0,-213,0),119,163,cherry)
            else:
                z=138+j*83
                r=220-z*.132
                window(o,0,-r-3,z,47,68,blue,False,False,True)
    lantern(o,(101,-198,187),1.18)
    pot(o,(-89,-208,0),27,43)
    o.done()

def troughs():
    from canal import supply,cartridge,drifting,mossbank,handwheel
    supply()
    cartridge("Elbow",True)
    cartridge("Chute",False)
    drifting()
    mossbank()
    handwheel()
    o=Object('Intake')
    o.Frame.rings([(-44,107,107),(-22,152,152),(0,152,152)],'989383',18)
    for j in range(18):
        with o.at((0,0,0),TAU*j/18):
            o.Frame.box((0,-132.,9.),(49,28,41),choice(rock),edge=3)
    o.done()

def docks():
    o=Object("Jetty")
    m=o.Frame
    # Local +Y points inland. The jetty starts at z=21.7, from end to end 15.8m.
    plank_walk(o,318,1580,26.27,13.)
    with o.at((0,-584,0)):
        for s in [-1,1]:
            with o.at((s*242,0,0)):
                plank_walk(o,166,413,25.8,13.)
        for s in (-1,1):
            m.box((s*320,0,-7),(21,420,22),oak)
    for s in (-1,1):
        for k in range(6):
            y=753-k*222
            x=s*151
            if k>4: x=s*292
            m.line((x,y,-211),(x,y,91),13.1,oak,10)
            m.line((x,y,87),(x,y,95),14.3,soft,10)
            for j in range(3):
                o.Furnish.hoop((x,y,72+j*3.16),14.,1.86,straw,10,4)
            if k<4:
                rope(o,(x,y,73),(x,y-222,73),34,2.84,cream,4 if k==1 and s==1 else 0)
        for k in (-749,-388):
            m.line((s*305,k,-189),(s*305,k,59),13.5,wood,10)
            m.line((s*305,k,56),(s*305,k,68),16.4,honey,10)
        m.box((s*149,786,182),(18,17,388),oak,edge=2)
        lantern(o,(s*149,761,328),1.14)
    m.box((0,792,353),(358,23,22),wood)
    m.box((0,791,372),(378,56,17),jade)
    m.box((0,777,358),(174,13,57),umber,edge=2)
    m.box((0,769,358),(165,8,51),pine)
    rope(o,(-139,648,381),(141,648,381),42,1.61,umber,8)
    for s in (-1.,1.):
        m.line((s*148,748,91),(s*139,648,390),4.,honey,6)
    barrel(o,(-101,113,6),.96)
    barrel(o,(-99,43,6),.7)
    # Stack by the outer post. The clear strip between the boxes and
    # the coppersmith's table belongs to the walk back from the ferry.
    crate(o,(282,-443,6),.94,.064)
    crate(o,(282,-443,39.84),.78,-.075)
    barrel(o,(-208,-392,6),.95)
    # Rope coil and bright life ring.
    for j in range(4): o.Furnish.hoop((-210,-584,8+j*2.76),(41-j*4,33-j*2),2.67,cream,16,5)
    m.hoop((-275,-415,39),31.,9.4,coral,20,7,X,Z)
    for j in range(4):
        a=j*pi*.5
        o.Furnish.line((-275+31*sin(a-.24),-415,39+31*cos(a-.24)),(-275+31*sin(a+.24),-415,39+31*cos(a+.24)),10.61,milk,9)
    o.done()
def hull(o,motor=False):
    # Fine sheers rise towards bow and stern along the local X axis.
    m=o.Frame
    def flare(p,a,k):
        p.z+=31*abs(p.x/261.)**3+.052*p.x
        p.y*=1.-.137*p.x/261.
        return p
    rows=[(-55,146,39),(-29,196,54),(-6,216,73),(11,241,84),(42,261,91),(67,272,93),(71,274,96),(76,274,96),(76,264,86),(25,229,65),(13,224,64)]
    colors=[dark,pine,'278780','23958b','fcf1d1','fdedc2','a54b2e',honey,wood,cedar,umber]
    m.rings(rows,milk,29,power=.77,warp=flare,paint=lambda p,t,k:colors[round(k*10)])
    for i,z,w,d,c in [(0,68,273,94,wood),(1,39,261,92,coral),(2,29,256,89,jade)]:
        line=[]
        for j in range(29):
            t=TAU*j/29
            line.append(flare(V((w*signpow(sin(t),.77),-d*signpow(cos(t),.77),z)),t,1.))
        m.tube(line,4.4 if i==0 else 2.87,c,6,loop=True,axis=Z)
    if motor: return
    for j in range(10):
        y=(j-4.5)*13
        m.box((0,y,24),(418-abs(y)*1.25,12.,8.),shade(wood,rnd(.91,1.09)))
    for s in (-1.,1.):
        m.box((s*127,0,57),(44,149,7),honey)
        for side in (-1.,1.):
            o.Furnish.orb((s*126,side*92,33),(10,9,24),milk,9,5)
            o.Furnish.line((s*126,side*90,76),(s*126,side*94,52),2.,umber,5)
def ships():
    o=Object('Skiff')
    hull(o)
    for i in (-1,1):
        o.Frame.line((-119,i*101,88),(121,i*47,65),3.26,honey,6)
        o.Frame.orb((-104,100*i,89),(43,11,4.46),wood,8,5,(0,.06,-i*.24))
    o.done()
    o=Object('Yacht')
    hull(o)
    m=o.Frame
    m.line((26,0,16),(26,0,549),[6.,3.6],oak,8)
    for s in (-1,1):
        m.line((26,0,127),(s*189,0,116),4.,wood,7)
    rope(o,(-247,0,95),(26,0,536),8.,1.23)
    rope(o,(249,0,95),(26,0,536),6.,1.21)
    for s in (-1,1):
        strips=[]
        for j in range(8):
            a=j/7
            strips.append([(26+s*(11+i*41.1*(1-a*.963)),sin(i*pi*.25)*43*(1-a),134.+a*(362 if s==1 else 325)) for i in range(5)])
        o.Cloth.paint(.6).cloth(strips,lambda p,u,v:coral if (v<.16 or v>.92) and s>0 else shade(milk,.91+.15*u),reverse=True)
        o.Cloth.paint()
    o.Cloth.paint(.47).cloth([[(27,0,546),(-85,7,552)],[(27,0,503),(-85,7,550)]],coral,reverse=True)
    o.done()
    o=Object('Ferry')
    with o.at((0,0,0),0.,1.64):
        hull(o,motor=True)
    m=o.Frame
    for j in range(8):
        m.box((-12,(j-3.5)*27,122),(660-6*abs(j-3.5)**2,26,9),shade(wood,rnd(.89,1.06)))
    m.box((-54,0,197),(341,206,154),milk,edge=8)
    m.box((-54,0,162),(350,209,71),jade,edge=5)
    m.box((-54,0,270),(381,247,18),coral,edge=6)
    m.box((-33,0,309),(222,173,77),cream,edge=8)
    m.box((-33,0,353),(251,209,15),coral,edge=3)
    for h,x,w,d,c in [(262,-54,368,242,cherry),(340,-33,238,192,oak),(198,-54,355,214,straw),(138,-54,351,211,pine)]:
        m.box((x,0,h),(w,d,6),c,edge=2)
    for s in (-1.,1.):
        # Timber frames, glazing bars, navy inset, cream piping and pennon.
        for j in range(4):
            for x,y,z,w,h in [(-179+j*81,106,229,61,47),(-107+j*51,88,314,38,42)]:
                m.box((x,(y+2)*s,z),(w+8,8,h+8),dark,edge=3)
                o.Glass.box((x,(y+7)*s,z),(w,6,h),'315965',edge=2.7)
                o.Furnish.box((x,(y+10)*s,z+9),(w+3,3.6,2.8),oak)
                o.Furnish.box((x,(y+10)*s,z),(2.8,3.6,h+3),oak)
                o.Furnish.box((x,(y+8)*s,z-h*.5-3),(w+11,10,7),honey,edge=1.6)
        m.box((-54,106*s,167),(181,6,49),cream,edge=3)
        m.box((-54,109*s,167),(175,6,44),pine,edge=2)
        for side in [-1,1]:
            o.Brass.orb((-54+side*78,112*s,167),4.3,straw,8,4)
            for k in [0,1]:
                o.Brass.box((-54+side*127,107*s,164+10*k),(54-16*k,4,3.82),straw)
        m.box((41+4*s,93*s,278),(109,6,7),milk)
        m.box((105,108*s,228),(9,9,71),oak,edge=1.2)
        m.box((-212,106*s,227),(7,8,71),oak)
        # A salt-stained ladder up to the wheelhouse.
        if s>0:
            for d in (-1,1): m.line((-189+d*19,125,124),(-189+d*19,112,309),3.1,dark,6)
            for i in range(8): m.box((-189,123-1.6*i,145+22*i),(41,8,5),wood,edge=1)
        with o.at((-236,64*s,251),(.0,.0,-pi*.5),.98):
            lantern(o,(0,0,0),1.04)
        for j in [-1,1]:
            xf=79 if j>0 else -145
            m.box((xf,43*s,315),(6,66,55),dark,edge=2)
            o.Glass.box((xf+3*j,43*s,315),(5,58,49),'285360',edge=2.2)
            m.box((xf+5*j,43*s,317),(5,5,53),wood)
        # Brass-capped bowsprit, mooring lines and two skylights on the bow.
        o.Brass.orb((247,s*109,211),7.1,straw,8,4)
        o.Brass.orb((-268,s*109,222),7.1,straw,8,4)
        m.line((192,s*110,126),(192,s*110,197),3.7,oak,6)
        m.line((226,s*108,127),(226,s*108,201),3.55,oak,6)
        rope(o,(127,s*109,164),(247,s*109,166),11.1,1.91)
        rope(o,(247,s*109,203),(313,.0,220),15.8,1.91)
        for x in [-309,276]:
            sign=1 if x>0 else -1
            with o.at((x,s*(108 if x<0 else 88),119),-s*sign*.245):
                o.Furnish.line((0,-9,0),(0,9,0),14.,dark,14)
                o.Brass.hoop((0,9*s,0),14.,3.62,straw,14,5,X,Z)
        m.line((-268,s*109,125),(-268,s*109,222),6.2,umber,6)
        m.line((247,s*109,128),(247,s*109,209),4.66,umber,6)
        rope(o,(-273,s*109,211),(-216,s*109,212),9.,1.62)
        rope(o,(127,s*109,202),(247,s*109,203),17.2,1.62)
        m.hoop((154,s*121,151),32.,9.4,'dd4a21',22,7,X,Z)
        for j in range(4):
            a=j*pi*.5
            m.line((154+32*sin(a-.21),121*s,151+32*cos(a-.21)),(154+32*sin(a+.21),121*s,151+32*cos(a+.21)),10.56,milk,7)
        for j in range(4):
            x=j*112-152.
            y=158.-x*.042-abs(x)*.076
            o.Furnish.rings([(27,8,8,x,y*s),(42,17,17,x,y*s),(69,18,18,x,y*s),(90,11,11,x,y*s),(98,4,4,x,y*s)],milk,11)
            o.Furnish.rings([(81,16,16,x,y*s),(90,12,12,x,y*s),(98,5,5,x,y*s)],pine,11)
            o.Furnish.hoop((x,y*s,53),17,1.7,'d9c092',11,4)
            o.Furnish.line((x,(y-16)*s,122),(x,y*s,93),2.24,umber,5)
    # Cargo, coiled lines, a cabin door, foredeck nav lights and a foghorn.
    m.box((117,0,196),(7,83,132),dark,edge=3)
    m.box((122,0,194),(6,72,126),wood,edge=2)
    o.Glass.line((125,0,217),(132,0,217),21.,'254562',19)
    o.Brass.hoop((132,0,217),21.,3.4,straw,23,6,Y,Z)
    o.Brass.orb((128,-26,177),5.1,straw,8,5)
    for z in [147,157,167]:
        m.box((126,0,z),(4,53,5),oak)
    crate(o,(-296,13,128),1.09,.08,honey)
    barrel(o,(178,36,127),.96)
    for j in range(4):
        o.Furnish.hoop((256,-17,130+4.6*j),34.-j,3.27,cream,22,6)
    for s in [-1,1]:
        with o.at((98,83*s,273),.0,.62):
            o.Glow.rings([(3,13,13),(26,13,13),(35,4,4)],'ff472b' if s>0 else '72ffce',9)
            m.hoop((0,0,3),14,3.,dark,11,5)
    with o.at((-46,-36,377),(0.,1.487,0.)):
        o.Brass.rings([(-17,9,9),(2,6,6),(24,6,6),(36,12,12),(42,18,18),(47,20,20)],straw,13)
        m.line((0,0,46),(0,0,48),17.,chestnut,12)
    m.line((-34,-36,361),(-34,-36,376),4.,dark)
    m.rings([(260,33,33,-181),(357,34,34,-181),(399,31,31,-181)],dark,14)
    m.rings([(327,34,34,-181),(371,34,34,-181)],coral,14)
    m.rings([(380,35,35,-181),(395,35,35,-181)],straw,14)
    m.line((26,0,359),(26,0,521),4.51,oak,8)
    m.line((314,0,146),(314,0,229),4.11,oak,7)
    rope(o,(310,0,223),(26,0,499),41.,1.7,umber,9)
    rope(o,(-346,0,152),(26,0,499),62.,1.63,umber,11)
    m.orb((26,0,524),8.,straw,11,6)
    for i in range(7):
        def pennant(t,h):
            return (26.-t*154,sin(t*8.)*11.5,516+sin(t*5.)*4.-(1.-.93*t)*h*49)
        a,b=i/7.,(i+1)/7.
        o.Cloth.paint(1.-a*.96).cloth([[pennant(a,h),pennant(b,h)] for h in [0.,1.]],milk if i==1 else coral,reverse=True)
    o.done()
def extras():
    o=Object("Marker")
    m=o.Frame
    m.box((0,0,91),(14,14,191),oak,edge=2)
    for i in range(2):
        s=1 if i==0 else -1
        z=153-39*i
        m.box((s*6,-8,z),(118,9,29),wood if i==0 else jade,edge=1.83)
        m.box((65*s,-8,z),(21,9,21),wood if i==0 else jade,rot=(0,.785,0))
    m.orb((0,0,188),11.,soft,8,5)
    o.done()
    o=Object("Fence")
    for s in (-1,1):
        o.Frame.box((s*91,0,44),(14,14,104),oak,edge=1.9)
        o.Frame.rings([(95,11,11,s*91),(103,1.,1.,s*91)],honey,4)
    for z in [37,79]: o.Frame.box((0,0,z),(179,9,11),wood)
    o.done()
    o=Object("Streetlight")
    o.Frame.rings([(-11,18,18),(17,19,19),(33,11,11),(47.,8.,8.),(284,7,7),(313,11,11),(323,4,4)],'325356',10)
    o.Frame.hoop((0,0,47),9,2.3,honey,12,6)
    lantern(o,(0,0,286),1.58)
    o.Frame.orb((0,0,325),8,straw,9,4)
    o.done()
    o=Object("Stripes")
    rope(o,(-354,0,0),(354,0,0),91.,1.,umber,17)
    o.done()
if __name__=='__main__':
    begin()
    mill(); windmill(); lighthouse(); troughs(); docks(); ships(); extras()
    finish('town/landmarks')
