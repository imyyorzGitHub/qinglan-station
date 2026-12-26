extends RefCounted
## Direct manipulation of the same stock that the recipe shortcuts use.
## The drag is only a preview. A valid drop commits a single transaction.
const Book=preload("res://systems/bakery.gd")
var g
var tray
var tally=preload("res://actors/tally.gd").new()
var tile=-1
var chosen=-1
var stock
var camera
var pointer=-1
var type=""
var spot=-1
var source
var original:Transform3D
var moving=false
var placed=false
var blank
var flour
var point=Vector2.ZERO
var finger=false
var subtitle=""
var last="+1"
var last_time=.0
var target=-1
var plan={}
var heat=.0
var right_button=false
func setup(owner):
    g=owner
    tray=g.galley
    stock=g.book
    camera=g.lens.cam
func reset():
    tally.reset(g)
    stop()
    discard()
    last_time=.0
func stop(keep_sun=false):
    if not keep_sun and tally.halves.holding:tally.halves.clear()
    if moving and is_instance_valid(source):
        source.global_transform=original
    if moving:
        if g.mode=="prep": g.hero.focus=tray.table_pos+Vector3(-.04,1.04,.21)
        elif g.mode=="counter":
            var who=g.crowd.order_key()
            if who!="": g.hero.focus=g.crowd.eye(who)
    moving=false
    source=null
    pointer=-1
    type=""
    tile=-1
    chosen=-1
    target=-1
    spot=-1
    subtitle=""
    plan.clear()
func discard():
    if not placed: return
    tray.rolling.settle()
    if is_instance_valid(blank): blank.free()
    if is_instance_valid(flour): flour.visible=true
    blank=null
    flour=null
    placed=false
func tick(dt):
    tally.tick(g,dt)
    last_time=maxf(.0,last_time-dt)
    heat=maxf(.0,heat-dt)
    if moving and is_instance_valid(source):
        position_drag()
    if placed and is_instance_valid(blank) and heat>0. and not tray.rolling.local and type!="loose":
        blank.scale.y=1.14-.29*sin(heat*PI/.25)
func label(msg):
    last=msg
    last_time=2.24
func projected(node):
    if not is_instance_valid(node): return Vector2.INF
    return camera.unproject_position(node.global_position+Vector3.UP*.045)
func nearest_ingredient(kind:int,place:Vector2):
    var best=INF
    var obj
    for j in range(0 if kind==0 else 4,4 if kind==0 else 10):
        var item=tray.ingredients[j]
        if not item.visible: continue
        var delta=projected(item).distance_squared_to(place)
        if delta<best: obj=item;best=delta
    return obj
func slot_at(p:Vector2):
    var y=minf(1.,g.ui.height()/810.)
    var closest=89.*maxf(.81,y)
    var slot=-1
    for i in 4:
        var at=camera.unproject_position(tray.tray_point(i))
        var d=Vector2(p.x-at.x,(p.y-at.y)*.89).length()
        if d<closest:
            closest=d
            slot=i
    return slot
func bin(kind:int):
    var pt=tray.table_pos+Vector3(-.873,.98,-.03) if kind==0 else tray.table_pos+Vector3(.857,1.121,-.09)
    return camera.unproject_position(pt)
func begin(i:int,p:Vector2,key:String,touch:bool,right:bool):
    if pointer>=0 or g.modal!="" or g.mode not in ["prep","counter"]: return false
    if key!="" and not key.begins_with("sell@") and not key.begins_with("sort@"): return false
    if tray.shaping>.0 or g.lens.still_moving() and g.elapsed<.287: return false
    stop()
    if g.mode=="prep":tray.exchange.clear()
    if g.mode=="counter":
        if stock.phase!=Book.OPEN or tray.sash.active or g.glaze.active: return false
        var j=int(key.get_slice("@",1)) if key!="" else tray.pick_bun(g.lens,p,true,1.21)
        if j<0 or j>=stock.tray.size() or j in stock.sold: return false
        type="serve"
        spot=j
        source=tray.bread_slots[spot]
    else:
        if key=="" and not right and tally.ready_to_use(g):tile=tally.at(camera,p)
        var j=int(key.get_slice("@",1)) if key!="" else slot_at(p)
        if tile>=0:
            if tally.owner[tile]>=0 or (tile<4 and placed):
                type="crescent" if tally.split_sun(tile) else "roundel"
                source=tally.tokens[tile].face
            else:
                spot=0 if tile<4 else 1
                source=nearest_ingredient(spot,p)
                type="flour" if spot==0 else "fruit"
                if source==null:return false
        elif tally.arm>=0 and not right and j>=0 and j<stock.tray.size():
            chosen=j
            source=tray.slices[j]
            type="assign"
        elif placed and (j==stock.tray.size() or tray.rolling.catch_dough(camera,p)):
            type="loose"
            source=blank
        elif j>=0 and j<stock.tray.size():
            tray.finish_shaping()
            type="bun"
            spot=j
            source=tray.slices[j]
        else:
            var best=113.
            for n in 2:
                var piece=nearest_ingredient(n,p)
                if piece!=null:
                    var d=projected(piece).distance_to(p)
                    if d<best:
                        best=d
                        source=piece
                        type="flour" if n==0 else "fruit"
                        spot=n
                var sample=tray.examples[n]
                var r=projected(sample).distance_to(p)
                if r<best:
                    best=r
                    source=sample
                    type="example"
                    spot=n
    if not is_instance_valid(source): return false
    point=p
    pointer=i
    finger=touch
    right_button=right
    original=source.global_transform
    return true
