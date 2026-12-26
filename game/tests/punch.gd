extends SceneTree
## Print the invitation PNGs through the same SubViewport and
## lossless codec as a return ticket written by a player.
const Press=preload("res://ui/return_ticket.gd")
const Ticket=preload("res://systems/ticket_png.gd")
const Trip=preload("res://systems/day_pass.gd")
const STOCK=[2,1,2,0,2,0,1,2,0,1,0,0,0,2,1,2,2,0]
func _initialize():call_deferred("run")
func fail(n):
    print("FAIL ticket ",n)
    quit(1)
func run():
    if not [Trip.DAYS.size(),Trip.PER_PAGE*2,STOCK.size(),Press.CUTS.size(),Press.VISITS.size(),Trip.STOPS.size()].all(func(n):return n==Trip.ALL.size()):
        fail("check all captions")
        return
    var bare=DisplayServer.get_name()=="headless"
    var offset=Trip.new()
    var paper
    if not bare:
        paper=Press.new()
        paper.build(root)
    var just=-1
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("stop="):just=int(arg.substr(5))-1
    for i in Trip.ALL.size():
        var id=Trip.ALL[i]
        var data=Trip.record(id)
        if data.get("day")!=Trip.DAYS[i] or Trip.match_visit(data)!=i or not offset.view(i):
            fail(id)
            return
        if bare or (just>=0 and just!=i):continue
        var chosen=STOCK[i]
        paper.print_face(data,chosen,i)
        for frame in 2:
            await process_frame
            await RenderingServer.frame_post_draw
        var image=paper.board.get_texture().get_image()
        var raw=Ticket.issue(image.save_png_to_buffer(),data,chosen)
        var extra={}
        var answer=Ticket.read_ticket(raw,extra)
        if data!=answer or Trip.match_visit(answer)!=i or extra.get("view")!=chosen:
            fail(id)
            return
        var name1="%02d-%s.png"%[i+1,Trip.STOPS[i][0]]
        var file=FileAccess.open("res://../build/trips/"+name1,FileAccess.WRITE)
        if not file:
            fail(name1)
            return
        file.store_buffer(raw)
        file.close()
        print(name1," ",raw.size())
    print("PASS ",Trip.ALL.size()," invitations")
    quit()
