"""Three shelves behind the bakehouse window. Here Grandma keeps her tools,
preserves, china and keepsakes. The clock hands move with the story.
All measurements in centimetres.
"""
from props import *

iron='385159'
porcelain='ffe8b3'
enamel='87cdc2'
chalk='fbe6b4'
indigo='28596b'
gilt='f5b852'
fruit='f55b25'
paper='ffe8b2'
liquor='aa321e'
fig='5b2730'
tyre='482e28'

def trim(m,p,r,c):
    m.hoop(p,r,.62,c,n=17,m=4)

def embossed(m,x,y,z,r,c):
    for j in range(5):
        t=j*TAU/5.
        m.orb((x+cos(t)*r*.555,y,z+sin(t)*r*.555),
              (.544*r,.159*r,.324*r),c,7,4,(0,-t,0))
    m.orb((x,y-.19*r,z),(.37*r,.14*r,.37*r),gilt,8,4)

def jam(o,x,y,z,kind=0,size=1.,tilt=.0):
    color,shade1,cap=[('f66823','912b14','d13c27'),('b21e3c','501731','396f83'),
                     ('ffc338','b94710','ce6525'),('8ba432','455b2b','398276')][kind]
    with o.at((x,y,z),tilt,size):
        m=o.Pantry
        rows=[(0.,7.996,7.996),(.73,8.72,8.72),(1.89,9.07,9.07),
              (16.28,9.07,9.07),(18.87,8.14,8.14),(19.14,7.01,7.01),(21.1,7.01,7.01)]
        m.rings(rows,color,15,paint=lambda p,t,k:pigment(shade1,color,.28+.51*k+.15*cos(t)))
        trim(m,(0,0,1.24),8.744,shade1)
        # Painted glass and a broad old paper label
        m.tube([(-5.01,-7.556,4.22),(-5.14,-7.653,9.15),(-4.83,-7.774,15.41),
                (-4.14,-7.53,17.721)],[.31,.49,.67,.063],pigment(color,'ffecba',.617),6)
        m.orb((4.557,-7.963,16.43),(.46,.329,1.055),cream,7,4)
        m.box((.0,-9.198,10.21),(9.88,.88,7.77),milk,edge=.39)
        m.orb((-.55,-9.673,9.99),(2.073,.44,2.097),fruit if kind!=1 else 'a31e30',8,5)
        m.orb((.946,-9.745,12.248),(1.163,.415,.568),moss,7,4,(.0,-.571,.0))
        # Rippled fabric lids with alternating light checks and a cinch.
        for j in range(18):
            col=cap if j%2 else pigment(milk,cap,.198)
            t=j*TAU/18.
            rows=[]
            r=9.47+(1. if j%2 else -.86)
            for h,diam in [(17.62+.848*cos(t*4),r),(20.23,7.47),(22.77,7.89)]:
                rows.append([(diam*sin(a),-diam*cos(a),h) for a in [t,t+TAU/18+.003]])
            m.cloth(rows,col)
        m.orb((0,0,22.5),(7.95,7.951,1.49),cap,14,4)
        trim(m,(0,0,20.37),7.79,'ffd797')

def pot(o,x,y,z,k,scale,tilt=0.):
    body,rim=[('61b5ac','176379'),('f69a42','823721'),('edebc6','2a6880'),
              ('f4412c','ffe3ac')][k]
    with o.at((x,y,z),tilt,scale):
        m=o.Pantry
        m.rings([(0,7.6,7.6),(1.92,10.,10.),(5.74,12.7,12.7),(13.62,13.8,13.8),
             (18.74,12.46,12.46),(21.33,8.14,8.14),(22.64,7.46,7.46),
             (24.01,8.137,8.137),(24.61,7.96,7.96),(24.13,7.,7.),(22.74,6.76,6.76)],
             body,18,paint=lambda p,t,u:pigment('6e412d',body,.63+.41*step(.0,.42,u)+.051*cos(6*t)))
        trim(m,(0,0,23.67),8.05,rim)
        trim(m,(0,0,20.41),9.741,rim)
        trim(m,(0,0,4.88),12.43,rim)
        embossed(m,.0,-13.72,12.86,5.32,porcelain if k!=2 else indigo)
        m.tube([(11.74,0,18.76),(18.99,0,18.16),(20.34,0,14.24),(16.93,0,9.35),(12.76,0,7.77)],
            [2.23,1.93,1.688,1.667,2.45],rim,8,2)
        m.tube([(-11.82,0,8.312),(-16.172,0,11.19),(-18.31,0,16.29),
                (-20.24,0,20.94),(-24.029,0,23.53)],
               [4.836,4.963,3.76,2.736,2.316],body,8,2)
        m.orb((.0,.0,24.69),(8.613,8.613,1.91),body,14,6)
        m.orb((.0,.0,27.01),(2.579,2.579,2.13),gilt,10,6)
        m.orb((-6.9,-11.887,15.2),(.937,.347,2.127),'fff8d7',7,4,(.24,.22,-.46))

