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
Object.assign(window.Pocket,{
    get actor(){return person('man')},
    get t(){return gameTime}, set t(value){gameTime=value},
    render(time=1.6,opt={}){
        const prev=camera.frame,call=showActor,set=gfx.prop,draw=opening;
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
            draw(gfx,time,.016);
            return canvas.toDataURL();
        }finally{camera.frame=prev;showActor=call;gfx.prop=set;}
    }
});
