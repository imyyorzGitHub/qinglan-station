#!/usr/bin/env bash
# Run scene tests in their own Godot instances and isolated save folders.
# Godot may return success after a runtime script error. Check stderr as well.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GODOT:=godot}" "${LIMIT:=600}"
listing=0
if [[ ${1:-} == --list ]]; then listing=1; shift; fi
suite="${1:-all}"
suites=()
tests=()
include() {
    if [[ " ${suites[*]} " != *" $1 "* ]]; then suites+=("$1"); fi
    case "$suite" in
        all|"$1") shift;tests+=("$@");;
    esac
}
include stroll 'holding all' 'two_steps fps=10 tour apron' 'two_steps fps=60 brief' 'two_steps fps=24 tour sailor'
include stroll 'stroll fps=10 interrupt load --software' 'stroll fps=27 touch map large interrupt' 'stroll fps=18 day=5 sailor pad load' \
    'stroll fps=24 day=3 reduced apron map' 'stroll fps=60 pad'
include stroll 'relay touch early fps=15 load' 'relay touch direct fps=10 reduced --software' \
    'relay day=5 fps=20 direct sailor' 'relay touch day=2 fps=32 apron'
include parlour 'parlour map touch memories extras extra fps=13' 'parlour day=2 loft guided pad fast sailor fps=32' \
    'parlour afar reduced --software extra fps=10' 'parlour day=3 apron memories large fps=20'
include parlour 'tongs pad fast fps=11' 'tongs pad reduced fps=50 --software'
include parlour brass porcelain 'lamplighter fps=12 pairs' 'lamplighter fps=60 three' 'housecall fps=12' 'housecall fps=60'
include post 'waypoints large allpins' 'waypoints pad reduced' 'outgoing' 'outgoing day=2 code=4 pad' 'outgoing allstamps code=2' 'outgoing day=4 code=3 touch large --software miss fps=10'
include post messenger posthand scribe clasp detour 'flightpost fps=11' 'flightpost fps=60' \
    'airmail fps=30' 'airmail fps=60 tour proof=3 drop reduced' 'airmail fps=11 tour proof=2'
include post 'homing code=1 wall' 'homing code=2 touch second' 'homing code=3 pad yard' \
    'homing code=4 reduced existing wall sell' 'homing code=3 touch yard existing' 'homing code=4 pad coast second' \
    'homing code=2 touch stop=fly' 'homing code=3 stop=read' 'homing code=1 stop=dive existing' \
    'homing code=4 touch yard stop=write' 'homing code=2 reduced stop=fold' 'homing code=4 pad existing stop=hello' \
    'homing code=1 stop=choose' 'homing code=4 touch lift second again' 'homing code=3 pad again'
include post promises 'post_sites proof wing' 'letterstand fps=30' 'letterstand fps=10 --software mid' roost 'perch run'
include story 'highfive fps=60 motion day' 'highfive day drag touch slope turn=2.141 dist=1.933 fps=11' \
    'highfive turn=3.17 fps=60 motion' 'highfive pad clean turn=3.28 dist=1.61 fps=60' \
    'highfive reduced auto skip cut fps=13 --software' 'highfive skip touch drag turn=5.14 dist=.57 fps=29'
include story 'first_day postmark trayvisit hand cat tea' 'first_day postmark trayvisit recipe=1' \
    'first_day postmark trayvisit recipe=2' 'first_day postmark trayvisit recipe=3 hand cat'
include story chat_history lane 'lane sweep reduced touch slow --software'
include story 'last_order part=kitchen' 'last_order part=pond'
include stoop 'stoop fps=23' 'stoop listen fps=30' 'stoop listen fps=13 intercept --software' 'stoop fps=10 reduced --software' 'stoop fps=52' 'stoop fps=18 intercept' 'stoop fps=36 away' 'stoop fps=17 photo' 'stoop fps=21 old' 'stoop fps=12 old intercept'
include voices 'voices repeat reveal fps=14' 'voices debt=1 pad repeat cut fps=12' \
    'voices debt=2 touch large quiet fps=16 --software' 'voices debt=0 muted fps=31'
