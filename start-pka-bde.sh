#!/usr/bin/env bash
set -euo pipefail
command -v python3 >/dev/null || { echo 'Ubuntu python3 is required.' >&2; exit 2; }
if python3 -B -c 'import hashlib;from pathlib import Path;assert hashlib.sha256(Path("g16").read_bytes()).hexdigest()=="ab4cf03d9fbb8d270f59b55041940367d2ccb7fe260c716dd1637a8c281cafe9";import json;m=json.loads(Path("pka-bde-reference.json").read_text());assert "hydrogen-opt-freq-bb" in m["jobs"]' 2>/dev/null; then
    exec bash ./start.sh
fi
python3 -B - <<'PY_LESSON'
import hashlib,io,json,os,urllib.request,zipfile
from pathlib import Path
url='https://github.com/Skylark51/dft-tutorial-tddft-nto-wsl/releases/download/pka-bde/pKa_BDE_.zip'
data=urllib.request.urlopen(url,timeout=60).read()
if hashlib.sha256(data).hexdigest()!='9ddfe37e58d5b5a7c50dc119574e2b1e74909d24cbeeedf53ee48652a7f5ec5a':raise SystemExit('Lesson ZIP checksum mismatch')
known=json.loads('{"start.sh":["3790ce3fe6f30dfd2d366b9c67e242bf64bd42acfd12f056452940201eb44873","4a0896dba6ecb7a2828b69662d1c994d47f90e59e42340804b2b50a4c5a92df9","c2fa506c1fc5ed242bc4418f342cd7ac8f5d862f52d02109a51619c9e3ba40ea","b415da8b132dec0627d0e9343061b46673c2c769dfdcdbbb67e0d1d2d150b62c","24076d24b53bb24665d6663e376e8879f38872d04aa2d2cc249153dc877ee983","1ee78a91c237898085d9145f433cc4a4f3d80db83a86aca81f555e124494b21c"],"start.cmd":["3b863b209f591b76c4d471c730e65ada03db0860dafa1698b0f61b9680292199","a18331d60f92e78d60281199757096fa3a52b28d46f9ed514eabbca64f841254"],"SHA256SUMS.txt":["16bfef822c372cbd0a7ceb3d408849173da82c035fcce89fc847027422a7c0f8","489371a6b6f608b5d9f42464daf8fc7438d34f1631e3194eea84a49a1c3ceab5","37a46a49e4fb68fe7bb58161f66f388f1d611f49ed255759091dd2e7758f40a7","b7033ba304245ba7ba0e9e11b82f8abffe2770afda956acfe72f23c1ca849613","549448afa932ea547db4ec07b7bbfbd0f4a2adfbd733237a650df43672862bad","3fdff4f66d0f9d29d55da4ab7eb521cb6ab73364bac134e2923912a836e21e78"],"\uc2e4\uc2b5\uc548\ub0b4.md":["2663dfe6830ed874af103516024d0616fdac28e8f9b0b0e4564c0790b2276e51","b602fa1bad3d08aeed4fc8bf04e78dde7a5e5a62efb4edf441c081674efbc1f1","627cbc79e7f88e29ff1e30260106d87dc0b644c06360741ff5e7d53b54fdfa16","9b985933cd06303df014333d583bb415f656d644470f285a0af48723ee206289","377eb28f37ad4f72b7dd2e78df803104d36c4ecc1cc935cf167e1e273353c92f"],"g16":["55b3612cee49b38ffe882a341b2ec2cb3201e37271b2df9b7f6baed428e24975","5469cd1bd73ce9194db042d528946bc0fded82222e1cea91c63e69144f2acfae"],"pka-bde-reference.json":["f05cef5c477ace525704c69cb68ec2d9b4fb679f55de443aa7a24af0da839076","ae3692489878b00da331298cdbaf0721f9d493eb2011d9e54e6780ab2bace949"]}')
runtime={'g16','input.sh','start.sh','start.cmd','pka-bde-reference.json','SHA256SUMS.txt','실습안내.md'}
with zipfile.ZipFile(io.BytesIO(data)) as archive:
    entries=archive.infolist()
    if len(entries)!=35:raise SystemExit('Unexpected lesson file count')
    replacements=[]
    for entry in entries:
        name=entry.filename
        if entry.is_dir() or '/' in name or '\\' in name or name in ('.','..'):
            raise SystemExit('Non-flat ZIP entry: '+name)
        target=Path(name)
        incoming=archive.read(entry)
        if target.is_symlink() or (target.exists() and not target.is_file()):
            raise SystemExit('Existing path is not a regular lesson file: '+name)
        if not target.exists():replacements.append((target,incoming,False));continue
        current=target.read_bytes()
        if current==incoming:continue
        if name in runtime:
            if hashlib.sha256(current).hexdigest() not in known.get(name,[]):
                raise SystemExit('Existing runtime differs; original preserved: '+name)
            replacements.append((target,incoming,True))
        else:
            print('Preserved existing student file:',name)
    # Check every conflict before writing. Existing student inputs and outputs
    # are never replaced; only recognized old launchers/checksums are upgraded.
    for target,incoming,upgrade in replacements:
        if upgrade:target.write_bytes(incoming)
        else:
            with target.open('xb') as stream:stream.write(incoming)
