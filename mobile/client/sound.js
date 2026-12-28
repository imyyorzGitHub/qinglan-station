// Original recordings from the Godot edition. Decode short effects only as
// they are touched. Long cues stream from one local media element per layer.
const mixer={
    context:null,master:null,bus:null,unlocked:false,muted:false,
    cache:new Map(),playing:new Set(),voice:null,line:0,nextBird:8.9,
    loops:[{level:0},{level:0}],track:null,ambient:"",speech:null,asked:0,
    decoded:0,missing:0,canStream:null
};
function audioReady(firstControl=""){
    // This may be the only gesture before a long cutscene. Authorize the
    // audio context now, even if the last local sound script is still loading.
    if(book.volume===0)return;
    if(mixer.canStream===null){
        try{
            const audio=new Audio();
            mixer.canStream=!!(audio.canPlayType('audio/ogg; codecs="opus"')||audio.canPlayType("audio/ogg"));
        }
        catch(ignore){mixer.canStream=false}
    }
    const C=window.AudioContext||window.webkitAudioContext;
    if(!mixer.context&&C){
        try{
            const ctx=new C();
            mixer.context=ctx;
            mixer.master=ctx.createGain();mixer.master.gain.value=book.volume;
            mixer.master.connect(ctx.destination);
            mixer.bus=ctx.createGain();mixer.bus.connect(mixer.master);
        }catch(ignore){}
    }
    if(mixer.context&&mixer.context.state!=='running'){
        try{Promise.resolve(mixer.context.resume()).catch(()=>{})}catch(ignore){}
    }
    // Unbranded embedded builds may ship with no supported audio decoder. Never
    // prevent the subtitles, controls or signed storage from starting.
    mixer.unlocked=true;
    if(!mixer.canStream)return;
    for(const layer of mixer.loops){
        if(!layer.audio){
            const sound=new Audio();
            sound.setAttribute("playsinline","");
            sound.preload="auto";sound.loop=true;
            layer.audio=sound;
            if(mixer.context){
                try{
                    const node=mixer.context.createMediaElementSource(sound);
                    layer.gain=mixer.context.createGain();
                    layer.gain.gain.value=0;
                    node.connect(layer.gain);layer.gain.connect(mixer.master);
                }catch(ignore){}
            }
        }
        if(layer.audio.paused&&layer.url&&!layer.pending&&!layer.audio.error)tryPlay(layer);
    }
    // On the first tap of a resumed session the user gesture must unlock
    // *today's* two layers. Starting the title track only to discard it on
    // release can cancel an in-flight local media decode on a slow WebView.
    if(mixer.track===null){
        if(firstControl==="begin"&&book.story)homeTune();
        else if(firstControl==="tickets")boothMusic();
        else cue("dawn","harbor");
    }
    tickMix(.016);
}
function tryPlay(layer){
    if(!layer.audio||!layer.url||mixer.muted||!book.volume)return;
    try{
        const src=layer.url;
        layer.pending=true;
        Promise.resolve(layer.audio.play()).catch(()=>{}).then(()=>{
            if(layer.url===src)layer.pending=false;
        });
    }catch(ignore){layer.pending=false}
}
function releaseLayer(layer){
    layer.audio.onerror=null;layer.pending=false;
    if(!layer.url)return;
    layer.audio.pause();
    layer.audio.removeAttribute("src");
    layer.audio.load();
    if(layer.object)URL.revokeObjectURL(layer.url);
    layer.object=false;
    layer.url=null;
}
function loadLayer(layer,wish,inline=false){
    releaseLayer(layer);
    layer.name=wish;
    const data=cargo["s_"+wish];
    if(!wish||!data)return;
    // Some WebKit hosts pass even local blob: requests through the offline
    // network gate. Reuse the encoded bytes as a media source in that case.
    // Every non-final part is a multiple of three bytes (no base64 padding).
    if(!inline&&navigator.onLine!==false&&window.URL&&URL.createObjectURL){
        try{
            const blob=new Blob([decodeSpans(data)],{type:"audio/ogg"});
            layer.url=URL.createObjectURL(blob);
            layer.object=true;
        }catch(ignore){}
    }
    if(layer.object){
        layer.audio.onerror=()=>{
            if(layer.object&&layer.name===wish&&layer.audio.error)loadLayer(layer,wish,true);
        };
    }else layer.url="data:audio/ogg;base64,"+data.join("");
    layer.started=performance.now();
    layer.audio.src=layer.url;
    tryPlay(layer);
}
function cue(track,ambient,volume=.388){
    mixer.track=track||"";mixer.ambient=ambient||"";mixer.base=volume;
}
function tickMix(dt){
    mixer.blending=false;
    if(!mixer.unlocked||!mixer.canStream||mixer.muted||!book.volume)return;
    const soft=!!mixer.voice||stage.key==="chat";
    for(let i=0;i<2;i++){
        const layer=mixer.loops[i],wish=i?mixer.ambient:mixer.track;
        const target=i?(wish==="hearth"?.188:.217):(mixer.base||0);
        // A silent layer with the requested name can be waiting for its
        // deferred data. Recheck only the current scene, never replay old cues.
        const arrived=wish&&!layer.url&&cargo["s_"+wish];
        if((wish!==layer.name||arrived)&&layer.level<.014){
            // Very fast visits can change scene again before the local
            // audio decoder has opened. Coalesce these into the last cue.
            // A stalled or unsupported source must never hold up a scene.
            const opening=layer.url&&!layer.audio.error&&layer.audio.readyState<2&&
                performance.now()-layer.started<180;
            if(!opening)loadLayer(layer,wish);
        }
        const active=layer.name===wish&&wish&&layer.url;
        const to=active?(soft?target*.43:target):0;
        layer.level=lerp(layer.level,to,follow(active?2.6:7.17,dt));
        if((wish||"")!==(layer.name||"")||abs(layer.level-to)>.002)mixer.blending=true;
        if(layer.gain)layer.gain.gain.value=layer.level;
        else layer.audio.volume=clamp(layer.level*book.volume);
    }
}
function setAudioVolume(level){
    book.volume=level;
    if(mixer.master)mixer.master.gain.value=level;
    if(level)audioReady();
    else for(const layer of mixer.loops)if(layer.audio)layer.audio.pause();
}
function quietAudio(hide){
    mixer.muted=hide;
    if(!mixer.unlocked)return;
    if(mixer.context){
        try{Promise.resolve(hide?mixer.context.suspend():mixer.context.resume()).catch(()=>{})}catch(ignore){}
    }
    for(const layer of mixer.loops){
        if(hide&&layer.audio)layer.audio.pause();else if(!hide&&layer.name)tryPlay(layer);
    }
}
function decodeEffect(name){
    if(mixer.cache.has(name))return mixer.cache.get(name);
    const content=cargo["s_"+name],ctx=mixer.context;
    if(!ctx||!content)return Promise.resolve(null);
    const promise=new Promise(resolve=>{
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
