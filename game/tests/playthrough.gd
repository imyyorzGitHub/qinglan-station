extends Node
## Debug-only smoke, negative cases and gallery creation. Explicitly excluded
## from packaged games. Passing --test disables journal persistence.
const L=preload("res://core/linear.gd")
var app
var no_render:=false
var errs:=[]
var warnings:={}
var checks:=0
var output:=""
var all_frames:=false
var quick:=false
var start:int
func verify(ok:bool,desc:String):
    checks+=1
    if not ok:
        errs.append(desc)
        push_error("TEST: "+desc)
func audit(key:String):
    for l in app.stage.find_children("*","Control",true,false):
        if not l.visible or not l.is_visible_in_tree() or not l.has_meta("target"):continue
        var target:Vector2=l.get_meta("target")
        var d:Vector2=l.size-target
        if d.x>1.1 or d.y>4.:
            var msg="%s  %s requested %s -> %s"%[key,l.text.substr(0,55).replace("\n","/"),target,l.size]
            if not warnings.has(msg):
                warnings[msg]=true
                print("LAYOUT ",msg)
func snap(key:String,frames:int=2,store:=true):
    for i in (1 if no_render else frames):
        if no_render:await get_tree().process_frame
        else:await RenderingServer.frame_post_draw
    audit(key)
    if not no_render and store:
        var res:=get_viewport().get_texture().get_image().save_png(output.path_join(key+".png"))
        verify(res==OK,"capture "+key)
    print("STEP ",key)

func answer(at):
    var v=at.values
    match at.spec.kind:
        "rows":
            for i in at.spec.rows.size():v.answers[i]=at.spec.rows[i][2]
        "choice","report","resource":v.answer=at.spec.answer
        "tickets":v.items=[2,0,1,2]
        "plot":
            if at.spec.mode=="slack":v.pt=[1.,3.]
            elif at.spec.mode=="best":v.pt=[2.,2.]
            else:
                v.pt=[0.,4.]
                verify(at.keep()=="","first point valid")
                v.pt=[1.5,2.5]
        "transpose":v.cells=[1,2,6,2,1,5,3,1,4,12,10]
        "range":
            v.low=2.5
            v.high=3.5
            v.d=3.5
        "ledger":
            if at.spec.get("goal","")=="trial":v.x=[5.,1.,0.,1.]
            else:
                if at.spec.get("goal","")=="compare":
                    v.x=[4.,0.,1.,2.]
                    verify(at.keep()=="","comparison recorded")
                var opt=L.solve(at.model)
                v.x=opt.x
                v.p=opt.p

