// Optional Web export step. The main game and the indoor scenes travel
// separately. Keep the rooftop interactive until both can be used.
(()=>{
    const info=/*SHIPMENT*/null;
    if(!info)return;
    const side=window.WindbellStock={state:0};
    // Receives an absolute URL. This function also runs inside a
    // dedicated worker, so it must not close over the page or the DOM.
    async function unload(parcel,step){
        const begin=performance.now();
        const signal=new AbortController();
        // Count active ticks. A long synchronous frame on the fallback
        // path, or a suspended tab, is not evidence of a broken download.
        let idle=0;
        const timer=setInterval(()=>{if(++idle>=55)signal.abort();},1000);
        try{
            const response=await fetch(parcel.url,{signal:signal.signal,cache:parcel.fresh?'reload':'default'});
            if(!response.ok)throw new Error('Shipment HTTP '+response.status);
            let bytes,carried=0;
            if(response.body && typeof response.body.getReader==='function'){
                const reader=response.body.getReader();
                bytes=new Uint8Array(parcel.size);
                let previous=-1;
                for(;;){
                    const {done,value}=await reader.read();
                    if(done)break;
                    idle=0;
                    if(carried+value.byteLength>bytes.length)throw new Error('Extra shipment data');
                    bytes.set(value,carried);
                    carried+=value.byteLength;
                    const amount=Math.floor(100*carried/parcel.size);
                    if(previous!==amount){step(carried);previous=amount;}
                }
            }else{
                clearInterval(timer);
                bytes=new Uint8Array(await response.arrayBuffer());
                carried=bytes.byteLength;
            }
            if(carried!==parcel.size)throw new Error('Short shipment');
            clearInterval(timer);
            if(globalThis.crypto?.subtle){
                const sum=await globalThis.crypto.subtle.digest('SHA-256',bytes);
                const tag=Array.from(new Uint8Array(sum),v=>v.toString(16).padStart(2,'0')).join('');
                if(tag!==parcel.sha256)throw new Error('The shipment has changed');
            }
            return {bytes,elapsed:performance.now()-begin};
        }catch(e){
            signal.abort();
            throw e;
        }finally{
            clearInterval(timer);
        }
    }
    function receive(spec,step){
        // Without a worker, WebGL shader compilation can keep the page
        // from reading the socket until after the first frame.
        let thread,url;
        function release(){
            thread?.terminate();
            if(url)URL.revokeObjectURL(url);
        }
        try{
            const body=unload.toString()+
                '\nonmessage=e=>unload(e.data,n=>postMessage({n})).then('+
                'result=>postMessage(result,[result.bytes.buffer]),'+
                'error=>postMessage({error:String(error)}));';
            url=URL.createObjectURL(new Blob([body],{type:'application/javascript'}));
            thread=new Worker(url);
        }catch(_){
            release();
            return unload(spec,step);
        }
        return new Promise((resolve,reject)=>{
            thread.onerror=e=>{
                // Some content security policies forbid blob workers.
                e.preventDefault();
                release();
                unload(spec,step).then(resolve,reject);
            };
            thread.onmessage=({data})=>{
                if('n' in data){step(data.n);return;}
                release();
                if(data.error)reject(new Error(data.error));
                else resolve(data);
            };
            thread.postMessage(spec);
        });
    }
    window.windbellShipment=(engine,show,retry,fatal)=>{
        let main=0, start=false, loading=false, retrying=false;
        let carried=0, parcel=null;
        const fraction=info.primary/(info.primary+info.size);
        function meter(){
            if(retrying||side.state!==0)return;
            const percentage=Math.floor((main*fraction+(1-fraction)*carried/info.size)*96);
            let label='正在载入晴岚岛　'+percentage+'%';
            if(main>=.997)label=carried<info.size?'搬进阁楼的行李　'+Math.floor(carried*100/info.size)+'%':'把烤箱烧热，打开小店的窗…';
            show(percentage,label);
        }
        function stage(){
            if(!start||!parcel||side.state!==0)return;
            try{
                // Emscripten's volatile root. Keep the pack out of the
                // player's IndexedDB home so saves stay small.
                engine.copyToFS('/windbell-supper.pck',parcel);
                parcel=null;
                side.state=1;
                show(97,'清晨的雾就要散开了…');
            }catch(e){
                parcel=null;
                side.state=-1;
                fatal(e);
            }
        }
        side.accept=ok=>{
            side.state=ok?2:-1;
            if(!ok)fatal(new Error('The indoor scenes could not be mounted.'));
        };
        async function load(){
            if(loading||parcel||side.state!==0)return;
            retry.hidden=true;
            retrying=false;
            carried=0;
            loading=true;
            meter();
            try{
                const delivery=await receive({
                    url:new URL(info.url,document.baseURI).href,
                    fresh:!!side.tries,size:info.size,sha256:info.sha256
                },bytes=>{carried=bytes;meter();});
                parcel=delivery.bytes;
                side.elapsed=delivery.elapsed;
                carried=parcel.byteLength;
                meter();
                stage();
            }catch(e){
                console.warn('Windbell shipment interrupted',String(e));
                side.tries=(side.tries||0)+1;
                retrying=true;
                show(0,'行李还在对岸。网络恢复后，可以接着搬。');
                retry.textContent='再搬一次';
                retry.hidden=false;
                retry.onclick=()=>{if(!loading&&side.state===0)load();};
            }finally{
                loading=false;
            }
        }
        const onMain=p=>{
            main=Math.max(main,Math.min(1,p));
            meter();
            if(main>=.84 && !retrying)load();
        };
        return {
            progress:onMain,
            started(){start=true;onMain(1);stage();}
        };
    };
})();
