extends Node
## Mix the original recordings in layers. There are short stretches of
## quiet between the cues so walking, water, paws and the bell take a turn.
const TITLE=["dawn","kitchen","evening","coda","lee","nocturne","bunting","tealight","handinhand"]
const FX={
    "palms":-8.921,
    "parasol":-7.3,"runner":-11.134,
    "wisp":-13.416,"school":-12.087,"tidebell":-11.099,
    "bail":-11.6,"bail2":-12.1,"shaker":-9.61,"switch":-13.11,"spark":-11.13,
    "flaky":-2.4,"crumble":-1.32,"icing":-4.1,"fluted":-2.47,
    "thin":-4.4,"jam":-5.71,"sugarroll":-3.81,"crackle":-4.98,
    "fanpick":-13.2,"fan1":-14.8,"fan2":-13.6,"fan3":-13.1,
    "pencil":-11.05,"carbon":-6.61,"crosshatch":-5.67,"pool":-14.2,"rinse":-3.8,
    "wash1":-10.62,"wash2":-7.56,"wash3":-9.15,
    "shutter":-7.6,"advance":-13.7,"focus":-12.1,
    "coo":-17.6,"coo2":-15.7,"coo3":-14.6,"fluff":-7.1,"wingclap":-5.11,"downstroke":-7.1,"land":-8.1,
    "broom1":-5.1,"broom2":-4.8,"broom3":-4.4,"shuffle":-2.7,
    "peen1":-6.6,"peen2":-6.9,"peen3":-7.1,"peen4":-6.2,"settle":-8.1,
    "peg":-9.745,"notch":-13.4,"unhook":-8.271,
    "hello":-9.28,"blow":-13.1,"little":-10.5,"answer":-10.85,
    "ding":-8.63,"stand":-8.51,"cable":-9.217,
    "punch":-10.44,"clipper":-9.31,"minirail":-14.7,"whistle":-19.21,
    "drawer":-10.61,"inkpad":-10.52,"impress":-8.04,"notepaper":-9.37,"inkbox":-10.81,
    "skitter":-10.1,"tap_shell":-12.2,"clatter":-13.1,"sand":-9.93,
    "draw1":-8.7,"draw2":-10.1,"tuck":-10.7,"spread":-12.7,"fold":-10.8,
    "thump":-11.2,"plump":-11.6,"powder":-17.3,"brush1":-20.4,"brush2":-19.3,
    "cry":-14.73,"laugh":-16.12,"gull":-13.94,"peep":-9.75,
    "walk1":-13.,"walk2":-12.,"walk3":-15.,"walk4":-14.,"pat":-12.,"knead":-9.5,
    "thud":-10.,"slide":-9.,"coin":-8.4,"paid":-8.7,"stamp":-12.,"letter":-14.,
    "oar1":-5.3,"oar2":-4.6,"oar3":-7.3,"oar4":-8.1,"oar5":-4.5,
    "cog1":-6.1,"cog2":-6.4,"cog3":-6.33,"latch":-4.9,
    "fizz":-4.6,"hoist":-7.3,"reef":-6.3,"lanyard":-7.2,
    "bee":-7.2,"buzz":-13.4,"sprinkle":-6.3,"glug":-8.7,"drop":-6.5,"pop":-8.,
    "pulley":-5.74,"roller":-6.74,"catch":-9.,
    "oolong":-2.6,"ceramic":-8.3,"toast":-7.2,"china":-8.7,
    "splash1":-6.6,"splash2":-7.1,"splash3":-7.3,
    "spate":-7.3,"gust1":-10.5,"gust2":-12.6,"gust3":-11.2,
    "flutter":-5.1,"flap":-10.5,
    "engine":-11.4,"horn":-13.1,"strike":-7.4,"chime":-5.1,"tinkle":-16.8,"bell":-13.6,"mew":-16.8,"purr":-18.}
var at_table=false
var clips={}
var score={}
var sea:AudioStreamPlayer
var mill:AudioStreamPlayer
var oven:AudioStreamPlayer
var embers=.0
var heat=.0
var bow:AudioStreamPlayer
var under_way=.0
var trolley:AudioStreamPlayer
var shower:AudioStreamPlayer
var showers=.0
var twine:AudioStreamPlayer
var spooling=.0
var chain:AudioStreamPlayer
var ratchet=.0
var rolling=0.
var breeze:AudioStreamPlayer
var soaring=.0
var return_cue=""
var readings=preload("res://systems/lines.gd").new()
var voices=[]
var levels=[]
var cue=""
var now=""
var quiet=.0
var bg_volume=.81
var fx_volume=.92
var duck=1.
var near_sea=.0
var near_pond=.0
var age=.0
var counter=0
var foot=0
var awake=false
var muted=false
var hero
var town
var pending=[]
var path_rate=.0
func attach(name:String,loop=false,on_demand=false):
    var a=AudioStreamPlayer.new()
    a.name=name.capitalize()
    if not on_demand:
        a.stream=asset(name)
        a.stream.loop=loop
    a.volume_db=-72.
    add_child(a)
    return a
