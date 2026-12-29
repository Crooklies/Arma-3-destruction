"""Run with Python 3.9+ from this folder. Builds an uncompressed Arma addon."""
from pathlib import Path
import hashlib, struct, zipfile, re, io
root = Path('source/crz_impact')
out = Path('@CrumpleZoneNative/addons/crz_impact.pbo')
out.parent.mkdir(parents=True, exist_ok=True)
files = {p.name:p.read_bytes() for p in sorted(root.iterdir()) if p.suffix in ('.cpp','.sqf')}
config = files['config.cpp'].decode()
for name, data in files.items():
    if name.endswith('.p3d'): continue
    code = re.sub(r'"(?:[^"]|"")*"|//[^\n]*', '', data.decode())
    stack = []
    for c in code:
        if c in '([{': stack.append(c)
        if c in ')]}': assert stack.pop() == '([{'[')]}'.index(c)], name
    assert not stack and '"' not in code, name
    for fn in re.findall(r'CRZ_fnc_(\w+)', code):
        assert 'fn_'+fn+'.sqf' in files, fn
    if name.endswith('.sqf'): assert 'class '+name[3:-4]+' ' in config
prefix = (root/'$PBOPREFIX$').read_text().strip()
assert 'file = "\\'+prefix+'";' in config
def entry(name,method=0,size=0):
    return name.encode()+b'\0'+struct.pack('<5I',method,0,0,0,size)
blob = entry('',0x56657273)+b'prefix\0'+prefix.encode()+b'\0\0'
blob += b''.join(entry(n,0,len(d)) for n,d in files.items())+entry('')
blob += b''.join(files.values())
out.write_bytes(blob+b'\0'+hashlib.sha1(blob).digest())
# Read back the header, complete directory, each payload and the trailer.
f = io.BytesIO(out.read_bytes())
def string():
    buf=bytearray()
    while True:
        c=f.read(1)
        assert c
        if c==b'\0': return buf.decode()
        buf.extend(c)
assert f.read(21)==b'\0sreV'+bytes(16)
assert [string(),string(),string()]==['prefix','crz_impact','']
entries=[]
while True:
    key=string()
    method,orig,reserved,stamp,size=struct.unpack('<5I',f.read(20))
    assert method==orig==reserved==stamp==0
    if not key:
        assert size==0
        break
    entries.append((key,size))
assert {k:f.read(n) for k,n in entries}==files
assert f.read()==b'\0'+hashlib.sha1(blob).digest()
print('Checked',len(entries),'PBO entries, paths, function references, delimiters and checksum')
with zipfile.ZipFile('CrumpleZone_0.2_Native.zip','w',compression=zipfile.ZIP_DEFLATED) as z:
    for p in [out,out.parents[1]/'mod.cpp',Path('README.txt'),Path('build.py'),Path('checks.py'),root/'$PBOPREFIX$',*[root/n for n in files]]:
        z.write(p)
with zipfile.ZipFile('CrumpleZone_0.2_Native.zip') as z:
    assert z.testzip() is None
    assert z.read(out.as_posix())==out.read_bytes()
    print(z.namelist())
