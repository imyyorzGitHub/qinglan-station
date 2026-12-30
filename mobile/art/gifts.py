"""Keepsakes handed over at the end of the third working day.

Regenerate with blender -b --factory-startup --python-exit-code 1 -P art/gifts.py
from mobile/. The branch's GLB stays out of the desktop project's asset tree.
"""
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / "art"))
import atelier
from atelier import begin, finish, V, pigment, shade, step, sin, cos
from props import Object


def gull():
    # The pastry is pinched from a single bun. Strands at both ends form the
    # wings. The darker outside edge is the part a child would bite first.
    bun = Object("GullBun")
    m = bun.Furnish

    def crust(v, t, a):
        warm = step(2.9, 9.8, v.z+.39*cos(t*5.)-.62*sin(7.*a))
        return pigment('ffdf90', 'cb5918', warm*.89+.061*cos(t*9+v.y))

    m.orb((0, 1.5, 4.94), (7.23, 8.42, 4.9), 'ebb05b', 22, 14, grad=crust, tilt=.89)
    m.orb((0, -3.98, 8.34), (5.81, 5.43, 5.52), 'fad49b', 24, 14, tilt=.9,
          grad=lambda p,t,a:pigment('ffe9ad','db7322',step(8.,14.5,p.z+.57*sin(t*8))*1.07))
    for side in [-1,1]:
        # The rolled tip adheres to the side of the body.
        m.orb((side*7.88, .09, 5.8), (5.08, 4.62, 2.84), 'd67526', 14, 9,
              (.04, -.42*side, .13*side), grad=crust)
        for i in range(3):
            m.orb((side*(11.26-i*.54), -2.53+2.91*i, 7.16+.27*i),
                  (4.07, 1.92, 1.74), 'ffdf94', 14, 7, (.05, -.476*side, (.2*i-.09)*side),
                  grad=lambda p,t,a:pigment('ffe089','bd4a13',step(9.88,15.,abs(p.x)+.254*p.z)*.92))
        m.orb((side*3.04, -8.59, 9.66), (.519,.472,.74), '43241d', 10, 7)
        m.orb((side*3.02-.146, -8.978, 9.938), .185, 'fffbd5', 7, 5)
        m.orb((side*3.76,-8.003,8.493),(1.03,.26,.529),'ec8145',10,6,
              (0,0,side*.704))
        m.orb((side*1.91, 8.83, 6.115), (2.43, 4.01, 1.147), 'dd8438', 10, 6,
              (.45,0,-.19*side), grad=crust)
        # Tiny score marks on the forehead.
        m.orb((side*.701,-5.63,13.62),(.354,1.351,.19),'ffe3a1',8,5,
              (.34,0,side*.51))
    m.orb((0,-9.433,8.428),(1.66,1.953,.795),'e66a17',14,8,
          grad=lambda p,t,a:pigment('ac3415','ffac19',step(7.82,9.1,p.z)))
    # Dusted flour and toasted sesame on the raised wing joints.
    for i in range(7):
        side=1 if i%2 else -1
        m.orb((side*(5.7+.47*(i%3)),3.98-.391*i,8.096+.083*i),
              (.195,.38,.129),'fff1bb',6,4,(0.,.089,.46*i))
    bun.done()


def boat():
    # All creases share the same corners, with a second sheet folded back
    # inside. The coloured print on the bakery bag becomes a waterline.
    bag=Object("FoldedBoat")
    m=bag.Furnish

    def panel(pts,col):
        m.face(*(m.pt(q,col) for q in pts))
        m.face(*(m.pt(q,shade(col,.89)) for q in reversed(pts)))

    for side in [-1,1]:
        floor=V((0,4.07*side,0))
        mid=V((0,6.02*side,6.84))
        peak=V((0,.24*side,16.35))
        for end in [-1,1]:
            foot=V((8.8*end,2.07*side,.14))
            nose=V((17.98*end,.0,9.31))
            shade_a=1 if end*side==1 else .915
            bands=[(0.,'21796c'),(.16,'ffc258'),(.23,'fff3cb'),(.797,'1e928c'),
                   (.916,'fff4db'),(.96,'d99855'),(1.,'fff1d1')]
            for (a,col),(b,_) in zip(bands,bands[1:]):
                bl=foot.lerp(nose,a)
                br=floor.lerp(mid,a)
                tl=foot.lerp(nose,b)
                tr=floor.lerp(mid,b)
                panel([bl,br,tr,tl],shade(col,shade_a))
            # Tucked-in rim and a central mountain fold.
            root=V((end*12.36,.0,4.06))
            panel([nose,mid,root],shade('db9a62',shade_a))
            panel([root,peak.lerp(mid,.111),mid],shade('fff1d0',shade_a))
            panel([root,peak,peak.lerp(mid,.111)],shade('de6237',shade_a))
            panel([peak,root,(root.x,0.,2.36)],shade('d38246',shade_a))
        # A wonky red bakery seal on both sides of the paper.
        m.orb((0,5.14*side,3.645),(1.753,.287,1.682),'cc3e28',16,7,(-.252*side,0,0))
        m.orb((0,5.438*side,3.66),(.442,.138,.791),'ffda71',8,5,(-.252*side,.41,0))
    bag.done()


begin()
gull()
boat()
atelier.ASSETS=HERE
finish("gifts",save=False)