include quay 'peen debt=2 fps=60' 'peen debt=0 fps=10' 'peen debt=1 fps=21 reduced --software' 'peen debt=2 fps=17 cut'
include shore bridle 'kite cancel reload emblem' 'kite pad fine fast queue sailor' \
    'kite touch slow abandon morning' 'kite touch large slow reduced --software' \
    'kite fast slow apron abandon' 'kite morning pad reload slow queue cancel'
include night 'lantern slow extra resume encore reload' 'lantern rain touch sponsor slow apron pin' \
        'lantern pad morning sailor slow extra' 'lantern reduced --software touch large lights slow allfive' \
        'lantern fast sponsor emblem reload'
include night spool clouds 'stargazer fps=12 cat pan' 'stargazer fps=10 fast reduced apron --software' 'stargazer fps=30 sailor'
include fountain flower_money 'flowerfloat served dusk slow touch large journey reload' \
        'flowerfloat pad short slow again' 'flowerfloat pad morning served slow' \
        'flowerfloat morning reduced slow touch again --software' 'flowerfloat slow'
include fountain bottler 'same_stock more' 'lever slow series pad' 'lever reduced touch cancel' 'lever morning series --software large slow' \
        'fountain price try pad slow series reload up pair' \
        'fountain morning touch swipe series mind pin improve' 'fountain morning rain sailor slow road pin order=6' \
        'fountain morning rain order=2 slow touch' 'fountain lights emblem reload slow order=7 up' \
        'fountain morning price slow order=4 try apron' 'fountain series reduced --software large slow touch up turn reload'
include flowers posy 'reunion gift touch fps=10 twice' 'reunion gift skip' \
        'reunion gift reduced --software daisy hurry' 'reunion gift near fps=60' 'reunion gift left touch fps=23 idle'
include flowers 'florist reload' 'florist pad home sailor slow again quick' \
        'florist touch home apron reload slow' 'florist road touch home late reduced' \
        'florist slow touch large --software again reload' 'florist pad reduced road'
include cycling 'roads quick' 'roads quick bins convoy fps=24' 'roads quick bins convoy fps=10' \
        'sailloft quick' 'sailloft steep far' 'sailloft reduced apron coarse' 'sailloft sailor coarse' \
        'dawn_salute moving framing fps=24' 'dawn_salute framing' 'dawn_salute day=3 moving sailor fps=10' 'dawn_salute day=5 apron pad'
include cycling reeds second_ring 'raincheck slow' 'dawn_salute answer ignore short' \
        'dawn_salute answer interrupt short moving' 'dawn_salute answer framecheck fps=22' 'dawn_salute answer touch reload day=3 fps=15' \
        'dawn_salute answer after reduced pad day=4 fps=10' 'dawn_salute answer allbut short fps=10'
include cycling milk 'milk pu' 'milk apron' 'milk sailor' manifest 'roads fps=10 bins convoy' 'roads fps=60 yaw=2.14 bins' \
        'biker free' 'biker day=4 lend pad reduced slow fps=10' 'biker print reload split slow' \
        'biker day=3 pad solo fps=24' 'biker day=5 touch print split --software large slow fps=10' 'biker day=4 split reload touch fps=30'
include cycling 'keel wide fps=24' 'keel wide fps=10 reduced' 'murmur fps=15 turn' \
    'murmur fps=10 more' 'murmur fps=24 interrupt' two_mornings
include dinner 'paper_moths slow' 'paper_moths pad slow allbut --software' 'paper_moths touch reduced slow posy'
include dinner 'hand_to_hand all_lists' 'hand_to_hand drag touch' 'hand_to_hand point touch slow --software large' \
    'hand_to_hand fps=60 ride' 'hand_to_hand pad fps=10' 'hand_to_hand drag touch fps=12 reduced' \
    'supper exchange cancel slow touch' 'supper exchange resume replay'
