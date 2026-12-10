"""Package the reviewed Windows folder and complete editable source, without tools/caches."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import hashlib
import argparse

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / 'build'
parser = argparse.ArgumentParser()
parser.add_argument('--version', default='0.3')
parser.add_argument('--release-dir', default='LoveLoves')
options = parser.parse_args()
version = options.version
if not version.replace('.', '').isdigit():
    raise ValueError('Version must contain only digits and dots')

def archive(target, files, prefix):
    with ZipFile(target, 'w', compression=ZIP_DEFLATED, compresslevel=6) as bundle:
        for path, relative in files:
            bundle.write(path, str(Path(prefix) / relative))
    with ZipFile(target) as bundle:
        bad = bundle.testzip()
        if bad:
            raise RuntimeError(f'Archive CRC failure: {bad}')
    print(f'{target.name}: {target.stat().st_size:,} bytes; CRC passed')

release = (BUILD / options.release_dir).resolve()
if not release.is_relative_to(BUILD.resolve()) or not release.is_dir():
    raise ValueError('Release folder must exist within build/')
archive(BUILD / f'LoveLoves-Windows-{version}.zip',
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
archive(BUILD / f'LoveLoves-Source-{version}.zip', source, 'LoveLoves-Source')
checksums = []
for name in [f'LoveLoves-Windows-{version}.zip', f'LoveLoves-Source-{version}.zip']:
    digest = hashlib.sha256((BUILD / name).read_bytes()).hexdigest()
    checksums.append(f'{digest}  {name}')
(BUILD / 'SHA256SUMS.txt').write_text('\n'.join(checksums) + '\n', encoding='ascii')
