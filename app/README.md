# App da CartaX (versão do piloto)

A app nova, em construção. O protótipo da raiz do site continua igual até a app o substituir.

**Passo 1, feito a 28/11/2026: contas e verificação em dois passos.**
**Passo 2, feito a 29/11/2026: revisão das perguntas com login** (lista por tema com filtros, ficha com a cena desenhada, as respostas com a certa e as ajudas, explicação, exemplo, base legal e revisões dos colegas; Aprovar ou Pedir correção com comentário).
**Passo 3, feito a 9/12/2026: percurso do aluno com o progresso na conta** (16 temas com o progresso de cada um; rondas de até 10 perguntas, só com as publicadas; correção feita na base de dados, com a ajuda da resposta escolhida, a regra, o exemplo e a base legal; as erradas voltam no fim da ronda e aparecem primeiro na ronda seguinte; língua das perguntas, português ou inglês, na conta).
**Feito a 24/12/2026, tudo o que não depende de uma escola assinar:**
- **Escolas e convites (0005):** a CartaX cria a escola e envia o link ao primeiro administrador; o administrador convida a equipa por link; a equipa cria códigos para os alunos; o aluno entra na escola com o código e escolhe se partilha o que fez antes.
- **Painel essencial (0005):** lista de alunos com o progresso e ficha de cada aluno (temas, perguntas para rever, sessões, simulador e missões); instrutor responsável por aluno; cada consulta da ficha fica registada e o aluno vê quem a fez.
- **Correções (0006):** a CartaX escreve a versão nova de uma pergunta com pedido de correção, que volta à revisão.
- **Simulador e missões na conta (0007):** com a sessão iniciada, o protótipo guarda cada resultado na conta e a escola vê-o na ficha.
- **Os meus dados (0008):** descarregar tudo o que a CartaX guarda sobre a pessoa e apagar a conta.

**Feito a 27/12/2026: a revisão toda na base de dados (0009).** A ficha sem login deixa de enviar para o Google: abre-se com um link pessoal que a CartaX cria e grava na base de dados, por confirmar. A CartaX vê todas as revisões num ecrã, com exportação em CSV.

| Ficheiro | O que faz |
|---|---|
| `index.html` | Ecrãs: criar conta, entrar, recuperar a password, completar o perfil, verificação em dois passos, início, percurso, prática, fim da ronda, revisão e conta. Expõe ganchos (`window.CartaXApp`) para os módulos abaixo. |
| `escola.js` | Ecrãs da escola: entrar com o código, aceitar o convite da equipa, códigos para alunos, equipa, lista e ficha dos alunos, escolas da plataforma; na conta, a escola do aluno, quem viu o progresso e os meus dados. |
| `conteudo.js` | Todas as revisões, os links pessoais para rever sem conta e as correções das perguntas (versão nova). |
| `ligacao-conta.js` | Carregado pelo protótipo da raiz: guarda na conta os resultados do simulador e das missões. |
| `dados.js` | Escolhe o modo e tem as regras comuns: validação do registo, quando pedir o segundo fator, versão grátis ou para escolas. |
| `dados-local.js` | Modo local: contas e progresso guardados só neste browser, para desenvolver sem servidor. Tem atalhos para simular um instrutor, um aluno associado a uma escola ou a revisão feita (publicar as 200 perguntas). |
| `dados-supabase.js` | Modo Supabase: contas reais (Supabase Auth) e dados protegidos pelas regras de acesso da base de dados. |
| `totp.js` | Códigos de 6 dígitos das apps autenticadoras (RFC 6238), usados no modo local. |
| `config.js` | URL e chave publicável (`sb_publishable_…`) do projeto Supabase; hoje aponta para o cartax-dev. Vazio = modo local. Nunca pôr aqui a chave secreta (`sb_secret_…`). Para forçar o modo local: `app/?modo=local`. |
| `vendor/` | supabase-js 2.119.0 e qrcode-generator 2.0.4 (licença MIT), guardados no repositório para não depender de CDN. |

## Regras

- **Versões:** sem escola, versão grátis; associado a uma escola parceira, versão para escolas (BR-70, BR-71, BR-73).
- **Registo:** email, alcunha, declaração de 16 anos ou mais e termos aceites. A base de dados recusa o registo por email sem a declaração e os termos.
- **Verificação em dois passos:** app autenticadora (TOTP). Obrigatória para a equipa das escolas e da plataforma; opcional para os alunos. Na base de dados, os poderes de escola e de plataforma só valem numa sessão confirmada com o segundo fator (`aal2`).
- **Instrutores:** entram por convite da escola, com o seu próprio email. Indicam o número da licença de instrutor e o administrador da escola confirma-a (`confirmar_licenca`); só então podem aprovar perguntas.

## Testes

