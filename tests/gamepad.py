"""Drive the shipped Godot Web build through the W3C Gamepad interface.
This is a local integration test. It has no hooks in game code. Read the
final state by actually downloading and opening a printed ticket.
"""
from return_ticket import unpack_ticket

# Navigator returns a snapshot of standard-mapped controls at each poll.
# Omit haptic hardware; unavailable vibration must never block an action.
INSTALL = """
(() => {
    let axes=[0,0,0,0], btns=new Array(17).fill(0), connected=true;
    const sample=()=>({
        id:"Windbell Test Controller (STANDARD GAMEPAD)",
        index:0, connected:connected, mapping:"standard", timestamp:performance.now(),
        buttons:btns.map(value=>({value,pressed:value>.5,touched:!!value})), axes:axes.slice()
    });
    Object.defineProperty(navigator,"getGamepads",{value:()=>[connected?sample():null,null,null,null]});
    window.frameCount=0;
    function frame(){window.frameCount++; requestAnimationFrame(frame)}
    requestAnimationFrame(frame);
    window.holdButton=(n,state)=>btns[n]=state;
    window.setStick=(x,y)=>axes=[x,y,0,0];
    window.plug=(v)=>{
        connected=v;
        const e=new Event(v?"gamepadconnected":"gamepaddisconnected");
        Object.defineProperty(e,"gamepad",{value:sample()});
        window.dispatchEvent(e);
    };
})();
"""

def run(page, out, capture, record):
    def wait(n=4):
        page.evaluate("""n => new Promise(ok=>{
            const start=frameCount;
            function again(){if(frameCount>=start+n)ok();else requestAnimationFrame(again)}
            requestAnimationFrame(again)
        })""", n)

    def button(n, after=4):
        page.evaluate("n=>holdButton(n,1)", n)
        wait(3)
        page.evaluate("n=>holdButton(n,0)", n)
        wait(after)

    def several(commands, after=5):
        for n in commands:
            button(n)
        wait(after)

    def seconds(t):
        # The game integrates at most 115 ms on an over-long Web frame.
        return page.evaluate("""t=>new Promise(ok=>{
            let old=performance.now(),sum=0,frames=0;
            function play(x) {
                if(x>old)sum+=Math.min(.115,(x-old)/1000);
                old=Math.max(x,old);frames++;
                if(sum<t)requestAnimationFrame(play);else ok(frames)
            }
            requestAnimationFrame(play)
        })""", t)

    def ticket(name):
        button(9)     # Pause, then the third row down is the printing desk.
        several([13,13,13,0])
        capture(name+'-desk')
        with page.expect_download(timeout=68000) as download:
            button(3)
        target=out/(name+'.png')
        download.value.save_as(str(target))
        button(1)
        button(1)
        assert page.evaluate("localStorage.getItem('qinglan-windbell-1')") is None
        return unpack_ticket(target)

    # Standard button 3 is North, 13 is Down, 0 is South.
    several([3,13])
    capture('controller-station')
    button(0)
    seconds(3.56)
    capture('one-more')
    button(5)
    seconds(1.25)
    capture('one-split')
    tray=ticket('pastry')['tray']
    record('TALLY',tray)
    assert sorted(tray)==[0,0,1,1]
    button(3)
    seconds(1.91)
    capture('hold-tray')
    button(3)
    seconds(3.87)
    capture('hot-oven')
    # Set the right trigger just above the slack band after a big push.
    # Change it inside the frame callback, avoiding WebDriver overhead.
    ticks=page.evaluate("""()=>new Promise(ok=>{
        let frames=0,old=performance.now(),sum=0;
        holdButton(7,1);
        function play(now) {
            frames++;sum+=Math.max(0,Math.min(.115,(now-old)/1000));old=now;
            if(sum<.74)requestAnimationFrame(play);
            else {holdButton(7,.512);ok(frames)}
        }
        requestAnimationFrame(play)
    })""")
    seconds(.726)
    capture('half-pressed')
    record('Full trigger',ticks,'presentation frames')
    seconds(5.13)
    page.evaluate("holdButton(7,0)")
    capture('done')
    data=ticket('baked')
    record('RECEIPT', data['day'],data['phase'],data['tray'],data['warmth'])
    assert data['day']==1 and sorted(data['tray'])==[0,0,1,1]
    assert data['phase']==2 and data['warmth']==3
    button(9)
    page.evaluate("setStick(0,.83)")
    wait(3)
    page.evaluate("setStick(0,0)")
    wait(4)
    button(0)
    capture('sound')
    several([13]*5+[4])
    capture('rumble')
    page.evaluate('plug(false)')
    wait(7)
    capture('disconnected')
    page.evaluate('plug(true)')
    wait(5)
    button(1)
    capture('reconnected')
    assert page.evaluate("localStorage.getItem('qinglan-windbell-1')") is None
    record('WEB PASS standard gamepad, half trigger, gold bake, unplug and reattach')
