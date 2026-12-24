extends RefCounted
## Two actual drops per tree. A secured part of a pair stays in the bag
## across saves. The second one can also be brought back by Mai-li.
const FALLS=[Vector2(-12.81,1.01),Vector2(-11.72,-1.36),
    Vector2(-20.13,1.22),Vector2(-22.09,-1.05),
    Vector2(-21.66,7.14),Vector2(-23.13,5.31)]
var town
var land
var hero
var pets
var nav
var life
var shop
var galley
var world=[]
var ends=[]
var starts=[]
var ages=[]
var age=.0
var returning=-1
var fetching=-1
var call_at=.0
var waited=.0
var flash=.0
var helper=false
func setup(game):
    town=game.town
    land=town.land
    hero=game.hero
    pets=game.pets
    nav=game.nav
    life=game.life
    shop=game.book
    galley=game.galley
    life.fruits=weakref(self)
    for i in 6:
        var q=FALLS[i]
        var p=land.at(q.x,q.y)
        if not nav.navigable(p,.381): p=nav.snap(p)
        ends.append(p)
        var tree=town.green.trees[i>>1]
        var reach=p-tree.position
        reach.y=.0
        var branch=tree.position+reach.normalized()*1.023+Vector3.UP*(2.34+.29*(i%2))
        starts.append(branch)
        ages.append(5.)
        world.append(town.kit.make("Apricotgold",town,p+Vector3.UP*.123,i*1.5,1.69,37.))
    refresh()
func refresh():
    for j in 3:
        town.green.fruit[j].visible=not shop.picked[j] and not shop.fell(j)
    for i in 6:
        world[i].visible=shop.drop_at(i)
        if not shop.drop_at(i): ages[i]=5.
    for bag in town.sacks: bag.visible=not shop.milled
    returning=-1
    fetching=-1
    flash=.0
func hit(j):
    if not shop.shake(j): return false
    life.harvest(j)
    town.green.fruit[j].visible=false
    ages[2*j]=-.17
    ages[2*j+1]=-.36
    call_at=age+1.16
    return true
func nearest(j):
    var answer=-1
    var best=INF
    for k in [2*j,2*j+1]:
        if not shop.drop_at(k): continue
        var cost=hero.body.position.distance_squared_to(ends[k])
        if cost<best:
            best=cost
            answer=k
    return answer
func spot(i):
    return pets.cat.position if i==returning else ends[i]
func pickup(i,with_help=false,animate=true):
    if not shop.gather(i): return false
    helper=with_help
    if animate:
        var goal=hero.body.position+Vector3.UP*.87
        life.item("Apricotgold",world[i].position,goal,.38,.0,.316,1.42)
        life.fire(world[i].position,10,.52)
    world[i].visible=false
    flash=.52
    galley.refresh()
    if fetching==i or returning==i:
        fetching=-1
        returning=-1
        pets.avoid=false
        pets.route.clear()
        pets.checking=.0
        pets.delay=2.7
    return true
func tick(dt,walking):
    age+=dt
    flash=maxf(.0,flash-dt)
    var found=-1
    var player=hero.body.position
    var kitty=pets.cat.position
    for i in 6:
        if not shop.drop_at(i): continue
        var obj=world[i]
        ages[i]+=dt
        var t=ages[i]
        obj.visible=t>=.0
        if not obj.visible: continue
        if i==returning:
            obj.position=pets.face.to_global(Vector3(0.,-.083,.179))
            obj.rotation.x=.76
            if walking and (player.distance_to(kitty)<1.68 or waited>4.1):
                if pickup(i,true): found=i
                continue
            waited+=dt
            continue
        if t<.54:
            var k=t/.54
            obj.position=starts[i].lerp(ends[i]+Vector3.UP*.125,k*k)
            obj.rotation.z=t*8.1
            continue
        var wave=t-.54
        obj.position=ends[i]+Vector3.UP*(.123+.244*absf(sin(wave*11.3))*exp(-wave*3.4)+.023*sin(age*5.11+i))
        obj.rotation.z=4.31+.91*(1.-exp(-wave*3.))
        obj.rotation.y=age*.91+i
        var distance=player.distance_to(ends[i])
        if not walking or found!=-1: continue
        if distance<1.038:
            if pickup(i): found=i
        elif i==fetching:
            waited+=dt
            if kitty.distance_squared_to(ends[i])<.46:
                returning=i
                fetching=-1
                pets.avoid=false
                pets.checking=0.
                pets.trail(player)
                waited=.0
            elif waited>5.4 or distance>9.:
                fetching=-1
                pets.avoid=false
                call_at=age+2.5
        elif i%2==1 and age>call_at and distance<6.6 and pets.together and returning==-1 and fetching==-1:
            fetching=i
            pets.avoid=true
            waited=.0
            pets.trail(ends[i])
    return found
func lights(fx):
    for i in 6:
        if not shop.drop_at(i) or not world[i].visible: continue
        var p=world[i].position
        if fx.point.distance_squared_to(p)>225.: continue
        fx.mote(p,.47,Color("ffcb41"),.51)
        if ages[i]<1.: continue
        fx.mote(p+Vector3.UP*.246,.17,Color("ffeeb4"),.96,1.,sin(age*3.2)*.407)
