"""Bake the shared 96m x 96m heightfield and surface weights.
The water, paths, camera, movement, jump tests and vegetation read the same survey.
Run with system python (NumPy and SciPy), apart from Blender.
"""
import numpy as np
from scipy.ndimage import gaussian_filter
from scipy.interpolate import CubicSpline
from pathlib import Path
from scipy.spatial import cKDTree
import track

rng=np.random.default_rng(19375)
n=241
x,z=np.meshgrid(*(np.linspace(-48.,48.,n),)*2)
def noise(m):
    d=gaussian_filter(rng.standard_normal(x.shape),m)
    return d/d.std()
def near(ax,az,rx,rz=None): return np.sqrt(((x-ax)/rx)**2+((z-az)/(rz or rx))**2)
def box(ax,az,rx,rz):
    return np.sqrt(np.maximum(0,abs(x-ax)-rx)**2+np.maximum(0,abs(z-az)-rz)**2)
def soft(a,b,p):
    t=np.clip((p-a)/(b-a),0,1)
    return (3-2*t)*t*t
def blend(a,b,w): return a+(b-a)*w
def hill(ax,az,rx,rz,h): return h*np.exp(-near(ax,az,rx,rz)**2)
def terrace(ax,az,rx,rz,h,w):
    global y
    y=blend(y,h,soft(w,.25,box(ax,az,rx,rz)))
def trail(pts,half):
    # Smooth line through hand-placed landmarks.
    length=np.cumsum([0.]+[np.linalg.norm(np.subtract(p,q)) for p,q in zip(pts,pts[1:])])
    curve=CubicSpline(length,pts)(np.linspace(0,length[-1],int(length[-1]*2.7)+2))
    d=np.minimum.reduce([near(px,pz,1.) for px,pz in curve])
    return d-half