include dinner passbook 'carriage riders 5 food' 'supper day=4 touch slow cancel' 'supper resume cancel emblem' \
    'supper pad queue slow --software reduced' 'supper day=3 reverse light slow' 'supper queue replay' \
    'supper steer day=5 resume slow reverse' 'supper steer keys morning' 'supper steer touch day=4 slow'
include print hallmark 'signet busy resume newday' 'signet day touch busy newday' \
    'signet pad reduced --software slow busy' 'signet day pad busy newday' 'signet touch large slow resume'
include tide 'tenants all' 'sunshade map window' 'sunshade quick again fps=45' \
    'sunshade touch large' 'sunshade quick touch taps resume' 'sunshade pad reduced --software fps=10'
include reel 'paper_chime part=station' 'paper_chime part=shop'
include reel camellia_reel midnight 'apron_wings part=slips sample' 'apron_wings part=hat'
include reel 'postcards part=print' 'postcards part=chase' 'postcards part=shore' 'postcards part=supper'
include reel 'postcards part=bike' 'postcards part=flowers' 'postcards part=soda' 'postcards part=parasol'
include reel 'summer_reel part=car' 'summer_reel part=birds' 'summer_reel part=rain' 'summer_reel part=boat'
include reel 'summer_reel part=lights' 'summer_reel part=lunch' 'summer_reel part=tea' 'summer_reel part=ducks'
include room 'threshold fps=17' 'threshold fps=60 reduced --software'
include sea 'tiller orbit fps=12' 'tiller orbit fps=30' 'tiller orbit fps=60'
include sea 'gangway fps=12' 'gangway fps=43' 'gangway reduced fps=60 --software'
include sea 'wake fps=12' 'wake fps=44 reduced --software' 'wake fps=60 touch'
include sea fish 'fish home touch reduced --software fps=12' 'fish pad reenter fps=34' 'fish turn fps=11'
include sea freight 'catering hands'
include sea 'crossing day=2' 'crossing middle sailor day=3 fps=10 touch large' \
        'crossing apron day=4 sunset reduced --software' 'crossing day=5 pad fps=36'
include sea 'order day=1 three' 'order day=2 serial two quit' 'order day=3 sleep pair' \
        'order day=4 one reduced fps=10' 'order day=5 drink pad' 'order day=2 quit sailor fps=60'
include musicbox 'return_ship coast' 'return_ship return fps=10 reduced' 'carillon from=breeze' 'carillon from=night route=1' 'carillon from=soda route=0' \
        'carillon from=picnic route=2 --software' 'carillon from=soda touch large route=2 fps=60' \
        'carillon from=tram pad route=3 reduced fps=10' 'carillon from=tram touch large route=1 fps=24'
include trips turntable 'turntable reduced touch long' 'turntable pad large long --software'
include trips punch postmark 'postmark tap fps=10' 'itinerary --software' 'itinerary reduced pad fps=10 --software' 'itinerary touch large tickets fps=27'
include sea passage 'passage reduced large fps=12 --software' packing 'packing mouse fps=30 reduced' 'packing large fps=12'
include sea hands_at_sea 'hands_at_sea sailor touch large fps=10' 'hands_at_sea apron fps=60' \
        'hands_at_sea stand' 'hands_at_sea stand sailor fps=10 reduced'
include sea grove 'grove fps=10 --software' row 'row sailor fps=10' 'row reduced apron fps=60' chart
include picnic 'picnic day=3 flowers little large touch reverse resume --software' 'picnic day=5 flowers slow touch resume rethink'
include picnic fitting 'aisles all' 'aisles quick all' 'aisles fuzz all' picnic 'picnic day=2 seats=0123 pad rethink slow' 'picnic day=3 little large touch reverse resume --software'
include picnic 'picnic day=4 reverse window rethink slow' 'picnic day=5 slow touch resume rethink' 'picnic day=6 little reverse slow reduced'
include basics directions 'directions large --software' crossings upswing thermals
include basics 'wing_fit sweep' 'springboard all' 'springboard all brake' \
    'bellows fps=10 apron lemon' 'bellows fps=60 blue again sailor' 'bellows fps=24 hill' 'bellows fps=13 grove reduced'
