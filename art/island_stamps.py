"""The three pictures in Mum's letters. Each is 28.4 mm across.

Draw in a 100 unit square with its origin at the lower left, then face
the drawings toward the address. A second pass of ink is a separate
piece, so Xiaoman can catch a glint of the beam or a little boat.
"""
from props import *

cream='fff2c6'
paper='fff8d5'
sun='ffcc56'
brick='db543c'
marine='1c465e'
deep='15384f'
class Ink:
    def __init__(self,label):
        self.o=Object(label)
        self.m=self.o.Held
    def at(self,p,h):
        x,y=p
        # Reverse both face and reading order on the back of the letter.
        return self.m.pt(((50.-x)*.0284,h*.006,(y-50.)*.0284),self.tone)
    def fill(self,h,c,path):
        if len(path)<3:return
        if sum(u[0]*v[1]-v[0]*u[1] for u,v in zip(path,path[1:]+path[:1]))<0.:
            path=path[::-1]
        face=[]
        for p in path:
            self.tone=c(*p) if callable(c) else c
            face.append(self.at(p,h))
        self.m.close(face)
    def rect(self,h,c,x,y,w,r):
        self.fill(h,c,[(x,y),(x+w,y),(x+w,y+r),(x,y+r)])
    def wash(self,h,bottom,top,low=0.,high=100.):
        self.rect(h,lambda x,y:pigment(bottom,top,(y-low)/(high-low)),.0,low,100.,high-low)
    def dot(self,h,c,x,y,r,w=None,a=.0,n=13):
        w=r if w is None else w
        self.fill(h,c,[(x+r*cos(t)*cos(a)-w*sin(t)*sin(a),y+r*cos(t)*sin(a)+w*sin(t)*cos(a))
                    for t in [i*TAU/n for i in range(n)]])
    def stroke(self,h,c,path,width=1.,smooth=2):
        data=[(*p,width if type(width) in (float,int) else width[i]) for i,p in enumerate(path)]
        data=curve(data,smooth) if smooth>1 else data
        last=None
        for j,(x,y,r) in enumerate(data):
            a=data[max(0,j-1)]
            b=data[min(j+1,len(data)-1)]
            length=max(.001,sqrt((b[0]-a[0])**2+(b[1]-a[1])**2))
            normal=((b[1]-a[1])/length,-(b[0]-a[0])/length)
            pair=[(x+r*normal[0]*s,y+r*normal[1]*s) for s in [-.5,.5]]
            if last:self.fill(h,c,last+pair[::-1])
            last=pair
    def cloud(self,h,x,y,w,c=cream):
        self.fill(h,c,[(x+u*w,y+v*w) for u,v in [(0,0),(.19,.044),(.27,.124),(.333,.124),
                    (.465,.255),(.602,.237),(.71,.139),(.854,.117),(.9,.038),(1.,0)]])
    def gull(self,h,x,y,w,c=paper):
        coords=[(-.558,.139),(-.342,.183),(-.159,.139),(.0,.02),(.137,.194),(.303,.244),(.489,.231)]
        self.stroke(h,c,[(x+u*w,y+v*w) for u,v in coords],[w*r for r in [.009,.069,.128,.131,.113,.077,.007]],3)
    def star(self,h,x,y,w,c=paper):
        for v in [-1.,1.]:
            self.fill(h,c,[(x+v*w,y),(x+.18*v*w,y+.104*w),(x,y+1.48*w),
                (x-.12*v*w,y),(x,y-1.48*w),(x+.19*v*w,y-.244*w)])
    def daisy(self,h,x,y,w,c=paper,n=7):
        for i in range(n):
            a=i*TAU/n+.229
            self.dot(h,c,x+.584*w*cos(a),y+.584*w*sin(a),.526*w,.244*w,a,9)
        self.dot(h+1,'d17a27',x,y-.046*w,.314*w,n=10)
        self.dot(h+2,sun,x-.012*w,y+.035*w,.278*w,n=11)
    def done(self):self.o.done()

