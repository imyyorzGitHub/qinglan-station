"""Walk actual routes around people, furniture, the harbour gate and trees."""
import argparse
from mobile_page import mobile, browser

TRIPS="""()=>{
    const P=Pocket,a=P.village;
    P.change(P.newDiary());
    P.change({story:3,water:0,flour:0,fruit:0});
    const stopped=[],users=["lin","tao","zhu","su","pu","gu","lan"];
    let stops=0,runs=0,people=0;
    const dist=(p,q)=>Math.hypot(p.x-q.x,p.z-q.z);
    for(const phase of ["day","home","ride"]){
        if(phase==="home"){
            P.change({story:5,home:true,hung:true,rings:3,phase:4,flour:1,water:3,knead:1,fruit:63,
                tray:[0,0,1,1],trim:[0,0,0,0],sold:15,take:10,first:[2,2,10,1],memo:[[1,2,2,10,10,1]]});
        }
        if(phase==="ride")P.mountWheel();
        P.landHere(-.493,.713);P.toVillage(true);
        if(P.onWheels()!==(phase==="ride"))throw Error("trip");
        const places=P.allLocations(false).filter(p=> !["letter","lift","cat"].includes(p.key));
        const cast=places.filter(p=>users.includes(p.key));
        if(cast.some(p=>P.validFoot(p.x,p.z)))throw Error("walk into neighbour");
        people+=cast.length;stops+=places.length;
        for(const src of [[-.493,.713],[3.1,17.92],[8.5,1.26],[-11.99,-1.7],[-10.94,5.116]]){
            for(const goal of places){
                const dest={x:goal.tx,z:goal.tz};
                P.landHere(...src);
                if(dist(goal,a)<goal.range)continue;
                const trail=P.routeTo(a,dest);
                a.walking=true;a.dest=trail[trail.length-1];a.trail=trail;
                const last=a.dest;
                let nearest=100;
                const dt=[1/24,1/60,1/30,1/16][runs%4];
                runs++;
                let n=0;
                while(a.trail.length&&n++<900){
                    P.advance(1,dt);
                    for(const p of cast)nearest=Math.min(nearest,dist(p,a));
                    if(P.stage.key!=="town")throw Error("trip interrupted");
                }
                if(!last||dist(a,last)>.092||dist(a,goal)>goal.range+.217||nearest<.564)
                    stopped.push([phase,src,goal.id,+a.x.toFixed(2),+a.z.toFixed(2),
                        +dist(a,goal).toFixed(2),+nearest.toFixed(3),last&&[last.x,last.z],n]);
            }
        }
    }
    return {people,stops,runs,stopped};
}"""


if __name__=="__main__":
    args=argparse.ArgumentParser(description=__doc__)
    args.add_argument("directory")
    errors=[]
    with browser(args.parse_args().directory) as (b,url):
        p=mobile(b,(390,844),1,errors)
        p.add_init_script("window.requestAnimationFrame=()=>1")
        p.goto(url)
        report=p.evaluate(TRIPS)
        assert not errors,errors
        assert report["people"]==20 and report["runs"]>250,report
        assert not report["stopped"],report
        print("PASS",report)
