extends RefCounted
## A shift is a set of choices, not a quiz. No score is stored twice.
## Ledger values are derived from the actual baking and sale history.
const PATH="user://windbell-1.json"
const WAIT=0
const PACKED=1
const BAKED=2
const OPEN=3
const CLOSED=4
const PIE=0
const ROLL=1
const GOODS=["杏派","甜卷"]
const MODELS=["Pie","Roll"]
const FAIRS=[
    ["归航日",3,2,"修风铃要用十枚贝币。"],
    ["野餐日",2,2,"学校订了四份野餐，两种都付两枚。"],
    ["杏花会",4,2,"果核能做花环，阿穗盼着六颗杏子都用上。"],
    ["赶集日",3,3,"有四家小摊等着送点心，一份三枚。"],
    ["长夏节",5,2,"店里每收一枚，街坊就替码头点一盏灯。"]]
const TREASURES=["Seat","Daisies","Poppies","Lavender","Postbox","Camp","Teatable","Apiary"]
const NAMES=["海蓝长椅","白雏菊","红虞美人","紫穗花","红邮筒","条纹遮阳伞","外婆的折桌","蜜蜂小屋"]
const COSTS=[3,1,1,1,3,5,0,0]
const TABLE=6
const HIVE=7
const Nectar=preload("res://systems/nectar.gd")
const Hallmark=preload("res://systems/hallmark.gd")
const Lunch=preload("res://systems/luncheon.gd")
const Cargo=preload("res://systems/freight.gd")
# When away, keep a sea or island position separately from the safe
# mainland coordinates. Old saves have an empty hold and no sale.
var deck=[]
var freight=[]
var crates=[]
var catering=[]
var last_run=[]
var soda=false
var shipments=0
var cargo_day=0
var island_income=0
var honey=0
var morning_jar=0
var poured=0
var rosettes=0
var canvas=0
var fascia=0
var charm=0
var watered=[]
const LIMIT=20
var day=1
var introduced=false
var delivered=false
var gates=[3,0,1]
var water=false
var milled=false
var picked=[false,false,false]
var shaken=0
var fruit_bits=0
var tray=[]
# Each of the four slots keeps its own scrap of trimmed dough.
# Zero is bare. Otherwise four motifs at each of five spots on the rim.
var trimmings=[0,0,0,0]
var sold=[]
var phase=WAIT
var tender=0
var shell_bits=0
var earned=0
var warmth=0
var repaired=false
var rang=false
var home=false
var cat_friend=false
var pet_today=false
var letters=[]
var views=[]
var gifts=[]
var first_bake=[]
var first_quality=0
var earnings=0
var spent=0
var purchases=[]
var archive=[]
var player_pos=[]
var tutorial=[]
var seconds=0.
var revision=1
# Write order, independent of the in-game day or the device clock.
var sequence=0
var best_flight=0.
var steps=0
var trades=0
var talk_log=[]
var opened_book=false
# The shelf train belongs to the family. Its counters are play money.
var departures=0
var clothes=0
# Fresh flour on a baker’s cheek, and perhaps a little on her cat.
var flour_dab=0
var lunch_count=0
var outdoor=[]
var dining=[]
var patches=0
var neighbours=0
var twins=false
var emblem=[]
# A keepsake made on the first afternoon. Until the ship comes in, the
# lapel pin stays wrapped up. A second one may be made for Xiaoman.
var bouquet=[]
var posy=[]
# A bulk invoice is paid once. Keep the best order for each of the seven
# summer crossings. Correcting one later can earn only its difference.
const Bottle=preload("res://systems/bottler.gd")
var cellar=[]
var wing=0
# Whether both lamps were floated at the evening flower parade.
# It is Su's shop. No purchase on her boat enters the bakery till.
var flowerboat=false
# Only the last finished scene is saved. A miniature play ticket can
# never be spent at a shop or deposited into the till.
var lantern=0
var red_ticket=false
# Each completed dining-car ride can book one group order. Four breakfast
# sacks earn one coin next morning. Loose orders carry to the next run.
const Vouchers=preload("res://systems/vouchers.gd")
var tickets=[]
var breakfast=[]
var bags=0
const Post=preload("res://systems/round_sheet.gd")
var wheels=[]
var run_sheet=[]
var doorbells=0
var vanes=0
var quote=[0,0]
var indoors=[]
var ever_glide=false
var ocean=false
# The real car on the cliff is financed by sales after the bell is paid.
const SERVICE_COST=8
# Souvenirs are earned by joining the neighbours, regardless of income.
# A little gilt rim records that the bakery also met that day's target.
var circlet=false
var keepsakes=0
var golden=0
var outing=0
func season():
    return (day-1)%FAIRS.size()