func run(game):
    app=game
    start=Time.get_ticks_msec()
    no_render=DisplayServer.get_name()=="headless"
    var args=OS.get_cmdline_user_args()
    all_frames=args.has("--all")
    quick=args.has("--quick")
    output=OS.get_environment("QINGLAN_QA")
    if output=="":output=ProjectSettings.globalize_path("user://qa")
    DirAccess.make_dir_recursive_absolute(output)
    app.journal.prefs.reduced=true
    app.coast.reduced=true
    if args.has("--album"):
        await photo_album()
        await finish(0)
        return
    if args.has("--archives"):
        await run_archives()
        await finish(31)
        return
    if args.has("--pier"):
        await run_pier()
        await finish(9)
        return
    if args.has("--walk"):
        await run_routes()
        await finish(16)
        return
    await snap("title",5)
    app.settings()
    await snap("settings")
    app.close_popup()
    app.begin()
    await snap("welcome",3)
    app.close_popup()
    await snap("walk",3)
    app.map_screen()
    await snap("map")
    app.popup().syllabus()
    await snap("syllabus",3)
    app.close_popup()
    for i in 4:
        app.popup().syllabus()
        var index=app.screen.Book.SYLLABUS[i][3]
        var boxes=app.modal.card.find_children("*","Button",true,false)
        verify(boxes.size()==6,"course guide links")
        boxes[1+i].pressed.emit()
        verify(app.mode=="study" and app.screen.m==index and app.modal==null,"syllabus entry "+str(i))
        app.map_screen()
    app.log_screen()
    await snap("log")
    app.next_letter()
    await snap("letter")
    app.close_popup()
    app.neighbour(0)
    await snap("cat")
    app.close_popup()
    for i in 4:
        app.at_stop(i)
        await snap("station"+str(i),2)
        app.travel(i)
        await snap("walk"+str(i),2)
    var total_steps:=0
    for m in app.book.size():
        var task=app.book[m]
        for s in task.steps.size():
            total_steps+=1
            var name_step="task_%02d_%02d"%[m+1,s+1]
            app.study(m,s)
            var view=app.screen
            var at=view.a
            await snap(name_step,2,true)
            if s==0 and (m==0 or task.site!=app.book[m-1].site):
                app.reference(m)
                await snap("reference_%s"%task.site)
                app.close_popup()
            verify(not at.evaluate().is_empty(),"initial state must require action "+name_step)
            view.validate()
            verify(not view.explained,"blocked "+name_step)
            if all_frames:await snap(name_step+"_wrong",1)
            view.hint()
            if all_frames:await snap(name_step+"_hint",1)
            view.reset()
            if at.spec.kind in ["choice","report","resource"]:
                for index in at.spec.choices.size():
                    if index==at.spec.answer:continue
                    at.values.answer=index
                    var feedback=at.evaluate()
                    verify(feedback!="" and feedback!=at.spec.hint,"individual feedback "+name_step)
                    view.desk.update()
                    view.validate()
                    verify(view.desk.refs.answers[index].get_meta("kind")=="alert","flag incorrect selection "+name_step)
                    if all_frames:await snap(name_step+"_option"+str(index),1)
                    view.reset()
            if at.spec.kind=="ledger":
                var k="p" if at.spec.get("lock_x",false) else "x"
                view.desk.open_number(k,0)
                view.desk.type_number("1")
                view.desk.type_number(".")
                view.desk.type_number("2")
                view.desk.type_number("5")
                if m==12:await snap("number",1)
                view.desk.commit_number()
                verify(at.values[k][0]==1.25,"number pad "+name_step)
                view.reset()
            answer(at)
            view.desk.update()
            var valid=at.evaluate()
            verify(valid.is_empty(),"solution "+name_step+" "+valid)
            var copy=preload("res://lessons/attempt.gd").new()
            copy.setup(task.steps[s],JSON.parse_string(JSON.stringify(at.values)))
            verify(copy.evaluate().is_empty(),"draft round trip "+name_step)
            if all_frames or at.spec.kind in ["plot","ledger","range","tickets","transpose"]:
                await snap(name_step+"_solved",1)
            view.validate()
            verify(view.explained,"explained "+name_step)
            await snap(name_step+"_pass",1,all_frames or (s==task.steps.size()-1))
        verify(app.journal.done(m),"stamp "+str(m))
    verify(app.journal.total()==14,"all stamps")
    app.finish_postcard()
    await snap("receipt")
    app.close_popup()
    app.log_screen()
    await snap("all_log")
    verify(app.screen.Book.RETELL.size()==app.book.size(),"one reflection question per task")
    for m in app.book.size():
        for s in app.book[m].steps.size():
            app.popup().review(m,s)
            verify(is_instance_valid(app.modal) and app.modal.card!=null,"review for %d.%d"%[m,s])
            if all_frames:await snap("review_%02d_%02d"%[m+1,s+1],2)
            app.close_popup()
    app.popup().review(8,1)
    app.modal.card.find_children("*","Button",true,false).back().pressed.emit()
    verify(app.mode=="study" and app.screen.m==8 and app.screen.s==1 and app.journal.total()==14,"replay preserves stamps")
    app.home()
    app.begin()
    verify(app.mode=="study" and app.screen.m==8 and app.screen.s==1,"replay resume ahead of receipt")
    app.travel(3)
    await snap("endwalk",3)
    await run_pier()
    await run_routes()
    await run_archives()
    await finish(total_steps)

func finish(total_steps):
    print("GAME TESTS ",checks," checks in ",total_steps," steps, ",errs.size()," errors; layout warnings ",warnings.size()," time ",(Time.get_ticks_msec()-start)*.001)
    for v in app.sound.players.values():v.stop()
    for i in 4:await get_tree().process_frame
    get_tree().quit(0 if errs.is_empty() else 1)