def littoral(p):
    # A small white tower and a red lantern. The lights in the village
    # below are alive long after the last ferry has left the harbour.
    p.wash(1,'dc8472','132c63')
    p.dot(2,'ffda87',24,78,10.,n=28)
    p.dot(3,'39497b',27,82,9.16,n=28)
    for x,y,w in [(40,84,1.43),(36,69,.84),(86,86,1.74),(92,59,.75),(12,61,1.15),(9,95,.76),(55,93,.94),(45,59,.72)]:
        p.star(3,x,y,w)
    p.cloud(3,1,49,25,'de99a0')
    p.cloud(3,76,47,23,'ecadaa')
    p.gull(3,83,69,14,'ffeeb5')
    p.gull(3,44,60,10,'fbdcba')
    p.gull(3,91,76,7)
    p.fill(4,'395679',[(0,43),(13,44),(21,49),(29,49),(48,39),(59,38),(78,46),(83,43),(96,46),(100,45),(100,22),(0,22)])
    p.wash(5,'153361','5092ae',0.,37.)
    for i in range(13):
        w=8.+4.*cos(i*3.85)
        x=20.+6.1*sin(i*7.13)
        y=35.-2.7*i
        p.stroke(6,'ffa968' if i%4 else 'ffd58a',[(x-w,y),(x,y+.46),(x+w,y+.09)],[.09,1.13,.07])
    for i in range(25):
        x=61.+31.*sin(3.416*i)
        y=1.7+34.*((i*.207)%1.)
        p.stroke(6,'8fc7c9',[(x-6,y-.45),(x,y),(x+5.,y)],[.0,.83,.05])
    p.fill(7,deep,[(100,12),(94,16),(82,16),(68,21),(59,20),(48,27),(31,28),(33,31),(30,31),(39,36),
                (48,38),(51,44),(60,46),(64,51),(69,48),(72,39),(82,35),(95,36),(100,28)])
    p.fill(8,'327786',[(100,29),(82,31),(57,36),(42,34),(49,38),(56,46),(70,48),(82,37),(100,37)])
    p.fill(8,'eb9c6e',[(55,39),(59.4,67),(69.6,67),(74,39)])
    p.fill(9,cream,[(55,39),(59.4,67),(65.,67),(65.4,39)])
    for y,w in [(46,8.4),(60,6.1)]:
        p.fill(10,brick,[(64.5-w,y),(65.-w,y+5),(64.+w,y+5),(64.5+w,y)])
    p.rect(11,marine,62,40,3.2,6.2)
    p.rect(10,marine,55,66,19.1,2.8)
    p.rect(10,deep,58,68,13.,10.)
    p.rect(11,sun,59.4,69,10.1,7.1)
    p.rect(12,cream,60.8,69,5.3,7.1)
    for j in range(2):p.rect(13,marine,61.+5.31*j,69,.96,7.19)
    p.fill(14,brick,[(55,77),(64.5,86),(74,77)])
    p.fill(15,'ff9155',[(55,77),(64.5,86),(63,77)])
    p.dot(15,cream,64.5,86,1.3)
    p.rect(15,marine,64,86,.99,5.64)
    p.fill(16,'e65134',[(65,88.2),(65,91.94),(72,90.6)])
    for i in range(6):
        x=47.+8.*i
        y=30.+3.6*sin(i*.978+.03)
        w=4.6 if i in (1,5) else 3.47
        p.rect(11,'986575',x-w*.75,y,w*1.5,5.4)
        p.fill(12,deep,[(x-w,y+4),(x+1.,y+8.),(x+w,y+4)])
        for s in [-1,1]:p.rect(13,sun,x-1.+s*.297*w,y+.78,1.5,2.6)
    p.done()
    rays=Ink("LookTwice")
    for sign in (-1,1):
        def light(x,y):return pigment('ffea97','fffde8',1.-abs(x-64.4)/63.)
        x=64.+sign*(32. if sign>0 else 57.)
        rays.fill(20,light,[(x,78.),(64.,72.),(x,64. if sign>0 else 61.)])
    rays.dot(21,cream,64.5,72.4,5.1,n=17)
    rays.star(22,64.5,72.4,7.17,'ffffff')
    for j in range(5):rays.stroke(20,'ffdc64',[(45.+.85*j,22.-3.*j),(62.-.24*j,22.3-3.*j)],[.1,1.12])
    rays.done()

