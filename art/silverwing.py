"""Silverwings, a little school of four-finned ocean gliders.
Long axis -Y. The lower fork of the caudal fin reaches the surface first.
Each rib is attached to the corresponding fan in the vertex mask.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

navy='10345c'
azure='1a85a1'
sapphire='2162a4'
reef='17c2c8'
seafoam='7be4df'
pearl='fff4bf'
apricot='fe943d'
eye='112846'
spark='fffdea'

def head_and_spine(m):
    # Half width, belly depth, dorsal height and vertical offset.
    sections=curve([(-19.1,.44,.53,.56,-.31),(-18.59,1.72,.79,1.024,-.12),
        (-16.73,3.47,2.11,2.67,.13),(-13.52,4.59,3.49,4.223,.22),
        (-9.48,4.83,4.48,5.095,.16),(-4.68,4.8,4.613,5.19,.079),
        (.62,4.36,4.442,5.06,-.02),(5.123,3.61,3.88,4.32,-.145),
        (9.41,2.63,3.016,3.21,-.179),(13.61,1.43,1.679,2.09,-.063),
        (16.911,.897,1.288,1.386,.0),(18.68,.66,.805,.884,.0)],3)
    for j,(y,r,d,h,z) in enumerate(sections):
        loop=[]
        for i in range(32):
            a=i*TAU/32
            up=cos(a)
            v=V((sin(a)*r,y,z+signpow(up,1.36 if up<0 else .912)*(d if up<0 else h)))
            c=pigment(pearl,'d1f4e8',step(-.63,-.171,up))
            c=pigment(c,'57d9d4',step(-.164,.0,up))
            c=pigment(c,azure,step(.0,.224,up))
            c=pigment(c,'174078',step(.172,.81,up))
            c=pigment(c,navy,.537*step(.84,1.,up))
            c=pigment(c,seafoam,exp(-((up-.411)/.073)**2)*.618)
            if -.14<up<.7:
                c=pigment(c,pearl,(.512+.484*cos(31*a))**2*.281*(.5+.5*sin(j*pi*.744)))
            loop.append(m.pt(v,c))
        if j:m.bridge(prev,loop)
        else:m.close(loop,True)
        prev=loop
    m.close(prev)
    # Lateral line, gill cover, minute cheek plates and cheek freckles.
    for s in [-1.,1.]:
        m.tube([(x*s,y,z) for x,y,z in [(4.86,-8.36,-.3),(4.91,-5.68,-.431),(4.87,-3.,-.502),
           (4.61,.0,-.51),(4.07,3.65,-.29),(3.32,7.07,-.21),(2.427,10.12,-.11),
           (1.587,13.61,-.083),(.912,16.37,-.163)]],[.12,.19,.21,.19,.2,.174,.137,.089,.013],pearl,6,2)
        m.tube([(4.41*s,-10.77,1.74),(4.881*s,-9.41,.908),(4.93*s,-9.211,.0),(4.74*s,-9.81,-1.09),
            (4.09*s,-11.399,-1.936)],[.046,.121,.121,.083,.026],navy,6,2)
        for j in range(3):
            m.orb((4.77*s,-11.941+j*.62,-1.13+.29*sin(j*1.71)),(.219,.266,.173),apricot,8,4)
        # Amber iris with a dark upper eyelid, sea-blue bounce and catchlights.
        p=V((4.317*s,-13.74,1.11))
        m.orb(p,(.823,1.977,2.117),navy,19,9)
        m.orb(p+V((.383*s,-.08,.0)),(.776,1.77,1.891),'ffd88d',19,9)
        m.orb(p+V((.616*s,-.22,.111)),(.761,1.559,1.716),eye,18,9)
        m.orb(p+V((1.302*s,-.71,.831)),(.209,.482,.492),spark,10,6)
        m.orb(p+V((1.257*s,.247,-.647)),(.161,.176,.211),seafoam,8,4)
        m.tube([(.0,-19.13,-.305),(1.331*s,-18.931,-.403),(2.577*s,-18.164,-.441),
          (3.827*s,-16.349,-.235)],[.071,.124,.122,.036],navy,6,2)
        for j in range(11):
            a=.997+.341*sin(1.63*j)
            y=-6.91+1.47*j
            r=4.877-.023*max(0.,y+1.)**2
            m.orb((r*sin(a)*s,y,5.242*cos(a)*(r/4.8)),(.252,.657,.237),
                pearl if j in (1,6,10) else reef,6,4)

def glide(m,s,pelvic=False):
    # Independent, corrugated rays. Pectorals and smaller pelvic fins
    # extend about distinct hinges; neither acts as a flapping wing.
    m.paint(.484 if pelvic else .25)
    root=V((s*2.86,7.327,-2.141)) if pelvic else V((4.53*s,-7.729,.23))
    def fin(t,k):
        angle=.249+1.311*t
        length=(11.97 if pelvic else 29.71)*(.276+.724*(1.-t)**.78)*(1.+.026*cos(t*TAU*10.))
        u=k*length
        fold=.044*sin(t*TAU*10.-.41)*sin(pi*k)
        v=V((u*s*cos(angle),u*sin(angle)+k*k*2.661,
             u*(.116-.186*t+fold*.31)+1.126*sin(pi*k)+.773*step(.79,1.,k)))
        return root+v
    n=8 if pelvic else 12
    steps=9
    for i in range(n*2+1):
        t=i/(n*2)
        row=[]
        for j in range(steps+1):
            k=.003+.997*j/steps
            p=fin(t,k)
            c=pigment('0c6484','87f1eb',step(.0,.713,k))
            c=pigment(c,sapphire,.34*sin(t*pi))
            c=pigment(c,pearl,.166+.32*(i%2))
            if i==0:c=apricot
            if j==steps:c='fff5c2'
            row.append(m.pt(p,c))
        if i>0:m.bridge(prev,row,False,s<0)
        prev=row
    for i in range(n+1):
        marks=[fin(i/n,.011+.986*j/7.)+Z*.042 for j in range(8)]
        m.tube(marks,[.128,.173,.143,.159,.134,.106,.083,.046],
                (pearl if i else apricot),5,axis=Z)
    m.tube([fin(i/(2*n),1.) for i in range(2*n+1)],.118,pearl,6,axis=Z)
    m.paint(1.)

def fork(m,points,width,main):
    # A curved fan with the narrowest edge in the water.
    for j,(y,z) in enumerate(curve(points,4)):
        row=[]
        for i in range(10):
            k=i/9.
            c=pigment(main,seafoam,step(.131,.981,k))
            if j%3==0:c=pigment(c,pearl,.366)
            if i==9:c=pearl
            row.append(m.pt((.0,mix(points[0][0],y,.011+.989*k),mix(points[0][1],z,.011+.989*k)),c))
        if j:m.bridge(prev,row,False)
        prev=row
    m.tube([(0.,y,z) for y,z in curve(points,4)],width,main,6,axis=X)

def build():
    begin()
    o=Object('Silverwing')
    m=o.Scales
    head_and_spine(m)
    fork(m,[(5.3,3.43),(8.82,6.63),(10.63,6.83),(10.94,4.88),(13.317,1.46)],.147,azure)
    fork(m,[(8.7,-2.39),(12.1,-4.37),(13.23,-3.69),(14.47,-.99)],.109,reef)
    fork(m,[(15.47,.0),(20.62,4.739),(25.8,6.47),(23.77,3.82),(21.089,.0),
        (23.317,-3.69),(28.31,-10.17),(23.47,-8.762),(19.67,-5.274),(15.61,-.43)],.194,azure)
    for s in [-1.,1.]:
        glide(m,s)
        glide(m,s,True)
    o.done()
    finish("actors/silverwing")
if __name__=='__main__':build()
