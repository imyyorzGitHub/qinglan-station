"""Free exploration, 3D object picking, ink and finger swipes.

No plot shortcuts, scripted scrolling or granting stock. Time only advances
between touches, or while the player's chosen walk is in progress.
"""
import argparse
from pathlib import Path
from homecoming import Player
from mobile_page import browser, mobile
from lifecycle import CHROME, tap
from host_contract import wait


def screen(g, x, y):
    return g.page.evaluate("""([x,y])=>{
        const a=P.display;
        return a.turn===1?[a.width-y,x]:a.turn===-1?[y,a.height-x]:[x,y];
    }""",[x,y])


def swipe_page(g):
    g.tap("tab-proof")
    p=g.page
    def info():
        return p.evaluate("""()=>{
            const obj=document.getElementById('book-body'),b=P.fieldBox(obj);
            return [b.left+.47*b.width,b.top+.82*b.height,b.top+.16*b.height,
                    obj.scrollTop,obj.scrollHeight-obj.clientHeight,P.input===null];
        }""")
    x,y0,y1,position,room,_=info()
    assert room>20 and position==0,info()
    # Pull the page up, even when the WebView itself is still portrait.
    for i in range(10):
        g.drag(screen(g,x,y0),screen(g,x,y1))
        p.wait_for_timeout(160)
        state=info()
        assert state[3]>position and state[5],(state,position)
        position=state[3]
        if position>=room-1:break
    assert position>=room-1,(info(),room)
    g.tap("why-limit")
    assert "上界" in g.hud()
    g.check("P.dawn.weights.join()==='0,0'&&!P.dawn.proved")
    g.tap("leave")


def inspect_world(g):
    g.get_baking()
    p=g.page
    # Hit the 3D street sign itself. No menu point or map step.
    def position(key):
        return p.evaluate("""key=>{
            const o=P.village.anchors.find(q=>q.key===key);
            const a=P.camera.project(o.x,P.heightAt(o.x,o.z)+o.h,o.z);
            return [a.x,a.y,a.depth];
        }""",key)
    x,y,d=position("slate")
    assert d>0 and 0<x<p.viewport_size["width"],(x,y,d)
    p.touchscreen.tap(x,y)
    g.events+=1
    p.evaluate("P.advance(450)")
    g.step()
    g.expect("doorstep")
    g.check("P.stage.leaf==='slate'&&!P.dawn.heard")
    g.tap("leave");g.expect("town")
    for mode in ("tree","tower","mill"):
        g.tap("day-chart");g.drive("walk-"+mode)
        g.expect("lookout")
        g.check("P.stage.place==='"+mode+"'")
        g.drag((203,300),(88,310))
        g.check("P.stage.turn>.19")
        if mode=="tower":
            g.tap("coast-view")
            assert "二十里" in g.hud()
            g.tap("coast-view")
        g.tap("leave")
    g.check("!P.dawn.heard&&!P.book.coins&&P.book.phase===0&&!P.dawn.prints.length")


def exercise(g):
    inspect_world(g)
    g.bench()
    # A bad drop, two different recipes, moving a single fruit between
    # pieces and physically stamping the result. Never use a 'solve' key.
    g.move_piece("apricot-bin","spot-3")
    g.check("P.totals.fruit===6&&!P.dawn.history.length")
    g.move_piece("dough-bin","spot-0")
    g.move_piece("dough-bin","spot-3")
    g.move_piece("apricot-bin","spot-0")
    g.move_piece("apricot-bin","spot-0")
    g.move_piece("spot-0","spot-3")
    g.check("P.dawn.board.join()==='1,-1,-1,1'&&P.totals.total===4")
    g.tap("press-tool")
    g.check("P.dawn.prints.length===1&&P.dawn.prints[0].join()==='0,2,0'")
    g.tap("notes");swipe_page(g)
    g.expect("workbench")
    g.tap("rotate")
    g.check("P.display.turn===1")
    g.move_piece("apricot-bin","spot-3")
    g.check("P.totals.total===5")
    g.tap("press-tool")
    g.tap("notes")
    swipe_page(g)
    g.tap("street")
    g.tap("settings");g.tap("side");g.tap("leave")
    g.check("P.display.turn===-1")
    g.bench();g.tap("notes")
    swipe_page(g)
    g.check("P.dawn.prints.length===2&&P.totals.total===5&&!P.dawn.heard&&!P.dawn.order")
    g.resume("workbench")
    g.check("P.totals.total===5&&P.dawn.prints.length===2&&!P.book.phase")
    print("PASS independent walk, picking, exchanging, three swipe axes and resume",g.events)


