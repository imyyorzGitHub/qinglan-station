// One continuous, walkable island. The pathfinder, stage placement and
// painted ground query the same height function, including the pier.
const pier={x:3.2,z:17.18,scale:.89};
const orchard=[[6.6,-1.9,1.01],[9.81,-3.4,.942],[10.6,.02,.91]];
const beach=[[6.9,10.47],[8.7,8.76],[10.81,10.12],[13.42,8.65],[16.05,9.64],
             [-1.13,10.83],[-4.18,9.69],[-7.5,10.044],[-10.713,10.661]];
const lifts=[[-10.214,1.92,7.83],[2.86,-8.8,8.23],[13.7,1.68,6.4]];
const envelopes=[[-5.94,-5.61,7.56],[-1.703,-5.34,4.87],[7.77,-12.17,7.1]];
const streets=[
    [-17.1,1.34,15,1.47,1.16],[-8.85,.76,.34,-.138,1.406],
    [.06,1.147,3.16,5.198,1.39],[3.16,5.198,3.2,12.,1.33],
    [-16.,-5.6,-14.26,1.22,1.245],[-16.,-5.61,-11.09,-2.18,.966],
    [-11.18,-2.34,-10.,1.85,.896],[2.17,1.28,2.88,-10.2,.945],
    [2.88,-10.2,6.56,-13.82,.82],[3.4,-6.2,13.6,-6.,.81],
    [2.95,5.54,11.82,3.56,.84],[2.95,5.54,-6.423,5.15,.875],
    [12.66,-5.87,14.2,1.7,.741],[-11.817,1.62,-6.423,5.15,.77],
    [-6.84,1.824,-6.423,5.15,.744]
];
function coast(x,z){
    const xx=abs(x)-(20.16+sin(z*.5)*.69);
    const zz=max(-z-21.67,z-11.66+.68*sin(x*.719)-.414*sin(x*1.23));
    const dx=xx+5,dz=zz+5;
    return (dx<=0||dz<=0?max(dx,dz):sqrt(dx*dx+dz*dz))-5;
}
function onDeck(x,z){
    return z>9.82&&z<=23.98&&abs(x-pier.x)<(z>19.1?2.48:1.174);
}
function groundHeight(x,z){
    const west=ramp(9.89,15.122,-x)*ramp(1.51,6.027,-z)*.612;
    const north=(2.25+.332*sin(x*.42))*ramp(5.67,14.36,-z)*ramp(-.5,4.105,x);
    const bank=1.14*ramp(13.71,18.91,x)*ramp(-3.49,4.28,-z);
    const sea=coast(x,z);
    const corner=ramp(19.72,22.4,-z)*.476;
    return west+north+bank+corner-.534*ramp(-2.016,.68,sea)-max(0,sea-.64)*1.172;
}
function heightAt(x,z){
    if(onDeck(x,z))return .052;
    return groundHeight(x,z);
}
function terrace(x,z){
    for(const a of awnings)if(abs(a[0]-x)<a[2]&&abs(a[1]-z)<a[3]){
        const g=groundHeight(a[0],a[1]);
        return g+a[4]+(1-abs(x-a[0])/a[2])*a[5];
    }
    return heightAt(x,z);
}
function pathField(x,z){
    let road=8;
    for(const seg of streets){
        const a=x-seg[0],b=z-seg[1],u=seg[2]-seg[0],v=seg[3]-seg[1];
        const t=clamp((a*u+b*v)/(u*u+v*v));
        const d=(a-u*t)*(a-u*t)+(b-v*t)*(b-v*t);
        if(d<21)road=min(road,sqrt(d)-seg[4]);
    }
    return road;
}
function squareGrid(r,key,front){
    const nx=front?32:r.low?48:90,nz=front?26:r.low?40:72,total=(nx+1)*(nz+1);
    const data=new ArrayBuffer(total*20),f=new Float32Array(data),u=new Uint8Array(data);
    const idx=new Uint16Array(nx*nz*6);
    for(let b=0;b<=nz;b++)for(let a=0;a<=nx;a++){
        const k=b*(nx+1)+a,x=46*a/nx-23,z=39*b/nz-24;
        f[5*k]=x;f[5*k+1]=groundHeight(x,z);f[5*k+2]=z;
        const slopeX=(groundHeight(x-.14,z)-groundHeight(x+.14,z))/.28;
        const slopeZ=(groundHeight(x,z-.14)-groundHeight(x,z+.14))/.28;
        const s=127/sqrt(1+slopeX*slopeX+slopeZ*slopeZ);
        u[k*20+12]=round(s*slopeX);u[k*20+13]=round(s);u[k*20+14]=round(s*slopeZ);
        const lane=pathField(x,z);
        u[k*20+16]=round(clamp(lane*.303+.5)*255);
        u[k*20+17]=round(255*ramp(-4.73,-1.21,coast(x,z)));
        u[k*20+18]=round(255*ramp(-3.97,-.48,abs(x+10.71)+.16*sin(z)-4.6)*ramp(-2.96,-6.,z));
        u[k*20+19]=255;
    }
    // A contiguous range of faces per patch. Copy only the visible spans
    // to one element buffer when the visible footprint actually changes.
    const chunks=[];
    let j=0;
    const stride=front?10:r.low?4:6;
    for(let b=0;b<nz;b+=stride)for(let a=0;a<nx;a+=stride){
        const start=j,x1=min(nx,a+stride),z1=min(nz,b+stride);
        let bottom=1e3,top=-1e3;
        for(let iz=b;iz<=z1;iz++)for(let ix=a;ix<=x1;ix++){
            const k=iz*(nx+1)+ix,y=f[k*5+1];
            bottom=min(bottom,y);top=max(top,y);
            if(iz===z1||ix===x1)continue;
            idx[j++]=k;idx[j++]=k+nx+1;idx[j++]=k+1;
            idx[j++]=k+1;idx[j++]=k+nx+1;idx[j++]=k+nx+2;
        }
        if(top<-.494)continue;
        const meta=[0,0,[46*a/nx-23,bottom,39*b/nz-24],
            [46*(x1-a)/nx/4095,(top-bottom)/4095,39*(z1-b)/nz/4095],0];
        chunks.push({meta,visible:false,ids:idx.subarray(start,j)});
    }
    const mesh=r.uploadModel(key,{data,idx,body:idx.length,stride:20});
    mesh.chunks=chunks;mesh.selection=new Uint16Array(idx.length);
    mesh.count=0;
}
function groundTiles(r,key){
    const grid=r.cache[key],unit=trs();
    let changed=false;
    for(const chunk of grid.chunks){
        const active=camera.seesBox(chunk.meta,unit);
        if(active!==chunk.visible){chunk.visible=active;changed=true}
    }
    if(changed){
        let n=0;
        for(const chunk of grid.chunks)if(chunk.visible){
            grid.selection.set(chunk.ids,n);n+=chunk.ids.length;
        }
        grid.count=n;
        if(n){
            const gl=r.gl;
            r.stream=null;
            gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,grid.faces);
            gl.bufferSubData(gl.ELEMENT_ARRAY_BUFFER,0,grid.selection.subarray(0,n));
        }
    }
    if(grid.count)r.prop(key,unit,STYLE,'soil');
}
// Blades and little daisies are folded fans in clumps, batched by neighbourhood.
function meadow(r){
    const random=dice(4576),patches={};
    for(let i=0;i<(r.low?901:2255);i++){
        const x=random()*38-19,z=random()*30.8-20.2;
        if(coast(x,z)>-3.22||pathField(x,z)<.06+random()*.212||insideBuilding(x,z,.2))continue;
        const y=groundHeight(x,z);
        const cell=floor(x/9)*16+floor(z/9),radius=.056+random()*.161;
        let patch=patches[cell];
        if(!patch)patch=patches[cell]={x:floor(x/9)*9+4.5,z:floor(z/9)*9+4.5,key:(r.low?'grass':'meadow')+cell,verts:[],idx:[]};
        const flower=random()>.884,tint=random();
        for(let blade=0;blade<(r.low?2:3);blade++){
            const a=blade*2+tint*1.11,l=(.74+.811*random())*radius;
            const nx=cos(a),nz=sin(a);
            const bx=x+nx*radius*.45,bz=z+nz*radius*.45,ex=bx+nx*l*.41,ez=bz+nz*l*.41;
            let k=patch.verts.length;
            const base=[63+tint*28,117+tint*45,31+tint*19];
            const tip=[160+tint*61,195+tint*51,51+tint*72];
            patch.verts.push([bx+nz*.036,y-.019,bz-nx*.036,base],
                             [bx-nz*.036,y-.019,bz+nx*.036,base],[ex,y+l,ez,tip]);
            patch.idx.push(k,k+1,k+2);
            if(blade===0&&flower){
                const snow=random()>.49,petal=snow?[255,251,211]:[255,183,31];
                k+=3;
                patch.verts.push([ex-.052,y+l,ez,petal],[ex,y+l-.04,ez-.075,petal],
                         [ex+.061,y+l,ez,petal],[ex,y+l+.049,ez+.075,petal],[ex,y+l-.026,ez,[238,119,18]]);
                for(let m=0;m<4;m++)patch.idx.push(k+m,k+(m+1)%4,k+4);
            }
        }
    }
    const list=[];
    for(const key of Object.keys(patches)){
        const p=patches[key];
        const data=new ArrayBuffer(p.verts.length*20),f=new Float32Array(data),u=new Uint8Array(data);
        for(let j=0;j<p.verts.length;j++){
            const v=p.verts[j];
            f[j*5]=v[0];f[j*5+1]=v[1];f[j*5+2]=v[2];
            u[j*20+13]=127;u[j*20+15]=4;
            u.set(v[3],j*20+16);u[j*20+19]=255;
        }
        r.uploadModel(p.key,{data,idx:new Uint16Array(p.idx),body:p.idx.length,stride:20});
        list.push({x:p.x,z:p.z,key:p.key});
    }
    r[r.low?'tufts':'patches']=list;
}
function drawGround(r,grass=true,front=false){
    const key=front?'front':r.low?'green':'lawn';
    if(!r.cache[key])squareGrid(r,key,front);
    groundTiles(r,key);
    if(!grass)return;
    const kind=r.low?'tufts':'patches';
    if(!r[kind])meadow(r);
    r.gl.disable(r.gl.CULL_FACE);
    for(const p of r[kind]){
        if(camera.inView(p.x,.48,p.z,6.72)&&dist2eye(p.x,p.z)<(r.low?12.82:17.21))r.prop(p.key,trs());
    }
    r.gl.enable(r.gl.CULL_FACE);
}

