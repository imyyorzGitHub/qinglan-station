// Local numbers for the player who wants to tune this device. Fixed-size
// rings only. Nothing is written to the diary, Storage or a remote service.
const gauge={
    ready:0,town:0,previous:0,down:0,
    spans:[],pointer:[],count:0,taps:0,pauses:0,loss:0,drops:0
};
function clearWindow(){
    gauge.spans.length=gauge.pointer.length=0;
    gauge.count=gauge.taps=gauge.previous=gauge.down=0;
}
function measureSubmission(active){
    const now=performance.now();
    if(!gauge.ready)gauge.ready=now;
    if(stage.key==="town"&&!daypass.home&&!gauge.town)gauge.town=now;
    if(active&&gauge.previous&&now>gauge.previous){
        gauge.spans[gauge.count++%180]=now-gauge.previous;
    }
    if(gauge.down&&now>=gauge.down){
        gauge.pointer[gauge.taps++%50]=now-gauge.down;
    }
    gauge.previous=active?now:0;gauge.down=0;
}
function paintTiming(which){
    try{
        if(typeof performance.getEntriesByName==="function"){
            const timing=performance.getEntriesByName(which,"paint");
            if(timing&&timing.length)return timing[0].startTime;
        }
    }catch(ignore){}
    return null;
}
function readingSheet(){
    const times=gauge.spans,n=times.length;
    const ms=t=>Number.isFinite(t)&&t>=0?round(t)+" 毫秒":"—";
    const centile=arr=>arr.length?arr.slice().sort((a,b)=>a-b)[ceil(.95*arr.length)-1]:null;
    const p95=centile(times);
    const pace=n?(n*1000/times.reduce((a,b)=>a+b,0)):0;
    const summary=n<30?"先合上手记，在小镇走一走，再回来看看。":
        (p95>59||pace<23)?quality?"有些画面没跟上。可以到设置里选「省电」试试。":
        "已经在省电档了。手机发热时，先歇一歇再继续。":
        "最近几秒，画面跟得上脚步。";
    const pair=(title,v)=>'<div><span>'+title+'</span><b>'+v+'</b></div>';
    const host=port.version;
    const profile=host?floor(host/1000)+"."+floor(host/10)%100+"."+host%10:"未报告";
    const cold=paintTiming("first-paint"),content=paintTiming("first-contentful-paint");
    return '<div class="readings" id="readings">'+
        '<section class="surface"><b>'+icon("wind")+(quality?"精细":"省电")+
        (book.detail===0?" · 自动调节":" · 手动选择")+'</b><p>'+summary+'</p></section>'+
        '<h3>刚才玩得顺吗</h3>'+
        pair("平均提交",n?pace.toFixed(1)+" 帧 / 秒":"—")+
        pair("帧间隔 P95",ms(p95))+
        pair("按下到提交 P95",ms(centile(gauge.pointer)))+
        pair("采样",n+" 次间隔 · "+gauge.pointer.length+" 次按下")+
        '<p>只统计前台活动画面的提交节奏，不代表屏幕实际帧率。P95 表示 95% 的样本不超过这个数。按下从游戏收到触控开始计时。</p>'+
        keyButton("meter-clear","重新采样","again","leaf-toggle")+
        '<h3>第一次打开</h3>'+
        pair("首次绘制",ms(cold))+pair("首次内容",ms(content))+
        pair("封面可操作",ms(gauge.ready||null))+
        pair("首次进镇",ms(gauge.town||null))+
        '<p>从页面开始加载算起，进镇时间包含你停留和看剧情的时间。不支持或未发生的项目显示为「—」。</p>'+
        '<h3>这次游玩</h3>'+
        pair("小红书版本",profile)+pair("窗口",view.w+" × "+view.h)+
        pair("画布",canvas.width+" × "+canvas.height)+
        pair("像素比",view.dpr.toFixed(2))+
        pair("自动降档",gauge.drops+" 次")+pair("切到后台",gauge.pauses+" 次")+
        pair("画面中断",gauge.loss+" 次")+
        '<p>只在本机显示，关掉页面就清空。重新采样只会清空帧间隔和触控样本。</p>'+
        keyButton("meter-exit","回到设置","back","leaf-toggle")+'</div>';
}
