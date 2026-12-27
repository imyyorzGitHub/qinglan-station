// Only used by the standalone HTML export. Stream from this document.
// The ordinary hosted build keeps its staged fetch and network recovery.
window.WindbellPocket=(()=>{
    'use strict';
    const total=/*PARTS*/0;
    const packed=new Map(), modules=new Map();
    const text=key=>document.getElementById(key);
    let failure=null;
    function note(percent){
        text('ink').style.width=percent+'%';
        text('track').setAttribute('aria-valuenow',String(percent));
        text('msg').textContent='正在拆开小满的行李　'+percent+'%';
    }
    function script(key){
        if(!modules.has(key)){
            const element=text(key);
            const body=new Blob([element.textContent],{type:'text/javascript'});
            element.remove();
            modules.set(key,URL.createObjectURL(body));
        }
        return modules.get(key);
    }
    function take(){
        const source=document.currentScript.previousElementSibling;
        try {
            if(failure)return;
            const name=source.dataset.name;
            if(!name||packed.has(name))throw new Error('Duplicate parcel');
            const raw=source.textContent;
            let data;
            if(typeof Uint8Array.fromBase64==='function')data=Uint8Array.fromBase64(raw);
            else {
                const decoded=atob(raw);
                data=new Uint8Array(decoded.length);
                for(let i=0;i<decoded.length;i++)data[i]=decoded.charCodeAt(i);
            }
            packed.set(name,{data,gzip:source.dataset.gzip==='1'});
            note(Math.floor(22*packed.size/total));
        }catch(err){failure=err;}
        finally {
            source.remove();
            document.currentScript.remove();
        }
    }
    async function open(name,length,digest){
        if(failure)throw failure;
        const part=packed.get(name);
        if(!part)throw new Error('Missing '+name);
        packed.delete(name);
        let raw=part.data;
        if(part.gzip){
            const stream=new Blob([raw]).stream().pipeThrough(new DecompressionStream('gzip'));
            raw=new Uint8Array(await new Response(stream).arrayBuffer());
        }
        if(raw.length!==length)throw new Error('Incomplete '+name);
        const hash=await crypto.subtle.digest('SHA-256',raw);
        const fingerprint=Array.from(new Uint8Array(hash),n=>n.toString(16).padStart(2,'0')).join('');
        if(digest!==fingerprint)throw new Error('Damaged '+name);
        return raw;
    }
    let module;
    async function prepare(){
        if(failure)throw failure;
        if(packed.size!==total)throw new Error('Incomplete document');
        const wasm=await open('index.wasm',/*WASMINFO*/0);
        module=new Response(wasm,{headers:{'Content-Type':'application/wasm'}});
    }
    function response(){
        const next=module;
        module=null;
        if(!next)throw new Error('Engine not prepared');
        return Promise.resolve(next);
    }
    async function unpack(spec,size,progress){
        const result=new Uint8Array(size);
        let at=0;
        for(const [path,n,checksum] of spec){
            const raw=await open(path.split('?')[0],n,checksum);
            result.set(raw,at);
            at+=n;
            progress(at);
        }
        if(at!==size)throw new Error('Incorrect package size');
        return result;
    }
    return Object.freeze({take,prepare,script,response,unpack});
})();
