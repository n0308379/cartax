# App da CartaX (versão do piloto)

A app nova, em construção. O protótipo da raiz do site continua igual até a app o substituir.

**Passo 1, feito a 28/11/2026: contas e verificação em dois passos.**

| Ficheiro | O que faz |
|---|---|
| `index.html` | Ecrãs de conta: criar conta, entrar, recuperar a password, completar o perfil, verificação em dois passos, início e conta. |
| `dados.js` | Escolhe o modo e tem as regras comuns: validação do registo, quando pedir o segundo fator, versão grátis ou para escolas. |
| `dados-local.js` | Modo local: contas guardadas só neste browser, para desenvolver sem servidor. Tem atalhos para simular um instrutor ou um aluno associado a uma escola. |
| `dados-supabase.js` | Modo Supabase: contas reais (Supabase Auth) e dados protegidos pelas regras de acesso da base de dados. |
| `totp.js` | Códigos de 6 dígitos das apps autenticadoras (RFC 6238), usados no modo local. |
| `config.js` | URL e chave pública do projeto Supabase. Vazio = modo local. Nunca pôr aqui a chave de serviço. |
| `vendor/` | supabase-js 2.119.0 e qrcode-generator 2.0.4 (licença MIT), guardados no repositório para não depender de CDN. |

## Regras

- **Versões:** sem escola, versão grátis; associado a uma escola parceira, versão para escolas (BR-70, BR-71, BR-73).
- **Registo:** email, alcunha, declaração de 16 anos ou mais e termos aceites. A base de dados recusa o registo por email sem a declaração e os termos.
- **Verificação em dois passos:** app autenticadora (TOTP). Obrigatória para a equipa das escolas e da plataforma; opcional para os alunos. Na base de dados, os poderes de escola e de plataforma só valem numa sessão confirmada com o segundo fator (`aal2`).
- **Instrutores:** entram por convite da escola, com o seu próprio email. Indicam o número da licença de instrutor e o administrador da escola confirma-a (`confirmar_licenca`); só então podem aprovar perguntas.

## Testes

```
node app/testes/dados.test.js          # 41 testes: TOTP, regras, modo local, modo Supabase simulado
node supabase/tests/contas.test.js     # 30 testes das regras de acesso (precisa de @electric-sql/pglite@0.3.8)
node supabase/tests/rls.test.js        # 17 testes
```

## Ligar ao Supabase

1. Criar o projeto `cartax-dev` em supabase.com (plano grátis, região UE).
2. Aplicar as migrações: `supabase db push` (pasta `supabase/migrations`).
3. Em Authentication → Providers, manter o Email ligado; em Authentication → Multi-Factor, confirmar que a app autenticadora (TOTP) está ligada.
4. Em Authentication → URL Configuration, pôr `https://cartax.skyxlee.com/app/` nos endereços de redirecionamento.
5. Copiar o URL do projeto e a chave `anon public` para `config.js`.
