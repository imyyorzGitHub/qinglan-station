    // This fixture supplies legal diary copies for geometry only.
    // voyage.py independently plays the story with physical touch input.
    draw("contents");
    const dawn=P.journeyCopy(2),v=dawn.voyage;
    P.editCopy(dawn);draw("paperboat");
    P.renderNow(5.01);check("roll-call");P.runAction("turn");check("fold");
    P.renderNow(5.2);check("invitation");P.renderNow(5.1);check("promoter");
    v.page="cargo";P.editCopy(dawn);
    draw("cargo");draw("bidcheck");
    draw("glass",{target:0},"near-flag");draw("glass",{target:1},"far-flag");
    Object.assign(v,{port:1,flags:3,previous:[2,2,1],comparisons:[[2,2,1]],terms:[1,2,1,1]});
    P.editCopy(dawn);draw("cargo",{},"rerack");
    draw("lostbid");draw("cargo");
    P.runAction("wander");check("village");draw("birdview",{},"town-map");
    draw("doorstep",{leaf:"settings"},"town-menu");
    const ledger=sky=>{
        const prefix=sky?"sky":"freight";
        P.openLogbook(sky?"ribbons":"cargo");check(prefix+"-plot");
        P.runAction("page-measure");check(prefix+"-notation");
        P.runAction("page-prove");check(prefix+"-proof");
        P.runAction("idea-ledger");check(prefix+"-hint");
        P.runAction("ledger-0");check(prefix+"-names");
    };
    P.editCopy(dawn);ledger(false);
    P.openLogbook("cargo");P.runAction("page-measure");P.runAction("type-0");check("digits");
    Object.assign(v,{page:"cargo",boxes:[2,2,0,2]});
    P.editCopy(dawn);draw("bidcheck",{},"compare-crates");
    const evening=P.journeyCopy(3),w=evening.voyage;
    P.editCopy(evening);draw("farewell");draw("moonrise");P.renderNow(10.83);check("chair-offer");
    w.page="ribbons";P.editCopy(evening);draw("ribbons");
    for(const which of [0,1])draw("request",{which,back:"ribbons"},"letter"+which);
    Object.assign(w,{wishes:3,promise:3,thread:[63,54],routes:[[90,0],[60,60],[63,54]],
        last:[80,20,1],knot:true,brass:[2,4,1,2],oilTag:2,seal:2});
    P.editCopy(evening);
    draw("ribbons",{caption:"六刻到了。再亮一会儿，天就亮了。"},"knot");
    draw("request",{which:1,back:"ribbons"},"retract");
    draw("lastcheck");ledger(true);
    draw("nightpost");P.runAction("pilot");P.renderNow(15);check("turn-rail");
    P.runAction("pilot");P.renderNow(15);check("finish");
    for(const q of [[60,60],[90,0],[63,54],[37,6]]){
        const p=P.litPlan(q);
        w.page="longtable";w.thread=q;w.guest=p.reached;w.knot=false;
        P.keepRoute(w,q);P.editCopy(evening);
        draw("longtable",{unfold:true},"approach-"+q.join());
        draw("longtable",{},"portrait-"+q.join());
        draw("longtable",{photo:1},"album-"+q.join());
        draw("replies",{},"reply-"+q.join());
    }
    w.thread=[60,60];w.guest=2;P.keepRoute(w,w.thread);P.editCopy(evening);draw("oldcart");
    P.setStage("cover");P.renderNow(.01);
    return {problems,sheets,scroll};
}
