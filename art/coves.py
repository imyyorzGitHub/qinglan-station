"""Fishing villages beyond the sailing channel, built to read in silhouette.
Shared hull, shutter and roof joinery. Dimensions in centimetres.
"""
from props import *

ROOFS=['ad301b','b24817','d14b22','834040','205c61','80341d','c15e2b','923218']
PLASTER=['ffe4a7','e8b065','e4dbbf','d78b56','fae0c5','edbf81','a5c2ad','d1d4be','e59976']
GREENS=['21592f','37602a','205238','255139','617a2b']
TILES=['bc8759','ce9160','866045','71534a','947056','b7906b']
class Harbour:
    def __init__(self,name,lite,trees,clump):
        self.o=Object(name+('Mini' if lite else ''))
        self.lite=lite
        self.trees=trees
        self.clump=clump
        self.m=self.o.Far
        self.m.flag=.467
        self.r=random.Random({'Pigeon':65989,'Lido':71123,'Dockyard':56242}[name])
    def board(self,x,y,z,w,h,col,angle=0.):
        corners=[(x+u,y+v*sin(angle),z+v*cos(angle)) for u,v in
            [(-w*.5,-h*.5),(w*.5,-h*.5),(w*.5,h*.5),(-w*.5,h*.5)]]
        self.m.close([self.m.pt(p,col) for p in corners])
    def wall(self,x,y,z,w,l,h,col,top=None):
        # Quay boxes with hand-laid shade under the coping.
        m=self.m
        s,t=w*.5,l*.5
        base=z-h
        m.box((x,y,z-h*.5),(w,l,h),col,
            paint=lambda p,n:shade(col,(.61 if abs(n.x)>.5 else .96)*(.61+.42*clamp((p.z-base)/h))))
        if top:
            m.box((x,y,z+1),(w+6,l+4,12),top)
            if not self.lite and l>128 and h>72:
                self.board(x,y-t-3,z-12,w+1,19,shade(col,.591))
                for k in range(ceil(w/91.)):
                    a=x+self.r.uniform(-.426,.426)*w
                    self.board(a,y-t-1.2,z-self.r.uniform(29.,min(h,97)),min(67,w*.081),16,shade(col,.786))
    def cottage(self,x,y,z,w,d,h,a=0.,wall=None,roof=None,eves=False,stall=False,fish=False):
        # The broadside, gable and projecting eaves are separate cuts;
        # the lower storey stays cooler than the sunlit upper plaster.
        r=self.r
        m=self.m
        roof=roof or r.choice(ROOFS)
        wall=wall or r.choice(PLASTER)
        glass=r.choice([pine,'203744','155353','5c3430','29364a',pine])
        hood=r.choice([coral,jade,straw,'386a90','7b2a26'])
        chimney=r.random()<.447
        balcony=r.random()<.48
        pitch=r.uniform(.381,.623) if not fish else .296
        if eves:pitch*=.813
        with self.o.at((x,y,z),a):
            self.wall(0,0,h,w,d,h+47,wall)
            front=-d*.5
            ledge=h+1
            span=(d if eves else w)*.5
            cap=h+span*pitch
            length=w if eves else d
            with self.o.at((0,0,0),pi*.5 if eves else 0.):
                for sign in [-1,1]:
                    edge=sign*length*.5
                    ridge=[(-span,edge,ledge),(span,edge,ledge),(0,edge,cap)]
                    m.close([m.pt(p,shade(wall,.86 if eves else .901)) for p in ridge],sign==1)
                    m.box((sign*(span+17)*.5,0,cap-pitch*(span+17)*.5),(sqrt(1+pitch*pitch)*(span+18)+2,length+42,17),
                          shade(roof,1.08 if sign==-1 else .84),(0,sign*atan2(pitch,1.),0))
                if not self.lite:
                    m.box((0,0,cap+9),(18,length+57,15),pigment(roof,'ffdd84',.22))
                    m.box((0,0,h-12),(2*span+4,length+9,19),shade(roof,.479))
                    if chimney:
                        m.box((span*.48,length*.32,cap+5),(46,43,138),shade(wall,.796))
                        m.box((span*.48,length*.32,cap+71),(53,51,16),chestnut)
            if not eves and not self.lite and span>92:
                self.board(0,front-4,h+.196*span,27,31,glass)
            rows=max(1,int((h-86)/123.))
            windows=3 if w>322 else 2
            for row in range(rows):
                zz=h-74-126*row
                for k in range(windows):
                    xx=(k+.5-windows*.5)*w*.961/windows
                    self.board(xx,front-5,zz,42,61,glass)
                    if not self.lite:
                        self.board(xx,front-8,zz-34,64,10,cream)
                        self.board(xx+29,front-7,zz,12,62,shade(hood,.604))
                        if (row+k)%2==1:self.board(xx,front-11,zz-19,72,16,r.choice(['7e382a','4a6a2e','eda04b']))
            if not self.lite:
                if balcony and h>270:
                    m.box((0,front-16,h-112),(w*.813,59,11),chestnut)
                    self.board(0,front-43,h-91,w*.79,16,'79422d')
                self.board(-w*.2,front-7,64,61 if not fish else 110,127,shade(glass,.776))
                self.board(w*.209,front-7,66,w*.286,87,pine)
                if fish:
                    self.board(0,front-8,84,w*.732,167,'283540')
                if stall:
                    n=7
                    for j in range(n):
                        bw=w*.867/n
                        tint=hood if j%2==0 else milk
                        self.board((j-3)*bw,front-53,151,bw+1,101,tint,1.117)
                        self.board((j-3)*bw,front-99,121,bw+1,21,shade(tint,.846))
                elif h>251:self.board(0,front-9,137,w+5,11,shade(roof,.691))
    def conifers(self,x,y,z,n=3):
        r=self.r
        for k in range(n):
            xx=x+(k-n*.5+.5)*r.uniform(61,99)
            yy=y+r.uniform(-48,48)
            self.clump(self.m,(xx,yy,z),r.uniform(32.,61.),r.uniform(211.,528.),GREENS)
    def crown(self,x,y,z,t=0,s=1.):
        self.trees(self.o,(x,y,z),s*211.,s*329.,t)
    def stairs(self,x,y,z,w,h,steps=6):
        for j in range(steps):
            self.m.box((x,y+j*27,z+j*h/steps),(w,31.,36.),'c9956c' if j%3==0 else 'dbb786')
    def flag(self,x,y,z,h,wind,col):
        m=self.m
        m.line((x,y,z),(x,y,z+h),6,umber,4)
        m.cloth([[(x,y,z+h-41),(x+wind*.63,y-13,z+h-53),(x+wind,y+17,z+h-37)],
                 [(x,y,z+h),(x+wind*.63,y-13,z+h-13),(x+wind,y+17,z+h+5)]],col,reverse=True)
    def span(self,x1,y1,z1,x2,y2,z2):
        m=self.m
        count=12
        last=V((x1,y1,z1))
        for j in range(count):
            t=(j+1)/count
            pt=V((mix(x1,x2,t),mix(y1,y2,t),mix(z1,z2,t)-54*sin(t*pi)))
            if not self.lite:
                m.line(last,pt,2,umber,3)
                tri=[last.lerp(pt,.17),last.lerp(pt,.5)-Z*42,last.lerp(pt,.82)]
                c=[coral,straw,milk,jade][j%4]
                m.close([m.pt(p,c) for p in tri])
                m.close([m.pt(p,c) for p in reversed(tri)])
            last=pt
    def tower(self,x,y,z,clock=False):
        m=self.m
        with self.o.at((x,y,z),-.081):
            w=247 if clock else 205
            h=877 if clock else 963
            self.wall(0,0,h,w,w,h+110,'ddad6d' if clock else 'ffe1a7',cream)
            front=-w*.5
            m.box((0,0,h-211),(w+28,w+21,26),'713827')
            m.box((0,0,h-186),(w+17,w+16,23),'fff0cb')
            m.box((0,0,h-14),(w+46,w+46,25),'643325')
            for j in [0,1,3]:
                with self.o.at((0,0,0),j*pi*.5):
                    for i in (-1,1):
                        self.board(i*.138*w,front-6,h-101,w*.177,115,'153643')
                        if not self.lite:
                            self.board(i*.406*w,front-4,h*.5,w*.09,h-39,'ad6646')
                    self.board(0,front-3,h-621,31,71,pine)
            if clock:
                m.line((0,front,h-344),(0,front-11,h-344),86,umber,12)
                m.line((0,front-12,h-344),(0,front-18,h-344),66,'ffeda2',12)
                if not self.lite:
                    for dst in [(36,24),(-11,55)]:m.line((0,front-23,h-344),(dst[0],front-23,h-344+dst[1]),8,'322c37',4)
            if clock:
                m.rings([(h+4,w*.86,w*.86),(h+102,w*.32,w*.32),(h+176,46,46),(h+259,6,6)],'a13726',8)
                m.orb((0,0,h+263),19,'ffc333',7,4)
            else:
                with self.o.at((0,0,0),pi*.25):
                    m.rings([(h,196,196),(h+139,96,96),(h+471,8,8)],'135659',4,
                            paint=lambda p,t,k:pigment('143e4c','478d77',k*.62+.24*sin(t*TAU)))
                for sign in (-1,1):
                    m.rings([(h-10,41,41,sign*97,-119),(h+124,3,3,sign*97,-119)],'183e45',4)
                self.flag(0,0,h+431,131,127,coral)
    def hoist(self,x,y,z):
        m=self.m
        with self.o.at((x,y,z),-.209):
            m.rings([(0,103,103),(155,84,84),(226,74,74)],'875346',7)
            m.line((0,0,208),(0,0,588),24,umber,5)
            m.line((32,0,283),(448,16,714),19,cedar,5)
            m.line((53,0,218),(447,16,667),14,umber,5)
            for xx,zz in [(0,398),(310,532),(447,693)]:
                m.line((xx,0,zz),(-117,0,596),5,'393c37',4)
            m.line((-138,0,628),(77,0,553),26,chestnut,5)
            m.line((433,11,691),(431,11,231),5,dark,4)
            if not self.lite:
                m.box((430,11,165),(126,110,121),honey)
                m.box((430,11,161),(129,113,19),umber)
            self.flag(0,0,578,117,91,lemon)
    def pier(self,x,y,d,a=0.,flag=False):
        m=self.m
        with self.o.at((x,y,0),a):
            m.box((0,-d*.5,51),(139,d+64,31),'7c4933')
            m.box((0,-d*.5,65),(148,d+67,19),'c68852')
            for j in range(ceil(d/174.)):
                for sign in [-1,1]:
                    m.box((sign*69,-d+164*j,39),(24,23,144 if j==0 else 114),umber)
            if flag:self.flag(63,-d,76,308,97,coral)
    def sloop(self,x,y,a,s,cloth=None,paint=jade):
        m=self.m
        with self.o.at((x,y,-7),a,s):
            m.rings([(-14,29,107),(39,61,163),(58,59,162),(68,44,146)],milk,8,
                paint=lambda p,t,k:paint if k<.64 else milk)
            if cloth:
                m.line((0,-14,52),(0,-14,417),5,wood,4)
                m.cloth([[(0,0,124),(24,69,127),(0,161,138)],
                         [(0,0,406),(1,1,408),(0,6,408)]],cloth,reverse=True)
                if not self.lite:
                    m.cloth([[(0,-24,117),(17,-65,117),(0,-156,104)],
                             [(0,-24,316),(3,-26,313),(0,-28,310)]],milk,reverse=True)
    def shoal(self,x,y,n):
        r=self.r
        m=self.m
        for i in range(n):
            xx=x+r.uniform(-134.,134.)
            yy=y+r.uniform(-117.,117.)
            rad=r.uniform(51,133)
            m.orb((xx,yy,-38),(rad,rad*.814,rad*1.3),r.choice(TILES),5,3,grad=lambda p,t,k:pigment('764c3c','ebce9e',k))
    def lanes(self,seed):
        # Three heights of houses separated by narrow stairs and a stand
        # of cypress. The feet of the side streets turn towards the harbour.
        for i in range(10):
            r=random.Random(seed+i*591)
            xx=i*332-1420+r.uniform(-44,36)
            yy=-188+146*sin(i*.85+seed)
            high=255+154*(1.+cos(i*.83+seed))+.09*abs(xx)
            if seed==37 and i==2 or seed==19 and i==7:
                self.tower(xx,yy+267,high,seed==19)
                continue
            self.wall(xx,yy+134,high,383,636,high+51,r.choice(TILES),'edcb8a')
            self.cottage(xx,yy,high,r.randrange(208,324),r.randrange(171,289),r.randrange(213,472),r.uniform(-.327,.314),eves=i%3==1)
            if i%3!=1:
                self.cottage(xx+142,yy+323,high+88,r.randrange(213,347),284,r.randrange(334,531),
                             r.uniform(-.352,.401),eves=i%4==0)
            if i%2==1:self.conifers(xx-147,yy-218,high-64,1+i%3)
            else:self.crown(xx+142,yy-242,high-39,i%4,.693)
        for xx in [-1721,1794]:
            self.crown(xx,-521,289,1,1.38)
            self.crown(xx,-789,126,2,1.117)
            self.crown(xx+111,-717,112,0,1.04)
    def deck(self,x,y,w,z,steps=False):
        self.wall(x,y+297,z,w+5,598,z+143,'885c43','d5b779')
        if not self.lite:
            for i in range(int(w/153)):
                self.m.box((x-w*.5+i*153+47,y+5,z),(28,31,101),chestnut)
        if steps:self.stairs(x-w*.169,y-146,7,166,z-2)
    def pigeon(self):
        self.lanes(37)
        for x,y,w,z in [(-1344,-1211,713,87),(-666,-1019,650,116),(57,-921,814,86),(676,-986,431,116),(1294,-1337,811,173)]:
            self.deck(x,y,w,z,x in (-1344,57))
        self.cottage(-1444,-836,104,436,313,291,.206,wall='cc8d53',eves=True,stall=True)
        self.cottage(-1051,-641,179,287,311,431,.126)
        self.cottage(-711,-704,177,289,286,314,-.11,eves=True)
        self.cottage(-316,-531,138,308,316,394,.221,stall=True)
        self.cottage(54,-643,91,304,265,245,-.037,eves=True,stall=True)
        self.cottage(393,-517,103,277,398,489,-.267,roof='1e4e5b')
        self.cottage(865,-727,139,306,343,388,.055,stall=True)
        self.cottage(1154,-893,185,227,285,514,-.225)
        self.cottage(1476,-984,192,383,311,298,-.224,wall='e4a351',eves=True,fish=True)
        self.crown(619,-821,136,2,.792)
        self.conifers(-946,-889,100,2)
        self.conifers(1243,-1137,137,2)
        self.pier(-1290,-1188,428,-.07,True)
        self.pier(-663,-981,337,.317)
        self.pier(1182,-1319,686,.151)
        self.sloop(-1508,-1456,-.19,.86,milk)
        self.sloop(-463,-1282,.146,.61,None,'943317')
        self.sloop(1085,-1709,.144,.89,milk,'7e4539')
        self.sloop(1499,-1603,-.337,.806,'dd723b')
        self.shoal(1686,-1318,5)
        self.span(-1341,-1017,436,-319,-721,448)
    def lido(self):
        self.lanes(19)
        self.deck(-1335,-1328,721,214,True)
        self.deck(-786,-1194,382,162)
        self.deck(54,-968,1321,94,True)
        self.deck(1213,-994,1049,116)
        self.conifers(-1361,-1116,189,6)
        self.cottage(-1397,-711,251,454,456,363,.244,wall='db9b65',eves=True)
        self.cottage(-927,-769,222,299,391,463,-.085)
        self.cottage(-646,-592,161,216,327,388,.331,wall='ab6451')
        self.cottage(-231,-592,153,511,302,207,.068,wall='ffdfa7',eves=True,stall=True)
        self.cottage(274,-464,212,397,375,454,-.173,stall=True)
        self.cottage(669,-501,126,308,362,416,.139,eves=True)
        self.cottage(991,-431,111,264,481,288,-.113)
        self.cottage(1359,-548,156,408,398,319,-.22,eves=True,stall=True)
        self.conifers(145,-706,123,2)
        self.crown(667,-714,83,0,.716)
        self.crown(-797,-1023,197,3,.777)
        self.pier(-887,-1166,474,.239)
        self.pier(404,-951,503,.24,True)
        self.pier(1321,-914,267,-.19)
        self.sloop(-1081,-1453,-.345,.91,None,'883b29')
        self.sloop(271,-1302,.263,.724,milk)
        self.sloop(724,-1434,.189,.91,None)
        self.shoal(-1498,-1374,7)
        for j,x in enumerate([-437,16,824,1091,1361]):
            h=249+(j%3)*24
            y=-897+54*cos(j)
            self.m.line((x,y,101),(x,y,h+51),6,chestnut,4)
            self.m.rings([(h,122,122,x,y),(h+49,26,26,x,y)],coral,10,
                paint=lambda p,t,k:milk if round(t*10)%2==1 else (jade if j<2 else coral))
        self.span(312,-744,371,1369,-826,398)
    def dockyard(self):
        self.lanes(13)
        self.deck(-1341,-964,842,94,True)
        self.deck(-411,-1111,1023,131)
        self.deck(578,-1313,969,84)
        self.deck(1423,-1542,737,93)
        self.cottage(-1317,-455,138,459,381,448,.104,wall='ffc06b',eves=True)
        self.cottage(-807,-649,145,452,372,287,.187,stall=True)
        self.cottage(-406,-791,151,275,317,409,.214,wall='f0e4cf')
        self.cottage(-86,-682,176,315,399,533,-.111,roof='9d3417')
        self.cottage(511,-756,129,598,587,349,-.124,wall='c58949',roof='1f545b',fish=True)
        self.cottage(1073,-741,144,501,499,314,.024,wall='b35e31',fish=True)
        self.cottage(1486,-975,98,341,447,241,-.191,roof='215763',fish=True)
        self.hoist(794,-1151,107)
        self.crown(-950,-891,101,3,.673)
        self.conifers(113,-985,135,3)
        self.pier(-1238,-913,411,-.443)
        self.pier(-409,-1084,646,.161,True)
        self.pier(1488,-1491,441,-.247)
        self.sloop(-504,-1537,.188,.772,cream)
        self.sloop(-109,-1561,-.616,.954)
        self.sloop(729,-1557,1.447,1.141,None,'9e3424')
        self.sloop(1603,-1775,-.222,.861,milk)
        self.shoal(1773,-1549,7)
        self.span(-867,-909,396,-77,-1011,428)
def coves(lite,trees,clump):
    for key in ['Pigeon','Lido','Dockyard']:
        random.seed(19191+len(key))
        land=Harbour(key,lite,trees,clump)
        getattr(land,key.lower())()
        land.o.done()
