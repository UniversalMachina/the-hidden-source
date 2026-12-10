"""Package the reviewed Windows folder and complete editable source, without tools/caches."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import hashlib

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / 'build'

def archive(target, files, prefix):
    with ZipFile(target, 'w', compression=ZIP_DEFLATED, compresslevel=6) as bundle:
        for path, relative in files:
            bundle.write(path, str(Path(prefix) / relative))
    with ZipFile(target) as bundle:
        bad = bundle.testzip()
        if bad:
            raise RuntimeError(f'Archive CRC failure: {bad}')
    print(f'{target.name}: {target.stat().st_size:,} bytes; CRC passed')

release = BUILD / 'LoveLoves'
archive(BUILD / 'LoveLoves-Windows-0.2.zip',
        [(p, p.relative_to(release)) for p in sorted(release.rglob('*')) if p.is_file()],
        'LoveLoves')
source = []
for path in sorted(ROOT.rglob('*')):
    if not path.is_file():
        continue
    relative = path.relative_to(ROOT)
    if relative.parts[0] in {'.git', '.godot', 'build'} or '__pycache__' in relative.parts:
        continue
    if len(relative.parts) > 1 and relative.parts[:2] in {('tools', 'godot'), ('tools', 'export')}:
        continue
    if path.suffix.lower() in {'.zip', '.tpz', '.tmp'}:
        continue
    source.append((path, relative))
archive(BUILD / 'LoveLoves-Source-0.2.zip', source, 'LoveLoves-Source')
checksums = []
for name in ['LoveLoves-Windows-0.2.zip', 'LoveLoves-Source-0.2.zip']:
    digest = hashlib.sha256((BUILD / name).read_bytes()).hexdigest()
    checksums.append(f'{digest}  {name}')
(BUILD / 'SHA256SUMS.txt').write_text('\n'.join(checksums) + '\n', encoding='ascii')
