extends RefCounted
## Game progress is local and has no write path to an external learning record.
const Record=preload("res://core/record.gd")
const FILE="user://summer-v1.json"
const BACKUP="user://summer-v1.prev"
const DEFAULTS={"sound":true,"music":true,"reduced":false,"lite":false,"volume":.8}
var prefs=DEFAULTS.duplicate()
var complete:Dictionary={}
var part:Dictionary={}
var errors:Dictionary={}
var hints:Dictionary={}
var draft:Dictionary={}
var solved:Dictionary={}
var cats:Dictionary={}
var last:=0
var begun:=false
var position:=Vector2(-8.7,3.3)
var saved:=true
var milestone_seen:=false
var backup_loaded:=false
var disabled:=false
var dirty:=false

func key(m:int,s:int)->String:return "%s.%s"%[m,s]
func open(book:Array):
    if disabled:return
    for path in [FILE,BACKUP]:
        if not FileAccess.file_exists(path):continue
        var parsed=Record.parse(Record.load_text(path),book)
        if parsed.is_empty():continue
        backup_loaded=path==BACKUP
        apply(parsed)
        return

func apply(data:Dictionary,change_settings:=true):
    if change_settings:
        for k in data.settings:prefs[k]=data.settings[k]
    complete=data.done
    part=data.part
    hints=data.hints
    errors=data.errors
    cats=data.cats
    draft=data.draft
    solved=data.solved
    last=data.last
    position=data.position
    begun=data.begun
    milestone_seen=data.milestone

func snapshot()->Dictionary:
    return {"schema":Record.VERSION,"series":Record.SERIES,"settings":prefs,"done":complete,
        "part":part,"errors":errors,"hints":hints,"solved":solved,
        "last":last,"begun":begun,"position":[position.x,position.y],"milestone":milestone_seen,
        "draft":draft,"cats":cats}

func write():
    if disabled:return
    var data=snapshot()
    var tmp:=FILE+".new"
    var f=FileAccess.open(tmp,FileAccess.WRITE)
    saved=f!=null
    if not saved:return
    f.store_string(JSON.stringify(data))
    f.flush()
    saved=f.get_error()==OK
    f.close()
    var folder=DirAccess.open("user://")
    if not saved or folder==null:return
    if FileAccess.file_exists(FILE) and not backup_loaded:
        folder.copy(FILE,BACKUP)
    saved=folder.rename(tmp,FILE)==OK
    if saved:
        dirty=false
        backup_loaded=false

func reset():
    complete.clear()
    part.clear()
    errors.clear()
    hints.clear()
    draft.clear()
    solved.clear()
    cats.clear()
    last=0
    begun=false
    position=Vector2(-8.7,3.3)
    milestone_seen=false
    write()

func current(m:int)->int:return int(part.get(str(m),0))
func done(m:int)->bool:return complete.has(str(m))
func total()->int:return complete.size()
func count(ids:Array)->int:
    var n:=0
    for i in ids:
        if done(i):n+=1
    return n
func track(m:int,s:int):
    begun=true
    last=m
    part[str(m)]=s
    write()
func failed(m:int,s:int):
    var k:=key(m,s)
    errors[k]=int(errors.get(k,0))+1
    write()
func hint(m:int,s:int):
    hints[key(m,s)]=true
    write()
func pass_step(book:Array,m:int,s:int,solution:Dictionary={}):
    if not solution.is_empty():solved[key(m,s)]=solution.duplicate(true)
    last=m
    draft.erase(key(m,s))
    if s==book[m].steps.size()-1:
        complete[str(m)]=book[m].id
        part[str(m)]=0
    else:
        part[str(m)]=s+1
    write()
func next_open(book:Array)->int:
    for i in book.size():
        if not done(i):return i
    return book.size()-1
func stats(book:Array,m:int)->Array:
    var a:=0
    var b:=0
    for s in book[m].steps.size():
        a+=int(errors.get(key(m,s),0))
        if hints.get(key(m,s),false):b+=1
    return [a,b]

