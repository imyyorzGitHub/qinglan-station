// Decompress one resource on demand. Only the source is retained after
// gl.bufferData, so context recovery doesn't require another network load.
const cargo=window.Tides||(window.Tides=Object.create(null)),atlas=cargo.deck;
const clips=Object.create(null);
function decodeSpans(spans){
    const end=spans[spans.length-1];
    const len=spans.reduce((n,s)=>n+s.length,0)*.75-(end.endsWith('==')?2:end.endsWith('=')?1:0);
    const data=new Uint8Array(len);
    let cursor=0;
    for(const piece of spans){
        const s=atob(piece);
        for(let i=0;i<s.length;i++)data[cursor++]=s.charCodeAt(i);
    }
    return data;
}
class Stream{
    constructor(key){
        const pair=cargo[key];
        this.src=tinf_uncompress(decodeSpans(pair[1]),new Uint8Array(pair[0]));
        this.cursor=0;
        if(this.src.length!==pair[0])throw Error("模型不完整 "+key);
    }
    deltas(rows,cols){
        const result=new Uint16Array(rows*cols);
        const m=this.cursor,hi=m+rows*cols;
        let p=0;
        for(let ch=0;ch<cols;ch++){
            let value=0;
            for(let i=0,j=ch;i<rows;i++,p++,j+=cols){
                const d=this.src[m+p]+(this.src[hi+p]<<8);
                value+=(d>>>1)^(-(d&1));
                result[j]=value;
            }
        }
        this.cursor=hi+p;
        return result;
    }
    // Index and surface references are distances below the first unseen
    // row. Zero consumes precisely one new row in the matching table.
    references(count,limit){
        const data=this.src,lo=this.cursor,hi=lo+count;
        const refs=new Uint16Array(count);
        let seen=0;
        for(let i=0;i<count;i++){
            const back=data[lo+i]+(data[hi+i]<<8);
            if(back>seen)throw Error("模型索引有误");
            refs[i]=seen-back;
            if(!back)seen++;
        }
        this.cursor=hi+count;
        if(seen!==limit)throw Error("模型缺列");
        return refs;
    }
}
function motions(){
    const io=new Stream('steps'),n=atlas.bones.length;
    for(const name of Object.keys(atlas.motion)){
        const def=atlas.motion[name],length=def[0],shift=def[3],width=4*n+3*shift.length;
        const raw=new Int16Array(io.deltas(length,width).buffer);
        const offset=new Uint16Array(n);
        // Translation tracks start after all rotations. Zero means this
        // bone only rotates. Most clips move just the pelvis and the lips.
        for(let i=0;i<shift.length;i++)offset[shift[i]]=4*n+3*i;
        clips[name]={raw,offset,width,length,duration:def[1],stride:def[2]};
    }
    delete cargo.steps;
}
// Interpolate the two rows directly in their native signed 16-bit units.
// The factors are powers of two. No frame or joint arrays need expanding
// at startup and sampling a moving actor allocates no pose data.
function sampleBone(out,clip,bone,a,b,t){
    const data=clip.raw,i=a+bone*4,j=b+bone*4;
    const dot=data[i]*data[j]+data[i+1]*data[j+1]+data[i+2]*data[j+2]+data[i+3]*data[j+3];
    const s=dot<0?-t:t;
    for(let k=0;k<4;k++)out[k]=((1-t)*data[i+k]+s*data[j+k])/16384;
    const start=clip.offset[bone];
    if(start){
        for(let k=0;k<3;k++)out[k+4]=lerp(data[a+start+k],data[b+start+k],t)/8192;
    }else out[4]=out[5]=out[6]=0;
}
// Systems with a 128-vector vertex uniform limit keep all motion tracks,
// but distal knuckles share their nearest palm matrix during rasterisation.
function paletteFor(name,cap){
    const rig=atlas.rigs[name],map=[],bones=[];
    for(let i=0;i<rig.length;i++){
        const bone=rig[i][0];
        if(cap<rig.length && /^(Index|Little|Middle|Ring|Thumb|Look|Brow|Happy|Mouth|Blink|Lip|Wisp|Temple)/.test(bone))
            map.push(map[rig[i][1]]);
        else{
            map.push(bones.length);
            bones.push(i);
        }
    }
    if(bones.length>cap)throw Error("关节上限不足");
    return {map,bones};
}
function decodeModel(name,cap){
    const meta=atlas.meshes[name],io=new Stream(name),total=meta[0],nidx=meta[1];
    const isSkin=meta[4]&1,hasUV=meta[4]&2;
    const palette=isSkin?paletteFor(name.replace(/(Lo|Mid)$/,''),cap):null;
    const m=meta[5],src=io.src;
    const xyz=io.deltas(m,3),cols=io.cursor;
    io.cursor+=m*(isSkin?8:5);
    const uv=hasUV?io.deltas(m,2):null;
    const reuse=m<total?io.references(total,m):null;
    const n=io.cursor;
    io.cursor+=total*2;
    const idx=io.references(nidx,total);
    if(io.cursor!==src.length)throw Error("模型长度有误");
    const stride=20+(hasUV?4:0)+(isSkin?4:0);
    const vbuf=new ArrayBuffer(stride*total);
    const f32=new Float32Array(vbuf),u16=new Uint16Array(vbuf),u8=new Uint8Array(vbuf);
    for(let i=0,v=0;i<total;i++,v+=stride){
        const row=reuse?reuse[i]:i,attr=cols+row;
        for(let j=0;j<3;j++)f32[(v>>2)+j]=meta[2][j]+meta[3][j]*xyz[3*row+j];
        let a=(src[n+i]<<24>>24)/127,b=(src[n+total+i]<<24>>24)/127;
        const z=1-abs(a)-abs(b);
        if(z<0){
            const x=a;
            a=(1-abs(b))*(x<0?-1:1);b=(1-abs(x))*(b<0?-1:1);
        }
        const s=127/sqrt(a*a+b*b+z*z);
        u8[v+12]=round(a*s);u8[v+13]=round(b*s);u8[v+14]=round(z*s);
        u8[v+15]=src[attr+4*m];
        for(let k=0;k<4;k++)u8[v+16+k]=src[attr+k*m];
        if(hasUV){
            u16[(v+20)>>1]=uv[row*2]<<2;u16[(v+22)>>1]=uv[row*2+1]<<2;
        }
        if(isSkin){
            const q=v+stride-4;
            u8[q]=palette.map[src[attr+5*m]];
            u8[q+1]=palette.map[src[attr+6*m]];
            u8[q+2]=src[attr+7*m];
        }
    }
    let body=nidx;
    // Only the face gets the detailed, antialiased pen shader.
    if(isSkin){
        let tail=idx.length;
        const sorted=new Uint16Array(tail);
        body=0;
        for(let i=0;i<idx.length;i+=3){
            const isFace=u8[idx[i]*stride+15]===10;
            const dst=isFace?(tail-=3):body;
            sorted[dst]=idx[i];sorted[dst+1]=idx[i+1];sorted[dst+2]=idx[i+2];
            if(!isFace)body+=3;
        }
        idx.set(sorted);
    }
    return {data:vbuf,idx,stride,hasUV,palette,body};
}
const pictures=Object.create(null);
function loadPictures(){
    for(const name of readyPictures.concat(["porch","island"])){
        const img=new Image();
        img.addEventListener("load",()=>{pictures[name]=img;});
        img.src='./'+name+'.webp';
    }
}