def red_tide(p):
    # Ridges recede to the horizon in the colours of a red sea.
    p.wash(1,'ffd67c','5ba9cf')
    p.cloud(2,0,74,29)
    p.cloud(2,62,71,37,'fff6d7')
    p.cloud(2,25,64,22)
    p.dot(2,'fff4ae',39,83,8.8,n=23)
    p.fill(3,'7ca6a5',[(0,46),(0,70),(14,65),(20,67),(36,57),(60,60),(66,65),(77,68),(83,72),(100,61),(100,46)])
    p.fill(4,'416a76',[(0,54),(0,63),(18,62),(34,52),(72,53),(85,62),(95,61),(100,64),(100,43)])
    p.rect(5,'3097ac',0,40,100,16)
    for i in range(11):
        x=48.+41.*sin(i*1.931)
        y=54.-.87*i
        p.stroke(6,'70dfdf',[(x-6,y),(x+7,y+.36)],[.81,.0])
    for x,y in [(28,55),(14,50),(74,62),(82,68),(93,54)]:
        p.rect(7,'fff3c6',x,y-19,5,18)
        p.fill(8,'a44531',[(x-2,y-3),(x+2.8,y+3),(x+7,y-3)])
        for i in range(2):p.rect(8,'6c3853',x+1.2,y-7-6*i,2.3,2.7)
    for j in range(4):
        y=51.-j*15.
        phase=(j%2)*36.
        def edge(x):
            return max(.46,y+7.*cos(TAU*(x*.017+phase*.017))+.032*(x-50.))
        shade=['ee6c43','d04c31','ad3833','833239'][j]
        fire=['ffc35c','fa914a','ed7137','dd4930'][j]
        for k in range(25):
            a=4.*k
            b=a+4.
            c,d=edge(a),edge(b)
            p.fill(9+j*3,lambda x,v:pigment(shade,fire,(v-y+5.)*.112),[(a,max(.0,c-32)),(b,max(.0,d-32)),(b,d),(a,c)])
        ridge=10+j*3
        for k in range(4):
            row=[(a*2.,edge(a*2.)-2.36*k) for a in range(51)]
            if j==3:row=[r for r in row if r[1]>1.]
            if j==3 and k:continue
            if j==3:
                for a,b in zip(row,row[1:]):
                    if b[0]-a[0]<3.:p.stroke(ridge,'ffc072',[a,b],1.06,1)
            elif len(row)>1:
                p.stroke(ridge,['ffe390','af482f','a33732','ff9461'][k],row,.981 if not k else .681,1)
        for x in range(3,100,5):
            z=edge(x)
            if z<9:continue
            p.stroke(ridge+1,shade,[(x,z-.76),(x-1.43,z-8.)],[.31,1.06],1)
    p.gull(9,67,81,21,marine)
    p.gull(9,85,89,9,marine)
    p.gull(9,56,74,7,marine)
    p.done()
    boat=Ink("RedTide")
    boat.fill(21,'922432',[(45,44),(82,45),(75,39),(52,38)])
    boat.fill(22,'fff2b4',[(46,45),(82,45),(79,43),(49,43)])
    boat.rect(22,'6f392c',63,45,1.41,28)
    boat.fill(23,'fff3d8',[(47,48),(62,69),(62.4,47)])
    boat.fill(23,'f6c45e',[(66,67),(67,47),(79,49)])
    boat.fill(24,'e5442f',[(64,68),(63,73),(74,70)])
    boat.stroke(25,'ffdb7a',[(47,37),(55,36),(71,37),(83,41)],[.0,1.47,1.31,.1])
    boat.done()

