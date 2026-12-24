"""The abandoned post tram and its three little platforms on the cliffs."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from village import *
import struct
import track

bronze='956939'
graphite='2c3e47'
indigo='354861'
ink='323545'
stove='326161'
garnet='8f2f27'
scarlet='d54829'
gold='ffb64e'
white='fff6dc'
linen='fff2bf'
forest='276457'
patina='387771'
bands='75baa8'
tin='a6c3bf'
terra='ce6d3a'
wooden=['b97643','d8904f','c6804b','be7a44','cd8950','bd6a37']
slate=['92634a','ad7b5b','a97751','895e47','906050','b2765c']
copper=['44746b','36716a','3b726d','3c7e79','5d9180','44766b']
heights=struct.unpack('<58081f',(ASSETS/'nature/hills.field').read_bytes()[:4*58081])

def level(x,z):
    return heights[round(120+x*2.5)+241*round(120+z*2.5)]

def here(s,offset=0.,dy=.0):
    x,y,z,a=track.pose(s)
    return V((x*100.+sin(a)*offset,-z*100.-cos(a)*offset,y*100.+dy))

def on(o,s,z=.0):
    return o.at(here(s,.0,z),track.pose(s)[3])

def spans():
    # Distances along the actual spline. No car or sleeper cuts a corner.
    total=track.total
    n=round(total/.57)
    step=total/n
    chunk=23
    for section,i in enumerate(range(0,n,chunk)):
        o=Object("Coast"+str(section))
        m=o.Frame
        for j in range(i,min(i+chunk,n)):
            d=(j+.5)*step
            x,y,z,a=track.pose(d)
            t=(here(d+.11)-here(d-.11)).normalized()
            alpha=atan2(t.z,sqrt(t.x*t.x+t.y*t.y))
            with o.at(here(d),(0.,-alpha,a)):
                # Worn deck, with a continuous walkway next to the gauge.
                m.box((.0,.0,-19.7),(step*112,214.,19.),wood)
                m.box((.0,.0,-11.42),(step*77,199.,10.21),choice(slate))
                for side in [-1.,1.]:
                    m.box((.0,88.*side,-10.),(step*98.,34.,11.6),choice(wooden))
                    if j%2==1:
                        for k in [-1.,1.]:
                            o.Detail.box((.0,side*(57.+k*8.76),-5.41),(6.,5.41,4.63),graphite)
            for side in [-1.,1.]:
                for r,h,w,l,c in [(56.,-3.61,7.4,8.74,graphite),(56.,-.77,2.11,7.13,tin),
                        (103.,-19.3,21.,9.,stove),(74.,-46.7,36.,15.,patina),(76.,-63.81,6.8,21.73,stove)]:
                    start=here(j*step-.022,r*side,h)
                    end=here((j+1)*step+.022,r*side,h)
                    timber(m,start,end,w,l,c)
            if j%3!=0: continue
            margin=min(abs(d-k) for k in track.markers)
            for side in [-1.,1.]:
                if side>0. and margin<5.98: continue
                with on(o,d):
                    m.box((.0,-101.*side,13.32),(8.6,8.61,92.),patina)
                    m.box((.0,-101.*side,57.61),(10.91,10.9,6.),stove)
                    o.Furnish.orb((.0,-101.*side,62.),6.,soft,7,4)
                endd=min(d+step*3,total)
                if side>0. and min(abs((d+endd)*.5-k) for k in track.markers)<5.2: continue
                if min(level(x,z),level(*track.at(endd)[::2]))<y-.54 or side<.0:
                    timber(m,here(d,side*101.,54.7),here(endd,side*101.,54.7),6.7,7.6,honey)
                    o.Furnish.line(here(d,side*101.,27.6),here(endd,side*101.,27.6),1.42,steel,5)
            if j%9!=0: continue
            low=min(level(x+dx*cos(a)+dz*sin(a),z-dx*sin(a)+dz*cos(a))
                    for dx in [-.56,.0,.56] for dz in [-1.14,.0,1.14])
            if y-low<.39: continue
            with on(o,d):
                base=-max(126.,100*(y+1.34 if low<.28 else y-low+1.13))
                m.box((0.,.0,base*.5-32),(69.,159.,-base-49),mortar)
                m.box((0.,.0,-66),(97.,204.,29),umber)
                m.box((0.,.0,-86),(89.,182.,18),straw)
                if base< -311.:
                    m.box((0.,.0,base+87),(96.,180.,162.),slate[0])
                    m.box((0.,.0,base+162.),(102.,184.,11.),wood)
                for k in [-1.,1.]:
                    for h in range(7):
                        ztop=-98.-h*44.
                        if ztop<base+57.: break
                        o.Furnish.box((0.,k*79.,ztop),(67.,5.,4.),rock[4])
                        for dx in [-1,1]:
                            o.Furnish.box((dx*25.,k*79.9,ztop-15.),(15.,6.3,22),choice(rock))
                    for dx in [-1,1]:
                        timber(m,(0.,k*72,-172),(dx*153.,k*72,-43),13,13,stove)
        o.done()
    o=Object("Buffer")
    for i in [-1,1]:
        timber(o.Frame,(-47,57*i,-.91),(-8.,57*i,71.),16.,15.,stove)
        o.Frame.box((-37.,57*i,8.),(134.,11.,17.),graphite)
        o.Frame.box((.0,57*i,68.91),(32.,29.,28.),umber)
    o.Frame.box((.0,.0,71.),(21.,167.,23.),scarlet)
    for i in [-2,-1,0,1,2]:
        o.Frame.box((11.,34.*i,71.),(2.,17.,22.),white)
    o.done()

def luggage(o,p,size=1.,tint='9d512b',turn=.0):
    with o.at(p,turn,size):
        o.Furnish.box((0,0,17.3),(56.,21.,37.),tint,edge=4.1)
        for side in [-1.,1.]:
            o.Furnish.box((17.*side,0.,17.31),(3.8,22.66,38.77),umber,edge=.72)
            for v in [3.,31.4]:
                o.Furnish.box((side*24.5,.0,v),(8.61,22.9,7.97),soft,edge=1.32)
            o.Brass.box((side*17,-11.82,25),(5.,2.61,5.7),gold,edge=.71)
        o.Furnish.tube([(-7.,0,33.),(-6.,.0,41.),(.0,.0,41.93),(6.,.0,41.),(7.,.0,33.)],1.73,umber,7,2)
        o.Furnish.box((3.,-11.42,14.5),(16.7,1.6,11.1),milk,rot=(-.04,.22,.0))
        o.Detail.box((3.,-12.33,14.5),(12.3,.4,3.31),coral,rot=(-.04,.22,.0))

def platform():
    # Origin at rail height, -Y looks inland, toward the town.
    o=Object("Platform")
    m=o.Frame
    m.box((0,-225.,-1.),(837.,223.,90.),mortar)
    for j in range(34):
        x=(j-16.5)*24.49
        m.box((x,-228.,47.47),(24.26,236.,8.44),choice(wooden))
        m.box((x,-133.,52.031),(23.65,11.,1.08),cream)
        if j%2==0:
            for z in [-153.,-317.]:
                o.Detail.box((x+.426,z,52.031),(3.,3.,1.),oak)
    for side in [-1.,1.]:
        m.box((415.*side,-226.,.0),(11.,242.,96.),oak)
        for k in range(3):
            m.box((408.*side,-126.-k*102.,71.),(13.,13.,132.),pine)
            m.box((408.*side,-126.-k*102.,134.),(18.,18.,9.),soft)
        for h in (83.,128.):
            m.box((408.*side,-229.,h),(8.,210.,7.),jade)
    m.box((.0,-114.,33.),(839.,15.,38.),oak)
    for j in range(15):
        m.box(((j-7)*55.,-111.,-36.),(13.,16.,128.),umber)
    o.done()
    # Enamel stop board, ceramic cap and a little book of the next services.
    o=Object("Stop")
    m=o.Frame
    for s in [-1.,1.]:
        x=s*61.33
        m.box((x,.0,127.),(11.,11.,270.),stove,edge=1.26)
        m.box((x,.0,243.),(16.4,16.4,9.91),soft)
        m.orb((x,.0,266.),7.8,straw,9,5)
        m.box((x,.0,19.),(18.,18.,55.),pine,edge=2.27)
    m.box((.0,.0,198.61),(167.,17.,66.),stove,edge=8.3)
    for side in [-1.,1.]:
        m.box((0.,-8.67*side,198.61),(159.,2.71,57.),straw,edge=1.74)
        m.box((0.,-10.27*side,198.61),(154.,1.83,51.),jade,edge=.85)
        for x in [-72.,72.]:
            o.Brass.orb((x,11.62*side,199.),2.26,lemon,7,4)
    m.box((-.7,.0,113.),(71.,12.,78.),oak,edge=2.34)
    m.box((-.7,-7.,113.),(65.,3.7,72.1),milk)
    m.box((-7.,-9.6,142.),(46,.8,5.),cherry)
    for j in range(8):
        c=jade if j%4==0 else wood
        o.Detail.box((-22.,-9.6,133.5-6.79*j),(12.,.8,2.67),c)
        o.Detail.box((4.,-9.6,133.5-6.79*j),(rnd(21.,37.),.8,2.27),c)
    pot(o,(59.1,-23.,1.),23.,37.,c='c65132',palette=['ffae33','fff0cf','ff9166'])
    o.done()

def ticketwall():
    o=Object('Ticketoffice')
    m=o.Frame
    wall(o,391,239,251,114,'ffe4a9',46,True)
    roof(o,391,239,251,114,palette=copper,full=True)
    roof_beams(o,391,239,251,114)
    # The tall clock and the ticket window face out across the hill.
    for s in [-1.,1.]:
        for y in [-122.,122.]:
            m.box((s*193,y,126.),(15.,13.,257.),oak)
        with o.at((s*199,0,0),s*pi*.5):
            window(o,0,-4.,146.,127.,128.,jade,False,False,True)
    door(o,(-111,-122.,0.),104.,172.,jade)
    window(o,64.,-122.,151.,144.,97.,pine,False,False,False)
    m.box((66.,-144.,96.),(154.,47.,10.),oak,edge=1.6)
    for s in [-1.,1.]:
        timber(m,(61.+s*54.,-124.,61.),(61.+s*54.,-155.,94.),6.,5.,wood)
        m.box((0.,-128.*s,233.),(388.,16.,14.),oak)
        with o.at((0.,-131.*s,289.),pi if s<0 else .0):
            circle(m,0,.0,.0,37.,umber)
            circle(m,0,-1.,.0,33.,gold)
            circle(m,0,-2.,.0,30.7,milk)
            for j in range(12):
                a=j*pi/6
                o.Detail.box((sin(a)*26.,-3.3,cos(a)*26.),(2.31,1.4,5.91),pine,rot=(0.,a,.0))
            o.Furnish.line((0,-4.,0.),(18.,-4.,12.),1.42,ink,6)
            o.Furnish.line((0,-4.,0.),(-11.,-4.,8.),1.98,ink,6)
            o.Brass.orb((0.,-5.,.0),3.1,honey,7,4)
    m.box((34.,-135.,218.),(219.,11.,48.),forest,edge=3.72)
    for z in [196.,241.]: m.box((34.,-141.,z),(214.,3.,2.71),straw)
    with o.at((0.,123.,.0),pi):
        for i in [-1.,1.]:
            window(o,i*89.,-.1,132.,119.,95.,jade,False,False,True)
        m.box((0.,-21.,78.),(322.,43.,11.),oak,edge=1.2)
        m.box((0.,-9.,211.),(187.,17.,48.),pine,edge=1.47)
        for h in (191.,231.): m.box((0.,-18.,h),(182.,3.13,3.1),lemon)
        for j in [-1.,1.]:
            pot(o,(132.*j,-23.,84.),17.,29.,'cb582b',palette=['fff7c6','ffad43','ff775c'])
            vine(o,(186.*j,-11.,247.),(173.*j,-29.,97.),14)
        luggage(o,(21.,-23.,84.),.82,oak,-.21)
    lantern(o,(165.,-121.,218.),.728)
    lantern(o,(-171.,-122.,218.),.74)
    crate(o,(-151.,-143.,.0),.83,.1,wood,True)
    pot(o,(146.,-171.,.0),24.,38.,'356790')
    pot(o,(109.,-176.,.0),13.,21.,terra)
    vine(o,(-198.,-137.,243.),(-185.,-142.,17.),14)
    vine(o,(-191.,-146.,226.),(-76.,-136.,248.),9)
    vine(o,(193.,-136.,240.),(202.,-159.,59.),13)
    o.done()

def waiting():
    o=Object("Waitingroom")
    for side in [-1.,1.]:
        for sy in [1.,-1.]:
            x=side*103.
            y=sy*44.
            o.Frame.box((x,y,106.),(10.,10.,233.),jade)
            o.Frame.box((x,y,18.),(16.,16.,43.),forest)
            o.Frame.box((x,y,185.),(16.6,16.6,7.),soft)
            timber(o.Frame,(x,y,167.),(x-34.*side,y,212.),6.28,6.28,jade)
    for i in range(14):
        x=(i-6.5)*16.
        with o.at((x,0.,219.)):
            for j in [-1,1]:
                timber(o.Frame,(0.,0.,31.7),(0.,78.*j,-3.1),16.,9.,scarlet if i%4<2 else cream)
    o.Frame.box((0.,0.,250.),(247.,13.,12.),garnet)
    for s in [-1.,1.]:
        o.Frame.box((0.,s*51.,211.),(232.,12.,16.),oak)
    o.Frame.box((0.,-22.,43.),(157.,48.,11.),honey,edge=3.)
    for j in range(3):
        o.Frame.box((0.,-43.,59.+j*14.),(163.,9.,12.),wood,edge=1.)
    for x in [-71.,71.]: o.Frame.box((x,-23.,22.),(11.,43.,44.),pine)
    luggage(o,(46.,-21.,48.),.891,garnet,-.19)
    luggage(o,(-51.,.0,1.),.96,oak,.26)
    lantern(o,(-92.,46.,202.),.7)
    o.done()

if __name__=='__main__':
    begin()
    spans()
    platform()
    ticketwall()
    waiting()
    finish('town/coast')
