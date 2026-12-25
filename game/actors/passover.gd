extends RefCounted
## A baked pastry keeps its identity as it moves from plate to wax
## paper to the pair of hands walking away across the square.
const Arm=preload("res://actors/cradle.gd")
const Book=preload("res://systems/bakery.gd")
var resident
var buyer
var paper
var gift
var clip
var gift_yaw=.0
var leaves=[]
var pastry
var thanks
var start
var origin
var start_size
var age=.0
var model=""
var hold_size=1.
var caught=false
var error=.0
var samples=0
var hold_at=.0
var in_reach=true
var offer=Vector3.ZERO
var give_yaw=.0
var take_yaw=.0
var turn=.0
static func destination(a,b):
    var v=a.position.lerp(b.position,.5+.365*(1.-b.scale.x))
    v.z-=.137
    v.y+=.961+.621*(b.scale.x-1.)
    return v
func assign(crowd,p,kind,source,item):
    resident=p
    buyer=p.actor
    origin=source
    model=Book.MODELS[kind]
    var girl=crowd.hero.body
    var kit=crowd.town.kit
    thanks=kit.make("Heart",crowd.town,crowd.eye(p.name),PI,.016)
    paper=kit.make("Doily")
    for i in 4:
        var angle=i*PI*.5
        leaves.append(kit.make("Folds"+str(crowd.CUSTOMERS.find(p.name)),paper,
            Vector3(0,.0,.116).rotated(Vector3.UP,angle),angle))
        if crowd.printing:crowd.printing.wrap(leaves[-1],p.name,i)
    hold_size=(.864 if kind==Book.PIE else .931)/buyer.scale.x
    paper.set_meta("model",model)
    paper.scale=Vector3.ONE*hold_size
    buyer.carry_object(paper)
    pastry=item
    start=destination(girl,buyer)
    var d=buyer.position-girl.position
    give_yaw=atan2(d.x,d.z)
    take_yaw=give_yaw+PI
    if is_instance_valid(pastry):
        start_size=pastry.global_basis.get_scale().x
        if pastry.has_node("Trimming"):
            turn=wrapf(pastry.global_rotation.y-take_yaw,-PI,PI)
        pastry.reparent(paper)
        gift=pastry.get_node_or_null("Ship")
        if is_instance_valid(gift):
            gift_yaw=wrapf(gift.global_rotation.y-take_yaw,-PI,PI)
            clip=kit.make("Keelclip",gift)
    else:
        pastry=kit.make(model,paper)
        start_size=1.27
    pastry.scale=Vector3.ONE
    pastry.rotation=Vector3.ZERO
    if source==null:origin=start
    if girl.position.distance_squared_to(buyer.position)>.986:in_reach=false
    offer=start-Vector3(.146,.081,.0)
    pose(crowd,.0)
func match_hand(who,point,yaw,amount,back):
    var aim=who.global_basis.orthonormalized().inverse()*Basis(Vector3.UP,yaw)
    var t=Transform3D(aim,who.to_local(point))
    var size=hold_size*buyer.scale.x/who.scale.x
    Arm.put(who,t,model,size,amount,back)
    if amount>.995:
        for s in [-1.,1.]:
            var palm=who.bone("HandL" if s>.0 else "HandR")
            var finger=palm*Vector3(-.022*s,-.046,.009)
            var placed=t*(Vector3(.041*s,-.007 if model=="Roll" else .002,-.012+back)*size)
            var missed=placed.distance_to(finger)*who.scale.x
            error=maxf(error,missed)
            samples+=1
func pose(crowd,dt):
    age+=dt
    var girl=crowd.hero.body
    var u=smoothstep(.056,.335,age)
    var clamp_to=smoothstep(.027,.179,age)
    var v=smoothstep(.493,.903,age)
    if is_instance_valid(paper) and age<=1.14 and buyer.carry==paper:
        var hand=buyer.item_spot
        var shared=start+Vector3.UP*(.031*sin(smoothstep(.24,.61,age)*PI))
        var join=offer.lerp(shared,u)
        var outgoing=smoothstep(.015,.226,age)*(1.-smoothstep(.489,.79,age))
        var incoming=smoothstep(.081,.303,age)
        var aim=Basis(Vector3.UP,take_yaw)
        var soft=hand.global_basis.orthonormalized()
        var arriving=join.lerp(hand.global_position,v)
        var bearing=aim.slerp(soft,v)
        var size=hold_size*buyer.scale.x
        paper.global_transform=Transform3D(bearing.scaled(Vector3.ONE*size*maxf(.01,clamp_to)),arriving)
        var snatch=smoothstep(.0,.288,age)
        var arc=origin.lerp(arriving+Vector3.UP*.003,snatch)
        arc.y+=.126*sin(PI*snatch)
        var ease=turn*(1.-smoothstep(.034,.403,age))
        var oriented=bearing*Basis(Vector3.UP,ease)
        pastry.global_transform=Transform3D(oriented.scaled(Vector3.ONE*lerpf(start_size,size,snatch)),arc)
        if is_instance_valid(gift):
            var place=smoothstep(.0,.379,age)
            var hop=sin(PI*place)
            gift.rotation.y=lerp_angle(gift_yaw,-PI*.5,place)-ease
            gift.position=gift.basis*Vector3(.0,lerpf(.012,.046,place)+.049*hop,.128+.027*hop)
            clip.scale=Vector3.ONE*maxf(.0001,smoothstep(.126,.278,age))
        for i in 4:
            leaves[i].rotation.x=.269+1.117*(1.-smoothstep(.117,.438,age-.041*(i%2)))
        if in_reach and age<.82 and girl.gesture=="sale":
            match_hand(girl,join,give_yaw,outgoing,-.041)
            if outgoing>.991 and incoming>.991:hold_at+=dt
        var toward=lerp_angle(take_yaw,buyer.rotation.y,v)
        match_hand(buyer,arriving,toward,incoming*(1.-v),-.041)
        if age<.67:
            buyer.target=join
            crowd.hero.focus=join if girl.gesture=="sale" else crowd.hero.focus
        if age>=.908 and not caught:
            pastry.position=Vector3(.0,.003,.0)
            pastry.rotation=Vector3.ZERO
            pastry.scale=Vector3.ONE
            paper.position=Vector3.ZERO
            paper.rotation=Vector3.ZERO
            paper.scale=Vector3.ONE*hold_size
            caught=true
    var head=crowd.eye(resident.name)
    thanks.position=head+Vector3(.294,lerpf(.137,.656,minf(1.,age*.813)),.0)
    var love=smoothstep(.372,.636,age)*(1.-smoothstep(.816,1.264,age))
    thanks.scale=Vector3.ONE*maxf(.001,love*.836)
    thanks.rotation.z=.29*sin(age*6.3)
    if age>1.31:
        thanks.free()
        return true
    return false
