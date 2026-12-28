"""Independent integer and dual checks against the browser's actual logic.

Use Python's finite products as the oracle. No network, no browser saves,
and no hidden target tables in either the solver or the game.
"""
import argparse
import itertools
from pathlib import Path

from mobile_page import browser, mobile

pairs=itertools.product


def bake(p):
    data=p.evaluate("""()=>P.atlas.fairs.map(([name,a,b],d)=>{
        const day=d+1;
        const trays=[],quotes=[],plans=[];
        for(let x=0;x<=4;x++)for(let y=0;y<=4;y++){
            if(x+y<=4&&2*x+y<=6)trays.push([x,y,P.residual(day,x,y)])
        }
        for(let x=0;x<=6;x++)for(let y=0;y<=6;y++){
            if(P.railOffer(day,x,y).green)quotes.push([x,y]);
        }
        for(let n=0;n<=4;n++)for(let m=0;m<=6;m++)for(let k=-1;k<2;k++)
            plans.push([n,m,k,P.best(day,n,m,k)]);
        return {a,b,trays,quotes,plans,stamp:P.best(day).value};
    })""")
    assert [d["stamp"] for d in data]==[10,8,12,12,15]
    tot=0
    for day in data:
        a,b,cap=day['a'],day['b'],day['stamp']
        for flour,fruit,order,answer in day["plans"]:
            possible={(x,y):x*a+y*b for x,y in pairs(range(5),repeat=2)
                      if x+y<=flour and 2*x+y<=fruit and (order<0 or (x,y)[order])}
            best=max(possible.values(),default=-1)
            assert answer['value']==best
            assert sorted(map(tuple,answer["plans"]))==sorted(xy for xy,v in possible.items() if v==best)
            tot+=1
        dual={(x,y) for x,y in pairs(range(7),repeat=2) if x+2*y>=2*a and x+y>=2*b and 2*x+3*y==cap}
        assert dual and dual==set(map(tuple,day["quotes"]))
        for x,y,row in day["trays"]:
            assert row["waste"]>=0 and row["lost"]>=0
            assert row["sold"]==a*x+b*y==cap-row["waste"]-row["lost"]
    print("PASS",tot,"stock/required-good variations, 245 dual quotes, 5 gap identities", [d["stamp"] for d in data])


def kitchen(p):
    result=p.evaluate("""()=>P.atlas.nectar.orders.map((data,j)=>{
        const plans=[];
        for(let n=3;n<=4;n++)for(let limit=0;limit<=3;limit++)
          for(let served=0;served<=n;served++)for(let i=0;i<1<<served;i++)
            plans.push([n,limit,served,i,P.flowerPlan(j+1,n,limit,served,i)]);
        return [data,plans];
    })""")
    samples=0
    for data,plans in result:
        options=[]
        for i in range(16):
            cost=sum(c for j,(c,v) in enumerate(data) if i>>j&1)
            value=sum(v for j,(c,v) in enumerate(data) if i>>j&1)
            options.append((i,cost,value))
        for n,stock,served,first,choice in plans:
            usable=[(v,-c,-i) for i,c,v in options if i<2**n and c<=stock and i%2**served==first]
            top,spend,take=max(usable,default=(-1,0,0))
            assert choice==dict(chosen=-take,cost=-spend,value=top)
            assert top<=6
            samples+=1
    print("PASS",samples,"indivisible honey requests including partial service")


def valid(line,choice):
    dough,rolls,pies,side,link=line['rules']
    low=sum(bool(n) for n in choice[:3])
    high=sum(bool(n) for n in choice[3:])
    if not low or not high or low+high>4:return None
    if sum(choice)>dough or choice.count(1)>rolls or choice.count(2)>pies:return None
    if side==1 and low>high or side==-1 and low<high:return None
    if link and choice[5] and not choice[1]:return None
    asks=[row[k-1] for row,k in zip(line["asks"],choice) if k]
    return sum(asks) if all(asks) else None


def rail(p):
    rows=p.evaluate("""()=>P.atlas.rides.days.map((_,i)=>{
        const line=P.timetable(i+1);
        const all=[];
        for(let k=0;k<729;k++){
            const picks=k.toString(3).padStart(6,"0").split("").map(Number);
            const m=P.inspectList(line,picks);
            all.push(m.valid?m.orders:null);
        }
        return [line,all,P.partyOptions(line)];
    })""")
    valid_rows=[]
    for line,all_orders,summary in rows:
        menu={q:valid(line,q) for q in pairs(range(3),repeat=6)}
        assert list(menu.values())==all_orders
        feasible={k:v for k,v in menu.items() if v is not None}
        valid_rows.append(feasible)
        assert summary['legal']==len(feasible)
        best=summary["peak"]
        assert best==max(feasible.values())
        assert set(map(tuple,summary['plans']))=={q for q,v in feasible.items() if v==best}
    for full,pledge in pairs([False,True],repeat=2):
        target=sorted(49+x+y for a,x in valid_rows[3].items() for b,y in valid_rows[4].items()
                      if (not full or a.count(0)==2) and (not pledge or [i for i,k in enumerate(b) if k]==[0,2,3,4]))
        actual=p.evaluate("([x,y])=>P.crossTrips(x,y)",[full,pledge])
        assert (len(target),max(target),sum(t>=100 for t in target))==(actual['n'],actual['total'],actual['passes'])
    perms=list(itertools.permutations(range(4)))
    mask=p.evaluate("rows=>rows.map(q=>P.lampsFor(q))",perms)
    assert [v for v,m in zip(perms,mask) if all(m)]==[(0,1,2,3)]
    print("PASS 3645 coupon plans, 4 two-day boards, 24 passenger orders",[(len(q),max(q.values())) for q in valid_rows])


