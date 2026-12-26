// Run 'node tests/paws.js'. Use the actual Worker motion and all four
// joint matrices. No WebGL, browser, third party modules or network.
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {join}=require('node:path');
const vm=require('node:vm');
const motion=readFileSync(join(__dirname,'..','web','lithe.js'),'utf8');
const {Companion,leg,sub,length}=vm.runInNewContext(motion+';({Companion,leg,sub,length})');

let longest=0, slip=0, planted=0, flights=0, calls=0;
function cycle(width,call,dt){
    const cat=new Companion();
    cat.confine(width,true);
    cat.launch(width*(call-.5),.19+.96*call,true);
    let seen=false;
    for(let t=0;t<4.88;t+=dt){
        const was=cat.paws.map(f=>f.press?f.world:null);
        cat.tick(dt,false);
        for(let j=0;j<4;j++){
            const f=cat.paws[j];
            if(f.press){
                assert(f.world[2]<=.141 && f.world[2]>=-.196,'paw over coping');
                assert(f.world[1]<.0001);
                if(was[j]){
                    const ds=length(sub(f.world,was[j]));
                    slip=Math.max(slip,ds);
                    planted++;
                }
            }
            if(!((Math.round(t/dt)+j)%7)){
                const transforms=leg(cat,f,.024*cat.gait-.047*cat.crouch,.008);
                for(const m of transforms)assert(m.every(Number.isFinite));
            }
        }
        if(cat.won&&!seen){
            assert(cat.catches===1);
            assert(cat.y>.112);
            longest=Math.max(longest,t);
            flights++;seen=true;
        }
        if(seen&&cat.time-cat.leap>1.34)break;
    }
    assert(seen,'could not reach wind at '+call+' in '+width);
    assert.equal(cat.point(cat.x,.32,true),'pet');
    for(let i=0;i<22;i++)cat.tick(.0125,false);
    assert(cat.lid>.92);
    calls++;
}
for(const w of [.94,2.673,2.99,3.74,4.8]){
    for(const dt of [1/80,1/123,1/178]){
        for(let n=0;n<=14;n++)cycle(w,n/14,dt);
    }
}
// Reversing direction, starting a new gust in mid-air and resizing
// interrupt a request. Only the latest one should be chased.
const quick=new Companion();
quick.confine(2.963,true);
for(let j=0;j<6;j++){
    quick.launch((j%2?1:-1)*.983,.6,true);
    for(let i=0;i<24+j*8;i++)quick.tick(1/96,false);
}
quick.confine(2.13);
quick.launch(-.503,.776,true);
const n=quick.catches;
for(let i=0;i<390;i++)quick.tick(1/90,false);
assert(quick.catches>n);
assert(slip<.00001,'a planted foot slid '+slip+' m');
assert(planted>42000 && calls===flights);
console.log('PASS:',flights,'leaps,',planted,'consecutive planted frames, slip (mm)',slip*1000,'slowest response',longest.toFixed(3));
