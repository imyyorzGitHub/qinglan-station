"""Skylight painted on the moving costume, from the rest-pose meshes.

The paper colour stays intact. Alpha stores local ambient visibility and
the UVs give the moving paper a stable grain and an artist's shadow line.
Skip the floating pen marks when building the solid visibility surface.
"""
from math import cos, sin, sqrt
from mathutils import Vector
from mathutils.bvhtree import BVHTree

def shade(objects):
    solids=[p for p in objects if p and p.name not in ("Shadow","Ink","Accents","Features")]
    vertices=[]
    faces=[]
    for obj in solids:
        base=len(vertices)
        vertices.extend(v.co.copy() for v in obj.data.vertices)
        faces.extend(tuple(i+base for i in f.vertices) for f in obj.data.polygons)
    volume=BVHTree.FromPolygons(vertices,faces)
    directions=[]
    for i in range(93):
        h=(i+.5)*2./93.-1.
        r=sqrt(1.-h*h)
        directions.append(Vector((cos(i*2.3999632)*r,sin(i*2.3999632)*r,h)))
    for obj in solids:
        mesh=obj.data
        occlusion=[]
        for v in mesh.vertices:
            n=v.normal.copy()
            if n.length_squared<.0064:
                occlusion.append(.24)
                continue
            p=v.co+n*.00158
            total=0.
            for d in directions:
                w=d.dot(n)
                if w<.055: continue
                pt,_,_,gap=volume.ray_cast(p,d,.159)
                if pt is not None:
                    # Smooth, short-radius penumbra to avoid a dark halo
                    # on a sleeve when the arm moves away from the waist.
                    falloff=1/(1+473.*gap*gap)
                    total+=w*falloff
            occlusion.append(min(total/23.2,1.))
        neighbors=[set() for _ in mesh.vertices]
        for e in mesh.edges:
            a,b=e.vertices
            neighbors[a].add(b)
            neighbors[b].add(a)
        colors=mesh.color_attributes.active_color.data
        for j,q in enumerate(occlusion):
            links=neighbors[j]
            if links:
                q=q*.704+.296*sum(occlusion[k] for k in links)/len(links)
            colors[j].color_srgb[3]=max(.002,1-q)
        uv=mesh.uv_layers.active.data
        for pair in mesh.loops:
            x,y,z=mesh.vertices[pair.vertex_index].co
            uv[pair.index].uv=(.5+x+.377*y,.945-.53*z)
        mesh.update()
