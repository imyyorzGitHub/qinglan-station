extends SceneTree
## Vignettes are reconstructed from ordinary game records. Test every
## public boarding point and every possible order on the two last days.
const Stock=preload("res://systems/day_pass.gd")
const Book=preload("res://systems/bakery.gd")
const Car=preload("res://systems/vouchers.gd")
const Letter=preload("res://systems/ticket_letter.gd")
const Reader=preload("res://systems/ticket_png.gd")
const Turn=preload("res://systems/ticket_turn.gd")
const Market=preload("res://tests/hundredth.gd")
const Sheet=preload("res://systems/round_sheet.gd")
const Ginger=preload("res://actors/bread_cat.gd")
var tests=0
var errors=0
var letters=0
var script_note=Letter.new()

func verify(condition,msg):
    tests+=1
    if condition:return true
    if errors<8:printerr("FAIL ",msg)
    errors+=1
    return false

func read(state,theme=-1):
    var copy=state.duplicate(true)
    var note=script_note.make(state,theme)
    if not verify(note.size()==4,"three lines and a stamp "+str([state.day,state.bags])):return []
    verify(state==copy,"original record")
    verify(note==script_note.make(state,theme),"same on restart")
    verify(note[0] in range(Stock.ALL.size()) and ResourceLoader.exists(Stock.IMAGES+Stock.ALL[note[0]]+".jpg"),"town stamp")
    for j in range(1,4):
        verify(note[j] is String and note[j].length()>=3 and note[j].length()<=24 and not "\n" in note[j],"legible line "+note[j])
    letters+=1
    return note

func paper_trips():
    var cover=Image.create(43,39,false,Image.FORMAT_RGB8)
    cover.fill(Color.CORNFLOWER_BLUE)
    for k in Stock.ALL.size():
        var state=Stock.record(Stock.ALL[k])
        var note=read(state,k)
        print("ON BOARD ",Stock.ALL[k]," ",note)
        if note.is_empty():return
        for personal in [true,false]:
            var bytes=Reader.issue(cover.save_png_to_buffer(),state,k%3,personal,k)
            var meta={}
            var in_hand=Reader.read_ticket(bytes,meta)
            verify(in_hand==state and Stock.match_visit(in_hand)==k,"same visit")
            verify(meta.get("photo",false)==personal and meta.get("view",-1)==k%3,"local framing")
            verify(script_note.make(in_hand,k)==note,"caption")
            verify(meta.get("motif",-1)==(k if personal else -1),"bounded vignette")
            verify(not in_hand.has("ticket_motif"),"no decoration in the ledger")
        verify(note[0]==k,"stamp at "+Stock.ALL[k])
        state["ticket_photo"]="no"
        var included=Reader.issue(cover.save_png_to_buffer(),state,k%3)
        var extra={}
        var safe=Reader.read_ticket(included,extra)
        verify(not extra.has("photo") and not safe.has("ticket_photo") and safe==Stock.record(Stock.ALL[k]),"strictly decorative")
    verify(not script_note.make({}) and not script_note.make({"revision":2}),"empty or invalid ledger")

func month_end(earlier):
    var start=Book.new()
    if not verify(start.restore(Stock.record("echo")),"arrival"):return
    start.wheels[3]=false
    start.tutorial.append("first_coach")
    if earlier:
        if not verify(Market.book_and_bake(start,earlier),"day five after "+str(earlier)):return
        start.wheels=[-1.787,4.146,.341,true]
        var at_breakfast=read(start.save_data())
        if at_breakfast.is_empty():return
        verify(at_breakfast[3].contains(str(100-start.bags)),"distance to the hundredth")
        start.wheels[3]=false
    var lists=0
    var branch=0
    for plan in Car.all(start.day).all:
        var b=Book.new()
        if not verify(b.restore(start.save_data()) and Car.board(b,plan[0].duplicate()),"board ordinary train"):return
        for i in 6:
            if plan[0][i]>0:verify(Car.punch(b,i,plan[0][i]),"serve")
        if not verify(Car.confirm(b),"one booking"):return
        b.rides+=1
        lists+=1
        var once=start.day==5 and Car.layout(plan[0])==[0,2,3,4]
        if once:b.tutorial.append("gu:the_sea")
        var note=read(b.save_data())
        if note.is_empty():return
        var tally="%d 位客人，订了 %d 袋早餐。"%[plan[3],plan[1]]
        verify(tally in note,"honest order")
        if once:
            if start.bags+plan[1]>=100:
                branch+=1
                verify(note[3].contains("第一百袋"),"ticket for a cat")
            if start.bags+plan[1]==99:verify(note[3].contains("九十九"),"one short")
        if start.day==4:
            verify(note[2].contains("多订")== (plan[3]==3 and plan[1]==24),"empty seat")
    verify(lists==(52 if not earlier else 141),"all orders")
    verify(branch==(2 if earlier==Market.THREE else 0),"promise")
    print("MENUS ",earlier," ",lists," successes ",branch)