func position_drag():
    if type=="crescent":
        tally.halves.grab(g,tally,tile,point)
        return
    var depth=2.136 if type=="serve" else 1.931
    var pos=camera.project_position(point,depth)
    var lift=1.+.041*sin(g.clock*11.)
    var base=original.basis
    var twist=Vector3.UP if type in ["fruit","flour"] else Vector3.FORWARD
    var factor=lift*(1.114 if type in ["flour","fruit"] else .913)
    if type=="serve" and over_buyer():
        # Ease the last few centimetres onto the parcel. Even a touch
        # near a face leaves the customer's eyes and smile visible.
        var buyer=g.crowd.where(g.crowd.order_key())
        var near=g.crowd.Passover.destination(g.hero.body,buyer)
        var centre=camera.unproject_position(buyer.position+Vector3.UP*(1.237*buyer.scale.x))
        var amount=1.-smoothstep(95.,257.,point.distance_to(centre))
        pos=pos.lerp(near+Vector3(.0,.13,-.12),.82*amount)
        factor*=1.-.273*amount
    source.global_transform=Transform3D(base.rotated(twist,.156*sin(g.clock*6.)).scaled(Vector3.ONE*factor),pos)
    g.hero.focus=pos
func over_buyer():
    var buyer=g.crowd.order_key()
    if buyer=="" or not g.crowd.can_serve(): return false
    var head=camera.unproject_position(g.crowd.eye(buyer))
    var hand=camera.unproject_position(g.crowd.where(buyer).item_spot.global_position)
    var reach=810.
    return absf(point.x-lerpf(head.x,hand.x,.38))<reach*.205 and point.y<maxf(head.y+.226*reach,hand.y+.105*reach) and point.y>head.y-reach*.325
func idea(dx,dy):
    var x=stock.tray.count(Book.PIE)+dx
    var y=stock.tray.count(Book.ROLL)+dy
    if x<0 or y<0 or x+y>4 or 2*x+y>6: return
    plan={"amount":x*stock.price(Book.PIE)+y*stock.price(Book.ROLL),"left":[4-x-y,6-2*x-y]}
    var pending=Book.Promise.pending(stock)
    if pending:plan["order"]=Book.Promise.warning(pending,x,y)
func splitting(index):
    return stock.dough()>0 and index>=0 and index<stock.tray.size() and stock.tray[index]==Book.PIE
func joining(i,j):
    return i!=j and i>=0 and i<stock.tray.size() and j>=0 and j<stock.tray.size() and stock.tray[i]==Book.ROLL and stock.tray[j]==Book.ROLL