include lanes 'meetings fps=10 interrupt both town' 'meetings fps=30 town interrupt props real' 'meetings fps=60 props hill both'
include lanes 'hello fps=10' hello 'goodmorning angles fps=10' 'goodmorning angles fps=60'
include lanes oncoming 'sidestep turn' 'sidestep turn fps=10' 'sidestep turn fps=60'
include lanes 'foottraffic trade market load rush fps=30' 'foottraffic trade market many rush fps=10' 'foottraffic trade market many rush fps=60'
include lanes 'foottraffic long many rush detail fps=10' 'foottraffic many rush fps=16' 'foottraffic many rush fps=60' 'foottraffic long fps=42'
include basics cobbles 'cobbles fps=12' 'cobbles fps=30' 'cobbles fps=120' 'cobbles family' 'cobbles family fps=30' \
        'cobbles brakes' 'cobbles brakes fps=30' 'cobbles brakes fps=120'
include basics 'pendulum fps=10' 'pendulum fps=30 seed=1.28' 'pendulum fps=60 sailor seed=.399' 'pendulum fps=120 seed=.063'
include basics 'balancing fps=60 cloth' 'balancing fps=10 sailor --software cloth' 'balancing fps=144 apron cloth'
include basics movement air_turn 'switchback batch more' 'switchback batch flat more' 'tacking fps=60 part=both'
include basics cumulus sunbreak exposure footway coast_batches contours paint portrait facades 'miniatures --software' 'miniatures high' trade placecards nectar offer cogwork rounds travel coast gait 'flow fps=10' 'flow fps=60' garden
include basics hearth 'framing fps=10' 'framing fps=60' 'framing reduced'
include story 'inlet walk fps=10' 'inlet walk story run fps=20 after=.1 aim=-.047' 'inlet walk fps=19 after=4.83 aim=.046' 'inlet walk run fps=60'
include story 'feather_cap wait=.046 next=.673 fps=10 route' 'feather_cap route portrait frame=1.441' 'feather_cap exit=rise fps=60 route'
include story 'feather_cap exit=spring fps=10 route' 'feather_cap exit=roost route fps=48' 'feather_cap single fps=12' 'feather_cap wait=1.15 next=5.61 miss'
include story 'feather_cap next=.817 fps=60' 'feather_cap wait=.48 next=3.74 fps=10 portrait pad --software frame=-.213'
include story 'feather_cap x=-.527 turn=2.167 fps=60 next=2.262 portrait route' 'feather_cap x=1.051 turn=-.372 next=1.361 route portrait fps=14 --software reduced'
include story 'feather_cap exit=roost third both fps=10' 'feather_cap exit=roost third both fps=60' 'feather_cap exit=roost third both wait=2.7 next=1.23 turn=2.17 x=.213 fps=30'
include story 'entryway fps=19' 'inlet walk run fps=16 after=4.71' 'buoy stop run fps=29' flight_feathers 'buoy opening stop fps=23' 'buoy run fps=45' 'buoy touch fps=13 reduced --software'
include story 'sundrop roof reduced fps=10 --software' 'sundrop pad fast fps=15' 'sundrop trial roof fps=16' 'sundrop resume fps=15'
include story foreground 'echo key action far pad fps=60' 'echo key leap fps=30' 'echo key leap fps=10 --software' 'echo key action far fps=13 reduced' 'echo key action fps=10 reduced --software'
include story 'bronze fit' 'bronze fps=10 fast left reduced --software' 'bronze leave fps=60 cancel same' 'bronze fps=18 fast same left'
include story 'porch street fps=30' 'porch street fps=14 touch --software' 'porch key' 'porch touch large cancel other' 'porch pad reduced fps=10' 'porch fps=60 skip'
include story 'porch crossing --software'
include story 'reactions fps=10' 'reactions rapid reduced' 'reactions fps=60'
include story reunion 'reunion near reduced --software fps=10' 'reunion other touch fps=60' 'reunion left skip'
include story evidence return_trip 'return_trip pad --software'
include story 'long_summer days=5'
include story 'first_day hand cat tea flowers' 'first_day flowers recipe=2 tea' 'first_day days=5 cat tea' 'first_day recipe=1' 'first_day recipe=2' day_on_film persistence
include bakery 'sales skip day=2' 'sales day=3 tea touch pull fps=10' 'sales day=4 tea fps=60 pull' sales 'sales drag interrupt touch' 'sales day=2 pad rolls' 'sales day=3 drag touch large' \
        'sales day=4 fps=60' 'sales day=5 pies drag interrupt fps=10 --software'