func mark_outing():
    if not home or phase!=CLOSED or season()==0: return false
    var bit=1<<(season()-1)
    keepsakes|=bit
    if projected()==frontier()[0]: golden|=bit
    outing=day
    return true
var wind_car=false
var terminus=1
var rides=0
# While the clockwork duck is away, remember its position, bearing, cargo
# (flour + the same six fruit bits as the ledger) and remaining stops.
var delivery=[]
# Bit i belongs to apricot i, bit 6 to the one bag of flour.
var carried_home=0
# A detour between the mill and the shop. Offered (0), walking (1),
# souvenir hung (2) or in from the rain to start baking (3).
var promenade=0
# A seed can travel on the brim for days. Locations are centimetres,
# with the day of planting, never personal photos or cloud identifiers.
const GROVE=18
var windseed=false
var nursery=[]
var paper_ship=0
const Promise=preload("res://systems/promises.gd")
var first_letter=0
var postmarks=[0,0,0,0]
var windmarks=[0,0,0,0]
var postbook=[]
# Stable order of physical lamps. -1 is the tray. Only placements that
# reached the tabletop are committed, even if a save occurs mid stride.
const Lamps=preload("res://systems/lamps.gd")
var tealights=[-1,-1,-1]
var woven=[0,0,0]
var lightbook=0
var cupful=0
var downstairs=false
# A walk can be continued in the middle of a lane. Its last signal
# stays in the family's conversation after the walkers go indoors.
var footpath=[]
var night_home=0
var lamp_message=0
func can_host():
    return home and phase in [WAIT,CLOSED] and deck.is_empty()
func arrange_lights(row):
    if not can_host() or not Lamps.valid(row):return false
    tealights=row.duplicate()
    var mark=Lamps.number(row)
    if mark>=0:lightbook|=1<<mark
    return true
func join_table():
    if not can_host() or Lamps.cover(tealights)!=Lamps.FULL:return false
    if not cupful:cupful=day
    return true
func restore_line():
    if wind_car or not home or day<2 or phase not in [WAIT,CLOSED] or tender<SERVICE_COST: return false
    tender-=SERVICE_COST
    wind_car=true
    return true
func wind_mail():
    return int(5 in letters)+int(6 in letters)+int(7 in letters)
const STORED=["day","introduced","delivered","gates","water","milled","picked","shaken","fruit_bits","tray","sold",
    "phase","tender","shell_bits","earned","warmth","repaired","rang","home","cat_friend","pet_today",
    "letters","views","gifts","first_bake","first_quality","earnings","spent","purchases","archive","player_pos",
    "tutorial","seconds","revision","best_flight","steps","trades",
    "talk_log","opened_book","ever_glide","ocean","departures","quote","indoors","clothes","wind_car","terminus","rides","keepsakes","golden","outing","circlet","delivery","sequence","promenade","carried_home","honey","morning_jar","poured","rosettes","canvas","fascia","charm","watered",
    "deck","freight","crates","catering","last_run","soda","shipments","cargo_day","island_income","flour_dab","outdoor","dining","patches","lunch_count","neighbours","emblem","tickets","breakfast","bags","run_sheet","wheels","doorbells","vanes","bouquet","posy","cellar","wing","lantern","red_ticket","twins","windseed","nursery","paper_ship","first_letter","postmarks","postbook","windmarks","tealights","woven","lightbook","cupful","downstairs","footpath","night_home","lamp_message","trimmings","flowerboat"]
func fair():
    return FAIRS[(day-1)%FAIRS.size()]
func price(k:int)->int:
    return int(fair()[k+1])
func name_of(k):
    return GOODS[k]
