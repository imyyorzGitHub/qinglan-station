"""Independent checks against SciPy/HiGHS for the played part of volume one.

Run with Python 3.10+, NumPy and SciPy. The game itself needs none of these.
The unanswered next lesson is deliberately absent.
"""
from pathlib import Path
import itertools
import json
import re
import numpy as np
from scipy.optimize import linprog

source=(Path(__file__).parents[1]/'game/core/linear.gd').read_text(encoding='utf-8')
def gd_array(k):
    return np.asarray(json.loads(re.search(r'const '+k+r'\s*:=\s*(\[.*\])',source).group(1)),dtype=float)

code=re.search(r'const CASES\s*:=\s*(\{[\s\S]+?\n\})',source).group(1)
cases=json.loads(code)
cost=gd_array("COST").T
expected={
    'base':(34,[6,2,0],[2,3]),
    'quote':(34,[6,2,0,0],[2,3]),
    'raise':(35,[4,0,0,2],[2.5,2.5]),
    'reach':(37.5,[6,0,0,1],[2.5,2.5]),
    'idle':(37.5,[6,0,0,1],[2.5,2.5]),
    'full':(37.5,[6,0,0,1],[2.5,2.5]),
    'changed':(39,[0,0,3,4],[2.25,3]),
    'single':(39.6,[0,0,3,4],[2.15,3.2]),
    'joint':(40.6,[0,8,7,0],[2.1,3.4]),
    'current':(40.6,[0,8,7,0],[2.1,3.4])
}
assert cases.keys() == expected.keys()
def solve(c,b,**opts):
    return linprog(-np.asarray(c),A_ub=cost[:,:len(c)],b_ub=b,method='highs',**opts)
def close(a,b):
    np.testing.assert_allclose(a,b,atol=1e-7,rtol=1e-8)
def verify_models():
    for key,row in cases.items():
        c,b=np.array(row['c']),np.array(row['b'])
        A=cost[:,:len(c)]
        z,x,y=expected[key]
        lp=solve(c,b)
        dual=linprog(b,A_ub=-A.T,b_ub=-c,method='highs')
        assert lp.success and dual.success
        close(-lp.fun,z);close(dual.fun,z);close(lp.x,x);close(dual.x,y)
        rc=c-A.T@dual.x
        assert max(rc)<1e-7
        close(dual.x @ (b-A@lp.x),0)
        close(rc @ lp.x,0)
        print(f'{key:<10} z={z:5g}    x={x}    y={y}')
    trial=cases['quote']
    sol=solve(trial['c'],trial['b'],bounds=[(0,None)]*3+[(1,1)])
    close(-sol.fun,33.5);close(sol.x,[5,1,0,1])
    sol=solve(cases['base']['c'],[8,7])
    close(-sol.fun-34-2.6,.4)
    base=cases['reach']
    close(np.dot(base['c'],[4,0,1,2]),36.5)
    for key,idle,mix in [('idle',2.5,.5),('full',0,1.5)]:
        d=cases[key];x=np.array(d['x']);p=np.array(d['p'])
        close(p@(d['b']-cost@x),idle)
        close((cost.T@p-d['c'])@x,mix)
        close(37.5-x@d['c'],idle+mix)

def verify_reports():
    d=cases['single'];c=np.asarray(d['c'],float)
    # Recover the dual from the two positive basic variables, then derive
    # all single-coefficient breakpoints from the remaining dual inequalities.
    positive=np.flatnonzero(d['x'])
    lin=cost[:,positive].T
    def rc(c):
        y=np.linalg.solve(lin,c[positive])
        return np.r_[c-cost.T@y,-y]
    centre=rc(c)
    close(centre[:4],[-.35,-.15,0,0])
    for j,(decrease,increase) in enumerate([(np.inf,.35),(np.inf,.15),(.7,.3),(.3,np.inf)]):
        direction=np.eye(4)[j]
        gradient=rc(c+direction)-centre
        low,high=-np.inf,np.inf
        for u,v in zip(centre,gradient):
            if v>1e-8:high=min(high,-u/v)
            elif v < -1e-8:low=max(low,-u/v)
        close([-low,high],[decrease,increase])
        for dlt in [low,high]:
            if not np.isfinite(dlt):continue
            v=c+direction*dlt
            close(-solve(v,d['b']).fun,v@d['x'])
            outside=v+direction*np.sign(dlt)*.01
            assert -solve(outside,d['b']).fun > outside@d['x']+.00001
    now=cases['current']
    close(np.dot(now['c'],d['x']),40.2)
    close(np.array(now['c'])-cost.T@now['p'],[-.5,0,0,-.1])
    pos=np.flatnonzero(now['x'])
    close(cost[:,pos],np.eye(2))
    close(np.linalg.solve(cost[:,pos],now['b']),[8,7])
    print('Two sensitivity reports and all interval endpoints matched.')

def verify_other():
    v=gd_array("VALUES")
    c=gd_array("GIFT_COST")
    candidates=[]
    for a in itertools.product(range(3),repeat=4):
        if a[1]==2 or a.count(2)>2 or a.count(0)>1 or sum(c[list(a)])>8:continue
        candidates.append((sum(v[i,t] for i,t in enumerate(a)),a))
    assert max(candidates)==(21,(2,0,1,2))
    A=np.array([[1,1],[2,1]])
    b=np.array([4,6])
    lp=linprog([-3,-2],A_ub=A,b_ub=b,method='highs')
    close(lp.x,[2,2]);close(-lp.fun,10)
    close(b-A@np.array([1,3]),[0,1])
    for x in np.linspace(0,2,101):
        p=np.array([x,4-x])
        assert (A@p<=b+1e-9).all()
        close(np.array([2,2])@p,8)
    assert linprog([-1],A_ub=[[-1],[1]],b_ub=[-5,3],method='highs').status==2
    assert linprog([-2],method='highs').status==3
    close(linprog([2],method='highs').fun,0)
    print('81 coupon allocations checked. LP graph, edge and three solver states matched.')

if __name__=='__main__':
    verify_models()
    verify_reports()
    verify_other()
    print('All independent checks passed.')