func asset(key:String):
    if not clips.has(key):
        clips[key]=load("res://assets/sound/"+key+".ogg")
    return clips[key]
func setup(village,person):
    readings.setup(self)
    town=village
    hero=person
    sea=attach("harbor",true)
    mill=attach("mill",true)
    oven=attach("hearth",true)
    trolley=attach("trolley",true)
    twine=attach("twine",true)
    chain=attach("chain",true)
    bow=attach("bow",true)
    shower=attach("shower",true)
    breeze=attach("slipstream",true)
    for k in TITLE:score[k]=attach(k,false,k!="dawn")
    for k in FX: asset(k)
    for j in range(13):
        var a=AudioStreamPlayer.new()
        a.name="Scene"+str(j)
        add_child(a)
        voices.append(a)
        levels.append(.0)
func gain():
    return .0 if muted else 1.
func start(initial="dawn"):
    if awake: return
    awake=true
    sea.play()
    mill.play()
    music(initial)
func music(name):
    if cue==name and awake: return
    cue=name
    return_cue=""
    quiet=.0
func after_flight(theme):
    if cue=="bunting" and score[cue].playing:
        return_cue=theme
    else:music(theme)
func play(key:String,extra=.0,pitch=1.,wait=.0):
    if key.is_empty() or not awake or muted or fx_volume<.005: return
    if wait>.0:
        pending.append([key,extra,pitch,wait])
        return
    var a=voices[counter]
    a.stop()
    a.stream=asset(key)
    a.pitch_scale=pitch
    levels[counter]=db_to_linear(FX.get(key,-12.)+extra)
    a.volume_linear=fx_volume*levels[counter]
    a.play()
    counter=(counter+1)%voices.size()
    return a
func clear():
    readings.silence()
    pending.clear()
    for v in voices: v.stop()
var wind_in_cloth=false
var catch_ready=false
func step():
    # The shiver of the canvas leads its full extension by a few
    # frames. The quiet brass catch is only heard after a full lift.
    var wing=hero.skyhook
    if wing.touched and wing.progress>.453 and not wind_in_cloth:
        play("parasol",.0,.982+.053*wing.flow)
        wind_in_cloth=true
    if wing.spread>.722:catch_ready=true
    elif wing.progress<.743 and catch_ready:
        if wing.touched:play("runner",.0,1.067)
        catch_ready=false
    if wing.progress<.247:wind_in_cloth=false
    if hero.pivot.stance and hero.grounded and path_rate<.073:
        var at=hero.pivot.landing
        var boards=town.land.deck_height(at.x,at.z)>.0
        if boards:
            play("thud",-6.1,.958)
            play("walk3",-3.,.89,.037)
        elif at.y<.119:play("splash2",-8.6,1.077)
        else:
            play("sand" if at.y<1.1 else "brush2",-6.3,1.16)
            play("walk2",-4.,.913)
        path_rate=.126
    if hero.stepped==0 or path_rate>0.: return
    var p=hero.body.position
    var on_pier=town.land.deck_height(p.x,p.z)>0.
    var extra=.0 if hero.actual_speed>4.4 else -3.1
    foot+=1
    var pitch=1.02+.063*sin(foot*2.16)+.023*hero.actual_speed
    if on_pier:
        play("thud",extra-6.,pitch+.13)
        play("walk"+str(foot%4+1),extra-4.,pitch)
    else:
        play("walk"+str(foot%4+1),extra,pitch)
    path_rate=.115
func settings(music_amplitude,sounds_amplitude,mute=false,dialogue=.89):
    readings.settings(dialogue,mute)
    bg_volume=music_amplitude
    fx_volume=sounds_amplitude
    muted=mute
    if mute: clear()