func drag(i:int,p:Vector2):
    if pointer!=i or not is_instance_valid(source): return
    if type in ["roundel","assign"]:return
    if not moving:
        if type=="loose":
            tray.rolling.settle()
            original=source.global_transform
        moving=true
        g.sound.play("pat",-6.,1.08)
        if g.mode=="prep": g.hero.body.pose("hand",.78)
    point=p-(Vector2(0.,49.) if finger else Vector2.ZERO)
    position_drag()
    if type=="crescent":
        var other=tally.at(camera,p)
        var roll=tally.owner[other] if tally.split_sun(other) else slot_at(point)
        target=roll if joining(tally.owner[tile],roll) else -1
        plan.clear()
        if target>=0:idea(1,-2)
        subtitle="松手，两半拼成一枚" if target>=0 else "把这半枚移到另一半或另一只卷上"
        return
    target=slot_at(point)
    var existing=target>=0 and target<stock.tray.size()
    plan.clear()
    match type:
        "serve":
            if over_buyer(): subtitle="松开，递给"+g.crowd.ALIASES[g.crowd.order_key()]
            else: subtitle="拖到客人身边，松开手"
        "example":
            subtitle="放进盘里，做一份"+Book.GOODS[spot]
            if target>=0: idea(1-spot,spot)
        "flour","loose":
            if splitting(target):
                subtitle="用这份面团，把一只杏派分成两个甜卷"
                idea(-1,2)
            elif type=="loose" and stock.fruit()==0: subtitle="拖到杏派上，就能分到两颗杏子"
            elif type=="loose": subtitle="拖回面板，收回面团"
            elif stock.fruit()==0: subtitle="杏子用完了。把面团拖到杏派上，试着分一分"
            else: subtitle="放进烤盘，再添杏子"
        "fruit":
            if existing and stock.tray[target]==Book.ROLL: subtitle="再添一颗，改成杏派"
            elif existing: subtitle="杏派里已经有两颗杏啦"
            elif target>=0 and not stock.room(Book.ROLL): subtitle="放到甜卷上，改成杏派"
            else: subtitle="放进盘里，裹成甜卷"
            if target>=0:
                if existing and stock.tray[target]==Book.ROLL: idea(1,-1)
                elif not existing: idea(0,1)
        "bun":
            var side=point.x-g.ui.width()*.5
            if joining(spot,target) and not right_button:
                subtitle="两只甜卷合成杏派，退回一份面团"
                idea(1,-2)
            elif stock.tray[spot]==Book.PIE: subtitle="拖到杏篮退一颗杏，拖到面板全部收回"
            elif side>98. and stock.fruit()>0: subtitle="拖到杏篮，再加一颗杏"
            else: subtitle="拖到面板，收回原料"
            if right_button or side>237.:
                var dx=1 if stock.tray[spot]==Book.ROLL else -1
                idea(dx,-dx)
                subtitle="还一颗杏，改成甜卷" if dx<0 else "再添一颗，改成杏派" if not plan.is_empty() else "篮子里没杏子啦"
            elif side< -231.:
                idea(stock.tray[spot]-1,-stock.tray[spot])
                subtitle="放回全部原料"
func last_dough():
    return placed and stock.fruit()==0 and stock.dough()>0 and Book.PIE in stock.tray
func stage(held=null):
    if placed:
        label("把面团拖到一只杏派上" if last_dough() else "再往面团上放一颗杏")
        return
    var can_split=stock.phase==Book.WAIT and stock.ready() and stock.dough()>0 and Book.PIE in stock.tray
    if not stock.room(Book.ROLL) and not can_split:
        label("没有多余的原料啦")
        return
    var j=stock.tray.size()
    flour=tray.ingredients[stock.dough()-1]
    flour.visible=false
    blank=tray.kit.make("Dough",tray.pan,tray.SLOTS[j],.23,1.14)
    g.life.impact(tray.tray_point(j),5)
    tray.rolling.start(blank,held.origin if held!=null else flour.global_position,blank.global_position,true,held)
    g.sound.play("knead",-1.71,.91)
    placed=true
    heat=.25
    label("杏子都在派里。把这份面团拖到一只派上" if last_dough() else "往面团上放一颗杏")
func swap_pastry(i,held=null,fruit_in_hand=false):
    if i<0 or i>=stock.tray.size(): return
    var before=stock.projected()
    var next=Book.ROLL if stock.tray[i]==Book.PIE else Book.PIE
    if not stock.change_pastry(i,next):
        label("一颗杏都不剩啦")
        return
    discard()
    var p=tray.tray_point(i)
    tray.exchange.change(g,i,next==Book.PIE,held,fruit_in_hand)
    var change=stock.projected()-before
    var words="多放一颗杏" if next==Book.PIE else "退回一颗杏"
    if change!=0: words+="    预计收入  %s%d 枚"%["+" if change>0 else "−",absi(change)]
    else: words+="    收入不变"
    label(words)
    var adding=next==Book.PIE
    g.life.impact(p,7)
    tray.rolling.look_time=.67
    g.sound.play("knead",-1.9,1.106 if adding else .876)
    g.save_game(false)
