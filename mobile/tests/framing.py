"""The courier's first outdoor shot should keep the two faces, loaf and
cat clear of the touch targets. Exercise both saved and updated host insets.
"""
import argparse
from pathlib import Path

from chapter import Touch
from daypass import INSETS, AUDIT
from mobile_page import browser


SIZES=[(320,568),(375,667),(390,844),(430,932),(393,639),(834,852),
       (428,295),(487,308),(568,320),(640,320),(667,375),(740,360),
       (844,390),(932,430),(1024,768)]
PLACES="""() => {
    const v=P.village,c=v.cat,n=P.allLocations().find(p=>p.key==='lin');
    const focus=(p,y)=>P.camera.project(p.x,P.heightAt(p.x,p.z)+y,p.z);
    const points={Lin:focus(n,1.265),Man:focus(v,1.261),Loaf:focus(v,.941),Cat:focus(c,.28)};
    const issues=[];
    for(const key of Object.keys(points)){
        const {x,y}=points[key];
        const margin=4;
        for(const e of document.querySelectorAll('#hud button,.row-status,.trick,#walk-pad')){
            if(getComputedStyle(e).visibility==='hidden')continue;
            const box=e.getBoundingClientRect();
            if(x>=box.left-margin&&x<=box.right+margin&&y>=box.top-margin&&y<=box.bottom+margin)
                issues.push([key,Math.round(x),Math.round(y),e.dataset.id||e.className]);
        }
    }
    return issues;
}"""


def framing(b,url):
    g=Touch(b,url,SIZES[0],True)
    p=g.page
    p.evaluate("P.change({story:2});P.landHere(-.493,.713,.331);P.toVillage(true)")
    failures=[]
    for size in SIZES:
        p.set_viewport_size(dict(zip(("width","height"),size)))
        p.evaluate("P.resize()")
        p.evaluate(INSETS)
        for quality in (0,1):
            p.evaluate("q=>P.quality=q",quality)
            g.step(.07)
            g.step(.04)
            bad=p.evaluate(AUDIT)+p.evaluate(PLACES)
            if bad:
                failures.append((size,quality,bad))
            print("checked",size,quality,bad)
    assert not failures,failures
    assert not g.errors,g.errors
    print("PASS",len(SIZES)*2,"delivery layouts, visible cast and reachable controls")
    p.close()


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("directory",type=Path)
    args=ap.parse_args()
    with browser(args.directory) as (b,url):
        framing(b,url)
