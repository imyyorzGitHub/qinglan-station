"""Verify the actual model editor, first proof and retained-stock graph.

This is a pure rules test on the probe build. No storage, network, UI hints,
target callbacks or pasted save files are needed for the oracle.
"""
import argparse
from itertools import product
from mobile_page import browser, mobile
from host_contract import wait


def audit(page):
    count=0
    result=page.evaluate("""()=>{
        const a=P.blankPlan();
        const valid=[];
        for(let vars=0;vars<4;vars++)for(let aim=0;aim<=2;aim++)
        for(let i=-1;i<3;i++)for(let j=-1;j<3;j++)for(let k=-1;k<3;k++)
        for(let m=0;m<=2;m++)for(let n=0;n<=2;n++){
            Object.assign(a,{vars,aim,maps:[i,j,k],ops:[m,n]});
            if(P.validModel(a))valid.push([vars,aim,i,j,k,m,n]);
        }
        Object.assign(a,{vars:3,aim:1,maps:[1,0,2],ops:[2,2],rows:[0,1,2,3].map(P.rollLimit)});
        const takes=a.rows.map((y,x)=>P.caseFor(a,x,y).amount);
        const chosen=[];
        for(let i=0;i<4;i++){
            a.chosen=i;
            if(P.correctChoice(a))chosen.push(i);
        }
        a.chosen=2;
        const weights=[];
        for(let i=0;i<=3;i++)for(let j=0;j<=3;j++){
            a.weights=[i,j];
            weights.push({i,j,pass:P.weighed(a),value:P.proofValue(a)});
        }
        return {valid,rows:a.rows,takes,chosen,weights};
    }""")
    assert result['valid']==[[3,1,1,0,2,2,2]],result
    assert result['rows']==[4,3,2,0] and result['takes']==[8,9,10,9]
    assert result['chosen']==[2]
    for v in result['weights']:
        a,b=v['i'],v['j']
        assert v['value']==dict(pie=a+2*b,roll=a+b,bound=4*a+6*b,sale=10)
        assert v['pass']==(a==1 and b==1)
    print("PASS 6912 possible worksheet states, four frontier rows, all 16 price certificates")
    for day,owed,price,roll in [(1,0,3,2),(2,0,5,2),(2,1,5,2),(2,2,5,2),(3,1,4,2)]:
        f,a=(4-owed,6-owed) if day==2 else (4,6)
        feasible={(x,y):price*x+roll*y for x,y in product(range(5),range(7)) if x+y<=f and 2*x+y<=a}
        expected=max(feasible.values())
        target=sorted(xy for xy,val in feasible.items() if val==expected)
        data=page.evaluate("""([day,owed])=>{
            const d=P.newDiary(),p=d.plan=P.blankPlan();
            const first=[[2,2,10,2],[3,0,9,2],[0,4,8,2]][owed];
            Object.assign(d,{day,story:day===1?3:5,water:3,turns:[0,2,0],fruit:63,flour:1,knead:1,
                home:day>1,hung:day>1,rings:day>1?3:0,first:day>1?first:[],memo:day>1?[[1,first[0],first[1],first[2],10,2]]:[]});
            if(day===3)d.memo.unshift([2,2,1,12,12,2]);
            Object.assign(p,{settled:day-1,reserve:owed,pledge:day===3?1:0});
            P.change(d);
            const field=document.createElement("div");
            field.innerHTML=P.trialArt({pie:0,roll:0,day},true);
            const circles=[...field.querySelectorAll("circle")].slice(0,35).filter(e=>e.getAttribute("fill")==="#fffbde")
                .map(e=>[(Number(e.getAttribute("cx"))-54)/51,(228-Number(e.getAttribute("cy")))/33]);
            const rows=[];
            for(let x=0;x<5;x++)for(let y=0;y<7;y++){
                const q=P.planValues({day,pie:x,roll:y});
                const tray=P.trayFor(x,y);
                const b=P.balance(tray);
                const row={x,y,q,b,lock:null,paid:null};
                if(q.valid){
                    d.tray=tray.slice();d.trim=tray.map(()=>0);
                    P.change(JSON.parse(JSON.stringify(d)));
                    row.lock=P.canPack();
                    if(row.lock){
                        P.change({phase:3,heat:2});
                        const cash=[];
                        for(let slot=0;slot<tray.length;slot++){
                            cash.push(P.serve(slot));
                            if(P.serve(slot)!==0)throw Error('duplicate sale');
                            P.loadDiary(P.book);
                        }
                        row.paid=cash;
                        row.receipt=P.book.memo[0];
                    }
                }
                rows.push(row);
            }
            return {rows,circles,high:P.dayHigh()};
        }""",[day,owed])
        assert expected==data['high']['value'] and target==sorted(map(tuple,data['high']['plans']))
        assert sorted(map(tuple,data['circles']))==sorted(feasible)
        sold=0
        for row in data['rows']:
            x,y=row['x'],row['y']
            cost=price*x+roll*y
            assert row["q"]==dict(d=f-x-y,f=a-2*x-y,value=cost,valid=(x,y) in feasible,whole=True)
            assert row["b"]==dict(pie=x,roll=y,dough=f-x-y,fruit=a-2*x-y,amount=cost)
            if (x,y) in feasible:
                full=(x+1,y) not in feasible and (x,y+1) not in feasible
                assert row["lock"] is full
                if full:
                    assert row["paid"]==[price]*x+[roll]*y
                    assert row["receipt"]==[day,x,y,cost,expected,2]
                    sold+=1
            count+=1
        print("PASS day",day,"stock",(f,a),"feasible",len(feasible),"complete sales",sold,
              "best",target,"maximum",expected)
    print("PASS",count,"pantry/plot comparisons with integer enumeration")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("build")
    args=ap.parse_args()
    with browser(args.build) as (b,url):
        p=mobile(b)
        p.add_init_script("window.requestAnimationFrame=()=>1;")
        p.goto(url)
        p.evaluate("window.P=Pocket;true")
        wait(p,"P.port.ready")
        audit(p)