func run_pier():
    for m in app.book.size():
        for s in app.book[m].steps.size():
            var step=app.book[m].steps[s]
            if step.kind not in ["tickets","ledger"]:continue
            app.study(m,s)
            var work=app.screen
            work.open_pier()
            var yard=work.pier
            var name_="pier_%02d_%02d"%[m+1,s+1]
            await snap(name_,3)
            if step.kind=="tickets":
                yard.choose(1,2)
                verify(not L.tickets(work.a.values.items).ok,"invalid guest isolated")
                verify(yard.scene.groups[1][2].visible,"invalid coupon visible")
                await snap(name_+"_invalid")
            else:
                var code="p" if step.get("lock_x",false) else "x"
                yard.open_number(code,0)
                work.desk.type_number("1")
                work.desk.type_number(".")
                work.desk.type_number("5")
                if m==8:await snap(name_+"_pad")
                work.desk.commit_number()
                verify(is_equal_approx(work.a.values[code][0],1.5),"shared editor")
                if code=="x":
                    verify(yard.scene.groups[0][1].scale.y==.5,"half parcel")
                    yard.change_unit()
                    yard.add_amount("x",0,-1.)
                    verify(work.a.values.x[0]==1.,"half step")
                    for j in 16:yard.add_amount("x",0,1.)
                    verify(not work.a.calc().feasible,"overload")
                    if m==8:await snap(name_+"_over")
                if step.get("goal","")=="compare":
                    yard.reset()
                    yard.add_amount("x",2,1.)
                    yard.record()
                    verify(work.a.values.direct,"pier remembers direct")
            var before=JSON.stringify(work.a.values)
            work.close_pier()
            verify(before==JSON.stringify(work.a.values) and work.page.visible,"desk values")
            work.open_pier()
            verify(before==JSON.stringify(work.a.values) and not work.page.visible,"pier values")
            work.pier.reset()
            work.validate()
            verify(not work.explained,"pier negative case")
            work.pier.toggle_hint()
            verify(work.pier.explanation.text==step.hint,"pier hint")
            work.pier.toggle_hint()
            answer(work.a)
            work.desk.update()
            await snap(name_+"_solved",3)
            work.validate()
            verify(work.explained,"pier valid "+name_)
            if m==2:await snap(name_+"_pass")
            if s+1<app.book[m].steps.size():
                work.advance()
                verify(work.pier==null and work.page.visible,"page returns")
            else:work.leave()

func run_routes():
    app.travel()
    var c=app.coast
    if not no_render:
        for i in 2:
            for alt in 2:
                c.current=c.restrict_pos(Vector2(-18.4 if i==0 else 28.56,4.7))
                c.heading=(-.75 if i==0 else .75)*(1 if alt==0 else -1)
                c.camera_dist=12.7 if alt==0 else 6.
                c._update_camera(0,true)
                await snap("corner%d_%d"%[i,alt])
    c.heading=0.
    c.camera_dist=9.45
    for i in 4:
        for j in 4:
            app.travel(i)
            var destination=c.DOORS[j]+Vector2(0,1.23)
            c.go_to(j)
            for k in 500:
                if not c.has_dest:break
                c._move(.033)
            verify(app.mode=="stop" and app.last_stop==j and c.current.distance_to(destination)<.02,"walk %d -> %d"%[i,j])
    app.travel(0)
    c.go_to(1)
    app.screen._process(.02)
    app.screen.interact()
    verify(app.mode=="stop" and app.last_stop==1,"direct arrival overrides prior station")
    app.travel(0)
    c.go_to(2)
    c.pad=Vector2(0,1)
    c._move(.022)
    verify(not c.has_dest and c.target_index==-1,"manual override")
    c.stop()
    var rng=RandomNumberGenerator.new()
    rng.seed=41555
    for i in 96:
        c.current=c.restrict_pos(Vector2(rng.randf_range(-19,29),rng.randf_range(-1,5)))
        c.destination=c.restrict_pos(Vector2(rng.randf_range(-19,29),rng.randf_range(-1,5)))
        c.target_index=-1
        c.has_dest=true
        c.find_route()
        for k in 600:
            if not c.has_dest:break
            c._move(.029)
        verify(c.current.distance_to(c.destination)<.016 and not c.has_dest,"point navigation "+str(i))
    app.study(3,0)
    var desk=app.screen.desk
    desk.move_point(2,2)
    var plot=desk.refs.graph
    if plot:
        var e=InputEventKey.new()
        e.keycode=KEY_RIGHT
        e.pressed=true
        plot._gui_input(e)
        verify(absf(app.screen.a.values.pt[0]-2.1)<.001,"keyboard escape vertex")

