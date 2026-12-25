extends RefCounted
## The hand-cranked theatre is an accountant's toy. Besides showing the
## story it can run a *proposal* forwards and backwards. Its trial money
## never enters the funds of the bakery.
enum {SHORT,WICK,LOOP,PEG,OIL,HAT,CAT,DEPART,RETURN}
const NO_POINT=0
const NO_CEILING=1
const BEST=2
const LIMIT=4.
const PRICE=100
const SEATS=100
const BOARD=3.
const CARDS=["灯油只够三分钟","灯塔的备用灯芯","绕圈的招牌","开船的钟点","空场","草帽姑娘","最后一张船票","一百扇窗"]
var part=SHORT
var x=.0
var crank=.0
var ticks=0
var backwards=false
var paid=false
var high=.0
var reached=false
func rewind(slot):
    part=clampi(slot,SHORT,DEPART)
    if part<=HAT:paid=false
    x=[.0,3.,.0,2.,4.,.0,.0,.0][part]
    crank=.0
    ticks=0
    backwards=false
    high=x
    reached=false
    sample()
static func bounds(act):
    # Lower and upper ends of the domain, and net trial income per minute.
    # For the first two rolls the objective is length, in minutes.
    match act:
        SHORT:return [5.,3.,1.]
        WICK:return [5.,5.,1.]
        LOOP:return [.0,INF,2.]
        PEG:return [.0,LIMIT,2.]
        OIL:return [.0,INF,-2.]
    return [.0,BOARD,.0]
static func feasible(act,p):
    var d=bounds(act)
    return is_finite(p) and p>=d[0] and p<=d[1]
static func net(act,p):
    return p*bounds(act)[2]
static func classify(act):
    var d=bounds(act)
    if d[0]>d[1]:return NO_POINT
    if is_inf(d[1]) and d[2]>0.:return NO_CEILING
    return BEST
static func answer(act):
    if classify(act)!=BEST:return NAN
    var d=bounds(act)
    return d[0] if d[2]<=.0 else d[1]
static func till(stage,sponsored=false):
    # Before the cat arrives we know only the one-person fare ceiling
    # and the number of windows. The last ticket can be sponsored
    # by the girl, or withdrawn from sale to honour a free paw pass.
    var customers=(SEATS-2 if stage<=HAT else SEATS-1)
    var free_seats=int(stage>=DEPART and not sponsored)
    if sponsored and stage>=DEPART:customers+=1
    var lower=customers*PRICE
    var upper=(SEATS-free_seats)*PRICE
    return {"boarded":customers+free_seats,"lower":lower,"upper":upper,"possible":upper-lower}
func tickets():
    return till(part,paid)
func seats():
    return tickets().boarded
func suggested():
    if part==OIL or part==PEG and x>LIMIT:return -1
    return 1
func aim():
    if part==LOOP:return INF
    if part==OIL:return .0
    return bounds(part)[1]
func remaining():
    return absf(aim()-x)
func at_stop(dir):
    if part==DEPART:return true
    if dir<0:return x==.0
    if part in [LOOP,OIL]:return false
    return x>=bounds(part)[1]
func sample():
    high=maxf(x,high)
    match part:
        LOOP:reached=high>=2.
        _:reached=x==aim()
func turn(dist):
    if not is_finite(dist) or dist==.0 or part>=DEPART:return .0
    var before=x
    var after=maxf(.0,x+dist)
    if part==PEG and x>LIMIT:
        # A pin was inserted behind the hand. Take up any overrun;
        # the needle must not skip the limit on a coarse input tick.
        after=clampf(after,LIMIT,x)
    else:
        after=minf(after,bounds(part)[1])
    if after<.0000001:after=.0
    if not is_inf(aim()) and absf(aim()-after)<.0000001:after=aim()
    x=after
    var by=after-before
    if by==.0:return by
    backwards=by<.0
    var old=floori(crank*12.)
    crank+=by*.5
    ticks+=absi(floori(crank*12.)-old)
    sample()
    return by
func settle():
    if not reached or part>=DEPART:return false
    var old=x
    var roll=crank
    var full=high
    rewind(part+1)
    if part==PEG:
        x=old
        high=full
        sample()
    crank=roll
    return true
func fraction():
    match part:
        SHORT,WICK:return clampf(x/5.,.0,1.)
        LOOP,PEG,OIL:return fposmod(x/4.,1.)
        _:return clampf(x/BOARD,.0,1.)
func clock_text(t=.0):
    var h=snappedf(t,.1)
    if absf(h)<.005:return "0"
    if absf(h)>99999.:return "%d万+"%floori(absf(h)/10000.) if h>0 else "−%d万+"%floori(absf(h)/10000.)
    var str1="%.1f"%absf(h)
    return ("−" if h<.0 else "")+str1.trim_suffix(".0")
