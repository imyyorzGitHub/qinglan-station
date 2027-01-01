// The short effects and dialogue are shared. Streaming music never
// occupies the effect cache, even when the decoder is shared.
const mixer={
    context:null,master:null,bus:null,unlocked:false,muted:false,
    cache:new Map(),playing:new Set(),voice:null,line:0,nextBird:8.9,
    loops:[{level:0},{level:0}],track:null,ambient:"",speech:null,asked:0,
    decoded:0,missing:0,canStream:null
};
function cue(track,ambient,volume=.388){
    mixer.track=track||"";mixer.ambient=ambient||"";mixer.base=volume;
}
function unpackSound(name){
    const content=cargo["s_"+name],ctx=mixer.context;
    if(!ctx||!content)return Promise.resolve(null);
    return new Promise(resolve=>{
        let complete=false;
        const finish=buffer=>{
            if(complete)return;
            complete=true;
            if(buffer)mixer.decoded++;else mixer.missing++;
            resolve(buffer);
        };
        // Web Audio may both invoke the legacy callbacks and return a
        // rejected Promise for the same unsupported input. Settle once.
        try{
            const data=decodeSpans(content);
            const pending=ctx.decodeAudioData(data.buffer,finish,()=>finish(null));
            if(pending&&typeof pending.then==="function")pending.then(finish,()=>finish(null));
        }catch(ignore){finish(null)}
    });
}
function decodeEffect(name){
    if(mixer.cache.has(name))return mixer.cache.get(name);
    if(!mixer.context||!cargo["s_"+name])return Promise.resolve(null);
    const promise=unpackSound(name);
    mixer.cache.set(name,promise);
    if(mixer.cache.size>23)mixer.cache.delete(mixer.cache.keys().next().value);
    return promise;
}
function playCue(key,volume=1,pitch=1,line=0){
    const ctx=mixer.context;
    if(!ctx||!book.volume||mixer.muted)return;
    const when=performance.now();
    decodeEffect(key).then(buffer=>{
        if(!buffer||mixer.muted||!book.volume)return;
        if(line?line!==mixer.line:mixer.playing.size>=9||performance.now()-when>660)return;
        const source=ctx.createBufferSource(),g=ctx.createGain();
        source.buffer=buffer;source.playbackRate.value=pitch;
        g.gain.value=volume*(line?1.18:((cargo.volumes||{})[key]||.481));
        source.connect(g);g.connect(mixer.bus);
        mixer.playing.add(source);
        source.onended=()=>{
            mixer.playing.delete(source);
            if(mixer.voice===source)mixer.voice=null;
            source.disconnect();g.disconnect();
        };
        if(line){mixer.voice=source;mixer.asked=ctx.currentTime}
        source.start();
    });
}
function hush(){
    mixer.line++;
    if(mixer.voice){
        try{mixer.voice.stop()}catch(ignore){}
        mixer.voice=null;
    }
    mixer.speech=null;
}
function sayLine(id,text){
    hush();
    const bank=atlas.voices[id],data=bank&&bank[text];
    if(!data)return;
    mixer.speech=data;
    playCue(data[0],1,1,mixer.line);
}
function mouth(t,text){
    const line=mixer.speech;
    if(line&&mixer.voice){
        const ms=(mixer.context.currentTime-mixer.asked)*1000;
        for(let i=1;i<line.length;i++){
            const values=line[i][1];
            if(ms<values[0]||ms>values[values.length-1])continue;
            const sounds=line[i][0].split(' ');
            for(let j=1;j<values.length;j++)if(ms<values[j]){
                const x=(ms-values[j-1])/(values[j]-values[j-1]);
                const vowel=sounds[j-1]||'I';
                const wide=vowel.indexOf('W')>=0||vowel.indexOf('O')>=0;
                const shut=vowel.charAt(0)==='C'?ramp(.27,.48,x):1;
                return {mouth:(.277+.583*sin(Math.PI*x))*shut,purse:wide?.759:.116,beat:sin(Math.PI*x)*shut};
            }
        }
        return {};
    }
    if(t>.41+text.length*.146)return {};
    const z=abs(sin(12.632*t)+.257*sin(t*23.441));
    return {mouth:.622*z,purse:.417+.35*sin(t*7.735),beat:z*.831};
}
