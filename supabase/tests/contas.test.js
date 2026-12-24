// Contas, perfis, licença de instrutor e segundo fator (0002).
const { criarBase, relatorio } = require("./base");
(async () => {
  const { db, como, criarUtilizador } = await criarBase();
  const U = {
    aluno: "00000000-0000-0000-0000-0000000000a1", outro: "00000000-0000-0000-0000-0000000000a2",
    instr: "00000000-0000-0000-0000-0000000000b1", admin: "00000000-0000-0000-0000-0000000000c1",
    google: "00000000-0000-0000-0000-0000000000d1", plat: "00000000-0000-0000-0000-0000000000e1",
  };
  const res = [];
  const falha = async (f) => { try { await f(); return "aceite"; } catch (e) { return "recusado"; } };

  // Registo
  res.push(["registo por email sem a declaração de 16 anos é recusado",
    await falha(() => criarUtilizador("00000000-0000-0000-0000-0000000000f1", { declara_16_anos: false })), "recusado"]);
  res.push(["registo por email sem aceitar os termos é recusado",
    await falha(() => criarUtilizador("00000000-0000-0000-0000-0000000000f2", { aceitou_termos_em: "" })), "recusado"]);
  await criarUtilizador(U.aluno, { alcunha: "Rita" });
  for (const k of ["outro", "instr", "admin", "plat"]) await criarUtilizador(U[k]);
  await criarUtilizador(U.google, { declara_16_anos: undefined, aceitou_termos_em: undefined }, "google");
  res.push(["registo válido cria o perfil com a alcunha",
    (await db.query("select alcunha, declara_16_anos from profiles where id = $1", [U.aluno])).rows[0], { alcunha: "Rita", declara_16_anos: true }]);
  res.push(["registo pelo Google cria o perfil por completar",
    (await db.query("select declara_16_anos from profiles where id = $1", [U.google])).rows[0].declara_16_anos, false]);

  // Perfil
  res.push(["aluno lê o seu perfil", (await como(U.aluno, "select alcunha from profiles", [], "aal1")).length, 1]);
  res.push(["aluno não lê o perfil de outro",
    (await como(U.aluno, "select count(*)::int n from profiles where id = $1", [U.outro], "aal1"))[0].n, 0]);
  await como(U.aluno, "update profiles set alcunha = 'Rita M.' where id = $1", [U.aluno], "aal1");
  res.push(["aluno muda a sua alcunha",
    (await db.query("select alcunha from profiles where id = $1", [U.aluno])).rows[0].alcunha, "Rita M."]);
  res.push(["aluno não se dá o papel de revisor certificado",
    String(await como(U.aluno, "update profiles set revisor_certificado = true where id = $1", [U.aluno])).startsWith("ERRO"), true]);
  res.push(["aluno não se dá papel de plataforma",
    String(await como(U.aluno, "update profiles set papel_plataforma = 'admin' where id = $1", [U.aluno])).startsWith("ERRO"), true]);

  // Escola e equipa
  const esc = (await db.query("insert into schools (nome, nipc, estado) values ('Escola A', '500000001', 'ativa') returning id")).rows[0].id;
  const esc2 = (await db.query("insert into schools (nome, nipc, estado) values ('Escola B', '500000002', 'ativa') returning id")).rows[0].id;
  await db.query("insert into school_members values ($1,$2,'instrutor',true),($1,$3,'admin',true)", [esc, U.instr, U.admin]);
  await db.query("insert into instructor_students values ($1,$2,$3)", [esc, U.instr, U.aluno]);
  await db.query("insert into enrollments (student_id, school_id, estado, aceite_em, partilha_historico) values ($1,$2,'ativa',now(),true)", [U.aluno, esc]);
  await db.query("insert into lesson_sessions (student_id) values ($1)", [U.aluno]);
  res.push(["aluno não se faz instrutor de uma escola",
    String(await como(U.aluno, "insert into school_members values ($1,$2,'instrutor',true)", [esc, U.aluno])).startsWith("ERRO"), true]);
  res.push(["aluno vê a sua escola", (await como(U.aluno, "select nome from schools", [], "aal1")).map((r) => r.nome), ["Escola A"]]);
  res.push(["outro aluno não vê nenhuma escola", (await como(U.outro, "select count(*)::int n from schools", [], "aal1"))[0].n, 0]);

  // Segundo fator
  res.push(["instrutor vê os seus papéis só com a password (a app pede o 2.º fator)",
    (await como(U.instr, "select perfil from school_members where user_id = $1", [U.instr], "aal1")).map((r) => r.perfil), ["instrutor"]]);
  res.push(["instrutor sem 2.º fator não vê a atividade do aluno",
    (await como(U.instr, "select count(*)::int n from lesson_sessions", [], "aal1"))[0].n, 0]);
  res.push(["instrutor com 2.º fator vê a atividade do aluno",
    (await como(U.instr, "select count(*)::int n from lesson_sessions", [], "aal2"))[0].n, 1]);
  res.push(["ficha do aluno sem 2.º fator é recusada",
    String(await como(U.instr, "select ficha_aluno($1)", [U.aluno], "aal1")).includes("sem acesso"), true]);
  res.push(["aluno vê a sua atividade sem 2.º fator",
    (await como(U.aluno, "select count(*)::int n from lesson_sessions", [], "aal1"))[0].n, 1]);
  await db.query("update profiles set papel_plataforma = 'admin' where id = $1", [U.plat]);
  await db.query("insert into audit_log (acao, entidade) values ('teste', 'x')");
  res.push(["admin. da plataforma sem 2.º fator não lê a auditoria",
    (await como(U.plat, "select count(*)::int n from audit_log", [], "aal1"))[0].n, 0]);
  res.push(["admin. da plataforma com 2.º fator lê a auditoria",
    (await como(U.plat, "select count(*)::int n from audit_log", [], "aal2"))[0].n > 0, true]);

  // Licença de instrutor
  res.push(["confirmar licença por indicar é recusado",
    String(await como(U.admin, "select confirmar_licenca($1)", [U.instr])).includes("ainda não indicou"), true]);
  await como(U.instr, "update profiles set licenca_instrutor = 'IMT-12345' where id = $1", [U.instr], "aal1");
  res.push(["admin. sem 2.º fator não confirma a licença",
    String(await como(U.admin, "select confirmar_licenca($1)", [U.instr], "aal1")).includes("sem acesso"), true]);
  res.push(["admin. não confirma a própria licença",
    String(await como(U.admin, "select confirmar_licenca($1)", [U.admin])).includes("própria"), true]);
  res.push(["admin. com 2.º fator confirma a licença do instrutor",
    typeof (await como(U.admin, "select confirmar_licenca($1)", [U.instr])), "object"]);
  res.push(["instrutor passa a revisor certificado",
    (await db.query("select revisor_certificado from profiles where id = $1", [U.instr])).rows[0].revisor_certificado, true]);
  res.push(["a confirmação fica na auditoria",
    (await db.query("select count(*)::int n from audit_log where acao = 'confirmar_licenca'")).rows[0].n, 1]);
  res.push(["admin. vê o perfil do instrutor da equipa",
    (await como(U.admin, "select licenca_instrutor from profiles where id = $1", [U.instr])).map((r) => r.licenca_instrutor), ["IMT-12345"]]);
  await como(U.instr, "update profiles set licenca_instrutor = 'IMT-99999' where id = $1", [U.instr], "aal1");
  res.push(["mudar a licença apaga a confirmação",
    (await db.query("select revisor_certificado, licenca_confirmada_em from profiles where id = $1", [U.instr])).rows[0],
    { revisor_certificado: false, licenca_confirmada_em: null }]);
  res.push(["admin. de outra escola não confirma",
    await (async () => { await db.query("insert into school_members values ($1,$2,'admin',true)", [esc2, U.outro]);
      return String(await como(U.outro, "select confirmar_licenca($1)", [U.instr])).includes("sem acesso"); })(), true]);

  // Anónimo e cobertura
  await db.query("select set_config('request.jwt.claim.sub', '', false), set_config('request.jwt.claims', '{\"role\": \"anon\"}', false)");
  await db.exec("set role anon");
  const anon = (await db.query("select (select count(*) from profiles)::int p, (select count(*) from schools)::int e, (select count(*) from school_members)::int m")).rows[0];
  await db.exec("reset role");
  res.push(["anónimo não lê perfis, escolas nem equipas", anon, { p: 0, e: 0, m: 0 }]);
  res.push(["todas as tabelas têm regras de acesso",
    (await db.query("select count(*)::int n from pg_tables where schemaname = 'public' and not rowsecurity")).rows[0].n, 0]);

  relatorio(res);
})();