func got_fruit():
    var count=0
    for i in 3:
        if picked[i]: count+=2
        elif fruit_bits & (3<<(2*i)): count+=1
    return count
func fell(i:int):
    return bool(shaken & (1<<i))
func shake(i:int):
    if i<0 or i>2 or not water or fell(i) or picked[i]: return false
    shaken|=1<<i
    return true
func drop_at(i:int):
    if i<0 or i>=6: return false
    return fell(i>>1) and not picked[i>>1] and not bool(fruit_bits & (1<<i))
func gather(i:int):
    if not drop_at(i): return false
    fruit_bits|=1<<i
    if (fruit_bits & (1<<(i^1)))!=0: picked[i>>1]=true
    return true
func bases():
    return 4 if milled else 0
func ready():
    return delivered and milled and got_fruit()==6 and delivery.is_empty()
func dough():
    return bases()-tray.size()
func fruit():
    return got_fruit()-tray.size()-tray.count(PIE)
func close_tray():
    return ready() and (dough()<1 or fruit()<1) and tray.size()>0
func room(k:int):
    return phase==WAIT and ready() and dough()>0 and fruit()>=(2 if k==PIE else 1)
func add(k:int):
    if k not in [PIE,ROLL] or not room(k): return false
    carried_home=0
    tray.append(k)
    return true
func decorate(index:int,code:int)->bool:
    if phase!=WAIT or index<0 or index>=tray.size() or code<0 or code>20:return false
    trimmings[index]=code
    return true
func cutaway(i:int):
    tray.remove_at(i)
    trimmings.remove_at(i)
    trimmings.append(0)
func flower_at(index:int):
    if index<0 or index>=tray.size() or not trimmings[index]:return 0
    return 1+(trimmings[index]-1)%4
func change_pastry(index:int,new_type:int):
    if phase!=WAIT or index<0 or index>=tray.size() or new_type not in [PIE,ROLL]: return false
    if new_type==tray[index] or (new_type==PIE and fruit()==0): return false
    tray[index]=new_type
    return true
# One apricot pie has exactly the fruit for two rolls. Break it in two
# by spending one dough, or join a pair and give that dough back.
func reshape(i:int,j=-1):
    if phase!=WAIT or not ready() or i<0 or i>=tray.size(): return false
    if j==-1:
        if tray[i]!=PIE or dough()<1: return false
        tray[i]=ROLL
        tray.append(ROLL)
    else:
        if j<0 or j==i or j>=tray.size() or tray[i]!=ROLL or tray[j]!=ROLL: return false
        tray[j]=PIE
        if not trimmings[j]:trimmings[j]=trimmings[i]
        cutaway(i)
    return true
func remove(index=-1):
    if phase!=WAIT or tray.is_empty() or index>=tray.size(): return false
    cutaway(index if index>=0 else tray.size()-1)
    return true
func pack():
    if not close_tray() or phase!=WAIT: return false
    phase=PACKED
    if home and season()==2 and promenade!=2: promenade=3
    return true
func unpack():
    if phase!=PACKED: return false
    phase=WAIT
    return true
func bake(quality):
    if phase!=PACKED: return false
    phase=BAKED
    warmth=clampi(int(quality),0,3)
    if day==1:
        first_bake=tray.duplicate()
        first_quality=warmth
    return true
func set_out():
    if phase!=BAKED: return false
    phase=OPEN
    return true
func remaining_slots():
    var slots=[]
    for i in tray.size():
        if not sold.has(i): slots.append(i)
    return slots
func order():
    if phase!=OPEN or sold.size()>=tray.size(): return -1
    if Promise.pending(self):return Promise.order(self)
    # Customers request something that physically remains on the counter.
    var slots=remaining_slots()
    var k=(day+sold.size()*2)%slots.size()
    return tray[slots[k]]
func sell(slot,glaze=false):
    if not outdoor.is_empty():return 0
    if phase!=OPEN or slot<0 or slot>=tray.size() or sold.has(slot): return 0
    if tray[slot]!=order(): return 0
    if glaze:
        if not Nectar.can_give(self):return 0
        rosettes+=Nectar.orders(day)[sold.size()][1]
        poured|=1<<sold.size()
    return record_sale(slot)
