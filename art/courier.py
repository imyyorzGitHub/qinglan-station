"""Grandma's clockwork errand duck. The bill, key, cap-topped head, wings
and four independently suspended wheels have separate local joints. Blender
works in centimetres with the duck facing -Y, so in Godot it faces +Z."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from fairs import starlet

yellow='ffcc47'
eggshell='ffe693'
saffron='efa128'
orange='f46d23'
darkorange='b5401d'
juniper='23504d'
darkblue='143c40'
bluegreen='208778'
emerald='459882'
fleck='b3e5b4'
rich='d1902f'
gold='ffbd42'
sunlit='ffe38b'
black='491f16'
cream='ffefc3'
white='fff8e6'
letterred='ca3426'

def screws(m,x,y,z,n=4,r=2.5):
    for i in range(n):
        a=i*TAU/n
        m.orb((x+r*sin(a),y,z+r*cos(a)),(.63,.4,.65),sunlit,7,4)

def face():
    o=Object('Caper')
    m=o.Frame
    # A turned basswood head. Rose-coloured cheeks sit under the enamel.
    def paint(p,t,a):
        g=clamp(.26+.51*cos(t*.75)**2+.34*sin(a))
        c=pigment(saffron,eggshell,g)
        q=V((abs(p.x)-13.7,(p.y+16.3)*.66,(p.z+4.32)*1.52))
        return pigment(c,'ff8753',.86*step(7.9,1.3,q.length))
    m.orb((0,0,0),(22.61,21.7,21.8),yellow,32,19,power=.914,grad=paint)
    m.orb((0,-22.,-3.14),(11.8,10.55,3.1),orange,21,9,rot=(.046,0,0),grad=lambda p,t,a:pigment(orange,'ffab3e',step(-4.,-.56,p.z)))
    for s in [-1,1]:
        m.orb((s*4.57,-25.36,-.237),(1.14,1.37,.62),'bd4113',9,4)
        m.orb((s*14.45,-16.81,-4.32),(3.51,.514,1.72),'ff9271',13,6,rot=(.16,0,s*.741))
    # Brim, folded crown and braid of a tiny sea-green postman's cap.
    with o.at((0,0,16.),(.049,.131,.032)):
        m.orb((0,-11.,.04),(19.92,13.,1.83),darkblue,24,7,(.153,0,0))
        m.orb((0,-11.,.43),(19.9,13.,1.87),bluegreen,24,7,(.153,0,0))
        m.rings([(-3.,17.72,16.71),(1.,18.47,17.82),(3.,20.4,19.38),(7.,22.04,19.6),(10.,18.15,18.26),(12.,10.74,11.94),(12.45,1.,1.)],
                bluegreen,24,2,paint=lambda p,t,k:pigment(juniper,'48aa8c',k**.68+.067*cos(7*t)))
        m.rings([(-2.92,18.17,17.91),(.89,18.97,18.28)],darkblue,24,cap=False)
        m.rings([(-2.27,18.32,18.11),(-1.68,18.45,18.23)],gold,24,cap=False)
        m.orb((0,0,12.6),(2.7,2.7,1.22),gold,13,5)
        m.hoop((0,-19.74,4.72),4.71,.73,gold,21,6,X,Z)
        m.line((0,-18.81,4.72),(0,-19.69,4.72),4.5,juniper,22)
        starlet(m,(0,-20.07,4.84),4.18,sunlit)
        for s in [-1,1]:
            m.tube([(s*15,-10.,1.81),(s*12,-15.5,1.46),(s*8,-18.05,1.04),(s*3.,-19.01,.94)],.59,gold,6,2)
            m.orb((16.9*s,-8.94,.18),(1.26,1.14,1.31),rich,10,5)
    o.done()
    for closed in (False,True):
        o=Object('Dream' if closed else 'Lustre')
        m=o.Frame
        for s in [-1,1]:
            with o.at((s*11.49,-18.49,2.31),(-.056,.0,s*.486)):
                if closed:
                    m.tube([(-3.2,-.86,-.42),(-1.65,-1.18,.73),(0,-1.28,1.15),(1.56,-1.18,.75),(3.14,-.82,-.42)],[.31,.65,.69,.63,.29],black,7,3)
                else:
                    m.orb((0,-.8,0),(2.85,1.33,3.986),black,15,9)
                    m.orb((.32,-1.931,-1.824),(1.62,.34,.99),'9e5225',10,5)
                    m.orb((-.59,-2.08,1.29),(1.03,.41,1.111),white,9,5)
                    m.orb((.9,-2.09,-.79),(.44,.33,.47),cream,7,4)
        o.done()
    o=Object('Mandible')
    m=o.Frame
    m.orb((0,-3.5,-1.14),(10.32,9.42,2.15),orange,22,7)
    m.orb((0,-3.7,-.07),(10.33,9.41,.88),darkorange,20,5)
    o.done()

def chassis():
    o=Object('Pudding')
    m=o.Frame
    m.rings([(10.,19.,35.,0,2.),(13.,24.,39.,0,2.),(18.,26.,43.,0,2.),(22.,25.,42.,0,2.)],
           darkblue,22,1,power=.46,paint=lambda p,t,k:pigment(darkblue,bluegreen,k))
    m.rings([(18.77,26.26,43.6,0,2.),(20.65,26.21,43.51,0,2.)],gold,23,power=.46,cap=False)
    m.orb((0,-14.,29.),(26.,33.9,20.33),yellow,24,13,power=.89,
          grad=lambda p,t,a:pigment('da8d25',yellow,.17+.46*cos(a)+.38*sin(a)))
    # A gingham red kerchief, with one end looped into a post bag ring.
    m.orb((0,-21.,39.27),(20.04,21.27,5.89),letterred,23,9,grad=lambda p,t,a:pigment(letterred,coral,.46+.52*sin(5.*t+a)))
    m.tube([(-13.,-36.4,37.8),(0,-42.5,38.1),(11,-38.1,38.3)],1.06,cream,7,4)
    m.orb((.0,-43.8,34.15),(4.82,2.72,4.19),coral,12,6)
    for s in [-1.,1.]:
        m.orb((5.76*s,-44.6,29.2),(3.09,1.55,8.67),coral,14,6,rot=(.22,-s*.76,0.))
        m.box((s*8.,-46.72,26.7),(5.26,.68,1.38),cream,rot=(.22,-s*.76,0.))
    m.orb((0,-43.7,20.8),(4.42,4.31,4.164),rich,14,8,grad=lambda p,t,a:pigment(rich,sunlit,.55+.45*cos(a*4)))
    m.box((0,-48,20.81),(4.48,.46,.74),umber)
    for s in [-1,1]:
        m.orb((s*1.85,-47.58,20.81),.83,umber,7,4)
        m.line((s*21,-15,29.),(s*27.8,-15,29.),6.9,'a95227',14)
    # Open wicker hamper with cotton piping, brass clasps and a postal seal.
    with o.at((0,23.8,20.51)):
        m.rings([(0,22.13,17.26),(3.,24.35,19.23),(22.45,26.37,21.25),(23.42,24.2,19.71),(6.5,22.02,16.64)],'ad5f2e',24,power=.47,
          paint=lambda p,t,k:pigment('8d411d','f3ab54',.27+.48*sin(k*pi)+.181*cos(15*t)))
        for j in range(13):
            z=j*1.64+2.61
            w=24.17+.11*z
            d=19.07+.11*z
            m.rings([(z,w,d),(z+.32,w+.5,d+.51),(z+1.33,w,d)],'d58c43',24,power=.47,cap=False,
                paint=lambda p,t,k:shade('e29d4e' if j%2 else 'cf8032',.912+.159*k+.117*sin(12*t+pi*j)))
        for s in [-1,1]:
            for j in [-1,1]:
                m.box((s*17.,j*20.4,12.82),(3.91,2.17,20.84),chestnut,rot=(-j*.113,0,.0))
                m.orb((s*17.,j*21.93,17.44),1.13,sunlit,7,4)
            for j in [-1.,0.,1.]:
                m.box((s*25.58,j*10,12.46),(2.14,2.54,21.47),straw,rot=(.0,s*.109,.0))
            m.box((s*27.5,0,12.58),(1.29,17.12,12.62),juniper,edge=.39)
            with o.at((s*28.41,0,12.71),(0,0,s*pi/2)):
                m.box((0,0,0),(12.25,.89,7.5),cream,edge=.34)
                for sig in [-1,1]: m.line((sig*6.,-.59,3.4),(.0,-.59,-.35),.54,letterred,5)
                m.orb((0,-1.02,-.35),(1.74,.73,1.74),coral,8,5)
        m.rings([(21.71,27.2,22.13),(24.22,27.62,22.6),(24.83,25.14,20.4),(22.58,24.42,19.42)],cream,24,power=.47)
    m.line((0,41,31.),(0,49,31.),5.54,darkblue,15)
    m.line((0,47.,31.),(0,51.5,31.),3.65,gold,15)
    o.done()

def motion():
    for s in [-1,1]:
        o=Object('QuackL' if s<0 else 'QuackR')
        m=o.Frame
        # Three overlapping tips and a brass hinge on the leading edge.
        for j in range(3):
            m.orb((s*(1.74+j*.41),9.6-j*3.,6.1-j*5.3),(3.71,12.77-j,4.46),
                 ['f9af33','ed941f','cd6c1c'][j],14,6,rot=(.32,-s*.094,0.))
        m.orb((s*.6,3.1,.0),(5.,13.84,9.28),yellow,15,8,grad=lambda p,t,a:pigment(saffron,eggshell,.46+.45*sin(a)))
        m.line((s*4.76,0.,.0),(s*6.65,0.,.0),5.22,rich,16)
        m.line((s*6.4,0.,.0),(s*7.04,0.,.0),3.81,juniper,13)
        m.orb((s*7.,0.,0.),2.12,sunlit,9,5)
        o.done()
    o=Object('Winder')
    m=o.Brass
    m.line((0,0,.0),(0,8.34,0.),2.51,rich,11)
    m.line((0,6.9,.0),(0,10.7,0.),3.86,gold,13)
    for s in [-1,1]:
        m.hoop((s*8.19,9.56,0),7.66,1.89,gold,20,7,X,Z)
        m.hoop((s*8.19,10.68,.0),7.41,.48,sunlit,20,5,X,Z)
    m.line((0,10.51,.0),(0,11.7,0.),2.84,umber,12)
    m.box((0,11.87,0),(.79,.68,4.44),straw,rot=(.0,.67,.0))
    o.done()
    o=Object('Seedwheel')
    m=o.Frame
    m.line((-3.81,0,0),(3.81,0,0),11.71,juniper,19)
    for s in [-1,1]:
        m.hoop((s*2.71,0.,0),10.86,1.64,darkblue,21,6,Y,Z)
        m.line((s*3.68,0.,0.),(s*4.39,0.,0.),9.771,coral,18)
        m.hoop((s*4.41,0,0),8.13,.59,straw,18,5,Y,Z)
        for i in range(6):
            a=TAU*i/6
            m.line((s*4.43,0.,0.),(s*4.46,7.7*sin(a),7.7*cos(a)),.683,letterred,5)
        m.orb((s*4.69,0.,0.),(1.4,4.1,4.1),gold,11,5)
        m.orb((s*5.96,.0,.0),1.338,sunlit,8,5)
    o.done()

if __name__=='__main__':
    begin()
    face()
    chassis()
    motion()
    finish('props/courier')
