// Rigid mesh pages. A transform palette works on WebGL 1 without requiring
// ANGLE_instanced_arrays or 32-bit indices. Visibility is still checked
// object by object. Identical visible sets reuse the same index buffer.
//
// A tree or spoke has its own slot. Hiding a storey never draws the rest
// of the street again. The data owns no frame-specific model matrices.
const PAGE_VERTS=24960,PAGE_ELEMENTS=129024;
class MeshPage {
    constructor(r,double){
        const gl=r.gl;
        this.double=double;
        this.list=[];
        this.nv=0;this.ne=0;
        this.count=0;
        this.lookup=new Float32Array(r.batchSize*16);
        this.last=new Int16Array(r.batchSize);
        this.waiting=new Array(r.batchSize);
        this.previous=0;
        this.mesh={
            verts:r.buffer(gl.ARRAY_BUFFER,PAGE_VERTS*28),
            faces:gl.createBuffer(),stride:28,palette:true,uv:true
        };
        r.stream=null;
        gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,this.mesh.faces);
        gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,PAGE_ELEMENTS*2,gl.DYNAMIC_DRAW);
    }
    fits(info,maxSlots){
        return this.list.length<maxSlots&&this.nv+info[0]<=PAGE_VERTS&&this.ne+info[1]<=PAGE_ELEMENTS;
    }
    insert(r,name){
        const gl=r.gl,model=decodeModel(name,r.cap),i=this.list.length;
        const bytes=new Uint8Array(model.data),step=model.stride,n=bytes.length/step;
        const buf=new Uint8Array(n*28),dst=new Uint32Array(buf.buffer),src=new Uint32Array(bytes.buffer);
        for(let j=0,p=0,k=0;j<n;j++,p+=7,k+=step>>2){
            for(let c=0;c<(step>>2);c++)dst[p+c]=src[k+c];
            buf[p*4+24]=i;
        }
        r.stream=null;
        gl.bindBuffer(gl.ARRAY_BUFFER,this.mesh.verts);
        gl.bufferSubData(gl.ARRAY_BUFFER,this.nv*28,buf);
        const indices=model.idx;
        for(let j=0;j<indices.length;j++)indices[j]+=this.nv;
        this.nv+=n;this.ne+=indices.length;
        const piece={i,bank:this,indices};
        this.list.push(piece);
        return piece;
    }
    queue(piece,m){
        this.waiting[this.count++]=piece;
        this.lookup.set(m,piece.i*16);
    }
    submit(r,stream){
        if(!this.count)return;
        const gl=r.gl,mesh=this.mesh;
        const api=r.use(r.casting?'castGroup':'group');
        if(!r.casting){
            if(this.double)gl.disable(gl.CULL_FACE);
            else gl.enable(gl.CULL_FACE);
            gl.uniform4fv(api.style,STYLE);
        }
        gl.uniformMatrix4fv(api.parts,false,this.lookup);
        r.streamMesh(mesh);
        let dirty=this.count!==this.previous,total=0;
        for(let j=0;j<this.count;j++){
            const item=this.waiting[j];
            if(this.last[j]!==item.i)dirty=true;
            this.last[j]=item.i;
            total+=item.indices.length;
        }
        if(dirty){
            let k=0;
            for(let j=0;j<this.count;j++){
                const a=this.waiting[j].indices;
                stream.set(a,k);k+=a.length;
            }
            gl.bufferSubData(gl.ELEMENT_ARRAY_BUFFER,0,stream.subarray(0,k));
        }
        r.draw(total);
        this.previous=this.count;
        this.count=0;
    }
    dispose(gl){
        gl.deleteBuffer(this.mesh.faces);gl.deleteBuffer(this.mesh.verts);
    }
}
class PaintedTown {
    constructor(){
        this.pages=[];
        this.slots=Object.create(null);
        this.tag=1;
        this.scratch=new Uint16Array(PAGE_ELEMENTS);
    }
    queue(r,name,m){
        const meta=atlas.meshes[name];
        if(!meta||meta[0]>4900||meta[4]&1)return false;
        let entry=this.slots[name];
        if(!entry){
            const double=/^(Lime|Oak|Apricot|Fruit|Golden|Italian|Fir|.*Mini$)/.test(name);
            entry=this.slots[name]={tag:0,double,pieces:[]};
        }
        if(entry.tag!==this.tag){entry.tag=this.tag;entry.n=0}
        let piece=entry.pieces[entry.n];
        if(!piece){
            const double=entry.double;
            let target=this.pages.find(p=>p.double===double&&p.fits(meta,r.batchSize));
            if(!target){
                // Bound GPU memory even after visiting every stop in town.
                if(this.pages.length>=10)return false;
                this.pages.push(target=new MeshPage(r,double));
            }
            piece=target.insert(r,name);
            entry.pieces.push(piece);
        }
        entry.n++;
        piece.bank.queue(piece,m);
        return true;
    }
    flush(r){
        for(const p of this.pages)p.submit(r,this.scratch);
        if(!r.casting)r.gl.enable(r.gl.CULL_FACE);
        this.tag++;
    }
    dispose(gl){for(const page of this.pages)page.dispose(gl)}
}
