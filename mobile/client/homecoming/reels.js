// The mini tool never puts a data: or blob: address on a media element.
// Each stereo track is a chain of independently decodable local Opus
// strips. Keep at most two buffers per track, including a short overlap.
// The audio device is the clock, even while the paper UI sleeps.
function audioReady(firstControl=""){
    if(!book.volume)return;
    const C=window.AudioContext||window.webkitAudioContext;
    if(!mixer.context&&C){
        try{
            const ctx=new C();
            const master=ctx.createGain(),bus=ctx.createGain();
            bus.connect(master);master.gain.value=book.volume;
            master.connect(ctx.destination);
            for(const layer of mixer.loops){
                layer.gain=ctx.createGain();layer.gain.gain.value=0;layer.gain.connect(master);
            }
            mixer.context=ctx;mixer.master=master;mixer.bus=bus;
        }catch(ignore){}
    }
    const ctx=mixer.context;
    mixer.unlocked=true;mixer.canStream=!!ctx;
    if(!ctx)return;
    if(ctx.state!=="running"&&!mixer.muted){
        try{Promise.resolve(ctx.resume()).catch(()=>{})}catch(ignore){}
    }
    if(mixer.track===null){
        if(firstControl==="morning"&&book.story)homeTune();
        else cue("dawn","harbor");
    }
    tickMix(.016);
}
function pullReel(layer){
    const roll=layer.roll;
    if(!roll||roll.pending||roll.error||roll.nodes.length>=2)return;
    const ctx=mixer.context,score=cargo.reels,n=roll.next;
    const key=n?layer.name+"_"+n:layer.name;
    // A deferred script can still be arriving on the very first gesture.
    if(!cargo["s_"+key])return;
    roll.pending=true;
    unpackSound(key).then(b=>{
        if(layer.roll!==roll)return;
        roll.pending=false;
        if(!b){roll.error=true;return}
        const span=roll.sheet[n]/score.rate,lap=score.lap/score.rate;
        const now=ctx.currentTime;
        if(roll.when&&roll.when<now-.012)roll.late++;
        const start=max(roll.when,now+.012);
        const source=ctx.createBufferSource(),edge=ctx.createGain(),a=edge.gain;
        source.buffer=b;source.connect(edge);edge.connect(layer.gain);
        a.setValueAtTime(0,start);
        a.linearRampToValueAtTime(1,start+lap);
        a.setValueAtTime(1,start+span);
        a.linearRampToValueAtTime(0,start+span+lap);
        source.onended=()=>{
            if(layer.roll!==roll)return;
            source.disconnect();edge.disconnect();
            const k=roll.nodes.findIndex(a=>a.source===source);
            if(k>=0)roll.nodes.splice(k,1);
            pullReel(layer);
        };
        roll.nodes.push({source,edge});
        roll.when=start+span;
        roll.next=(n+1)%roll.sheet.length;
        roll.count++;
        source.start(start,0,span+lap);
        pullReel(layer);
    }).catch(()=>{roll.pending=false;roll.error=true});
}
function changeReel(layer,name){
    const old=layer.roll;
    layer.roll=null;
    if(old)for(const pair of old.nodes){
        pair.source.onended=null;
        try{pair.source.stop()}catch(ignore){}
        pair.source.disconnect();pair.edge.disconnect();
    }
    layer.name=name;layer.level=0;
    if(layer.gain)layer.gain.gain.value=0;
    if(!name||!cargo.reels)return;
    const sheet=cargo.reels.sheets[name];
    if(sheet)layer.roll={sheet,nodes:[],pending:false,next:0,when:0,count:0,late:0};
}
function tickMix(dt){
    mixer.blending=false;
    if(!mixer.unlocked||!mixer.context||mixer.muted||!book.volume)return;
    const soft=!!mixer.voice||stage.key==="chat";
    for(let i=0;i<2;i++){
        const layer=mixer.loops[i],wish=(i?mixer.ambient:mixer.track)||"";
        if((layer.name!==wish||wish&&!layer.roll&&cargo.reels)&&layer.level<.014)
            changeReel(layer,wish);
        const live=!!(wish&&layer.roll&&layer.name===wish);
        if(live)pullReel(layer);
        const target=i?(wish==="hearth"?.188:.217):(mixer.base||0);
        const to=live?(soft?target*.43:target):0;
        layer.level=lerp(layer.level,to,follow(live?2.6:7.17,dt));
        layer.gain.gain.value=layer.level;
        if(wish!==layer.name||abs(layer.level-to)>.002)mixer.blending=true;
    }
}
function setAudioVolume(level){
    book.volume=level;
    if(mixer.master)mixer.master.gain.value=level;
    if(level)audioReady();
    else if(mixer.context){
        for(const layer of mixer.loops)changeReel(layer,"");
        hush();
    }
}
function quietAudio(hide){
    mixer.muted=hide;
    const ctx=mixer.context;
    if(!ctx)return;
    try{Promise.resolve(hide?ctx.suspend():ctx.resume()).catch(()=>{})}catch(ignore){}
}
