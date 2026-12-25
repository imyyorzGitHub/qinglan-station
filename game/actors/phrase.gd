extends RefCounted
## Hand-drawn dialogue poses. A line is a sequence of mouth shapes, breaths
## and holds. Recorded lines use timed vowels, breaths and silent intervals.
const SHUT="妈麦门包饼爸满面蜜跑配北明卖没猫平盆怕把不们旁风分"
const O="我哟喔过国果风口手朵活多铜工走船所候做说收昨或钟朋弄有中红勺够"
const WIDE="嗨开来海快妈啊呀吧啦那花看茶画响糖上三下家杏好场满烤它她"
const SOFT="你小一起是天甜林铃心今请先信提七轻细西里几星明记吃听见"
const PAUSES={"。":.232,"、":.084,"，":.132,"：":.15,"？":.193,"！":.187,"…":.176," ":.06,"—":.093}
var times=PackedFloat32Array()
var marks=PackedVector3Array()
var length=.0
var place=0
var start=.0
var reveals=PackedFloat32Array()
var recorded=false

func mark(span:float,aperture:float,roundness:float,accent:float):
    length+=span
    times.append(length)
    marks.append(Vector3(aperture,roundness,accent))

func _init(words:String,speed=1.,cue=[]):
    if cue:
        align(words,cue)
        return
    mark(.087,.0,.0,.0)
    var beginning=true
    for i in words.length():
        var letter=words[i]
        if PAUSES.has(letter):
            mark(PAUSES[letter]*.37,.0,.0,.0)
            mark(PAUSES[letter]*.63,.0,.0,.0)
            beginning=true
            continue
        var code=words.unicode_at(i)
        var wide=letter in WIDE
        var small=letter in SOFT
        var rounded=letter in O
        var closed=letter in SHUT
        var emphasis=beginning or (i+1<words.length() and PAUSES.has(words[i+1]))
        var duration=(.126+.022*cos(1.71*code)+(.038 if emphasis else .0))/speed
        var weight=(.88 if wide else (.359 if small else .636))+.048*sin(code*6.37)
        if emphasis:weight+=.064
        var narrow=.911 if rounded else (.064 if wide else .164)
        var beat=.811 if beginning else (.556 if emphasis else .0)
        mark(duration*.283,.0 if closed else .122+.137*weight,.36*narrow,.45*beat)
        mark(duration*.543,weight,narrow,beat)
        mark(duration*.174,weight*.921,narrow,.781*beat)
        beginning=false
    mark(.083,.0,.0,.0)

func sample(playhead:float)->Vector3:
    if playhead>=length or playhead<.0:return Vector3.ZERO
    if playhead<start:
        place=0
        start=.0
    while place<times.size() and times[place]<playhead:
        start=times[place]
        place+=1
    if place>=times.size():return Vector3.ZERO
    var prior=marks[place-1] if place else Vector3.ZERO
    return prior.lerp(marks[place],smoothstep(start,times[place],playhead))

func align(words:String,cue:Array):
    recorded=true
    var index=0
    var floor_time=.0
    for part in range(1,cue.size()):
        var kinds=cue[part][0].split(" ")
        var beats=cue[part][1]
        # Stop the smile and jaw between independent breath groups.
        mark(maxf(.001,beats[0]*.001-length-.048),.0,.0,.0)
        for j in kinds.size():
            var shape=kinds[j]
            var shut=shape.begins_with("C")
            var start_at=beats[j]*.001
            var duration=(beats[j+1]-beats[j])*.001
            var accent=.792 if not j else (.41 if j==kinds.size()-1 else .02)
            var value={"W":.909,"E":.651,"I":.334,"O":.562}[shape[-1]]
            var roundness=.966 if shape[-1]=="O" else (.083 if shape[-1]=="W" else .191)
            var strength=value*(.952+.105*accent)
            # Anticipate lip closure before the recorded onset. The
            # performer's jaw adds approximately one frame of smoothing.
            mark(duration*(.215 if shut else .198),.0 if shut else .269*strength,roundness*.48,.423*accent)
            mark(duration*(.413 if shut else .368),strength,roundness,accent)
            mark(duration*(.372 if shut else .434),strength*.679,roundness*.75,.85*accent)
            while index<words.length() and PAUSES.has(words[index]):
                reveals.append(floor_time)
                index+=1
            # Read a few characters ahead so a line can be understood at
            # normal reading speed. Never give away a new clause in a pause.
            floor_time=maxf(floor_time+.042,start_at-minf(.516,.129+.07*j))
            reveals.append(floor_time)
            index+=1
        mark(.069,.0,.0,.0)
    while index<words.length():
        reveals.append(floor_time)
        index+=1
    mark(.128,.0,.0,.0)

func caption_chars(t:float)->int:
    return reveals.bsearch(t,false)
