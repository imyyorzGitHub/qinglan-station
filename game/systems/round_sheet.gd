extends RefCounted
## The bakery pays the morning order once at daybreak. Riders take a
## *copy* of the addresses, so the evening restaurant can open again and
## a skipped, shared, or replayed delivery can never change the till.
const Vouchers=preload("res://systems/vouchers.gd")
const ALL=63
static func occupied(b):
    return b.bags>0 and b.day>=3 and b.wind_car
static func permitted(b):
    return occupied(b) and b.phase in [b.WAIT,b.CLOSED] and not b.delivery and not b.deck and not b.outdoor and b.promenade!=1
static func dawn(b):
    b.run_sheet=[]
    b.wheels=[]
    if Vouchers.today(b):
        b.run_sheet=[b.breakfast[1].duplicate(),0,false]
    Vouchers.settle(b)
static func addresses(b):
    if not b.run_sheet:return 0
    return Vouchers.check(b.day-1,b.run_sheet[0]).mask
static func open(b):
    return not b.run_sheet.is_empty() and not b.run_sheet[2] and addresses(b)!=b.run_sheet[1]
static func next(b,i):
    if not open(b) or i<0 or i>5 or (b.run_sheet[1]&(1<<i)):return 0
    return b.run_sheet[0][i]
static func parcel(b,i):
    if i<0 or i>5 or not b.run_sheet:return 0
    return Vouchers.quantity(b.day-1,i,b.run_sheet[0][i])
static func remaining(b):
    if not open(b):return 0
    return Vouchers.headcount(addresses(b)&~b.run_sheet[1])
static func total(b):
    if b.run_sheet:return Vouchers.check(b.day-1,b.run_sheet[0]).bags
    return 0
static func subtotal(b):
    if b.run_sheet:
        return Vouchers.paid(b.bags)-Vouchers.paid(b.bags-total(b))
    return 0
static func mark(b,i):
    if not permitted(b) or not next(b,i):return false
    b.run_sheet[1]|=1<<i
    b.doorbells|=1<<i
    return true
static func answered(b,i):
    return i>=0 and i<6 and (b.vanes&(1<<i))!=0
static func greeted(b,i):
    if i<0 or i>5 or not occupied(b) or answered(b,i) or not b.run_sheet or b.run_sheet[2]:return false
    if (b.run_sheet[1]&(1<<i))==0:return false
    b.vanes|=1<<i
    return true
static func entrust(b):
    if not open(b):return false
    b.run_sheet[2]=true
    return true
static func legal(b):
    if b.doorbells>ALL or (b.vanes&b.doorbells)!=b.vanes:return false
    if not occupied(b):return b.run_sheet.is_empty() and b.wheels.is_empty() and b.doorbells==0
    if b.wheels:
        if b.wheels.size()!=4:return false
        for j in 3:
            if not b.real_value(b.wheels[j]) or absf(b.wheels[j])>48.:return false
        if not b.wheels[3] is bool:return false
        if b.wheels[3] and (not permitted(b) or b.indoors or Vouchers.onboard(b)):return false
    if b.run_sheet:
        if b.run_sheet.size()!=3 or not Vouchers.strip_valid(b,b.run_sheet[0],b.day-1):return false
        var manifest=Vouchers.check(b.day-1,b.run_sheet[0])
        if not manifest.ok or manifest.bags>b.bags:return false
        if not b.whole(b.run_sheet[1]):return false
        b.run_sheet[1]=int(b.run_sheet[1])
        var m=b.run_sheet[1]
        if (m&manifest.mask)!=m or (m&b.doorbells)!=m:return false
        if not b.run_sheet[2] is bool or b.run_sheet[2] and m==manifest.mask:return false
        if not Vouchers.today(b):
            if b.breakfast[0]!=b.day-1 or b.run_sheet[0]!=b.breakfast[1]:return false
    return true
