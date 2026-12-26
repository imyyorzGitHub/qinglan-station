"""Mum's pocket envelope, eighteen by twelve centimetres. Front faces -Y."""
from props import *

def keepsake():
    o=Object("Windpost")
    m=o.Held
    # Edge of the folded return and the three overlapping front triangles.
    edge='885434'
    m.box((0.,.0,.0),(18.,.217,11.736),'c59257',edge=.101)
    m.box((0.,-.006,.0),(17.94,.223,11.692),'ffebc5',edge=.062)
    def face(corners,col):
        m.close([m.pt((x,-y,z),col) for x,z,y in corners])
    face([(-8.93,-5.777,.128),(8.93,-5.777,.128),(.0,.845,.171)],'ffebc1')
    for s in (-1,1):
        m.line((s*8.939,-.129,-5.781),(.0,-.176,.847),.046,'bf8856',5)
        m.line((s*8.823,-.138,-5.549),(.0,-.174,.956),.041,'fff4d5',5)
    for t,c,y in ((-.098,'c18c58',.19),(.0,'fff3d7',.23)):
        face([(-8.928,5.799+t,y),(-.383,-.839+t,y+.024),(.0,-.941+t,y+.036),(.383,-.839+t,y+.024),(8.928,5.799+t,y)],c)
    for s in (-1.,1.):
        m.tube([(8.916*s,-.248,5.755),(.664*s,-.261,-.612),(.138*s,-.26,-.902)],.048,edge,6)
        m.line((s*8.832,-.249,5.731),(s*.524,-.253,-.636),.026,'fff9e6',4)
    # The seal has a pressed lip, two uneven pools of wax and a daisy cut
    # into the matrix. Keep the reverse light so the address stays legible.
    with o.at((.0,-.218,-.416),(pi*.5,.0,.0)):
        def wave(p,a,k):
            return p*(1.+.027*sin(5.*a+.4)+.015*sin(8.*a+.118)+.008*cos(21.*a))
        m.rings([(-.017,1.787,1.811),(.069,1.978,1.973),(.232,2.018,2.081),(.353,1.991,1.974),
                 (.42,1.84,1.835),(.391,1.717,1.698),(.286,1.647,1.659),(.222,1.46,1.492)],
                 'bb3022',42,warp=wave,
                 paint=lambda p,a,k:pigment('7e1e21','ec4932',.763*step(.06,.53,k)-.31*step(.64,.974,k)+.16*cos(a+.48)))
        m.hoop((.0,.0,.271),1.571,.051,'8c2427',34,5)
        m.hoop((.0,.0,.304),1.474,.047,'ee5941',36,5)
        for i in range(6):
            a0=i*TAU/6+.184
            for r,t,h,c in ((.711,.412,.239,'8a2122'),(.727,.359,.299,'d44328'),(.87,.127,.352,'f86742')):
                m.orb((r*sin(a0),r*cos(a0),h),(t,.587 if h<.309 else .288,.091),c,11,5,(.0,.0,-a0))
        m.orb((.0,.0,.282),(.317,.323,.154),'f67942',16,6)
        for x,y,r in ((-1.762,.845,.37),(.736,-1.852,.303),(-.189,1.929,.212),(-1.934,-.45,.207)):
            m.orb((x,y,.127),(r,r*.916,.127),'bf3929',9,4)
    # A tiny gull and a chop from the harbour. Text faces away from the
    # front panel, so that it is the child who can read her own name.
    with o.at((.0,.0,.0),pi):
        def brush(path,w=.059,c='694339',d=.157):
            m.tube([(x,-d,z) for x,z in path],w,c,5,axis=Y)
        m.box((6.57,-.144,3.64),(3.235,.067,3.235),'e5b871')
        # Tear-off border. The exposed edge is lighter than the ground.
        rim=[]
        for j in range(4):
            for i in range(13):
                for b in range(7):
                    a=b*pi/6.
                    x=-1.678+3.356*((i+.5)/13.)-.083*cos(a)
                    y=1.669-.094*sin(a)
                    t=j*pi*.5
                    rim.append(m.pt((6.57+cos(t)*x+sin(t)*y,-.193,3.64+cos(t)*y-sin(t)*x),'fff6dd'))
        m.close(rim[::-1])
        m.hoop((4.888,-.419,2.961),1.111,.038,'764932',44,5,X,Z)
        m.hoop((4.888,-.417,2.961),1.024,.011,'794732',44,4,X,Z)
        for i in range(3):
            brush([(1.414+j*.143,2.516+i*.391+.122*sin(j*.56)) for j in range(23)],.034,'815239',.421)
        for i in range(14):
            a=.441+i*.741
            brush([(4.888+t*cos(a),2.961+t*sin(a)) for t in [.842,.944]],.024,'895039',.416)
        m.line((-6.06,-.136,-2.061),(4.061,-.136,-2.061),.037,'d4905f',5)
        strokes=[
          [(-5.67,-.115),(-5.866,-.58),(-6.158,-.999)],
          [(-5.084,.66),(-5.092,-1.314),(-5.18,-1.404),(-5.56,-1.279)],
          [(-4.575,-.086),(-4.111,-.888)],
          [(-3.331,.468),(-3.041,.229)],[(-3.43,-.144),(-3.134,-.365)],[(-3.381,-1.324),(-3.074,-.712)],
          [(-2.878,.292),(-1.25,.341)],[(-2.467,.682),(-2.43,.082)],[(-1.76,.733),(-1.84,.079)],
          [(-2.926,-.102),(-1.132,-.059)],[(-2.744,-.412),(-2.718,-1.48)],
          [(-2.677,-.427),(-1.324,-.414),(-1.328,-1.361),(-1.423,-1.45),(-1.661,-1.42)],
          [(-2.301,-.12),(-2.357,-.826),(-2.576,-1.164)],[(-2.333,-.817),(-2.11,-1.107)],
          [(-1.862,-.103),(-1.904,-.81),(-2.071,-1.247)],[(-1.886,-.811),(-1.56,-1.121)],
          [(.58,.372),(.532,-.981),(1.103,-.684)],[(1.163,.731),(1.144,-1.398)],
          [(1.902,.683),(1.648,-.006),(1.472,-.184)],[(1.769,.173),(2.727,.229)],
          [(2.45,.162),(2.286,-.538),(1.947,-1.082),(1.407,-1.429)],
          [(1.763,-.116),(2.093,-.756),(2.777,-1.42)]]
        for i,row in enumerate(strokes):
            # Ink pools a little at the start, runs finer at the tail.
            rate=.073 if i<3 or i>16 else .061
            path=curve(row,4 if len(row)>2 else 1)
            if len(path)==2:
                v,w=path
                path=[v,((v[0]+w[0])*.5+.034,(v[1]+w[1])*.5-.028),w]
            sizes=[(.97+.233*sin(j*1.57/len(path)+i*.37))*rate for j in range(len(path))]
            if i not in (6,9,10,16):sizes[-1]*=.42
            brush(path,sizes,'614132',.194)
    o.done()
    from island_stamps import album
    album()