```
node app/testes/dados.test.js          # 130 testes: TOTP, regras, contas, revisão, percurso, escolas, correções, dados e links de revisão, nos dois modos
node supabase/tests/contas.test.js     # 30 testes das regras de acesso (precisa de @electric-sql/pglite@0.3.8)
node supabase/tests/rls.test.js        # 17 testes
node supabase/tests/revisao.test.js    # 27 testes: carregamento das 200 perguntas e revisão
node supabase/tests/percurso.test.js   # 36 testes: percurso, correção na base de dados, progresso e inglês
node supabase/tests/escolas.test.js    # 55 testes: criar escolas, convites, códigos, painel
node supabase/tests/correcoes.test.js  # 32 testes: versões novas e revisões importadas da folha
node supabase/tests/treino.test.js     # 15 testes: simulador e missões na conta
node supabase/tests/conta.test.js      # 10 testes: exportar os dados e apagar a conta
node supabase/tests/links.test.js      # 38 testes: links pessoais de revisão e todas as revisões
```

## Ligar ao Supabase (feito a 28/11 para o cartax-dev)

1. Projeto `cartax-dev` criado em supabase.com (plano grátis, região UE).
2. Migrações: copiar e correr no **SQL Editor**, pela ordem, uma só vez cada: `supabase/migrations/0001_inicial.sql` e depois `0002_contas_mfa.sql`. (Alternativa com o CLI: `supabase db push`. Se mais tarde se passar ao CLI, marcar as que já correram: `supabase migration repair --status applied 0001 0002`.)
3. **Authentication → URL Configuration:** Site URL `https://cartax.skyxlee.com/app/` e, em Redirect URLs, `https://cartax.skyxlee.com/app/**`. Sem isto, os links de confirmação e de recuperação da password apontam para `localhost`.
4. **Emails:** o serviço de email que vem com o Supabase só envia para os emails da equipa do projeto e no máximo 2 por hora. Para testar com outros emails no cartax-dev, desligar «Confirm email» (Authentication → Sign In / Providers → Email). Em produção, ligar um SMTP próprio (Authentication → Emails → SMTP Settings).
5. **Multi-Factor:** a app autenticadora (TOTP) vem ligada; confirmar em Authentication → Multi-Factor.
6. `config.js` com o URL e a chave publicável.
7. Para testar instrutores e alunos de escola antes do backoffice: `supabase/dev/escola_de_teste.sql` (só no cartax-dev).
8. Revisão (passo 2): correr `supabase/migrations/0003_revisao.sql` e depois as 4 partes `supabase/dados/perguntas_base_1.sql` a `_4.sql` (as 200 perguntas, em revisão). As partes podem correr-se de novo sem duplicar. Quando as perguntas mudarem no site, gerar de novo com `node supabase/dados/gerar_perguntas.js`.
9. Percurso (passo 3): correr `supabase/migrations/0004_percurso.sql`. O percurso só mostra perguntas publicadas: no cartax-dev, aprova algumas na revisão com a conta de instrutora (com a licença confirmada) para as ver no percurso com uma conta de aluno.
10. Escolas, correções, treino e dados: correr, pela ordem, `0005_escolas.sql`, `0006_correcoes.sql`, `0007_treino.sql`, `0008_conta.sql` e `0009_links_de_revisao.sql`. A `0010_opinioes.sql` (opiniões da página principal) só depende da 0001 e da 0002 e pode correr em qualquer altura.
11. Tornar a tua conta administradora da plataforma (uma vez, no SQL Editor; trocar o email):
    `update profiles set papel_plataforma = 'admin' where id = (select id from auth.users where email = 'O_TEU_EMAIL');`
    Ao entrar, a app pede a verificação em dois passos e mostra «Plataforma CartaX» com Escolas, Revisões e Correções.
12. Só se a folha antiga do Google tiver revisões (até 27/12, a ficha enviava-as para lá): na folha, Ficheiro → Transferir → CSV; depois `node supabase/dados/importar_revisoes.js revisoes.csv > supabase/dados/revisoes_importadas.sql` e correr esse ficheiro no SQL Editor. Pode repetir-se com a folha toda: as que já entraram ficam de fora. (Não pôr o CSV nem o SQL gerado no repositório: têm nomes de pessoas.)

## Regras da revisão

- Todas as revisões ficam na base de dados. Há duas formas de rever:
  - **Com conta:** na app, com login e segundo fator. É a única que publica.
  - **Com um link pessoal**, para quem ainda não tem conta: a CartaX cria-o em Revisões, com o nome do instrutor, as perguntas e o prazo (até 180 dias). O link abre `cenas/ficha.html`, que grava cada decisão como «por confirmar». O instrutor confirma-as depois na app, com login. O token só fica guardado como hash e o link pode ser anulado.
- Sem link, a ficha só mostra as perguntas e manda para a app (`app/?rever=<código>`).
- A CartaX vê todas as revisões em Revisões, com filtros e exportação em CSV.
- Revêem os instrutores, revisores e administradores de uma escola parceira **ativa**, com o segundo fator.
- Pedir correção obriga a comentário e põe a pergunta «a rever».
- A pergunta só é publicada quando a aprova um instrutor com a licença confirmada e não há pedidos de correção por resolver. As aprovações de quem ainda não tem a licença confirmada ficam registadas, mas não publicam.
- Ninguém revê uma pergunta que escreveu. Cada revisão fica no histórico de auditoria.

