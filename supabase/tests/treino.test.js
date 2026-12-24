// Simulador e missões guardados na conta (0007).
const { criarBase, relatorio } = require("./base");
(async () => {
  const { db, como, criarUtilizador } = await criarBase();
  const res = [];
  const erro = (r, txt) => typeof r === "string" && r.startsWith("ERRO") && (!txt || r.includes(txt));
  const um = async (u, sql, p = [], aal) => { const r = await como(u, sql, p, aal); return typeof r === "string" ? r : r[0] && Object.values(r[0])[0]; };
  const U = { aluno: "00000000-0000-0000-0000-0000000000a1", outro: "00000000-0000-0000-0000-0000000000a2", admin: "00000000-0000-0000-0000-0000000000d1" };
  for (const [k, id] of Object.entries(U)) await criarUtilizador(id, { alcunha: k });
  const esc = (await db.query("insert into schools (nome, nipc, estado) values ('HP', '999999990', 'ativa') returning id")).rows[0].id;
  await db.query("insert into school_members values ($1, $2, 'admin', true)", [esc, U.admin]);

  res.push(["sem sessão não regista", erro(await (async () => { await db.exec("set role anon"); try { await db.query("select registar_simulador('rotunda-1', '[]', 1, 1)"); return "ok"; } catch (e) { return "ERRO: " + e.message; } finally { await db.exec("reset role"); } })(), "sem acesso"), true]);
  const s1 = await um(U.aluno, "select registar_simulador('rotunda-1', $1, 5, 6)", [JSON.stringify([{ id: "yield", ok: true }])], "aal1");
  res.push(["o aluno regista uma volta do simulador", typeof s1, "string"]);
  res.push(["e uma missão", typeof await um(U.aluno, "select registar_missao('m1', '[5, 3, null]', 8, 15)", [], "aal1"), "string"]);
  res.push(["resultado impossível é recusado", erro(await como(U.aluno, "select registar_simulador('r', '[]', 7, 6)", [], "aal1"), "Resultado inválido"), true]);
  res.push(["pontos acima do máximo são recusados", erro(await como(U.aluno, "select registar_missao('m1', '[]', 16, 15)", [], "aal1"), "Resultado inválido"), true]);
  res.push(["ninguém escreve diretamente", erro(await como(U.aluno, "insert into sim_runs (student_id, cenario, decisoes, certas, total) values ($1, 'x', '[]', 1, 1)", [U.aluno], "aal1")), true]);
  res.push(["o aluno lê os seus", [(await como(U.aluno, "select count(*)::int n from sim_runs", [], "aal1"))[0].n, (await como(U.aluno, "select count(*)::int n from hazard_runs", [], "aal1"))[0].n], [1, 1]]);
  res.push(["outro aluno não lê", (await como(U.outro, "select count(*)::int n from sim_runs", [], "aal1"))[0].n, 0]);
  const t = await um(U.aluno, "select treino_do_aluno($1)", [U.aluno], "aal1");
  res.push(["o aluno vê o seu treino", [t.simulador[0].certas, t.missoes[0].pontos, t.missoes[0].maximo], [5, 8, 15]]);
  res.push(["outro aluno não vê o treino", await um(U.outro, "select treino_do_aluno($1)", [U.aluno], "aal1"), null]);

  // A escola vê com as regras da atividade
  await db.query("update sim_runs set criado_em = now() - interval '3 days'; ");
  await db.query("update hazard_runs set criado_em = now() - interval '3 days'");
  await db.query("insert into enrollments (student_id, school_id, estado, aceite_em) values ($1, $2, 'ativa', now() - interval '1 day')", [U.aluno, esc]);
  res.push(["a escola não vê o treino de antes de o aluno entrar", (await um(U.admin, "select treino_do_aluno($1)", [U.aluno])).simulador.length, 0]);
  await um(U.aluno, "select registar_simulador('rotunda-3', '[]', 7, 7)", [], "aal1");
  const t2 = await um(U.admin, "select treino_do_aluno($1)", [U.aluno]);
  res.push(["vê o de depois", [t2.simulador.length, t2.simulador[0].cenario, t2.missoes.length], [1, "rotunda-3", 0]]);
  const al = await como(U.admin, "select ultima_atividade > now() - interval '1 minute' recente from alunos_da_escola($1)", [esc]);
  res.push(["o simulador conta como última atividade na lista", al[0].recente, true]);
  await db.query("update enrollments set partilha_historico = true");
  res.push(["com o histórico partilhado, vê tudo", (await um(U.admin, "select treino_do_aluno($1)", [U.aluno])).simulador.length, 2]);
  for (let i = 0; i < 29; i++) await como(U.aluno, "select registar_missao('m1', '[]', 1, 15)", [], "aal1");
  res.push(["30 resultados em 10 minutos: pausa", erro(await como(U.aluno, "select registar_missao('m1', '[]', 1, 15)", [], "aal1"), "Faz uma pausa"), true]);
  relatorio(res);
})();
