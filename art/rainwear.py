"""A small coastal shower. Cotton parasols and sewn swallows for the eaves."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from treasures import umbrella

def swallow(s,colour):
    o=Object("Weatherhen" if s==1 else "Weatherchick")
    m=o.Frame
    m.line((0,0,0),(0,0,-15),.28,straw,5)
    m.orb((0,0,-12),1.4,colour,8,4)
    with o.at((0,0,-21)):
        # White flannel, two buttons and a ribbon cut from an apron tie.
        m.orb((0,0,0),(6.89,6.7,6.8),milk,18,12)
        for side in (-1,1):
            m.orb((2.71*side,-6.12,.31),(.64,.43,.99),'462722',9,6)
            m.orb((2.71*side-.15,-6.49,.69),.214,milk,6,4)
            m.orb((4.03*side,-5.27,-1.12),(1.13,.31,.61),'ff8c53',9,6,(.0,.0,side*.58))
            m.tube([(1.6*side,0,4.71),(2.9*side,.0,8.),(4.73*side,.0,9.7),(5.37*side,0,6.)],[.71,1.93,1.24,.1],colour,7)
        m.orb((0,-6.6,-.77),(1.45,1.98,.913),honey,10,6)
        m.orb((0,-7.1,-1.47),(.724,1.13,.432),'cb5e27',10,6)
        m.orb((0,0,-5.2),(5.6,5.7,1.2),colour,16,5)
        m.orb((0,-5.92,-6.44),1.72,honey,7,5)
        m.hoop((0,0,-5.44),5.26,.38,straw,19,4)
        def point(a,k):
            angle=a+sin(k*pi)*.03
            r=4.6+k*(6.+1.64*cos(7*a))
            return V((r*cos(angle),r*sin(angle)+1.97*k,-5.6-k*(13.21+1.1*cos(7*a+pi))))
        for i in range(14):
            a=TAU*i/14
            def skirt(u,k):
                return point(a+TAU*u/14,k)
            o.Cloth.paint(.75).cloth([[skirt(j/4,k/5) for j in range(5)] for k in range(6)],milk,reverse=True)
            o.Cloth.paint(.65).cloth([[skirt(j/4,k)+V((cos(a),sin(a),0.))*.15 for j in range(5)] for k in (.824,.894)],colour,reverse=True)
        o.Cloth.paint()
        for side in (-1,1):
            for j in range(3):
                length=12.2-1.43*j
                z=-5.02-j*2.44
                end=(side*length,.0,z+.83*(2-j))
                mid=(7.93*side,-1.,z-1.23)
                m.tube([(side*3.,.0,-6.4),mid,end],[(1.6,1.97),(1.6,2.),(.13,.1)],colour,9,res=3,axis=Y)
        for i in range(7):
            a=TAU*i/7
            v=V((cos(a),sin(a),0))
            m.orb(point(a,.664)+v*.24,.718,colour,6,4)
            m.orb(point(a,.463)+v*.24,.382,honey,6,4)
    o.done()

if __name__=='__main__':
    begin()
    umbrella(False,'Marigold',['ffab1a','f79816','ffbf31','ff9214'])
    umbrella(False,'Seafoam',['449484',milk,'74bca3',milk])
    umbrella(False,'Berry',['bd3148','e6636d','be3945','f28274'])
    swallow(1,'257e91')
    swallow(-1,'e14426')
    finish('props/wetday')