func apply_token(j):
    if g.mode!="prep" or not tally.ready_to_use(g) or pointer!=-1 or tray.shaping>.0:return
    if tally.arm<0:return
    var from=tally.first_roll()
    if not tally.eligible(stock,j):
        if from>=0:label("另一半在别的甜卷里")
        else:label("这只派已经有两颗杏啦" if tally.arm>=4 else "要找一只杏派，里面有两颗杏")
        return
    var divide=tally.arm<4
    tally.clear_selection()
    if from>=0:reshape(from,j)
    elif divide:reshape(j)
    else:swap_pastry(j)

func shortcut():
    if stock.dough()>0 and Book.PIE in stock.tray: return "split"
    if stock.tray.count(Book.ROLL)>1: return "join"
    return ""
func pair():
    if g.mode!="prep" or pointer!=-1 or tray.shaping>.0: return
    match shortcut():
        "split": reshape(stock.tray.rfind(Book.PIE))
        "join": reshape(stock.tray.rfind(Book.ROLL),stock.tray.find(Book.ROLL))
func reshape(index,other=-1,held=null):
    var before=stock.projected()
    if not stock.reshape(index,other): return
    var split=other==-1
    if not split:tally.join_suns(g,index,other)
    if split and held==null and placed:held=blank.global_transform
    discard()
    tray.exchange.pair(g,index,other,held)
    var end=index if split else (other-1 if other>index else other)
    var dest=tray.tray_point(end)
    g.life.impact(dest,8)
    tray.rolling.look_time=.649
    g.sound.play("knead",-1.22,1.17 if split else .886)
    g.sound.play("pat",-4.,1.08,.228)
    var gain=stock.projected()-before
    var text="多用一份面团" if split else "退回一份面团"
    text+="    预计收入  %s%d 枚"%["+" if gain>0 else "−",absi(gain)] if gain!=0 else "    收入不变"
    label(text)
    g.save_game(false)
func release(i:int,p:Vector2,cancelled=false):
    if i!=pointer: return
    if cancelled or not is_instance_valid(source):
        stop()
        return
    if type=="assign":
        var j=chosen
        stop()
        if slot_at(p)==j:apply_token(j)
        return
    if tile>=0:
        if not moving:
            var same=tile
            stop()
            if tally.at(camera,p)==same:tally.select(g,same)
            return
        tally.clear_selection()
        if type=="crescent":
            drag(i,p)
            var other=target
            var from=tally.owner[tile]
            stop(other>=0)
            if other>=0:reshape(from,other)
            if tally.halves.holding:tally.halves.clear()
            return
    if moving: drag(i,p)
    var held=source.global_transform if moving else null
    var origin=source.global_position
    var over=target
    if moving and finger and over<0: over=slot_at(p)
    var gesture=moving
    var mode=type
    var index=spot
    var side=point.x-g.ui.width()*.5
    var is_right=right_button
    var serving=mode=="serve" and over_buyer()
    var glaze=mode=="serve" and gesture and g.glaze.vessel.visible and p.distance_to(projected(g.glaze.vessel))<84.
    stop()
    last_time=.0
    match mode:
        "serve":
            if glaze: g.glaze.begin(index)
            elif not gesture or serving: g.quest.serve(index,origin if gesture else null)
        "loose":
            if gesture and splitting(over): reshape(over,-1,held)
            elif not gesture or over<0: discard()
        "example":
            if not gesture or over>=0: g.quest.mixing(index)
        "flour":
            if gesture and splitting(over): reshape(over,-1,held)
            elif not gesture or over>=0: stage(held)
        "fruit":
            if not gesture:
                if placed or stock.room(Book.ROLL): g.quest.mixing(Book.ROLL)
                elif Book.ROLL in stock.tray: swap_pastry(stock.tray.find(Book.ROLL))
                return
            if over<0: return
            if over<stock.tray.size():
                if stock.tray[over]==Book.ROLL: swap_pastry(over,held,true)
                else: label("这份杏派已经放满了")
            else: g.quest.mixing(Book.ROLL,origin)
        "bun":
            if is_right or (gesture and side>237.):
                swap_pastry(index,held)
            elif not gesture and last_dough() and splitting(index):reshape(index)
            elif gesture and joining(index,over): reshape(index,over,held)
            elif not gesture or side< -231.: g.quest.remove_bun(index)