## Regras do percurso

- O aluno só pratica perguntas **publicadas** (aprovadas por um instrutor com a licença confirmada, BR-35). As da sua escola, quando as houver, juntam-se às do conteúdo base.
- **A correção é feita na base de dados** (`responder`): o browser não recebe a resposta certa nem as ajudas antes de o aluno responder, e o aluno não lê nem escreve diretamente as respostas certas, as sessões ou as respostas. Assim, o progresso que a escola vê é fiável.
- Uma pergunta fica **dominada** quando a última resposta do aluno a ela está certa. O progresso conta por pergunta e não por versão: não se perde quando sai uma versão corrigida.
- Cada ronda tem até 10 perguntas: primeiro as que o aluno errou, depois as novas, depois as que já domina. As que errar voltam uma vez no fim da ronda. A sessão guarda a percentagem de respostas certas à primeira.

## Inglês (decidido a 9/12: só inglês, além do português)

- A base de dados já tem lugar para as traduções: `version_translations` (enunciado, regra, base legal, exemplo) e `option_translations` (respostas e ajudas), com estado. Uma tradução só aparece aos alunos depois de revista e publicada; até lá, a pergunta aparece em português.
- Cada versão em português tem a sua tradução. Uma versão corrigida fica sem inglês até ser traduzida de novo, para nunca se mostrar uma tradução de um texto que já mudou.
- A língua escolhe-se na conta (`profiles.lingua`, `pt` ou `en`). Os ecrãs continuam em português por agora; a tradução dos ecrãs e das perguntas aprovadas é um passo seguinte.

## Regras das escolas e do painel

- **Criar escolas:** só a CartaX (administrador da plataforma, com o segundo fator), depois de confirmar a certidão e o alvará. O NIPC é validado (dígito de controlo). A escola fica ativa e a CartaX recebe o link do primeiro administrador.
- **Convites da equipa:** só o administrador da escola (ou a CartaX). O link é pessoal: só serve à conta com esse email, depois de o confirmar, e vale 7 dias. Um convite novo para o mesmo email anula o anterior. O token nunca fica guardado, só o hash. Não há emails automáticos: a escola copia o link (ou a mensagem pronta) e envia-o.
- **Códigos dos alunos:** criados pelo administrador, secretaria ou instrutor; 8 caracteres sem letras que se confundem; valem de 1 a 180 dias e servem a vários alunos. O aluno só está numa escola de cada vez; para mudar, sai primeiro.
- **Partilha do histórico:** ao entrar, o aluno escolhe se a escola vê o que fez antes; pode mudar na conta. Sem partilha, a escola só vê a atividade a partir da entrada.
- **Quem vê o progresso:** o administrador vê todos os alunos; o instrutor, os alunos de que é responsável (o administrador atribui); a secretaria, só se a escola o permitir. Toda a equipa vê a lista com os nomes.
- **Registo das consultas:** cada abertura da ficha fica no registo de auditoria e o aluno vê, na conta, quem a abriu e quando.
- **Equipa:** o administrador confirma as licenças, tira pessoas da equipa e nunca deixa a escola sem administrador.

## Regras das correções

- A CartaX (papel de conteúdo ou administrador da plataforma) escreve a versão nova: enunciado, 2 a 4 respostas com uma certa e ajuda em cada errada, explicação, exemplo, base legal e a cena. A versão volta à revisão; quem a escreveu não a aprova.
- Uma pergunta publicada continua a aparecer aos alunos até a versão nova ser aprovada; ao publicar, a anterior fica retirada. O progresso dos alunos conta por pergunta e não se perde.
- Revisões da ficha sem login: entram «por confirmar» e só contam depois de o instrutor as confirmar com login, se o texto não mudou desde a revisão (a «versão do texto» da ficha é comparada com o texto atual do site). A CartaX descarta as repetidas ou de teste.
- Depois de a primeira versão estar na base de dados, as correções fazem-se na app e não nos ficheiros do site (o gerador não substitui perguntas que já existem).

## Simulador, missões e os meus dados

- O simulador e as missões continuam no protótipo; com a sessão iniciada na app (no mesmo browser), cada resultado fica na conta. O resultado vem do browser: serve para acompanhar o treino, não para certificar. Limite de 30 resultados em 10 minutos.
- **Exportar:** tudo o que a CartaX guarda sobre a pessoa, num ficheiro JSON.
- **Apagar a conta:** apaga o perfil, as associações, o progresso, o simulador e as missões. Quem tem revisões ou textos de perguntas (histórico do conteúdo) e o único administrador de uma escola não apagam pela app: escrevem à CartaX. O registo de auditoria guarda só identificadores e fica como prova (incluindo que a conta foi apagada).
