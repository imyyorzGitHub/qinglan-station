extends RefCounted
## The shop sign is a small printing plate, not a saved raster or a file
## supplied by the user. A mark is [block, ink, size, turns, x0,y0, ...].
## All coordinates on disk are whole dots relative to a 512 dot square.
## The exact same list prints the paper, the split curtain and the parcels.
const INKS=["c5422b","e88a19","128065","216092","a53964","42324d"]
const COLOURS=["朱砂","柿黄","松绿","靛蓝","胭脂","墨紫"]
const SHAPES=["麦粒","风铃","小帆船","杏花","太阳","海浪","风车","麦穗","海鸥","螺旋","杏子","星光","毛笔"]
const BRUSH=12
const TURNS=24
const SIDE=512
const CENTRE=Vector2(256.,256.)
const EDGE=222.
const WIDTH=[62,102,162,232,318,417]
const NIB=[4,7,12,18,26,41]
const LIMIT=56
const DOTS=156
const MEMORY=80
var block=0
var ink=0
var scale=4
var nib=1
var turns=0
var cursor=CENTRE
var marks=[]
var undo=[]
var redo=[]
var line=[]
var changed=0

static func valid(data):
    if not data is Array or data.size()>LIMIT:return false
    for row in data:
        if not row is Array or row.size()<6 or row.size()>DOTS*2+4 or row.size()%2:return false
        for i in row.size():
            var n=row[i]
            if not (n is int or n is float) or not is_finite(float(n)):return false
            if n<0 or n>SIDE or float(n)!=floorf(float(n)):return false
            row[i]=int(n)
        if row[0]>BRUSH or row[1]>=INKS.size() or row[2]>=WIDTH.size() or row[3]>=TURNS:return false
        if row[0]!=BRUSH and row.size()!=6:return false
        for i in range(4,row.size(),2):
            if Vector2(row[i],row[i+1]).distance_squared_to(CENTRE)>(EDGE+1.)*(EDGE+1.):return false
    return true
func begin(current):
    marks=current.duplicate(true)
    line=[]
    undo.clear()
    redo.clear()
    cursor=CENTRE
    block=0
    turns=0
    ink=0
    scale=4
    nib=1
    changed+=1
func diff(b):
    return marks!=b.emblem
func adopt(b):
    if not b.home or not line.is_empty() or not valid(marks):return false
    b.emblem=marks.duplicate(true)
    return true
func size_index():
    return nib if block==BRUSH else scale
func resize(value):
    if block==BRUSH:nib=clampi(value,0,NIB.size()-1)
    else:scale=clampi(value,0,WIDTH.size()-1)
func turn(by=1):
    turns=posmod(turns+by,TURNS)
func point(p):
    if not p.is_finite():return
    cursor=CENTRE+(p-CENTRE).limit_length(EDGE)
func locate(x,y):
    point(Vector2(float(x),float(y)))
func tone(by):
    ink=posmod(ink+by,INKS.size())
func full():
    return marks.size()>=LIMIT
func single():
    return [block,ink,size_index(),turns,roundi(cursor.x),roundi(cursor.y)]
func down():
    if full() or not line.is_empty():return false
    line=single()
    changed+=1
    return true
func extend_line():
    if line.is_empty() or line[0]!=BRUSH:return false
    var tail=Vector2(line[-2],line[-1])
    if tail.distance_squared_to(cursor)<3.62:return false
    # Preserve the end of a long gesture. Decimate pairs along the whole
    # stroke, keeping the end points, rather than silently truncating it.
    if line.size()==DOTS*2+4:
        var thin=line.slice(0,6)
        for i in range(8,line.size()-2,4):
            thin.append(line[i])
            thin.append(line[i+1])
        thin.append(line[-2])
        thin.append(line[-1])
        line=thin
    line.append(roundi(cursor.x))
    line.append(roundi(cursor.y))
    changed+=1
    return true
func cancel():
    if not line.is_empty():
        changed+=1
        line=[]
func keep():
    if undo.size()>=MEMORY:undo.pop_front()
    # Existing strokes are immutable. Only the outer layer is edited.
    undo.append(marks.duplicate())
    redo.clear()
    changed+=1
func lift():
    if line.is_empty() or full():return false
    keep()
    marks.append(line)
    line=[]
    return true
func erase():
    if marks.is_empty() or not line.is_empty():return false
    keep()
    marks=[]
    return true
func reverse(forward=false):
    var source=redo if forward else undo
    var dest=undo if forward else redo
    if not line.is_empty() or source.is_empty():return false
    dest.append(marks)
    marks=source.pop_back()
    changed+=1
    return true
