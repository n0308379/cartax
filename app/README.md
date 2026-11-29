# App da CartaX (versão do piloto)

A app nova, em construção. O protótipo da raiz do site continua igual até a app o substituir.

**Passo 1, feito a 28/11/2026: contas e verificação em dois passos.**
**Passo 2, feito a 29/11/2026: revisão das perguntas com login** (lista por tema com filtros, ficha com a cena desenhada, as respostas com a certa e as ajudas, explicação, exemplo, base legal e revisões dos colegas; Aprovar ou Pedir correção com comentário).

| Ficheiro | O que faz |
|---|---|
| `index.html` | Ecrãs de conta: criar conta, entrar, recuperar a password, completar o perfil, verificação em dois passos, início e conta. |
| `dados.js` | Escolhe o modo e tem as regras comuns: validação do registo, quando pedir o segundo fator, versão grátis ou para escolas. |
| `dados-local.js` | Modo local: contas guardadas só neste browser, para desenvolver sem servidor. Tem atalhos para simular um instrutor ou um aluno associado a uma escola. |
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
node app/testes/dados.test.js          # 58 testes: TOTP, regras, contas e revisão nos dois modos
node supabase/tests/contas.test.js     # 30 testes das regras de acesso (precisa de @electric-sql/pglite@0.3.8)
node supabase/tests/rls.test.js        # 17 testes
node supabase/tests/revisao.test.js    # 27 testes: carregamento das 200 perguntas e revisão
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

## Regras da revisão

- Revêem os instrutores, revisores e administradores de uma escola parceira **ativa**, com o segundo fator.
- Pedir correção obriga a comentário e põe a pergunta «a rever».
- A pergunta só é publicada quando a aprova um instrutor com a licença confirmada e não há pedidos de correção por resolver. As aprovações de quem ainda não tem a licença confirmada ficam registadas, mas não publicam.
- Ninguém revê uma pergunta que escreveu. Cada revisão fica no histórico de auditoria.
