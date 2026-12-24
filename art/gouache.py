# Shared Blender vertex-paint primitives. The command-line entry points
# each start a fresh scene and reuse the same batch handle for each mesh.
import bpy, math, random, os, sys, time
from pathlib import Path
from math import pi, sin, cos, sqrt, exp, floor
from mathutils import Vector, Matrix, Euler
from functools import lru_cache
from contextlib import contextmanager

root = Path(__file__).resolve().parents[1]
outdir = root/"game/assets/models"
outdir.mkdir(exist_ok=True,parents=True)
rng=random.Random(5484)
R=rng.uniform
pick=rng.choice
V=Vector
Z=V((0,0,1))
Y=V((0,1,0))
X=V((1,0,0))
tau=2*pi
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
scene=bpy.context.scene
scene.render.resolution_x=1600
scene.render.resolution_y=900
scene.render.resolution_percentage=100
scene.world=bpy.data.worlds.new('Sea haze')
scene.world.color=(0.37,0.66,0.93)
scene.view_settings.view_transform='Standard'
@lru_cache(None)
def rgb(c):
    if isinstance(c,str):
        s=c.strip('#')
        return tuple(int(s[i:i+2],16)/255 for i in (0,2,4))
    return tuple(c)
def shade(c,f):
    return tuple(min(max(0,b*f),1) for b in rgb(c))
def mix(a,b,k):
    k=max(0,min(1,k))
    return tuple(u+(v-u)*k for u,v in zip(rgb(a),rgb(b)))
def rot(axis,angle):
    return Matrix.Rotation(angle,3,axis)
@lru_cache(None)
def ring(n):
    return [(cos(i*tau/n),sin(i*tau/n)) for i in range(n)]
def tr(p):
    return Matrix.Translation(V(p))

# Shared palette with one attribute material for fast web drawing.
paint=bpy.data.materials.new("Gouache · Color")
paint.use_nodes=True
nodes=paint.node_tree.nodes
att=nodes.new('ShaderNodeVertexColor')
att.layer_name='Color'
att.location=(-260,330)
bsdf=nodes.get("Principled BSDF")
bsdf.inputs["Roughness"].default_value=.93
paint.node_tree.links.new(att.outputs['Color'],bsdf.inputs['Base Color'])
objects={}
class Batch:
    def __init__(self,name,coll,org=(0,0,0),parent=None):
        self.name=name;self.coll=coll;self.org=V(org);self.parent=parent
        self.pts=[];self.faces=[];self.colors=[];self.smooth=[]
        self.frame=Matrix.Identity(4)
    def add(self,points,faces,col,smooth=False):
        start=len(self.pts)
        frame=self.frame
        self.pts.extend([tuple(frame @ V(p)) for p in points])
        self.faces.extend([tuple(start+i for i in f) for f in faces])
        if type(col)==list:
            self.colors.extend(col)
        else:
            self.colors.extend([col]*len(points))
        self.smooth.extend([smooth]*len(faces))
    def finish(self):
        if not self.pts:return
        mesh=bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.pts,[],self.faces)
        mesh.update()
        ca=mesh.color_attributes.new(name="Color",type="BYTE_COLOR",domain="POINT")
        ca.data.foreach_set('color_srgb',[x for c in self.colors for x in (*rgb(c),1.0)])
        mesh.color_attributes.active_color=ca
        mesh.polygons.foreach_set('use_smooth',self.smooth)
        obj=bpy.data.objects.new(self.name,mesh)
        mesh.materials.append(paint)
        obj.location=self.org
        if self.parent:obj.parent=objects[self.parent]
        self.coll.objects.link(obj)
        objects[self.name]=obj
def collection(name):
    c=bpy.data.collections.new(name)
    scene.collection.children.link(c)
    return c
B=Batch.__new__(Batch)
def start(name,coll,org=(0,0,0),parent=None):
    Batch.__init__(B,name,coll,org,parent)
    return B
@contextmanager
def local(pos=(0,0,0),a=0,axis='Z',scale=None):
    prev=B.frame.copy()
    B.frame=prev@tr(pos)@rot(axis,a).to_4x4()
    if scale:B.frame=B.frame@Matrix.Diagonal((*scale,1))
    yield
    B.frame=prev

def block(p,d,c,angles=None):
    w,l,h=[v/2 for v in d]
    pts=[(-w,-l,-h),(w,-l,-h),(w,l,-h),(-w,l,-h),(-w,-l,h),(w,-l,h),(w,l,h),(-w,l,h)]
    a=Euler(angles).to_matrix() if angles is not None else None
    q=V(p)
    B.add([q+(a@V(v) if a else V(v)) for v in pts],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],c)

def beam(u,v,w,c,l=None):
    q=(V(v)-V(u))
    if q.length<.00001:return
    e=q.to_track_quat('Z','Y').to_euler()
    block((V(u)+V(v))/2,(w,l or w,q.length),c,e)
