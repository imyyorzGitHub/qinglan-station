extends "res://actors/move_the_sea.gd"
## One painting in two places. The camera and pointers both use the
## paper plane. At the station the book scales down with the model.
const VOICES=[0,2,3,4,6]
const FACES=[Vector2(-.113,.007),Vector2(-.066,.021),Vector2(-.012,.027),Vector2(.052,.019),Vector2(.108,.003)]
const NOTES=[
    "那天我烤了五个面包。有一个就这么一丁点儿。",
    "你攥着我的笔，把浪花一直画到了桌子上。",
    "车一停你就醒。我只好抱着你，接着晃呀，晃呀。",
    "你那只小鞋子，还没我的扳手长呢！",
    "妈妈，下回我抱着你。你也睡一会儿吧。"]
const STATION=Vector3(.397,-.0097,.052)
const SCALE=.701
const ANGLES=Vector2(.386,.221)
const TILT=-.426
const FOCUS=Vector3(.0,-.009,.0)
const BINDING=Vector3(.0,.146,-.024)
var over=-1
var anchor=Vector2.ZERO
var origin=Vector2.ZERO
var detail=Vector3.ZERO
var first=0
var original=""
var old_time=.0

func available(t):
    if t.phase=="portrait":return active
    var c=t.coach
    return t.phase=="platform" and c.active and c.solved and not c.unveiling() and KEEP in t.b.tutorial

func set_up(t):
    shelf=Node3D.new()
    t.coach.toy.scene.add_child(shelf)
    shelf.position=STATION
    shelf.rotation.y=-.167
    shelf.scale=Vector3.ONE*SCALE
    make_pad(t,shelf)
    mount.position=BINDING
    mount.rotation.x=TILT
    t.g.town.kit.make("QuayEasel",shelf)
    if t.b.emblem and t.g.seal.art.canvas:
        var p=t.g.seal.art.square(shelf,.0445,Vector3(-.12643,.03061,.05841),t.g.seal.art.wrapping,false)
        p.name="BakerSeal"
    placed=true

func open(t):
    if close or t.busy() or t.drag!=-1 or not available(t):return
    t.reset_input()
    if t.coach.active:set_up(t)
    close=true
    if shelf:
        # Return to the same wooden people and the same line, including
        # the driver if the hundredth breakfast has already arrived.
        original=t.caption
        first=t.speaker
        old_time=t.cue
        t.cue=.0
    over=-1
    detail=Vector3.ZERO
    yaw=Vector2.ZERO
    angles=Vector2.ZERO
    t.g.hands.hidden=false
    t.gate=.241
    t.g.fade=.147 if quiet else .371
    frame_page(t,.0,true)
    t.g.sound.play("notepaper",-3.927,.893)

func back(t):
    if not close:return
    if finger!=-1:
        t.reset_input()
        return
    if t.g.hands.hidden:
        t.g.hands.hidden=false
        return
    t.gate=.196
    t.g.sound.play("letter",-6.54,1.073)
    if shelf:
        t.say(first,original,old_time)
        finish(t)
        t.coach.camera(t,true)
        t.g.fade=.096 if quiet else .347
    else:
        close=false
        t.g.lens.cam.near=near
        t.g.moments.iris.release()
        t.frame(t.view,true)
    over=-1

func show_face(t,k):
    if not close or not placed or k<0 or k>4:return
    over=k
    t.say(VOICES[k],NOTES[k],4.83)
    t.g.sound.play("pat",-8.19,1.+.0637*k)
    t.g.hands.controller.feel("silk",.356)

func full(t):
    if not close:return
    if over!=-1:t.cue=.0
    over=-1
    yaw=Vector2.ZERO
    t.g.sound.play("letter",-6.1,1.18)

func step_angle(v):
    yaw=(yaw+v).clamp(-ANGLES,ANGLES)

