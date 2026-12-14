#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
command -v python3 >/dev/null || { echo 'python3 is required in Ubuntu.' >&2; exit 2; }
python3 -B - <<'PY_LESSON'
import hashlib,io,urllib.request,zipfile
from pathlib import Path
url='https://github.com/Skylark51/dft-tutorial-tddft-nto-wsl/releases/download/pka-bde/pKa_BDE_%EC%8B%A4%EC%8A%B5.zip'
data=urllib.request.urlopen(url,timeout=60).read()
assert hashlib.sha256(data).hexdigest()=='5472f8f63e8a5328c9632d1ce436c32729acd92f274ad47187d6f125ea0bd780', 'Lesson ZIP checksum mismatch'
with zipfile.ZipFile(io.BytesIO(data)) as archive:
    entries=archive.infolist()
    for entry in entries:
        name=entry.filename
        if entry.is_dir() or '/' in name or '\\' in name or name in ('.','..'):
            raise SystemExit('Non-flat ZIP entry: '+name)
        target=Path(name)
        if target.is_symlink() or (target.exists() and (not target.is_file() or target.read_bytes()!=archive.read(entry))):
            raise SystemExit('Existing file differs; choose another existing lesson folder: '+name)
    for entry in entries:
        target=Path(entry.filename)
        if not target.exists():
            with target.open('xb') as stream: stream.write(archive.read(entry))
print('Verified lesson files in:',Path.cwd())
PY_LESSON
exec bash ./start.sh