include bakery shipwright crane 'paper_ship clean touch' 'paper_ship ink=1 restore cancel' 'paper_ship rolls other pad hold slow --software' \
        'paper_ship pies touch ink=3 large reduced restore' 'paper_ship pies other touch cancel' 'paper_ship ink=2 auto fine'
include bakery wafer tasting 'tasting skip touch' 'tasting day=2 pad rolls --software fps=10' \
        'tasting day=3 pies hot reduced' 'tasting day=4 touch low large' 'tasting day=5 away fps=60'
include bakery 'thumbs sweep' 'lifter fps=10' 'lifter target=2 fps=60' 'lifter target=3' 'lifter target=4 request=1.232' \
    'lifter target=4 request=.317 fps=60 short' 'lifter reduced'
include bakery tray 'tray fps=10 --software touch' 'tray pad sailor fps=60' 'tray apron touch reduced'
include bakery 'analogue left fps=60' 'analogue fps=10 --software reduced' 'analogue fps=30 mute'
include bakery coals 'coals wait' 'coals high touch fps=10 --software' 'coals pad sailor fps=60' 'coals apron reduced touch large'
include bakery 'oven_lane keys fps=30' 'oven_lane run reduced --software fps=10' 'oven_lane wait run fps=60' 'oven_lane undo keys fps=30'
include bakery 'warm_wind part=morning' 'warm_wind part=picnic' 'warm_wind part=cat' 'warm_wind part=tray'
include bakery anticipation 'anticipation walk tray=1010' 'anticipation day=3 letter=2 fps=10 --software reduced' 'anticipation rush day=4 tray=000 fps=26' \
    'anticipation raw' 'anticipation leave fps=60' 'anticipation opposite fps=30' 'anticipation day=5 tray=1010 letter=3'
include outside 'warm_loaf fps=60' 'warm_loaf friend follow' 'warm_loaf pan friend two fps=23' 'warm_loaf friend pan fps=10 reduced --software' \
    'warm_loaf hop fps=60' 'warm_loaf pat pan fps=10' 'warm_loaf dodge' 'warm_loaf slope' 'warm_loaf porch' 'warm_loaf raw' 'warm_loaf friend linger fps=12'
include bakery 'frills pad sailor every' 'frills touch large slow reduced' 'frills mouse apron' 'sales flowers drag touch' 'honey drag manual redo touch plan=0110 frills'
include bakery weaving 'weaving slow touch sailor large reduced' 'weaving pad apron' 'weaving touch'
include bakery print_reel 'print_reel guide fps=11 --software' 'print_reel guide reduced fps=45' \
    'pinflight touch guide swap drag back large fps=29' 'pinflight first pad reduced --software back fps=11' \
    'pinflight pad apron fps=60' 'pinflight guide swap drag mouse fps=10 sailor' 'pinflight first touch reduced guide fps=12' \
    'pinflight --software touch picnic guide fps=19'
include bakery reprint press_fit 'emboss first touch' 'emboss first pad reduced --software bare' \
    'emboss cancel touch drag large invite allrows swipe' 'emboss same pad fps=60 apron' 'emboss fps=12 sailor pad invite' \
    'emboss fps=11 drag cancel --software' 'emboss same reduced touch cancel drag'
include bakery solstice_reel 'solstice_reel reverse undo fps=60' 'solstice_reel undo reduced fps=12 --software'
include bakery tariffs halves 'halves keys late' 'halves pad sailor' 'halves late touch drag --software' \
    'halves late touch large pastry invite' 'halves late invite drag --software' 'halves late reduced drag slow' 'halves late early keys'