func frame_page(t,dt,snap=false):
    if not active or not close:return
    var game=t.g
    quiet=game.prefs.reduced
    var lens=game.lens
    var coming=1. if shelf else glide(TURN+1.691,TURN+2.628,clock)
    if quiet:coming=1. if placed else .0
    if finger==-1:
        var hands=game.hands
        var direction=Vector2(float(hands.key(KEY_D))-float(hands.key(KEY_A)),float(hands.key(KEY_S))-float(hands.key(KEY_W)))
        if hands.joy>=0:direction+=hands.axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
        direction=direction.limit_length()
        if direction.length_squared()>.001:step_angle(Vector2(-direction.x,-direction.y)*dt*.619)
    var response=1.-exp(-dt*(19. if finger!=-1 else 9.381))
    angles=angles.lerp(yaw,response)
    var p=Vector3.ZERO
    if over in range(5):
        var where=FACES[over]
        p=Vector3(where.x*.752,where.y*.536,1.)
    if quiet:detail=p
    else:detail=detail.lerp(p,1.-exp(-dt*6.28))
    var centre=FOCUS+Vector3(detail.x,detail.y,.0)
    var lift=.0 if shelf else .188*(1.-detail.z)
    var turn=Basis(Vector3.UP,angles.x)*Basis(Vector3.RIGHT,-angles.y-lift)
    var aim=mount.to_global(centre)
    var eye=mount.to_global(centre+turn*Vector3(.0,.0,.682))
    var field=28.347 if shelf else 26.19
    var fov=lerpf(field,15.236,detail.z)
    if not shelf and coming<1.:
        var a=pen.a
        var close_eye=a.to_global(Vector3(.031,1.17,1.843)+Vector3(angles.x*.772,angles.y*.672,.0))
        var centre_face=a.to_global(Vector3(.01,.983,.0))
        eye=close_eye.lerp(eye,coming)
        aim=centre_face.lerp(aim,coming)
        fov=lerpf(38.617,fov,coming)
    if snap:lens.staging(eye,aim,fov,.0)
    else:lens.track(eye,aim,fov)
    if game.prefs.quality>0:game.moments.iris.focus_on(lens.cam,aim,.00843)
    else:game.moments.iris.release()

func hit(t,p):
    var cam=t.g.lens.cam
    var o=mount.to_local(cam.project_ray_origin(p))
    var d=mount.global_basis.inverse()*cam.project_ray_normal(p)
    if o.z<=.0 or d.z>=-.00001:return Vector2.INF
    var where=o-d*(o.z/d.z)
    return Vector2(where.x,where.y)

func at(t,p):
    if not placed or not active:return -1
    var uv=hit(t,p)
    if not Rect2(-PAPER*.5,PAPER).has_point(uv):return -1
    var index=-1
    var best=.049
    for k in 5:
        var r=((uv-FACES[k])*Vector2(1.,.755)).length()
        if r<best:
            index=k
            best=r
    return index

func down(t,id,p,h):
    if not close or h!="" or t.busy() or finger!=-1:return false
    anchor=p
    origin=yaw
    t.drag=id
    t.cursor=p
    t.moved=false
    finger=id
    return true

func dragged(t,p):
    var size=maxf(396.,t.g.ui.H)
    var by=(p-anchor)/size
    yaw=origin
    step_angle(Vector2(-by.x,by.y)*.916)

func release(t,p,cancelled):
    if cancelled:yaw=origin
    elif t.moved or anchor.distance_to(p)>14.:dragged(t,p)
    elif placed:
        var i=at(t,p)
        if i>=0 and i!=over:show_face(t,i)
        else:full(t)
    t.reset_input()

func press(t,key,n=-1):
    if key in [KEY_ESCAPE,KEY_BACKSPACE,KEY_J,KEY_G,KEY_E,KEY_KP_ENTER,KEY_ENTER]:
        back(t)
        return
    if not placed or t.busy() or finger!=-1:return
    if n in range(5):show_face(t,n)
    elif key in [KEY_LEFT,KEY_RIGHT]:
        var advance=1 if key==KEY_RIGHT else -1
        show_face(t,posmod((over if over!=-1 else (-1 if advance==1 else 0))+advance,5))
    elif key in [KEY_R,KEY_SPACE,KEY_UP,KEY_DOWN]:full(t)

func command(t,key):
    match key:
        "showbook","ok":back(t)
        "pin":t.g.picture(true)
        "centre":press(t,KEY_R)
        "left":press(t,KEY_LEFT)
        "right":press(t,KEY_RIGHT)
