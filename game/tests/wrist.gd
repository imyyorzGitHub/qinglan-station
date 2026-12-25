extends RefCounted
## Wrist pivot positions alone don't reveal an inside-out grip. Compare
## each forearm with the same axis continued into the hand. Rotation
## about that axis (turning a handle or tipping a jug) does not count.
var bend=.0
var count=0
var at=[]
func watch(body,stage=null,t=.0):
    for suffix in ["L","R"]:
        var key="Hand"+suffix
        var axis=body.sk.get_bone_rest(body.index[key]).origin
        var fore=body.bone("Fore"+suffix).basis*axis
        var hand=body.bone(key).basis*axis
        var turn=rad_to_deg(fore.angle_to(hand))
        count+=1
        if turn>bend:
            bend=turn
            at=[body.outfit,suffix,stage,t]
func summary():
    print("Wrist bend ",bend," deg at ",at," across ",count," samples")
