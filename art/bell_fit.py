"""Fit the removable eye and find the first impact, using the actual meshes.
Run on art/props/things.blend. Dimensions here, as in windbell.gd, are metres.
"""
from math import degrees, sin, pi, hypot
import bpy
from mathutils.bvhtree import BVHTree
from mathutils import Matrix as M, Vector as V

def parts(name,test=lambda h:True):
    obj=bpy.data.objects[name]
    p=[obj.matrix_world @ v.co for v in obj.data.vertices]
    f=[list(f.vertices) for f in obj.data.polygons if test(sum(p[i].z for i in f.vertices)/len(f.vertices))]
    ids=sorted({i for face in f for i in face})
    remap={v:i for i,v in enumerate(ids)}
    return [p[i] for i in ids],[[remap[i] for i in face] for face in f]

wall=BVHTree.FromPolygons(*parts('Bell_Brass'))
eye=parts('Clapper_Brass',lambda z:z>-.11)
disc=parts('Clapper_Brass',lambda z:z<-.12)
shaft=parts('Clapper_Frame')
limit=.59568
def touch(part,theta=0.,x=0.,y=-.304,z=0.):
    pts,faces=part
    m=M.Rotation(-theta,3,'Y')
    at=V((x,-z,y))
    return bool(wall.overlap(BVHTree.FromPolygons([m@p+at for p in pts],faces)))

def step(a,b,x):
    q=min(max((x-a)/(b-a),0.),1.)
    return q*q*(3.-2.*q)
def mix(a,b,u):
    return a+(b-a)*u
def lift(origin,angle,u):
    a,b,c=origin
    x=mix(a,0.,step(0.,.647,u))
    z=mix(c,.066,step(0.,.647,u))
    y=mix(b,-.274,step(.112,.692,u))
    z=mix(z,0.,step(.628,.928,u))
    y=mix(y,-.304,step(.869,1.,u))
    y=min(y,mix(-.272,-.516,step(.079,.161,hypot(x,z))))
    turn=step(0.,.63,u)
    return angle*(1.-turn)+.046*sin(turn*2.*pi),x,y,z

for s in (-1,1):
    a,b=0.,.814
    assert not touch(disc,a) and touch(disc,b*s)
    for _ in range(18):
        c=(a+b)*.5
        if touch(disc,s*c):b=c
        else:a=c
    print('Contact',s,round(a,8),round(degrees(a),4))
    assert abs(limit-a)<.00002

for j,part in enumerate([eye,shaft,disc]):
    bad=[i for i in range(-32,33) if touch(part,limit*i/32.)]
    assert not bad,('Swing',j,bad)
    for p in [(-.346,-.706,.103),(.428,-.516,.071),(-.409,-.516,.071),(.059,-.304,.071)]:
        for angle in [-.114,.018]:
            bad=[i for i in range(51) if touch(part,*lift(p,angle,i/50.))]
            assert not bad,('Mount',j,p,angle,bad)
print('Fit verified at 65 angles and along eight lift paths')