def drinks_value(stock,rates,limit):
    # Once the blends are fixed, any unspent inputs can be poured
    # individually. All public test rates are nonnegative.
    lemon,honey=stock
    a,b,c,d=rates[:4]
    return max(a*mix+d*double+b*(lemon-mix-2*double)+c*(honey-mix-double)
               for double in range(min(lemon//2,honey)+1 if limit==4 else 1)
               for mix in range(min(lemon-2*double,honey-double)+1))


def liquid(p):
    info=p.evaluate("""()=>P.atlas.syrup.prices.map((_,j)=>{
        const c=P.ordersFor(j),proof=P.sodaProof(c),samples=[];
        for(let i=0;i<6;i++){
            if(i===3&&!j)continue;
            for(let t=-58;t<=74;t+=3){
                const v=P.supplierTrial(c,i,t);
                samples.push([i,v.target,v.correct,v.inside,v.forecast,v.mix]);
            }
        }
        const loss=[];
        for(let a=0;a<=80;a+=10)for(let d=0;d<=40;d+=10)
            for(let b=0;b<=80;b+=10)for(let h=0;h<=70;h+=10){
                const q=[a,b,h,d];
                if(!P.recipeOK(j,q))continue;
                const row=P.sodaLoss(c,proof,q);
                if(row.idle<0||row.mix.some(v=>v<0)||row.total+P.priceOf(j,q)*10!==proof.z)throw Error('gap');
                loss.push(row.total);
            }
        return [c,proof,samples,loss.length];
    })""")
    total=0
    count=0
    for c,proof,samples,_ in info:
        value=drinks_value(c["qty"],c["rates"],c["limit"])
        assert value==proof["z"]
        assert all(n>=0 for n in proof["choice"]+proof["prices"])
        assert sum(x*y for x,y in zip(c["qty"],proof["prices"]))==value
        total+=value
        for i,target,actual,inside,prediction,mixture in samples:
            qty=c["qty"].copy()
            rates=c["rates"].copy()
            if i<4:rates[i]=target
            else:qty[i-4]=target
            oracle=drinks_value(qty,rates,c["limit"])
            assert actual==oracle,(c,i,target,oracle,actual)
            assert oracle==sum(j*v for j,v in zip(rates,mixture))
            a,b,h,d=mixture
            assert min(mixture)>=0 and a+b+2*d<=qty[0] and a+h+d<=qty[1]
            if inside:assert actual==prediction
            count+=1
    assert total==259700
    state=p.evaluate("""()=>{
        const start=P.book.coins;
        const income=[];
        for(let i=0;i<7;i++){
            const c=P.ordersFor(i),pr=P.sodaProof(c);
            const s={ship:i,q:pr.choice,proof:pr,mode:'cap',capHit:{x:100,y:80},age:2};
            if(!P.signCargo(s)||P.signCargo(s))throw Error("payment");
            income.push(s.earn);
            const copy=Object.assign({},s,{practice:true,mode:'cap'});
            P.signCargo(copy);
            P.loadDiary(P.book);
        }
        return [P.receipts(P.book.expeditions.cellar),P.book.coins-start,income,P.book.expeditions.perfect]
    }""")
    assert state[0]==25970 and state[1]==25 and sum(state[2])==25 and state[3]==127
    jars=p.evaluate("Array.from({length:16},(_,i)=>P.honeyMargin(i))")
    assert max(j['extra'] for j in jars)==100
    print("PASS 7 ships,",count,"sensitivity points,",sum(row[-1] for row in info),"recipe gaps, 16 cargo choices",state)


def theatre(p):
    t=p.evaluate("""[false,true].map(choice=>Array.from({length:8},(_,i)=>P.theatreTill(i,choice)))""")
    assert [row[-1]["lower"] for row in t]==[9900,10000]
    assert [row[-1]["gap"] for row in t]==[0,0]
    assert all(x["lower"]<=x["upper"] and x["gap"]>=0 for row in t for x in row)
    print("PASS all 8 theatre acts, both endings")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument('directory',type=Path)
    args=ap.parse_args()
    with browser(args.directory) as (b,url):
        errors=[]
        page=mobile(b,errors=errors)
        page.add_init_script('window.requestAnimationFrame=()=>1')
        page.goto(url)
        page.evaluate("window.P=Pocket;true")
        for run in (bake,kitchen,rail,liquid,theatre):run(page)
        assert not errors
