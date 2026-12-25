extends "res://tests/promises.gd"
## Independently compute the covered seats, minimum number of lamps,
## and hint distance. Include every possible order and colour assignment.
const Lamps=preload("res://systems/lamps.gd")
const COLUMNS=[3,7,14,28,24,56,112,224,192]
const PERFECT=[[0,3,7],[1,3,7],[1,4,7],[1,5,7],[1,5,8]]
var fills=0
var complete=0
var distinct=0
var guided=0
var rows=[]

func coverage(row):
    var mask=0
    for n in row:
        if n>=0:mask|=COLUMNS[n]
    return mask

func cost(row):
    var left=3
    for goal in PERFECT:
        var moves=3
        for n in goal:
            if n in row:moves-=1
        left=mini(left,moves)
    return left

func follow(raw,hand):
    var row=raw.duplicate()
    if hand>=0:row[hand]=-1
    var need=cost(row)
    var p=Vector2(.32,.37)
    for j in 4:
        var hint=Lamps.guide(row,hand,p)
        if not hint:
            check(coverage(row)==255 and j==need,"shortest solution")
            return
        var idx=row.find(hint[0]) if hand<0 else hand
        if not check(idx>=0 and hint[1] not in row,"one available lamp"):return
        row[idx]=hint[1]
        p=Lamps.PADS[hint[1]]
        check(Lamps.valid(row) and cost(row)<need-j,"move improves minimum remaining steps")
        hand=-1
        guided+=1
    check(false,"hints terminate")

func lamps():
    check(Lamps.all_plans()==PERFECT,"five layouts")
    for i in 9:
        check(Lamps.mask(i)==COLUMNS[i],"individual radius")
        for j in 8:
            var x=Lamps.CUPS[j].distance_to(Lamps.PADS[i])
            check(bool((COLUMNS[i]>>j)&1)==(x<=1.6),"circle on tabletop")
    for u in range(-1,9):
        for w in range(-1,9):
            for z in range(-1,9):
                var row=[u,w,z]
                debug=row
                var okay=not (u>=0 and (u==w or u==z) or w>=0 and w==z)
                check(okay==Lamps.valid(row),"distinct")
                if not okay:continue
                rows.append(row)
                var c=coverage(row)
                check(Lamps.cover(row)==c,"coverage")
                if -1 not in row:
                    fills+=1
                    if c==255:
                        complete+=1
                    if u<w and w<z:distinct+=1
                else:check(Lamps.count(c)<=6,"at most six with two lamps")
                follow(row,-1)
                for k in 3:
                    for place in range(-1,9):
                        var trial=row.duplicate()
                        trial[k]=place
                        check(coverage(trial)==Lamps.promise(row,k,place),"anticipation")
                    if row[k]>=0:follow(row,k)
    check(fills==504 and complete==30 and distinct==84 and rows.size()==748,"layout count")

func preserve():
    fresh()
    var fields=["tealights","woven","cupful","lightbook","downstairs"]
    var old=b.save_data()
    for field in fields:old.erase(field)
    check(b.restore(old),"legacy")
    var cash=b.tender
    var marked=0
    for row in rows:
        debug=row
        var next=coverage(row)==255
        check(b.arrange_lights(row),"place")
        check(b.join_table()==next,"can sit")
        if next:
            var sort1=row.duplicate()
            sort1.sort()
            marked|=1<<PERFECT.find(sort1)
        b.downstairs=true
        b.woven=[3,2,1]
        if not again():break
        check(b.tender==cash and b.tealights==row and b.downstairs and b.woven==[3,2,1] and b.lightbook==marked,"economy unchanged")
    check(b.cupful==b.day and b.lightbook==31,"first night")
    var state=b.save_data()
    for attack in [["tealights",[-1,1,1]],["tealights",[-2,0,1]],["tealights",[-1,.4,1]],
        ["tealights",[2,4,9]],["tealights",["0",2,4]],["tealights",[]],["woven",[1,2]],["woven",[0,1,4]],
        ["downstairs",1],["cupful",33],["lightbook",32],["lightbook",0],["indoors",[.0,.0,.0]]]:
        var wrong=state.duplicate(true)
        wrong[attack[0]]=attack[1]
        debug=attack
        check(not b.restore(wrong) and b.save_data()==state,"atomic restore")
    b.downstairs=false
    b.dawn()
    check(b.day==2 and b.woven==[3,2,1] and b.lightbook==31 and b.cupful==1 and again(),"next day")
    var other=B.new()
    var malformed=other.save_data()
    malformed.tealights=[1,-1,-1]
    check(not other.restore(malformed),"wait for home")
    check(not other.arrange_lights([1,-1,-1]),"no early access")

func _initialize():
    lamps()
    preserve()
    print("Lighting ",rows.size()," states, ",distinct," triples, ",complete," in colour, ",guided," hints, ",roundtrips," round trips, ",calls," checks, ",bad," failures.")
    quit(int(bad>0))
