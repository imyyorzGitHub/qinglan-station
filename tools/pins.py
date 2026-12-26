"""Light the little pinned barrel when a tine sounds. Uses only the
finished in-game music-box recording. The row is a visual position,
not a transcription, and is not used for generating sound.
Requires NumPy, SciPy and FFmpeg.
"""
import subprocess
from pathlib import Path
import json
import numpy as np
from scipy.signal import find_peaks

ROOT=Path(__file__).resolve().parents[1]
RATE=24000
song=ROOT/"game/assets/sound/porcelain.ogg"
p=subprocess.run(['ffmpeg','-v','error','-i',str(song),'-ac','1','-ar',str(RATE),'-f','f32le','-'],capture_output=True,check=True)
signal=np.frombuffer(p.stdout,np.float32)
window=1024
hop=120
frames=np.lib.stride_tricks.sliding_window_view(signal,window)[::hop]
spectrum=np.abs(np.fft.rfft(frames*np.hanning(window)))[:,6:218]
# Isolated transients against the last 30 ms of ringing.
diff=np.maximum(0,spectrum[5:]-spectrum[:-5])
flux=np.sqrt((diff**2).sum(axis=1))
peaks=find_peaks(flux,distance=31,prominence=flux.max()*.044)[0]
places=[]
for i in peaks:
    impact=diff[i]
    where=(np.arange(impact.size)*impact**1.6).sum()/(impact**1.6).sum()
    places.append((i,where))
bright=np.array([b for _,b in places])
marks=np.clip(np.interp(bright,np.percentile(bright,[3,91]),[1.,16.]),0.,17.)
rows=[[round(((i+5)*hop+window*.266)*1000/RATE),int(round(v)),int(round(flux[i]/flux.max()*100))] for ((i,_),v) in zip(places,marks)]
out=ROOT/'game/assets/props/pins.field'
out.write_text(json.dumps(rows,separators=(',',':'))+'\n',encoding='utf8')
print('Pegs:',len(rows),'first/last ms:',rows[0][0],rows[-1][0],'closest',min(np.diff([v[0] for v in rows])))
