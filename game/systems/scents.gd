extends RefCounted
## The kitten knows places, not menu commands. A walk may end at a
## shell, an updraft, a neighbour or something the player built.
## Only actual discoveries are saved by the activities themselves.
var g
var visited=[]
var scents=[]
var origin=Vector3.ZERO

func offer(key,point,name,thought,rank=1.,icon="star"):
    var d=origin.distance_to(point)
    if d<2.41:return
    var score=rank*4.37-minf(d,38.)*.31
    if key in visited: score-=24.-visited.find(key)*1.361
    scents.append({"key":key,"point":point,"name":name,"clue":thought,"score":score,"d":d,"icon":icon})

func gather():
    var b=g.book
    var q=g.quest
    origin=g.hero.body.position
    scents.clear()
    var wanted=b.short_by()>0 and b.short_by()>b.earned
    var shells=g.yard.shells
    for i in shells.size():
        if not shells[i].visible:continue
        var key="shell"+str(i)
        var rank=6.36 if wanted else 3.361 if not b.delivered else 1.911 if not b.shell_bits else .703
        if "shell" in visited and not wanted:rank-=1.571
        offer(key,q.point(key),"陶贝","麦粒听见海浪下的小铃声了。",rank,"shell")
    if not b.delivered:return
    if g.hero.can_fly and not g.rain.together():
        for i in 3:
            var open=not (i+5) in b.letters
            if open:
                var words=["风车上面，飘着一封红信。","灯塔在眨眼，蓝信在风里。","一封黄信，比杏树还高。"]
                offer("air"+str(i),g.air.source(i),"风里的信",words[i],3.74 if not b.wind_mail() else 2.317,"wind")
    if b.water:
        for i in 3:
            if b.picked[i]:continue
            var key="apricot"+str(i)
            offer(key,q.goal_spot(key),"落下的杏" if b.fell(i) else "金杏","跳起来撞一下树干，麦粒也会帮忙捡。" if not b.fell(i) else "草叶上挂着一点甜味。",2.429,"fruit")
    if not b.rang or b.home:
        offer("tower",q.point("tower"),"风车坡","从这里撑开伞，能飞到谁家屋顶呢？",.641,"wind")
        offer("light",q.point("light"),"灯塔岬","两排小爪印，一直走到海边的灯下。",.687,"sun")
    if b.neighbours<3 and g.cove.available():
        offer("tide",q.point("tide"),"会走路的螺壳","好几双小眼睛，正偷偷看着你。",3.397 if b.wind_mail() or b.home else 2.116,"tenant")
    if g.fairs.open_today():
        offer("fair",q.point("fair"),g.fairs.label(),g.fairs.invitation(),4.27,"star")
    if g.courier.offered() and g.courier.live() and not g.courier.active():
        offer("courier",q.point("courier"),"小小帮手","听，谁在喊你一起去取货？",4.2,"star")
    if g.voyage.useful():
        offer("sail",q.point("sail"),"妈妈的小船","船长正在甲板上等你。",4.49 if b.shipments==0 else 2.119,"wind")
    if b.home:
        offer("counter",q.point("counter"),"装扮店面","麦粒想看看小店换上新颜色的样子。",1.63,"bell")
        if b.day>=2:
            var n=3.634 if b.rides==0 and (b.wind_car or b.tender>=8) else 1.648
            offer("platform1",q.point("platform1"),"风车坡站","车铃响起时，冲港口挥挥手吧。" if b.wind_car else "旧电车就差一片风叶。料钱八枚贝币。",n,"bell")
    for i in b.purchases.size():
        var type=int(b.purchases[i][0])
        if type in [0,4,6,7]:
            var key="gift"+str(i)
            var words={0:"不妨坐一会儿，有小鸟会来吃面包屑。",4:"看看有没有写给你的信。",6:"外婆的花桌布，妈妈的旧茶杯。",7:"带一朵花来，蜜蜂也会记住这里。"}
            offer(key,q.point(key),b.NAMES[type],words[type],2.311 if type!=4 else 2.021,"garden")
        elif type in [1,2,3] and g.bees.can_water(i):
            var key="gift"+str(i)
            offer(key,q.point(key),"蜜蜂花园","花有点儿渴了。",2.318,"garden")

func choose(start,limit=INF):
    gather()
    scents.sort_custom(func(a,b):return a.score>b.score)
    for item in scents:
        if item.d>limit:continue
        if limit<INF and (item.key in visited or item.score<.0):continue
        var p=g.nav.snap(item.point)
        if p.distance_to(item.point)>1.09:continue
        var route=g.nav.route(start,p)
        if route.is_empty() or route[-1].distance_to(p)>1.18:continue
        # Reach in from a shoulder of the path. Leave the shell itself,
        # or the centre of the updraft, clear for the human half of the walk.
        var line=item.point-origin
        line.y=.0
        var stand=Vector3.INF
        for turn in [-1.353,1.353,-1.912,1.912,-.837,.837,.0]:
            var spot=item.point+line.normalized().rotated(Vector3.UP,turn)*.773
            spot=g.land.at(spot.x,spot.z)
            if not g.nav.navigable(spot,.261) or absf(spot.y-p.y)>.256:continue
            var path=g.nav.route(start,spot)
            if not path or path[-1].distance_to(spot)>.349:continue
            stand=spot
            break
        if not stand.is_finite():continue
        item.target=p
        item.stand=stand
        return item
    return {}

func recall(key):
    if key in visited:visited.erase(key)
    visited.push_front(key)
    if key.begins_with("shell") and "shell" not in visited:visited.push_front("shell")
    if visited.size()>15:visited.resize(15)
