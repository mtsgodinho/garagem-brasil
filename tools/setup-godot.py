#!/usr/bin/env python3
"""Install the project's pinned Godot build, verified against its official SHA-512."""
from pathlib import Path
import hashlib,json,urllib.request,zipfile
VERSION='4.6.3'
NAME=f'Godot_v{VERSION}-stable_linux.x86_64'
EXPECTED='a035258da32b77f966a5376f9fa29c30a6adde826a85ba918e1605bd1fc9823eba7d85f1dd5e748956bd2ba72827c0025ffa11bb82aec91128c407a2e723c99c'
ROOT=Path('/workspace/.runtime/tooling')
ROOT.mkdir(parents=True,exist_ok=True)
exe=ROOT/NAME
manifest=ROOT/'godot-verified.json'
if exe.exists() and manifest.exists():
    if hashlib.file_digest(exe.open('rb'),'sha512').hexdigest()==json.loads(manifest.read_text()).get('sha512'):
        print('Verified Godot 4.6.3 already installed');raise SystemExit(0)
archive=ROOT/(NAME+'.zip')
if not archive.exists() or hashlib.file_digest(archive.open('rb'),'sha512').hexdigest()!=EXPECTED:
    url=f'https://github.com/godotengine/godot-builds/releases/download/{VERSION}-stable/{NAME}.zip'
    with urllib.request.urlopen(url,timeout=90) as r: archive.write_bytes(r.read())
assert hashlib.file_digest(archive.open('rb'),'sha512').hexdigest()==EXPECTED,'Official Godot SHA-512 mismatch'
with zipfile.ZipFile(archive) as z: exe.write_bytes(z.read(NAME))
exe.chmod(0o755)
manifest.write_text(json.dumps({'version':VERSION,'sha512':hashlib.file_digest(exe.open('rb'),'sha512').hexdigest()}))
print('Official Godot 4.6.3 installed and verified')
