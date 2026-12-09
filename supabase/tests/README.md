# Testes das regras de acesso

Correm as migrações em Postgres 17 (PGlite, em memória) com um esquema `auth` simulado e as permissões que o Supabase dá por omissão (`base.js`).

```
npm i @electric-sql/pglite@0.3.8
node supabase/tests/rls.test.js      # atividade dos alunos e conteúdo (17 testes)
node supabase/tests/contas.test.js   # contas, perfis, licença de instrutor e segundo fator (30 testes)
node supabase/tests/revisao.test.js  # as 200 perguntas base e a revisão com login (27 testes)
node supabase/tests/percurso.test.js # percurso do aluno, correção na base de dados, progresso e traduções em inglês (36 testes)
```

`como(utilizador, sql, parâmetros, aal)` corre uma consulta como esse utilizador; `aal` é `'aal1'` (só a password) ou `'aal2'` (com o segundo fator, o valor por omissão).
