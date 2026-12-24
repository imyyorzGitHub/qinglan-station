extends SceneTree
const Mechanics=preload("res://systems/cogwork.gd")
var errors=0
var states=0
var assists=0
func verify(ok,label):
    if not ok:
        errors+=1
        printerr("FAIL ",label)
func _initialize():
    for a in 15:
        for b in 15:
            var d=absi(a%5-b%5)+absi(floori(a*.2)-floori(b*.2))
            verify(Mechanics.adjacent(a,b)==(d==1),"neighbours")
            if d==1: verify(Mechanics.handedness(a)!=Mechanics.handedness(b),"teeth")
    for n in [3,4]:
        var box=Mechanics.new()
        box.setup(n)
        verify(box.answers.size()==(33 if n==3 else 15),"all layouts")
        var won=0
        for bits in 1024:
            var row=[]
            for k in 10:
                if bits&(1<<k): row.append(box.PINS[k])
            if row.size()>5: continue
            states+=1
            box.picked=row.duplicate()
            box.recalc()
            box.order.clear()
            if box.won(): won+=1
            if box.left()==0:
                for pin in box.PINS:
                    if pin not in row: verify(not box.update(pin),"stock")
            var cap=0
            while not box.won() and cap<10:
                cap+=1
                var tip=box.suggest()
                var old=box.picked.duplicate()
                verify(box.update(tip),"tip")
                if not box.won():
                    verify(box.undo() and box.picked==old,"undo")
                    box.update(tip)
                assists+=1
            verify(box.won(),"reachable "+str(row))
        verify(won==box.answers.size(),"catalogue")
        box.setup(n)
        verify(box.update(1) and box.update(1,3) and box.picked==[3],"drag")
        verify(not box.update(-1) and not box.update(box.HUB) and not box.update(1,3),"locks")
        verify(box.return_all() and box.picked.is_empty() and box.undo() and box.picked==[3],"undo reset")
    print("Market: ",states," layouts, ",assists," hints, ",errors," failures")
    quit(1 if errors else 0)