func record_sale(slot):
    if phase!=OPEN or slot<0 or slot>=tray.size() or sold.has(slot):return 0
    sold.append(slot)
    var coins=price(tray[slot])
    tender+=coins
    if sold.size()==tray.size():
        phase=CLOSED
        Promise.close(self)
    return coins
func projected():
    return tray.count(PIE)*price(PIE)+tray.count(ROLL)*price(ROLL)
func frontier():
    var value=-1
    var solutions=[]
    for x in 4:
        for y in range(5-x):
            if x*2+y>6: continue
            var gain=x*price(PIE)+y*price(ROLL)
            if gain>value:
                value=gain
                solutions.clear()
            if gain==value: solutions.append(Vector2i(x,y))
    return [value,solutions]
func shell_count():
    var n=0
    for j in 9:
        if shell_bits & (1<<j): n+=1
    return n
func shell(i):
    if i<0 or i>=9 or shell_bits & (1<<i): return false
    shell_bits|=1<<i
    earned+=1
    return true
func can_pay():
    return day==1 and phase==CLOSED and tender>=10 and not repaired
func short_by():
    return maxi(0,10-tender) if day==1 and phase==CLOSED and not repaired else 0
func trade(n):
    if n<=0 or n>short_by() or n>earned: return false
    tender+=n
    earned-=n
    trades+=n
    return true
func mend():
    if not can_pay(): return false
    tender-=10
    repaired=true
    return true
func yard_funds():
    return earned+tender if home else earned
func place(k:int,pos:Vector3,angle:float):
    if k<0 or k>=TREASURES.size() or purchases.size()>=LIMIT: return false
    if k==TABLE and (not home or table_at()>=0):return false
    if k==HIVE and (not home or hive_at()>=0):return false
    var cost=COSTS[k]
    if yard_funds()<cost: return false
    var shell_used=mini(cost,earned)
    var coins_used=cost-shell_used
    earned-=shell_used
    tender-=coins_used
    spent+=coins_used
    purchases.append([k,pos.x,pos.z,angle,shell_used,coins_used])
    return true
func hive_at():
    for i in purchases.size():
        if purchases[i][0]==HIVE:return i
    return -1
func table_at():
    for i in purchases.size():
        if purchases[i][0]==TABLE:return i
    return -1
func take_back(i):
    if i<0 or i>=purchases.size(): return false
    var p=purchases[i]
    earned+=p[4]
    tender+=p[5]
    spent-=p[5]
    watered.erase(i)
    for j in watered.size():
        if watered[j]>i: watered[j]-=1
    purchases.remove_at(i)
    return true
func dawn():
    if not home or phase!=CLOSED: return false
    archive.push_front([day,tray.count(PIE),tray.count(ROLL),projected(),warmth])
    if archive.size()>31: archive.pop_back()
    earnings+=projected()
    Post.dawn(self)
    honey=morning_jar
    flour_dab=0
    poured=0
    morning_jar=0
    day+=1
    Promise.keep(self)
    if day==2 and 8 not in letters: letters.push_front(8)
    quote=[0,0]
    indoors=[]
    tray=[]
    trimmings=[0,0,0,0]
    sold=[]
    lunch_count=0
    picked=[false,false,false]
    shaken=0
    fruit_bits=0
    milled=false
    delivery=[]
    carried_home=0
    promenade=0
    shell_bits=0
    pet_today=false
    phase=WAIT
    warmth=0
    return true
func contract():
    if not delivered: return "dock"
    if not water: return "source"
    if not milled: return "mill"
    for i in 3:
        if not picked[i]: return "apricot"+str(i)
    match phase:
        WAIT: return "table"
        PACKED: return "oven"
        BAKED,OPEN: return "counter"
        CLOSED:
            if not repaired:
                if short_by()>earned:
                    if short_by()>earned+9-shell_count() and purchases.size()>0: return "recover"
                    return "shell"
                return "dock"
            if not home: return "ferry" if rang else "bell"
    return "home"
func save_data():
    var result={}
    for key in STORED:
        var val=get(key)
        result[key]=val.duplicate(true) if val is Array else val
    return result
# JSON carries integers as floats. Coerce only whole, finite values.
# A restore either adopts a complete ledger or leaves play untouched.
static func real_value(v):
    return (v is int or v is float) and is_finite(float(v)) and absf(v)<=1.0e12
