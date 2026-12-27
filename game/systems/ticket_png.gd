extends RefCounted
## A return ticket is an ordinary image, not a Godot resource.
## Use the PNG international text chunk (ISO 15948, section 11.3.3).
## The only part opened by the game is the plain UTF-8 ledger. Never
## decode pixels, paths, serialized objects or scripts from a ticket.
const Book=preload("res://systems/bakery.gd")
const NAME="Windbell journey v1"
const LIMIT=12582912
const MAX_TEXT=262144
const MAGIC=[137,80,78,71,13,10,26,10]
const END=[0,0,0,0,73,69,78,68,174,66,96,130]
const TEXT=0x69545874
const HEADER=0x49484452
const PIXELS=0x49444154
static func big(b:PackedByteArray,i:int):
    return (b[i]<<24)|(b[i+1]<<16)|(b[i+2]<<8)|b[i+3]
static func append_big(b:PackedByteArray,v:int):
    for i in [24,16,8,0]:b.append((v>>i)&255)
static func crc(b:PackedByteArray,lo:int,hi:int):
    # Standard PNG CRC-32 over the type and data, *not* the length.
    var v=0xffffffff
    for i in range(lo,hi):
        v^=b[i]
        for _bit in 8:
            v=(v>>1)^(0xedb88320 if v&1 else 0)
    return v^0xffffffff
static func prefix():
    var result=NAME.to_ascii_buffer()
    # keyword terminator, no compression, method 0, language, local name
    result.append_array(PackedByteArray([0,0,0]))
    result.append_array("zh-CN".to_ascii_buffer())
    result.append(0)
    result.append_array("晴岚小站回程票".to_utf8_buffer())
    result.append(0)
    return result
static func sane(b:PackedByteArray):
    if b.size()<57 or b.size()>LIMIT:return false
    if b.slice(0,8)!=PackedByteArray(MAGIC) or big(b,8)!=13 or big(b,12)!=HEADER:return false
    if big(b,16)<1 or big(b,16)>4096 or big(b,20)<1 or big(b,20)>4096:return false
    if crc(b,12,29)!=big(b,29):return false
    return b.slice(b.size()-12)==PackedByteArray(END)
static func issue(image:PackedByteArray,ledger:Dictionary,view=-1,photograph=false,motif=-1)->PackedByteArray:
    if not sane(image) or not ledger.get("introduced",false):return PackedByteArray()
    var entry=ledger.duplicate()
    if view in [0,1,2]:entry.ticket_view=view
    if photograph:
        entry.ticket_photo=true
        if Book.whole(motif) and motif>=0 and motif<18:entry.ticket_motif=int(motif)
    var text=JSON.stringify(entry).to_utf8_buffer()
    if text.size()>MAX_TEXT:return PackedByteArray()
    var tag=prefix()
    tag.append_array(text)
    var part=PackedByteArray()
    append_big(part,tag.size())
    append_big(part,TEXT)
    part.append_array(tag)
    append_big(part,crc(part,4,part.size()))
    if part.size()+image.size()>LIMIT:return PackedByteArray()
    var out=image.slice(0,image.size()-12)
    out.append_array(part)
    out.append_array(PackedByteArray(END))
    return out
static func read_ticket(b:PackedByteArray,extra=null)->Dictionary:
    if not sane(b):return {}
    var name=prefix()
    var used=false
    var result={}
    var cursor=33
    var end=b.size()-12
    var parts=0
    while cursor<end:
        if cursor+12>end or parts>=1024:return {}
        var n=big(b,cursor)
        var kind=big(b,cursor+4)
        var first=cursor+8
        var stop=first+n
        if stop+4>end or kind==HEADER or kind==0x49454e44:return {}
        if kind==PIXELS and n>0:used=true
        if kind==TEXT and n>=name.size() and b.slice(first,first+name.size())==name:
            if not result.is_empty() or n>MAX_TEXT+name.size():return {}
            if crc(b,cursor+4,stop)!=big(b,stop):return {}
            var raw=b.slice(first+name.size(),stop)
            var words=raw.get_string_from_utf8()
            if raw!=words.to_utf8_buffer():return {}
            result=Book.parse_text(words)
            if not result.get("introduced",false):return {}
            if extra is Dictionary:
                var info=JSON.parse_string(words)
                if info.get("ticket_photo",false) is bool and info.get("ticket_photo",false):
                    extra.photo=true
                    var mark=info.get("ticket_motif",-1)
                    if Book.whole(mark) and mark>=0 and mark<18:extra.motif=int(mark)
                var view=info.get("ticket_view",-1)
                if Book.whole(view) and view>=0 and view<=2:extra.view=int(view)
        cursor=stop+4
        parts+=1
    return result if used else {}
static func read_local(path:String,extra=null):
    if path.get_extension().to_lower()!="png" or not FileAccess.file_exists(path):return {}
    var stream=FileAccess.open(path,FileAccess.READ)
    if stream==null or stream.get_length()>LIMIT:return {}
    var b=stream.get_buffer(stream.get_length())
    stream.close()
    return read_ticket(b,extra)
