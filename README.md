# Garagem Brasil

Protótipo 0.12.1 em **Godot 4.6.3 / GDScript**, renderer **Compatibility**.
A garagem e a personalização foram aprovadas pelo usuário no Windows. O usuário confirmou o salvamento e pediu mais semelhança com fotos reais. Esta entrega adiciona **oficina equipada, preparação do motor, nitro, danos, reparo, menu e configurações**, preservando personalizações e saves. O objetivo futuro é correr pela cidade e comprar peças com prêmios das corridas.

## Jogar no Windows

1. Na pasta [releases](releases/), baixe **GaragemBrasil-0.12.1-Windows-x64.zip**.
2. Extraia o ZIP inteiro e abra **GaragemBrasil.exe**. Não precisa instalar Godot ou Blender.
3. Escolha **Jogar • mundo aberto** para entrar no Bairro Aurora, **Garagem • personalizar** para ver a oficina ou **Pista de testes** para treino livre.

Exportação x64 com recursos embutidos, sem assinatura digital. O pacote foi gerado no Linux; sua execução no Windows ainda precisa do teste do usuário. A versão Linux exportada é usada nos testes locais. Não apagar saves ao atualizar.

Para editar o projeto, instale [Godot 4.6.3 Standard](https://godotengine.org/download/archive/4.6.3-stable/), extraia o código-fonte, importe **project.godot** e pressione **F5**. **F6** com `garage.tscn` abre a garagem diretamente.

## Atualização 0.12.1 — dirigir com setas

Cidade e pista de testes aceitam **WASD ou setas**: W/↑ acelera, S/↓ freia e dá ré, A/← vira à esquerda e D/→ à direita. Durante a direção, as setas ficam reservadas ao carro; não navegam na interface nem alteram a câmera. Em painéis/pausa o carro continua bloqueado e a interface pode usar as setas normalmente. Os saves permanecem compatíveis com a 0.12.0.

## Novidade 0.12.0 — Bairro Aurora, economia e empregos

Primeiro bairro aberto de aproximadamente 600 × 600 m: ruas, prédios, praça, oficina, banco, mapa e objetivos. Você joga no carro atual. **J** abre empregos; **E**, parado junto ao marcador amarelo, coleta, embarca ou entrega; **M** amplia o mapa. **B** abre banco/PIX e **L** a loja. A tecla **R** chama o guincho e encerra a atividade; **ESC** pausa.

O jogador começa com **R$ 250 em espécie e R$ 1.500 no banco**. Depósitos e saques exigem parar no banco; PIX é simulado para contas dos serviços do bairro. Saldo, peças, equipamento, condição e pagamentos ficam no perfil financeiro local, separado do save visual. Peças da 0.10 são reconhecidas na primeira migração.

Trabalhos: entregador, motorista de aplicativo e lixeiro recebem no banco. A coleta leve usa o carro: esvazie seis lixeiras e descarregue na reciclagem. Sacos somem ao coletar e reaparecem com o tempo. Há missões fictícias de tráfico/roubo com pagamento em espécie e atenção policial. A viatura faz patrulha/perseguição básica e pode aplicar multa.

A corrida de rua exige **R$ 200 em espécie**, começa na oficina, conta 3/2/1 e pede oito checkpoints em ordem. Paga R$ 900 ao concluir e salva o melhor tempo. É contra o relógio, ainda sem adversários. Painéis e modo foto congelam a simulação.

Preparações e nitro são comprados na loja, com inventário persistente. Reparo e recarga são pagos; assistência básica do guincho restaura 35% quando o motor zera, sem recarregar nitro. Pintura e acessórios visuais continuam livres no estúdio.

Confira [regras, preços, arquitetura, testes e limitações](docs/REVISAO_ECONOMIA.md). Esta é uma primeira área aberta, com objetos/personagens simplificados; ainda sem caminhada, tráfego civil, caminhão de lixo ou interiores comerciais. Serviços ativos e posição não são retomados ao reabrir; saldo, peças e recorde são preservados.

## Novidades 0.10.0 — oficina, desempenho, nitro e reparo

A garagem agora tem bancada e painel com chaves/ferramentas, morsa, armários com gavetas, estantes de caixas, carrinho de ferramentas, pneus, compressor, tambores, macaco, extintor e mesa com computador/cadeira. Objetos são cenográficos e ficam fora da plataforma central. Arraste para girar a câmera e ver os diferentes cantos.

A nova aba **Desempenho** oferece Original, Rua, Esportivo e Competição, aumentando aceleração e limite de velocidade. Ative **Instalar nitro**, entre na pista e segure **SHIFT + W** em movimento. A carga é finita e aparece no HUD.

Colisões com barreiras causam danos conforme a força do impacto: reduzem desempenho e deixam amassado/riscos no capô. Com estado zero o motor não acelera. **Reparar (parado)** na pista ou **Reparar e recarregar nitro** na garagem recupera o veículo e a carga. **R** somente reposiciona. Danos, carga e preparação são salvos.

Menu principal com acesso à garagem, pista, configurações e saída. Configurações persistem resolução, tela cheia, qualidade e volume geral. Alterações de tela têm confirmação de 15 segundos; sem confirmar, o jogo restaura a configuração anterior.

Preparações e serviços estão gratuitos no protótipo. Esses recursos começaram a ser implementados na 0.12.0; consulte o status atual acima e a documentação de revisão.

## Novidade 0.8.0 — filtros, roncos e peças baixas

Em **Motor / som**, role o painel: há quatro filtros, ronco Automático pelo filtro e quatro perfis manuais, volume e **Ouvir prévia (W para acelerar)**. O som é sintetizado e varia durante a direção; não usa gravações reais ou pagas.

Em **Exterior**, escolha dianteiro, traseiro e saia lateral independentemente. Cada um tem opção **Baixo • arrasta no chão**, com borda no nível do piso conforme o rebaixamento. É contato visual, sem simulação de raspagem/desgaste.

[Instruções e roteiro de teste](docs/FILTROS_RONCOS_E_KITS_BAIXOS.md). Tudo é salvo; a versão nova precisa de teste visual e auditivo no Windows. Pista e modo foto também estão incluídos.

## Novidade 0.7.0 — dirigir e fotografar

No rodapé, **Testar carro** abre a estrada de 2,4 km com seu carro personalizado. **W** acelera, **S** freia/dá ré, **A/D** viram, **Espaço** freia, **C** alterna câmera e **ESC** abre o menu. **R** reposiciona. Use **Voltar à garagem** para retornar com suas modificações.

**Modo foto** ou **P** abre a câmera orbital na garagem e na pista. **F12** ou Fotografar salva PNG sem interface; **Abrir pasta** mostra os arquivos, **TAB** oculta os controles e **P/ESC** retorna. Na pista, o carro fica congelado enquanto você fotografa. Fotos no Windows: `%APPDATA%\Godot\app_userdata\Garagem Brasil\photos`.

[Instruções detalhadas e roteiro de teste](docs/PISTA_E_FOTOS.md). A condução é arcade e a pista é simples; a versão nova ainda precisa de teste no Windows. Fotos locais não são enviadas automaticamente ao GitHub.

## Personalização: como usar

O painel à direita tem dez categorias: Pintura, Rodas, Vidros, Aberturas, Motor / som, Interior, Exterior, Adesivos, Suspensão e Desempenho. As mudanças aparecem imediatamente, sem botão de confirmação:

- **Pintura:** clique na amostra grande para escolher qualquer cor, ou em uma das seis cores rápidas. Selecione Brilhante, Metálica ou Fosca e ajuste o brilho.
- **Rodas:** escolha um dos dez desenhos, clique na amostra para mudar a cor e ajuste o aro de 13 a 17 polegadas. As quatro rodas mudam juntas. O diâmetro externo do pneu permanece igual; o perfil muda para acomodar o aro.
- **Vidros:** escolha Sem película, Clara, Média, Escura, Extremamente escura ou Espelhada. O tipo define uma intensidade inicial; o slider permite ajustar. Sem película desativa o slider. A intensidade é apenas visual. A espelhada usa reflexos do ambiente de estúdio e não reflete todos os objetos da garagem.

## Portas, capô, motor, som e interior

- **Aberturas:** ligue/desligue Porta esquerda, Porta direita, Capô ou Porta-malas. Use Abrir tudo / Fechar tudo para controlar as quatro peças. Este hatch provisório tem duas portas laterais.
- **Motor / som:** ative Filtro esportivo, Kit turbo visual e Barra de amarração. As peças aparecem no cofre e o capô abre automaticamente ao trocar uma opção. **Ver motor** também aproxima a câmera.
- Na mesma categoria, role o painel para baixo se necessário e escolha Sem caixa, Compacta (1 subwoofer), Dupla (2) ou Paredão compacto (4 falantes). **Ver porta-malas** abre a tampa e enquadra a traseira.
- **Interior:** escolha Tecido, Couro sintético ou Esportivo bicolor. Há cores independentes para bancos e painel/portas. No bicolor, as laterais dos bancos usam a cor do interior. **Ver interior** abre as portas e aproxima a câmera.
- **Restaurar câmera** ou R retorna à vista geral, inclusive depois de usar os botões de detalhe.

Os filtros e o turbo dessa aba são visuais; a preparação da aba Desempenho altera potência; o ronco do motor agora é sintetizado e ajustável. As caixas do porta-malas ainda não reproduzem áudio. O interior e a geometria continuam simplificados. Ao reabrir o jogo, as peças começam fechadas; as escolhas de acessórios e cores são preservadas.

## Salvamento: como usar

A versão atual mostra **ESTÚDIO 10 / OFICINA E CORRIDAS** e o botão **Salvar modificações** abaixo das abas.

- Ao parar de alterar uma opção por 0,6 segundo, o jogo salva automaticamente. O rodapé indica alterações pendentes, sucesso ou falha.
- O botão **Salvar modificações** grava imediatamente.
- **Sair** e o X da janela do jogo tentam gravar qualquer alteração pendente antes de fechar. Se falhar, o jogo oferece Voltar ou Sair sem salvar.
- Ao abrir novamente, cor, acabamento, brilho, desenho/cor/aro das rodas, tipo/intensidade da película, peças do motor, caixa de som, estofado e cores do interior são carregados e aparecem tanto no carro quanto nos controles.
- Não precisa de Internet, conta ou banco de dados. A pista de teste está disponível pelo botão Testar carro.

No Windows, os dados ficam em `%APPDATA%\Godot\app_userdata\Garagem Brasil\garagem\customization.json`. Para abrir a pasta, pressione **Win+R**, cole `%APPDATA%\Godot\app_userdata\Garagem Brasil\garagem` e pressione Enter. Não é necessário editar esse arquivo para jogar.

O formato atual (schema 5) lê saves dos schemas 1 a 4, mantendo pintura/rodas/vidros e usando padrões para as novas opções. O jogo mantém `.bak` com a versão válida anterior. Se o principal estiver inválido, tenta esse backup; se ambos forem inválidos, abre com os padrões e mostra um aviso. Arquivos inválidos ou incompatíveis são preservados como `.invalid-<data>.json` antes de uma nova gravação. Falha em preservar ou gravar interrompe o salvamento e mantém o estado pendente.

O arquivo é compartilhado pelas cópias do projeto com o nome Garagem Brasil no mesmo usuário Windows: extrair uma versão nova em outra pasta não deve apagar as escolhas já salvas. As escolhas feitas na versão anterior sem salvamento não podem ser recuperadas automaticamente.

## O que testar para aprovar esta entrega

1. Abra a versão que mostra **ESTÚDIO 10 / OFICINA E CORRIDAS**.
2. Escolha uma cor diferente, acabamento e brilho; troque modelo, cor e tamanho das rodas; escolha uma película e intensidade.
3. Teste abrir/fechar todas as peças; selecione peças de motor, uma caixa de som, estofado e cores do interior.
4. Clique em **Salvar modificações** e confira a mensagem verde **Modificações salvas neste computador**.
5. Clique em **Sair**; no editor, pressione **F5** novamente.
6. Confira se todas as escolhas voltaram no carro e nas abas, com a mensagem **Modificações carregadas**.
7. Faça outra mudança, espere a confirmação automática e repita Sair/F5 sem clicar em Salvar.

Não use o botão de parada forçada do editor para este teste: ele pode encerrar o processo antes de uma alteração pendente ser gravada. O fluxo de fechamento normal é Sair ou o X da janela do jogo.

Verificações de personalização que continuam disponíveis:

- Trocar pintura e acabamento com o carro visível; experimentar uma cor escura e uma clara.
- Comparar os cinco desenhos de rodas e os aros 13 e 17, girando a câmera para ver os dois lados.
- Trocar a cor das rodas sem alterar a pintura do carro.
- Comparar todos os tipos de película e arrastar a intensidade; verificar interior visível sem película e oculto com película muito escura.
- Arrastar sliders e abrir seletores sem que a câmera gire; girar a câmera arrastando diretamente na cena.
- Conferir se o painel e seus textos cabem na janela do seu computador.

O hatch agora usa uma **malha GLB original de estudo**, criada no Blender com carroceria curva, arcos de roda, faróis com refletores e interior arredondado. A estrutura tem cerca de 3,92 m de comprimento e 1,68 m de largura, sem retrovisores. Não é uma reprodução fiel do Volkswagen Gol G3 e não utiliza modelo pago. Vidros, carroceria, interior simplificado, faróis, lanternas, para-choques, retrovisores e quatro rodas são peças separadas. A fidelidade visual ainda não foi aprovada.

## Tunagem externa 0.6.0

- **Exterior:** para-choques Original, Esportivo ou Touring (dianteiro e traseiro juntos); para-lamas Original, Alargador discreto ou Wide body; kit Sem kit, Saias e lip ou Aero completo. O aerofólio acompanha a tampa traseira.
- **Sinaleiras:** na mesma categoria Exterior, escolha Original, Fumê, Cristal ou Vermelha. São opções visuais, sem simulação elétrica nesta entrega.
- **Adesivos:** faixa lateral, listras duplas no capô/teto ou número 06 nas portas; cor livre. As partes nos painéis móveis acompanham sua abertura. Não há importação de imagens externas nesta versão.
- **Suspensão:** rebaixamento visual de 0 a 6 cm em passos de 0,5 cm. Rodas ficam no piso; a carroceria, motor e peças móveis descem juntos. As aberturas dos para-lamas e caixas internas são ajustadas para preservar espaço para os pneus. Isso é uma aproximação visual, sem suspensão dinâmica ou alteração da física.
- **Rodas:** dez modelos, com cinco novos (rally, multirraios, malha cruzada, três raios e aero). Cor livre e tamanhos 13–17 permanecem disponíveis.
- **Cores:** 18 amostras rápidas na Pintura, além do seletor livre para carroceria, rodas, adesivos e interior. Role dentro do painel para ver opções que não couberem na janela.

Tudo é salvo automaticamente. O schema 3 mantém leitura dos saves anteriores, aplicando padrões às novas opções. Não apague seus arquivos de salvamento ao atualizar.

Os acessórios novos são estudos procedurais próprios; não representam peças reais licenciadas. Para testar: compare cada opção, abra portas/capô/tampa com adesivos e aero, experimente altura 0/3/6 cm e confirme que as escolhas voltam após Sair/F5.

Ideias para as próximas entregas: pista e direção, modo foto, perfis de montagens, faróis/setas funcionais, cambagem/espaçadores, som do motor/escapamento e outros veículos (Celta, Uno, Palio). Pista/direção e modo foto foram posteriormente autorizados e implementados na versão 0.7.0; as outras ideias continuam planejadas.

## Revisão visual 0.5.0

Carroceria, teto, capô e para-lamas usam superfícies curvas; faróis têm carcaça, lente e refletores separados. Para-choques, frisos, retrovisores, volante, painel e bancos foram remodelados. Pneus têm laterais arredondadas e sulcos, com contato ajustado à plataforma. O estúdio usa luz neutra, reflexos de painéis, sombra de contato, microtexturas de 256 px e MSAA 2x em Compatibility.

O modelo continua com **duas portas**, e sua fidelidade ainda precisa de aprovação. A foto prata enviada mostra quatro portas; não foi feita uma conversão para quatro portas nesta etapa. Não é fotorealismo nem digitalização de um veículo real. Os materiais de motor e caixas continuam simplificados.

A nova versão lê o mesmo arquivo de salvamento; não é necessário apagar ou editar seus dados. Confira se as escolhas antigas aparecem e teste as quatro aberturas. A aparência antiga foi preservada no histórico Git e nas imagens da linha do tempo.

Blender é necessário apenas para editar/regenerar a fonte. Veja [a documentação do modelo](assets/vehicles/gol_study/README.md). No Windows, importe a pasta nova e aguarde o Godot importar o GLB antes de pressionar F5.

## Desenvolvimento na nuvem

O ambiente disponível tem Godot 4.6.3 e Blender 4.3.2. Não são necessários pacotes externos para esta entrega. O script abaixo usa diretórios graváveis para os dados do Godot:

```bash
cd /workspace/garagem-brasil
./tools/godot-cloud.sh --headless --editor --import
python3 tools/verify-cloud.py
./tools/godot-cloud.sh --headless --quit-after 120
```

Para editar em um ambiente com display: `./tools/godot-cloud.sh --editor`.
O teste gráfico `tests/render_capture.gd` requer display X11/OpenGL no Linux e grava uma imagem com nome único em `/workspace/.runtime/`; não deve ser usado como comando de execução no Windows.

## Validação e histórico de testes

- Smoke test: cena, grupos de peças, quatro rodas, faces laterais voltadas para fora, câmera, zoom e restauração.
- `tests/customization.gd`: **171 verificações** acionando a interface para cores, acabamentos, cinco geometrias, aros 13–17 nas quatro rodas, presets de película, intensidade, ausência de reconstrução ao trocar cor e isolamento de materiais entre veículos.
- `tests/interaction.gd`: mouse enviado ao viewport real; slider altera o brilho sem girar a câmera, arrasto na cena gira a câmera, soltar sobre interface encerra o arrasto e clique abre o seletor de cores. Executado com display virtual.
- Na etapa 0.2, `tests/render_customization.gd` produziu **15 capturas** OpenGL com cinco rodas, seis películas, pinturas e lados do veículo. Comparação de pixels da região do carro confirmou diferenças de pintura e transparência. Capturas finais arquivadas em [linha do tempo](docs/linha-do-tempo/README.md).
- Testes gráficos executados em Linux / Mesa llvmpipe. O display virtual emite aviso de VSync não suportado. Isso não constitui medição de desempenho em hardware modesto.
- `tests/persistence.gd`: **63 verificações** de serialização completa, backup, arquivo ausente/inválido, validação de tipos/limites/versão, migração de schema 1 para 2, preservação do original e falhas de gravação.
- `tests/accessories.gd`: **54 verificações** de categorias, pivôs, animações e reversão, materiais nas peças móveis, filtros/turbo/barra, quatro opções de caixa, estofados, cores e enquadramento de detalhe.
- Na etapa 0.4, `tests/render_accessories.gd` produziu nove capturas finais das peças fechadas/abertas, motor, três caixas e três estofados; a primeira prévia também foi preservada na linha do tempo.
- `tests/persistence_process.gd`: processos independentes gravaram por autosave, reabriram recuperando todos os campos, fecharam com alteração pendente e reabriram novamente; falha de gravação deixou o estado pendente e mostrou confirmação ao sair.
- Na etapa 0.3, `tests/render_persistence.gd` produziu capturas da interface com sucesso de gravação, carregamento e recuperação de backup.
- `tests/visual_model.gd`: **18 verificações** de grupos GLB, dimensões, coordenadas finitas, contato dos pneus e orçamento de até 120 mil triângulos com rodas/acessórios. O conjunto validado fica abaixo desse limite.
- `tests/render_visual_revision.gd`: vistas reais de frente, lateral, traseira, aro 17, peças abertas, interior, porta-malas e detalhe frontal; prévias também preservadas na linha do tempo.
- `tools/verify-cloud.py`: executa os testes sem tocar no arquivo do jogador, com timeout e detecção de erros de script mesmo quando o Godot retorna código zero.
- Garagem e personalização foram executadas e aprovadas pelo usuário no Windows. O usuário confirmou salvamento e acessórios no Windows. A revisão visual 0.5.0 **ainda precisa do teste do usuário no Windows**.
- A leitura GitHub funciona pela configuração de rede do ambiente; nenhum token foi solicitado.

Consulte [o planejamento e a arquitetura](docs/PLANO.md). A direção arcade está implementada; a exportação Windows está disponível em releases, com teste da execução Windows pendente.

Validação 0.6.0: testes de exterior/suspensão (55 verificações), dez rodas, migração de saves antigos e gravação/reabertura de todas as novas escolhas; capturas reais dos kits e adesivos. Executados no Linux; a versão nova ainda precisa do teste no Windows.

Validação 0.7.0: 18 verificações de direção/colisão/pausa/foto/retorno e PNGs reais salvos na pista e garagem. As verificações das etapas anteriores continuam executadas por tools/verify-cloud.py.

Validação 0.8.0: 55 verificações de filtros/roncos/peças baixas, geração de quatro WAVs de teste e reabertura em processos independentes com os novos campos. Áudio gerado em 16 kHz e reproduzido pelo motor; validação auditiva em Windows pendente.

Validação 0.10.0: testes de menu/configurações, oficina, preparação, nitro finito, danos com perda de potência e reparo, migração do schema 4 e reabertura com estado/carga em processos independentes. Capturas OpenGL reais documentadas na linha do tempo. Oficina usa geometria estática agrupada por material; isso reduz chamadas de desenho, mas não substitui medição no PC do usuário.

Para gerar as exportações, execute `python3 tools/build-release.py`. O instalador obtém templates oficiais fixados na versão e verifica SHA-512; builds ficam em `builds/` e o ZIP Windows e SHA-256 em `releases/`.

Exportação 0.10.0: ZIP Windows x64 verificado (PE x64, recursos embutidos, integridade ZIP e SHA-256). Versão Linux release executada com sucesso em modo headless e OpenGL: menu, carro personalizado, direção, retorno e PNG sem interface. O EXE Windows não foi executado neste ambiente.

Validação 0.12.0: 90 verificações novas de economia/cidade mais as regressões anteriores; reabertura financeira em processos independentes; testes do executável Linux exportado em headless e OpenGL. ZIP Windows íntegro com SHA-256 em releases. A execução da 0.12.0 no Windows precisa do teste do usuário. Antes de migrar, faça uma cópia de `%APPDATA%\Godot\app_userdata\Garagem Brasil`.
