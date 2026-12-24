extends SceneTree
## Verify game-generated saves without overwriting an existing profile.
const Record=preload("res://core/record.gd")
const Book=preload("res://lessons/book.gd")
const Journal=preload("res://core/journal.gd")

func verify(path:String)->bool:
    var book=Book.make()
    var text=Record.load_text(path)
    var clean=Record.parse(text,book,true)
    if clean.is_empty():return false
    var original=JSON.parse_string(text)
    if clean.draft.size()!=original.draft.size() or clean.solved.size()!=original.get("solved",{}).size():return false
    var journal=Journal.new()
    journal.disabled=true
    journal.apply(clean)
    var backup=JSON.stringify(journal.snapshot(),"  ")
    var copy=Record.parse(backup,book,true)
    if copy.is_empty() or copy.done!=clean.done or copy.solved!=clean.solved or copy.draft!=clean.draft:return false
    var report=Record.digest(journal,book)
    if report.count("核对依据")!=clean.solved.size():return false
    print(path.get_file(),": ",clean.done.size()," stamps, ",clean.solved.size()," steps, ",clean.draft.size()," drafts. Verified.")
    return true

func _init():
    var args=OS.get_cmdline_user_args()
    if not args:
        print("Usage: godot --headless --path game -s tests/check_save.gd -- /absolute/path/to/backup.json")
        quit(2)
        return
    for file in args:
        if not verify(file):
            push_error("Backup validation failed: "+file.get_file())
            quit(1)
            return
    quit(0)