def compare_trays(g):
    g.get_baking()
    g.bench()
    for i in range(3):g.make_one(i,2)
    g.tap("press-tool")
    g.knead(3)
    g.move_piece("spot-0","spot-3")
    g.tap("press-tool")
    g.tap("notes");g.press("cuts")
    g.check("P.totals.total===10&&!P.dawn.proved&&P.stage.cutting")
    g.press("cut-0")
    g.check("P.stage.removed===1&&P.totals.total===10")
    assert "少收 3 枚" in g.hud()
    g.press("other-print")
    g.check("P.stage.removed===0&&P.stage.selected===1")
    g.press("cuts-back");g.tap("leave")
    for i in [1,2]:
        g.tap("spot-"+str(i));g.tap("spot-"+str(i));g.tap("stamp")
    g.check("P.dawn.board.join()==='1,1,1,1'&&P.dawn.prints.length===4")
    g.tap("notes");g.press("cuts")
    g.check("P.dawn.proved&&!P.dawn.packedProof")
    assert "已证最优" in g.hud()
    g.tap("leave");g.tap("street");g.pier();g.bench()
    g.tap("stamp")
    g.tap("spot-1");g.tap("apricot-bin");g.tap("stamp")
    g.tap("notes");g.press("cuts")
    g.check("P.dawn.proved&&P.dawn.packedProof&&P.dawn.matrix.every(n=>n===-1)")
    assert g.page.locator(".cut-out:disabled").count()==3
    g.press("cut-0")
    assert "少收 3 枚" in g.hud()
    g.check("P.totals.total===11&&P.dawn.order&&P.dawn.prints.length===6")
    g.tap("leave");g.resume("workbench")
    g.check("P.dawn.packedProof&&P.dawn.proved")
    g.tap("street");g.tap("settings");g.tap("side");g.tap("leave")
    g.bench();g.light();g.shop(11)
    # Proof by stock coverage is independent of the price stamp sliders.
    g.check("P.goldenSail(P.book)");g.tap("pay-10");g.tap("skip");g.expect("pilot")
    g.tap("rotate")
    # A locked portrait host can still be held with the earpiece on the right.
    g.check("P.display.turn===-1")
    for i,k in enumerate([3,-3]):
        g.drag(g.mooring(i,0),g.mooring(i,k))
    g.check("P.stage.course.clear&&P.dawn.marks.join()==='3,-3'")
    g.tap("reset-lights");g.tap("rotate")
    g.check("P.display.turn===0")
    g.sail();g.tap("skip");g.meet();g.tap("skip")
    g.expect("candles");g.tap("rotate")
    g.check("P.display.turn===-1&&P.book.coins===1")
    g.drag(g.point_btn("wick-0"),g.point_btn("wick-4"))
    g.check("P.dawn.wishes===31")
    g.step(2.56);g.tap("rotate")
    g.expect("homeward")
    g.tap("replay");g.tap("rewind")
    # A fourth roll pays for the bulb. A street proof earns no order trophy.
    g.tap("spot-1");g.tap("spot-1")
    g.check("P.dawn.order&&P.dawn.proved&&P.totals.total===10")
    g.tap("fire");g.tap("fast-burn");g.expect("smith")
    g.check("P.book.take===10&&!P.goldenSail(P.book)&&!document.querySelector('[data-id=argue]')")
    g.tap("pay-10");g.expect("lamp")
    g.check("P.book.coins===0&&P.dawn.spend===10")
    g.tap("skip");g.sail();g.tap("skip");g.meet();g.tap("skip")
    g.drag(g.point_btn("wick-0"),g.point_btn("wick-4"));g.step(2.51)
    g.expect("homeward");g.tap("replay");g.tap("rewind")
    g.tap("offer");g.tap("release-order")
    g.tap("notes")
    g.press("pick-4");g.press("lay-out")
    g.check("P.totals.total===10&&P.dawn.proved&&!P.dawn.tags.length")
    g.tap("fire");g.tap("fast-burn");g.expect("smith")
    g.check("P.goldenSail(P.book)&&!P.dawn.order")
    print("PASS two physical proofs, rotated buoys, candle strokes and four-roll funding",g.events)


def paper_oven(b,url):
    errors=[]
    p=mobile(b,(320,568),1,errors)
    p.add_init_script(CHROME)
    p.goto(url)
    wait(p,"window.Pocket&&Pocket.problem&&Pocket.port.ready")
    p.evaluate("window.P=Pocket;window.first=JSON.stringify(P.book);true")
    tap(p,"#compat")
    panel=p.locator("#paper-bakery")
    assert "生日这天" in panel.inner_text()
    def choose(key):
        tap(p,'#paper-bakery [data-id="'+key+'"]')
    choose("mix0");choose("wrap")
    assert "还差 7 枚" in panel.inner_text()
    choose("again");choose("mix1");choose("take0")
    assert "面团 4" in panel.inner_text()
    for i in [1,0,1,0]:choose("mix"+str(i))
    choose("wrap")
    assert "筹够了十枚" in panel.inner_text() and "下一场" not in panel.inner_text()
    choose("retry")
    wait(p,"P.failures.length===2")
    assert p.evaluate("JSON.stringify(P.book)===window.first&&!writes.length")
    assert all("图形暂不可用" in s for s in errors),errors
    p.close()
    print("PASS no WebGL rehearsal and no diary writes")


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("directory",nargs="?",type=Path,default=Path(".private/homecoming/test"))
    args=ap.parse_args()
    with browser(args.directory,webgl=False) as (b,url):
        paper_oven(b,url)
    with browser(args.directory) as (b,url):
        for size,fn in [((360,640),exercise),((390,844),compare_trays)]:
            player=Player(b,url,size,True)
            try:fn(player)
            except Exception:
                print(player.page.evaluate("[P.stage.key,P.stage.leaf,P.view,P.dawn.board]"),player.hud()[:100])
                raise
            finally:player.page.close()
