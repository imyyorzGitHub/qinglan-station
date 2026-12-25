"""Index-only levels for the software renderer's terrain.

Triangulate the original survey. Keep every join, refine by the discrepancy
in world-space height, then check not only samples but also all crossings
of original and candidate edges. On each resulting polygon the vertical
difference is affine. Its largest absolute value is at a vertex.

Related reading: M. Garland & P. Heckbert, Fast Polygonal Approximation of
Terrains and Height Fields. https://www.cs.cmu.edu/~garland/scape/
"""
from pathlib import Path
import gzip
import numpy as np
from scipy.spatial import Delaunay

HOME=Path(__file__).resolve().parents[1]/'game/assets/nature'
N=241
CELL=40
W=CELL+1
DEPTH=-.154
TIERS=[.014,.048,.121,.278]
grid=np.indices((W,W),dtype=np.int32)
xy=grid[::-1].reshape(2,-1).T.copy()
x,z=xy.T
border=(x==0)|(z==0)|(x==CELL)|(z==CELL)
boundary=np.flatnonzero(border)

def match_diagonal(faces):
    # Cocircular points in a dense patch can yield either diagonal.
    # Restore the one used by floor_y for every full square.
    p=xy[faces]
    lo=p.min(axis=1)
    hi=p.max(axis=1)
    upper=lo[:,0]+W*lo[:,1]
    choose=(hi-lo==1).all(axis=1)&(faces==upper[:,None]).any(axis=1)&(faces==(upper+W+1)[:,None]).any(axis=1)
    own=np.flatnonzero(choose)
    if own.size:
        a,n=np.unique(upper[own],return_counts=True)
        complete=own[np.isin(upper[own],a[n==2])]
        v=upper[complete]
        first=(faces[complete]==(v+1)[:,None]).any(axis=1)
        low=v[first]
        high=v[~first]
        faces[complete[first]]=np.stack([low,low+1,low+W],axis=1)
        faces[complete[~first]]=np.stack([high+1,high+1+W,high+W],axis=1)

def edges(f):
    pairs=np.vstack([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]])
    return np.unique(np.sort(pairs,axis=1),axis=0).T

def edge_samples(f,h):
    a,b=edges(f)
    delta=xy[b]-xy[a]
    for axis,unit in ((delta[:,0],W),(delta[:,1],1),(delta.sum(axis=1),W-1)):
        gap=np.abs(axis)
        count=np.maximum(0,gap-1)
        if count.sum()==0:continue
        i=np.repeat(np.arange(count.size),count)
        last=np.cumsum(count)
        k=np.arange(len(i))+1-np.repeat(last-count,count)
        # Exclude the original lattice points, tested separately.
        split=(delta[i,1 if unit==W else 0]*k)%gap[i]!=0
        i=i[split]
        t=k[split]/gap[i]
        p=xy[a[i]]+delta[i]*t[:,None]
        old=h[a[i]]+(h[b[i]]-h[a[i]])*t
        floor=np.floor(p+1.e-8).astype(np.int32)
        pos=floor[:,0]+W*floor[:,1]
        if unit==W-1:pos+=1
        s=p[:,1 if unit!=1 else 0]-floor[:,1 if unit!=1 else 0]
        expected=h[pos]+(h[pos+unit]-h[pos])*s
        yield old,expected,pos,pos+unit

def discrepancy(now,base,tol):
    # Include the wet endpoint of every crossing, even when it is far
    # below the surface. A face can also have a corner on a dry bank.
    # Protect very shallow banks as well as the little watercourse.
    margin=np.minimum(1.,.279+1.54*np.abs(base))
    return np.abs(now-base)/(margin*tol)

def triangulate(h,eps,coarse):
    chosen=border.copy()
    chosen[coarse]=True
    chosen|=((x%10)==0)&((z%10)==0)&(h>DEPTH)
    for turn in range(38):
        subset=np.flatnonzero(chosen)
        tri=Delaunay(xy[subset])
        f=subset[tri.simplices].copy()
        active=np.flatnonzero(~chosen)
        loc=tri.find_simplex(xy[active])
        assert (loc>=0).all()
        transform=tri.transform[loc]
        v=np.einsum('nij,nj->ni',transform[:,:2],xy[active]-transform[:,2])
        p=h[f[loc]]
        value=p[:,2]+((p[:,:2]-p[:,2:])*v).sum(axis=1)
        err=discrepancy(value,h[active],eps)
        if len(active) and err.max()>1.000001:
            # At most one new sample per bad triangle this pass.
            wanted=np.zeros(len(f))
            np.maximum.at(wanted,loc,err)
            large=(err>1.000001)&(err==wanted[loc])
            chosen[active[large]]=True
            continue
        match_diagonal(f)
        worst=err.max(initial=0.)
        for q,height,i,j in edge_samples(f,h):
            score=discrepancy(q,height,eps)
            worst=max(worst,score.max(initial=0.))
            over=score>1.000001
            chosen[i[over]]=True
            chosen[j[over]]=True
        if worst>1.000001:
            assert chosen.sum()>len(subset),(worst,turn)
            continue
        # Tidal water is opaque. Only omit fully submerged faces, with
        # clearance for waves and the height error at the crossing.
        q=xy[f]
        d=q[:,1:]-q[:,:1]
        area=d[:,0,0]*d[:,1,1]-d[:,1,0]*d[:,0,1]
        assert area.min()>0 and area.sum()==2*CELL**2
        assert np.isin(boundary,f).all()
        visible=f[h[f].max(axis=1)>=DEPTH-eps]
        order=np.argsort((xy[visible].sum(axis=1)*[1,W]).sum(axis=1),kind='stable')
        if len(visible):
            return visible[order],subset,worst
        return f[:1],subset,worst
    raise RuntimeError("Terrain refinement did not converge")

def bake():
    survey=np.fromfile(HOME/'hills.field',dtype='<f4',count=N*N).reshape(N,N)
    out=[]
    sizes=[]
    checks=0
    stats=[]
    for b in range(0,N-1,CELL):
        for a in range(0,N-1,CELL):
            h=survey[b:b+W,a:a+W].astype(float).ravel()
            if h.max()<-.2:continue
            table=[]
            seed=[]
            error=[]
            for eps in reversed(TIERS):
                faces,seed,score=triangulate(h,eps,seed)
                table.insert(0,faces.ravel())
                error.insert(0,score)
            row=[len(ids)//3 for ids in table]
            print(a,b,row,'relative %.4f'%max(error),flush=True)
            sizes.append(row)
            stats.append(error)
            out.extend([a,b])
            for indices in table:
                out.append(len(indices))
                out.extend(indices)
            checks+=len(table)
    data=np.asarray([N,CELL,len(TIERS),len(sizes),*out],dtype='<i4')
    raw=data.tobytes()
    target=HOME/'contours.field'
    target.write_bytes(gzip.compress(raw,compresslevel=9,mtime=0))
    print('Tiles',len(sizes),'checks',checks,'original per tile',CELL**2*2)
    print('mean',np.mean(sizes,axis=0),'sum',np.sum(sizes,axis=0))
    print('worst fractions of allowance',np.max(stats,axis=0))
    print('indices',data.size,'packed',target.stat().st_size)
if __name__=='__main__':
    bake()
