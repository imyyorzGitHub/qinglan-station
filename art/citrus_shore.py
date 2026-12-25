"""The former family orchard, its cutting paths and two tidal shelves.
The same 20-cm survey drives boat clearance, landing, foliage and shoals.
"""
import numpy as np
from scipy.ndimage import gaussian_filter
from scipy.interpolate import CubicSpline
from scipy.spatial import cKDTree
from pathlib import Path

rng=np.random.default_rng(41285)
n=161
x,z=np.meshgrid(*(np.linspace(-16.,16.,n),)*2)
def waves(k):
    a=gaussian_filter(rng.standard_normal(x.shape),k)
    return a/a.std()
def soft(a,b,t):
    p=np.clip((t-a)/(b-a),0,1)
    return p*p*(3-2*p)
def oval(x0,z0,a,b=None):
    return np.hypot((x-x0)/a,(z-z0)/(b or a))
def rect(x0,z0,a,b):
    return np.maximum(abs(x-x0)-a,abs(z-z0)-b)
def mix(a,b,u):
    return a*(1.-u)+b*u
def track(points):
    t=[0]
    for a,b in zip(points,points[1:]): t.append(t[-1]+np.linalg.norm(np.subtract(b,a)))
    sampled=CubicSpline(t,points,axis=0)(np.arange(0,t[-1],.067))
    return cKDTree(sampled).query(np.stack([x,z],axis=2))[0]

long=waves(5.79)
mid=waves(2.9)
fine=waves(1.2)
off=.54*long+.18*mid+.048*fine
# A low crescent of sand to leeward, a ledge looking back towards town.
shore=10.48-np.hypot(x*.969,z*1.016)+off*.522
shore-=1.48*soft(.0,-9.,z)*soft(4.,.0,abs(x+5.))
shore+=1.32*soft(7.,10.,z)*soft(4.,.0,abs(x-2.))
shore+=.742*soft(-4.,-9.,z)*soft(4.,.0,abs(x-4.))
beach=np.minimum(.931,.098+.279*shore)
edge=soft(-.51,4.39,shore)
step=soft(-.74,3.51,shore)
garden=1.029*soft(1.351,.031,oval(-4.,1.4,5.6,7.4))
knoll=3.129*soft(1.32,.326,oval(3.46,5.77,8.45,8.71)+.036*long)
under=beach+step*(knoll+garden)+(.123*long+.038*mid+.021*fine)*step
# A bright band of shingle stays visible below the waterline.
y=np.where(shore<.4,.098+shore*(.279+.88*soft(-.05,-6.,shore)),under)
y+=.037*mid*soft(.9,-2.,shore)
# Salt pans, the summit and the end of the jetty are level.
landing=soft(2.55,.0,rect(-1.561,-8.709,1.11,.598))
salt=soft(2.39,-.03,rect(4.216,-4.71,2.077,1.819))
counter=soft(1.81,-.028,rect(3.318,5.32,2.61,2.27))
y=mix(y,.792+.016*fine,landing)
y=mix(y,.824+.008*fine,salt)
y=mix(y,3.874+.022*mid,counter)
orchard=soft(1.17,.49,oval(-4.72,1.46,3.83,4.468))
y=mix(y,1.832+.142*long+.03*mid,orchard)
path=track([(-1.54,-9.76),(-1.57,-7.19),(-.92,-5.61),(-1.167,-3.68),(-3.041,-2.406),(-4.15,-.527),(-4.92,1.841),(-3.47,3.6),(-1.46,3.887),(.14,3.38),(2.14,2.622),(3.363,3.044)])
spur=track([(-.93,-5.58),(.59,-4.73),(2.019,-4.28),(3.166,-4.872)])
path=np.minimum(path,spur)
branch=track([(-2.71,-2.59),(-1.426,-.656),(-1.86,.876),(-.568,2.56),(.478,3.36)])
road=np.maximum(soft(.98,.373,path-.046*fine-.071*mid),soft(.674,.186,branch-.079*mid)*.832)
y=mix(y,gaussian_filter(y,3.7),soft(1.7,.39,np.minimum(path,branch)))
y=gaussian_filter(y,.58)
# Blend the low beach into a crag along the northern rim.
rocks=soft(3.4,.0,shore)*soft(-3.,3.,z+.618*long)*soft(-.22,.134,y)
sand=soft(1.123,.529,y+.077*mid)*(1.-rocks)+salt*.871
ao=.964+.039*fine+.063*mid
# Shelter from the stall, fruit trees and the salt store. These are soft
# under-painting even when dynamic sun shadows are disabled.
for a,b,r,w in [(3.318,5.32,3.17,.421),(-5.7,-1.31,2.1,.37),(-3.219,1.42,1.83,.337),(-6.571,3.547,2.16,.39),(-1.32,6.08,2.32,.26),(4.728,-5.79,2.146,.34),(-1.557,-9.31,1.03,.379)]:
    ao-=w*soft(1.24,.036,oval(a,b,r))
ao*=1.-.073*rocks
keep=np.stack([road,sand,rocks,ao],2).clip(0,1)
dst=Path(__file__).resolve().parents[1]/'game/assets/nature/lemons.field'
with dst.open('wb') as fp:
    y.astype('<f4').tofile(fp)
    (255.*keep).round().astype('uint8').tofile(fp)
print('Height, road, sand, rock and underpainting:',dst.stat().st_size)
if __name__=='__main__':
    for i in range(22,141,6):
        print('%+3d '%round(z[i,i])+''.join(' ' if y[i,j]<-.31 else '~' if y[i,j]<.12 else '.' if road[i,j]>.5 else '#' if rocks[i,j]>.36 else ':' if sand[i,j]>.6 else str(max(0,int(y[i,j]))) for j in range(17,145,3)))
