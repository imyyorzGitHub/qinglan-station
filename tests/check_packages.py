"""Read-only post-build integrity checks. This does not execute foreign binaries."""
from pathlib import Path
import hashlib
import plistlib
import struct
import sys
import zipfile

dest = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/'build/release'
expected = {}
for row in (dest/'SHA256SUMS.txt').read_text(encoding='ascii').splitlines():
    digest,filename=row.split('  ')
    expected[filename]=digest
def unpack(fmt,data,offset=0):return struct.unpack_from(fmt,data,offset)[0]
def verify(package,verify_members):
    path=dest/f'Qinglan-{package}.zip'
    with path.open('rb') as f:
        sha=hashlib.sha256()
        for chunk in iter(lambda:f.read(2**20),b''):sha.update(chunk)
    assert expected[path.name]==sha.hexdigest(),path.name
    with zipfile.ZipFile(path) as z:
        assert not z.testzip()
        assert len(z.namelist())==len(set(z.namelist()))
        for key in ['Godot-MIT','Godot-ThirdParty','DejaVu','MaShanZheng-OFL','NotoCJK-OFL']:
            assert any(n.endswith('licenses/'+key+'.txt') for n in z.namelist()),key
        if package!='Source':
            pck=next(n for n in z.namelist() if n.endswith('.pck'))
            assert z.getinfo(pck).file_size>10**7
            with z.open(pck) as data:assert data.read(4)==b'GDPC'
        verify_members(z)
        print(f'{path.name}: hashes, CRCs, licenses and layout OK')

def linux(z):
    n='Qinglan-Linux-x64/Qinglan.x86_64'
    assert z.getinfo(n).external_attr>>16 & 0o111
    with z.open(n) as f:h=f.read(64)
    assert h[:6]==b'\x7fELF\x02\x01' and unpack('<H',h,18)==62
def windows(z):
    with z.open('Qinglan-Windows-x64/Qinglan.exe') as f:h=f.read(4096)
    index=unpack('<I',h,60)
    assert h[:2]==b'MZ' and h[index:index+4]==b'PE\x00\x00'
    assert unpack('<H',h,index+4)==0x8664 and unpack('<H',h,index+24)==0x20b
def mac(z):
    contents='晴岚小站.app/Contents/'
    info=plistlib.loads(z.read(contents+'Info.plist'))
    assert info['CFBundleIdentifier']=='org.qinglan.station'
    assert info['CFBundleShortVersionString']=='0.0.1'
    binary=contents+'MacOS/'+info['CFBundleExecutable']
    assert z.getinfo(binary).external_attr>>16 & 0o111
    with z.open(binary) as f:h=f.read(128)
    assert h[:4]==b'\xca\xfe\xba\xbe'
    cpus={unpack('>I',h,8+i*20) for i in range(unpack('>I',h,4))}
    assert cpus=={0x01000007,0x0100000c}
    assert contents+'_CodeSignature/CodeResources' in z.namelist()
def web(z):
    base='Qinglan-Web/build/site/'
    assert 'Qinglan-Web/tools/serve.py' in z.namelist()
    assert b'window.qinglanPickSave' in z.read(base+'index.html')
    for part in ['js','html','audio.position.worklet.js','audio.worklet.js','png','icon.png','apple-touch-icon.png','wasm']:
        assert z.getinfo(base+'index.'+part).file_size>100
    with z.open(base+'index.wasm') as f:assert f.read(4)==b'\x00asm'
def src(z):
    for path in ['game/project.godot','art/Freight.blend','art/Qinglan.blend','art/gouache.py',
                 'art/build_yard.py','art/build_village.py','docs/教学大纲.md','docs/handbook.html',
                 'game/core/linear.gd','game/lessons/book.gd','tests/check_solutions.py','tools/test.sh']:
        assert z.getinfo('Windrise/'+path).file_size>80,path
    for path in z.namelist():
        assert '/.godot/' not in path and '/build/' not in path
        assert not path.endswith(('.log','.new','.prev','summer-v1.json','.blend1','.env','.pyc'))
        assert not path.startswith('/') and '..' not in Path(path).parts

for pair in [('Linux-x64',linux),('Windows-x64',windows),('macOS',mac),('Web',web),('Source',src)]:
    verify(*pair)
print('Five packages verified.')
