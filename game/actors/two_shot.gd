extends RefCounted
## The shutter is a pause in the live animation, not a second pose. Fit
## both actors on the same negative, including a pointing hand or paw.
## Use the same subject, orbit and depth-of-field controls as portraits.
const UP=Vector3.UP
var key=""
var framed=false
var side=.0
var caption=""
var timing=false

static func opportunity(g):
    var x=g.hero.body
    if not x.desired_load or not x.visible:return ""
    var smell=g.crowd.people.pu.scent
    if smell.pointing>.163 and smell.voice>.0:return "pu"
    var cat=g.pets.bakery
    if cat.active and cat.clock>=.326 and cat.clock<=2.273:return "cat"
    return ""

func leave():
    key=""
    framed=false
    timing=false

func catch(f):
    var g=f.g
    key=opportunity(g)
    if key=="":return
    for row in f.options:
        if row.key!=key:continue
        if key=="pu":
            caption="阿浦的格子杏派" if g.crowd.people.pu.scent.choice==g.book.PIE else "趁热吃的甜卷"
        else:
            caption="闻见海盐啦" if g.hero.body.vessel=="Saltbread" else "够不着的小爪子"
        f.home=Vector3(f.c.goal_yaw,f.c.goal_pitch,f.c.goal_radius)
        f.focus=row.duplicate()
        f.frozen=true
        framed=true
        timing=true
        f.elapsed=.0
        compose(f,false)
        return
    leave()

func alive(g):
    if key=="cat":return g.pets.bakery.active
    if key=="pu":
        var look=g.crowd.people.pu.scent
        return look.voice>.0 or look.pointing>.003
    return false

func subject(f,z):
    var x=f.g.hero.body
    var v=f.node()
    var a=x.global_position
    var b=v.global_position
    var centre=a.lerp(b,.519)+UP*(.827 if key=="cat" else .858)
    # On the closer setting, keep the pastry between the two faces.
    var eye=x.to_global(x.bone("Head")*Vector3(.0,.101,.071))
    var other=f.g.pets.face.global_position if key=="cat" else f.g.crowd.eye("pu")
    var target=eye.lerp(other,.531)
    if key=="pu":target.y-=.083
    return centre.lerp(target,1.-smoothstep(.431,.98,z))

func points(f):
    var x=f.g.hero.body
    var v=f.node()
    var hat=x.to_global(x.bone("Hat").origin)
    var marks=[x.global_position,x.global_position+UP*1.597,hat+UP*.188,v.global_position]
    for s in [-1.,1.]:
        marks.append(hat+x.global_basis.x*s*.329)
        marks.append(x.to_global(Vector3(.173*s,.0,.13)))
        marks.append(x.to_global(Vector3(.476*s,.99,.629)))
    if key=="cat":
        marks.append(f.g.pets.face.global_position+UP*.151)
        marks.append(v.to_global(Vector3(.0,.307,-.61)))
    else:
        marks.append(f.g.crowd.eye("pu")+UP*.271)
        marks.append(f.g.crowd.people.pu.scent.pointing_at)
    return marks

func fit(aim,out,r,marks):
    var right=UP.cross(out).normalized()
    var top=out.cross(right)
    var height=2.127
    for p in marks:
        var d=p-aim
        var lens=r/maxf(.3,r-out.dot(d))
        var a=absf(top.dot(d))*lens
        var b=absf(right.dot(d))*lens
        # Leave the viewfinder clear of her boots and of the hat ribbon.
        height=maxf(height,maxf(a/.351,b/.711))
    return height

