extends RefCounted
## Two independent players let a new line start on the cut while the
## outgoing consonant fades. Replaying a line never replays its action.
const Library=preload("res://systems/readings.gd")
var seats=[]
var clips={}
var head=-1
var volume=.9
var duck=1.
var clock=.0
var latency=.0
var key=""

func setup(stage:Node):
    for i in 2:
        var channel=AudioStreamPlayer.new()
        stage.add_child(channel)
        channel.name="Dialogue"+str(i+1)
        seats.append(channel)
    # Read once. Backend latency queries can be expensive on some devices.
    latency=clampf(AudioServer.get_output_latency(),.0,.17)

func take(speaker:String,words:String):
    return Library.TAKES.get(speaker,{}).get(words,[])

func settings(amount:float,mute:bool):
    volume=.843*amount if not mute else .0
    if volume==.0: silence()

func silence():
    key=""
    for seat in seats:seat.stop()
    duck=1.

func fade():
    key=""

func begin(take_info:Array,awake:bool):
    fade()
    clock=.0
    if not awake or not take_info or volume<=.0:return
    key=take_info[0]
    head=(head+1)%2
    var seat=seats[head]
    seat.stop()
    if key not in clips: clips[key]=load("res://assets/voices/"+key+".ogg")
    seat.stream=clips[key]
    seat.volume_linear=volume
    seat.play()

func tick(dt:float):
    for i in seats.size():
        var seat=seats[i]
        if not seat.playing:continue
        if head==i and key!="":
            seat.volume_linear=volume
        else:
            seat.volume_linear=move_toward(seat.volume_linear,.0,dt*15.)
            if seat.volume_linear<.002:seat.stop()
    var talking=key!="" and seats[head].playing
    if not talking:key=""
    var speed=13.776 if talking else 2.97
    duck=lerpf(duck,.54 if talking else 1.,1.-exp(-speed*dt))

func position(elapsed:float,use_clock:bool):
    # The world limits frame dt to protect physics. Sound keeps running at
    # real speed even on a slow frame, so follow it monotonically when live.
    if key.is_empty() or use_clock:return elapsed
    var seat=seats[head]
    if not seat.playing:return maxf(elapsed,seat.stream.get_length())
    var shown=seat.get_playback_position()+AudioServer.get_time_since_last_mix()-latency
    clock=maxf(clock,shown)
    return clock
