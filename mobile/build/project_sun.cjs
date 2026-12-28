// Offline orthographic sunlight. This runs on the build machine only.
// Use precisely the island's mesh decoder, transforms and sun vector.
// The red channel encodes the topmost caster height in metres; green
// distinguishes foliage so wind can move the dapple in the live shader.
const book={outfit:[0,0,0],phase:0,rings:0,water:0,hung:false,home:false};
const paintCanvas=[1],paintCharm=[1],paintLetters=[1];
const stage={key:"town"};
camera.eye=[-100,1,100];
const decoded={};
function shadowField(x,z,span,size,entrance){
    const height=new Float32Array(size*size),result=Buffer.alloc(size*size*3);
    const scale=size/span;
    let pieces=0,triangles=0;
    const rig={
        casting:true,low:true,atlas:{x,y:z,span},
        prop(id,m){
            const mesh=decoded[id]||(decoded[id]=decodeModel(id,62));
            const vertices=mesh.data.byteLength/mesh.stride;
            const stream=new Float32Array(mesh.data),part=new Uint8Array(mesh.data);
            const sx=new Float32Array(vertices),sy=new Float32Array(vertices),sh=new Float32Array(vertices);
            for(let k=0,u=0;k<vertices;k++,u+=mesh.stride/4){
                const a=stream[u],b=stream[u+1],c=stream[u+2];
                const dx=m[0]*a+m[4]*b+m[8]*c+m[12];
                const y=m[1]*a+m[5]*b+m[9]*c+m[13];
                const dz=m[2]*a+m[6]*b+m[10]*c+m[14];
                sx[k]=(dx-y*FLAT[0]/FLAT[1]-x)*scale+size*.5-.5;
                sy[k]=(dz-y*FLAT[2]/FLAT[1]-z)*scale+size*.5-.5;
                sh[k]=1+y;
            }
            const idx=mesh.idx;
            pieces++;
            triangles+=idx.length/3;
            for(let k=0;k<idx.length;k+=3){
                const a=idx[k],b=idx[k+1],c=idx[k+2];
                const left=max(0,ceil(min(sx[a],sx[b],sx[c]))),right=min(size-1,floor(max(sx[a],sx[b],sx[c])));
                const top=max(0,ceil(min(sy[a],sy[b],sy[c]))),bottom=min(size-1,floor(max(sy[a],sy[b],sy[c])));
                if(left>right||top>bottom)continue;
                const ax=sx[a],ay=sy[a],bx=sx[b]-ax,by=sy[b]-ay,cx=sx[c]-ax,cy=sy[c]-ay;
                const area=bx*cy-by*cx;
                if(abs(area)<1e-7)continue;
                const h=sh[a],dh=sh[b]-h,eh=sh[c]-h,leaf=part[mesh.stride*a+15]>=8?255:0;
                const inv=1/area;
                for(let y=top;y<=bottom;y++){
                    const dy=y-ay;
                    for(let x=left,p=y*size+left;x<=right;x++,p++){
                        const dx=x-ax;
                        const u=(dx*cy-dy*cx)*inv;
                        if(u<0||u>1)continue;
                        const v=(bx*dy-by*dx)*inv;
                        if(v<0||v+u>1)continue;
                        const depth=h+dh*u+eh*v;
                        if(depth<=height[p])continue;
                        height[p]=depth;
                        result[3*p]=min(255,round(depth*(255/16)));
                        result[3*p+1]=leaf;
                    }
                }
            }
        }
    };
    cursorM=0;
    if(entrance)bakery(rig,0,0,0,false,true);
    else hillside(rig,0,null,true);
    if(pieces<(entrance?2:40))throw Error("Not enough sun casters");
    require("fs").writeFileSync(process.argv[2]+"/"+(entrance?"porch":"island")+".rgb",result);
    console.log(entrance?"porch":"island",size,pieces,triangles);
}
shadowField(0,0,48,2048,false);
shadowField(0,-1,12,1024,true);
