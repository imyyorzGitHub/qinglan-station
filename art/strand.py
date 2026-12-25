"""Contoured bob for the child. Blender coordinates are in centimetres."""
from atelier import *

def guides(o,m):
    """Fine ends are full skinned volumes, with their own drag on turns."""
    m.set('Locks')
    def w(pts,widths,tone,r=.61,axis=X):
        start=len(m.v)
        n=6 if max(widths)>.325 else 4
        m.tube(pts,widths,tone,n=n,res=4,axis=axis,ratio=r,
               paint=lambda p,t,k:pigment(tone,o.hair_dark,.54*step(.59,1.,k)))
        if n>4:
            for idx in range(start,len(m.v)):o.brush[idx]=m.uv[idx]
    near=pigment(o.hair,o.hair_lit,.31)
    dark=pigment(o.hair_dark,'2d1b20',.6)
    # A deliberate parting on one side with one stray arc over the brow.
    w([(3.7,-12.2,150.31),(2.96,-14.97,146.41),(2.18,-15.31,144.34),
       (-.19,-15.28,141.63),(-.69,-14.46,139.85),(-.42,-14.25,138.69)],
      [.18,.49,.46,.382,.213,.009],o.hair)
    w([(5.,-12.36,149.26),(5.66,-14.21,146.62),(4.52,-14.66,143.8),
       (4.77,-14.08,141.86),(6.16,-13.55,140.49),(6.91,-13.32,139.61)],
      [.21,.72,.51,.382,.121,.012],near)
    w([(-2.42,-14.67,146.39),(-5.81,-14.63,144.86),(-7.77,-13.26,142.87),
       (-8.01,-13.11,141.16),(-7.25,-12.89,139.8)],
      [.21,.44,.34,.184,.014],dark,.73)
    w([(-4.23,-14.59,146.31),(-6.95,-14.8,144.52),(-10.99,-12.01,142.69),
       (-11.51,-11.23,140.18),(-11.27,-11.36,137.72)],
      [.08,.234,.191,.116,.013],dark)
    # Curls at the ear: one drifts in front of the face, one goes behind.
    for side in [-1,1]:
        m.set('Locks')
        def curl(pts,widths,c,axis=X,r=.65):
            w([(s*side,y,z) for s,y,z in pts],widths,c,r,axis)
        curl([(13.47,-7.94,140.69),(12.03,-10.47,138.1),(11.24,-10.61,135.87),
              (11.52,-10.2,133.79),(12.71,-9.24,132.4+.433*side)],
             [.34,.45,.309,.162,.009],dark)
        curl([(13.97,-7.17,139.46),(15.28,-6.12,136.26),(14.7,-6.73,133.8),
              (13.87,-6.83,131.25),(14.32,-6.7,129.36),(15.1,-6.28,128.79)],
             [.26,.45,.26,.19,.089,.012],near)
        curl([(14.77,-4.64,143.47),(16.58,-3.67,140.51),(17.39,-3.72,137.26),
              (16.81,-3.57,135.26),(16.16,-3.69,134.49)],
             [.351,.419,.338,.161,.009],dark,Y,.47)
        m.set('Bob')
        u=.9*side
        curl([(14.23,1.78,135.83),(16.4,1.72,131.1),(15.44,.04,126.58),
              (16.69,-1.33,123.66),(18.1,-1.22,122.5),(19.48,-.17,122.84+u)],
             [.26,.615,.536,.38,.219,.011],o.hair_dark,Y)
        curl([(16.491,3.26,130.13),(18.864,2.282,126.56),(19.33,.742,122.37),
              (18.12,.284,120.61),(16.666,.218,119.72-u),(15.073,.72,119.48-u)],
             [.11,.304,.292,.243,.156,.009],o.hair,X,.928)
        curl([(17.521,4.642,129.2),(19.46,5.46,124.26),(19.762,6.24,120.96+u),
              (18.486,7.79,119.361+u),(16.937,8.739,119.016+u)],
             [.047,.388,.35,.17,.011],o.hair_dark,Y)
        curl([(16.669,5.17,131.04),(19.34,7.17,127.58),(20.151,8.465,124.484),
              (21.14,7.657,122.51),(23.217,5.379,122.31-u)],
             [.21,.578,.833,.513,.016],o.hair,Y)
        curl([(13.41,12.44,128.08),(14.89,16.13,123.62),(14.44,16.26,119.49),
              (12.05,16.81,118.117+u),(10.26,15.44,117.81+u)],
             [.127,.745,.451,.201,.009],dark,X)
        curl([(6.479,18.16,132.62),(10.69,18.369,128.17),(11.649,19.041,123.171),
              (11.157,18.259,119.637),(12.822,15.88,118.13+u)],
             [.361,.755,.692,.31,.009],o.hair,X)

def chart(o,objects):
    """A short brush stroke follows a lock around its bends. Split the wrap
    per face corner to keep the painted lines on the same combed path."""
    mesh=objects[o.meshes.index(o.hairmesh)].data
    uv=mesh.uv_layers.new(name='Parting',do_init=False)
    for poly in mesh.polygons:
        if len(poly.vertices)!=4:continue
        base=o.brush.get(poly.vertices[0])
        if base is None:continue
        cut=any(o.brush.get(v,(0.,.0))[0]>.74 for v in poly.vertices)
        for loop in poly.loop_indices:
            u,t=o.brush[mesh.loops[loop].vertex_index]
            if cut and u<.19:u+=1.
            uv.data[loop].uv=(.03+.94*u,1.-(.057+t*.88))
    mesh.uv_layers.active_index=0
    mesh.update()
