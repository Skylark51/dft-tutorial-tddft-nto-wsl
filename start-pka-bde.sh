#!/usr/bin/env bash
set -euo pipefail
command -v python3 >/dev/null || { echo 'Ubuntu python3 is required.' >&2; exit 2; }
python3 -B - <<'PY_LESSON'
import hashlib,io,json,os,urllib.request,zipfile
from pathlib import Path
url='https://github.com/Skylark51/dft-tutorial-tddft-nto-wsl/releases/download/pka-bde/pka-bde-redirection.zip'
data=urllib.request.urlopen(url,timeout=60).read()
if hashlib.sha256(data).hexdigest()!='6637dc38eaf9cd47cca8638210df31f610eddf208a57f013e332853e59c01d29':raise SystemExit('Lesson ZIP checksum mismatch')
known=json.loads('{"start.sh":["3790ce3fe6f30dfd2d366b9c67e242bf64bd42acfd12f056452940201eb44873","4a0896dba6ecb7a2828b69662d1c994d47f90e59e42340804b2b50a4c5a92df9"],"start.cmd":["3b863b209f591b76c4d471c730e65ada03db0860dafa1698b0f61b9680292199","a18331d60f92e78d60281199757096fa3a52b28d46f9ed514eabbca64f841254"],"SHA256SUMS.txt":["16bfef822c372cbd0a7ceb3d408849173da82c035fcce89fc847027422a7c0f8","489371a6b6f608b5d9f42464daf8fc7438d34f1631e3194eea84a49a1c3ceab5"]}')
runtime={'g16','input.sh','start.sh','start.cmd','pka-bde-reference.json','SHA256SUMS.txt'}
with zipfile.ZipFile(io.BytesIO(data)) as archive:
    entries=archive.infolist()
    if len(entries)!=34:raise SystemExit('Unexpected lesson file count')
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
