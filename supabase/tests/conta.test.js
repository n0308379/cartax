// Exportar os meus dados e apagar a minha conta (0008).
const fs = require("fs");
const path = require("path");
const { criarBase, relatorio } = require("./base");
(async () => {
  const { db, como, criarUtilizador } = await criarBase();
  const dir = path.join(__dirname, "..", "dados");
  for (let i = 1; i <= 4; i++) await db.exec(fs.readFileSync(path.join(dir, `perguntas_base_${i}.sql`), "utf8"));
  const res = [];
  const erro = (r, txt) => typeof r === "string" && r.startsWith("ERRO") && (!txt || r.includes(txt));
  const um = async (u, sql, p = [], aal) => { const r = await como(u, sql, p, aal); return typeof r === "string" ? r : r[0] && Object.values(r[0])[0]; };
  const U = { aluno: "00000000-0000-0000-0000-0000000000a1", admin: "00000000-0000-0000-0000-0000000000d1", admin2: "00000000-0000-0000-0000-0000000000d2", instr: "00000000-0000-0000-0000-0000000000c1" };
  for (const [k, id] of Object.entries(U)) await criarUtilizador(id, { alcunha: k }, "email", k + "@x.pt");
  const esc = (await db.query("insert into schools (nome, nipc, estado) values ('HP', '999999990', 'ativa') returning id")).rows[0].id;
  await db.query("insert into school_members values ($1, $2, 'admin', true), ($1, $3, 'instrutor', true)", [esc, U.admin, U.instr]);
  await db.query("update profiles set licenca_instrutor = 'L1' where id = $1", [U.instr]);
  await db.query("update profiles set revisor_certificado = true, licenca_confirmada_por = $2 where id = $1", [U.instr, U.admin]);
  const versao = async (c) => (await db.query("select v.id from question_versions v join questions q on q.id = v.question_id where q.codigo = $1", [c])).rows[0].id;
  await como(U.instr, "select rever_pergunta($1, 'aprovada')", [await versao("1.1")]);
  const cod = await um(U.admin, "select criar_codigo_alunos($1)", [esc]);
  await como(U.aluno, "select entrar_na_escola($1, true)", [cod], "aal1");
  await db.query("insert into instructor_students values ($1, $2, $3)", [esc, U.instr, U.aluno]);
  const nivel = (await db.query("select id from levels where ordem = 1 and school_id is null")).rows[0].id;
  const s = await um(U.aluno, "select iniciar_sessao($1)", [nivel], "aal1");
  const op = (await db.query("select id from options where version_id = $1 and correta", [await versao("1.1")])).rows[0].id;
  await como(U.aluno, "select responder($1, $2, $3)", [s, await versao("1.1"), op], "aal1");
  await como(U.aluno, "select registar_missao('Rua', '[5]', 5, 5)", [], "aal1");
  await como(U.instr, "select ficha_aluno($1)", [U.aluno]);

  const ex = await um(U.aluno, "select exportar_os_meus_dados()", [], "aal1");
  res.push(["exportar: conta, escola, sessões com respostas, missões e consultas",
    [ex.conta.email, ex.conta.alcunha, ex.escolas_como_aluno[0].escola, ex.sessoes.length, ex.sessoes[0].respostas[0].pergunta, ex.missoes.length, ex.consultas_ao_meu_progresso[0].quem],
    ["aluno@x.pt", "aluno", "HP", 1, "1.1", 1, "instr"]]);
  res.push(["exportar do instrutor inclui as revisões que fez", (await um(U.instr, "select exportar_os_meus_dados()", [], "aal1")).revisoes_que_fiz.map((r) => [r.pergunta, r.decisao]), [["1.1", "aprovada"]]]);
  res.push(["sem sessão não há exportação", await (async () => { await db.query("select set_config('request.jwt.claim.sub', '', false)"); return (await db.query("select exportar_os_meus_dados() j")).rows[0].j; })(), null]);

  res.push(["apagar pede a confirmação escrita", erro(await como(U.aluno, "select apagar_a_minha_conta('sim')", [], "aal1"), "Escreve APAGAR"), true]);
  res.push(["quem reviu perguntas não apaga pela app", erro(await como(U.instr, "select apagar_a_minha_conta('APAGAR')", [], "aal1"), "histórico do conteúdo"), true]);
  res.push(["o único administrador não apaga", erro(await como(U.admin, "select apagar_a_minha_conta('APAGAR')", [], "aal1"), "único administrador"), true]);
  await como(U.aluno, "select apagar_a_minha_conta('APAGAR')", [], "aal1");
  const conta = async (t, col = "student_id") => (await db.query(`select count(*)::int n from ${t} where ${col} = $1`, [U.aluno])).rows[0].n;
  res.push(["o aluno apaga a conta: sai tudo o que é dele", [(await db.query("select count(*)::int n from auth.users where id = $1", [U.aluno])).rows[0].n,
    (await db.query("select count(*)::int n from profiles where id = $1", [U.aluno])).rows[0].n, await conta("enrollments"), await conta("lesson_sessions"), await conta("hazard_runs"), await conta("instructor_students")],
    [0, 0, 0, 0, 0, 0]]);
  res.push(["fica o registo de que a conta foi apagada", (await db.query("select count(*)::int n from audit_log where acao = 'apagar_conta' and actor_id = $1", [U.aluno])).rows[0].n, 1]);
  // Com outro administrador, o primeiro já pode apagar (e as licenças que confirmou ficam sem ele)
  await db.query("insert into school_members values ($1, $2, 'admin', true)", [esc, U.admin2]);
  res.push(["com outro administrador, apaga", typeof (await como(U.admin, "select apagar_a_minha_conta('APAGAR')", [], "aal1")) !== "string", true]);
  res.push(["a licença que confirmou continua confirmada, sem o nome dele", (await db.query("select licenca_confirmada_por is null sem, revisor_certificado from profiles where id = $1", [U.instr])).rows[0], { sem: true, revisor_certificado: true }]);
  relatorio(res);
})();