func tick(dt,place:Vector3,dim=false):
    if not awake: return
    age+=dt
    readings.tick(dt)
    path_rate-=dt
    if not pending.is_empty():
        for note in pending.duplicate():
            note[3]-=dt
            if note[3]<=0.:
                play(note[0],note[1],note[2])
                pending.erase(note)
    var edge=maxf(smoothstep(9.,27.,place.z),smoothstep(21.,35.,absf(place.x)))
    var basin=Vector2(place.x+16.55,place.z-clampf(place.z,-17.6,7.3)).length()
    var water=1.-smoothstep(1.6,10.,basin)
    var speed=1.-exp(-dt*1.71)
    near_sea=lerpf(near_sea,.025+edge*.68,speed)
    near_pond=lerpf(near_pond,water*maxf(town.race.water,.18*(1.-smoothstep(1.,4.,absf(place.z+18.)))),speed)
    duck=lerpf(duck,.54 if dim else 1.,1.-exp(-dt*4.))
    sea.volume_linear=near_sea*fx_volume*duck*gain()*lerpf(.44,1.,readings.duck)
    if under_way>.026 and not bow.playing:bow.play()
    if bow.playing:
        var surf=under_way*fx_volume*duck*gain()*.662
        bow.volume_linear=lerpf(bow.volume_linear,surf,1.-exp(-dt*5.74))
        bow.pitch_scale=.831+.361*under_way
        if under_way<.011 and bow.volume_linear<.003: bow.stop()
    if soaring>.016 and not breeze.playing:breeze.play()
    if breeze.playing:
        var level=.449*soaring*fx_volume*gain()*duck
        breeze.volume_linear=lerpf(breeze.volume_linear,level,1.-exp(-dt*6.67))
        breeze.pitch_scale=lerpf(breeze.pitch_scale,.793+.47*soaring,1.-exp(-dt*5.8))
        if soaring<.01 and breeze.volume_linear<.002:breeze.stop()
    var winding=absf(spooling) if not dim else .0
    if winding>.046 and not twine.playing:twine.play()
    if twine.playing:
        var t=1.-exp(-dt*15.27)
        var level=winding*fx_volume*gain()*.192
        twine.volume_linear=lerpf(twine.volume_linear,level,t)
        twine.pitch_scale=.66+.338*winding+(.2 if spooling>.0 else .0)
        if winding<.012 and twine.volume_linear<.002:twine.stop()
    if ratchet>.012 and not chain.playing:chain.play()
    if chain.playing:
        var level=ratchet*fx_volume*duck*gain()*.704
        chain.volume_linear=lerpf(chain.volume_linear,level,1.-exp(-dt*9.391))
        chain.pitch_scale=.689+.624*ratchet
        if ratchet<.014 and chain.volume_linear<.002:chain.stop()
    if rolling>.033 and not trolley.playing: trolley.play()
    if trolley.playing:
        var rail_db=.658*fx_volume*gain()*duck*rolling
        trolley.volume_linear=lerpf(trolley.volume_linear,rail_db,1.-exp(-dt*4.44))
        trolley.pitch_scale=.727+.286*rolling
        if rolling<.008 and trolley.volume_linear<.004: trolley.stop()
    if embers>.016 and not oven.playing: oven.play()
    if oven.playing:
        var fire=embers*fx_volume*duck*gain()*(.403+.184*heat)
        oven.volume_linear=lerpf(oven.volume_linear,fire,1.-exp(-dt*6.))
        oven.pitch_scale=lerpf(oven.pitch_scale,.942+.167*heat,1.-exp(-dt*5.11))
        if embers<.01 and oven.volume_linear<.002: oven.stop()
    if showers>.004 and not shower.playing: shower.play()
    if shower.playing:
        shower.volume_linear=lerpf(shower.volume_linear,showers*fx_volume*duck*gain()*.671,1.-exp(-dt*4.26))
        if showers<=.004 and shower.volume_linear<.002: shower.stop()
    mill.volume_linear=near_pond*fx_volume*duck*gain()*.63
    for j in voices.size():
        if voices[j].playing: voices[j].volume_linear=levels[j]*gain()*fx_volume*lerpf(.47,1.,readings.duck)
    quiet-=dt
    if now!=cue and not cue.is_empty():
        if score[cue].playing:
            now=cue
        elif quiet<.0:
            now=cue
            if not score[now].stream:score[now].stream=asset(now)
            score[now].volume_linear=.0
            score[now].play()
    if now!="" and not score[now].playing:
        if now=="bunting":
            if return_cue:
                cue=return_cue
                return_cue=""
            quiet=8.063
        elif now=="evening":
            cue="coda"
            quiet=3.6
        elif now=="handinhand":
            cue="nocturne"
            quiet=9.66
        elif now=="lee":
            quiet=26.
        elif now=="coda":
            cue="evening"
            quiet=26.
        else:
            quiet=8.1 if now=="dawn" else 5.4
        now=""
    for k in score:
        var a=score[k]
        if a.playing:
            var active=now==k and cue==k
            var want=.388*gain()*bg_volume*duck*readings.duck if active and not at_table else .0
            if k=="bunting":want*=.808
            if k=="tealight":want*=.724
            if k=="handinhand":want*=.607
            a.volume_linear=lerpf(a.volume_linear,want,1.-exp(-dt*(7.813 if at_table else 1.8 if active else 2.96)))
            if not active and a.volume_linear<.001: a.stop()
func stop_all():
    readings.silence()
    awake=false
    for player in get_children():
        if player is AudioStreamPlayer:
            player.stop()
            player.stream=null
func _exit_tree():
    stop_all()
