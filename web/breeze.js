// A second, very small WebGL context. It is owned by this worker and
// released as soon as the first real Godot frame covers the roof.
const basic=[
`#version 300 es
precision highp float;
layout(location=0) in vec3 point;
layout(location=1) in vec3 N;
layout(location=3) in vec4 COLOR;
uniform mat4 MODEL_MATRIX, camera;
uniform float now;
uniform int layer;
out vec3 world, normal, pigment;
void main(){
    vec3 p=point;
    if(layer==2){
        float h=smoothstep(.10,.37,p.y);
        p.x+=.019*h*sin(p.y*7.+now*2.3);
        p.z+=.009*h*sin(p.x*12.+now*3.01);
    }
    vec4 w=MODEL_MATRIX*vec4(p,1.);
    normal=normalize(mat3(MODEL_MATRIX)*N);
    world=w.xyz;
    pigment=COLOR.rgb;
    gl_Position=camera*w;
}`,
`#version 300 es
precision highp float;
precision highp int;
uniform vec3 tabby, pads[4];
uniform float horizon;
uniform int layer;
in vec3 world, normal, pigment;
out vec4 pixel;
float dust(vec2 q){
    vec3 p=fract(q.xyx*vec3(.1031,.1337,.1037));
    p+=dot(p,p.yzx+31.32);return fract((p.x+p.y)*p.z);
}
float grain(vec2 q){
    vec2 f=fract(q),a=floor(q);
    f=f*f*(3.-2.*f);
    return mix(mix(dust(a),dust(a+vec2(1,0)),f.x),mix(dust(a+vec2(0,1)),dust(a+vec2(1.)),f.x),f.y);
}
float penumbra(vec2 p,vec2 size){
    float d=dot(p/size,p/size);
    return 1.-smoothstep(.025,1.,d);
}
void main(){
    if(layer==3){pixel=vec4(min(vec3(1.),pigment*1.18),1.);return;}
    vec3 n=normalize(normal);
    if(!gl_FrontFacing)n=-n;
    vec3 l=normalize(vec3(-.46,.91,.37));
    float light=.77*smoothstep(-.22,.62,dot(n,l))+.23*smoothstep(-.48,.89,n.y);
    vec3 tone=mix(vec3(.642,.596,.657),vec3(1.129,1.042,.914),light);
    vec3 color=pigment*tone;
    if(layer==0){
        vec2 at=world.xz;
        float wood=1.-smoothstep(.167,.196,world.z);
        float streak=grain(vec2(at.x*14.,at.y*127.+sin(at.x*14.)*.28));
        float fleck=grain(at*106.)-.51;
        color+=vec3(.091,.07,.051)*(grain(at*16.)-.49+.64*fleck+wood*.83*(streak-.523));
        float h=tabby.z;
        vec2 c=at-vec2(tabby.x,0);
        vec2 body=vec2(dot(c,vec2(sin(tabby.y),cos(tabby.y))),dot(c,vec2(cos(tabby.y),-sin(tabby.y))));
        float shade=.28*penumbra(c-vec2(.11,-.096)*(1.+h),vec2(.388,.218));
        shade+=.42*penumbra(body-vec2(.028,.0),vec2(.344,.178))*(1.-smoothstep(.0,.22,h));
        // Four small occlusion ellipses follow individual points of support.
        if(abs(c.x)<.41&&abs(at.y)<.3){
            for(int i=0;i<4;i++){
                vec3 paw=pads[i];
                vec2 p=at-paw.xz-vec2(.012,-.009);
                shade+=.583*penumbra(p,vec2(.072,.061))*(1.-smoothstep(0.,.075,paw.y));
            }
        }
        float vase=horizon-abs(at.x);
        shade+=.42*penumbra(vec2(vase-.129,at.y+.08),vec2(.233,.223));
        color*=1.-min(.68,shade)*vec3(.817,.881,.66);
        color+=.036*max(.0,n.y);
    }else{
        color+=vec3(.06,.041,.022)*pow(max(0.,dot(n,normalize(l+vec3(0.,0.,1.)))),11.);
        color*=mix(.744,1.,smoothstep(-.044,.117,world.y));
    }
    pixel=vec4(color,1.);
}`];

