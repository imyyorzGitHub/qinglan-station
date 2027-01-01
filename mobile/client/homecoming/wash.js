// One transparent pass for the light trails, concentric glows and contact
// paint. Preserve their order within the pass. Render the opaque 3D scene
// first so a lantern behind a sail never shines through the sail. No extra
// canvas or WebGL extension. Each context owns a single pair of buffers.
glPrograms.postwash=["contact","stamp","POST_WASH"];
class HarbourWash{
    constructor(r){
        const gl=r.gl;
        const indexes=new Uint16Array(256*6);
        for(let i=0;i<256;i++){
            const j=i*4;
            indexes.set([j,j+1,j+2,j+2,j+1,j+3],i*6);
        }
        this.ix=r.buffer(gl.ELEMENT_ARRAY_BUFFER,indexes);
        this.vb=gl.createBuffer();
        r.stream=null;
        this.values=new Float32Array(256*4*9);
        this.used=0;
    }
    dispose(gl){
        gl.deleteBuffer(this.ix);
        gl.deleteBuffer(this.vb);
    }
    add(m,c){
        let a=this.values,n=this.used;
        if(n+36>a.length){
            // The maximum number of strips in one sky is bounded by the
            // flight length. Retain room if a later chapter adds more.
            const next=new Float32Array(a.length*2);
            next.set(a);this.values=a=next;
        }
        for(let v=0;v<4;v++){
            const x=(v&1)?1:-1,y=(v&2)?1:-1;
            a[n++]=m[12]+x*m[0]+y*m[8];
            a[n++]=m[13]+x*m[1]+y*m[9];
            a[n++]=m[14]+x*m[2]+y*m[10];
            a[n++]=x;a[n++]=y;
            a[n++]=c[0];a[n++]=c[1];a[n++]=c[2];a[n++]=c[3];
        }
        this.used=n;
    }
    submit(r){
        if(!this.used)return;
        const gl=r.gl;
        r.finishSky();r.use("postwash");
        r.stream=null;r.bindMask(7);
        gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,this.ix);
        gl.bindBuffer(gl.ARRAY_BUFFER,this.vb);
        gl.enable(gl.BLEND);gl.disable(gl.CULL_FACE);gl.depthMask(false);
        gl.vertexAttribPointer(0,3,gl.FLOAT,false,36,0);
        gl.vertexAttribPointer(1,2,gl.FLOAT,false,36,12);
        gl.vertexAttribPointer(2,4,gl.FLOAT,false,36,20);
        for(let k=0;k<this.used;k+=256*36){
            const batch=this.values.subarray(k,min(this.used,k+256*36));
            gl.bufferData(gl.ARRAY_BUFFER,batch,gl.STREAM_DRAW);
            r.draw(batch.length/6);
        }
        gl.disable(gl.BLEND);gl.enable(gl.CULL_FACE);gl.depthMask(true);
        this.used=0;
    }
}
function beginPaint(r){
    if(!r.postwash)r.postwash=new HarbourWash(r);
    r.washes=r.postwash;
    r.batching=true;
}
function finishPaint(r){
    r.finishBlock();
    r.washes=null;
    r.postwash.submit(r);
}
