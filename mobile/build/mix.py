"""Transcode only the game's own Sound recordings. Keep the musical edits
and the Mandarin take boundaries intact, including their lead-ins."""
from pathlib import Path
import math
import re
import subprocess as sp
from concurrent.futures import ThreadPoolExecutor

from geometry import GAME, HERE, HOMECOMING

CUES="dawn kitchen evening coda nocturne bunting porcelain".split()
AMBIENCE="harbor mill hearth".split()
FX="""runner walk1 walk2 walk3 walk4 flutter fluted bell chime tinkle tidebell peep
mew purr cry laugh horn gull stand advance letter knead drop pat plump
tap_shell land unhook parasol wisp cog1 cog2 cog3 jam sugarroll
powder thump spark peg strike peen2 peen4 punch icing roller pop ding coin
shaker fizz china ceramic clatter drawer paid stamp gust1 fold notepaper
pencil clipper fan1 fan2 fan3 crosshatch school shuffle
shutter crackle flaky pulley coo wingclap splash1 splash2 splash3 slide
whistle blow sprinkle catch thud latch hello lanyard""".split()
FX=sorted(FX)
assert len(FX)==len(set(FX))
VOICE=sorted((GAME/'assets/voices').glob('*.ogg'))
if HOMECOMING:
    import json
    # The music box only plays in the coach gallery in the full game.
    CUES.remove("porcelain")
    script=json.loads((HERE/"client/homecoming/voices.json").read_text())
    # This chapter has its own script. Do not ship dialogue for the old quests.
    VOICE=sorted(HERE/"art/homevoices"/(line[0]+".ogg")
                  for cast in script.values() for line in cast.values())


def files(work,short=False):
    # Music and ambience keep their original stereo placement. The mono
    # dialogue and short effects use Web Audio. One copy per recording.
    specs = [(GAME/'assets'/'sound'/(k+'.ogg'),
              48 if k in CUES else 36, 1 if k in FX else 2) for k in (FX if short else FX+AMBIENCE+CUES)]
    specs = [(k,36,1) for k in VOICE]+specs
    folder = work/'records'
    folder.mkdir(exist_ok=True,parents=True)
    def convert(spec):
        src,rate,channels = spec
        assert src.is_file(),src.name
        target=folder/f'{src.stem}_{channels}x{rate}.opus'
        if not target.is_file() or target.stat().st_mtime_ns<src.stat().st_mtime_ns:
            sp.run(['ffmpeg','-loglevel','error','-nostdin','-y','-i',src,'-map_metadata','-1',
                    '-ac',str(channels),'-ar','48000','-c:a','libopus','-b:a',str(rate)+'k','-application','audio',
                    '-vbr','constrained','-compression_level','10','-frame_duration','20',
                    '-fflags','+bitexact','-flags:a','+bitexact','-threads','1',target],check=True)
        return src.stem,target
    with ThreadPoolExecutor(3) as env:
        return list(env.map(convert,specs))


def resources(work):
    if not HOMECOMING:
        return {},files(work)
    # Decode each original stereo recording only once at build time.
    # Duration in source frames is authoritative. Encode the following
    # 80 ms too, including at the loop seam, so the player can cross-fade
    # consecutive decoders without restarting the track or stretching it.
    folder = work/"records"/"reels"
    folder.mkdir(exist_ok=True,parents=True)
    rate,lap = 48000,3840
    step = 6*rate
    schedule = {}
    parts = []
    for key in AMBIENCE+CUES:
        src = GAME/"assets"/"sound"/(key+".ogg")
        bitrate = 48 if key in CUES else 36
        pcm=sp.check_output(["ffmpeg","-loglevel","error","-nostdin","-i",src,
                "-ac","2","-ar",str(rate),"-f","s16le","-"])
        n=len(pcm)//4
        count=math.ceil(n/step)
        assert n>rate and n*4==len(pcm)
        schedule[key]=frames=[]
        pcm+=pcm[:4*lap]
        for j in range(count):
            start,end=n*j//count,n*(j+1)//count
            frames.append(end-start)
            name=key if j==0 else f"{key}_{j}"
            path=folder/f"{name}-{bitrate}-{n}-{count}-{lap}.opus"
            if not path.is_file() or path.stat().st_mtime_ns<src.stat().st_mtime_ns:
                sp.run(["ffmpeg","-loglevel","error","-nostdin","-y","-ac","2","-ar",str(rate),
                        "-f","s16le","-i","-","-map_metadata","-1","-c:a","libopus",
                        "-b:a",str(bitrate)+"k","-application","audio","-vbr","constrained",
                        "-compression_level","10","-frame_duration","20","-fflags","+bitexact",
                        "-flags:a","+bitexact","-threads","1",path],
                       input=pcm[4*start:4*(end+lap)],check=True)
            parts.append((name,path))
        assert sum(frames)==n
    return {"rate":rate,"lap":lap,"sheets":schedule},files(work,short=True)+parts


def levels():
    table=(GAME/'systems'/'soundscape.gd').read_text()
    return {k:round(10**(float(db)/20),3) for k,db in re.findall(r'"(\w+)"\s*:\s*(-[.\d]+)',table) if k in FX}


if __name__=='__main__':
    import sys
    _,tracks=resources(Path(sys.argv[1]))
    print(len(tracks),"takes",sum(path.stat().st_size for _,path in tracks),"bytes")
