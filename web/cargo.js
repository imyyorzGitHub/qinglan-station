// Reassemble two standard Godot PCKs in memory. The browser may cache
// their small parts normally. No service worker, special response headers
// or player storage required. Keep the roof live until all rooms arrive.
(()=>{
    const info=/*SHIPMENT*/null;
    if(!info)return;
    const side=window.WindbellStock={state:0,tries:0,rooms:info.size};
    // This function can run in a dedicated worker or on the main thread.
    // Use one allocation per PCK. Retain verified ranges across retries
    // even if the browser does not cache responses (e.g. private windows).
    function unpack(parcel,send){
        const begin=performance.now();
        const bytes=new Uint8Array(parcel.size);
        let end=0,running=false;
        const parts=parcel.parts.map(([url,size,digest])=>{
            const block={url,size,digest,start:end,tries:0,done:false,have:0};
            end+=size;
            return block;
        });
        if(end!==bytes.length)throw Error("Pack length mismatch");
        let previous=-1;
        function progress(){
            const count=parts.reduce((sum,part)=>sum+part.have,0);
            const amount=Math.floor(count*200/bytes.length);
            if(amount!==previous){send({count});previous=amount;}
        }
        async function pick(part){
            const signal=new AbortController();
            // Count active ticks. A synchronous shader compile is not
            // evidence of a lost connection when workers are disabled.
            let idle=0;
            const timer=setInterval(()=>{if(++idle>=55)signal.abort();},1000);
            try{
                const response=await fetch(part.url,{
                    signal:signal.signal,cache:part.tries++?'reload':'force-cache'
                });
                if(!response.ok)throw Error('HTTP '+response.status);
                function write(chunk){
                    idle=0;
                    if(part.have+chunk.length>part.size)throw Error('Extra data');
                    bytes.set(chunk,part.start+part.have);
                    part.have+=chunk.length;
                    progress();
                }
                if(response.body?.getReader){
                    const reader=response.body.getReader();
                    for(;;){
                        const {done,value}=await reader.read();
                        if(done)break;
                        write(value);
                    }
                }else{
                    write(new Uint8Array(await response.arrayBuffer()));
                }
                if(part.have!==part.size)throw Error('Short delivery');
                if(globalThis.crypto?.subtle){
                    const view=bytes.subarray(part.start,part.start+part.size);
                    const hash=await globalThis.crypto.subtle.digest('SHA-256',view);
                    const tag=Array.from(new Uint8Array(hash),v=>v.toString(16).padStart(2,'0')).join('');
                    if(tag!==part.digest)throw Error('Changed delivery');
                }
                part.done=true;
            }catch(error){
                signal.abort();
                part.have=0;
                throw error;
            }finally{
                clearInterval(timer);
            }
        }
        return async function resume(){
            if(running)return;
            running=true;
            let error=null,next=0;
            async function collect(){
                while(next<parts.length&&!error){
                    const part=parts[next++];
                    if(part.done)continue;
                    try{await pick(part);}catch(e){error=String(e);}
                }
            }
            await Promise.all(Array.from({length:parcel.lanes},collect));
            running=false;
            if(error){
                progress();
                send({error});
            }else{
                send({bytes,elapsed:performance.now()-begin},[bytes.buffer]);
            }
        };
    }
    function receive(pack,size,lanes,onProgress,onProblem,onDone){
        const parts=pack.map(([path,n,digest])=>[new URL(path,document.baseURI).href,n,digest]);
        const spec={parts,size,lanes};
        let worker,url,retry,closed=false;
        function release(){
            worker?.terminate();
            if(url)URL.revokeObjectURL(url);
            worker=url=null;
        }
        function report(data){
            if(closed)return;
            if('count' in data){onProgress(data.count);return;}
            if(data.error){onProblem(data.error,()=>retry());return;}
            closed=true;
            release();
            onDone(data);
        }
        function fallback(){
            release();
            if(closed)return;
            retry=unpack(spec,report);
            retry();
        }
        try{
            // The driver may stall the main thread while compiling the
            // first frame. Transfer ownership of the buffer, not a copy.
            const source=unpack.toString()+
                '\nlet run; onmessage=({data})=>{if(data)run=unpack(data,'+
                '(info,transfer)=>postMessage(info,transfer||[]));run();}';
            url=URL.createObjectURL(new Blob([source],{type:'application/javascript'}));
            worker=new Worker(url);
            worker.onerror=e=>{e.preventDefault();fallback();};
            worker.onmessage=({data})=>report(data);
            retry=()=>worker.postMessage(null);
            worker.postMessage(spec);
        }catch(_){fallback();}
        return ()=>{closed=true;release();};
    }
    window.windbellShipment=(engine,config,show,retry,fatal)=>{
        const total=info.primary+info.size;
        let port=0,room=0,started=false,crossed=false,last=null,stopped=false;
        const errors=new Map(),jobs=[];
        function meter(){
            if(stopped||errors.size||side.state!==0)return;
            const p=Math.floor((port+room)*96/total);
            let label='正在载入晴岚岛　'+p+'%';
            if(port===info.primary)label=room<info.size?'搬进阁楼的行李　'+Math.floor(room*100/info.size)+'%':'把烤箱烧热，打开小店的窗…';
            show(p,label);
        }
        function fail(e){
            if(stopped)return;
            stopped=true;
            jobs.forEach(stop=>stop());
            side.state=-1;
            fatal(e);
        }
        function wait(kind,error,resume){
            if(stopped)return;
            console.warn('Windbell shipment interrupted',kind,error);
            side.tries++;
            errors.set(kind,resume);
            show(0,errors.has('town')?'海上的风停了。网络恢复后，接着搬进小镇。':'行李还在对岸。网络恢复后，可以接着搬。');
            retry.textContent='接着搬';
            retry.hidden=false;
            retry.onclick=()=>{
                if(stopped||!errors.size)return;
                retry.hidden=true;
                const todo=Array.from(errors.values());
                errors.clear();
                meter();
                todo.forEach(f=>f());
            };
        }
        function stage(){
            if(!started||!last||side.state!==0)return;
            try{
                // Emscripten's volatile root, outside the player's home.
                engine.copyToFS('/windbell-supper.pck',last);
                last=null;
                side.state=1;
                show(97,'清晨的雾就要散开了…');
            }catch(e){last=null;fail(e);}
        }
        side.accept=ok=>{
            side.state=ok?2:-1;
            if(!ok)fail(new Error('The indoor scenes could not be mounted.'));
        };
        function cross(){
            if(crossed||stopped||errors.has('town'))return;
            crossed=true;
            jobs.push(receive(info.rooms,info.size,2,n=>{
                room=n;meter();
            },(e,r)=>wait('rooms',e,r),({bytes,elapsed})=>{
                last=bytes;
                side.elapsed=elapsed;
                meter();
                stage();
            }));
        }
        const town=new Promise(resolve=>{
            jobs.push(receive(info.quay,info.primary,4,n=>{
                port=n;meter();
                if(port>=.84*info.primary)cross();
            },(e,r)=>wait('town',e,r),({bytes})=>{
                port=info.primary;meter();cross();
                resolve(engine.preloadFile(bytes,'index.pck'));
            }));
        });
        // Equivalent to Engine.startGame, supplying the data through
        // its public buffer overload rather than a single HTTP request.
        const args=['--main-pack','index.pck',...(config.args||[])];
        Promise.all([engine.init(config.executable),town])
            .then(()=>engine.start({args}))
            .then(()=>{started=true;stage();},fail);
    };
})();
