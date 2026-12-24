"""Shared railway survey. Metres and y-up, the positive offset is inland.
Used by terrain authoring, the Blender trestle and the runtime path follower.
"""
from bisect import bisect_right
import math
import struct
from pathlib import Path
from functools import lru_cache
# Rail height. Stations have straight, level approaches and exits.
W,N,E=4.49,6.76,4.73
points=[
 (-31.42,W,3.84),(-31.42,W,-1.42),(-31.42,W,-6.81),(-31.42,4.56,-9.01),
 (-32.71,4.92,-13.92),(-36.6,5.32,-19.64),(-37.02,5.44,-24.92),
 (-34.41,5.65,-29.34),(-29.54,5.87,-31.43),(-23.07,6.12,-31.07),
 (-13.49,6.61,-28.84),(-7.39,N,-28.53),(-3.21,N,-28.53),
 (2.19,N,-28.53),(7.59,N,-28.53),(10.84,6.688,-28.53),
 (17.42,6.27,-29.41),(23.29,6.02,-31.68),(29.31,5.71,-31.93),
 (34.6,5.36,-29.05),(38.16,4.99,-23.6),(38.23,4.73,-16.63),
 (34.64,4.5,-11.2),(33.46,4.42,-6.13),(33.83,4.48,-.14),
 (32.16,4.69,5.18),(31.81,E,7.08),(31.81,E,12.47),(31.81,E,17.74)]
stops=(1,13,27)
def length(d): return math.sqrt(sum(q*q for q in d))
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def lerp(a,b,u): return tuple((y-x)*u+x for x,y in zip(a,b))
def norm(v):
    m=max(length(v),.00001)
    return tuple(x/m for x in v)
def speed(i):
    p=points[min(len(points)-1,i+1)]
    q=points[max(0,i-1)]
    d=list(norm(sub(p,q)))
    if i in (0,1,2,12,13,14,26,27,28): d[1]=.0
    if i in (0,1,2,26,27,28): d[0]=.0
    if i in (12,13,14): d[2]=.0
    return norm(d)
def curve(i,t):
    a,b=points[i:i+2]
    s=length(sub(a,b))
    return tuple(x+(y-x)*t*t*(3-2*t)+s*t*(1-t)*(u*(1-t)-v*t) for x,y,u,v in zip(a,b,speed(i),speed(i+1)))
@lru_cache(None)
def survey():
    track=[(0.,*points[0])]
    markers=[]
    for i in range(len(points)-1):
        a,b=points[i:i+2]
        n=math.ceil(length(sub(a,b))/.206)
        for step in range(n):
            p=curve(i,(step+1)/n)
            ll=track[-1][0]+length(sub(p,track[-1][1:]))
            track.append((ll,*p))
        if i+1 in stops: markers.append(ll)
    return [row[0] for row in track],track,markers
lengths,track,markers=survey()
total=lengths[-1]
def at(s):
    n=min(max(1,bisect_right(lengths,s)),len(track)-1)
    return lerp(track[n-1][1:],track[n][1:],(s-lengths[n-1])/(lengths[n]-lengths[n-1]))
def pose(s):
    x,y,z=at(s)
    a,b,c=sub(at(s+.035),at(s-.035))
    return x,y,z,math.atan2(-c,a)
def write():
    dest=Path(__file__).resolve().parents[1]/'game/assets/town/mountain.field'
    dest.parent.mkdir(parents=True,exist_ok=True)
    with dest.open('wb') as out:
        out.write(struct.pack('<fff',*markers))
        for row in track:
            out.write(struct.pack('<ffff',*row))
    print('Wind line %.2fm'%total,markers)
if __name__=='__main__': write()
