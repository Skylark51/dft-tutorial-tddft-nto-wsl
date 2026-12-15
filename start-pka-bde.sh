#!/usr/bin/env bash
set -euo pipefail
command -v python3 >/dev/null || { echo 'Ubuntu python3 is required.' >&2; exit 2; }
python3 -B - <<'PY_LESSON'
import hashlib,io,json,os,urllib.request,zipfile
from pathlib import Path
url='https://github.com/Skylark51/dft-tutorial-tddft-nto-wsl/releases/download/pka-bde/pka-bde-manual-input.zip'
data=urllib.request.urlopen(url,timeout=60).read()
if hashlib.sha256(data).hexdigest()!='c4520221f7964252f50dcec8b8b13fec604b3106d242382d03aefcc55212fcde':raise SystemExit('Lesson ZIP checksum mismatch')
known=json.loads('{"start.sh":["3790ce3fe6f30dfd2d366b9c67e242bf64bd42acfd12f056452940201eb44873","4a0896dba6ecb7a2828b69662d1c994d47f90e59e42340804b2b50a4c5a92df9","c2fa506c1fc5ed242bc4418f342cd7ac8f5d862f52d02109a51619c9e3ba40ea"],"start.cmd":["3b863b209f591b76c4d471c730e65ada03db0860dafa1698b0f61b9680292199","a18331d60f92e78d60281199757096fa3a52b28d46f9ed514eabbca64f841254"],"SHA256SUMS.txt":["16bfef822c372cbd0a7ceb3d408849173da82c035fcce89fc847027422a7c0f8","489371a6b6f608b5d9f42464daf8fc7438d34f1631e3194eea84a49a1c3ceab5","37a46a49e4fb68fe7bb58161f66f388f1d611f49ed255759091dd2e7758f40a7"],"\uc2e4\uc2b5\uc548\ub0b4.md":["2663dfe6830ed874af103516024d0616fdac28e8f9b0b0e4564c0790b2276e51","b602fa1bad3d08aeed4fc8bf04e78dde7a5e5a62efb4edf441c081674efbc1f1"]}')
runtime={'g16','input.sh','start.sh','start.cmd','pka-bde-reference.json','SHA256SUMS.txt','실습안내.md'}
with zipfile.ZipFile(io.BytesIO(data)) as archive:
    entries=archive.infolist()
    if len(entries)!=13:raise SystemExit('Unexpected lesson file count')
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
exec bash ./start.sh