static func whole(v):
    return real_value(v) and float(v)==floorf(float(v))
static func integers(values:Array,lo:int,hi:int,limit:int,unique=false):
    if values.size()>limit: return false
    var seen={}
    for i in values.size():
        var n=values[i]
        if not whole(n) or n<lo or n>hi or (unique and seen.has(int(n))): return false
        values[i]=int(n)
        seen[int(n)]=true
    return true
func restore(saved)->bool:
    var draft=get_script().new()
    if not draft.parse_ledger(saved): return false
    for tag in STORED: set(tag,draft.get(tag))
    return true
func parse_ledger(saved)->bool:
    if not saved is Dictionary or saved.get("revision")!=1: return false
    for tag in STORED:
        if tag in ["ocean","departures","quote","indoors","clothes","wind_car","terminus","rides","keepsakes","golden","outing","circlet","delivery","sequence","promenade","carried_home","honey","morning_jar","poured","rosettes","canvas","fascia","charm","watered",
            "deck","freight","crates","catering","last_run","soda","shipments","cargo_day","island_income","flour_dab","outdoor","dining","patches","lunch_count","neighbours","emblem","tickets","breakfast","bags","run_sheet","wheels","doorbells","vanes","bouquet","posy","cellar","wing","lantern","red_ticket","twins","windseed","nursery","paper_ship","first_letter","postmarks","postbook","windmarks","tealights","woven","lightbook","cupful","downstairs","footpath","night_home","lamp_message","trimmings","flowerboat"] and not saved.has(tag): continue
        if not saved.has(tag): return false
        var value=saved[tag]
        match typeof(get(tag)):
            TYPE_INT:
                if not whole(value) or value<0: return false
                set(tag,int(value))
            TYPE_FLOAT:
                if not real_value(value) or value<0.: return false
                set(tag,float(value))
            TYPE_BOOL:
                if not value is bool: return false
                set(tag,value)
            TYPE_ARRAY:
                if not value is Array or value.size()>128: return false
                set(tag,value.duplicate(true))
    if not integers(tealights,-1,8,3) or not Lamps.valid(tealights):return false
    if not integers(woven,0,3,3) or woven.size()!=3:return false
    if not home and (tealights!=[-1,-1,-1] or woven!=[0,0,0] or lightbook or cupful or downstairs):return false
    if lightbook>31 or cupful>day or (cupful and not lightbook):return false
    var mark=Lamps.number(tealights)
    if mark>=0 and (lightbook&(1<<mark))==0:return false
    if downstairs and (not can_host() or indoors or outdoor):return false
    if night_home>day or lamp_message>3 or (lamp_message and not night_home):return false
    if night_home and (not home or (night_home==day and phase!=CLOSED)):return false
    if footpath:
        if footpath.size()!=6 or not can_host() or phase!=CLOSED or downstairs or indoors or outdoor:return false
        if Vouchers.onboard(self) or (wheels.size()>3 and wheels[3]):return false
        for i in 3:
            if not real_value(footpath[i]) or absf(footpath[i])>40.:return false
        if not integers(footpath.slice(3),0,7,3) or footpath[3]>1 or footpath[4]>3:return false
        for i in range(3,6):footpath[i]=int(footpath[i])
        if footpath[4] and (footpath[5]&(1<<(footpath[4]-1)))==0:return false
    if paper_ship>4:return false
    if day==1 and paper_ship and (phase<OPEN or (phase==OPEN and sold.size()+1!=tray.size())):return false
    if nursery.size()>GROVE or (windseed and nursery.size()>=GROVE):return false
    for point in nursery:
        if not point is Array or point.size()!=3:return false
        for j in 3:
            if not whole(point[j]):return false
            point[j]=int(point[j])
        if point[0]<1 or point[0]>day or abs(point[1])>3410 or abs(point[2])>3310:return false
    if keepsakes>15 or golden>15 or (golden&keepsakes)!=golden or outing>day: return false
    if (keepsakes==0)!=(outing==0): return false
    if circlet and (keepsakes&2)==0: return false
    if keepsakes>0:
        if not home or day<2 or outing<2 or (outing-1)%5==0: return false
        var latest=(outing-1)%5-1
        if (keepsakes&(1<<latest))==0: return false
        if (outing==day and phase!=CLOSED) or (outing<5 and (keepsakes>>latest)>1): return false
    if terminus>2 or (wind_car and (day<2 or not home)): return false
    if flour_dab>2: return false
    if not integers(letters,0,11,12,true): return false
    if 10 in letters and not home:return false
    if 11 in letters and not soda:return false
    if day<2 and 8 in letters: return false
    if 9 in letters and (not home or day<3): return false
    if promenade>3 or (promenade!=0 and (not home or season()!=2)): return false
    if promenade==2 and 9 not in letters: return false
    if promenade==1 and phase!=WAIT: return false
    if season()==2 and phase!=WAIT and promenade==0: promenade=3
    if not wind_car and (rides!=0 or terminus!=1): return false
    if clothes>2 or (clothes>0 and not home): return false
    if departures>31 or quote.size()!=2 or not integers(quote,0,6,2): return false
    if not home and (departures or quote[0] or quote[1] or not indoors.is_empty()): return false
    if indoors.size() not in [0,3]: return false
    for q in indoors:
        if not real_value(q) or absf(q)>32.: return false
    if not indoors.is_empty() and (absf(indoors[0])>4.6 or absf(indoors[1])>2.6 or phase not in [WAIT,CLOSED]): return false
    if phase>CLOSED or day<1 or warmth>3 or first_quality>3 or trades>2: return false
    if picked.size()!=3 or gates.size()!=3 or not integers(gates,0,3,3): return false
    if water!=(preload("res://world/race.gd").solved_degrees(gates)==3): return false
    if not water and (shaken or milled): return false
    if not preload("res://systems/posy.gd").valid(bouquet) or (bouquet and not delivered):return false
    if not preload("res://systems/posy.gd").valid(posy) or (posy and not home):return false
    for recipe in [bouquet,posy]:
        if recipe:
            recipe[0]=int(recipe[0])
            for row in recipe[1]:
                for i in row.size():row[i]=int(row[i])
    if not Hallmark.valid(emblem) or (not emblem.is_empty() and not home):return false
    if twins and not delivered:return false
    if neighbours>3 or (neighbours and not delivered):return false
    if shaken>7 or fruit_bits>63 or shell_bits>511: return false
    for j in 3:
        var mask=(fruit_bits>>(j*2))&3
        if not picked[j] is bool or picked[j]!=(mask==3) or (mask and not fell(j)): return false
    if carried_home>127 or (carried_home&64 and not milled) or (carried_home&fruit_bits&63)!=(carried_home&63): return false
    if carried_home and (not tray.is_empty() or phase!=WAIT): return false
    if not delivery.is_empty():
        if day<2 or not home or not departures or phase!=WAIT or not tray.is_empty() or delivery.size()!=5: return false
        for i in 3:
            if not real_value(delivery[i]) or absf(delivery[i])>40.: return false
        if not whole(delivery[3]) or not delivery[4] is Array or not integers(delivery[4],1,4,4,true): return false
        var carried=int(delivery[3])
        if (carried_home&carried)!=0: return false
        if carried<0 or carried>127 or (carried&64 and not milled) or (carried&63&fruit_bits)!=(carried&63): return false
        for j in range(1,5):
            var collected=milled if j==1 else picked[j-2]
            if not collected and not j in delivery[4]: return false
        delivery[3]=carried
    if not integers(tray,0,1,4) or not integers(first_bake,0,1,4): return false
    if trimmings.size()!=4 or not integers(trimmings,0,20,4):return false
    for index in range(tray.size(),4):
        if trimmings[index]:return false
    if not integers(sold,0,tray.size()-1,tray.size(),true): return false
    if not integers(views,0,2,3,true) or not integers(gifts,0,4,5,true): return false
    if ocean and wind_mail()!=3: return false
    if not tray.is_empty() and not ready(): return false
    if fruit()<0 or dough()<0 or (phase!=WAIT and not close_tray()): return false
    if phase<OPEN and not sold.is_empty(): return false
    if phase==OPEN and sold.size()==tray.size(): return false
    if phase==CLOSED and sold.size()!=tray.size(): return false
    if (home and not rang) or (rang and not repaired) or (day>1 and not home): return false
    if day==1 and (repaired and phase!=CLOSED or (phase>=BAKED and first_bake!=tray)): return false
    if player_pos.size() not in [0,6,7]: return false
    for val in player_pos:
        if not real_value(val): return false
    if player_pos.size()==6 and (absf(player_pos[0])>50. or absf(player_pos[1])>50.): return false
    for list in [tutorial,talk_log]:
        for label in list:
            if not label is String or label.length()>96: return false
    if purchases.size()>LIMIT or archive.size()>31: return false
    var coin_total=0
    var shell_total=0
    var table=false
    var hive=false
    for row in purchases:
        if not row is Array or row.size()!=6: return false
        for i in [0,4,5]:
            if not whole(row[i]) or row[i]<0: return false
            row[i]=int(row[i])
        for i in [1,2,3]:
            if not real_value(row[i]): return false
        if row[0]>=COSTS.size() or absf(row[1])>46. or absf(row[2])>46.: return false
        if row[4]+row[5]!=COSTS[row[0]]: return false
        if row[0]==TABLE:
            if not home or table:return false
            table=true
        if row[0]==HIVE:
            if not home or hive:return false
            hive=true
        shell_total+=row[4]
        coin_total+=row[5]
    if coin_total!=spent or earned+trades+shell_total>9*(day-1)+shell_count(): return false
    if not Cargo.valid(self) or not Lunch.legal(self):return false
    if not Vouchers.legal(self) or not Post.legal(self):return false
    if downstairs and (Vouchers.onboard(self) or (wheels and wheels[3])):return false
    if not Bottle.legal(self):return false
    if flowerboat and cellar.size()<3:return false
    if lantern>preload("res://systems/spool.gd").RETURN or (lantern and not home):return false
    if red_ticket and lantern<preload("res://systems/spool.gd").DEPART:return false
    var cash=earnings+island_income+Bottle.paid(cellar)+Vouchers.paid(bags)+trades-spent-(10 if repaired else 0)-(SERVICE_COST if wind_car else 0)
    for slot in sold: cash+=price(tray[slot])
    if cash!=tender: return false
    for row in archive:
        if not row is Array or row.size()!=5 or not integers(row,0,day+20,5): return false
        if row[0]<1 or row[0]>=day or row[1]+row[2]>4 or row[1]*2+row[2]>6 or row[4]>3: return false
        var tariff=FAIRS[(row[0]-1)%FAIRS.size()]
        if row[1]*tariff[1]+row[2]*tariff[2]!=row[3]: return false
    return Nectar.valid(self) and Promise.legal(self)