// Roof footprints, half-width, half-depth, eave and ridge heights.
const awnings=[
    [-6.02,-5.54,2.79,3.24,5.38,2.38],[-1.661,-5.56,1.926,3.55,4.76,1.61],
    [-16.,-10.361,3.38,2.978,4.09,2.416],
    [6.56,-16.74,2.51,2.51,5.18,3.86],[7.81,-12.204,2.46,2.439,4.092,2.165],
    [13.947,-11.68,2.628,2.231,3.65,1.79],
    [-1.935,-15.129,2.733,2.811,4.18,2.036],
    [-8.131,-15.802,2.486,2.634,4.24,1.88],
    [16.343,-3.336,2.172,2.083,4.14,1.879]
];
const furniture=[
    [-1.68,-1.94,1.924,.443,1],[.22,-2.18,.208,.19,1.65],[-8.29,-1.203,.943,.789,2.19],
    [-5.94,.138,1.185,.542,.864],[-10.628,-10.36,.733,1.929,3.61],
    [-11.86,-4.536,1.22,1.481,1.4],[-14.539,-7.011,.95,.38,1.34],
    [12.623,2.394,1.08,.6,1.884],[3.42,10.62,0,0,0],[19.06,7.061,1.769,1.775,8.]
];
const groves=[
    ["Lime",3.25,-3.68,.888],["Golden",-8.716,3.93,.775],["Oak",-12.738,4.16,.93],
    ["Lime",-4.389,5.72,.638],["Lime",7.138,5.674,.661],["Golden",14.611,6.642,.774],
    ["Oak",-18.624,2.053,.97],["Lime",-18.162,-4.46,.845],
    ["Lime",5.24,-8.119,.712],["Oak",12.636,-6.977,.807],
    ["Golden",.457,-11.692,.784],["Oak",-12.284,-15.854,1.01],
    ["Fir",-10.138,-6.886,.836],["Italian",.897,-6.38,.681],
    ["Fir",8.942,-6.726,.697],["Italian",14.269,-7.213,.762],
    ["Fir",-4.822,-11.193,.637]
];
const clutter=[
    ["Fence",-6.47,7.58,.07,1],["Fence",-4.34,7.426,.07,1],["Fence",-2.21,7.299,.07,1],
    ["Fence",6.301,7.44,.04,1],["Fence",8.41,7.42,-.024,1],
    ["Streetlight",.873,-.82,.36,.89],["Streetlight",1.48,7.974,1.13,.889],
    ["Streetlight",-9.669,-1.201,.083,.847],["Streetlight",4.916,-5.718,-.533,.902],
    ["Postbox",-.217,-.753,.253,1.],["Seat",7.932,6.662,-.216,.96],
    ["Poppies",-9.241,.479,-.223,.901],["Daisies",-7.485,.691,.28,.86],
    ["Lavender",-3.65,-.85,.012,.862],["Daisies",.863,-1.387,.13,.847],
    ["Daisies",3.961,6.75,-.089,1.1],["Poppies",-13.94,-2.77,.012,1.],
    ["Seat",-7.684,4.806,.491,1.],["Camp",-15.674,6.537,-.144,.829],
    ["Seat",-15.821,6.791,-.186,.964]
];
function insideBuilding(x,z,pad,height=0){
    for(const v of awnings){
        if(abs(x-v[0])<v[2]+pad&&abs(z-v[1])<v[3]+pad&&height<v[4]+v[5]+groundHeight(v[0],v[1])-.076)return true;
    }
    return false;
}
function validFoot(x,z,pad=.226,height=0){
    if(!Number.isFinite(x+z)||abs(x)>22||z<-21||z>24)return false;
    if(occupied(x,z,pad,height))return false;
    // Enter between the two posts. A straight diagonal to the end
    // of the pier otherwise cuts through railings at the beach.
    const lateral=abs(x-pier.x);
    if(z>9.302&&z<11.97&&abs(lateral-1.326)<.38+pad&&height<3.53)return false;
    if(onDeck(x,z)){
        if(z<19.3&&lateral>1.19-pad)return false;
        if(abs(z-16.41)<.669+pad&&x<2.523+pad&&height<1.14)return false;
        return true;
    }
    if(coast(x,z)>-.386-pad)return false;
    if(insideBuilding(x,z,pad,height))return false;
    if(book.home&&plotBlocked(x,z,pad,height))return false;
    for(const v of furniture){
        if(abs(x-v[0])<v[2]+pad&&abs(z-v[1])<v[3]+pad&&height<groundHeight(v[0],v[1])+v[4]-.08)return false;
    }
    for(const tree of orchard)if(abs(x-tree[0])<.17+pad&&abs(z-tree[1])<.17+pad&&height<2.78)return false;
    for(const tree of groves)if(abs(x-tree[1])<.204+pad&&abs(z-tree[2])<.204+pad&&height<3.11)return false;
    for(const v of clutter){
        if(v[0]==='Fence'&&abs(z-v[2])<pad+.087&&abs(x-v[1])<pad+1.0&&height<1.)return false;
        if(v[0]==='Streetlight'&&abs(z-v[2])<pad+.115&&abs(x-v[1])<pad+.115&&height<2.98)return false;
    }
    return true;
}
function groundRay(x,y){
    let h=0,p;
    for(let i=0;i<4;i++){
        p=camera.ray(x,y,h);
        if(!p)return null;
        h=clamp(heightAt(p.x,p.z),-.4,3.2);
    }
    return p;
}
// Eight-way paths on a compact static grid. Never cut through a blocked
// diagonal. The final string-pull checks the same radius as manual travel.
const NAV={cols:106,rows:112,step:.415,points:[],ok:null};
function meshRoads(){
    if(NAV.ok&&NAV.home===book.home)return;
    NAV.home=book.home;
    const w=NAV.cols,h=NAV.rows;
    NAV.points.length=0;
    NAV.ok=new Uint8Array(w*h);
    for(let j=0;j<h;j++)for(let i=0;i<w;i++){
        const x=(i-53)*NAV.step,z=(j-52)*NAV.step;
        NAV.points.push({x,z});
        NAV.ok[j*w+i]=validFoot(x,z,.26)?1:0;
    }
}
function gridNearest(p){
    let bestV=Infinity,id=0;
    const pts=NAV.points;
    for(let i=0;i<pts.length;i++)if(NAV.ok[i]){
        const dx=pts[i].x-p.x,dz=pts[i].z-p.z,d=dx*dx+dz*dz;
        if(d<bestV){id=i;bestV=d}
    }
    return id;
}
function clearPath(a,b){
    const n=ceil(pair(a,b)*8);
    for(let i=1;i<=n;i++)if(!validFoot(lerp(a.x,b.x,i/n),lerp(a.z,b.z,i/n),.232))return false;
    return true;
}
function routeTo(start,dest){
    if(!dest||!Number.isFinite(dest.x+dest.z))return [];
    meshRoads();
    const points=NAV.points,w=NAV.cols,end=gridNearest(dest),src=gridNearest(start);
    const final=validFoot(dest.x,dest.z,.24)&&clearPath(points[end],dest)?dest:points[end];
    if(clearPath(start,final))return [final];
    const from=new Int32Array(points.length),g=new Float32Array(points.length);
    const h=new Float32Array(points.length),opened=new Uint8Array(points.length);
    g.fill(Infinity);g[src]=0;
    const todo=[src];
    opened[src]=1;
    const deltas=[1,w,-1,-w,w+1,w-1,-w+1,-w-1];
    const corners=[0,0,0,0,1,-1,1,-1];
    while(todo.length){
        let q=0;
        for(let i=1;i<todo.length;i++)if(h[todo[i]]<h[todo[q]])q=i;
        const cur=todo[q];
        todo[q]=todo[todo.length-1];todo.pop();
        if(cur===end){
            const nodes=[final],out=[];
            for(let p=end;p!==src;p=from[p])nodes.push(points[p]);
            let at=start;
            for(let i=nodes.length-1;i>=0;){
                let next=i;
                while(next>0&&clearPath(at,nodes[next-1]))next--;
                at=nodes[next];
                out.push(at);i=next-1;
            }
            return out;
        }
        opened[cur]=2;
        for(let k=0;k<8;k++){
            const nb=cur+deltas[k];
            if(!NAV.ok[nb]||opened[nb]===2)continue;
            if(k>=4&&(!NAV.ok[cur+corners[k]]||!NAV.ok[nb-corners[k]]))continue;
            const step=k<4?1:1.41421356;
            const cost=g[cur]+step;
            if(cost>=g[nb])continue;
            if(k>=4&&!clearPath(points[cur],points[nb]))continue;
            from[nb]=cur;g[nb]=cost;
            h[nb]=cost+pair(points[nb],points[end])/NAV.step;
            if(!opened[nb]){todo.push(nb);opened[nb]=1}
        }
    }
    return [];
}
