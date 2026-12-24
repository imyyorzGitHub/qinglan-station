#!/usr/bin/env python3
"""Bundle tested exports, preserve native execute bits, and ship editable sources."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED, ZipInfo
import argparse, hashlib, shutil, stat
ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT/'build'
parser = argparse.ArgumentParser()
parser.add_argument('--out', type=Path, default=BUILD/'release')
parser.add_argument('--only', choices=('Windows-x64','Linux-x64','macOS','Web','Source'))
args = parser.parse_args()
dest = args.out.resolve()
dest.mkdir(parents=True, exist_ok=True)
start = (ROOT/'docs/开始游戏.txt').read_text(encoding='utf8')
launch = {
    'Windows-x64': 'Windows 64 位\n请完整解压，将 Qinglan.pck 与 Qinglan.exe 保持在同一文件夹，再运行 Qinglan.exe。\n这是未签名的测试版，部分设备可能限制运行。遇到系统拦截时可使用网页版。',
    'Linux-x64': 'Linux x86_64\n请完整解压，在文件夹内运行 ./Qinglan.x86_64 。请让 Qinglan.pck 与程序保持在同一目录。\n若解压器未保留运行权限，可在此目录运行 chmod +x Qinglan.x86_64 。',
    'macOS': 'macOS 通用版 · Apple 芯片及 Intel\n解压后打开“晴岚小站.app”。测试版仅本地签名，未经过 Apple 公证。\n若系统阻止启动，建议使用网页版。请保留系统的安全设置。',
    'Web': 'Web 本机运行版 · 需 Python 3.10 或更高版本，以及支持 WebGL 2 的浏览器\n完整解压，进入 Qinglan-Web 目录。保持终端窗口打开，执行下列命令。\n\n  python3 tools/serve.py --port 3000\n\nWindows 如已配置 py 命令，也可以运行 py -3 tools/serve.py --port 3000 。\n浏览器打开 http://127.0.0.1:3000/ 。勿直接双击 index.html 。\n退出游戏时回到终端按 Ctrl+C。许可证在 build/site/licenses 中。'
}
binaries = {
    'Windows-x64': ['win/Qinglan.exe', 'win/Qinglan.pck'],
    'Linux-x64': ['linux/Qinglan.x86_64', 'linux/Qinglan.pck']
}

def add(z, path, name, executable=False):
    if path.is_symlink() or not path.is_file():
        raise ValueError(path)
    meta = ZipInfo.from_file(path, arcname=name)
    meta.create_system = 3
    meta.external_attr = (stat.S_IFREG | (0o755 if executable else 0o644)) << 16
    meta.compress_type = ZIP_DEFLATED
    with path.open('rb') as src, z.open(meta, 'w') as dst:
        shutil.copyfileobj(src, dst, 1024*1024)

def sources():
    yield ROOT/'README.md'
    yield ROOT/'.gitignore'
    for sub in ('art', 'docs', 'game', 'licenses', 'tools', 'tests'):
        for p in sorted((ROOT/sub).rglob('*')):
            if not p.is_file(): continue
            if any(s.startswith('.') or s=='__pycache__' for s in p.relative_to(ROOT).parts): continue
            if p.suffix in {'.pyc','.log','.blend1','.avi','.zip','.pck','.tmp'}: continue
            if p.stat().st_size > 50*1024*1024: raise ValueError(p)
            yield p

def pack(name):
    archive = dest/f'Qinglan-{name}.zip'
    work = archive.with_suffix('.zip.new')
    base = f'Qinglan-{name}/'
    mode = 'w'
    if name=='macOS':
        # Leave the bundle and its signature completely intact.
        shutil.copyfile(BUILD/'mac/Qinglan.zip', work)
        base, mode = '', 'a'
    if name=='Source':base = 'Windrise/'
    with ZipFile(work, mode, compression=ZIP_DEFLATED) as z:
        if name=='Source':
            for p in sources():
                add(z,p,base+p.relative_to(ROOT).as_posix(),p.suffix=='.sh')
        else:
            instructions = launch[name]+'\n\n'+start
            z.writestr(base+'开始游戏.txt',instructions.replace('\n','\r\n').encode('utf-8-sig'))
            if name=='Web':
                web=BUILD/'site'
                add(z,ROOT/'tools/serve.py',base+'tools/serve.py')
                for item in ('index.pck','index.wasm','index.js','index.html'):
                    if not (web/item).is_file():raise FileNotFoundError(item)
                for p in sorted(web.glob('index.*')):
                    if p.suffix!='.gz':add(z,p,base+'build/site/'+p.name)
            for entry in binaries.get(name,[]):
                p=BUILD/entry
                add(z,p,base+p.name,p.suffix=='.x86_64')
            for p in sorted((ROOT/'licenses').glob('*.txt')):
                add(z,p,base+('build/site/' if name=='Web' else '')+'licenses/'+p.name)
    with ZipFile(work) as z:
        bad=z.testzip()
        if bad:raise ValueError('CRC '+bad)
        names=z.namelist()
        if len(set(names))!=len(names):raise ValueError('Duplicate entry')
        if any(Path(s).is_absolute() or '..' in Path(s).parts for s in names):raise ValueError('Invalid archive path')
        if name=='Source':
            assert 'Windrise/game/project.godot' in names
            assert all('Windrise/art/'+p+'.blend' in names for p in ('Qinglan','Freight'))
        if name=='Linux-x64':
            assert z.getinfo(base+'Qinglan.x86_64').external_attr>>16 & 0o111
    work.replace(archive)
    print(archive.name, len(names),'files',archive.stat().st_size,'bytes',flush=True)

for package in ([args.only] if args.only else [*launch,'Source']):pack(package)
lines=[]
for arc in sorted(dest.glob('Qinglan-*.zip')):
    sha=hashlib.sha256()
    with arc.open('rb') as f:
        for block in iter(lambda: f.read(2**20), b''):sha.update(block)
    lines.append(sha.hexdigest()+'  '+arc.name)
(dest/'SHA256SUMS.txt').write_text('\n'.join(lines)+'\n',encoding='ascii')