cove=noise(8.2)
crags=noise(2.8)
rough=noise(1.13)
# A broad sunlit bowl, a high ridge to the north and two embracing headlands.
r=np.minimum.reduce([near(0.,-1.1,39.,32.), near(25.,15.,9.7,13.3),near(-27.5,9.,9.86,17.8),near(-.5,-27,19.,11.4)])
shore=r+cove*.024+crags*.009
bay=soft(25.,14.,abs(x))*soft(12.,24.,z)
shore+=bay*(.024+.015*np.cos(x*.36))
edge=soft(1.065,.839,shore)
beach=soft(17.,23.,z)*soft(22.,14.,abs(x))+.77*soft(.14,.02,abs(shore-.992))
y=2.18+(.09*crags+.24*cove+.036*rough)*(.3+.85*soft(9,27,near(0,0,1)))
y+=hill(-20,-17,14,16,3.57)+hill(6,-23,13,10,4.72)+hill(27,13,9,9,3.8)
y+=hill(-29,7,10,9,1.7)+hill(-13,3,13,9,1.1)+hill(24,-13,13,9,2.39)
y+=hill(-1,-33,29,6,1.7)+hill(-29,-17,7,9,1.6)
y-=1.52*soft(5.,26.,z)*soft(25.,10.,abs(x))
y=blend(-.45-(shore-.97)*1.59,y,edge)
y=blend(y,np.maximum(-1.52,.46-.157*(z-23.65)+.12*cove),np.minimum(1,bay))
y-=soft(1.09,1.38,shore)*2.5
# Turn the roads around level yards so the mill, village and canopies sit firmly.
terrace(-4.23,-3.53,5.01,5.27,2.13,4.3) # bakery
terrace(1.53,3.76,5.81,3.18,2.13,5.5)
terrace(13.7,-3.6,3.57,3.55,2.63,4.4)
terrace(17.4,6.4,4.,2.81,2.76,4.7)
terrace(6.56,-18.55,3.86,4.12,6.06,7.3)
terrace(-21.9,-10.1,4.,3.53,4.47,5.6)
terrace(-21.,-19.,5.72,2.9,5.85,3.44)
terrace(-17.,2.46,6.52,5.19,3.16,5.85)
terrace(25.31,14.51,3.15,3.89,4.34,5.23)
terrace(3.2,20.45,2.37,2.9,1.09,4.99)
terrace(9.86,17.27,2.45,2.6,1.21,3.02)
terrace(-8.5,14.51,3.33,2.93,1.4,4.62)
terrace(-27.92,10.1,2.62,3.34,3.83,3.52)
terrace(26.74,-9.77,3.71,3.1,4.11,3.4)
terrace(-6.22,-21.,3.56,2.88,4.95,3.66)
terrace(-8.06,7.43,3.,2.51,2.17,3.6)
terrace(-4.12,-3.6,5.6,5.33,2.13,3.45)
terrace(-16.58,-5.6,2.02,.87,3.95,2.13)
# Depression for the old mill race, from the intake down to the duck pool.
pond=near(-17.,7.51,3.32,2.73)
channel=abs(x-(-16.55+.14*np.sin(.63*z)))
cut=np.minimum.reduce([np.maximum(channel-.89,np.maximum(-17.04-z,z-7.58)),(pond-1.)*2.36])
stream_top=np.interp(z,[-22,-17.2,-15,-12,-8,-4,-1.7,0.,4.,10.],[5.75,5.70,5.3,4.6,4.16,3.5,3.15,3.11,3.11,3.11])
y=blend(y,stream_top-.34-.06*rough,soft(.52,-.18,cut))
# Match both banks to the water level so the race never perches above
# the valley when the pond fills. Fade the minimum height into the path.
rim=stream_top+.122-.57*soft(.425,-.182,cut)-3.44*soft(.553,2.89,cut)+.016*rough
y=blend(y,np.maximum(y,rim),soft(2.91,1.1,cut))
# The tram follows a gentle grade cut into the clifftop. Outside the cut,
# its girder spans stand on brick abutments in the sea.
line=np.array(track.track)
tree=cKDTree(line[:,[1,3]])
distance,index=tree.query(np.stack((x,z),axis=-1))
level=line[index][:,:,2]
for i in track.markers:
    tx,ty,tz,angle=track.pose(i)
    u=(x-tx)*np.cos(angle)-(z-tz)*np.sin(angle)
    v=(z-tz)*np.cos(angle)+(x-tx)*np.sin(angle)
    width=2.19 if i!=track.markers[1] else 3.19
    margin=np.hypot(np.maximum(0.,abs(u)-4.07),np.maximum(0.,abs(v-2.31)-width))
    y=blend(y,ty+.493,soft(2.39,.11,margin))
