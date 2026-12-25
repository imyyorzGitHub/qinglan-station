extends "res://ui/ink.gd"
## Perforated commemoratives in Xiaoman's scrapbook. The dates on these
## postcards are the first days on which Pu got his whole order.
const Proof=preload("res://actors/postage.gd")
const Mailbag=preload("res://systems/promises.gd")
const MATH_NOTE=["y ≥ 3","x ≥ 1，y ≥ 1","x ≥ 2","x ≥ 3"]
var postage_index=0

func cancellation(x,y,size1,date):
    var col=Color("aa382de6")
    draw_set_transform(Vector2(x,y),-.34,Vector2.ONE*(size1/59.))
    dot(.0,.0,57.,col,3.69)
    dot(.0,.0,51.,col,1.43)
    line(Vector2(-55.,-14.),Vector2(55.,-14.),col,2.47)
    line(Vector2(-55.,14.),Vector2(55.,14.),col,2.47)
    middle("南   风",.0,-31.,19,col,SONG)
    middle("第 %d 天"%date,.0,-1.,18,col,BOLD,0,UNDER,91.)
    middle("晴   岚",.0,31.,19,col,SONG)
    canvas_reset()

func wingpin(x,y,r):
    draw_set_transform(Vector2(x,y),-.173,Vector2.ONE*r/25.)
    dot(.0,2.,25.,SHADOW)
    dot(.0,.0,25.,SUNNY)
    dot(.0,.0,22.,Color("164d61"))
    dot(.0,.0,20.,Color("fcc477"),1.2)
    for s in [-1.,1.]:
        poly([Vector2(.0,-4.),Vector2(7.*s,-6.),Vector2(14.*s,-3.9),Vector2(19.*s,5.3),Vector2(9.*s,.0),Vector2(1.2*s,.9)],IVORY)
        poly([Vector2(1.7*s,1.),Vector2(8.*s,14.6),Vector2(.0,6.1)],SUNNY)
    oval(.0,-.83,3.71,8.51,IVORY)
    dot(.0,-7.,3.37,Color("ee6a36"))
    poly([Vector2(2.,-8.),Vector2(.0,-13.7),Vector2(-2.,-8.)],SUNNY)
    canvas_reset()

func postage(i,x,y,width1,alpha=1.,tilt=.0,titled=true):
    var base=Proof.COLOURS[i]
    var w=width1
    var h=1.13*w if titled else w
    var side=w*.5
    var top=h*.5
    var n=13 if w>91. else 7
    draw_set_transform(Vector2(x,y),tilt,Vector2.ONE)
    var r=w/(n*2.2)
    var paper1=colour(IVORY,alpha)
    box(-side*.965,-top*.942+.027*w,w*.978,h*.965,colour(SHADOW,.411*alpha),3)
    box(-side+r*.83,-top+r*.83,w-r*1.66,h-r*1.66,paper1)
    for j in n:
        for s in [-1.,1.]:
            dot(s*(side-r),-top+(j+.5)*h/n,r*1.07,paper1)
            dot(-side+(j+.5)*w/n,s*(top-r),r,paper1)
    var edge=.062*w
    var portion=w-edge*2.
    box(-side+edge,-top+edge,portion,h-2.*edge,colour(base,alpha))
    var margin=edge+maxf(1.1,.016*w)
    var rect=Rect2(-side+margin,-top+margin,w-2.*margin,w-2.*margin)
    draw_texture_rect_region(Proof.PRINT,rect,Proof.piece(i),colour(Color.WHITE,alpha))
    if titled:
        var cap=top-.133*w
        var f=roundi(.111*w)
        middle(Mailbag.NAMES[i],.0,cap,f,colour(PARCH,alpha),SONG)
        for s in [-1.,1.]:
            line(Vector2(w*.329*s,cap),Vector2(w*.395*s,cap),colour(SUNNY,alpha),1.87)
            dot(w*.319*s,cap,.013*w,colour(SUNNY,alpha))
    canvas_reset()

func postmark_grid(b,x,y):
    var on=Mailbag.date(b)
    var going=Mailbag.pending(b,on)
    var guide="点一枚邮票" if touch else "上下选邮票"
    for i in 4:
        var id="mailing@"+str(i)
        var p=x+103.+(i%2)*218.
        var q=y+140.+(i/2)*217.
        var done=b.postmarks[i]
        var selected=i==postage_index
        var w=147. if selected else 139.
        box(p-87.,q-99.,174.,198.,Color("f6e3b4") if selected else Color("eadfc4"),11,
            GREEN if selected else RUST if hover(id) else Color("dcc699"),3 if selected else 1)
        postage(i,p,q-2.,w,1. if done else .662,[.034,-.057,-.014,.031][i])
        if done:
            cancellation(p+47.,q+42.,42.,done)
        else:
            box(p-50.,q-13.,100.,32.,UNDER,17)
            middle("等你贴上" if i+1!=going else "约好啦",p,q+2.,17,IVORY,BOLD)
        if b.windmarks[i]:wingpin(p-61.,q-69.,24.)
        register(id,Rect2(p-99.,q-103.,198.,206.))
    middle(guide,x+212.,y+486.,19+large/2,MUD)

func prep_invitation(b):
    var code=Mailbag.pending(b)
    if code==0:return
    var ready=Mailbag.fit(b)
    var out=not Mailbag.can_finish(b)
    var title="阿浦   "+Mailbag.TERMS[code-1]
    var shade1=Color("0b362ff1") if ready else Color("572e25ed") if out else UNDER
    var w=292.
    box(33.,88.,w,67.,shade1,23,LINE,1,5)
    postage(code-1,69.,121.,44.,1.,-.107,false)
    word(title,104.,119.,20+large/2,SUNNY if out else IVORY,BOLD,LEFT,0,UNDER,209.)
    register("ledger",Rect2(33.,88.,w,67.))

func two_prices(b,test,stats,total):
    var code=Mailbag.pending(b)
    var good=Mailbag.met(code,test.x,test.y)
    var absolute=b.frontier()[0]
    var diff=absolute-stats.best
    var plain="守约最多 %d 枚，自由配货最多 %d 枚。"%[stats.best,absolute]
    if diff==0:
        if stats.ways.size()>1:return plain+"守约的最高收入，有 %d 种配法都能达到。"%stats.ways.size()
        return plain+"杏派 %d、甜卷 %d 这一炉，两件事都做到了。"%[stats.ways[0].x,stats.ways[0].y]
    var note="少收的 %d 枚，是今天为预订让出的收入。"%diff
    if good and total<stats.best:note="这盘已经够分。守约还能多卖 %d 枚。"%(stats.best-total)
    return plain+note

func post_region(code,base,dx,dy):
    # The coloured polygon is continuous. The enamel dots explicitly
    # enforce whole pastries. On the last card only a single dot remains.
    var limits=[
        [Vector2(0.,3.),Vector2(0.,4.),Vector2(1.,3.)],
        [Vector2(1.,1.),Vector2(1.,3.),Vector2(2.,2.),Vector2(2.5,1.)],
        [Vector2(2.,.0),Vector2(2.,2.),Vector2(3.,.0)],
        [Vector2(3.,.0)]]
    var points=[]
    for v in limits[code-1]:points.append(base+v*Vector2(dx,-dy))
    if points.size()>1:
        poly(points,Color("aedeb2"))
        for j in points.size():line(points[j],points[(j+1)%points.size()],Color("2c754a"),2.2)
    else:
        dot(points[0].x,points[0].y,15.,Color("87cb8b"))
