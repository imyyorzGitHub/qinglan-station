// A single WebGL 1 context. Static sun shadows refresh only when the
// centre of the play area changes, not at the animation rate.
const STYLE=[1,1,1,0];
const FLAT=[-.59,.715,.397];
const skyTints={sky:[129,207,246,255],meadow:[110,148,68,255],ochre:[222,181,121,255],canopy:[114,168,57,0],headland:[94,149,128,255],copse:[71,109,39,0]};
const attributeNames=['aPos','aNormal','aColor','aUV','aJoint'];
const glPrograms={
    group:['mesh','sun town','GROUP'],castGroup:['cast','depth','GROUP'],
    whale:['lantern','washi',''],
    sky:['skyplane','sky',''],prop:['mesh','sun town',''],person:['mesh','sun cloth','SKIN'],
    face:['mesh','sun cloth','SKIN FACE'],pen:['mesh','edge','SKIN LINE'],
    shade:['cast','depth',''],contact:['contact','stamp',''],soil:['mesh','sun soil',''],
    lacquer:['mesh','lacquer',''],paper:['mesh','paper',''],spring:['mesh','sun spring','']
};
const quadData=new Float32Array([-1,-1,1,-1,-1,1,1,1]);
const firstView=["shade","castGroup","soil","prop","paper","sky","contact","person","face"];
const readyPictures=['sky','canopy','meadow','ochre','headland','copse'];
class Harbour {
    constructor(gl,low){
        this.gl=gl;
        this.low=low;
        this.programs=Object.create(null);
        this.linking=Object.create(null);
        this.parallel=gl.getExtension('KHR_parallel_shader_compile');
        this.opening=0;this.warmAt=0;
        this.cache=Object.create(null);
        this.resident=0;this.sinceTrim=0;this.room="";
        this.textures=Object.create(null);
        this.labelImages=Object.create(null);
        this.draws=0;this.tris=0;this.passes=0;
        this.textureLimit=gl.getParameter(gl.MAX_TEXTURE_SIZE);
        this.cap=gl.getParameter(gl.MAX_VERTEX_UNIFORM_VECTORS)>=214?62:34;
        this.batchSize=this.cap===62?42:24;
        this.blocks=new PaintedTown();
        this.batching=false;
        this.aa=!!gl.getExtension("OES_standard_derivatives");
        this.active=null;
        this.stream=null;
        this.shadow=new Float32Array(4);
        this.wind=new Float32Array(4);
        this.sun=new Float32Array(FLAT);
        this.quad=this.buffer(gl.ARRAY_BUFFER,quadData);
        for(const name of readyPictures){
            const tex=this.textures[name]={id:gl.createTexture(),img:null};
            gl.bindTexture(gl.TEXTURE_2D,tex.id);
            gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,1,1,0,gl.RGBA,gl.UNSIGNED_BYTE,new Uint8Array(skyTints[name]));
            gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
        }
        this.atlas=this.makeShadow(min(this.textureLimit,low?512:1024));
        gl.enable(gl.DEPTH_TEST);
        gl.enable(gl.CULL_FACE);
        gl.depthFunc(gl.LEQUAL);
        gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA);
        this.attributes=0;
        for(let i=0;i<5;i++)gl.disableVertexAttribArray(i);
        gl.vertexAttrib2f(3,0,0);
        gl.vertexAttrib3f(4,0,0,0);
    }
    buffer(target,data){
        const gl=this.gl,b=gl.createBuffer();
        gl.bindBuffer(target,b); gl.bufferData(target,data,gl.STATIC_DRAW);
        return b;
    }
    link(key){
        if(this.linking[key]||this.programs[key])return;
        const gl=this.gl,def=glPrograms[key],p=gl.createProgram();
        const defs=def[2].split(" ").filter(Boolean).map(s=>"#define "+s+" 1\n").join("")+
                               "#define NROWS "+this.cap*3+"\n#define PARTS "+this.batchSize+"\n";
        for(const vert of [true,false]){
            const stage=gl.createShader(vert?gl.VERTEX_SHADER:gl.FRAGMENT_SHADER);
            let text=def[vert?0:1].split(" ").map(k=>GLSL[k]).join("\n").replace('#include ink',GLSL.ink);
            if(!vert){
                if(this.aa)text="#extension GL_OES_standard_derivatives : enable\n"+text;
                else text=text.replace("abs(dFdx(local))+abs(dFdy(local))","vec2(.374)");
            }
            gl.shaderSource(stage,defs+text);
            gl.compileShader(stage);
            gl.attachShader(p,stage);
            gl.deleteShader(stage);
        }
        for(let j=0;j<attributeNames.length;j++)gl.bindAttribLocation(p,j,attributeNames[j]);
        gl.linkProgram(p);
        this.linking[key]=p;
    }
    program(key){
        if(this.programs[key])return this.programs[key];
        this.link(key);
        const gl=this.gl,p=this.linking[key];
        if(!gl.getProgramParameter(p,gl.LINK_STATUS)){
            const reasons=gl.getAttachedShaders(p).map(o=>gl.getShaderInfoLog(o));
            throw Error(key+' '+gl.getProgramInfoLog(p)+' '+reasons.join(" "));
        }
        const api={id:p,key};
        for(let i=0,n=gl.getProgramParameter(p,gl.ACTIVE_UNIFORMS);i<n;i++){
            const e=gl.getActiveUniform(p,i);
            api[e.name.replace('[0]','')]=gl.getUniformLocation(p,e.name);
        }
        delete this.linking[key];
        this.programs[key]=api;
        return api;
    }
    dispose(){
        const gl=this.gl;
        for(const k of Object.keys(this.programs))gl.deleteProgram(this.programs[k].id);
        for(const k of Object.keys(this.linking))gl.deleteProgram(this.linking[k]);
        for(const k of Object.keys(this.cache)){
            gl.deleteBuffer(this.cache[k].verts);gl.deleteBuffer(this.cache[k].faces);
        }
        for(const k of Object.keys(this.textures))gl.deleteTexture(this.textures[k].id);
        for(const k of Object.keys(this.labelImages))gl.deleteTexture(this.labelImages[k]);
        this.blocks.dispose(gl);
        gl.deleteBuffer(this.quad);
        gl.deleteTexture(this.atlas.tex);
        gl.deleteRenderbuffer(this.atlas.z);gl.deleteFramebuffer(this.atlas.fb);
    }
    makeShadow(size){
        const gl=this.gl,tex=gl.createTexture();
        gl.bindTexture(gl.TEXTURE_2D,tex);
        gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,size,size,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
        gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
        gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
        gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
        const fb=gl.createFramebuffer(),z=gl.createRenderbuffer();
        gl.bindRenderbuffer(gl.RENDERBUFFER,z);
        gl.renderbufferStorage(gl.RENDERBUFFER,gl.DEPTH_COMPONENT16,size,size);
        gl.bindFramebuffer(gl.FRAMEBUFFER,fb);
        gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,tex,0);
        gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,z);
        const ok=gl.checkFramebufferStatus(gl.FRAMEBUFFER)===gl.FRAMEBUFFER_COMPLETE;
        gl.bindFramebuffer(gl.FRAMEBUFFER,null);
        return {fb,z,tex,size,ok,x:Infinity,y:Infinity};
    }
    upload(tex,image,repeat=false,mipmap=true){
        const gl=this.gl;
        gl.bindTexture(gl.TEXTURE_2D,tex);
        gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,image);
        if(!repeat){
            gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
            gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
        }
        const pot=mipmap&&!(image.width&(image.width-1))&&!(image.height&(image.height-1));
        if(pot)gl.generateMipmap(gl.TEXTURE_2D);
        gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,pot?gl.LINEAR_MIPMAP_LINEAR:gl.LINEAR);
    }
    fitPicture(image,key){
        const size=this.low?(key==="sky"?1024:512):this.textureLimit;
        const limit=min(this.textureLimit,size);
        const raw=max(image.width,image.height);
        if(raw<=limit)return image;
        // Keep the dimension ratio and power-of-two repeat support.
        let divisor=2;
        while(raw/divisor>limit)divisor*=2;
        const c=document.createElement("canvas");
        c.width=max(1,image.width/divisor);c.height=max(1,image.height/divisor);
        const g=c.getContext("2d");
        if(!g)throw Error("贴图缩放暂时不可用");
        g.drawImage(image,0,0,c.width,c.height);
        return c;
    }
    // Link independent programs before asking for the first result. Driver
    // work overlaps image transfer. Yield between long uploads, even where
    // KHR_parallel_shader_compile isn't implemented.
    prime(){
        const gl=this.gl,start=performance.now();
        if(!this.opening){
            this.opening=start||.01;
            for(const name of firstView)this.link(name);
            gl.flush();
        }
        const slack=start-this.opening<1460;
        while(this.warmAt<readyPictures.length){
            const j=this.warmAt++;
            if(pictures[readyPictures[j]])this.photo(j);
            if(slack&&performance.now()-start>7)return false;
        }
        for(const key of firstView){
            const p=this.linking[key];
            if(!p)continue;
            if(slack&&this.parallel&&!gl.getProgramParameter(p,this.parallel.COMPLETION_STATUS_KHR))return false;
            this.program(key);
            if(slack&&performance.now()-start>7)return false;
        }
        return true;
    }
    photo(i){
        const gl=this.gl,name=readyPictures[i],image=pictures[name],tex=this.textures[name];
        gl.activeTexture(gl.TEXTURE0+(i>3?i+2:i));
        if(image&&(tex.img!==image||(tex.low!==this.low&&max(image.width,image.height)>512))){
            const fitted=this.fitPicture(image,name);
            this.upload(tex.id,fitted,i>=2&&i<=4,i!==0);
            tex.width=fitted.width;tex.low=this.low;tex.img=image;
            if(fitted!==image)fitted.width=fitted.height=1;
        }else gl.bindTexture(gl.TEXTURE_2D,tex.id);
    }
    start(time,evening,night,light=FLAT){
        const gl=this.gl;
        this.wind[0]=time;this.wind[1]=evening;this.wind[2]=night;this.wind[3]=0;
        this.sun.set(light);
        this.draws=0;this.tris=0;this.passes=0;
        if(this.batching)this.finishBlock();
        this.batching=/^(rail|relic|dining|musicbox)$/.test(stage.key);
        this.pendingSky=false;
        this.active=null;this.stream=null;
        gl.depthMask(true);gl.enable(gl.CULL_FACE);gl.cullFace(gl.BACK);
        gl.disable(gl.BLEND);
        gl.bindFramebuffer(gl.FRAMEBUFFER,null);
        gl.viewport(0,0,gl.drawingBufferWidth,gl.drawingBufferHeight);
        gl.clearColor(.519,.783,.93,1);
        gl.clear(gl.DEPTH_BUFFER_BIT|gl.COLOR_BUFFER_BIT);
        if(this.atlas.size!==min(this.textureLimit,this.low?512:1024)){
            const prev=this.atlas;
            this.atlas=this.makeShadow(min(this.textureLimit,this.low?512:1024));
            gl.deleteTexture(prev.tex);gl.deleteRenderbuffer(prev.z);gl.deleteFramebuffer(prev.fb);
        }
        for(let i=0;i<readyPictures.length;i++)this.photo(i);
        gl.activeTexture(gl.TEXTURE4);gl.bindTexture(gl.TEXTURE_2D,this.atlas.tex);
        this.shadow[3]=0;
        this.subject=null;
    }
    canvasShadow(x,z,span,cast){
        const gl=this.gl,a=this.atlas;
        if(!a.ok)return;
        if(abs(a.x-x)>span*.18||abs(a.y-z)>span*.18||a.span!==span){
            a.x=x;a.y=z;a.span=span;
            this.shadow[0]=x;this.shadow[1]=z;this.shadow[2]=1/span;
            gl.activeTexture(gl.TEXTURE4);gl.bindTexture(gl.TEXTURE_2D,null);
            gl.bindFramebuffer(gl.FRAMEBUFFER,a.fb);
            gl.viewport(0,0,a.size,a.size);
            gl.clearColor(0,0,0,1);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
            gl.disable(gl.CULL_FACE);
            this.casting=true;
            this.batching=true;
            cast();
            this.finishBlock();
            this.casting=false;
            gl.enable(gl.CULL_FACE);
            gl.bindFramebuffer(gl.FRAMEBUFFER,null);
            gl.bindTexture(gl.TEXTURE_2D,a.tex);
            gl.viewport(0,0,gl.drawingBufferWidth,gl.drawingBufferHeight);
            this.active=this.stream=null;
        }
        this.shadow[3]=1;
    }
    use(key){
        if(this.active&&this.active.key===key)return this.active;
        const u=this.program(key),gl=this.gl;
        this.active=u;
        gl.useProgram(u.id); this.passes++;
        if(u.vp)gl.uniformMatrix4fv(u.vp,false,camera.vp);
        if(u.eye)gl.uniform3fv(u.eye,camera.eye);
        if(u.weather)gl.uniform4fv(u.weather,this.wind);
        if(u.subject)gl.uniform4fv(u.subject,this.subject||STYLE);
        if(u.light)gl.uniform3fv(u.light,this.sun);
        if(u.shadowOrigin)gl.uniform4fv(u.shadowOrigin,this.shadow);
        if(u.mural)gl.uniform1i(u.mural,0);
        if(u.tree)gl.uniform1i(u.tree,1);
        if(u.brush)gl.uniform1i(u.brush,2);
        if(u.sand)gl.uniform1i(u.sand,3);
        if(u.shadowAtlas)gl.uniform1i(u.shadowAtlas,4);
        if(u.page)gl.uniform1i(u.page,5);
        if(u.cape)gl.uniform1i(u.cape,6);
        if(u.copse)gl.uniform1i(u.copse,7);
        return u;
    }
    releaseMesh(name){
        const entry=this.cache[name];
        if(!entry)return;
        if(this.stream===entry)this.stream=null;
        this.gl.deleteBuffer(entry.verts);this.gl.deleteBuffer(entry.faces);
        this.resident-=entry.byteSize;
        delete this.cache[name];
    }
    arrive(room){
        const old=this.room;
        if(room===old)return;
        this.room=room;
        if(old==="tea")this.releaseMesh("blackTea");
        if(old==="shop"||old==="glaze"){
            this.releaseMesh("gold");
            if(room!=="shop")for(let n=0;n<3;n++)this.releaseMesh("drizzle"+n);
        }
        const key=old==="soda"?"seltzer":old==="honey"?"honeyBoat":old==="dining"?"dining":"";
        if(key&&this.labelImages[key]){
            this.gl.deleteTexture(this.labelImages[key]);delete this.labelImages[key];
        }
        this.sinceTrim=71;
    }
    trim(){
        if(++this.sinceTrim<72)return;
        this.sinceTrim=0;
        const budget=(this.low?9:13)*1048576;
        if(this.resident<=budget)return;
        const entries=Object.keys(this.cache).filter(k=>atlas.meshes[k]&&this.cache[k].used<frames-2);
        entries.sort((a,b)=>this.cache[a].used-this.cache[b].used);
        for(const k of entries){
            this.releaseMesh(k);
            if(this.resident<=budget*.91)break;
        }
    }
    uploadModel(name,m){
        const gl=this.gl;
        this.stream=null;
        const record={verts:this.buffer(gl.ARRAY_BUFFER,m.data),faces:this.buffer(gl.ELEMENT_ARRAY_BUFFER,m.idx),
                      stride:m.stride,count:m.idx.length,palette:m.palette,body:m.body,uv:m.hasUV};
        record.used=frames;
        record.byteSize=m.data.byteLength+m.idx.byteLength;
        this.resident+=record.byteSize;
        this.cache[name]=record;
        return record;
    }
    asset(name){
        const entry=this.cache[name]||this.uploadModel(name,decodeModel(name,this.cap));
        entry.used=frames;
        return entry;
    }
    bindMask(mask){
        const gl=this.gl,diff=mask^this.attributes;
        if(!diff)return;
        for(let i=0;i<5;i++)if(diff&(1<<i)){
            if(mask&(1<<i))gl.enableVertexAttribArray(i);
            else gl.disableVertexAttribArray(i);
        }
        this.attributes=mask;
    }
    streamMesh(m){
        if(this.stream===m)return;
        this.stream=m;
        const gl=this.gl,s=m.stride;
        this.bindMask(7|(m.uv?8:0)|(m.palette?16:0));
        gl.bindBuffer(gl.ARRAY_BUFFER,m.verts);
        gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,m.faces);
        gl.vertexAttribPointer(0,3,gl.FLOAT,false,s,0);
        gl.vertexAttribPointer(1,4,gl.BYTE,false,s,12);
        gl.vertexAttribPointer(2,4,gl.UNSIGNED_BYTE,true,s,16);
        if(m.uv)gl.vertexAttribPointer(3,2,gl.UNSIGNED_SHORT,true,s,20);
        if(m.palette)gl.vertexAttribPointer(4,3,gl.UNSIGNED_BYTE,false,s,s-4);
    }
    screen(){
        const gl=this.gl;
        if(this.stream!==this.quad){
            this.stream=this.quad;this.bindMask(1);
            gl.bindBuffer(gl.ARRAY_BUFFER,this.quad);
            gl.vertexAttribPointer(0,2,gl.FLOAT,false,0,0);
        }
        gl.drawArrays(gl.TRIANGLE_STRIP,0,4);
        this.draws++;this.tris+=2;
    }
    // The sky and ocean fill only the remaining pixels. Resolve before
    // the first translucent shadow or the end of an opaque scene.
    backdrop(){this.pendingSky=true}
    finishSky(){
        if(!this.pendingSky)return;
        this.pendingSky=false;
        const gl=this.gl;
        const u=this.use("sky");
        gl.uniformMatrix3fv(u.horizon,false,camera.sky);
        gl.depthMask(false); this.screen(); gl.depthMask(true);
    }
    cast(name,m){
        const mesh=this.asset(name),u=this.use("shade");
        this.gl.uniformMatrix4fv(u.model,false,m);
        this.streamMesh(mesh);this.draw(mesh.count);
    }
    draw(n,first=0){
        this.gl.drawElements(this.gl.TRIANGLES,n,this.gl.UNSIGNED_SHORT,first*2);
        this.draws++;this.tris+=n/3;
    }
    finishBlock(){
        if(!this.batching)return;
        this.blocks.flush(this);
        this.batching=false;
    }
    prop(name,m,style=STYLE,key="prop"){
        if(!this.casting&&key==='prop'&&atlas.meshes[name]&&!camera.seesBox(atlas.meshes[name],m))return;
        if(this.batching&&key==='prop'&&style===STYLE&&this.blocks.queue(this,name,m))return;
        if(this.casting){this.cast(name,m);return;}
        const mesh=this.asset(name),gl=this.gl,u=this.use(key);
        gl.uniformMatrix4fv(u.model,false,m);
        if(u.style)gl.uniform4fv(u.style,style);
        this.streamMesh(mesh);
        this.draw(mesh.count);
    }
    disc(m,rgba){
        this.finishSky();
        const gl=this.gl,u=this.use('contact');
        gl.enable(gl.BLEND);gl.disable(gl.CULL_FACE);gl.depthMask(false);
        gl.uniformMatrix4fv(u.model,false,m);
        gl.uniform4fv(u.style,rgba);
        this.screen();
        gl.disable(gl.BLEND);gl.enable(gl.CULL_FACE);gl.depthMask(true);
    }
    actor(actor,world,detail){
        const gl=this.gl;
        const dist=camera.project(world[12],world[13]+1.03,world[14]).depth;
        const edge=camera.focal/max(.1,dist);
        const tier=!detail?'Lo':actor.name==='man'&&(this.low||edge<389||stage.key==='chat'&&edge<520)?'Mid':'';
        const mesh=this.asset(actor.name+tier);
        this.streamMesh(mesh);
        const pose=actor.apply(mesh.palette);
        const draw=(key,offset,count)=>{
            const u=this.use(key);
            gl.uniformMatrix4fv(u.model,false,world);
            gl.uniform4fv(u.skin,pose);
            if(u.brim)gl.uniform4fv(u.brim,actor.brim);
            if(key==='pen')gl.uniform4f(u.style,1.56/view.w,1.56/view.h,0,0);
            if(key==='face'){
                gl.uniform4fv(u.glances,actor.gaze);gl.uniform4fv(u.expression,actor.face);
                gl.uniform4fv(u.character,actor.features);
                gl.uniform4fv(u.inflection,actor.sense);
                gl.uniform3fv(u.chestnut,actor.iris);gl.uniform3fv(u.brows,actor.brows);
                gl.uniform1f(u.wink,actor.wink);gl.uniform1f(u.flour_dab,actor.dab);
            }
            this.draw(count,offset);
        };
        if(detail&&!this.low&&tier!=='Mid'&&edge>165){
            gl.cullFace(gl.FRONT);
            draw('pen',0,mesh.count);
            gl.cullFace(gl.BACK);
        }
        draw('person',0,mesh.body);
        draw('face',mesh.body,mesh.count-mesh.body);
    }
}