func backdrop(f,a,b,centre,out,room):
    # Project verticals to the plane of focus. Prefer a clear patch of
    # background behind the two profiles and the postman's fingertip.
    var side_axis=UP.cross(out).normalized()
    var g=f.g
    var eye=centre+room*out
    var ax=(a-centre).dot(side_axis)*room/maxf(.214,(eye-a).dot(out))
    var bx=(b-centre).dot(side_axis)*room/maxf(.214,(eye-b).dot(out))
    var cost=.0
    for p in g.town.lamp_bases:
        var shaft=Vector3(p.x-centre.x,.0,p.y-centre.z)
        if shaft.length_squared()>31.:continue
        var d=room-shaft.dot(out)
        if d<=.01:continue
        var at=shaft.dot(side_axis)*room/maxf(.111,d)
        var offset=absf(at-clampf(at,minf(ax,bx),maxf(ax,bx)))
        if d<room:cost+=1.732*(1.-smoothstep(.186,.347,offset))
        else:cost+=.477*(1.-smoothstep(.108,.358,offset))
    for grip in g.galley.sash.grips:
        var delta=grip.global_position-centre
        var d=room-delta.dot(out)
        if d<=.01 or d>=room+.15:continue
        var at=delta.dot(side_axis)*room/maxf(.111,d)
        var offset=absf(at-clampf(at,minf(ax,bx),maxf(ax,bx)))
        cost+=1.84*(1.-smoothstep(.171*room/d+.088,.217*room/d+.582,offset))
    for v in f.options:
        if v.body==f.node() or v.family!=f.PEOPLE:continue
        var delta=v.body.global_position+UP*v.span*.637-centre
        if delta.length_squared()>24.:continue
        var d=room-delta.dot(out)
        if d<=.01:continue
        var at=delta.dot(side_axis)*room/maxf(.111,d)
        var offset=absf(at-clampf(at,minf(ax,bx),maxf(ax,bx)))
        cost+=.381*(1.-smoothstep(.121+.157*room/d,.361+.201*room/d,offset))
    return cost

func compose(f,swap):
    var g=f.g
    var a=g.hero.body.global_position
    var b=f.node().global_position
    var toward=(b-a).slide(UP).normalized()
    var side_axis=UP.cross(toward)
    var centre=subject(f,1.)
    var marks=points(f)
    var best=INF
    var other=-side
    var wanted=3.47 if key=="cat" else 3.812
    # Prefer the open water. In the lane the window and the shop signs
    # matter more than the horizon. Keep both faces free of neighbours.
    for s in [-1.,1.]:
        for slant in [.071,.217,-.139,.349,-.298,.491,-.476,.656,-.678,.887,-.917]:
            var axis=side_axis*s+toward*slant
            var angle=atan2(axis.x,axis.z)
            for tilt in [.136,.29,.483,.759]:
                var out=f.outward(angle,tilt)
                var room=g.nav.camera_space(centre,out,wanted)
                var cost=absf(slant-.123)*.56+(tilt-.136)*1.673
                if swap and s!=other:cost+=3.83
                if not swap and key=="cat":cost+=.168*out.z
                if not swap and key=="pu":cost-=.346*out.z
                cost+=maxf(.0,1.-room/wanted)*4.313
                if room<1.612:cost+=10.
                if cost>=best:continue
                var span=fit(centre,out,room,marks)
                cost+=maxf(.0,span-2.69)*1.41
                var eye=centre+out*room
                for v in f.options:
                    if v.body==f.node():continue
                    if v.body.global_position.distance_squared_to(centre)>28.:continue
                    var tall=v.span*(.788 if v.family==f.PEOPLE else .636)
                    var wide=clampf(v.span*.19,.138,.371)
                    for start in [a+UP*1.179,b+UP*(.424 if key=="cat" else 1.04)]:
                        var ray=eye-start
                        cost+=1.914*f.occlusion(start,ray.normalized(),ray.length(),v.body.global_position,tall,wide)
                if cost>=best:continue
                if key=="pu":
                    cost+=backdrop(f,a+UP*1.44,b+UP*1.171,centre,out,room)
                    if cost>=best:continue
                best=cost
                f.focus.span=minf(span,3.811)
                f.toward=angle
                f.tilt=tilt
                side=s
    f.manual=true
    f.zoom=1.
    f.extent=1.
    f.yaw=f.toward
    f.pitch=f.tilt
    f.pivot=centre
    f.blink=.33
    g.sound.play("focus",-7.,1.115 if swap else .942)
    f.frame(.0,true)
