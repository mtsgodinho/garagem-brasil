# Revisão da economia e dos empregos — 0.12.0

Branch de trabalho: `feature/cidade-economia`. Main e prototipo-inicial permanecem na 0.10.0. A versão é uma primeira área aberta de aproximadamente 600 × 600 m, com ruas em grade, prédios, praça, banco, oficina e seis lixeiras. O jogador continua no carro; ainda não há caminhada, interiores comerciais ou tráfego civil.

## Arquivos para revisão

- `scripts/economy/city_profile.gd`: perfil financeiro schema 3, operações em centavos, inventário, equipamento, estado mecânico, recebimentos e recorde na mesma gravação.
- `scripts/economy/vehicle_service.gd`: ponto comum de cobrança de reparo. Garagem, pista de testes e cidade passam por ele.
- `scripts/city/city_jobs.gd`: entregas, motorista de aplicativo, lixeiro, tráfico fictício e roubo fictício; prazos, retirada e entrega, pagamento e cancelamento.
- `scripts/city/city_race.gd`: largada, oito checkpoints em ordem, cronômetro e chegada.
- `scripts/city/open_city.gd`: integração, interação perto do alvo/parado, loja, multa, socorro, foto e retorno.
- `scripts/city/city_ui.gd`, `city_map.gd`, `city_world.gd`, `city_police.gd`: apresentação, mapa, lixeiras e patrulha/perseguição básica.
- `scripts/garage.gd`, `scripts/driving/vehicle_driver.gd`, `test_track.gd`, `scripts/ui/customization_panel.gd`: integração com o jogo anterior.

## Invariantes e comportamento

Dinheiro é representado em centavos inteiros, limitado a 1 bilhão de centavos por conta. A movimentação tem de ser positiva e há validação do saldo. Depósito e saque movem entre carteira e banco; PIX é pagamento para contas NPC simuladas, sem integração bancária real. O jogador começa com R$ 250 em espécie e R$ 1.500 no banco.

A gravação usa arquivo temporário, flush, backup do principal válido e rename. Saldo e estado só são atualizados em memória depois do sucesso. Principal inválido é preservado antes de substituir quando existe recuperação válida; ambos inválidos bloqueiam operações, preservando os originais. O JSON financeiro é separado do save visual; uma pintura inválida não descarta dinheiro ou peças.

Cada serviço recebe um ticket de contador persistente. Somente o ticket ativo pode ser liquidado; a recompensa e a conta têm de coincidir com a tabela do tipo de serviço. A liquidação limpa o ticket, grava recibo e saldo juntos. Os últimos 256 recibos são mantidos para consulta; a prevenção de repetição independe desse histórico, pois usa ticket ativo e contador. Reabrir não resume a missão: o próximo contrato substitui o ticket abandonado com outro identificador, sem reutilização.

Peças compradas, equipamento instalado, condição e carga do nitro ficam no mesmo perfil financeiro. Peças que o jogador já tinha no save 0.10 são reconhecidas na primeira criação do perfil. Preparações/nitro passam a exigir posse; pintura e acessórios visuais permanecem livres nesta versão.

Reparo e recarga custam R$ 1 por ponto de dano e R$ 0,50 por ponto de nitro. Todos os caminhos cobram pelo mesmo serviço e gravam a restauração junto do saldo. O guincho R encerra serviço/tentativa; quando o motor está zerado, oferece assistência básica gratuita de 35% e nitro vazio, evitando bloqueio sem saldo. Não há autosave a cada 0,6 s durante nitro: condição é capturada nas transações e em retorno/saída.

Entregador paga R$ 350, motorista R$ 450, lixeiro R$ 700 no banco; carga ilícita fictícia R$ 1.100 e roubo fictício R$ 1.400 em espécie. Lixeiro coleta seis lixeiras e só recebe depois da descarga; cada lixeira esvazia visualmente e volta a encher após 120 segundos de simulação. Coleta leve usa o carro atual, sem caminhão próprio.

Corrida de rua exige R$ 200 em espécie, inicia junto à oficina, conta 3/2/1, valida oito checkpoints e paga R$ 900 ao terminar. Recorde e premiação são salvos juntos. Cancelar/guincho não restitui inscrição. Não há adversários nesta primeira corrida cronometrada. Painéis, pausa e modo foto congelam prazos e corrida.

Atividades ilícitas elevam atenção policial. A viatura segue a malha de ruas; permanecer parado perto dela resulta em multa de até R$ 300 e encerramento da atividade. A atenção cai ao manter distância. São missões fictícias simplificadas de coleta/entrega, sem armas ou simulação detalhada de crimes.

## Validação

A execução atual passou em 90 verificações novas de economia/cidade e nas regressões anteriores. O teste entre processos financeiros usa um arquivo próprio separado das fixtures de personalização.

`python3 tools/setup-godot.py` instala Godot 4.6.3 oficial verificado. `./tools/godot-cloud.sh --headless --editor --import` importa recursos; `python3 tools/verify-cloud.py` executa regressões anteriores, economia/cidade e gravação/reabertura financeira em processos separados. Testes usam caminhos isolados.

`tests/economy_city.gd` cobre saldo, transação negativa, falta de saldo, PIX, inventário, não duplicação, tickets, reparo atômico, falha de disco, backup, save visual inválido, todos os empregos, lixo/descarga/refill, prazos, corrida, controles, pausa/foto, socorro e multa. `tests/economy_process.gd` verifica que saldos, peças e reparo voltam juntos em outro processo.

## Limitações para a revisão

Este é um protótipo offline. Não há servidor de economia nem proteção contra edição manual de arquivos; não prometer anticheat. A gravação por rename não equivale a garantia contra toda falha de energia ou do sistema de arquivos. São preservados principal/backup e invalidos quando possível.

Missões ativas, posição, passageiros e lixo são estado da sessão; voltar à oficina encerra o serviço. Não há caminhada, caminhão de lixo, tráfego civil, passageiros animados ou corrida com adversários. Preços e prêmios são iniciais e ainda precisam de equilíbrio no uso real.

A inspeção OpenGL foi concluída e o pacote Windows 0.12.0 foi gerado. O executável Linux exportado passou em testes de cidade, movimento, serviço/pagamento salvo e retorno, além de fotografia em OpenGL. O ZIP Windows passou em integridade ZIP/SHA-256 e estrutura PE x64 com recursos embutidos. Execução e aceitação no Windows continuam pendentes do teste do usuário.

Uma premiação pendente por falha de armazenamento deve ser resolvida pela opção de tentar gravar novamente antes de encerrar a sessão. Atividades da sessão não são retomadas ao reabrir; esse é um ponto para evoluir na revisão de recuperação após falha.

## Patch 0.12.1 — setas e WASD

O controlador compartilhado aceita W/↑, S/↓, A/← e D/→. Teclas do mesmo lado são combinadas com OR; não somam direção. Com controls_enabled, os eventos de seta são consumidos em _input antes da GUI e de entradas não tratadas; o estado físico continua disponível à condução. Quando pausado ou em painel/foto, o carro não recebe comandos e a GUI permanece utilizável. Instruções atualizadas no HUD e ajuda da cidade e no HUD da pista.

`tests/driving_keys.gd` tem 30 verificações com InputEventKey real, incluindo campo GUI com foco, movimento com setas sem WASD, coexistência de teclas, pausa e foto nos dois ambientes. Saves e regras da economia permanecem nos mesmos formatos.
