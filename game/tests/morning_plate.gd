extends SceneTree
## A flat printer's proof for the native boot image. Generate the PNG with
## a 16:9 Godot window so it can be displayed before the first 3D shader.
func _initialize():
    call_deferred("paint")
func paint():
    var design=Port.new()
    root.add_child(design)
    await process_frame
    await RenderingServer.frame_post_draw
    var name="res://assets/first_light.png" if "save" in OS.get_cmdline_user_args() else "res://../build/first-light.png"
    var image=root.get_texture().get_image()
    print("First light ",image.get_size()," ",name)
    image.convert(Image.FORMAT_RGB8)
    quit(image.save_png(name))

class Port extends "res://ui/ink.gd":
    const SEA=Color("104442")
    const METAL=Color("dfaa55")
    const CREAM=Color("ffebbb")
    const NIGHT=Color("0d3336")
    const COCOA=Color("61302c")
    const COAT=Color("ef8e38")
    const SKIN=Color("ffe4ac")
    const STRIPE=Color("b94f25")
    const LAMP=Color("fff9d0")
    const CARMINE=Color("c64724")
    const O=Vector2.ZERO
    func V(x,y): return Vector2(x,y)
    func _draw():
        box(0,0,1440,810,SEA)
        draw_set_transform(V(720,300),0.,Vector2.ONE)
        shore()
        morning()
        mooring()
        frame()
        sprigs()
        ledge()
        curled_up()
        typeset()

    func ribbon(points,w,c):
        for k in range(0,points.size()-3,3):
            var p=points[k]
            for i in range(1,18):
                var q=points[k].bezier_interpolate(points[k+1],points[k+2],points[k+3],i/17.)
                line(p,q,c,w)
                dot(p.x,p.y,w/2.,c)
                p=q
            dot(p.x,p.y,w/2.,c)
    func cut(path,color):
        var p=PackedVector2Array()
        for k in range(0,path.size()-3,3):
            for i in 16:
                p.append(path[k].bezier_interpolate(path[k+1],path[k+2],path[k+3],i/16.))
        if path[-1]!=path[0]:p.append(path[-1])
        poly(p,color)
    func border(radius,color,width):
        draw_arc(O,radius,0.,TAU,200,color,width,true)
    func shore():
        shade(-240,-234,480,263,Color("da7871"),Color("ffe595"))
        for t in [[-94,-152,98],[-183,-87,127],[142,-166,81],[64,-95,130]]:
            var x=t[0]
            var y=t[1]
            var s=t[2]*.01
            for p in [[-4.,-3.,57.,4.],[-20.,-9.,19.,10.],[3.,-14.,26.,16.],[34.,-7.,13.,6.],[52.,-3.,24.,3.]]:
                oval(x+p[0]*s,y+.15+p[1]*s,p[2]*s,p[3]*s,Color("ffce8e"))
            line(V(x-76.*s,y+1),V(x+39.*s,y+1),Color("f39c6a"),2.)
        for j in 18:
            var d=Vector2.UP.rotated((j-8.5)*.181)
            var p=V(-14,-14)
            var r=177. if j%2==0 else 235.
            poly([p,p+d.rotated(.038)*r,p+d.rotated(-.038)*r],Color("fff7bd44"))
        dot(-14,-18,69.,Color("fff2a93e"))
        dot(-14,-18,56.,Color("fff3b5"))
        dot(-14,-18,50.,Color("fffddd"))
        var clouds=Color("fff1b5")
        for t in [[-99,-42,110,3.4],[-137,-52,84,2.1],[79,-32,72,3.1],[16,-31,50,3.7],[-198,-130,37,2.],[196,-113,87,3.2]]:
            oval(t[0],t[1],t[2]*.5,t[3],clouds)
        for p in [[31,-123,14,.2],[3,-140,9,-.27],[58,-153,7,-.21],[-43,-87,9,.3],[-77,-77,12,.41]]:
            var a=V(p[0],p[1])
            for side in [-1.,1.]:
                var d=V(p[2]*side,0).rotated(p[3])
                ribbon([a,a+d*.3+V(0,-6),a+d+V(0,-3),a+d],1.8,Color("8c4e46"))
        cut([V(-238,19),V(-208,-2),V(-186,-9),V(-147,-3),
             V(-108,1),V(-93,-35),V(-65,-14),V(-49,-1),V(-27,-2),V(-16,12),
             V(-10,19),V(18,17),V(46,3),V(78,-19),V(130,-49),V(156,-51),
             V(192,-51),V(215,-14),V(237,7),V(237,12),V(236,21),V(236,25)],Color("d88758"))
        shade(-238,15,476,215,Color("fbca71"),Color("62a699"))
        var rng=RandomNumberGenerator.new()
        rng.seed=8
        for i in 84:
            var q=rng.randf_range(17.,172.)
            var x=rng.randf_range(-215.,215.)
            var light=absf(x+11)<22.+.36*q
            oval(x,q,rng.randf_range(2,23.),rng.randf_range(.7,2.4),CREAM if light else Color("ffdb86"))
        for i in 15:
            oval(-12.+rng.randf_range(-11.,11.),18.+i*6,rng.randf_range(7,23.),1.28,LAMP)
    func morning():
        var dune=Color("416e61")
        var cliff=Color("2b5855")
        cut([V(-245,-39),V(-209,-48),V(-184,-76),V(-161,-75),V(-125,-74),V(-154,-40),V(-109,-22),
             V(-93,-14),V(-129,-14),V(-94,2),V(-83,6),V(-85,15),V(-69,20),V(-135,26),V(-182,21),V(-245,24)],dune)
        cut([V(-246,-38),V(-201,2),V(-197,-60),V(-174,-27),V(-166,-13),V(-157,4),V(-136,4),
             V(-125,4),V(-165,6),V(-123,24),V(-139,25),V(-188,30),V(-245,24)],cliff)
        for p in [[-164,-70,12],[-183,-64,19],[-172,-66,12],[-129,-32,9],[-198,-34,18],[-139,-34,13]]:
            oval(p[0],p[1],p[2]*.29,p[2]*1.46,cliff)
        # Lighthouse, looking out over an inlet towards the morning boat.
        draw_set_transform(V(720-153,300-72),-.044,Vector2.ONE)
        poly([V(-12,6),V(-7,-44),V(7,-44),V(12,6)],CREAM)
        poly([V(-12,6),V(-7,-44),V(-1,-44),V(-1,6)],Color("d18b56"))
        poly([V(-11,-7),V(-10,-17),V(10,-17),V(11,-7)],CARMINE)
        poly([V(-9,-29),V(-8,-37),V(8,-37),V(9,-29)],CARMINE)
        for t in [-24,2]:
            box(1,t-6,3,7,NIGHT,1)
        box(-12,-46,24,4,COCOA,1)
        box(-8,-58,16,12,COCOA)
        box(-6,-57,12,9,LAMP)
        box(-2,-58,2,12,COCOA)
        poly([V(-12,-58),V(0,-69),V(12,-58)],CARMINE)
        dot(0,-69,2.2,METAL)
        star(8,-53,7,LAMP)
        draw_set_transform(V(720,300),0.,Vector2.ONE)
        cut([V(46,24),V(82,17),V(70,-6),V(124,-7),V(148,-10),V(165,-57),V(235,-49),
             V(241,-20),V(230,0),V(235,24),V(157,27),V(133,29),V(46,24)],dune)
        for t in [[168,-26,17],[184,-35,17],[206,-34,16],[139,-10,23],[125,-6,17],[73,15,11],[108,-1,11]]:
            oval(t[0],t[1],t[2]*.28,t[2]*1.28,cliff)
        for p in [[155,-13,29],[110,3,30],[177,-1,31],[133,12,42],[82,12,21],[199,6,31]]:
            var x=p[0]
            var y=p[1]
            var w=p[2]
            var h=w*.41
            box(x-w*.5,y-h,w,h,CREAM)
            box(x+w*.08,y-h,w*.43,h,Color("d28b53"))
            poly([V(x-w*.64,y-h),V(x-w*.27,y-h*1.77),V(x+w*.34,y-h*1.77),V(x+w*.6,y-h)],CARMINE)
            for i in 3:
                box(x+w*(-.4+.31*i),y-h*.77,w*.11,w*.16,cliff)
        oval(153,18,74,7,cliff)
        line(V(156,14),V(215,-17),cliff,8.)
        for p in [[65,21,16],[110,18,17],[98,17,8],[171,11,19],[192,2,19],[206,-6,16]]:
            dot(p[0],p[1],p[2]*.53,cliff)
    func mooring():
        # A little launch is waiting for a fresh loaf.
        var body=Color("295255")
        draw_set_transform(V(633,361),-.029,Vector2.ONE)
        poly([V(-31,-6),V(28,-6),V(36,-8),V(23,3),V(-26,3)],body)
        line(V(-29,-7),V(32,-7),Color("f6a14e"),2.7)
        box(-22,-18,38,10,LAMP)
        box(-8,-31,20,13,LAMP)
        box(-10,-32,25,3,STRIPE)
        line(V(1,-32),V(1,-50),body,1.39)
        line(V(2,-42),V(29,-6),body,1.)
        poly([V(1,-49),V(-15,-44),V(1,-41)],CARMINE)
        for i in 3:
            box(-6+6*i,-27,4,6,body,1)
        for i in 5:
            dot(-18+i*7,-13,2.,body)
        for i in 4:
            oval(i*7-8,7+i*4,27-i*5,1.7,Color("9f6947ab"))
        oval(-38,1,26,1.1,LAMP)
        oval(21,4,20,1.3,LAMP)
        draw_set_transform(V(720,300),0.,Vector2.ONE)
        # The bell is still missing its clapper.
        line(V(116,-207),V(116,-141),Color("874934"),3.6)
        draw_set_transform(V(836,163),-.25,Vector2.ONE)
        cut([V(-3,-4),V(1,-24),V(21,-15),V(27,-19),V(26,-12),V(16,1),V(-3,-4)],Color("758843"))
        line(V(-1,-4),V(21,-15),Color("d0c366"),1.55)
        dot(0,3,8,COCOA,4.)
        dot(0,3,7,METAL,2.6)
        cut([V(-25,41),V(-10,30),V(-26,11),V(0,9),V(25,9),V(13,31),V(25,41),
             V(19,50),V(-18,50),V(-25,41)],COCOA)
        cut([V(-22,40),V(-11,26),V(-20,12),V(0,11),V(19,11),V(12,28),V(22,40),
             V(5,41),V(-7,41),V(-22,40)],Color("efad44"))
        oval(0,42,23,4,COCOA)
        oval(-8,19,3,6,LAMP,.599)
        ribbon([V(-16,31),V(-7,29),V(8,29),V(16,31)],2.3,STRIPE)
        cut([V(0,44),V(-5,68),V(-47,65),V(-56,87),
             V(-51,83),V(-45,82),V(-39,80),V(-41,84),V(-42,87),V(-42,91),
             V(-36,76),V(7,77),V(9,44)],CARMINE)
        draw_set_transform(V(720,300),0.,Vector2.ONE)
    func frame():
        border(296.,SEA,146.)
        border(223.,NIGHT,7.)
        border(227.,METAL,3.)
        border(231.,NIGHT,2.)
        border(238.,Color("659176"),2.)
        for i in 16:
            var p=Vector2.UP.rotated(TAU*i/16.)*236.
            dot(p.x,p.y,5.,SEA)
            dot(p.x,p.y,2.6,METAL)
        for side in [-1.,1.]:
            for k in 2:
                var n=Vector2.UP.rotated(side*(.49+k*.59))
                star(n.x*239.,n.y*239.,9.5 if k==0 else 7.,CREAM,.19*side)
            var x=side*267
            for p in [[15,-29,3.2],[51,-16,4.4],[15,-122,7.],[23,-90,2.4],[42,-135,1.9]]:
                star(x+side*p[0],p[1],p[2],METAL,.3)
    func sprigs():
        for side in [-1.,1.]:
            for n in 3:
                var p=V((196.+58.*n)*side,197.)
                var stop=V((290.+41.*n)*side,[12.,57.,147.][n])
                var h=V(side*(89.-16.*n),-27.)
                var end=V(13.*side,45.)
                ribbon([p,p+h,stop+end,stop],2.6,Color("c79551"))
                for i in 9:
                    var s=1. if i%2 else -1.
                    var t=.28+.071*i
                    var q=p.bezier_interpolate(p+h,stop+end,stop,t)
                    var d=Vector2.UP.rotated(side*(s*.87+.92-.81*t))
                    var l=(16.-t*6.)*(1.-.16*n)
                    var b=q+d*l
                    oval(b.x,b.y,l,4.86,[Color("90b366"),Color("edb854"),Color("689a70")][n],d.angle(),22)
                if n==1:
                    flower(stop.x,stop.y,15.,CREAM,COAT)
                elif n==0:
                    flower(stop.x,stop.y,18.,CREAM,COAT)
            flower(side*318.,124.,14.,Color("f78d46"),LAMP)
            star(side*362.,68.,8.,CREAM,.11)
            dot(side*373.,88.,2.6,METAL)
    func ledge():
        oval(0,199.,324.,16.,NIGHT)
        box(-356,185,712,15,METAL,6,NIGHT,3)
        line(V(-348,190),V(348,190),CREAM,2.)
        oval(12.,186.,192.,6.,COCOA)
        for side in [-1,1]:
            for i in 3:
                var p=V((183+i*18)*side,175-(i%2)*11)
                dot(p.x,p.y,8.,CARMINE)
                dot(p.x-2,p.y-2.,2.,Color("ffc286"))
    func curled_up():
        # Buckwheat's collar and the stripes on the marmalade tail match
        # the morning on the roof. The only bell with a little tongue.
        oval(42,131,110,60,COCOA,.031,76)
        oval(42,131,107,57,LAMP,.031,76)
        oval(42,133,107,54,COAT,.031,76)
        cut([V(23,78),V(39,83),V(39,113),V(48,111),V(58,110),V(57,83),V(52,77),
            V(44,77),V(30,76),V(23,78)],STRIPE)
        cut([V(73,81),V(83,88),V(79,107),V(86,107),V(94,108),V(100,91),V(97,88),
            V(92,85),V(80,82),V(73,81)],STRIPE)
        cut([V(-20,88),V(-4,94),V(-2,112),V(4,111),V(14,109),V(9,87),V(2,81),
            V(-7,82),V(-13,85),V(-20,88)],STRIPE)
        oval(44,149,79,33,Color("df6f2e"),-.08,56)
        oval(82,143,46,34,COAT,-.21,48)
        ribbon([V(84,111),V(58,111),V(47,129),V(51,141)],2.3,STRIPE)
        oval(-24,151,44,34,SKIN,.19,48)
        ribbon([V(-25,115),V(-29,138),V(-43,158),V(-66,163)],12.,NIGHT)
        ribbon([V(-25,115),V(-29,138),V(-43,158),V(-66,163)],8.5,BLUE)
        for x in [-110,-56]:
            oval(x,177,27,14,COCOA,.06,40)
            oval(x,176,24.5,12.,SKIN,.06,40)
            for j in 2:
                ribbon([V(x+j*9-12,187),V(x+j*9-13,184),V(x+j*9-12,181),V(x+j*9-10,180)],1.6,Color("a36245"))
        # A white-tipped tail wraps round the haunches.
        var plum=[V(135,136),V(124,161),V(68,166),V(42,165),V(29,165),V(20,160),V(17,155)]
        ribbon(plum,40.,COCOA)
        ribbon(plum,35.,COAT)
        for t in [[120,151,-.53],[86,161,-.23],[51,165,-.017]]:
            var mid=V(t[0],t[1])
            var dir=Vector2.UP.rotated(t[2])
            ribbon([mid+dir*13,mid+V(11,0),mid+V(12,0),mid-dir*12],8.,STRIPE)
        cut([V(30,146),V(2,119),V(-17,160),V(22,178),V(27,180),V(30,181),V(34,181),
            V(29,177),V(28,168),V(35,160),V(29,162),V(28,151),V(30,146)],SKIN)
        dot(-35,163,12.5,COCOA)
        dot(-35,163,10.,Color("f6bd45"))
        dot(-38,159.,3.,LAMP)
        ribbon([V(-42,166),V(-39,169),V(-32,169),V(-28,165)],2.,COCOA)
        dot(-34,167.,2.9,COCOA)
        # Ears, white blaze, sleepy chin.
        draw_set_transform(V(638,432),-.087,Vector2.ONE)
        for s in [-1,1]:
            cut([V(54*s,-6),V(57*s,-18),V(60*s,-54),V(54*s,-59),
                V(48*s,-65),V(19*s,-41),V(13*s,-34)],COCOA)
            cut([V(51*s,-10),V(54*s,-24),V(55*s,-54),V(52*s,-56),
                V(47*s,-59),V(22*s,-39),V(18*s,-35)],COAT)
            cut([V(45*s,-15),V(50*s,-26),V(52*s,-47),V(48*s,-48),
                V(44*s,-49),V(26*s,-37),V(25*s,-31)],Color("cd6553"))
        oval(0,4,61,44,COCOA,0.,80)
        oval(0,3,58,42,COAT,0.,80)
        for i in [-1,0,1]:
            var x=i*18.
            cut([V(x-7,-36+i*i*3),V(x-7,-28),V(.8*x,-13-i*i*5),V(.8*x+2,-15-i*i*5),
                V(.8*x+6,-18),V(x+7,-25),V(x+7,-36+i*i*3)],STRIPE)
        for s in [-1,1]:
            for j in 2:
                oval(s*50,-1+j*13.,7.31,2.84,STRIPE,-.25*s)
            oval(s*32.,20.,11.,5.3,Color("ec7351"))
        cut([V(-53,20),V(-46,42),V(-17,45),V(0,45),V(28,45),V(47,35),V(53,20),
            V(13,39),V(11,-12),V(0,-8),V(-12,-10),V(-9,37),V(-53,20)],CREAM)
        for s in [-1.,1.]:
            ribbon([V(13*s,5),V(19*s,12),V(27*s,12),V(35*s,4)],3.,COCOA)
            ribbon([V(0,22),V(0,29),V(9*s,30),V(12*s,25)],2.3,COCOA)
            for j in 3:
                dot(s*(21.+(j%2)*4.),22.+j*3.4,1.12,COCOA)
                var p=V(41*s,14+j*5)
                ribbon([p,p+V(13*s,j*.7),p+V(29*s,j*3-6),p+V(39*s,j*9-11)],1.68,COCOA)
        cut([V(-6,17),V(-5,13),V(6,13),V(6,17),V(6,20),V(0,24),V(0,23),V(-2,23),V(-6,19),V(-6,17)],COCOA)
        draw_set_transform(V(720,300),0.,Vector2.ONE)
    func typeset():
        var p=CREAM
        for j in 5:
            var c="风铃面包房"[j]
            var v=V((j-2)*55.,301.+[.0,-6.,-3.,-1.,-4.][j])
            draw_set_transform(V(720,300)+v,[-.071,-.039,.032,.0,.057][j],Vector2.ONE)
            middle(c,2.,3.,56,NIGHT,PEN)
            middle(c,.0,.0,56,p,PEN)
        draw_set_transform(V(720,300),0.,Vector2.ONE)
        for side in [-1.,1.]:
            ear(155.*side,312.,.92,METAL,side)
            star(175.*side,280.,6.,CREAM,.0)
        middle("石炉正在预热",0.,382.,24,p,SONG)
        for side in [-1.,1.]:
            for i in 3:
                dot(side*(99.+i*15.),383.,3.-i*.65,METAL)