func run_archives():
    var Archive=preload("res://core/record.gd")
    var Journal=preload("res://core/journal.gd")
    var Attempt=preload("res://lessons/attempt.gd")
    var isolated=Journal.new()
    isolated.disabled=true
    var num=0
    for m in app.book.size():
        for s in app.book[m].steps.size():
            var at=Attempt.new()
            at.setup(app.book[m].steps[s])
            answer(at)
            isolated.track(m,s)
            isolated.pass_step(app.book,m,s,at.values)
            num+=1
            verify(not Archive.outcome(at.spec,at.values).is_empty(),"review "+str(num))
    isolated.hint(0,1)
    isolated.failed(1,0)
    isolated.draft["0.0"]={"answers":[0,1,-1,-1]}
    isolated.cats["2"]=true
    isolated.position=Vector2(-4.345,1.883)
    isolated.last=0
    var text=JSON.stringify(isolated.snapshot(),"  ")
    var raw=Archive.parse(text,app.book,true)
    verify(not raw.is_empty(),"full archive parses")
    if raw.is_empty():return
    verify(raw.done.size()==14 and raw.solved.size()==num,"exact completions")
    var copy=Journal.new()
    copy.disabled=true
    copy.apply(raw,true)
    verify(copy.cats.has("2") and copy.errors["1.0"]==1 and copy.hints["0.1"],"local stats")
    verify(copy.draft["0.0"].answers[0]==0 and copy.draft["0.0"].answers[2]==-1,"draft preserved")
    var note=Archive.digest(copy,app.book)
    verify(note.count("核对依据")==num,"report covers solved decisions")
    verify(not "[object" in note,"no opaque values")
    var out=FileAccess.open(output.path_join("test-report.md"),FileAccess.WRITE)
    out.store_string(note)
    out.close()
    for bad in ["","123","{}","{broken",text.substr(0,52),text.replace("qinglan-summer","another"),"{\"schema\":1,\"series\":\"qinglan-summer\"}"]:
        verify(Archive.parse(bad,app.book,true).is_empty(),"reject invalid backup")
    var adulterated=isolated.snapshot().duplicate(true)
    adulterated.last="not a number"
    verify(Archive.parse(JSON.stringify(adulterated),app.book,true).is_empty(),"ill-typed backup")
    adulterated=isolated.snapshot().duplicate(true)
    adulterated.draft["8.0"]={"x":[1.,2.,3.,4.],"p":[.25,3.],"direct":false}
    var safe=Archive.parse(JSON.stringify(adulterated),app.book,true)
    verify(not safe.draft.has("8.0"),"locked quantity validation")
    app.log_screen()
    app.popup().archives()
    await snap("archives")
    app.modal.validate_backup("not a file")
    verify(app.modal.incoming.is_empty(),"reject mistyped import")
    app.modal.validate_backup(text)
    await snap("restore")
    app.modal.restore_backup()
    verify(app.mode=="title" and app.journal.total()==14 and app.journal.solved.size()==31,"restore progress")
    verify(app.journal.prefs.reduced,"restore keeps local preferences")

func photo_album():
    app.screen.hide()
    var coast=app.coast
    coast.clock=.5
    await snap("coast",4)
    app.travel()
    app.screen.main_hud.hide()
    var shots=[
        ["post",-8.04,3.48,-.05,10.35,4.4,2.54],
        ["mill",-5.72,3.32,-.05,9.34,9.3,2.94],
        ["light",7.01,3.95,-.086,10.23,3.8,2.27],
        ["station",17.72,2.88,-.19,10.62,54.6,1.38],
        ["farewell",25.03,3.22,.21,8.43,55.32,2.54],
        ["flowers",-8.55,3.42,-.23,6.76,4.23,.81]]
    for item in shots:
        coast.current=Vector2(item[1],item[2])
        coast.heading=item[3]
        coast.camera_dist=item[4]
        coast.clock=item[5]
        coast.courier.rotation.y=item[6]
        coast._pose(0)
        coast._update_camera(0,true)
        await snap(item[0],2)
