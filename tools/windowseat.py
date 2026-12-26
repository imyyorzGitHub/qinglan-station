#!/usr/bin/env python3
"""Draw the real kitten on the roof during Web downloads.

Export time only. For the standalone preview use --standalone. No toolchain
besides Python is needed. The geometry and both animal shaders come from
the Godot project, so the state seen on the sill survives an art rebuild.
"""
from argparse import ArgumentParser
import json
from pathlib import Path
import re
import shutil
import struct
import zlib

ROOT = Path(__file__).resolve().parents[1]
WEB = ROOT/'web'
GAME = ROOT/'game'
PARTS = {'Wheat','Buckwheat','Kitten','Plume','Stare','Paw','Hind','EarR','EarL'}
WORDS = {5123:'H',5125:'I',5126:'f'}
WIDTH = {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}

def geometry(path, parts=None):
    d = path.read_bytes()
    magic, revision, size, length, tag = struct.unpack_from('<4sIII4s',d,0)
    assert magic == b'glTF' and revision == 2 and len(d) == size and tag == b'JSON'
    meta = json.loads(d[20:20+length])
    base = 28 + length
    def data(index):
        field = meta['accessors'][index]
        view = meta['bufferViews'][field['bufferView']]
        record = struct.Struct('<' + str(WIDTH[field['type']]) + WORDS[field['componentType']])
        offset = base + view.get('byteOffset',0) + field.get('byteOffset',0)
        stride = view.get('byteStride', record.size)
        for i in range(field['count']):
            yield record.unpack_from(d, offset+i*stride)
    for node in meta['nodes']:
        if 'mesh' not in node: continue
        name = node['name'].replace('_Marmalade','')
        if parts and name not in parts:continue
        assert not any(key in node for key in ('matrix','rotation','scale','translation'))
        entry, = meta['meshes'][node['mesh']]['primitives']
        columns = entry['attributes']
        color = meta['accessors'][columns['COLOR_0']]
        assert color['componentType']==5126 or (color['componentType']==5123 and color['normalized'])
        scale=65535. if color.get('normalized') else 1.
        verts = bytearray()
        ints = bytearray()
        def srgb(n):
            return max(0, min(255, round((1.055*(max(0.,n)/scale)**(1./2.4)-.055)*255)))
        for p,n,uv,c in zip(*(data(columns[k]) for k in ('POSITION','NORMAL','TEXCOORD_0','COLOR_0'))):
            # < 0.02 mm position error; keep paw-ring IDs and the ink mask.
            coords = [round(f*32767.) for f in p]
            normals = [round(max(-1.,min(1.,f))*127.) for f in n]
            rgba = [srgb(t) for t in c[:3]] + [round(c[3]*255./scale) if len(c)==4 else 255]
            verts += struct.pack('<hhhbbbB4Bxx', *coords, *normals,
                                 round(max(0.,min(1.,uv[1]))*255.), *rgba)
        for i, in data(entry['indices']):
            ints += struct.pack('<H',i)
        yield name, verts, ints

