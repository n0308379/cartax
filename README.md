# CartaX

**Aprende a pensar como um condutor, não a decorar respostas.**

CartaX é um protótipo de uma app para quem está a tirar a carta de condução. Junta lições curtas ao estilo Duolingo, um tutor que explica cada erro, um simulador de condução e treino de perceção de perigo. O foco é a segurança: preparar o aluno para a estrada, e não só para o exame.

## O que tem o protótipo

| Parte | O que faz |
|---|---|
| **Percurso de níveis** | Prioridades, Sinalização e Rotundas, com cenários desenhados, XP, dias seguidos e meta diária de 10 minutos. |
| **Tutor CartaX** | Quando o aluno erra, explica porquê e dá um exemplo. As perguntas falhadas voltam no fim da lição. |
| **Ao volante: Rotunda** | Simulador 2D. O aluno trava, acelera, muda de via e usa o pisca. O tutor avalia cada decisão: ceder à entrada, via certa, sinalização, momento do pisca e velocidade. |
| **Missão: Vê o perigo** | Treino de perceção de risco. O aluno toca em PERIGO quando antecipa um risco (um carro a sair do estacionamento, uma bola com uma criança atrás). Quanto mais cedo, mais pontos. |
| **Ranking** | Comparação semanal com amigos (dados de exemplo). |
| **Vê o erro** (`erro/`, protótipo à parte) | Uma situação animada (a entrada na rotunda) em que o condutor faz algo errado. O aluno escolhe o que estava errado e o que devia ter feito, entre 4 respostas, e no fim vê a versão certa. A cena muda um pouco de cada vez (`?v=1` a `?v=20`). |

## Página principal

A página principal ([cartax.skyxlee.com](https://cartax.skyxlee.com/), `index.html`) é a experiência aberta ao público: um vídeo de 1 minuto, cinco perguntas, um mini-exame com as mesmas cinco, a rotunda, uma rotunda real da Quinta do Conde, uma missão «Vê o perigo», o «Vê o erro», o painel da escola (com alunos inventados), a revisão de uma pergunta e o pedido de opinião. Não precisa de conta e só envia a opinião.

- `experimentar/dados.js` é gerado do banco por `node experimentar/gerar.js`. A página só carrega as cinco perguntas. Se uma delas mudar no banco, voltar a gerar (`--verificar` diz se está atualizado).
- `experimentar/volante.js` é o simulador da rotunda do protótipo, à parte. O endereço antigo `/experimentar/` leva à página principal e mantém o ecrã pedido (por exemplo `/experimentar/#local`).
- `erro/?de=experimentar` mostra o caminho de volta para a página principal.
- `video/experiencia.mp4` é filmado pela própria página: `node video/filmar.js` (e `--amostra pasta` para ver imagens antes). Voltar a filmar quando os ecrãs mudarem. Com `--vertical pasta` faz as versões ao alto, para o estado do WhatsApp (28 s) e os Shorts do YouTube (56 s).
- **Opiniões** (`/#opiniao`, que se pode partilhar): gravam na tabela `opinioes` do Supabase pela função `enviar_opiniao` (migração `0010_opinioes.sql`, que só depende da 0001 e da 0002). Enquanto a migração não correr, ou se a ligação falhar, a página propõe o envio por email. Para as ler: Supabase → Table Editor → `opinioes`.

O protótipo original passou para [`/prototipo`](https://cartax.skyxlee.com/prototipo/). Tal como a simulação do exame (`/exame`) e a ficha das 200 perguntas (`/cenas/ficha.html`), continua aberto a quem tiver o endereço, mas a página principal não aponta para lá e pede-se aos motores de busca que não o mostrem.

## Sítios reais

`locais/` recria sítios verdadeiros para conduzir, à escala. O primeiro é a rotunda da Avenida da Liberdade com a Avenida Principal, na Quinta do Conde, e aparece em `/#local`.

- `locais/<id>.js` tem as ruas, os edifícios e os jardins em metros, tirados de um ficheiro do OpenStreetMap: `node locais/gerar.js mapa.osm <lat> <lon> <id> > locais/<id>.js`. O `mapa.osm` não vai para o repositório. Os dados são © contribuidores do OpenStreetMap, com licença ODbL, e o crédito tem de aparecer sempre junto ao desenho.
- `locais/percursos.js` tem o que o mapa não traz: sinais, passadeiras, nomes e percursos. Cada sinal e passadeira diz se foi visto em fotografia ou se falta confirmar. As fotografias servem só de consulta.
- `locais/motor.js` desenha o sítio, conduz os outros carros e avalia as decisões do aluno.

Não se usam imagens do Google Maps nem do Street View.

## Como experimentar

É uma página HTML única, sem instalação nem servidor.

- **No computador:** abre o `index.html` no browser (a página principal) ou o `prototipo/index.html`.
- **No telemóvel:** ativa o GitHub Pages (Settings → Pages → Branch `main`, pasta `/root`) e abre o link que aparece.

O progresso fica guardado no browser de cada pessoa.

**Modo vídeo:** abre `cartax.skyxlee.com/prototipo/#video` (ou toca em "Modo vídeo · 1 minuto" no fim do percurso). A app faz sozinha uma demonstração de 60 segundos, com legendas, pronta a gravar o ecrã de uma só vez.

## Desenhador de cenas

Em [`/cenas`](https://cartax.skyxlee.com/cenas/) está a primeira versão do desenhador de ilustrações. Recebe uma descrição da cena em JSON (proposta pela IA a partir da pergunta) e desenha-a por código, vista de cima, com 20 variantes que só mudam o que não altera a resposta.

- `cenas/desenhador.js`: o desenhador (peças de estrada, veículos, estados e validação).
- `cenas/index.html`: o ecrã de teste do instrutor, com três exemplos.

- `cenas/banco.js`: as 29 perguntas do banco v0.1 que têm ilustração, cada uma com a descrição da cena (rascunho, por validar por um instrutor).

Peças disponíveis: entrada de autoestrada, troço de autoestrada, cruzamento em X, entroncamento em T, rotunda de 2 vias, estrada de 2 sentidos (reta e com curva), passadeira (rua e avenida) e sinal isolado. Elementos: ligeiro, pesado, ambulância, bombeiros, trator, bicicleta e peão.

## Limitações do protótipo

- As explicações do tutor estão escritas à mão. Na versão final, viriam de um modelo de IA treinado com o Código da Estrada.
- O conteúdo ainda tem de ser validado por um instrutor de condução.
- O ranking usa amigos fictícios e o Exame final está bloqueado ("em breve").

## Próximos passos

1. Validar o conteúdo com uma escola de condução.
2. Ligar o tutor a um modelo de IA, com respostas baseadas no Código da Estrada.
3. Simulador para cruzamentos, passadeiras e condução com chuva.
4. Exame final que mistura perguntas, simulador e perceção de perigo.
5. Mais tarde: simulador 3D e realidade aumentada para reconhecer sinais na rua.

## Tecnologia

HTML, CSS e JavaScript simples. Os cenários são desenhados em SVG e o simulador em Canvas. Não usa bibliotecas.
