extends SceneTree
## Inspect the actual printer. Use the same PNG bytes a player would get.
const Press=preload("res://ui/return_ticket.gd")
const Ticket=preload("res://systems/ticket_png.gd")
const Book=preload("res://systems/bakery.gd")
func _initialize():call_deferred("run")
func run():
    if DisplayServer.get_name()=="headless":
        quit(0)
        return
    var b=Book.new()
    b.introduced=true
    var page=Press.new()
    page.build(root)
    for j in 4:
        var card=b.save_data() if j<3 else {}
        if j==1:
            card.emblem=[[1,0,4,0,256,256],[3,2,0,12,125,116],[3,5,0,12,376,391]]
            card.indoors=[.0,.0,.0]
            card.tender=440
            card.earned=8
            card.day=13
        if j==2:
            card.downstairs=true
            card.letters=[0,1,2,3,4,5,6,7,8,9,10,11]
            card.earned=4103
            card.tender=104352
            card.day=136102
        page.print_face(card,j%3)
        await process_frame
        await RenderingServer.frame_post_draw
        await process_frame
        await RenderingServer.frame_post_draw
        var image=page.board.get_texture().get_image()
        var bytes=image.save_png_to_buffer()
        if j==0:
            bytes=Ticket.issue(bytes,b.save_data())
            if Ticket.read_ticket(bytes)!=b.save_data():
                print("FAIL ticket")
                quit(1)
                return
        print("ticket ",j,": ",bytes.size()," bytes")
        var dest=FileAccess.open("res://../build/gallery/pass-"+str(j)+".png",FileAccess.WRITE)
        dest.store_buffer(bytes)
        dest.close()
    quit()
