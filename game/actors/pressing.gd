extends RefCounted
## Contact poses for the stamp and the bamboo brush. A knuckle rolls
## open first at the index finger and last at the little finger.
const HANDS=preload("res://assets/props/presshands.glb")
const ROOTS=[
    Vector3(-2.36,.52,13.32),Vector3(-.79,.696,13.317),
    Vector3(.78,.51,13.177),Vector3(2.051,.287,13.167),
    Vector3(-.18,-4.461,13.651)]
const TOUCH=1.163
const END=2.017
const REST=1.277
const RACK=1.711
var hand:Node3D
var pen:Node3D
var digits=[]
var turn=.0
var down_time=.0
var outgoing=.0
var last=Vector3.ZERO
func build(a,desk):
    if hand:return
    a.kit.read(HANDS)
    hand=a.prop("BlockPalm",Vector3.ZERO,.0,1.,desk)
    pen=a.prop("ScriptPalm",Vector3.ZERO,.0,1.,desk)
    for i in 5:
        var p=ROOTS[i]
        var f=a.prop("StampGrip"+str(i),Vector3(p.x,p.z,-p.y)*.01,.0,1.,hand)
        digits.append(f)
    for part in digits+[hand,pen]:
        part.get_node("Frame").material_override=a.pigment("Handcraft")
    rest()
func rest():
    if not hand:return
    hand.hide()
    pen.hide()
    down_time=.0
    outgoing=.0
func write(brush,where,dt,lite):
    # The tip stays exactly on the moving pen stroke. Adjust only the
    # wrist's pronation when changing direction at the end of a line.
    outgoing=.0
    pen.visible=not lite
    var move=where-last
    last=where
    var spin=clampf(-move.x*1.73+move.z*2.16,-.198,.198)
    if down_time<=.0:turn=.0
    turn=lerpf(turn,spin,1.-exp(-dt*8.31))
    down_time+=dt
    var tilt=-.349+.041*sin(down_time*6.73)
    pen.position=where
    pen.rotation=Vector3(.0,turn+.12*where.x,.0)
    brush.position=where
    brush.basis=pen.basis*Basis(Vector3.RIGHT,.417)*Basis(Vector3.BACK,tilt)
func return_pen(art,dt):
    # Let the tip finish its upstroke before it leaves the sheet. Keep
    # the hand hovering near the page for a short second stroke.
    outgoing+=dt
    var lift=smoothstep(.0,.171,outgoing)
    var travel=smoothstep(.37,.793,outgoing)
    var leave=smoothstep(.716,.926,outgoing)
    var where=last.lerp(art.PEN,travel)
    where.y+=.031*lift*(1.-travel)+.093*sin(travel*PI)
    pen.position=where+Vector3(.203,.116,.293)*leave
    pen.rotation=Vector3(.097*travel,turn+.12*last.x,-.431*travel)
    var brush=art.brush
    brush.position=where
    var tilt=-.349+.041*sin(down_time*6.73)
    var basis=Basis(Vector3.UP,turn+.12*last.x)*Basis(Vector3.RIGHT,.417)*Basis(Vector3.BACK,tilt)
    brush.basis=basis.slerp(Basis(Vector3.BACK,-PI*.5),travel)
    art.shade(where+Vector3.UP*.059,.67*(1.-travel))
    return outgoing<.927
func raised(block,t,rest_pos,pad,impression,lite):
    # Lift before crossing a row of blocks. A finger picks the handle
    # up from its upper rim. The press is nearly vertical on the way down.
    var enter=smoothstep(.0,.296,t)
    var lift=smoothstep(.278,.746,t)
    var shift=smoothstep(.789,TOUCH,t)
    var back=smoothstep(REST,RACK,t)
    var leave=smoothstep(1.739,END,t)
    var point=rest_pos.lerp(pad,lift).lerp(impression,shift).lerp(rest_pos,back)
    var bend=sin(lift*PI)+sin(shift*PI)+sin(back*PI)
    point.y+=.127*bend
    point.z+=.055*sin(lift*PI)+.043*sin(back*PI)
    point.z-=.011*sin(shift*PI)
    var to_pad=lift-shift
    var to_sheet=shift-back
    var twist=wrapf(-block[3]*TAU/24.,-PI,PI)
    var orientation=Vector3(.077*sin(TAU*shift),twist*to_sheet+.078*sin(lift*PI),.057*sin(TAU*back))
    if not lite:
        hand.show()
        var lean=.061+.166*point.x+.032*point.z
        var away=1.-enter+leave
        var contact=smoothstep(.211,.295,t)-smoothstep(1.721,1.83,t)
        var retract=Vector3(.147-point.x*.314,.186,.662-point.z*.7)
        hand.position=point+retract*away+Vector3.UP*.118*sin(away*PI)
        # Roll over the axis without rotating the wrist with the die.
        hand.rotation=Vector3(.092*(1.-contact)+.076*bend,lean+.051*sin(shift*PI)-.243*to_pad,-.081*sin(lift*PI))
        for i in 5:
            var delay=.012*float(i)
            var grip=smoothstep(.16+delay,.283+delay,t)-smoothstep(1.703+delay,1.839+delay,t)
            var relax=1.-grip
            digits[i].rotation=Vector3(.57*relax,.0,.097*(1.42-i)*relax) if i!=4 else Vector3(-.242*relax,.28*relax,-.169*relax)
    return Transform3D(Basis.from_euler(orientation),point)
