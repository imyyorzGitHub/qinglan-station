// Optional Web export step. The main game and the indoor scenes travel
// separately. Keep the rooftop interactive until both can be used.
(()=>{
    const info=/*SHIPMENT*/null;
    if(!info)return;
    const side=window.WindbellStock={state:0};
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
            const signal=new AbortController();
            let timer;
            function arm(){
                clearTimeout(timer);
                timer=setTimeout(()=>signal.abort(),55000);
            }
            try{
                arm();
                const response=await fetch(info.url,{signal:signal.signal,cache:side.tries?'reload':'default'});
                if(!response.ok)throw new Error('Shipment HTTP '+response.status);
                let bytes;
                if(response.body && typeof response.body.getReader==='function'){
                    const reader=response.body.getReader();
                    bytes=new Uint8Array(info.size);
                    let previous=-1;
                    for(;;){
                        const {done,value}=await reader.read();
                        if(done)break;
                        arm();
                        if(carried+value.byteLength>bytes.length)throw new Error('Extra shipment data');
                        bytes.set(value,carried);
                        carried+=value.byteLength;
                        const step=Math.floor(100*carried/info.size);
                        if(previous!==step){meter();previous=step;}
                    }
                }else{
                    bytes=new Uint8Array(await response.arrayBuffer());
                    carried=bytes.byteLength;
                }
                if(carried!==info.size)throw new Error('Short shipment');
                clearTimeout(timer);
                // HTTPS and localhost expose the built-in digest API.
                if(window.crypto?.subtle){
                    const sum=await window.crypto.subtle.digest('SHA-256',bytes);
                    const tag=Array.from(new Uint8Array(sum),v=>v.toString(16).padStart(2,'0')).join('');
                    if(tag!==info.sha256)throw new Error('The shipment has changed');
                }
                parcel=bytes;
                meter();
                stage();
            }catch(e){
                signal.abort();
                console.warn('Windbell shipment interrupted',String(e));
                side.tries=(side.tries||0)+1;
                retrying=true;
                show(0,'行李还在对岸。网络恢复后，可以接着搬。');
                retry.textContent='再搬一次';
                retry.hidden=false;
                retry.onclick=()=>{if(!loading&&side.state===0)load();};
            }finally{
                loading=false;
                clearTimeout(timer);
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
