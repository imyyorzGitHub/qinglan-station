"""Three lost letters of a summer. Cream wove paper and coloured hand seams."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from treasures import *

def envelope(name,trim):
    o=Object(name)
    m=o.Frame
    m.box((0,0,0),(67,5.1,43),trim,edge=1.89)
    m.box((0,-.16,0),(65,6.03,41.1),'ffe4b2',edge=.93)
    for y in [-1,1]:
        with o.at((0,0,0),pi if y>0 else 0):
            for s in [-1,1]:
                m.line((s*31,-3.32,-18),(0,-3.41,.73),.66,'c58950',5)
            m.close([m.pt(p,'fff8dd') for p in [(-32.1,-3.58,19),(0,-4.6,-6.37),(32.1,-3.58,19)]])
            for s in [-1,1]:
                m.line((s*32.1,-3.86,19),(0,-4.84,-6.37),.69,trim,6)
            for i in range(10):
                m.box(((i-4.5)*6.35,-3.37,-17.6),(3.74,.53,2.98),trim if i%2 else blue,(0,-.269,0))
            o.Brass.line((0,-3.92,-6.11),(0,-6.02,-6.11),7.4,trim,13)
            o.Brass.line((0,-6.04,-6.11),(0,-6.26,-6.11),4.74,honey,10)
            o.Brass.orb((0,-6.51,-6.11),2.86,lemon,8,4)
    for s in [-1,1]:
        o.Cloth.paint(1.)
        for i in range(6):
            a=V((15*s+s*sin(.6*i)*4,sin(i*.8)*5,-18.-i*6.))
            b=V((15*s+s*sin(.6*(i+1))*4,sin((i+1)*.8)*5,-24.-i*6.))
            o.Cloth.paint(1.-i*.146).cloth([[a-X*4,a+X*4],[b-X*4,b+X*4]],trim if i!=4 else straw,reverse=True)
    o.done()

def wing(s):
    o=Object("MailL" if s>0 else "MailR")
    m=o.Frame
    for i in range(4):
        t=15.-10*i
        end=V(((35-5.1*i)*s,-i*.91,t+7.-i*3.41))
        base=V((0,-i*.71,t*.61))
        m.tube([base,mix(base,end,.46)+Z*2.16,mix(base,end,.79)+Z*2.67,end],
               [(8,1.64),(7,2.26),(4.3,1.13),(.01,.01)],milk if i%2==1 else 'fff5cb',6,axis=Z)
    m.tube([(0,-3,.0),(11*s,-3.,3.),(23*s,-2.,10.)],[4.,3.12,.18],straw,6)
    o.done()

if __name__=='__main__':
    begin()
    umbrella(True)
    for name,c in zip(('Scarletmail','Indigomail','Dandelionmail'),('df4022','1e739c','f18b15')):envelope(name,c)
    wing(-1);wing(1)
    from waxwing import keepsake
    keepsake()
    finish("props/airmail")

