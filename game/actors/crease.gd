extends RefCounted
## A 2 by 2(1+HEM) rectangle. Coordinates are in half-widths, with +Z
## towards Xiaoman. Split at every crease while the sheet is still flat.
## The same corners, triangles and paper coordinates survive all seven folds.
const HEM=.3625
const W=.7071067811865476
const STAGES=7
const HALF=.1036
const LINES=[
    Vector3(.0,1.,.0),Vector3(1.,1.,1.),Vector3(1.,-1.,1.),
    Vector3(1.,-1.,.0),Vector3(1.,1.,.0),
    Vector3(.0,1.,.5),Vector3(1.,.0,.5)]
var facets=[]
var step=0
var u=.0
var c=1.
var d=.0
var span=1.
var height=1.
var slide=.0
var tuck=.0
var corners={}

static func cut(outline:Array,axis:Vector3):
    var a=[]
    var b=[]
    var old=outline[-1]
    var n=Vector2(axis.x,axis.y)
    var z=n.dot(old)-axis.z
    for v in outline:
        var w=n.dot(v)-axis.z
        if minf(z,w)<-.00001 and maxf(z,w)>.00001:
            var p=old.lerp(v,z/(z-w))
            a.append(p)
            b.append(p)
        if w>=-.00001:a.append(v)
        if w<=.00001:b.append(v)
        old=v
        z=w
    var pieces=[]
    for points in [a,b]:
        if points.size()>2:pieces.append(points)
    return pieces

func _init():
    var chips=[[Vector2(.0,-HEM),Vector2(1.,-HEM),Vector2.ONE,Vector2(0,1)]]
    for line in LINES:
        var next=[]
        for polygon in chips:next.append_array(cut(polygon,line))
        chips=next
    for s in [-1.,1.]:
        for layer in [-1.,1.]:
            for polygon in chips:
                for j in range(2,polygon.size()):
                    var a:Vector2=polygon[0]
                    var b:Vector2=polygon[j-1]
                    var e:Vector2=polygon[j]
                    var mid=(a+b+e)/3.
                    var code=folds(s,layer,mid.x,mid.y)
                    # The original paper normal points towards us over
                    # the entire rectangle, on both sides of the hinge.
                    var verts=[a,b,e] if layer*s<.0 else [a,e,b]
                    var uv=[]
                    for v in verts:uv.append(Vector2(.5*(s*v.x+1.),.5-.5*layer*(1.-v.y)/(1.+HEM)))
                    facets.append([s,layer,verts,uv,code])
    place(0,.0)

static func folds(s,layer,x,y):
    var tab=y<.0
    var fold=x+absf(y)>1.
    var b=-layer if fold and tab else 1. if fold else layer
    # Rank within a hat face, before the two diamond folds.
    var stack=layer
    if fold and not tab:stack=4.-layer
    if tab:stack=(9. if fold else 7.) if b>.0 else (-5. if fold else -3.)
    var behind=(1.-x if fold else absf(y))<(1.-absf(y) if fold else x)
    return [tab,fold,stack,b,s,behind]

func place(index,amount):
    step=clampi(index,0,STAGES-1)
    u=clampf(amount,.0,1.) if index<STAGES else 1.
    var angle=PI*u
    if step in [3,5]:angle*=.5
    elif step==6:angle=2.546*u
    elif step==2:angle=PI*minf(1.,u/.683)
    c=cos(angle)
    d=sin(angle)
    height=sqrt(2.-c*c)
    span=1./height
    tuck=clampf((u-.683)/.317,.0,1.)
    slide=smoothstep(.0,1.,u)
    corners.clear()

func point(s:float,layer:float,x:float,y:float)->Vector3:
    # Fold in half, then turn the two upper corners towards the seam.
    var h=(1.-HEM)*.5
    if step==0:
        var axis=lerpf(1.,h,slide)
        if layer<.0:return Vector3(s*x,y-axis,.0)
        return Vector3(s*x,1.-axis+c*(1.-y),d*(1.-y))
    if step==1:
        var k=maxf(.0,x+y-1.)*.5
        return Vector3(s*(x+k*(c-1.)),y+k*(c-1.)-h,2.*W*k*d)
    var z=absf(y)
    var fold=x+z>1.
    var a=1.-z if fold else x
    var v=1.-x if fold else z
    # Turn each lip up. The two little end triangles tuck around
    # the folded edges onto the opposite face.
    if step==2:
        if y>=.0:return Vector3(s*a,v-h,.0)
        if tuck<=.0:return Vector3(s*x,c*y-h,-layer*d*y)
        var k=maxf(.0,x+z-1.)*.5
        return Vector3(s*(x+k*(cos(PI*tuck)-1.)),z+k*(cos(PI*tuck)-1.)-h,-2.*layer*W*k*sin(PI*tuck))
    var b=(-layer if y<.0 else 1.) if fold else layer
    var r=1.-a-v
    # Four right triangles hinged at the top. The product of the two
    # vertical distances from the apex must stay 1. Turning the opening
    # towards the viewer swaps the end and face axes at the next fold.
    if step==3:
        var top=lerpf(1.-h,W,slide)
        var here=Vector3(s*c*a,top-height*a-span*r,b*d*span*r)
        return Vector3(c*here.x+d*here.z,here.y,-d*here.x+c*here.z)
    var vertical=(v-a)*W
    if step==4:
        if vertical<.0:return Vector3(b*r*W,c*vertical,s*d*vertical)
        return Vector3(b*r*W,vertical,.0)
    var m=2.*minf(a,v)
    var k=absf(v-a)
    if step==5:
        var top=lerpf(W,.5,slide)
        var here=Vector3(b*c*r*W,top-W*(height*r+span*m),-s*d*span*m*W)
        return Vector3(c*here.x+d*here.z,here.y,-d*here.x+c*here.z)
    # Pull the two upper flaps apart. Rim Q swings up around the bottom
    # crease. For each half, the bow A lies on a circle about M and AM
    # stays perpendicular to QM. The inner sheet folds at the median.
    var foot=Vector3(-.5*s,.0,.0)
    var rim=Vector3(.0,-.5*c,-.5*b*d)
    if v<a:
        var prow=foot+Vector3(s*c,1.,.0)*W/sqrt(1.+c*c)
        return foot*m+rim*r+prow*k
    return foot*m+rim*maxf(.0,r-k)+Vector3.UP*(.5*maxf(.0,k-r))

func vertex(facet,index):
    var xy=facet[2][index]
    var key=Vector3(xy.x,xy.y,facet[0]+facet[1]*3.)
    if not corners.has(key):corners[key]=point(facet[0],facet[1],xy.x,xy.y)
    return corners[key]

func positions(facet):
    return [vertex(facet,0),vertex(facet,1),vertex(facet,2)]
