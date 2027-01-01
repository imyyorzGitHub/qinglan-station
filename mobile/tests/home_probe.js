// Only in build/make.sh --homecoming --probe.
extendProbe({
    pilotCourse,shortestCrossing,coursePoint,tideLimit,pilotRocks,fairway,proofWitness,lampAccount,goldenSail,paySmith,signalShip,
    morningKey,dayDiary,readMorning,countPan,quayPrice,checkEstimate,trialSum,measured,boundGap,
    tagTrial,matchRecipe,trayCover,peelTicket,counterSum,ovenList,doughList,receiveTide,openBoard,turnPan,imprint,
    get dawn(){return book.dawn},get totals(){return balanceDay()},
    seaLane,callOn,firstWhistle,dockStops,dayTownHud,boardHtml,stopBy,
    villageRoute:routes.town,renderTable:trayView,storyResume:safeResume,
    editCopy(d){book=readMorning(JSON.parse(JSON.stringify(d)));touchUp()},
    get current(){return routes[stage.key]},
    get grid(){return counterLayout()}
});
extendProbe({
    hasSailed,journeyCopy,newVoyage,resumeVoyage,firstManifest,manifest,cargoTotals,quoteFreight,
    bidCertified,skyCertified,certifyBid,keepBid,keepRoute,litPlan,tieSilk,limitThread,
    voyageGrade,breakfastReady,postLegs,gliding,glideAngle,deckSpace,tableRoom,silkPoint,dayExperiment,mapPin,graphOK,xyInk,openLogbook,
    get voyage(){return book.voyage},get practice(){return !!savedJourney},
    get past(){return savedJourney},get score(){return cargo.reels},
    get audioFiles(){return Object.keys(cargo).filter(k=>k.slice(0,2)==="s_").map(k=>k.slice(2))},
    unpackSound,audioReady,quietAudio,changeReel,setAudioVolume,cue,tickMix,hush
});
