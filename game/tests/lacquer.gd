extends "res://tests/sight.gd"
## Actual corner of the bakery, before and after fitting the little bell.
## Digits can be captured across the change of grip at 60 Hz.
var w
func show_frame(label):
    if "all" in options or label in options:await git(label)
    if "angles" in options and label in ["loose","lift25","lift82","peal1-5"]:
        var hold=c.cam.transform
        var zoom=c.cam.fov
        var moving=label=="lift82" or label=="peal1-5"
        var d=1. if moving else .0
        var sky=w.bell.global_position
        var where=sky-Vector3.UP*(.692-.066*d)
        for j in 6:
            var dist=[1.263,1.198,1.187,1.346,1.381,1.291][j]-.169*d
            var angle=[.65,.0,-.35,-.56,-.811,.916][j]
            var dy=[-1.218,-.976,-1.037,-1.244,-1.103,-1.041][j]+.139*d
            c.cam.position=sky+Vector3(sin(angle)*dist,dy,cos(angle)*dist)
            c.cam.look_at(where)
            c.cam.fov=[41.,44.6,46.8,39.3,41.4,40.3][j]
            await git(label+"c"+str(j))
        c.cam.transform=hold
        c.cam.fov=zoom
func close_up():
    g.play()
    g.film.skip()
    b.phase=b.CLOSED
    b.water=true
    b.delivered=true
    b.repaired=true
    b.milled=true
    b.shaken=7
    b.fruit_bits=63
    b.gates=[0,2,0]
    b.picked=[true,true,true]
    b.tray=[0,1,0,1]
    b.sold=[0,1,2,3]
    if "mark" in options:b.emblem=[[0,3,5,0,256,256],[11,1,1,0,100,138]]
    g.sync()
    w=g.chime
    h.warp(g.land.at(.37,-.741),2.97)
    step(2.127)
    g.quest.interact("bell")
    step(.981)
    if "clear" in options:g.ui.visible=false
    await show_frame("loose")
    g.hands.press(KEY_SPACE)
    for j in 83:
        g.advance(1./60.)
        if j in [3,9,16,20,23,25,27,29,34,39,42,48,52,60,68,82]:
            await show_frame("lift"+str(j))
    for j in 3:
        w.action()
        for i in 66:
            g.advance(1./60.)
            if (j==0 and i in [2,4,6,8,10,13,18,25,30,35,39,47,57,65]) or (j>0 and i in [5,8,11,14,21,39,60]):
                await show_frame("peal"+str(j)+"-"+str(i))
    step(.643)
    await show_frame("reply")
    g.film.skip()
    step(1.4)
    await show_frame("back")
