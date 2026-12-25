extends "res://tests/bottler.gd"
const Lantern=preload("res://systems/spool.gd")
const L=Lantern
func _initialize():
    var a=L.new()
    # Vary thresholds, speed and direction. Never infer that a finite
    # series of samples is a proof. The ray is checked independently too.
    for t in range(-320,2300):
        var x=t/81.
        check(not L.feasible(L.SHORT,x),"no overlap")
        check(L.feasible(L.WICK,x)==(x==5.),"wick")
        check(L.feasible(L.PEG,x)==(x>=0. and x<=4.),"last extra minute")
        if x>=0.:
            check(L.feasible(L.LOOP,x) and L.feasible(L.OIL,x),"nonnegative")
            check(L.net(L.LOOP,x+1.71)>L.net(L.LOOP,x),"always better")
            check(L.net(L.OIL,x)<=L.net(L.OIL,.0),"never better")
    check(L.classify(L.SHORT)==L.NO_POINT and is_nan(L.answer(L.SHORT)),"infeasible")
    check(L.classify(L.LOOP)==L.NO_CEILING and is_nan(L.answer(L.LOOP)),"unbounded")
    check(L.classify(L.OIL)==L.BEST and L.answer(L.OIL)==.0,"finite optimum")
    check(L.answer(L.PEG)==4. and L.net(L.PEG,L.answer(L.PEG))==8.,"insert stop")
    check(L.answer(L.WICK)==5.,"lit")
    check(L.bounds(L.OIL)[1]==INF and L.bounds(L.LOOP)[1]==INF,"unbounded feasible set")
    for first in [2.,3.023,4.,4.01,14.,100319.,8.8517e9]:
        a.rewind(0)
        check(not a.settle(),"no skip")
        check(a.turn(INF)==.0 and a.turn(NAN)==.0,"finite crank")
        a.turn(4.622)
        check(a.x==3. and a.at_stop(1) and a.reached and a.part==L.SHORT,"stuck")
        check(a.settle() and a.x==3. and not a.reached,"insert wick")
        a.turn(9.17)
        check(a.x==5. and a.settle() and a.part==L.LOOP,"ending")
        a.turn(first)
        check(a.x==first and not a.at_stop(1),"no cap")
        check(a.settle() and a.x==first and a.part==L.PEG,"clip")
        if first>4.:check(a.turn(.01)==.0,"no increase past peg")
        a.turn(1.e11*a.suggested())
        check(a.reached and a.x==4. and a.settle(),"just four")
        a.turn(first*4.)
        check(a.x>4. and not a.at_stop(1) and not a.reached,"negative loop")
        a.turn(-1.e12)
        check(a.reached and a.settle() and a.part==L.HAT,"empty projection")
        for goal in [L.CAT,L.DEPART]:
            a.turn(4.9)
            check(a.settle() and a.part==goal,"boarding")
        check(not a.settle() and a.seats()==100 and a.at_stop(1),"finished")
    var b=pier()
    var was=b.tender
    var old=b.save_data()
    old.erase("lantern")
    old.erase("red_ticket")
    check(Book.new().restore(old),"pre-theatre save")
    b.lantern=1
    var early=Book.new()
    early.lantern=1
    check(not reload(early),"before returning")
    for i in range(0,L.RETURN+1):
        b.lantern=i
        check(reload(b) and b.tender==was,"stage")
    for value in [L.RETURN+1,-1,2.951,"4",[],null,true]:
        var candidate=b.save_data()
        candidate.lantern=value
        check(not b.restore(candidate) and b.lantern==L.RETURN,"reject "+str(value))
    var slip=L.till(L.HAT)
    check(slip.lower==9800 and slip.upper==10000 and slip.possible==200,"two seats")
    for unknown in [0,1,2]:
        var possible=slip.lower+100*unknown
        check(slip.lower<=possible and possible<=slip.upper,"unadvertised")
    slip=L.till(L.CAT)
    check(slip.lower==9900 and slip.upper==10000 and slip.possible==100,"one seat")
    slip=L.till(L.DEPART)
    check(slip.lower==9900 and slip.upper==9900 and slip.possible==0,"cat travels free")
    slip=L.till(L.DEPART,true)
    check(slip.boarded==100 and slip.lower==10000 and slip.upper==10000 and slip.possible==0,"sponsored cat")
    var wrong=b.save_data()
    wrong.red_ticket=true
    wrong.lantern=L.CAT
    check(not b.restore(wrong),"fare committed before final seat")
    b.red_ticket=true
    check(reload(b) and b.tender==was,"sponsor money stays in the theatre")
    print("REEL ",calls," passed ",bad," failed")
    quit(1 if bad else 0)
