// Pose interpolation on the original joint hierarchy. Body, eyes, accessories
// and a parcel all use the same world transform, even mid-stride.
const cast=Object.create(null);
const armBone=/^(Arm|Fore|Hand|Index|Middle|Ring|Little|Thumb)(Tip)?[LR]$/;
const neutral=[0,0,0,1,0,0,0];
const actorName={man:"小满",lin:"外婆",tao:"陶叔",lan:"妈妈",gu:"顾先生",pu:"阿浦",zhu:"阿珠",su:"阿穗",cat:"麦粒"};
const actorSizes={man:1,lin:.99,tao:1.173,lan:1.167,pu:.896,gu:1.164,zhu:.917,su:1.048};
class Person {
    constructor(name){
        this.name=name;
        this.size=actorSizes[name];
        this.rig=atlas.rigs[name];
        const profile=atlas.people[name];
        this.features=[profile[0],profile[1],profile[2],0];
        this.iris=color(profile[3]);
        this.brows=color(profile[4]);
        this.gaze=[0,0,0,0];this.face=[0,0,0,0];this.sense=[0,0,0,0];
        this.wink=0;this.dab=0;
        this.brim=[0,0,0,0];
        this.bind=[];
        this.global=[];
        this.local=[];
        this.q=[];
        this.sample=neutral.slice();
        this.joints={};this.mapping=[];
        this.phase=(atlas.people[name][0]*7.12)%1;
        for(const [bone,id,x,y,z] of this.rig){
            // The base Godot clip has no skirt joints. These two extra
            // joints on skirted neighbours pivot at the same hip as the
            // corresponding thigh. A still skirt clips on a long stride.
            const mapped=name==="su"&&book.dawn?bone.replace(/^Pleat([LR])$/,"Thigh$1"):bone;
            this.mapping.push(atlas.bones.indexOf(mapped));
            this.joints[bone]=this.bind.length;
            const prev=id>=0?this.bind[id]:[0,0,0];
            this.bind.push([x+prev[0],y+prev[1],z+prev[2]]);
            this.local.push(new Float32Array(16));
            this.global.push(new Float32Array(16));
            this.q.push(neutral.slice());
        }
        this.initial=true;
        this.count=0;
    }
    apply(palette){
        if(this.count!==palette.bones.length){
            this.count=palette.bones.length;
            this.rows=new Float32Array(12*this.count);
        }
        let p=0;
        for(const k of palette.bones){
            const a=this.global[k],t=this.bind[k];
            for(let j=0;j<3;j++){
                this.rows[p++]=a[j];
                this.rows[p++]=a[j+4];
                this.rows[p++]=a[j+8];
                this.rows[p++]=a[12+j]-a[j]*t[0]-a[j+4]*t[1]-a[j+8]*t[2];
            }
        }
        return this.rows;
    }
    bone(tag){
        const k=this.joints[tag];
        return product(this.world,this.global[k===undefined?this.joints.Head:k]);
    }
    animate(world,time,dt,opt){
        this.world=world;
        const key=opt.action||'idle';
        const clip=clips[this.name+'_'+key]||clips[key];
        const tick=opt.phase===undefined?mod(time/clip.duration+this.phase,1):opt.phase;
        const len=clip.length,f=clamp(tick)*(opt.once?len-1:len);
        const index=floor(f),t=f-index,a=index%len*clip.width,b=(index+1)%len*clip.width;
        const transition=this.initial||opt.snap?1:follow(opt.motion||26,dt);
        // A carried prop still follows the running spine and the wrist
        // sockets. Only the local joints below each shoulder use the grip.
        const grip=opt.arms&&(clips[this.name+"_"+opt.arms]||clips[opt.arms]);
        const tickGrip=grip?mod(time/grip.duration,1)*grip.length:0;
        const temp=this.sample;
        for(let i=0;i<this.rig.length;i++){
            const rig=this.rig[i],id=this.mapping[i];
            if(id!==-1){
                if(grip&&armBone.test(rig[0])){
                    const j=floor(tickGrip);
                    sampleBone(temp,grip,id,j*grip.width,(j+1)%grip.length*grip.width,tickGrip-j);
                }else sampleBone(temp,clip,id,a,b,t);
                const pleat=rig[0]==="PleatR"||rig[0]==="PleatL";
                if(key==="run"&&grip&&this.joints.PleatR!==undefined&&
                    (pleat||rig[0]==="ThighR"||rig[0]==="ThighL")){
                    // Leave every support phase intact. A messenger carrying
                    // glass lifts the free knee less than a sprinting child.
                    const lift=-(temp[0]*temp[3]+temp[1]*temp[2])*2;
                    slerpFast(temp,neutral,temp,1-.229*ramp(.8,.932,lift));
                }
                if(pleat){
                    // The hem bridges both knees. Follow some of the hip
                    // rotation, then let the leading knee push it forward.
                    const bend=clamp(-2*(temp[0]*temp[3]+temp[1]*temp[2]));
                    slerpFast(temp,neutral,temp,.49);
                    temp[5]-=.042*bend*bend;
                    temp[6]+=.213*bend*bend;
                }
                slerpFast(this.q[i],this.q[i],temp,transition);
            }
            const q=this.q[i],m=this.local[i];
            quatToMatrix(m,q,rig[2]+q[4],rig[3]+q[5],rig[4]+q[6]);
            let local=m;
            if(rig[0]==='Head'&&(opt.tilt||opt.turn||opt.cock)){
                local=product(m,trs(0,0,0,opt.turn||0,1,opt.tilt||0,opt.cock||0));
            }
            if(rig[1]<0)this.global[i].set(local);
            else product(this.global[rig[1]],local,this.global[i]);
            // The brass rivet compresses after each impact. Follow its new
            // height before the fingers inherit the wrist position.
            if(opt.rivet&&rig[0]==="HandR")this.global[i][13]-=opt.rivet/this.size;
        }
        if(this.name==='man'){
            this.brim=point(this.bone('Hat'),0,.015,0);
            this.brim.push(1);
        }
        const day=time+10*this.phase;
        const blink=1-ramp(.018,.117,abs(mod(day,3.83)-1.68));
        const pupil=mod(day,3.9)<.85?-.181:.061;
        const breathe=.026*sin(day*3.56);
        const joy=opt.joy||0;
        this.gaze[0]=(opt.eyes||0)+pupil;this.gaze[1]=(opt.up||0)+breathe;
        this.gaze[2]=max(opt.blink||0,blink);
        this.gaze[3]=joy;
        this.face[0]=opt.mouth||0;this.face[1]=opt.purse||0;
        this.face[2]=opt.wonder||0;this.face[3]=opt.focus||0;
        this.sense[0]=opt.worry||0;this.sense[1]=opt.will||0;this.sense[2]=opt.hope||0;
        this.sense[3]=opt.beat||0;
        this.wink=opt.wink||0;
        this.dab=opt.flour||0;
        this.initial=false;
    }
}
function person(id){
    return cast[id]||(cast[id]=new Person(id));
}
function showActor(r,id,x,y,z,yaw,dt,opt={}){
    const actor=person(id),s=actor.size*(opt.size||1);
    const m=trs(x,y,z,yaw,s,opt.pitch||0,opt.lean||0);
    actor.animate(m,r.wind[0],dt,opt);
    if(!opt.noShadow)r.disc(trs(x,y+.012,z,yaw,.531*s,0,0,1,.4*s),[.142,.072,.14,.477]);
    r.actor(actor,m,!!opt.close);
    return actor;
}
function kitten(r,x,y,z,yaw,speed=0,stroke=0,size=1){
    const t=r.wind[0],sit=sin(2.7*t);
    const walk=clamp(speed*.7);
    const step=sin(t*12),lift=abs(step)*walk;
    const base=trs(x,y,z,yaw,size);
    const back=product(base,trs(0,.207+.004*sit+.036*lift-.025*stroke,0,0,1,.046*step*walk));
    const head=product(back,trs(0,.142,.188,.181*sin(t*1.41)+.174*stroke,1,-.117+.061*sin(t*2.84)+.224*stroke,.067*sin(2.28*t)));
    r.disc(product(base,trs(0,.011,0,0,.38,0,0,1,.46)),[.09,.077,.13,.384]);
    const small=dist2eye(x,z)>3.31;
    const trim=small&&(r.low||stage.key==="town"&&dist2eye(x,z)>4.671)?"Lo":"";
    r.prop(small?"WheatLo":"Wheat",back);
    if(!small)r.prop("Buckwheat",product(back,trs(0,.065,.234)));
    r.prop(small?"KittenLo":"Kitten",head);
    const close=max(stroke,1-ramp(.057,.152,abs(mod(t,4.18)-1.33)));
    r.prop("Stare"+trim,product(head,trs(0,.026*close,0,0,1,0,0,1-.883*close,1)),[1,1,1,4]);
    r.prop(small?'PlumeLo':"Plume",product(back,trs(0,.033,-.152,cos(t*2.74)*.26,1,-.16+.19*sin(t*2.6),sin(t*2.7)*.41)));
    for(const k of [-1,1]){
        r.prop((k<0?"EarR":"EarL")+trim,product(head,trs(.083*k,.091,-.006,0,1,
                          .074*sin(t*4+k),k*(-.055-.231*stroke+.112*pow(max(0,cos(t*4+k)),12)))));
        r.prop("Paw"+trim,product(base,trs(.056*k,.206+max(0,cos(t*12)*k)*.063*walk,.114,0,1,k*step*.526*walk)));
        r.prop("Hind"+trim,product(base,trs(.062*k,.21+max(0,-cos(t*12)*k)*.063*walk,-.119,0,1,-k*step*.526*walk)));
    }
}
