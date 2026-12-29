# Testes das regras de acesso

Correm as migrações em Postgres 17 (PGlite, em memória) com um esquema `auth` simulado e as permissões que o Supabase dá por omissão (`base.js`).

```
npm i @electric-sql/pglite@0.3.8
node supabase/tests/rls.test.js      # atividade dos alunos e conteúdo (17 testes)
node supabase/tests/contas.test.js   # contas, perfis, licença de instrutor e segundo fator (30 testes)
node supabase/tests/revisao.test.js  # as 200 perguntas base e a revisão com login (27 testes)
node supabase/tests/percurso.test.js # percurso do aluno, correção na base de dados, progresso e traduções em inglês (36 testes)
node supabase/tests/escolas.test.js  # criar escolas, convites da equipa, códigos dos alunos e painel (55 testes)
node supabase/tests/correcoes.test.js # versões novas das perguntas e revisões importadas da folha (32 testes)
node supabase/tests/treino.test.js   # simulador e missões na conta (15 testes)
node supabase/tests/conta.test.js    # exportar os meus dados e apagar a conta (10 testes)
node supabase/tests/links.test.js    # links pessoais de revisão e todas as revisões (38 testes)
node supabase/tests/opinioes.test.js # opiniões da página principal, sem conta (15 testes)
```

`como(utilizador, sql, parâmetros, aal)` corre uma consulta como esse utilizador; `aal` é `'aal1'` (só a password) ou `'aal2'` (com o segundo fator, o valor por omissão).
