extends Node3D
## The black-tailed gull on the bakery route. One rig handles walking,
## launch, gliding, braking and landing. The flight feathers slide over
## one another during an upstroke and overlap in a stack when folded.
const SCENE=preload("res://assets/actors/umineko.glb")
var sk:Skeleton3D
var idx={}
var home={}
var pens=[]
var fan=[]
var age=.0
var wave=.0
var ankle=.0
var spread=.0
var effort=.0
var brace=.0
var air=.0
var turn=.0
var incline=.0
var crouch=.0
var wind=.0
var feet=.0
var gazing=Vector2.ZERO
var laugh=.0
var blink=.0
var wingbeat=3.26
var left_tip=Vector3.ZERO
var right_tip=Vector3.ZERO
var body_pos=Vector3.ZERO
func hatch(g):
    name="Buoy"
    var model=SCENE.instantiate()
    add_child(model)
    sk=model.find_child("*Skeleton*",true,false)
    var feather=g.town.kit.paint("Pennon")
    if not feather.next_pass and not g.town.kit.software:
        var edge=ShaderMaterial.new()
        edge.shader=preload("res://shaders/outline.gdshader")
        edge.set_shader_parameter("width",1.012)
        edge.set_shader_parameter("color",Vector3(.161,.163,.227))
        feather.next_pass=edge
    for piece in model.find_children("*","MeshInstance3D",true,false):
        piece.material_override=feather
        piece.extra_cull_margin=1.37
    for j in sk.get_bone_count():
        var key=String(sk.get_bone_name(j))
        idx[key]=j
        home[key]=sk.get_bone_rest(j).origin
    for s in [1.,-1.]:
        var side="L" if s>.0 else "R"
        var spread_wing=[]
        for i in 20:
            var bone="Pen"+side+str(i)
            var u=minf(1.,i/10.)
            var k=maxf(.0,(i-10)/9.)
            var origin:Vector3=home[bone]
            var head=Vector3(s*(.048+.031*sin(1.581*u)+.002*k),.061-.042*u+.006*k,.054-.043*u-.041*k)
            var quill_angle=s*(.064+.399*u*u+.823*k)
            var at_rest=Basis(Vector3.UP,s*(.043+.122*u+.088*k))*Basis(Vector3.RIGHT,-.034+.043*u+.071*k)
            at_rest*=Basis(Vector3.BACK,-s*(.537+.541*u-.326*k))*Basis(Vector3.UP,quill_angle)
            spread_wing.append([idx[bone],origin,head,at_rest.get_rotation_quaternion(),u,k])
        pens.append(spread_wing)
    for j in 11:fan.append(idx["Stern"+str(j)])
    pose(.0)
func joint(k):
    return sk.get_bone_global_pose(idx[k])
func angle(key,x,y=.0,z=.0):
    sk.set_bone_pose_rotation(idx[key],Quaternion.from_euler(Vector3(x,y,z)))
