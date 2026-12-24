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
var pack
var nav
var life
var shop
var galley
var world=[]
var ends=[]
var starts=[]
var origins=[]
var fall_span=[]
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
    pack=game.pack
    life.fruits=weakref(self)
    for i in 6:
        var q=FALLS[i]
        var p=land.at(q.x,q.y)
        if not nav.navigable(p,.381): p=nav.snap(p)
        ends.append(p)
        var tree=town.green.trees[i>>1]
        var branch=tree.to_global(town.green.buds[i])
        starts.append(branch)
        origins.append(branch)
        fall_span.append(sqrt(maxf(.2,branch.y-.12-p.y)*2./11.7))
        ages.append(5.)
        world.append(town.kit.make("Apricotgold",town,p+Vector3.UP*.123,i*1.5,1.69,37.))
    refresh()
func refresh():
    for j in 3:
        town.green.fruit[j].visible=not shop.picked[j] and not shop.fell(j)
    for i in 6:
        world[i].visible=shop.drop_at(i)
        if not shop.drop_at(i): ages[i]=5.
        if ages[i]>=5.:
            world[i].position=ends[i]+Vector3.UP*.123
            world[i].scale=Vector3.ONE*1.69
    town.mill_lift.sack.visible=not shop.milled and shop.water
    returning=-1
    fetching=-1
    flash=.0
func hit(j):
    if not shop.shake(j): return false
    life.harvest(j)
    town.green.fruit[j].visible=false
    ages[2*j]=-.119
    ages[2*j+1]=-.296
    for i in [2*j,2*j+1]:
        world[i].rotation=Vector3(.0,1.5*i,.0)
        origins[i]=starts[i]
        world[i].position=origins[i]
        world[i].visible=true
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
        pack.stow(i,world[i].position,1.69)
        life.fire(world[i].position,10,.52)
    else:
        pack.stow(i,world[i].position,1.69,.49,.0 if with_help else .462)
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
        obj.visible=true
        if t<.0:
            origins[i]=town.green.trees[i>>1].to_global(town.green.buds[i])
            obj.position=origins[i]
            continue
        if i==returning:
            obj.position=pets.face.to_global(Vector3(0.,-.083,.179))
            obj.rotation.x=.76
            if walking and (player.distance_to(kitty)<1.68 or waited>4.1):
                if pickup(i,true): found=i
                continue
            waited+=dt
            continue
        if t<fall_span[i]:
            var k=t/fall_span[i]
            # Throw downwards under gravity. Most of the sideways motion
            # is set at release. Keep a little momentum for the roll.
            var at=origins[i].lerp(ends[i],.746*k)
            at.y=lerpf(origins[i].y,ends[i].y+.123,k*k)
            obj.position=at
            obj.rotation.z=k*3.77
            continue
        var wave=t-fall_span[i]
        var speed=1.-exp(-wave*7.8)
        var pos=origins[i].lerp(ends[i],.746+.254*speed)
        var lift=.267*absf(sin(wave*10.7))*exp(-wave*3.93)
        var squash=(1.-smoothstep(.0,.107,wave))*.143
        var surface=land.floor_y(pos.x,pos.z) if wave<.67 else ends[i].y
        pos.y=surface+.122+lift-.092*squash
        obj.position=pos
        obj.scale=Vector3(1.-squash,1.+squash*.45,1.+squash*.46)*1.69
        obj.rotation.z=3.77+1.449*speed
        obj.rotation.y=i*1.5+.28*speed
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
        var height=clampf((p.y-ends[i].y-.13)*.54,.0,1.)
        var width=.431+.277*height
        fx.contact(Vector3(p.x,land.floor_y(p.x,p.z),p.z),width,width,.0,.631*(1.-height))
        if ages[i]<1.: continue
        fx.mote(p+Vector3.UP*.246,.17,Color("ffeeb4"),.96,1.,sin(age*3.2)*.407)
