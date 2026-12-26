extends "res://tests/milk.gd"
const Craft=preload("res://actors/morning_star.gd")
var gift=Craft.new()
func run():
    flags=OS.get_cmdline_user_args()
    headless=DisplayServer.get_name()=="headless"
    prefix="vanes"
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
    await setting()
    bicycle.pose(location,.0,.0,.0,.0,.0,Rider.READY,1.)
    rider.body.hide()
    gift.setup(g,bicycle.frame)
    var pivot=gift.hub.global_position-location
    var front=gift.hub.global_basis.z
    var side=gift.hub.global_basis.x
    check(not gift.reed.visible,"no peg before a reply")
    for j in 6:
        gift.paint((1<<(j+1))-1)
        gift.step(.048,1.)
        check(gift.wings[j].visible and not gift.plain[j].visible,"coloured paper")
        check(gift.posy.visible==(j==5),"centre")
        await see("sheet"+str(j),pivot+front*.885+side*.143,pivot,36.)
    await see("folds",pivot+front*.71+side*.597+Vector3.UP*.32,pivot,36.)
    await see("back",pivot-front*.884-side*.233,pivot,36.)
    await see("reed",Vector3(1.191,1.88,-2.83),Vector3(.0,.735,-.347))
    await see("fender",Vector3(-1.339,1.23,-2.87),Vector3(.0,.751,-.176))
    rider.body.show()
    for j in 36:
        rider.step(.016,.0,.0,1.,.0)
        gift.step(.016,1.72)
    await see("ride",Vector3(.413,2.183,-3.13),Vector3(.0,.868,.0))
    await see("left",Vector3(3.893,1.944,-.627),Vector3(.0,.892,.0),30.)
    await see("right",Vector3(-2.909,1.38,.914),Vector3(.0,.823,.0))
    check(gift.speed>1.34,"coasting")
    rider.step_off()
    bicycle.unload()
    print("REEDS ",count," checks ",errors," errors")
    g.sound.stop_all()
    quit(1 if errors else 0)
