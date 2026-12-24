"""The Windbell atelier. Centimetres, Z up, front is -Y.
Small mesh builders shared by the figures, architecture, plants and props.
Run through Blender's Python. No external assets or add-ons are needed.
"""
from math import sin, cos, pi, exp, sqrt, atan2, floor, ceil, radians, tan, copysign
from pathlib import Path
import random, bpy
from mathutils import Vector as V, Matrix, Euler, Quaternion
from collections import defaultdict

ART=Path(__file__).resolve().parent
ASSETS=ART.parent/'game/assets'
TAU=pi*2
X,Y,Z=V((1,0,0)), V((0,1,0)), V((0,0,1))
O=V((0,0,0))
def mix(a,b,t): return a+(b-a)*t
def clamp(v,a=0.,b=1.): return max(a,min(v,b))
def step(a,b,x):
    w=clamp((x-a)/(b-a))
    return w*w*(3-2*w)
def signpow(x,p): return copysign(abs(x)**p,x)
def rgb(c):
    if type(c)==str:
        c=c.lstrip('#')
        return tuple(int(c[i:i+2],16) for i in (0,2,4))
    return tuple(c[:3])
def pigment(c,d,w):
    return tuple(mix(a,b,clamp(w)) for a,b in zip(rgb(c),rgb(d)))
def shade(c,s): return tuple(clamp(a*s,0,255) for a in rgb(c))

def curve(points,res=3):
    """Interpolating Catmull-Rom through positions or any tuples."""
    d=([points[0]]+list(points)+[points[-1]])
    z=[]
    for i in range(1,len(d)-2):
        for j in range(res):
            t=j/res
            z.append(tuple(b+.5*t*((c-a)+t*((2*a-5*b+4*c-e)+t*(3*(b-c)+e-a))) for a,b,c,e in zip(*d[i-1:i+3])))
    return z+[tuple(points[-1])]

def begin():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system='METRIC'
    bpy.context.scene.render.fps=30
    random.seed(202608)
    return bpy.context.scene

def rig(name, specs):
    data=bpy.data.armatures.new(name)
    obj=bpy.data.objects.new(name,data)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    obj.show_in_front=True
    bpy.ops.object.mode_set(mode='EDIT')
    for bone,parent,point in specs:
        b=data.edit_bones.new(bone)
        b.head=V(point)*.01
        b.tail=b.head+Z*.05
        if parent: b.parent=data.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    data.display_type='STICK'
    obj.select_set(False)
    return obj

def finish(name, save=True, animations=False):
    out=ASSETS/(name+'.glb')
    out.parent.mkdir(exist_ok=True,parents=True)
    if save:
        dest=ART/(name+'.blend')
        dest.parent.mkdir(exist_ok=True,parents=True)
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(dest), compress=True)
    args=dict(filepath=str(out), export_format='GLB',export_yup=True, export_apply=False,
        export_texcoords=True, export_normals=True, export_materials='EXPORT',
        export_skins=True, export_def_bones=False, export_animations=animations,
        export_cameras=False, export_lights=False, export_extras=False)
    opts=bpy.ops.export_scene.gltf.get_rna_type().properties.keys()
    if 'export_vertex_color' in opts: args['export_vertex_color']='ACTIVE'
    if 'export_all_vertex_colors' in opts: args['export_all_vertex_colors']=True
    if 'export_colors' in opts: args['export_colors']=True
    # Blender 4.3 trims active colours to RGB for a node graph with
    # no opacity link. The fourth component here stores wind response,
    # pastry glaze or skylight, never transparency. Export its active
    # colour attribute directly and keep the .blend materials opaque.
    from array import array
    active=[]
    for ob in bpy.context.scene.objects:
        if ob.type!='MESH' or not ob.data.materials: continue
        color=ob.data.color_attributes.active_color
        if color is None: continue
        values=array('f',[0.])*(len(color.data)*4)
        color.data.foreach_get('color',values)
        if min(values[3::4],default=1.)>=.999: continue
        active.append((ob.data,ob.data.materials[0]))
    if active:
        white=bpy.data.materials.new('Painted')
        white.diffuse_color=(1.,1.,1.,1.)
        for geometry,_ in active: geometry.materials[0]=white
    try:
        bpy.ops.export_scene.gltf(**args)
    finally:
        for geometry,original in active: geometry.materials[0]=original
        if active: bpy.data.materials.remove(white)
    if active:
        import json
        raw=out.read_bytes()
        gltf=json.loads(raw[20:20+int.from_bytes(raw[12:16],"little")])
        rgba={m['name'] for m in gltf['meshes']
              if all('COLOR_0' in ps['attributes'] and
                     gltf['accessors'][ps['attributes']['COLOR_0']]['type']=='VEC4'
                     for ps in m['primitives'])}
        omitted=[m.name for m,_ in active if m.name not in rgba]
        if omitted: raise RuntimeError('Missing fourth colour component on '+str(omitted))
    print('Built',name, out.stat().st_size,'masked surfaces',len(active))