let board, gl, bodies, glass, width, height, slow=false, stopped=false;
let awake=0, fence=null;
let t0=0, period=1000/47, camera, opt, kit=new Companion(), frames=0;
const tilt=.204, horizon=.777;
function program(code){
    const pipe=gl.createProgram();
    for (let j=0;j<2;j++){
        const shader=gl.createShader(j?gl.FRAGMENT_SHADER:gl.VERTEX_SHADER);
        gl.shaderSource(shader,code[j]);
        gl.compileShader(shader);
        if(!gl.getShaderParameter(shader,gl.COMPILE_STATUS))throw new Error(gl.getShaderInfoLog(shader));
        gl.attachShader(pipe,shader);
        gl.deleteShader(shader);
    }
    gl.linkProgram(pipe);
    if(!gl.getProgramParameter(pipe,gl.LINK_STATUS))throw new Error(gl.getProgramInfoLog(pipe));
    const uniforms={};
    for(let j=0;j<gl.getProgramParameter(pipe,gl.ACTIVE_UNIFORMS);j++){
        const name=gl.getActiveUniform(pipe,j).name;
        uniforms[name]=gl.getUniformLocation(pipe,name);
    }
    return {pipe,u:uniforms};
}
function mesh(bytes){
    const deck=gl.createBuffer(),dictionary={};
    gl.bindBuffer(gl.ARRAY_BUFFER,deck);
    gl.bufferData(gl.ARRAY_BUFFER,bytes,gl.STATIC_DRAW);
    const triangles=gl.createBuffer();
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,triangles);
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,bytes,gl.STATIC_DRAW);
    // WebGL requires distinct objects for index and vertex buffers.
    for(const [name,[start,offset,count]] of Object.entries(art.layout)){
        const vao=gl.createVertexArray();
        gl.bindVertexArray(vao);
        gl.bindBuffer(gl.ARRAY_BUFFER,deck);
        gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,triangles);
        for(const [i,n,type,where] of [[0,3,gl.SHORT,0],[1,3,gl.BYTE,6],[2,1,gl.UNSIGNED_BYTE,9],[3,4,gl.UNSIGNED_BYTE,10]]){
            gl.enableVertexAttribArray(i);
            gl.vertexAttribPointer(i,n,type,true,16,start+where);
        }
        dictionary[name]={vao,count,offset};
    }
    gl.bindVertexArray(null);
    return dictionary;
}
function measure(initial=false){
    const ratio=opt.w/opt.h;
    height=min(2.038,max(1.681,2.58/ratio));
    width=height*ratio;
    kit.confine(width,initial);
    const maxH=slow&&!opt.still?492:1170;
    const scale=min(opt.dpr,maxH/opt.h,2150/opt.w);
    board.width=Math.ceil(opt.w*scale);
    board.height=Math.ceil(opt.h*scale);
    gl.viewport(0,0,board.width,board.height);
    const s=sin(tilt),c=cos(tilt);
    camera=matrix([2/width,0,0],[0,2*c/height,-.476*s],[0,-2*s/height,-.476*c],[0,1-2*horizon,0]);
}
function use(effect){
    gl.useProgram(effect.pipe);
    gl.uniformMatrix4fv(effect.u.camera,false,camera);
    return effect.u;
}
function draw(effect,name,model){
    const {vao,count,offset}=bodies[name];
    gl.uniformMatrix4fv(effect.MODEL_MATRIX,false,model);
    gl.bindVertexArray(vao);
    gl.drawElements(gl.TRIANGLES,count,gl.UNSIGNED_SHORT,offset);
}
function ridge(t){
    const u=use(glass.tile);
    gl.disable(gl.CULL_FACE);
    gl.uniform1f(u.now,t);
    gl.uniform1f(u.horizon,width/2);
    gl.uniform3f(u.tabby,kit.x,kit.yaw,kit.y);
    gl.uniform3fv(u['pads[0]'],kit.paws.flatMap(foot=>foot.world));
    gl.uniform1i(u.layer,0);
    const half=Math.ceil((width-.96)/1.92);
    for(let j=-half;j<=half;j++)draw(u,'Ridge_Bisque',place(j*.96));
    for(const side of [1,-1]){
        const origin=place(-side*(width*.5-.099),0,0,0,-.181*side);
        const name=side===1?'Primrose':'Holly';
        gl.uniform1i(u.layer,1);
        draw(u,name+'_Furnish',origin);
        gl.uniform1i(u.layer,2);
        draw(u,name+'_Leaves',origin);
    }
    gl.uniform1i(u.layer,3);
    draw(u,'Tuft_Glint',place(...kit.tuft,.261*sin(t*2.1),.169*t,-.327+.26*sin(t*1.71)-.32*kit.wind,1.29));
    for(const m of kit.specks)draw(u,'Tuft_Glint',place(...m.p,-m.a,m.a+.31,m.a*1.92,m.size*ease(.0,.43,m.life)));
    gl.enable(gl.CULL_FACE);
}
function animal(t){
    const e=use(glass.fur), legBones=['upper_leg','lower_leg','stocking','slippers'];
    const {yaw,x,y,gait,trot,wind,crouch,flight,neck,pitch,tilt,pet,phase,scoop}=kit;
    let stride=TAU*phase;
    const wave=.5-.5*cos(2*stride-2.714);
    const arch=.0054*gait*trot*(1-2*wave);
    const lift=gait*lerp(.002+.007*wave,-.002+.026*wave,trot)+.0033*sin(t*2.97)-.047*crouch+.023*pet;
    const lean=.036*gait*cos(stride+.31)+.101*crouch-.22*scoop-.116*pet;
    const root=place(x,y,0,0,yaw);
    const body=prod(root,place(0,.207+lift,0,lean,.04*gait*sin(stride),.032*gait*sin(stride-1.13)));
    const head=prod(body,place(0,.142,.188,pitch-.47*lean,neck,tilt));
    gl.uniform1i(e.limb,0);
    gl.uniform1i(e.spine,1);
    gl.uniform2f(e.arch,arch,arch*1.34);
    draw(e,'Wheat',body);
    gl.uniform1i(e.spine,0);
    draw(e,'Buckwheat',prod(body,place(0,.065,.234,gait*.111*cos(stride),0,kit.bell+.055*sin(t*3.211))));
    gl.uniform1i(e.plume,1);
    gl.uniform2f(e.sweep,sin(2.296*t+.413)+wind,.62*cos(2.617*t)+.3*pet);
    draw(e,'Plume',prod(body,place(0,.033+arch*.291,-.152+arch*1.3,.2+.14*cos(3.21*t)-.81*gait,.616*sin(t*2.47),.341*cos(t*2.87))));
    gl.uniform1i(e.plume,0);
    gl.uniform1i(e.tabby,1);
    gl.uniform2f(e.whisk,.39*sin(t*2.74)+pet+wind,.63*cos(t*2.56)+wind);
    draw(e,'Kitten',head);
    gl.uniform1i(e.tabby,0);
    for(const s of [-1,1]){
        const flick=.23*max(0,sin(t*4.73+2*s))**12+.27*pet+.187*wind;
        draw(e,s===1?'EarL':'EarR',prod(head,place(.083*s,.091,-.006,.041*pet,.053*s*sin(t*4.17),s*(.039+flick))));
    }
    for(const foot of kit.paws){
        const {front:f,side:s}=foot;
        const poses=leg(kit,foot,lift,arch);
        for(let j=0;j<4;j++)gl.uniformMatrix4fv(e[legBones[j]],false,poses[j]);
        gl.uniform1i(e.limb,f?1:2);
        draw(e,f?'Paw':'Hind',prod(root,f?place(.056*s,.206,.114):place(.062*s,.21,-.119)));
    }
    const eye=use(glass.eye);
    gl.uniform4f(eye.expression,...kit.gaze,kit.lid,0.);
    gl.uniform1f(eye.pupil,.613+.104*ease(.04,.94,kit.heart)+.057*kit.flight);
    draw(eye,'Stare',head);
}
function present(){
    gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
    ridge(kit.time);animal(kit.time);
    gl.bindVertexArray(null);
    if(++frames===1){
        const err=gl.getError();
        if(err)throw new Error('first light '+err);
        awake=performance.now();
        postMessage({event:'ready',software:slow});
    }
}
function frame(now){
    if(stopped)return;
    // Software WebGL shares a CPU with the 3D town. Keep just one
    // pending roof frame, and let the cat idle during a long frame.
    const busy=slow && now-awake>554;
    if(frames===0||now-t0>=(busy?248:period)-1.3){
        if(fence){
            if(gl.clientWaitSync(fence,0,0)===gl.TIMEOUT_EXPIRED){
                self.requestAnimationFrame(frame);
                return;
            }
            gl.deleteSync(fence);
            fence=null;
        }
        const seconds=clamp((now-t0)*.001,.0,busy ? .041 : .077);
        t0=now;
        let left=seconds;
        const before=kit.catches;
        while(left>1e-5){
            const dt=min(.0125,left);
            kit.tick(dt,opt.still);
            left-=dt;
        }
        if(before!==kit.catches)postMessage({event:'caught',playing:kit.won});
        present();
        if(slow&&!opt.still){
            fence=gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE,0);
            gl.flush();
        }
    }
    if(!opt.still)self.requestAnimationFrame(frame);
}
async function boot(msg){
    board=msg.board;
    opt=msg.options;
    gl=board.getContext('webgl2',{antialias:true,depth:true,alpha:true,premultipliedAlpha:true,preserveDrawingBuffer:false,powerPreference:'low-power'});
    if(!gl)throw new Error('no WebGL2 on the eaves');
    const response=await fetch('sill.bin'+self.location.search);
    if(!response.ok)throw new Error('roof '+response.status);
    const bytes=await response.arrayBuffer();
    if(stopped)return;
    const info=gl.getExtension('WEBGL_debug_renderer_info');
    slow=!!info&&/swiftshader|llvmpipe|softpipe|software rasterizer/i.test(String(gl.getParameter(info.UNMASKED_RENDERER_WEBGL)));
    period=slow?1000/20:1000/60;
    measure(true);
    bodies=mesh(bytes);
    glass={fur:program(art.coat),eye:program(art.eyes),tile:program(basic)};
    gl.clearColor(0,0,0,0);
    gl.enable(gl.DEPTH_TEST);
    gl.enable(gl.CULL_FACE);
    gl.depthFunc(gl.LEQUAL);
    gl.frontFace(gl.CCW);
    t0=performance.now();
    frame(t0);
}
onmessage=({data:m})=>{
    if(m.task==='boot'){
        boot(m).catch(err=>postMessage({event:'fallback',reason:String(err)}));
    }else if(m.task==='leave'){
        stopped=true;
        if(fence)gl.deleteSync(fence);
        if(gl)gl.getExtension('WEBGL_lose_context')?.loseContext();
        self.close();
    }else if(!stopped){
        awake=performance.now();
        if(m.task==='size'){
            opt=m.options;
            if(!glass)return;
            measure(false);
            if(opt.still)present();
        }else if(glass&&m.task==='point'&&!opt.still){
            const response=kit.point((m.x-.5)*width,(horizon-m.y)*height/cos(tilt),m.press);
            if(response)postMessage({event:response});
        }
    }
};