func wing(side,s):
    var shoulder=Vector3(.0447*s,.0276,.041)
    var elbow=Vector3(.1622*s,.043,-.003)
    var wrist=Vector3(.312*s,.042,.05)
    var sway=turn*s
    # Stronger gusts flex the elbow and increase camber. The wrist lags
    # the shoulder, then the outer primaries twist free on the upstroke.
    var power=sin(wave)
    var flex=sin(wave-.652)
    var curl=sin(wave-.971)
    var recovery=cos(wave)
    var fore_angle=.104+.201*wind+.076*sway+.131*brace+effort*(power*.784+.068)
    var mid_angle=.066+.072*wind+.187*brace+effort*(flex*.394-.114)
    var wrist_angle=-.206-.414*wind+.127*sway+effort*(curl*.463-.136*recovery)
    var humerus=Basis(Vector3.BACK,s*fore_angle)
    var fore=humerus*Basis(Vector3.BACK,s*mid_angle)
    var hand=fore*Basis(Vector3.BACK,s*wrist_angle)
    var root_at=shoulder+humerus*(elbow-shoulder)
    var end_at=root_at+fore*(wrist-elbow)
    var fold=1.-smoothstep(.0,.883,spread)
    for row in pens[side]:
        var key:int=row[0]
        var o:Vector3=row[1]
        var head:Vector3=row[2]
        var u:float=row[4]
        var k:float=row[5]
        var pos:Vector3
        var basis:Basis
        if u<.47:
            pos=shoulder+humerus*(o-shoulder)
            basis=humerus
        elif k<=.0:
            pos=root_at+fore*(o-elbow)
            basis=fore
        else:
            pos=end_at+hand*(o-wrist)
            basis=hand
        var late=(1.-cos(k*PI))*.5
        var sweep=effort*(.064*power+maxf(.0,recovery)*.181)-brace*.197+.123*wind-.173*sway
        var tilt=brace*.623-.049+.12*wind+effort*(.16-.35*recovery)
        var open=smoothstep(k*.127,.713+u*.167+k*.119,spread)
        if open<1.:
            # Pass over the side of the breast, never through the keel.
            var free=sin(open*PI)
            pos=head.lerp(pos,open)+Vector3(s*.022,.017,-.011)*free
        sk.set_bone_pose_position(key,pos)
        var yaw=s*(sweep*(.31+.34*u+.42*k)+.032*late)
        basis*=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-tilt*(.432+u*.268+late*.311))
        var folded:Quaternion=row[3]
        sk.set_bone_pose_rotation(key,folded.slerp(basis.get_rotation_quaternion(),open))
        var shaft=lerpf(.792+.112*u+.057*k,1.,open)
        sk.set_bone_pose_scale(key,Vector3(shaft,lerpf(.851,1.,open),shaft))
    angle("Root"+("L" if side==0 else "R"),-.012*fold,.0,s*(fore_angle*.62-.091)*(1.-fold))
    var tip=end_at+hand*Vector3(s*.328,-.011,-.112)
    if side==0:left_tip=tip
    else:right_tip=tip
func pose(dt):
    age+=dt
    wave=wrapf(wave+dt*TAU*wingbeat,-PI,PI)
    ankle=wrapf(ankle+dt*feet*22.23,-PI,PI)
    var breath=sin(age*2.931)+sin(age*2.187)*.32
    var walking=smoothstep(.0,.914,feet)*(1.-air)
    var raise_head=sin(age*4.846)*.044
    var bob=.00361*absf(sin(ankle))*walking+.0017*breath-.006*sin(wave-.61)*effort
    var rock=.044*walking*sin(ankle)
    var kick=air*(1.-brace)
    var slope=incline+kick*.118-brace*.286
    var press=crouch*.026
    body_pos=home.Keel+Vector3(.0,bob-press,.002*breath)
    sk.set_bone_pose_position(idx.Keel,body_pos)
    angle("Keel",slope+.046*walking*cos(ankle*2.)+.081*crouch,.0,rock+turn*.34)
    angle("Nape",.651*kick+crouch*.37-.107*brace,.21*gazing.x,.0)
    angle("Brow",-.654*kick-.323*crouch-.841*slope+raise_head+gazing.y,.79*gazing.x,-turn*.19+.081*sin(age*3.971))
    angle("Jaw",.427*laugh)
    var close=clampf(blink,.0,1.)
    sk.set_bone_pose_scale(idx.Eyes,Vector3(.006 if close>.69 else 1.,maxf(.004,1.-close),1.))
    sk.set_bone_pose_scale(idx.Smile,Vector3.ONE*(1. if close>.66 else .007))
    angle("Fan",.072+.046*sin(age*2.49)+air*.067+turn*.134,.018*breath,-.097*turn)
    var width=lerpf(.227,.997,spread)+brace*.627
    for i in 11:
        var a=(i-5)*.2
        sk.set_bone_pose_rotation(fan[i],Quaternion.from_euler(Vector3(.051*absf(a),a*(1.-width)*.371,a*.156*width)))
    for side in 2:
        var s=1. if side==0 else -1.
        var key="L" if side==0 else "R"
        var lift=maxf(.0,sin(ankle)*s)*walking
        var stride=cos(ankle)*s*walking
        angle("Thigh"+key,-.374*stride+kick*1.494+crouch*.57+.231*brace,.0,.143*s*air)
        angle("Hock"+key,-.274*stride+.124*lift+.116*kick-.926*crouch-.574*brace)
        angle("Foot"+key,.636*stride-.177*lift+kick*1.174+.337*crouch+.407*brace,.02*s)
        wing(side,s)
