"""For the tour MP4 produced by tour.sh, keep Chinese captions selectable.

Some muxers enable the sole subtitle track even if its requested default
disposition is 0. Only the subtitle track's initial enable flag is adjusted.
"""
from pathlib import Path
from struct import unpack_from
import sys

def captions_optional(path):
    data=bytearray(path.read_bytes())
    def boxes(start,end):
        i=start
        while i+8<=end:
            size,tag=unpack_from('>I4s',data,i)
            if size<8 or i+size>end:raise ValueError('Expected an unfragmented short MP4.')
            yield i,tag,i+size
            i+=size
    entries=0
    for i,kind,n in boxes(0,len(data)):
        if kind!=b'moov':continue
        for j,track,m in boxes(i+8,n):
            if track!=b'trak':continue
            parts={key:(start,end) for start,key,end in boxes(j+8,m)}
            start,end=parts[b'mdia']
            h=next(off for off,key,lim in boxes(start+8,end) if key==b'hdlr')
            if data[h+16:h+20]==b'sbtl':
                index=parts[b'tkhd'][0]+11
                data[index]&=0xfe
                entries+=1
    if entries!=1:raise ValueError('Expected one subtitle track.')
    tmp=path.with_suffix('.tmp.mp4')
    tmp.write_bytes(data)
    tmp.replace(path)

if __name__=='__main__':captions_optional(Path(sys.argv[1]))
