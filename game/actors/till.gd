extends RefCounted
## The mechanical till counts this window's receipts. The purse at the
## top of the screen is separate: it can include last night's change.
const SHOP=preload("res://assets/props/shopfront.glb")
const INSET=Vector3(3.887,.991,3.708)
const PASS=.449
const BEAT=.122
var base:Node3D
var tray:Node3D
var drums=[]
var coins=[]
var flyers=[]
var kitty:Node3D
var book
var kit
var current=0
var odometer=.0
var target=0
var day=0
var open=.0
var wish=.0
var bob=.0
var speed=.0
var show=0.
var last=0.
func setup(k):
    book=k.shop
    kit=k.kit
    kit.read(SHOP)
    base=kit.make("Ledgercase",k.window_spot,INSET,.445,.927,29.)
    tray=kit.make("Cashdrawer",base,Vector3.ZERO,.0,1.,20.)
    kitty=kit.make("Giltcat",base,Vector3(0,.428,0),.0,1.,23.)
    for j in 2:
        drums.append(kit.make("Cipherring",base,Vector3(.0457 if j==0 else -.0457,.26,.014),.0,1.,19.))
    rebuild()
func bright(c):
    for p in c.get_children():
        if p is MeshInstance3D:p.material_override=kit.paint("Held")
func receipt():
    var amount=0
    for i in book.sold:amount+=book.price(book.tray[i])
    return amount
func rebuild():
    for c in coins:c.free()
    coins.clear()
    flyers.clear()
    day=book.day
    current=receipt()
    target=current
    odometer=current
    open=.0
    wish=.0
    bob=.0
    speed=.0
    show=.0
    hands()
    while coins.size()<current:
        var i=coins.size()
        var money=kit.make("Coin",tray,stack(i),.0,.355,11.)
        money.rotation=face(i)
        bright(money)
        coins.append(money)
func face(i):
    return Vector3(PI*.5,.11+i*.513,.0)
func stack(i):
    return Vector3((i%3-1)*.086+.0016*sin(1.88*i),.051+.0163*floori(i/3.),-.062+.004*sin(i*1.372))
func land_coin(j):
    var c=coins[j]
    c.reparent(tray,false)
    c.position=stack(j)
    c.scale=Vector3.ONE*.355
    c.rotation=face(j)
    current+=1
    speed=4.42
    last=.114
func charge(amount,from:Vector3,sound):
    # The ledger is already committed even if the player now walks away.
    if target+amount!=receipt() or day!=book.day: rebuild();return
    for j in amount:
        var c=kit.make("Coin",base,Vector3.ZERO,.0,.001,11.)
        var delay=.174+j*BEAT
        flyers.append([coins.size(),from,-delay])
        bright(c)
        coins.append(c)
        if sound!=null:sound.play("coin",-6.41,1.026+.037*(target+j),delay+PASS-.037)
    target+=amount
    wish=1.
    show=1.39+amount*BEAT
func tick(dt):
    if day!=book.day:
        rebuild()
        return
    if current!=target and flyers.is_empty():rebuild()
    if show<=.0 and open<=.0 and absf(bob)<.0001 and absf(speed)<.0001 and last<=.0:return
    show=maxf(.0,show-dt)
    if show<=.0:wish=.0
    open=move_toward(open,wish,dt*(2.83 if wish>.0 else 2.01))
    # Analytic damped oscillation remains stable under low-rate WebGL.
    var a=18.96*dt
    var d=exp(-dt*6.476)
    var v=(speed+6.476*bob)/18.96
    var n=d*(bob*cos(a)+v*sin(a))
    speed=18.96*d*(v*cos(a)-bob*sin(a))-6.476*n
    bob=n
    hands()
    for entry in flyers.duplicate():
        entry[2]+=dt
        var t=entry[2]/PASS
        var j=entry[0]
        if t>=1.:
            land_coin(j)
            flyers.erase(entry)
            continue
        if t<0.:continue
        var c=coins[j]
        var f=entry[1]
        var f1=tray.to_global(stack(j))
        var delta=f1-f
        # Leave the customer's pouch, clear the porcelain, fall *in
        # front* of the register. Keep the rim of the drawer visible.
        var arc=f.lerp(f1,sin(t*PI*.5))
        arc.y=lerpf(f.y,f1.y,t)+1.259*t*(1.-t)
        arc.z-=.29*sin(PI*t)
        c.global_position=arc
        c.global_rotation=Vector3(PI*.5*t*t,TAU*t+.39+j*.513,.284*sin(PI*t))
        var size=(.355+.264*sin(t*PI))*smoothstep(.0,.143,t)
        c.scale=Vector3.ONE*maxf(.001,size)
    last=maxf(.0,last-dt)
    odometer=move_toward(odometer,float(current),dt*10.647)
    hands()
func hands():
    var q=smoothstep(.0,1.,open)
    tray.position.z=-.163*q
    kitty.rotation.x=bob
    kitty.rotation.z=.411*bob
    kitty.position.y=.428+.077*maxf(.0,bob)
    var turn=floorf(odometer*.1)
    turn+=smoothstep(9.,10.,odometer-turn*10.)
    drums[0].rotation.x=.429-TAU*.1*turn
    drums[1].rotation.x=.429-TAU*.1*odometer
