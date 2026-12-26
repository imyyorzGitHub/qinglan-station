extends SceneTree
## The public file is plaintext plus pixels. Read only our declared field,
## reject cropped tickets and edited ledgers, and never touch user://.
const Codec=preload("res://systems/ticket_png.gd")
const Book=preload("res://systems/bakery.gd")
var checked=0
var failed=0
func check(ok,word):
    checked+=1
    if not ok:
        failed+=1
        print("FAIL ",word)
func _initialize():
    var ticket=Image.create_empty(48,24,false,Image.FORMAT_RGB8)
    ticket.fill(Color("ffda67"))
    var image=ticket.save_png_to_buffer()
    var b=Book.new()
    check(Codec.sane(image),"test picture")
    check(Codec.read_ticket(image).is_empty(),"plain postcard")
    check(Codec.issue(image,b.save_data()).is_empty(),"no progress")
    b.introduced=true
    b.sequence=74
    var raw=Codec.issue(image,b.save_data())
    check(not raw.is_empty(),"issued")
    var data=Codec.read_ticket(raw)
    check(data==b.save_data(),"no change of fields")
    if not data.is_empty():
        check(data.sequence==74 and b.restore(data),"replay")
        var loaded=Image.new()
        check(loaded.load_png_from_buffer(raw)==OK and loaded.get_data()==ticket.get_data(),"normal PNG reader")
    check(Codec.read_ticket(Codec.issue(raw,b.save_data())).is_empty(),"two ledgers")
    for n in [1,4,13,31,32,33,image.size()-12,image.size()-8,raw.size()-38,raw.size()-1,raw.size()]:
        var broken=raw.duplicate()
        broken.resize(n)
        check(Codec.read_ticket(broken).is_empty() if n!=raw.size() else not Codec.read_ticket(broken).is_empty(),"length "+str(n))
    var bad=b.save_data()
    bad.tender=1
    check(Codec.read_ticket(Codec.issue(image,bad)).is_empty(),"ledger mismatch")
    for n in [0,8,16,30,32,33,image.size()-10,image.size()-7,image.size()+4,image.size()+71,raw.size()-21,raw.size()-14,raw.size()-5]:
        var broken=raw.duplicate()
        broken[n]^=1
        check(Codec.read_ticket(broken).is_empty(),"damaged ticket "+str(n))
    var to_mill=b.save_data()
    to_mill.player_pos=[2.55,8.3564,-1.084,.14,.42,4.11,1.2]
    to_mill.delivered=true
    check(Codec.read_ticket(Codec.issue(image,to_mill)).get("player_pos",[]).size()==7,"field location")
    print("Ticket PNG checks ",checked," failures ",failed)
    quit(1 if failed else 0)