static func read_one(path:String):
    if not FileAccess.file_exists(path): return {}
    var f=FileAccess.open(path,FileAccess.READ)
    if not f or f.get_length()>262144: return {}
    var text=f.get_as_text()
    f.close()
    return parse_text(text)
static func parse_text(text):
    if not text is String or text.length()>262144: return {}
    var parser=JSON.new()
    var problem=parser.parse(text)
    if problem!=OK or not parser.data is Dictionary: return {}
    var draft=load("res://systems/bakery.gd").new()
    if draft.parse_ledger(parser.data): return draft.save_data()
    return {}
static func newest(snapshot,mirror):
    var other=parse_text(mirror)
    if other.get("introduced",false) and (snapshot.is_empty() or other.sequence>snapshot.sequence):
        return other
    return snapshot
static func read_data(file=PATH):
    for candidate in [file,file+".pending",file+".prev"]:
        var data=read_one(candidate)
        if not data.is_empty(): return data
    return {}
func save(file=PATH):
    var out=FileAccess.open(file+".pending",FileAccess.WRITE)
    if out==null: return false
    out.store_string(JSON.stringify(save_data()))
    out.flush()
    var ok=out.get_error()==OK
    out.close()
    if not ok: return false
    var folder=DirAccess.open("user://")
    # Do not overwrite the last known good backup with a damaged primary.
    if not read_one(file).is_empty() and folder.copy(file,file+".prev")!=OK: return false
    return folder.rename(file+".pending",file)==OK
