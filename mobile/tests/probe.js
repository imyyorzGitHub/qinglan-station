// Development builds only. Never included in a submitted ZIP.
window.Pocket={
    get camera(){return camera},
    get view(){return view},
    get gfx(){return gfx},
    get frames(){return frames},
    get time(){return gameTime},
    get failures(){return failures},
    cast,clips,atlas,point
};
// Manually advance a single frame when comparing the same gesture on two
// devices. This file is not part of the release program.
function extendProbe(object){Object.defineProperties(window.Pocket,Object.getOwnPropertyDescriptors(object))}
extendProbe({
    get book(){return book},get stage(){return stage},get port(){return port},
    routeTo,heightAt,validFoot,meshRoads,NAV,job,loadDiary,newDiary,best,shape,serve,reshape,
    get actor(){return person('man')},
    get t(){return gameTime}, set t(value){gameTime=value},
    render(time=1.6,opt={}){
        const prev=camera.frame,call=showActor,set=gfx.prop,draw=stageBell;
        if(opt.cam)camera.frame=function(){prev.apply(camera,opt.cam)};
        if(opt.act)showActor=function(...argv){
            if(argv[1]==='man'){
                argv[7]=Object.assign(argv[7]||{},opt.act,{snap:true});
                if(opt.pos)argv.splice(2,4,...opt.pos);
            }
            return call.apply(null,argv);
        };
        if(opt.hide)gfx.prop=function(k,...rest){if(opt.hide.indexOf(k)<0)return set.call(gfx,k,...rest)};
        if(opt.low!==undefined)gfx.low=opt.low;
        try{
            cursorM=0;
            if(opt.town){
                const x=opt.town[0],z=opt.town[1],y=heightAt(x,z);
                const hero={x,y,z};
                camera.frame(x,y+1.29,z,opt.yaw||0,opt.pitch||.446,opt.range||7.37,.966,.5,.546);
                country(gfx,time,hero,!!opt.simple,opt.light||0);
                showActor(gfx,'man',x,y,z,opt.face||0,.016,{snap:true,action:"idle"});
                if(opt.buddy)kitten(gfx,x+.74,y,z-.084,-.3);
            }else draw(gfx,time,.016,{key:"cover",age:0});
            gfx.finishBlock();gfx.finishSky();return canvas.toDataURL();
        }finally{camera.frame=prev;showActor=call;gfx.prop=set;}
    }
});
extendProbe({
    get village(){return village},get chime(){return chime},get sampling(){return sampling},
    homeTune,firstParcel,takeDelivery,beginTrip,introDone,talkNext,atSpot,
    setStage,landHere,toVillage,followTo,findJob,missionSpot,allLocations,nearSpot,
    updateFeet,validFoot,swell,coast,wire,frame,hud,runAction,checkpoint,connectPort,resize,
    paletteFor,groundHeight,point,sayLine,playCue,mixer,
    change(d){book=loadDiary(Object.assign({},book,d));changed=true},
    renderNow(dt=1/30){
        frame(dt);
        return {view:camera.look,key:stage.key,draws:gfx.draws,faces:gfx.tris,gl:gfx.gl.getError()};
    },
    advance(n,dt=1/30){
        for(let j=0;j<n&&stage.key==='town';j++){gameTime+=dt;stage.age+=dt;updateFeet(dt)}
    }
});
extendProbe({timetable,inspectList,partyOptions,serveSeat,visitDining,awake,tomorrow,railOffer,certificate,residual});
extendProbe({pathBell,mountWheel,breakfastJob,deliveries,roadModel,goFree,onWheels});
extendProbe({hundredth,lampsFor,firstCoach});

extendProbe({crossTrips});
extendProbe({ordersFor,sodaProof,sodaRange,priceOf,recipeOK,receipts,signCargo,sodaLoss,tradeSoda,adjustMixture});

extendProbe({supplierTrial,honeyMargin,adjustMixture});
extendProbe({theatreTill,turnScene,hasPlayed,nextScene});

extendProbe({haptic,remember,pauseGame,buildOf,storageHelp,measurePort,saveLabel,savePlot,marks,split,balance,canPack,breakfastCredit,storePreorder});

extendProbe({
    paper,retryButtons,decodeEffect,
    get recoveries(){return recoveries},get paused(){return paused},get problem(){return problem},
    get input(){return input},get quality(){return quality},set quality(k){quality=k;gfx.low=!quality;resize()},get raf(){return raf},
    get glPrograms(){return glPrograms}
});

extendProbe({useGarden,embroidery,flowerPlan,canGlaze,planEmbroidery,diary,traceShape,measurePort,goods,pricing,costOf,freeMarks});
extendProbe({audioReady,cue,tickMix,setAudioVolume,quietAudio,hush});
if(typeof loadLayer==="function")extendProbe({loadLayer});
extendProbe({get partner(){return partner},townFinger,stopWalking,soar,inputCancel,takeWind});
extendProbe({loafSlot,dayHigh,ingredients,validModel,correctChoice,weighed,proofValue,modelFault,pledgeMet:promiseKept});
extendProbe({blankPlan,stockFirstThing,trayFor,planValues,trialArt,rollLimit,caseFor,marketRate,incomeFor,unfinished,
    get display(){return display}
});
extendProbe({openLoaf,refreshLoaf,fieldBox,readThreeDays,chooseReceipt,eveningLoaf});