include bakery twins 'twins loose tap right' 'twins loose left undo' 'twins loose undo nine' 'twins loose button fps=60' \
    'twins first early left fps=12 --software' 'twins reduced early first fps=15' 'twins right fps=60'
include bakery ten 'ten keys' 'ten pad' 'ten touch large slow drag' 'ten slow drag --software' 'ten touch reduced --software' 'ten sailor'
include bakery handmade 'handmade touch swipe' 'handmade swipe reverse slow --software' 'handmade apron pad' 'handmade sailor touch slow large reduced'
include bakery grasp pin 'pin slow touch large apron' 'pin sailor' pastry 'pastry touch' 'pastry touch tablet' 'exchange drag' 'exchange pad' \
        'exchange swift' 'exchange touch' 'exchange hold'
include outside 'stall_view sweep --software' 'stall_view sweep around slow'
include outside drift contact_light 'contact_light slow --software' 'shoreprint fps=60' 'shoreprint fps=10 --software'
include outside 'air_portrait fps=16 red turn paper aperture' 'air_portrait hop fps=20 touch' 'air_portrait site=0 turn paper touch fps=10 --software aperture'
include outside 'air_portrait site=2 age=2.71 turn pad large' 'air_portrait hop shop bread --software fps=10 back' 'air_portrait lemon age=.229 fps=45 again'
include outside 'air_portrait red site=2 age=.341 fps=60 reduced back' 'air_portrait site=0 red age=1.567 fps=12 reduced turn hidden' 'air_portrait site=1 age=2.53 fps=30 pad paper --software'
include outside 'air_portrait hop shop fps=30 pad' 'air_portrait hop bread fps=60 touch paper large reduced aperture' 'air_portrait site=2 fps=26 age=.077 aperture'
include outside 'air_portrait hop fps=12 red reduced again pad aperture' 'iris fps=12 --software touch' 'iris pad fps=60 large'
include outside iris 'closeups point fps=12 reduced' 'closeups touch fps=24 --software' 'closeups others orbit' 'closeups pad fps=46'
include bakery 'anticipation close'
include outside 'two_shot part=morning x=-1.33 pivot fps=60 resume' 'two_shot part=morning x=-1.33 fps=10 pivot --software pad resume' 'two_shot part=picnic x=-1.221 pivot touch resume'
include outside 'two_shot part=morning x=-1.117 pivot fps=10 break' 'two_shot part=morning x=-1.33 break' 'two_shot part=morning x=-1.131 pivot fps=60 resume'
include outside 'two_shot part=cat angle=2.76 ordinary touch' 'two_shot part=cat angle=-.437 slope ordinary pad' 'two_shot part=cat angle=1.57 bread resume other'
include outside 'two_shot part=cat when=.431 fps=12 --software pad' 'two_shot part=cat when=2.14 touch reduced' 'two_shot part=morning x=-1.33 resume pad'
include outside 'two_shot part=morning x=-1.79 fps=10 --software resume touch' 'two_shot part=picnic x=-2.141 resume other' 'two_shot part=morning x=-2.571 large resume'
include outside 'two_shot part=picnic x=-1.649 fps=60 pad resume' 'two_shot part=cat angle=2.76 lane touch resume' 'two_shot part=cat touch fps=24'
include outside 'two_shot part=cat bread fps=60 pad resume' 'two_shot part=morning x=-1.978 fps=30 pad resume' 'two_shot part=picnic x=-2.031 fps=10 --software reduced resume'
include outside 'footfall fps=10 --software' 'footfall fps=30' 'footfall fps=60'
include outside 'brush_past fps=10 company' 'brush_past street fps=33' 'brush_past --software company fps=31'
include outside 'brush_past isle company fps=17' 'brush_past lane reduced --software fps=13' 'brush_past reverse poppy fps=60'
include outside 'brush_past delivery street fps=19' 'brush_past orchard street fps=25'
include outside 'seedflight fps=30 wait' 'seedflight day=2 pad sailor fps=24' 'seedflight day=2 touch apron fps=10 --software reduced'
include outside 'seedflight road fps=60' 'seedflight day=3 fps=12' 'seedflight day=3 fps=19 road --software'
include outside 'satchel fps=60' 'satchel fps=10 --software' washboard
include outside 'aquarelle guide album fps=20' 'aquarelle guide cat move pad fps=24' 'aquarelle guide empty jump touch skip --software reduced fps=10'
include outside 'aquarelle cat cancel fps=60' 'aquarelle leave empty fps=30'
include outside squint 'squint fps=10 apron reduced touch --software' 'squint fps=60 sailor pad'
include windpost 'airletter fps=10 reduced sailor touch large --software' 'airletter fps=60 pad album' \
        'airletter fps=13 apron touch album finger handover' 'airletter fps=12 leave cargo quick' \
        'airletter fps=23 pad apron handover quick cargo' little_beacon