def tube(u,v,r,c,n=8,r2=None,smooth=False,caps=True):
    u=V(u); v=V(v);z=(v-u)
    if z.length<.00001:return
    z.normalize()
    x=z.cross(X if abs(z.x)<.9 else Y).normalized();y=z.cross(x)
    r2=r if r2==None else r2
    pts=[k+rad*(x*a+y*b) for k,rad in ((u,r),(v,r2)) for a,b in ring(n)]
    f=[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    if caps:f+=[tuple(reversed(range(n))),tuple(range(n,n*2))]
    B.add(pts,f,c,smooth)
def cord(points,rad,col,n=6):
    for i in range(len(points)-1):
        tube(points[i],points[i+1],rad,col,n)
def cyl(p,r,h,c,n=14,r2=None,smooth=False):
    x,y,z=p
    tube((x,y,z),(x,y,z+h),r,c,n,r2,smooth)
def disc(p,r,d,c,n=16):
    x,y,z=p
    tube((x,y,z),(x,y-d,z),r,c,n)
def lathe(p,profile,c,n=18,smooth=True,deform=None,caps=True):
    x,y,z=p
    pts=[];cols=[];f=[]
    for j,t in enumerate(profile):
        h,r=t[:2];s=t[2] if len(t)>2 else r
        dy=t[3] if len(t)>3 else 0
        dx=t[4] if len(t)>4 else 0
        for i,(a,b) in enumerate(ring(n)):
            v=V((r*a+dx,s*b+dy,h))
            if deform:v=deform(v,j,i)
            pts.append((x+v.x,y+v.y,z+v.z))
            cols.append(c[j] if isinstance(c,list) else c)
            if j:
                k=(j-1)*n+i;l=(j-1)*n+(i+1)%n
                f.append((k,l,l+n,k+n))
    if caps:f+=[tuple(reversed(range(n))),tuple(range((len(profile)-1)*n,len(profile)*n))]
    B.add(pts,f,cols,smooth)
def oval(p,sc,c,n=10,m=6,a=None,smooth=True):
    if type(sc) in [float,int]:sc=(sc,sc,sc)
    w,l,h=sc
    pts=[];f=[];cols=[]
    mat=Euler(a).to_matrix() if a else None
    q=V(p)
    for j in range(1,m):
        b=pi*(j/m-.5)
        for i,(u,v) in enumerate(ring(n)):
            vec=V((w*cos(b)*u,l*cos(b)*v,h*sin(b)))
            pts.append(q+(mat@vec if mat else vec))
            if isinstance(c,list):cols.append(mix(*c[:2],(sin(b)+1)*.5))
            if j>1:
                k=(j-2)*n+i;t=(j-2)*n+(i+1)%n
                f.append((k,t,t+n,k+n))
    k=len(pts)
    top=mat@Z*h if mat else Z*h
    pts.extend([q-top,q+top])
    if isinstance(c,list):cols.extend(c[:2])
    for i in range(n):
        f.extend([(k,(i+1)%n,i),(k+1,k-n+i,k-n+(i+1)%n)])
    B.add(pts,f,cols or c,smooth)
def quad(a,b,c,d,col): B.add([a,b,c,d],[(0,1,2,3)],col)
def wedge(x,y,z,w,d,h,c):
    pts=[(x+a,y+b,z+k) for b in [-d/2,d/2] for a,k in [(-w/2,0),(w/2,0),(0,h)]]
    B.add(pts,[(0,1,2),(5,4,3),(0,2,5,3),(2,1,4,5),(1,0,3,4)],c)
def hoop(p,r,t,c,n=24,vertical=False):
    x,y,z=p
    pts=[(x+r*a,y,z+r*b) if vertical else (x+r*a,y+r*b,z) for a,b in ring(n)]
    cord(pts+[pts[0]],t,c)
def cutstone(p,d,c,k=.17):
    x,y,z=p;w,l,h=[v*.5 for v in d]
    t=[(-w,-l*(1-k)),(-w*(1-k),-l),(w*(1-k),-l),(w,-l*(1-k)),(w,l*(1-k)),(w*(1-k),l),(-w*(1-k),l),(-w,l*(1-k))]
    pts=[(x+a,y+b,z+q) for q in (-h,h) for a,b in t]
    B.add(pts,[tuple(reversed(range(8))),tuple(range(8,16))]+[(i,(i+1)%8,(i+1)%8+8,i+8)for i in range(8)],c)

WOOD="96532e"; PLANK="ba7545"; DARK="643c2d"; INK="333545";DEEP="243746"
WHITE="fff2cc";STONE="d9b78b";CHALK="ffedbd";GLASS="34667a";GOLD="f6b84e"
RED="d53a24";TILE="db572e";TILT="9b3c28";TEAL="187277";BLUE="27868b";GREEN="42774a"

def export_glb(name):
    opts=dict(filepath=str(outdir/(name+'.glb')),export_format='GLB',use_selection=True,
              export_materials='EXPORT',export_normals=True,export_yup=True,export_texcoords=False,
              export_animations=False,export_cameras=False,export_lights=False)
    props=bpy.ops.export_scene.gltf.get_rna_type().properties
    if 'export_vertex_color' in props:opts['export_vertex_color']='ACTIVE'
    if 'export_all_vertex_colors' in props:opts['export_all_vertex_colors']=True
    if 'export_colors' in props:opts['export_colors']=True
    bpy.ops.export_scene.gltf(**opts)

