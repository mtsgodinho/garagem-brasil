#!/usr/bin/env python3
"""Build verified Windows/Linux exports and package Windows; no upload performed."""
from pathlib import Path
import hashlib
import os
import re
import struct
import subprocess
import sys
import zipfile
ROOT=Path(__file__).resolve().parents[1]
env=os.environ.copy()
for key,leaf in [('XDG_DATA_HOME','data'),('XDG_CONFIG_HOME','config'),('XDG_CACHE_HOME','cache')]:
    env[key]=f'/workspace/.runtime/godot/{leaf}'
    Path(env[key]).mkdir(parents=True,exist_ok=True)
def run(command):
    result=subprocess.run(command,cwd=ROOT,env=env,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=900)
    if result.returncode or re.search(r'(?m)^(ERROR:|SCRIPT ERROR:)',result.stdout):
        print(result.stdout[-18000:]); raise SystemExit(f'Build failed: {command} (exit={result.returncode})')
    print('PASS:', ' '.join(command[:4]),flush=True)
run([sys.executable,'tools/setup-godot.py'])
GODOT='/workspace/.runtime/tooling/Godot_v4.6.3-stable_linux.x86_64'
run([sys.executable,'tools/setup-export-templates.py'])
run([GODOT,'--headless','--path','.', '--editor','--import'])
run([sys.executable,'tools/verify-cloud.py'])
for platform,path in [('Windows Desktop','builds/windows/GaragemBrasil.exe'),('Linux Test','builds/linux/GaragemBrasil.x86_64')]:
    (ROOT/path).parent.mkdir(parents=True,exist_ok=True)
    run([GODOT,'--headless','--path','.', '--export-release',platform,path])
exe=ROOT/'builds/windows/GaragemBrasil.exe'
data=exe.read_bytes()
assert data[:2]==b'MZ'
pe=struct.unpack_from('<I',data,0x3c)[0]
assert data[pe:pe+4]==b'PE\0\0' and struct.unpack_from('<H',data,pe+4)[0]==0x8664
assert data[-4:]==b'GDPC','Embedded PCK missing'
version=re.search(r'config/version="([^"]+)"',(ROOT/'project.godot').read_text()).group(1)
folder=ROOT/'releases'
folder.mkdir(exist_ok=True)
archive=folder/f'GaragemBrasil-{version}-Windows-x64.zip'
readme=f'''GARAGEM BRASIL {version} - WINDOWS x64

1. Faca uma copia de seguranca da pasta de saves antes do primeiro teste.
2. Extraia todo o ZIP e abra GaragemBrasil.exe. Nao precisa de Godot ou Blender.
3. Escolha Jogar - mundo aberto para entrar no Bairro Aurora.

PRIMEIRO TESTE
J abre trabalhos. Escolha Entregador, siga o marcador amarelo e pare junto ao local.
E retira a encomenda; siga ao novo destino, pare e pressione E para receber no banco.
B abre banco/PIX simulado; depositos e saques exigem parar no banco.
L abre loja; compre/instale junto a oficina. M amplia o mapa.
Lixeiro: recolha as seis lixeiras e descarregue na reciclagem para receber.

CONTROLES
W ou seta para cima acelera, S ou seta para baixo freia/re.
A/D ou setas esquerda/direita viram, Espaco freio de mao, SHIFT nitro instalado.
E interage parado, C alterna camera, ESC pausa, P modo foto, F12 fotografa.
R chama guincho e encerra servico/corrida; motor zerado recebe assistencia basica 35%.
Reparo e recarga completos sao pagos. Corrida de rua custa R$ 200 e paga R$ 900.

SAVES 0.10
Saves anteriores sao lidos. Pecas ja instaladas sao reconhecidas na primeira migracao.
Copie antes esta pasta inteira: %APPDATA%\\Godot\\app_userdata\\Garagem Brasil
O perfil financeiro novo fica em cidade/profile.json; save visual e fotos continuam separados.
Saldo, inventario, equipamento, condicao e recorde sao salvos. Servico ativo nao e retomado.
Para voltar a 0.10 e depois testar migracao novamente, use a copia da pasta completa.

LIMITACOES
Primeiro bairro aberto offline; interacoes pelo carro. Sem caminhada, trafego civil,
caminhao de lixo ou adversarios. Empregos e crimes sao missoes ficticias simplificadas.
PIX e dinheiro existem somente no jogo. Esta nao e uma cidade completa.
Exportacao gerada e testada no Linux; execucao Windows precisa do teste do usuario.
Executavel sem assinatura digital.
'''

with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    z.write(exe,'GaragemBrasil.exe')
    z.writestr('LEIA-ME.txt',readme)
    assert z.testzip() is None
assert archive.stat().st_size<95*1024*1024,'Archive too large for GitHub Git upload'
sha=hashlib.file_digest(archive.open('rb'),'sha256').hexdigest()
(archive.with_suffix('.zip.sha256')).write_text(f'{sha}  {archive.name}\n')
print(f'PACKAGE: {archive.name} ({archive.stat().st_size//1024//1024} MiB); SHA-256 {sha}')