include story 'tide_shells return' quiet_seat
include outside breeze 'breeze touch apron large fps=10 reduced --software' 'breeze sailor pad fps=60'
include outside 'stones vary n=7 gaps=3' 'stones fps=10 tray apron'
include outside 'seashore loop load' 'seashore tray loop fps=12' 'seashore loop fps=10 --software' 'seashore loop apron fps=60' 'seashore loop sailor fps=20'
include outside 'ramble smell' 'ramble pad letter fps=12 reduced --software' 'ramble touch flower large' 'ramble mother' 'ramble return fps=60'
include outside 'ramble pair soon' 'ramble pair pad mother fps=12 reduced' 'ramble pair touch soon flower large fps=10 reduced --software'
include outside 'paws flour' 'paws flour touch apron fps=10 reduced --software' 'paws angles' 'paws touch large angles reduced apron fps=10 --software' 'paws pad sailor angles fps=60'
include outside 'torrent drag approach' 'torrent drag touch loaf approach fps=10 --software' 'torrent pad apron reduced' 'torrent tap touch large sailor' 'torrent approach fps=60'
include outside flour 'flour fps=60' 'flour carry fps=10 --software'
include outside hamper 'hamper sailor fps=60' 'hamper apron fps=10 --software'
include outside harvest 'harvest fps=10' 'harvest fps=60 sides=4' picking 'picking touch other fps=10' 'picking fps=60'
include outside 'wind fps=10' 'wind fps=60' visits 'visits slow remove' gentle \
        'gentle slow touch' brood outing 'outing slow pad' 'outing morning large touch'
include outside 'shower jump lemon' 'shower jump' 'shower skip undo' 'shower slow touch large reload map far sea' 'shower reduced --software'
include story 'tea boat hold again shore' 'tea reduced slow place at=-6,20,4 shore' 'tea place at=-14,24,4 shore' 'tea boat ink=3 touch large slow pie' 'tea boat reduced pad' 'tea boat day=2'
include festival 'after boat touch ink=1' 'after boat day=7 pad slow' 'after boat ink=3 few --software'
include story 'tea hold' 'tea touch large slow roll' 'tea day=5 sailor pad fine' 'tea day=3 morning rain' \
        'tea --software reduced slow day=2 apron morning' 'tea day=4 hold pie' 'tea day=3 touch slow'
include garden 'bee remove pause cancel' 'bee turn=2 touch large slow' 'bee turn=4 fine pad' 'bee turn=6 other' \
        'bee turn=1 other slow --software night' 'bee turn=3 help slow' 'bee turn=5 day=3 morning' 'bee turn=7 apron reduced slow'
include garden 'honey from_garden night slow remove pause cancel' 'honey drag manual redo touch plan=0110' \
        'honey day=3 morning plan=0100 pad slow' 'honey plan=1010 slow touch large manual' \
        'honey day=4 morning plan=1100 pies apron slow' 'honey day=5 morning plan=0010 rolls sailor fine' \
        'honey day=6 morning little plan=1000 reduced --software slow' 'honey open slow'