print('Verified lesson files in:',Path.cwd())
PY_LESSON
python3 -B - <<'PY_HYDROGEN_NAMES'
import json,hashlib
from pathlib import Path
names={'hydrogen-svp':'hydrogen-opt-freq','hydrogen-tzvpp':'hydrogen-opt-freq-bb'}
def rename_text(t):
    for old,new in names.items(): t=t.replace(old,new)
    return t
p=Path('pka-bde-reference.json')
m=json.loads(p.read_text(encoding='utf-8'))
moves=[]
for old,new in names.items():
    for ext in ('inp','out','chk'):
        source=Path(old+'.'+ext);target=Path(new+'.'+ext)
        if source.exists():
            if source.is_symlink() or target.exists() or target.is_symlink():
                raise SystemExit('Filename conflict; files preserved: '+str(target))
            moves.append((source,target,ext))
for source,target,ext in moves:
    source.rename(target)
    if ext=='inp': target.write_text(rename_text(target.read_text(encoding='utf-8')),encoding='utf-8',newline='\n')
    if ext=='chk':
        try:
            marker=json.loads(target.read_text(encoding='utf-8'))
        except (ValueError,UnicodeError): continue
        if marker.get('marker')=='DFT pKa BDE educational checkpoint v1':
            marker['job']=names.get(marker['job'],marker['job'])
            target.write_text(json.dumps(marker,sort_keys=True),encoding='utf-8')
for old,new in names.items():
    if old in m['jobs']:
        item=m['jobs'].pop(old);item['input']=rename_text(item['input']);m['jobs'][new]=item
p.write_text(json.dumps(m,ensure_ascii=False,indent=2)+'\n',encoding='utf-8',newline='\n')
for name in ('g16','실습안내.md'):
    p=Path(name);t=rename_text(p.read_text(encoding='utf-8'))
    if name=='g16':
        t=t.replace("model = 'ub3lyp/def2svp' if job.endswith('-svp') else 'ub3lyp/def2tzvpp'","model = 'ub3lyp/def2svp' if job == 'hydrogen-opt-freq' else 'ub3lyp/def2tzvpp'")
    p.write_text(t,encoding='utf-8',newline='\n')
p=Path('SHA256SUMS.txt');lines=[]
for line in p.read_text(encoding='utf-8').splitlines():
    _,name=line.split('  ',1);name=rename_text(name)
    lines.append(hashlib.sha256(Path(name).read_bytes()).hexdigest()+'  '+name)
p.write_text('\n'.join(lines)+'\n',encoding='utf-8',newline='\n')
print('Hydrogen inputs: hydrogen-opt-freq.inp / hydrogen-opt-freq-bb.inp')
PY_HYDROGEN_NAMES
exec bash ./start.sh