def pack():
    buffer = bytearray()
    layout = {}
    for file, subset in ((GAME/'assets/nature/companions.glb', PARTS),(WEB/'roof.glb',None)):
        for name, vertices, indices in geometry(file,subset):
            assert name not in layout
            off = len(buffer)
            layout[name] = [off,off+len(vertices),len(indices)//2]
            buffer += vertices+indices
            buffer += bytes((-len(buffer))%4)
    assert PARTS.issubset(layout)
    return layout,buffer

def between(text, first, last):
    return text.split(first,1)[1].split(last,1)[0]

GLSL = '#version 300 es\nprecision highp float;\nprecision highp int;\n'
INPUTS = '''
layout(location=0) in vec3 point;
layout(location=1) in vec3 N;
layout(location=2) in float v;
layout(location=3) in vec4 COLOR;
uniform mat4 MODEL_MATRIX, camera;
#define MODEL_NORMAL_MATRIX mat3(MODEL_MATRIX)
#define NORMAL N
#define CAMERA_POSITION_WORLD vec3(0.0,1.2,6.0)
#define UV vec2(0.,v)
'''
LIGHT = '''
out vec4 pixel;
#define CAMERA_POSITION_WORLD vec3(0.0,1.2,6.0)
const vec3 day_phase=vec3(0.,.19,0.);
const vec3 sun_v=vec3(-.51,.758,.407);
const vec2 sunshower=vec2(0.);
const vec3 girl_position=vec3(61.);
'''
def shaders(eye=False):
    """Adapt the Godot shader dialect. Leave fur, lids and highlights intact."""
    path = 'peridot' if eye else 'marmalade'
    code = (GAME/'shaders'/(path+'.gdshader')).read_text(encoding='utf-8')
    code = re.sub(r'(uniform\s+\w+\s+\w+)\s*=[^;]+;',r'\1;',code)
    head = code[code.index('uniform '):code.index('varying ')]
    vary = '\n'.join(row for row in code.splitlines() if row.startswith('varying '))+'\n'
    head = '\n'.join(row for row in head.splitlines() if row.startswith('uniform '))+'\n'
    vertex = between(code,'void vertex()', 'float spot(' if eye else 'void fragment()')
    vertex = vertex[vertex.index('{')+1:vertex.rindex('}')]
    vertex = vertex.replace('to_srgb(COLOR.rgb)','COLOR.rgb')
    source = GLSL + INPUTS + head + vary.replace('varying ','out ')
    if eye:
        source += 'float cheek('+between(code,'float cheek(', 'void vertex()')
    source += 'void main(){vec3 VERTEX=point;\n'+vertex
    source += 'gl_Position=camera*MODEL_MATRIX*vec4(VERTEX,1.);\n}\n'
    body = GLSL + LIGHT + head + vary.replace('varying ','in ')
    if eye:
        body += 'float spot('+between(code,'float spot(','void fragment()')
    else:
        body += 'float dot_seed('+between(code,'float dot_seed(', 'void vertex()')
    body += 'void main()'+between(code,'void fragment()', 'ALBEDO=' if eye else 'if(whale_signal.w')
    body += 'pixel=vec4(c,1.);}\n'
    return source,body

def bake(dest, standalone=False):
    dest.mkdir(parents=True, exist_ok=True)
    info, geometry_bytes = pack()
    packet = dict(layout=info, coat=shaders(), eyes=shaders(True))
    worker = "'use strict';\nconst art="+json.dumps(packet,separators=(',',':'))+";\n"
    worker += (WEB/'lithe.js').read_text(encoding='utf8') + '\n'
    worker += (WEB/'breeze.js').read_text(encoding='utf8')
    label = (WEB/'morning.ttf').read_bytes()
    sky = (WEB/'harbour.jpg').read_bytes()
    css = (WEB/'sill.css').read_text(encoding='utf8')
    script = (WEB/'landing.js').read_text(encoding='utf8')
    edition = '%08x'%zlib.crc32(worker.encode()+geometry_bytes+label+sky)
    (dest/'firstlight.js').write_text(worker,encoding='utf8')
    (dest/'sill.bin').write_bytes(geometry_bytes)
    for name in ['morning.ttf','harbour.jpg']:
        shutil.copyfile(WEB/name,dest/name)
    path = dest/'index.html'
    if standalone:
        html = (GAME/'shell.html').read_text(encoding='utf-8').split('<script src="$GODOT_URL"')[0]
        html = html.replace('$GODOT_HEAD_INCLUDE','') + '</body></html>\n'
    else:
        html = path.read_text(encoding='utf-8')
    marker = '<!-- WIND:TOP -->'
    assert marker in html and '<!-- WIND:START -->' in html
    html = html.replace(marker,'<style>\n'+css.replace('EDITION',edition)+'\n</style>')
    html = html.replace('<!-- WIND:START -->','<script>\n'+script.replace('EDITION',edition)+'\n</script>')
    path.write_text(html,encoding='utf8')
    print('Rooftop:',len(geometry_bytes),'bytes,',len(packet['layout']),'parts, edition',edition)

if __name__=='__main__':
    parser = ArgumentParser()
    parser.add_argument('--standalone', action='store_true')
    parser.add_argument('folder',type=Path,nargs='?',default=ROOT/'build/sill/prologue')
    config=parser.parse_args()
    bake(config.folder,config.standalone)
