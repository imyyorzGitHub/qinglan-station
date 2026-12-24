extends Node
var prefs:Dictionary
var players:Dictionary={}
const TRACKS={
    "theme":preload("res://assets/sound/theme.ogg"),
    "shore":preload("res://assets/sound/shore.ogg"),
    "bell":preload("res://assets/sound/bell.ogg"),
    "stamp":preload("res://assets/sound/stamp.ogg"),
    "letter":preload("res://assets/sound/letter.ogg")
}
var awake:=false
var lowered:=false
var fade:Tween

func setup(settings:Dictionary):
    prefs=settings
    for k in TRACKS:
        var p:=AudioStreamPlayer.new()
        p.stream=TRACKS[k]
        p.name=k
        p.max_polyphony=2 if k in ["letter","stamp"] else 1
        players[k]=p
        add_child(p)
    apply(false)

func unlock():
    if awake or DisplayServer.get_name()=="headless":return
    awake=true
    for k in ["theme","shore"]:
        if not players[k].playing and prefs.sound:players[k].play()

func apply(smooth:=true):
    if fade and fade.is_valid():fade.kill()
    if smooth:fade=create_tween().set_parallel()
    var gain:=linear_to_db(maxf(.001,float(prefs.volume)))
    var master:float=gain if prefs.sound else -80.
    for k in players:
        var to:float=master
        match k:
            "theme":to=master+(-11. if lowered else -4.) if prefs.music else -80.
            "shore":to+=-5. if lowered else 1.
            "bell":to+=-4.
            "stamp":to+=-5.
            "letter":to+=-1.
        if smooth:fade.tween_property(players[k],"volume_db",maxf(to,-80.),.38)
        else:players[k].volume_db=maxf(to,-80.)
        if k in ["theme","shore"] and awake and prefs.sound and not players[k].playing:players[k].play()
func effect(key:String):
    if prefs.sound and players.has(key) and DisplayServer.get_name()!="headless":players[key].play()
func duck(value:bool):
    if lowered==value:return
    lowered=value
    apply()