include garden 'frock open slow' 'frock sales touch plan=0101 open slow' 'frock morning pad' \
        'frock bare slow touch' 'frock sweep views slow --software' 'frock sales plan=0000 slow'
include room prints 'prints slow touch large reduced --software' 'prints pad'
include room epilogue 'epilogue slow touch large reduced' curios 'curios touch large slow' 'curios pad'
include courier 'courier together' 'courier together duck slow'
include courier 'courier locked change_mind' 'courier touch large slow' \
        'courier pad slow default' 'courier fine' 'courier help' 'courier partial' \
        'courier reload' 'courier release' 'courier upstairs' 'courier upstairs partial slow'
for day in 2 3 4 5;do
    include festival "after day=$day" "after day=$day touch large slow few" \
        "after day=$day pad fine" "after day=$day reduced --software"
done
# A local day pass, a picture in the post, two days of trading and the
# hundredth customer. Explicitly cover all six possible delivery addresses.
include summer trip_notes 'borrowed empty' 'borrowed indoor pad reduced' 'borrowed touch large --software'
include summer 'travel_photo pad reduced' 'travel_photo indoor touch large' \
    'travel_photo pier' 'travel_photo flowerboat touch --software large' 'travel_photo theatre empty pad'
include summer 'clockwork_car day=3 unavailable' 'clockwork_car day=4 morning drag slow touch' \
    'clockwork_car day=5 family math' 'clockwork_car day=5 family again pad reduced --software slow' \
    'clockwork_car day=5 family early remember touch large emblem slow' 'clockwork_car day=5 family short pad' \
    'clockwork_car day=5 family ride morning slow'
include summer 'hundredth study guide touch large' 'hundredth pad leave sixth' \
    'hundredth timeout reduced --software' 'hundredth entrust' \
    'hundredth later guest=0 unmet' 'hundredth later guest=1 pad fps=12' \
    'hundredth later guest=2 print touch' 'hundredth later guest=3 reduced --software' \
    'hundredth later guest=4 minimal fps=60' 'hundredth later guest=5 leave sixth'
include summer 'two_dawns window' 'two_dawns four'
if ((${#tests[@]}==0));then
    echo "Usage: tools/test.sh [--list] [all or one of ${suites[*]}]" >&2
    exit 2
fi
if ((listing)); then
    for spec in "${tests[@]}"; do
        file="game/tests/${spec%% *}.gd"
        if [[ ! -f "$file" ]]; then echo "Missing scene $file" >&2; exit 1; fi
        printf '%s\n' "$spec"
    done
    exit 0
fi
logs="$PWD/build/logs/tests"
mkdir -p "$logs"
export XDG_DATA_HOME="$PWD/build/qa/scene-data"
export XDG_CONFIG_HOME="$PWD/build/qa/scene-config"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
if [[ ${SKIP_IMPORT:-0} != 1 ]];then
    "$GODOT" --headless --path game --import >"$logs/import.log" 2>&1 || { tail -20 "$logs/import.log";exit 1; }
fi
bad=0
total=0
for spec in "${tests[@]}"; do
    read -ra scene <<< "$spec"
    t=${scene[0]}
    log="$logs/${spec// /-}.log"
    code=0
    started=$SECONDS
    timeout "$LIMIT" "$GODOT" --headless --path game --script "res://tests/$t.gd" \
        -- "${scene[@]:1}" >"$log" 2>&1 || code=$?
    if [[ "$code" != 0 ]] || grep -qE '^(SCRIPT ERROR|ERROR|SHADER ERROR|FAIL(ED)?\b)' "$log"; then
        printf 'FAIL %-46s %3ds (%s)\n' "$spec" "$((SECONDS-started))" "$code"
        grep -m 3 -E 'ERROR|FAIL' "$log" || tail -3 "$log"
        ((bad+=1))
    else
        printf 'PASS %-46s %3ds\n' "$spec" "$((SECONDS-started))"
    fi
    ((total+=1))
done
printf '\n%s scene tests, %s failures in %ds. Logs: %s\n' "$total" "$bad" "$SECONDS" "$logs"
[[ "$bad" == 0 ]]
