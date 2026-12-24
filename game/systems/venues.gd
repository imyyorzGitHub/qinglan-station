extends RefCounted
## Keep the exact footprints of temporary stalls and lantern poles in one
## place. A garden remains the way the player left it on every market day.
const SQUARE=Vector3(3.167,2.13,4.622)
const SHOPS=[[-.71,4.51,.792],[1.68,2.301,.26],[4.89,2.039,-.19],[7.962,4.19,-.873]]
const AVENUES=[[-3.173,3.843,.0],[5.13,10.61,.127],[2.681,18.484,.284],[-11.818,3.63,.45],[14.47,10.91,-.29]]
const MASTS=[24.25,28.69,33.13]
const PAPER=Vector2(-21.98,7.7)
const FLOWERS=Vector2(-22.23,2.74)
const MEETING=Vector2(3.037,6.716)
const BENCH=Vector2(.764,.221)
const BOOTH=Vector2(.837,.422)
static func room(p:Vector3,r):
    var here=Vector2(p.x,p.z)
    var delta=(here-FLOWERS).abs()
    if delta.x<2.92+r and delta.y<2.36+r: return "给杏花会留一小片草地吧"
    delta=(here-PAPER).abs()
    if delta.x<1.14+r and delta.y<1.11+r: return "这里是孩子们野餐的地方"
    var key="这里要搭风车市集的小摊"
    if here.distance_to(MEETING)<1.417+r: return key
    delta=(here-Vector2(SQUARE.x,SQUARE.z)).abs()
    if delta.x<BENCH.x+.44+r and delta.y<.816+r: return key
    for shop in SHOPS:
        var q=(here-Vector2(shop[0],shop[1])).rotated(shop[2])
        if absf(q.x)<r+BOOTH.x+.186 and q.y>=-1.317-r and q.y<r+BOOTH.y+.229: return key
    for row in AVENUES:
        var q=(here-Vector2(row[0],row[1])).rotated(row[2])
        if absf(absf(q.x)-3.33)<r+.211 and absf(q.y)<r+.211: return "这里要挂长夏节的灯笼"
    return ""
