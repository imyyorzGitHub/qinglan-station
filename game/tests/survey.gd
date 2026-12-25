extends SceneTree
## Surveyor's sheet for the painted fold-out, before lettering. A square
## 90 m across, north on top. Render with the Compatibility renderer.
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
class Guide extends Node2D:
    const TILE=16.
    const CENTRE=Vector2(720.,720.)
    const WHITE=Color("fff1cb")
    const RED=Color("bd5333")
    const OAK=Color("764025")
    const BLUE=Color("237c9c")
    var town
    var field
    var texture
    func point(x,z):
        return CENTRE+Vector2(x,z)*TILE
    func map1(p):
        return point(p.x,p.z)
    func prepare(hill,t):
        field=hill
        town=t
        var d=field.N
        var sheet=Image.create(d,d,false,Image.FORMAT_RGB8)
        for j in d:
            for i in d:
                var k=j*d+i
                var h=field.heights[k]
                var c=Color("56b2c4")
                if h<=.1:
                    if h>-.37:c=Color("d3efe3")
                    elif h> -1.2:c=Color("89d8cf")
                else:
                    c=Color("c6db89") if h<1.86 else Color("b8d57f") if h<3.3 else Color("a5c772") if h<4.63 else Color("8eb76d")
                    var sand=float(field.weights[k*4+1])/255.
                    var rock=float(field.weights[k*4+2])/255.
                    var path=float(field.weights[k*4])/255.
                    c=c.lerp(Color("aeac8e"),rock*.78)
                    c=c.lerp(Color("f8da8c"),sand)
                    c=c.lerp(Color("fff1c6"),smoothstep(.01,.61,path))
                    if h<.35:c=c.lerp(Color("ffe6ac"),.86)
                    var diff=field.heights[k-1]-field.heights[k+1]
                    c*=clampf(1.+.186*diff,.77,1.26)
                sheet.set_pixel(i,j,c)
        texture=ImageTexture.create_from_image(sheet)
    func box(p,w,h,ink):
        draw_rect(Rect2(p-Vector2(w,h)*.5,Vector2(w,h)),ink)
    func tree(x,z,amount,apricot):
        var p=point(x,z)
        var green=Color("4b8c55") if z<=-17. else Color("65a452")
        var u=21.*amount
        var q=p-Vector2(.0,u*.57)
        box(p,5.,u*1.34,OAK)
        draw_circle(q,u,OAK)
        draw_circle(q,u-.94,green)
        draw_circle(q-Vector2(u*.21,u*.27),u*.683,green.lightened(.198))
        if apricot:
            for i in 5:draw_circle(q+Vector2.from_angle(i*TAU/5.)*u*.629,5.,Color("ff9e28"))
    func house(p,r,ink,door,awning=false):
        var ledge=p-Vector2(.0,r*.84)
        box(ledge,r*1.82,r*1.48,OAK)
        box(ledge,r*1.72,r*1.37,WHITE)
        var arc=[ledge+Vector2(-1.,.06)*r,ledge+Vector2(-.87,-.66)*r,ledge+Vector2(.03,-1.012)*r,ledge+Vector2(.883,-.63)*r,ledge+Vector2(1.,.06)*r]
        draw_colored_polygon(arc,ink)
        draw_polyline(arc,OAK,2.493,true)
        for side in [-1.,1.]:
            box(ledge+Vector2(.553*side,.393)*r,r*.337,r*.347,door)
        box(ledge+Vector2(.0,.457)*r,r*.357,r*.556,door)
        if awning:
            for j in 9:
                box(ledge+Vector2((j-4.)*.186,.126)*r,r*.187,r*.347,RED if j%2==0 else WHITE)
    func _draw():
        draw_texture_rect_region(texture,Rect2(.0,.0,1440.,1440.),Rect2(8.,8.,225.,225.))
        var water=Color("389fbc")
        draw_polyline([point(-17.9,-18.63),point(-16.55,-18.58),point(-16.55,7.61)],water,23.,true)
        draw_circle(point(-16.55,7.61),51.,water)
        for z in [2.36,-5.59]:
            box(point(-16.55,z),63.,26.,OAK)
            box(point(-16.55,z),61.,19.,Color("c38c53"))
        var coast=[]
        var line1=town.line
        for i in range(0,line1.points.size(),3):coast.append(map1(line1.points[i]))
        coast.append(map1(line1.points[-1]))
        draw_polyline(coast,OAK,13.,true)
        draw_polyline(coast,WHITE,5.,true)
        for i in range(1,coast.size()-1,3):
            var d=(coast[i+1]-coast[i-1]).normalized().orthogonal()*8.5
            draw_line(coast[i]+d,coast[i]-d,OAK,3.,true)
        for place in line1.platforms:
            var p=map1(place)
            box(p,33.,20.,WHITE)
            box(p-Vector2(0.,8.),37.,8.,RED)
        house(map1(line1.office),25.,BLUE,RED)
        for tree1 in town.green.trunks:tree(tree1[0],tree1[1],tree1[2],false)
        for row in town.fronts:
            var roof=RED if row[0] in ["Coral","Rose"] else Color("307588") if row[0]=="Blue" else Color("4d7859")
            house(point(row[1],row[2]+1.836),43.*row[4],roof,Color("18605f"),row[1] in [-27.92,13.7])
        house(point(-4.26,-2.09),64.,RED,Color("12706e"),true)
        house(point(-21.99,-7.61),49.,Color("c87838"),OAK)
        var wheel=point(-17.76,-10.21)
        draw_circle(wheel,23.,OAK,false,6.,true)
        for j in 10:draw_line(wheel,wheel+Vector2.from_angle(j*.6283)*23.,OAK,3.,true)
        for pt in town.green.ORCHARD:tree(pt[0],pt[1],1.39,true)
        var wind=point(6.56,-18.89)
        box(wind,65.,89.,WHITE)
        box(wind+Vector2(0.,31.),16.,26.,RED)
        draw_colored_polygon([wind+Vector2(-38.,-37.),wind+Vector2(.0,-68.),wind+Vector2(38.,-37.)],RED)
        var hub=wind+Vector2(.0,-11.)
        for j in 4:
            var dir=Vector2.from_angle(.591+j*PI*.5)
            draw_line(hub,hub+dir*71.,OAK,4.,true)
            draw_line(hub+dir*19.,hub+dir*71.,RED,18.,true)
            draw_line(hub+dir*19.,hub+dir*71.,WHITE,12.,true)
        draw_circle(hub,9.,OAK)
        var light=point(25.38,14.42)
        box(light,38.,92.,WHITE)
        box(light+Vector2(.0,20.),15.,32.,BLUE)
        box(light-Vector2(.0,16.),43.,11.,RED)
        box(light-Vector2(.0,46.),43.,18.,BLUE)
        draw_colored_polygon([light+Vector2(-24.,-53.),light+Vector2(.0,-73.),light+Vector2(24.,-53.)],RED)
        var pier=point(3.2,28.29)
        box(pier,32.,210.,OAK)
        box(pier+Vector2(.0,102.),94.,49.,OAK)
        for j in 21:box(pier+Vector2(.0,-102.+j*10.5),91. if j>=18 else 30.,9.,Color("c58547"))
        for row in [[-24.81,36.53],[12.95,32.36],[41.79,-11.],[-41.3,10.2]]:
            var h=point(row[0],row[1])
            box(h,62.,13.,OAK)
            draw_colored_polygon([h+Vector2(-26.,-10.),h+Vector2(.0,-62.),h+Vector2(.0,-10.)],WHITE)
            draw_colored_polygon([h+Vector2(26.,-10.),h+Vector2(4.,-62.),h+Vector2(4.,-10.)],Color("e78c4f"))
func _initialize():
    call_deferred("show_map")
func show_map():
    var hill=Land.new()
    var town=Town.new()
    root.add_child(hill)
    hill.add_child(town)
    hill.setup(false)
    town.setup(hill,false)
    var sheet=SubViewport.new()
    root.add_child(sheet)
    sheet.size=Vector2i(1440,1440)
    sheet.disable_3d=true
    sheet.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    var page=Guide.new()
    page.prepare(hill,town)
    sheet.add_child(page)
    await process_frame
    await RenderingServer.frame_post_draw
    var img=sheet.get_texture().get_image()
    var result=img.save_png("res://../build/survey.png")
    print("90 by 90 m. Survey status ",result)
    sheet.queue_free()
    hill.queue_free()
    await process_frame
    quit(result)