def parasol(p):
    p.wash(1,'f4dc90','577ba6')
    p.cloud(2,7,79,47,'adc6ca')
    p.cloud(2,53,72,45,'e7efda')
    p.fill(3,'749886',[(.0,32),(.0,46),(23,59),(47,50),(70,33),(81,36),(97,42),(100,42),(100,24)])
    p.fill(4,'52846e',[(0,0),(0,40),(21,44),(40,47),(73,35),(100,31),(100,0)])
    p.fill(5,'335f58',[(0,0),(0,24),(14,18),(38,22),(80,19),(100,24),(100,0)])
    p.rect(5,cream,17,39,10,18)
    p.fill(6,'be4e34',[(14,57),(22,67),(30,57)])
    for j in range(4):
        a=.414+pi*j*.5
        v=(cos(a),sin(a))
        p.stroke(7,'743a34',[(22,57),(22+12*v[0],57+12*v[1])],1.1)
        p.fill(8,cream,[(22+v[0]*s-v[1]*u,57+v[1]*s+v[0]*u) for s,u in [(3,0),(5,2.7),(11,3.4),(14,0)]])
    for j in range(42):
        x=4.4+94.*((j*.419)%1.);y=11.+87.*((j*.1567+.16)%1.)
        p.stroke(7,'c4e2de',[(x,y),(x-2.8,y-6.3)],[.059,1.19])
    for j in range(20):
        x=2.+95.*((j*.369)%1.)
        y=2.+17.*((j*.613+.132)%1.)
        p.dot(8,'79b197',x,y,1.67,.67,.92*(-1. if j%2 else 1.),7)
        p.dot(9,cream,x+.72,y+1.81,.817,.86,0.,7)
    p.stroke(9,'6f4834',[(60,85),(60,32),(63,28),(66,29),(67,33)],2.)
    p.dot(9,'f7a13f',60,85,2.)
    p.fill(10,'13546d',[(24,46),(28,63),(40,73),(60,81),(80,73),(94,61),(97,45)])
    ribs=[(24,46),(37,48),(55,47),(79,48),(97,45)]
    for j in range(4):
        a,b=ribs[j],ribs[j+1]
        x=.5*(a[0]+b[0])
        high=[(34,73),(41,72),(49,72),(73,73),(90,72)]
        path=curve([a,high[j],(60,81),high[j+1],b,(x,a[1]-3.),a],3)[:-1]
        if not j:path=[a,(28,62),(38,73),(49,78),(60,81),(42,70),(39,62),b,(29,43)]
        if j==3:path=[a,(78,65),(73,74),(60,81),(77,77),(91,66),(95,56),b,(88,43)]
        p.fill(11+j,['379bc3','207eaf','50bdde','238bbf'][j],path)
    for x,y in ribs[1:4]:
        p.stroke(15,'b8e0dd',[(60,81),(x+.13*(60-x),69),(x,y)],[.433,1.121,.67])
    # Two pairs of wellies and the bright raincoats below the canopy.
    for x,y,n,c in [(69,14,1.,'e99127'),(47,12,.68,'dc502e')]:
        for s in [-1.,1.]:
            p.rect(12,'5e3540',x+4.32*s*n-1.7,y-4,3.4,11*n)
            p.rect(13,cream,x+4.32*s*n-2.,y-6,5.2,3.17*n)
        p.fill(14,c,[(x-12*n,y),(x-7.17*n,y+25*n),(x+6*n,y+25*n),(x+11*n,y)])
        p.dot(15,marine,x,y+26*n,8.41*n,9.3*n)
        p.fill(16,'ffcc56' if n==1. else 'f67839',[(x-9*n,y+1),(x-7*n,y+20*n),(x-2*n,y+23*n),(x+4*n,y+1.)])
    p.stroke(17,'ffcd71',[(61,34),(57,24),(50,23)],3.14)
    p.daisy(17,69,60,7.1)
    p.done()
    daisies=Ink("CloudDaisies")
    for x,y,w in [(48,58,5.6),(59,69,4.3),(87,55,4.7),(35,56,3.2),(75,71,2.9),(53,49,2.67)]:
        daisies.daisy(20,x,y,w)
    daisies.done()

def album():
    red_tide(Ink("MemoryRidge"))
    littoral(Ink("MemoryBeacon"))
    parasol(Ink("MemoryRain"))