func addresses():
    for i in 6:
        var entry=Market.edition(i,true)
        if not verify(not entry.is_empty(),"trip to "+str(i)):return
        var b=Book.new()
        if not verify(b.restore(entry),"town"):return
        b.wheels=[-1.787,4.146,.341,true]
        var index=Ginger.address(b)
        var before=read(b.save_data())
        if before.is_empty():return
        verify(index==i and before[2].contains(Car.NAMES[i]) and before[2].contains("100"),"person, not delivery order")
        verify(Sheet.mark(b,i),"handed over")
        var after=read(b.save_data())
        if not after.is_empty():verify(after[2].contains("已经送到"),"already delivered")
        b.tutorial.append(Ginger.KEEPSAKE)
        var receipt=read(b.save_data())
        if not receipt.is_empty():verify(not receipt[1].contains("藏了"),"no second reveal")

func seasons():
    var b=Book.new()
    if not verify(b.restore(Stock.record("soda")),"a fresh bottle"):return
    var seen={}
    for s in 8:
        var letter=read(b.save_data(),5)
        if letter.is_empty():return
        verify(not seen.has(letter[1]) and letter[0]==5,"distinct soda")
        seen[letter[1]]=true
        if s==3:
            for done in [true,false]:
                b.flowerboat=done
                var fair=read(b.save_data(),12)
                if fair.is_empty():return
                verify(fair[0]==12 and fair[1].contains("拨亮")==done,"lamps")
        if s<7:verify(Book.Bottle.turn_in(b,s,[20,0,0,0])>=0,"two litres")
    for s in 9:
        b.lantern=s
        var letter=read(b.save_data(),8)
        if letter.is_empty():return
        verify(not seen.has(letter[1]) and letter[0]==8,"distinct scene")
        seen[letter[1]]=true
    var cover=Image.create(38,35,false,Image.FORMAT_RGB8)
    cover.fill(Color.SKY_BLUE)
    for bad in [-1,18,92,5.125,"soda",true,{},[5]]:
        var entry=b.save_data()
        entry.ticket_photo=true
        entry.ticket_motif=bad
        var extra={}
        var state=Reader.read_ticket(Reader.issue(cover.save_png_to_buffer(),entry),extra)
        verify(state==b.save_data() and not extra.has("motif"),"discard invalid theme")
    for i in range(18):
        var state=Stock.record(Stock.ALL[i])
        for j in range(18):
            var letter=read(state,j)
            if letter.is_empty():return

func turn():
    for size in [Vector2(1092.,519.),Vector2(1480.,740.)]:
        for i in 81:
            var t=i*PI/80.
            var a=Turn.projection(.0,.0,size,t)
            var b=Turn.projection(1.,1.,size,t)
            verify(a.is_finite() and b.is_finite() and a.y<b.y,"no fold")
            verify(absf(a.x-b.x)<.01 or (a.x<b.x)==(t<PI*.5),"face")
            verify(absf(a.y)<size.y*.66 and b.y<size.y*.66,"uncropped")

func _initialize():
    paper_trips()
    if not errors:
        for last in [[],Market.FOUR,Market.THREE]:month_end(last)
        addresses()
        seasons()
        turn()
    print("LETTERS ",letters," ",tests," checks ",errors," errors")
    quit(1 if errors else 0)