y=blend(y,np.minimum(level-.192,y),soft(1.82,1.01,distance))
track.write()
# Broad curving tracks, with breaks where the shore takes over.
P=[
  trail([(-21.21,-2.66),(-24.92,-2.54),(-28.66,-1.42)],.78),
  trail([(1.78,-13.3),(.94,-16.04),(-.86,-19.03),(1.51,-22.24),(2.19,-25.79)],.88),
  trail([(24.27,16.71),(27.78,17.61),(28.67,15.23),(29.2,12.47)],.71),
  box(29.,12.47,.91,3.61),box(-28.47,-1.42,.94,3.66),box(2.24,-25.55,4.96,1.43),
  trail([(-7.32,1.28),(-4.96,1.46),(-.6,2.36),(3.3,3.56),(4.95,8.57),(3.26,15.6),(3.21,22.9)],1.49),
  trail([(-4.58,-1.44),(-4.35,1.09),(-2.52,3.4),(1.24,4.66),(8.3,3.56),(12.54,1.29),(15.77,1.18),(21.53,3.43),(22.86,8.04),(24.86,15.91)],1.19),
  trail([(-23.1,-6.19),(-19.97,-5.3),(-16.47,-5.6),(-12.82,-4.32),(-11.48,.53),(-8.33,2.55),(-4.88,2.52)],1.04),
  trail([(-12.72,-4.11),(-12.25,-9.79),(-13.6,-13.3),(-15.01,-18.5),(-19.05,-20.)],.94),
  trail([(-15.62,-16.31),(-11.,-15.),(-6.05,-15.73),(1.06,-14.09),(5.86,-14.89),(9.5,-15.4),(16.86,-12.65),(21.16,-8.94),(26.,-5.56)],.78),
  trail([(2.01,3.39),(3.56,-1.85),(3.66,-5.54),(1.85,-10.27),(3.05,-13.65),(6.85,-15.31),(6.82,-19.1)],1.08),
  trail([(-21.22,-6.01),(-22.79,-1.73),(-21.,2.01),(-17.1,2.36),(-12.47,2.2),(-10.61,3.29),(-12.71,6.76),(-17.61,10.8),(-24.79,11.09),(-28.67,13.54)],.72),
  trail([(-10.65,3.55),(-4.72,7.),(-3.7,10.1),(-6.55,13.),(-5.74,17.53),(-1.59,18.58),(3.46,18.83),(7.61,19.85),(11.92,20.61)],.82),
  trail([(4.68,9.5),(8.9,10.57),(14.54,10.84),(16.62,14.26),(14.51,17.56),(14.9,20.04),(20.41,19.86),(24.7,17.27)],.87),
  trail([(21.44,4.62),(24.31,2.74),(24.36,-1.95),(26.21,-5.93)],.68),
  near(1.54,3.3,1.)-3.65, box(-4.39,-1.27,4.,2.04)-.61,
  box(3.4,20.35,1.7,1.91)-.32,near(-19.91,-5.7,1)-1.57,
  near(4.87,-15,1)-1.68, near(15.61,1.72,1)-2.11,near(24.27,16.81,1)-1.5
]
d=np.minimum.reduce(P)
road=soft(.71,-.58,d+.21*crags+.14*rough)*soft(.09,.59,cut)
sand=np.maximum(soft(.963,1.,shore),np.clip(beach,0,1))*soft(2.9,1.24,y)
sand=np.maximum(sand,soft(.3,-.15,cut)*.41)
gx,gz=np.gradient(y,.4)
rock=np.maximum(soft(.44,1.17,np.sqrt(gx*gx+gz*gz)),soft(.87,.979,shore)*soft(.43,1.51,y))
rock*=1.-sand*.54
rock=np.maximum(rock,soft(.45,-.16,cut)*.67)
surface=1.-.058*abs(crags)-.039*abs(rough)-.13*soft(.51,1,rock)
for ax,az,rx,rz in [(-4.25,-5.51,4.4,3.14),(-21.94,-10.28,3.26,3.17),(6.63,-18.82,2.91,2.92),(25.31,14.51,2.01,1.99),(13.7,-3.6,3.08,2.66),(17.4,6.4,3.15,2.45),(-8.51,14.51,3.03,2.39),(9.86,17.27,2.21,2.32),(-6.22,-21,2.71,2.88),(-27.92,10.1,2.67,2.69),(26.74,-9.77,3.12,2.62)]:
    surface*=1.-.33*soft(1.6,-.33,box(ax,az,rx,rz))
dst=Path(__file__).resolve().parents[1]/'game/assets/nature/hills.field'
dst.parent.mkdir(exist_ok=True,parents=True)
with open(dst,'wb') as fp:
    y.astype('<f4').tofile(fp)
    np.stack([road,sand,rock,surface],2).clip(0,1).__mul__(255.).round().astype('uint8').tofile(fp)
print('height/road/sand/rock/AO',dst.stat().st_size,'bytes')
if __name__=='__main__':
    for i in range(32,197,5):
        print('%+3d '%round(z[i,i])+''.join('~' if y[i,j]<.15 else '>' if cut[i,j]<0 else '.' if road[i,j]>.41 else '#' if rock[i,j]>.31 else ':' if sand[i,j]>.4 else str(int(y[i,j])) for j in range(22,219,3)))