def cups(o,x,y,z,count,size,c):
    with o.at((x,y,z),.0,size):
        m=o.Pantry
        for j in range(count):
            color=[enamel,milk,'f48c73',cream][(c+j)%4]
            h=j*6.239
            m.rings([(h,6.319,6.319),(h+3.,8.579,8.579),(h+7.173,9.368,9.368),
                     (h+13.71,9.993,9.993),(h+13.92,9.018,9.018),(h+9.691,8.34,8.34)],
                     color,12,paint=lambda p,t,k:pigment('6e482e',color,.58+.44*step(.0,.53,k)))
            trim(m,(0,0,h+13.27),10.117,indigo if j%2 else gilt)
            s=1 if (c+j)%2 else -1
            m.tube([(s*9.,0,h+11.32),(s*14.28,0,h+11.721),(s*15.407,0,h+7.977),(s*8.45,0,h+4.23)],
                [1.61,1.24,1.196,1.49],color,6,2)
            for i in [-1,0,1]:
                m.orb((i*4.19,-9.41+i*i*1.036,h+9.413),(.863,.681,1.01),
                      fruit if color==milk else porcelain,6,3)

def tins(o,x,y,z):
    m=o.Pantry
    for j in range(4):
        with o.at((x+6.85*j,y,z),.04+.013*j):
            color=['c63a29','598178','a95533','e4ad44'][j]
            h=[32.51,36.412,29.31,33.871][j]
            m.box((0,0,h*.5),(6.11,21.,h),color,edge=.62)
            m.box((0,-10.6,h*.69),(4.11,.844,7.16),milk)
            for v in [.127,.217,.88]:
                m.box((0,-10.681,h*v),(5.17,.78,1.019),gilt)

def tools(o,x,y,z):
    with o.at((x,y,z),-.21):
        m=o.Pantry
        m.rings([(.0,6.792,6.792),(1.013,8.412,8.412),(16.783,9.865,9.865),
               (17.69,10.188,10.188),(17.917,9.257,9.257),(16.,9.148,9.148)],jade,14)
        for hh in [4.,12.7,16.97]:
            trim(m,(0,0,hh),8.299+hh*.1,cream)
        for j,q in enumerate([(-9.21,.655,32.13),(-4.19,-3.,38.19),(4.,1.417,36.63),(9.87,-2.,31.73)]):
            end=V(q)
            m.line(end*.386,end,1.26,soft,7)
            if j==2:
                for s in [-1,1]:
                    pts=[end+V((s*cos(t)*3.149,0,sin(t)*4.777)) for t in [-1.57,-.72,.0,.77,1.57]]
                    m.tube(pts,.599,milk,6)
            else: m.orb(end,(2.81,.87,4.865),cream if j!=1 else honey,8,6,(.0,q[0]*.028,.4*j))

def scale(o,x,y,z):
    m=o.Pantry
    with o.at((x,y,z),-.174,.925):
        m.rings([(0,14.78,10.133),(4.18,14.78,10.133),(6.87,10.09,8.773)],'b23327',13,power=.46)
        m.orb((0,0,14.279),(11.671,8.542,11.471),'d54229',14,8)
        m.orb((0,-7.713,14.279),(9.413,1.777,9.312),cream,16,8)
        m.hoop((0,-9.,14.31),8.916,.846,gilt,n=17,m=5,u=X,v=Z)
        for i in range(13):
            t=(i-6)*.319
            m.orb((sin(t)*7.149,-8.993,14.32+cos(t)*7.319),(.37,.637,1.199),iron,6,3,(.0,t,.0))
        m.line((0,-9.689,14.47),(-4.411,-9.544,18.74),.56,fruit,5)
        m.orb((0,-9.813,14.67),1.155,iron,8,4)
        m.line((0,0,23.323),(0,0,28.266),3.13,iron,8)
        m.rings([(27.23,8.735,7.72),(29.999,13.39,11.21),(33.32,17.416,14.41),
                 (33.844,16.291,13.16),(32.021,12.417,11.323)],iron,15)
        m.hoop((0,0,33.231),(17.921,14.41),.74,gilt,n=19,m=5)
        for j in range(3):
            m.orb((-4.232+j*4.95,1.82*cos(j*3.13),34.863+1.25*(j%2)),(3.86,3.74,3.9),
                  'ff871b' if j!=1 else 'ffa72e',8,5)
        m.orb((5.02,-1.47,39.266),(4.21,2.144,.878),moss,7,4,(0,-.31,0))

def mantle(o,x,y,z):
    m=o.Pantry
    # The little blue clock carries a swinging brass bell in its arch.
    with o.at((x,y,z)):
        m.box((0,0,3.841),(52.843,24.98,7.41),pine,edge=1.54)
        m.box((0,0,14.668),(40.719,19.2,22.37),jade,edge=1.82)
        m.orb((0,.0,23.981),(20.634,9.628,17.778),jade,20,8)
        m.hoop((.0,-9.63,22.371),15.54,1.373,gilt,n=26,m=5,u=X,v=Z)
        m.orb((0,-9.442,22.371),(15.22,1.769,15.183),milk,22,6)
        for i in range(12):
            a=i*pi/6
            m.orb((12.341*sin(a),-10.794,22.371+12.341*cos(a)),(.644,.66,1.581 if i%3==0 else 1.),
                  cherry if i%3==0 else iron,6,3,(.0,a,.0))
        m.orb((0,-12.826,22.371),1.161,gilt,8,4)
        for side in [-1,1]:
            for j in [-1,0,1]:
                m.orb((side*(17.578+j*2.37),-10.211,7.443+j*j*1.422),(1.247,.762,1.595),gilt,7,3)
        m.hoop((0,0,39.277),2.57,.71,gilt,n=9,m=4,u=X,v=Z)