def paper(name,roughness=.9):
    if name in bpy.data.materials: return bpy.data.materials[name]
    mat=bpy.data.materials.new(name)
    mat.use_nodes=True
    nodes=mat.node_tree.nodes
    bsdf=nodes.get('Principled BSDF')
    vc=nodes.new('ShaderNodeVertexColor')
    vc.layer_name='Color'
    vc.location=(-480,220)
    mat.node_tree.links.new(vc.outputs[0], bsdf.inputs[0])
    bsdf.inputs['Roughness'].default_value=roughness
    return mat

class Model:
    def __init__(self,name='Island',material='Gouache',bone=''):
        self.name=name
        self.material=material
        self.bone=bone
        self.v=[]
        self.c=[]
        self.f=[]
        self.uv=[]
        self.w=[]
        self.matrix=Matrix.Identity(4)
        self.flag=1.0  # secondary shader mask in the vertex alpha channel
    def set(self,bone):
        self.bone=bone
        return self
    def paint(self,mask=1.0):
        self.flag=mask
        return self
    def transform(self,loc=None,rot=None,scale=None):
        self.matrix=Matrix.Identity(4)
        if loc is not None: self.matrix.translation=V(loc)
        if rot is not None:
            self.matrix=self.matrix @ (Euler(rot).to_matrix().to_4x4() if isinstance(rot,(tuple,list)) else rot.to_matrix().to_4x4())
        if scale is not None:
            if type(scale) in (float,int): scale=(scale,)*3
            self.matrix=self.matrix@Matrix.Diagonal((*scale,1))
        return self
    def pt(self,p,c,uv=(0.,0.),bone=None):
        idx=len(self.v)
        v=self.matrix@V(p)
        self.v.append(tuple(v*.01))
        if callable(c): c=c(v)
        self.c.append((*[x/255 for x in rgb(c)],self.flag))
        self.uv.append(uv)
        w=bone or self.bone
        if callable(w): w=w(v)
        self.w.append(w)
        return idx
    def face(self,*vertices):
        self.f.append(tuple(vertices))
    def bridge(self,lo,hi,closed=True,flip=False):
        if flip: lo,hi=hi,lo
        for i in range(len(lo) if closed else len(lo)-1):
            j=(i+1)%len(lo)
            self.face(lo[i],lo[j],hi[j],hi[i])
    def reverse_strip(self,a,b):
        """Unshared backs keep both sets of smooth normals valid on glTF export."""
        def clone(row):
            start=len(self.v)
            for field in (self.v,self.c,self.uv,self.w):
                field.extend([field[k] for k in row])
            return list(range(start,len(self.v)))
        self.bridge(clone(a),clone(b),False,True)
    def close(self,ring,rev=False):
        self.f.append(tuple(reversed(ring)) if rev else tuple(ring))
    def rings(self,rows,col,n=16,smooth=1,power=1,cap=True,warp=None,paint=None,uvwrap=False):
        """Rows are (z, rx, ry, x, y). Optional warp(v,t,k) and paint(v,t,k)."""
        d=[tuple(r)+(0,)*(5-len(r)) for r in rows]
        if smooth>1: d=curve(d,smooth)
        prev=None
        for j,(z,rx,ry,x,y) in enumerate(d):
            row=[]
            k=j/(len(d)-1)
            for i in range(n+int(uvwrap)):
                t=TAU*i/n
                v=V((x+max(.001,rx)*signpow(sin(t),power),y-max(.001,ry)*signpow(cos(t),power),z))
                if warp: v=warp(v,t,k)
                row.append(self.pt(v,paint(v,t,k) if paint else col,(i/n,k)))
            if prev is not None: self.bridge(prev,row,not uvwrap)
            elif cap: self.close(row,True)
            prev=row
        if cap: self.close(prev)
        return self
    def orb(self,p,r,c,n=12,m=7,rot=None,power=1.,grad=None,tilt=1):
        if type(r) in (float,int): r=(r,r,r)
        p=V(p)
        if type(rot) in (tuple,list): rot=Euler(rot).to_matrix()
        prev=None
        for j in range(m+1):
            a=(j/m-.5)*pi
            radius=max(.008,signpow(cos(a),tilt))
            row=[]
            for i in range(n):
                t=i*TAU/n
                v=V((r[0]*radius*signpow(sin(t),power),-r[1]*radius*signpow(cos(t),power),r[2]*signpow(sin(a),tilt)))
                if rot is not None: v=rot@v
                v+=p
                tone=grad(v,t,a) if grad else c
                row.append(self.pt(v,tone,(i/n,j/m)))
            if prev is not None: self.bridge(prev,row)
            else: self.close(row,True)
            prev=row
        self.close(prev)
        return self
    def tube(self,coords,width,c,n=8,res=1,axis=X,cap=True,loop=False,ratio=1.,paint=None):
        """Parallel-transport a sweep along a 3D spline. Width is radius or list of radii."""
        if type(width) in (int,float): width=[width]*len(coords)
        d=[(*p,*(r if type(r) in (tuple,list) else (r,r*ratio))) for p,r in zip(coords,width)]
        if res>1: d=curve(d,res)
        u=V(axis)
        prev=None
        for j,point in enumerate(d):
            p=V(point[:3])
            k=j/max(1,len(d)-1)
            ahead=V(d[(j+1)%len(d) if loop else min(j+1,len(d)-1)][:3])
            behind=V(d[(j-1)%len(d) if loop else max(j-1,0)][:3])
            direct=(ahead-behind).normalized()
            u-=u.dot(direct)*direct
            if u.length<.0001: u=direct.orthogonal()
            u.normalize()
            v=direct.cross(u)
            row=[]
            for i in range(n):
                t=i*TAU/n
                loc=p+u*(max(.001,point[3])*sin(t))-v*(max(.001,point[4])*cos(t))
                row.append(self.pt(loc,paint(loc,t,k) if paint else c,(i/n,k)))
            if prev is not None: self.bridge(prev,row)
            else:
                first=row
                if cap and not loop: self.close(row,True)
            prev=row
        if loop: self.bridge(prev,first)
        elif cap: self.close(prev)
        return self
    def line(self,a,b,w,c,n=8,**kw):
        return self.tube([a,b],w,c,n=n,**kw)
    def hoop(self,p,rad,width,col,n=24,m=6,u=X,v=Y,warp=None):
        if type(rad) in (int,float): rad=(rad,rad)
        ring=[]
        for i in range(n):
            t=TAU*i/n
            q=V(p)+u*(rad[0]*sin(t))-v*(rad[1]*cos(t))
            if warp: q=warp(q,t)
            ring.append(q)
        self.tube(ring,width,col,n=m,loop=True,axis=u.cross(v))
        return self
    def box(self,p,d,c,rot=None,edge=0,paint=None):
        p=V(p)
        f=V(d)*.5
        if type(rot) in (tuple,list): rot=Euler(rot).to_matrix()
        def place(a):
            q=V(a)
            return p+(rot@q if rot is not None else q)
        if edge>0:
            edge=min(edge,min(f)*.9)
            # A narrow bevel with flat face normals.
            def cut(sign,ix,j=0):
                return tuple(sign[i]*(f[i]-(0 if i==ix else edge)) for i in range(3))
            def put(pts,norm):
                pts=list(pts)
                if (V(pts[1])-V(pts[0])).cross(V(pts[2])-V(pts[0])).dot(norm)<0: pts.reverse()
                self.close([self.pt(place(a), paint(place(a),norm) if paint else c) for a in pts])
            for i in range(3):
                u=(i+1)%3; v=(i+2)%3
                for sign in (-1,1):
                    a=[0]*3; a[i]=sign
                    pts=[]
                    for h,k in [(-1,-1),(1,-1),(1,1),(-1,1)]:
                        b=a[:]; b[u]=h; b[v]=k
                        pts.append(cut(b,i))
                    put(pts,V(a))
                    for sign2 in (-1,1):
                        b=a[:]; b[u]=sign2
                        hi=b[:]; hi[v]=1
                        lo=b[:]; lo[v]=-1
                        put([cut(lo,i),cut(lo,u),cut(hi,u),cut(hi,i)],V(b).normalized())
                        if i==0:
                            for s in (lo,hi): put([cut(s,r) for r in range(3)],V(s).normalized())
        else:
            basis=(X,Y,Z)
            for i in range(3):
                for sign in (-1,1):
                    norm=basis[i]*sign
                    u=basis[(i+1)%3]; v=basis[(i+2)%3]*sign
                    row=[]
                    for h,k in ((0,0),(1,0),(1,1),(0,1)):
                        q=place((norm+u*(h*2-1)+v*(k*2-1))*f)
                        row.append(self.pt(q,paint(q,norm) if paint else c,(h,k)))
                    self.close(row)
        return self
    def cloth(self,rows,c,flip=False,reverse=False):
        """Ruled strip of rows in increasing U,V. Sharp independent back optional."""
        prev=None
        for j,positions in enumerate(rows):
            v=j/(len(rows)-1)
            row=[]
            for i,a in enumerate(positions):
                u=i/(len(positions)-1)
                row.append(self.pt(a,c(V(a),u,v) if callable(c) else c,(u,v)))
            if prev is not None: self.bridge(prev,row,closed=False,flip=flip)
            prev=row
        if reverse: self.cloth(rows,c,not flip,False)
        return self
    def strap(self,coords,width,c,axis=X,res=2,n=6,thick=.16,**kw):
        if type(width) in (int,float): width=[width]*len(coords)
        return self.tube(coords,[(v,thick) for v in width],c,n=n,res=res,axis=axis,**kw)
    def object(self,arm=None,relax=False):
        if not self.v: return None
        mesh=bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.v,[],self.f)
        mesh.update()
        mesh.polygons.foreach_set('use_smooth',[True]*len(mesh.polygons))
        color=mesh.color_attributes.new(name='Color',type='BYTE_COLOR',domain='POINT')
        color.data.foreach_set('color_srgb',[k for q in self.c for k in q])
        mesh.color_attributes.active_color=color
        uv=mesh.uv_layers.new(name='UVMap')
        uv.data.foreach_set('uv',[k for loop in mesh.loops for k in self.uv[loop.vertex_index]])
        mesh.materials.append(paper(self.material))
        obj=bpy.data.objects.new(self.name,mesh)
        bpy.context.collection.objects.link(obj)
        if arm:
            obj.parent=arm
            groups=defaultdict(lambda:defaultdict(list))
            for i,w in enumerate(self.w):
                if isinstance(w,str): w={w:1}
                for name,weight in w.items():
                    if weight>.0001: groups[name][round(weight,4)].append(i)
            for name,values in groups.items():
                group=obj.vertex_groups.new(name=name)
                for weight,idx in values.items(): group.add(idx,weight,'REPLACE')
            mod=obj.modifiers.new('Gesture','ARMATURE')
            mod.object=arm
        return obj
