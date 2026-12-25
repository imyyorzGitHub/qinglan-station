"""The windward post office. Porch, pigeon croft, return vane, street
perch and small fittings for its owner. Modelled relative to Coral's door.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from postboy import letter

navy='1e4656'
lagoon='197d83'
hull='395267'
ink='222331'
seal='db3e27'
peach='fd7d45'
shell='fff7de'
post='1c6472'
wine='9a3526'
sky='83c9c1'
flax='fcc677'

def emblem(o,origin,size=1.):
    with o.at(origin,0.,size):
        m=o.Frame
        brass=o.Brass
        for s in [-1.,1.]:
            for j in range(3):
                m.tube([(9.*s,.0,5.-5.*j),((18.-j*1.73)*s,.0,6.-5.2*j),
                        ((28.-j*3.61)*s,.0,11.-j*5.8)],
                       [2.73,2.56,.41],lemon,9,3,axis=Z,ratio=.68)
        m.line((0,3,0),(0,-1.87,0),13.751,honey,27)
        m.line((0,-1.89,0),(0,-2.6,0),12.691,navy,28)
        m.hoop((0,-2.53,0),12.37,.401,lemon,23,5,X,Z)
        letter(brass,(0,-3.42,0),X,Z,9.019)

def depot():
    o=Object("Windpost")
    m=o.Frame
    b=o.Brass
    # Marquee wrapping the existing cross beam.
    m.box((0,-251.5,265.),(442,31,34),dark,edge=3.)
    m.box((0,-267,264.),(431,17,32),lagoon,edge=2.)
    for j in (-1.,1.):
        m.box((0,-276.3,264.+14*j),(429,5,4.1),flax,edge=1.1)
        m.box((224*j,-250,255),(16,26,47),navy,edge=1.6)
        m.box((224*j,-250,239),(24,33,9),honey,edge=1.6)
        for k in range(2):
            b.orb((194*j,-277,259.+10*k),2.4,lemon,10,5)
    m.box((0,-272.,266.),(301,24,51),navy,edge=6.)
    m.box((0,-284,265.),(289,9,43),flax,edge=3.)
    m.box((0,-288,265.),(284,8,39),post,edge=2.)
    for j in [-1.,1.]:
        emblem(o,(101*j,-293.,266.),1.57)
    # Mail slots, hand-lettered number 07 and a red drop box.
    m.box((-218,-241,131.),(62,13,108),chestnut,edge=5)
    m.box((-218,-248,132.),(55,6,101),navy,edge=2.5)
    m.box((-218,-252.5,181.),(67,21,7),lagoon,edge=1.16)
    m.box((-218,-254,159.),(46,7,30),wine,edge=2.)
    m.box((-218,-259,159.),(39.61,4,23),cedar,edge=1.)
    for i in range(5):
        z=84.5+12.2*i
        m.box((-218,-252.81,z),(46.,5.,10.532),oak,edge=1.3)
        m.box((-218,-256.66,z),(40.,5.,5.8),ink,edge=.71)
        if i in [1,3,4]:
            letter(m,(-216.+cos(3.*i),-260.,z),X,Z,11.662-.83*i)
    # Wall bracket clear of the path. The hanging sign is a separate hinge.
    m.box((-253,-243.1,278.),(14,16,104),oak,edge=1.8)
    m.box((-253,-301,320.),(12,156,11),honey,edge=1.4)
    timber(m,(-253,-243,264),(-253,-318,319),8.,8.,oak,1.)
    m.orb((-253,-322,319),7.83,wood,13,6)
    b.orb((-253,-382,320),8.61,lemon,13,7)
    # A four-place stamp display replaces the bare plaster under the eaves.
    m.box((.0,-241,365.),(75,16,93),chestnut,edge=3.8)
    m.box((.0,-251,365.),(69.3,11.,86.),navy,edge=3.2)
    for i in range(4):
        m.box((17*(2*(i%2)-1),-257.5,347.+37*(i//2)),(31,4.1,33),jade,edge=1.7)
        b.orb((17*(2*(i%2)-1),-260.,361.+37*(i//2)),2.08,lemon,9,5)
    # Tiled landing lip runs under the circular loft window.
    m.box((0,-265.,456.),(174,57,11.867),dark,edge=2.1)
    for j in range(3):
        m.box((.0,-248.-j*19.,462.),(179,18.83,5.74),[oak,cedar,wood][j],edge=.82)
    for j in [-1.,1.]:
        m.box((72*j,-243.,433.),(9,15,56),oak)
        timber(m,(72*j,-245,411),(72*j,-284,453),7.,7.,wood,1.)
        for k in range(2):
            m.line((72*j,-283,458.),(72*j,-283,474.+k*5.),3.93,lagoon,9)
        b.orb((72*j,-283,483.),5.8,lemon,11,6)
    # Porthole and recessed home arch. The old glass remains behind it.
    m.line((.0,-252.,511.),(.0,-269.,511.),51.26,navy,28)
    m.hoop((0,-269,511.),50.,3.7,wood,35,7,X,Z)
    m.line((.0,-268.,511.),(.0,-270.,511.),43.44,seal,27)
    m.hoop((0,-270.,511.),42.,2.57,flax,33,6,X,Z)
    circle(m,.0,-272.,511.,33.,ink,27)
    m.box((.0,-271.,489.),(66.,6.,45.),ink,edge=1.32)
    for s in [-1.,1.]:
        m.box((35.*s,-274.,486.2),(5.,8.,46.),milk,edge=.88)
    arch(m,0.,-274.,509.,35.,2.71,milk,21)
    b.orb((.0,-271.,551.46),4.3,lemon,12,6)
    # Little striped hoods on the sorting room windows.
    for s in [-1,1]:
        for j in range(-5,6):
            x=s*126.+j*12.28
            tone=wine if j%2 else shell
            m.box((x,-267.,407.),(12.38,61.669,5.4),tone,(.373,.0,.0))
            m.box((x,-294.,390.467),(12.38,4.,12.84),tone)
            m.line((x,-292.,385.),(x,-296.,385.),6.16,tone,9)
        for j in [-1.,1.]:
            timber(m,(s*126.+j*59,-242.,351.),(s*126.+j*59,-291.,391.1),3.7,3.7,wood)
    o.done()

    o=Object("Posthorn")
    m=o.Frame
    for s in [-1.,1.]:
        m.line((.0,s*22.,1.),(.0,s*22.,-27.),1.5,dark,8)
        m.hoop((.0,s*22.,-11.2),5.3,1.76,soft,12,5,Y,Z)
    m.line((-5.,0,-53.),(5.,0.,-53.),39.12,navy,35)
    for i in [-1.,1.]:
        m.hoop((5.4*i,.0,-53.),37.,3.17,wood,33,7,Y,Z)
        m.hoop((5.86*i,.0,-53.),33.,1.327,flax,31,5,Y,Z)
        with o.at((i*6,.0,-53.),i*pi*.5):
            emblem(o,(0.,.0,.0),1.111)
    o.done()
    o=Object("Crossing")
    m=o.Frame
    m.line((0,0,-17.),(0,0,-7.),12.1,pine,18)
    m.line((0,0,-8.),(0,0,1.),12.67,honey,18)
    for x in [-1.,1.]:m.box((x*20.25,0,-1.6),(21.,25.,6.),wood,edge=1.4)
    m.box((0,0,-1.3),(25,26,6.263),soft,edge=1.2)
    m.box((0,-12.27,-5.231),(57.,4.,10.),navy,edge=.92)
    emblem(o,(0.,-16.,-8.),.742)
    o.done()
    o=Object("Letterstand")
    # A saddle centred above the curved red roof. The enamel sits beyond
    # the front lip and doesn't overlap the mail slot (111cm high).
    m=o.Frame
    b=o.Brass
    m.box((0.,-.61,-1.7),(38.,28.,4.7),wood,edge=1.671)
    m.box((0.,-12.357,-3.49),(37.,5.,4.86),honey,edge=.983)
    m.box((0.,-.61,-6.),(27.,20.,5.9),navy,edge=1.06)
    for i in [-1.,1.]:
        for w in [.0,11.]:
            timber(m,(i*14.,3.-w,-17.8),(i*11.,-w,-3.),4.84,5.,jade,.611)
        b.orb((i*15.,-14.61,-3.781),1.4,flax,9,6)
        # Brass trim, twin bolts and a tab on the door.
        m.box((i*27.211,-13.45,-58.161),(2.3,2.1,29.),wine,edge=.342)
        for z in [-45.,-69.]:
            b.orb((i*27.211,-14.17,z),1.46,lemon,11,6)
    m.box((.0,-14.173,-60.4),(28.132,1.62,15.1),wine,edge=.913)
    letter(b,(.0,-15.861,-60.4),X,Z,10.327)
    for i in [-1.,1.]:
        with o.at((29.421*i,21.,-42.),i*pi*.5):
            emblem(o,(0.,.0,.0),.769)
    emblem(o,(0.,-15.,-5.89),.579)
    o.done()

def spinner():
    o=Object("Weathercock")
    m=o.Frame
    m.line((0,0,-14.),(0,0,73.),3.18,dark,9)
    for z,r,t in [(6.,6.,navy),(16.,8.,lemon),(49.,6.,wood),(67.,7.,lemon)]:
        m.orb((0,0,z),r,t,11,7)
    m.line((-63.,0,51.),(67.,0,51.),2.2,flax,9)
    m.line((49.,0,51.),(75.,0,51.),[(14.,3.),(.327,.7)],lemon,6,axis=Z)
    for i in range(3):
        x=-59.+i*9.
        timber(m,(x,0.,51.),(x-7.,.0,64.),5.,6.,lemon,.74)
        timber(m,(x,0.,51.),(x-7.,.0,38.),5.,6.,lemon,.74)
    m.orb((0,0,77.),(29.,9.,16.),peach,16,9,(.0,-.39,.0))
    m.orb((22,0,93.),(11.,10.,10.),lemon,13,6)
    m.line((28,0,92.),(40,0,91.),[4.11,.42],honey,7)
    m.line((-12.,0,74.),(-38.,0,78.),[(9.13,3.11),(12.,4.)],peach,8,axis=Z)
    for s in [-1.,1.]:
        m.orb((25.,9.74*s,94.),2.,navy,9,5)
        for i in range(4):
            m.tube([(8,7.*s,77.),(-3.-5.*i,12.*s,94.-i*2.),(-2.-9.*i,11.*s,111.-3.11*i)],
                    [5.71,6.,.423],lemon,7,2,ratio=.56)
    o.done()
def tube():
    # Millimetre-sized fittings, modelled in cm like the rest of the town.
    # The cradle and the lid are separate halves of the same spring clip.
    # A cylindrical stand-in replaces the folded paper at flying distances.
    for moving in (False,True):
        o=Object("ClipWing" if moving else "Airletter")
        m=o.Held
        cx=.0 if moving else 1.233
        cy=-.564 if moving else .0
        if not moving:
            m.line((.0,0,-1.051),(.0,.0,1.087),.689,navy,18)
            for s in [-1.,1.]:
                m.line((.0,0,.874*s),(.0,.0,1.097*s),.718,flax,18)
            for j in range(5):
                m.orb((.566,-.399,-.646+.329*j),(.053,.058,.091),lemon,8,5)
            m.line((.0,0,0),(.72,0,0),.334,umber,11)
        sign=1. if moving else -1.
        # Two clasping leaves, each with an inward lining, rim and enamel.
        path=[]
        for j in range(14):
            t=j*pi/13.
            path.append((sign*sin(t),cos(t)))
        for r,c in [(1.,seal),(.882,wine)]:
            row=[]
            for z in [-1.152,1.154]:
                line=[]
                for a,b in path:
                    pos=(cx+.567*r*a,cy+.567*r*b,z)
                    line.append(m.pt(V(pos),c))
                row.append(line)
            lower,upper=row
            for j in range(13):
                face=(lower[j],upper[j],upper[j+1],lower[j+1])
                m.f.append(face if (moving==(r==1.)) else face[::-1])
        for z in [-1.157,.0,1.157]:
            m.tube([(cx+.542*a,cy+.542*b,z) for a,b in path],.066 if z else .037,flax,8,1,axis=Z)
        for s in [-1.,1.]:
            m.line((cx,cy+s*.564,-1.149),(cx,cy+s*.564,1.143),.063,honey,10)
        if moving:
            m.orb((.559,cy,.0),(.056,.274,.324),cream,12,6)
            m.orb((.603,cy,.0),(.042,.151,.162),post,10,6)
            m.orb((.644,cy,.0),(.028,.056,.077),lemon,9,5)
            m.line((.0,.0,-.627),(.0,.0,.627),.109,honey,10)
        else:
            for s in [-1.,1.]:
                m.line((cx,cy+.564,.62*s),(cx,cy+.564,1.132*s),.112,lemon,12)
                m.line((cx,cy-.564,.295*s),(cx,cy-.564,.622*s),.097,lemon,12)
        o.done()
    o=Object("PostCylinder")
    m=o.Held
    m.line((.0,.0,-1.47),(.0,.0,1.47),.469,shell,18)
    for j in [-1.,1.]:
        m.hoop((.0,.0,1.47*j),.336,.021,oak,16,6)
        m.line((.0,.0,1.467*j),(.0,.0,1.473*j),.187,umber,12)
    o.done()

def wingpin():
    """Pu's collectable. Blue enamel, a gilt edge and a swing joint."""
    o=Object("Windpin")
    b=o.Brass
    m=o.Frame
    b.line((0,1.28,0),(0,-.62,0),.427,lemon,11)
    b.hoop((0,-.967,-.426),.861,.141,flax,15,6,X,Z)
    b.orb((0,-1.216,-2.998),(4.793,.658,4.793),honey,27,11)
    b.hoop((0,-1.612,-2.998),4.381,.248,lemon,33,7,X,Z)
    m.orb((0,-1.622,-2.998),(4.159,.378,4.159),navy,25,9)
    b.hoop((0,-1.917,-2.998),3.743,.061,flax,31,5,X,Z)
    for i in range(20):
        a=i*pi/10.
        b.orb((4.427*sin(a),-1.813,-2.998+4.427*cos(a)),.133,flax,7,4)
    for s in [-1,1]:
        # A pair of outstretched wings and trailing ribbons of tail.
        b.tube([(0,-2.11,-2.783),(s*1.424,-2.11,-2.416),
                (s*2.296,-2.091,-2.795),(s*3.499,-2.043,-3.964)],
               [(.534,.173),(.61,.19),(.418,.129),(.031,.071)],shell,7,2,axis=Z)
        b.line((0,-2.129,-3.617),(s*1.471,-2.129,-5.868),[(.483,.157),(.039,.027)],flax,6,axis=X)
    b.orb((0,-2.173,-2.934),(.659,.362,1.352),shell,11,7)
    b.orb((0,-2.206,-1.966),(.576,.34,.55),peach,10,6)
    b.line((0,-2.11,-1.577),(0,-2.11,-.911),[.287,.021],lemon,7)
    o.done()

if __name__=='__main__':
    begin()
    depot()
    spinner()
    tube()
    wingpin()
    finish("props/aviary")