def picture(o,x,y,z):
    with o.at((x,y,z),(.088,.0,.081)):
        m=o.Pantry
        m.box((0,0,15.57),(40.912,3.871,30.278),wood,edge=1.21)
        m.box((0,-2.313,15.57),(37.95,1.12,27.329),gilt)
        m.box((0,-3.13,15.57),(35.11,1.,24.17),milk)
        m.box((0,-3.77,15.57),(32.,.68,21.21),'86cae4')
        m.box((0,-4.13,9.614),(32.,.48,9.2),'247c88')
        m.orb((-8.73,-4.313,20.79),(3.779,.13,3.648),'fff295',11,5)
        m.cloth([[(.0,-4.911,23.91),(.299,-4.91,24.43)],[(-6.76,-4.99,13.998),(8.846,-4.99,14.31)]],milk,reverse=True)
        m.box((.0,-5.,13.),(17.413,.734,2.47),coral)
        m.line((0,-5.,10.),(0,-5.,24.6),.393,umber,6)
        for i in range(5):
            m.line((-13+i*5,-4.779,7.8+(i%2)*2.37),(-9+i*5,-4.779,7.8+(i%2)*2.37),.431,milk,5)

def crockery():
    o=Object("Cupboard")
    m=o.Pantry
    # Outside the working area. The underside of every shelf carries a
    # light strip, the front edge carries a scalloped crochet trim.
    for k,z in enumerate((110.,159.,208.)):
        m.box((.0,-252.66,z+20.),(278.,3.59,46.11),['8f5537','975b44','844f37'][k])
        m.box((.0,-303.19,z-1.417),(279.,6.11,4.27),honey,edge=.697)
        m.box((.0,-306.73,z-.21),(277.,.896,1.171),gilt)
        m.box((.0,-306.466,z-4.237),(277.,1.32,1.172),cream)
        for j in range(25):
            x=(j-12)*10.978
            m.orb((x,-306.856,z-4.917),(5.717,.852,2.846),porcelain,8,4)
            m.orb((x,-307.55,z-5.482),(1.33,.54,.921),'b75532',6,3)
    for j in range(2):
        s=-1 if j else 1
        m.box((s*135.966,-293.578,174.),(4.317,21.036,135.52),jade)
        m.line((s*134.376,-304.761,106.),(s*134.376,-304.761,243.),1.722,soft,7)
    for x,y,z,w in [(-72.02,-288.,110.,.721),(55.11,-282.,159.,1.063),(-66.,-291.,208.,.753)]:
        with o.at((x,y,z),.0,w):
            m.box((0.,13.,2.31),(79.19,35.,4.96),oak,edge=1.55)
            m.box((.0,-6.18,2.796),(80.267,3.17,4.964),soft,edge=1.12)
    # An old kitchen scale, the mismatched china and a rack of tools.
    scale(o,-111.6,-277.9,110.)
    for i in range(3):
        jam(o,-85.6+i*18.,-289.+2.*sin(i*2.),114.01,i,.862+i*.061,(1-i)*.14)
    pot(o,-18.34,-273.463,110.,0,1.079,.034)
    cups(o,33.431,-281.28,110.,3,1.19,1)
    cups(o,69.747,-273.698,110.,2,1.06,2)
    tools(o,109.27,-278.51,110.)
    # The family picture and the clock share a shelf.
    for j in range(3):
        jam(o,-119.38+j*24.,-282.37-3.*cos(j*4),159.,[1,2,0][j],1.233 if j!=1 else 1.13)
    mantle(o,-24.71,-285.32,159.01)
    for j in range(3):
        jam(o,25.21+26.25*j,-281.-3.*cos(j*3.71),164.21,[3,0,1][j],1.18+.137*(j%2))
    picture(o,111.,-278.,159.1)
    # Recipe books, pans and cups the little one can't reach.
    tins(o,-122.,-281.,208.01)
    for i in range(2):
        cups(o,-77.19+28.681*i,-284.,211.87,3-i,1.011,i)
    tools(o,-19.183,-275.,208.)
    pot(o,28.83,-277.,208.,1,1.139)
    for i in range(3):
        jam(o,66.771+23.442*i,-279.-i*3.41,208.,[3,1,2][i],1.121+.057*i)
    o.done()
    for label,length,width,col in [('Longneedle',11.832,.682,iron),('Shortneedle',8.16,1.067,cherry)]:
        o=Object(label)
        o.Pantry.tube([(.0,.0,-2.856),(.0,.0,2.624),(.0,.0,length)],
                      [.42*width,width,.34*width],col,n=6,axis=X)
        o.done()
