// Escolas (0005): criar escolas, convites da equipa, códigos dos alunos e painel essencial.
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

  const U = {
    eunice: "00000000-0000-0000-0000-0000000000e1", diretor: "00000000-0000-0000-0000-0000000000d1",
    instr: "00000000-0000-0000-0000-0000000000c1", sec: "00000000-0000-0000-0000-0000000000c2",
    aluno: "00000000-0000-0000-0000-0000000000a1", aluno2: "00000000-0000-0000-0000-0000000000a2",
    intruso: "00000000-0000-0000-0000-0000000000f1", naoconf: "00000000-0000-0000-0000-0000000000f2",
  };
  await criarUtilizador(U.eunice, { alcunha: "Eunice" }, "email", "eunice@skyxlee.pt");
  await criarUtilizador(U.diretor, { alcunha: "Diretor" }, "email", "Diretor@Escola.pt");
  await criarUtilizador(U.instr, { alcunha: "Ana (instrutora)" }, "email", "ana@escola.pt");
  await criarUtilizador(U.sec, { alcunha: "Secretaria" }, "email", "sec@escola.pt");
  await criarUtilizador(U.aluno, { alcunha: "Rita" });
  await criarUtilizador(U.aluno2, { alcunha: "Tiago" });
  await criarUtilizador(U.intruso, { alcunha: "Intruso" }, "email", "intruso@x.pt");
  await criarUtilizador(U.naoconf, { alcunha: "Sem confirmar" }, "email", "sec2@escola.pt", false);
  await db.query("update profiles set papel_plataforma = 'admin' where id = $1", [U.eunice]);

  // 1. A CartaX cria a escola
  res.push(["NIPC com dígito de controlo errado é recusado", erro(await como(U.eunice, "select criar_escola('Escola HP', '500000001', 'diretor@escola.pt')"), "NIPC inválido"), true]);
  res.push(["sem o segundo fator, a CartaX não cria escolas", erro(await como(U.eunice, "select criar_escola('Escola HP', '999999990', 'diretor@escola.pt')", [], "aal1"), "sem acesso"), true]);
  res.push(["um aluno não cria escolas", erro(await como(U.aluno, "select criar_escola('Escola HP', '999999990', 'diretor@escola.pt')"), "sem acesso"), true]);
  const nova = await um(U.eunice, "select criar_escola('Escola HP', '999999990', 'diretor@escola.pt')");
  const esc = nova.escola, tokAdmin = nova.token;
  res.push(["escola criada ativa, com o token do convite do administrador", [typeof esc, tokAdmin.length, (await db.query("select estado from schools where id = $1", [esc])).rows[0].estado], ["string", 64, "ativa"]]);
  res.push(["o token não fica guardado, só o hash", (await db.query("select count(*)::int n from school_invites where token_hash = $1", [tokAdmin])).rows[0].n, 0]);
  res.push(["NIPC repetido é recusado", erro(await como(U.eunice, "select criar_escola('Outra', '999999990', 'x@y.pt')"), "Já existe"), true]);
  res.push(["a CartaX vê a lista de escolas", (await como(U.eunice, "select nome, alunos, equipa, convites_pendentes from escolas_da_plataforma()")), [{ nome: "Escola HP", alunos: 0, equipa: 0, convites_pendentes: 1 }]]);
  res.push(["mais ninguém vê a lista", (await como(U.aluno, "select count(*)::int n from escolas_da_plataforma()"))[0].n, 0]);
  res.push(["ninguém chama criar_convite diretamente", erro(await como(U.eunice, "select criar_convite($1, 'a@b.pt', 'admin')", [esc]), "permission denied"), true]);

  // 2. Convite da equipa
  const vc = await um(U.intruso, "select ver_convite($1)", [tokAdmin], "aal1");
  res.push(["o link mostra a escola, o papel e o email escondido", [vc.escola, vc.perfil, vc.email, vc.estado, vc.meu], ["Escola HP", "admin", "d•••@escola.pt", "valido", false]]);
  res.push(["outra conta não aceita o convite", erro(await como(U.intruso, "select aceitar_convite($1)", [tokAdmin], "aal1"), "outro email"), true]);
  res.push(["token errado não serve", erro(await como(U.diretor, "select aceitar_convite('abc')", [], "aal1"), "não existe"), true]);
  const ac = await um(U.diretor, "select aceitar_convite($1)", [tokAdmin], "aal1");
  res.push(["o diretor aceita (email com maiúsculas também serve) e fica administrador", [ac.nome, ac.perfil], ["Escola HP", "admin"]]);
  res.push(["o mesmo convite não se usa duas vezes", erro(await como(U.diretor, "select aceitar_convite($1)", [tokAdmin], "aal1"), "já foi usado"), true]);
  res.push(["sem o segundo fator, o administrador não convida", erro(await como(U.diretor, "select convidar_equipa($1, 'ana@escola.pt', 'instrutor')", [esc], "aal1"), "sem acesso"), true]);
  const t1 = await um(U.diretor, "select convidar_equipa($1, 'ana@escola.pt', 'instrutor')", [esc]);
  const t2 = await um(U.diretor, "select convidar_equipa($1, ' ANA@escola.pt ', 'instrutor')", [esc]);
  res.push(["convidar de novo substitui o link anterior", [erro(await como(U.instr, "select aceitar_convite($1)", [t1], "aal1"), "não existe"), (await como(U.diretor, "select count(*)::int n from convites_da_escola($1)", [esc]))[0].n], [true, 1]]);
  res.push(["email inválido é recusado", erro(await como(U.diretor, "select convidar_equipa($1, 'ana', 'instrutor')", [esc]), "Email inválido"), true]);
  res.push(["a instrutora aceita", (await um(U.instr, "select aceitar_convite($1)", [t2], "aal1")).perfil, "instrutor"]);
  res.push(["quem já está na equipa não é convidado outra vez", erro(await como(U.diretor, "select convidar_equipa($1, 'ana@escola.pt', 'revisor')", [esc]), "já faz parte"), true]);
  const t3 = await um(U.diretor, "select convidar_equipa($1, 'sec2@escola.pt', 'secretaria')", [esc]);
  res.push(["email por confirmar não aceita convites", erro(await como(U.naoconf, "select aceitar_convite($1)", [t3], "aal1"), "Confirma primeiro"), true]);
  res.push(["a instrutora não convida (só o administrador)", erro(await como(U.instr, "select convidar_equipa($1, 'x@y.pt', 'admin')", [esc]), "sem acesso"), true]);
  const cv = (await como(U.diretor, "select convite from convites_da_escola($1)", [esc]))[0].convite;
  await como(U.diretor, "select anular_convite($1)", [cv]);
  res.push(["anular o convite apaga-o", [(await como(U.diretor, "select count(*)::int n from convites_da_escola($1)", [esc]))[0].n, erro(await como(U.naoconf, "select aceitar_convite($1)", [t3], "aal1"), "não existe")], [0, true]]);
  const t4 = await um(U.diretor, "select convidar_equipa($1, 'sec@escola.pt', 'secretaria')", [esc]);
  await como(U.sec, "select aceitar_convite($1)", [t4], "aal1");
  res.push(["o administrador vê a equipa com emails e licenças",
    (await como(U.diretor, "select alcunha, email, perfil::text from equipa_da_escola($1)", [esc])).map((r) => [r.alcunha, r.email, r.perfil]),
    [["Diretor", "Diretor@Escola.pt", "admin"], ["Secretaria", "sec@escola.pt", "secretaria"], ["Ana (instrutora)", "ana@escola.pt", "instrutor"]]]);
  res.push(["a instrutora não vê a equipa", (await como(U.instr, "select count(*)::int n from equipa_da_escola($1)", [esc]))[0].n, 0]);
  res.push(["a escola nunca fica sem administrador", erro(await como(U.diretor, "select desativar_membro($1, $2)", [esc, U.diretor]), "sem administrador"), true]);

  // 3. Códigos dos alunos
  res.push(["o aluno não cria códigos", erro(await como(U.aluno, "select criar_codigo_alunos($1)", [esc]), "sem acesso"), true]);
  const cod = await um(U.instr, "select criar_codigo_alunos($1, 30)", [esc]);
  res.push(["a instrutora cria um código de 8 caracteres sem letras ambíguas", /^[A-HJKMNP-Z2-9]{8}$/.test(cod), true]);
  const vk = await um(U.aluno, "select ver_codigo($1)", [cod.slice(0, 4).toLowerCase() + "-" + cod.slice(4)], "aal1");
  res.push(["o aluno vê a escola do código (com hífen e minúsculas)", [vk.escola, vk.estado], ["Escola HP", "valido"]]);
  // atividade antes de entrar na escola
  const nivel1 = (await db.query("select id from levels where ordem = 1 and school_id is null")).rows[0].id;
  const versao = async (c) => (await db.query("select v.id from question_versions v join questions q on q.id = v.question_id where q.codigo = $1", [c])).rows[0].id;
  const opcao = async (c, certa) => (await db.query("select id from options where version_id = $1 and correta = $2 limit 1", [await versao(c), certa])).rows[0].id;
  await db.query("update profiles set revisor_certificado = true where id = $1", [U.instr]);
  for (const c of ["1.1", "1.2", "1.3"]) await como(U.instr, "select rever_pergunta($1, 'aprovada')", [await versao(c)]);
  const s0 = await um(U.aluno, "select iniciar_sessao($1)", [nivel1], "aal1");
  await como(U.aluno, "select responder($1, $2, $3)", [s0, await versao("1.1"), await opcao("1.1", false)], "aal1");
  await db.exec("update answers set criado_em = now() - interval '5 days'; update lesson_sessions set inicio = now() - interval '5 days'");

  const ent = await um(U.aluno, "select entrar_na_escola($1, false)", [cod], "aal1");
  res.push(["o aluno entra na escola com o código", ent.nome, "Escola HP"]);
  res.push(["o código conta o uso", (await como(U.instr, "select usos from codigos_da_escola($1)", [esc]))[0].usos, 1]);
  res.push(["entrar outra vez não duplica", [(await um(U.aluno, "select entrar_na_escola($1)", [cod], "aal1")).nome, (await db.query("select count(*)::int n from enrollments where student_id = $1", [U.aluno])).rows[0].n], ["Escola HP", 1]]);
  res.push(["a equipa não entra como aluna da própria escola", erro(await como(U.instr, "select entrar_na_escola($1)", [cod], "aal1"), "equipa desta escola"), true]);
  res.push(["código inexistente", erro(await como(U.aluno2, "select entrar_na_escola('ZZZZZZZZ')", [], "aal1"), "não existe"), true]);
  // segunda escola
  const esc2 = (await um(U.eunice, "select criar_escola('Escola B', '503504564', 'b@b.pt')")).escola;
  await db.query("insert into school_members values ($1, $2, 'admin', true)", [esc2, U.intruso]);
  const codB = await um(U.intruso, "select criar_codigo_alunos($1)", [esc2]);
  res.push(["o aluno não fica em duas escolas", erro(await como(U.aluno, "select entrar_na_escola($1)", [codB], "aal1"), "Já estás associado à escola Escola HP"), true]);
  res.push(["código de 200 dias é recusado", erro(await como(U.instr, "select criar_codigo_alunos($1, 200)", [esc]), "entre 1 e 180"), true]);

  // 4. Painel
  const s1 = await um(U.aluno, "select iniciar_sessao($1)", [nivel1], "aal1");
  await como(U.aluno, "select responder($1, $2, $3)", [s1, await versao("1.2"), await opcao("1.2", true)], "aal1");
  await como(U.aluno, "select responder($1, $2, $3)", [s1, await versao("1.3"), await opcao("1.3", false)], "aal1");
  await como(U.aluno, "select terminar_sessao($1)", [s1], "aal1");
  await um(U.aluno2, "select entrar_na_escola($1, true)", [cod], "aal1");
  const lista = async (u) => como(u, "select alcunha, pode_ver, respondidas, dominadas, disponiveis, pct_30_dias::int pct from alunos_da_escola($1)", [esc]);
  res.push(["o administrador vê os alunos e o progresso desde a entrada na escola (sem histórico)",
    await lista(U.diretor), [{ alcunha: "Rita", pode_ver: true, respondidas: 2, dominadas: 1, disponiveis: 3, pct: 50 }, { alcunha: "Tiago", pode_ver: true, respondidas: 0, dominadas: 0, disponiveis: 3, pct: null }]]);
  res.push(["a instrutora sem alunos atribuídos vê a lista, mas sem números",
    (await lista(U.instr)).map((r) => [r.alcunha, r.pode_ver, r.respondidas]), [["Rita", false, null], ["Tiago", false, null]]]);
  res.push(["outra escola não vê estes alunos", (await como(U.intruso, "select count(*)::int n from alunos_da_escola($1)", [esc]))[0].n, 0]);
  res.push(["a instrutora não atribui alunos", erro(await como(U.instr, "select atribuir_instrutor($1, $2)", [U.aluno, U.instr])), true]);
  res.push(["só se atribui um instrutor da equipa", erro(await como(U.diretor, "select atribuir_instrutor($1, $2)", [U.aluno, U.sec]), "instrutor da equipa"), true]);
  await como(U.diretor, "select atribuir_instrutor($1, $2)", [U.aluno, U.instr]);
  res.push(["com o aluno atribuído, a instrutora vê os números dele", (await lista(U.instr)).map((r) => [r.alcunha, r.respondidas]), [["Rita", 2], ["Tiago", null]]]);
  const f = await um(U.instr, "select ficha_aluno($1)", [U.aluno]);
  res.push(["ficha: tema 1 com 2 respondidas e 1 dominada; a 1.3 para rever; 1 sessão (a de antes não conta)",
    [f.alcunha, f.instrutor, f.temas[0].respondidas, f.temas[0].dominadas, f.a_rever.map((x) => x.codigo), f.sessoes.length, Number(f.sessoes[0].pct)],
    ["Rita", "Ana (instrutora)", 2, 1, ["1.3"], 1, 50]]);
  res.push(["a ficha sem o segundo fator é recusada", erro(await como(U.instr, "select ficha_aluno($1)", [U.aluno], "aal1"), "sem acesso"), true]);
  res.push(["a ficha de um aluno não atribuído é recusada", erro(await como(U.instr, "select ficha_aluno($1)", [U.aluno2]), "sem acesso"), true]);
  res.push(["a secretaria não vê a ficha (opção da escola desligada)", erro(await como(U.sec, "select ficha_aluno($1)", [U.aluno])), true]);
  await um(U.aluno, "select partilhar_historico(true)", [], "aal1");
  const f2 = await um(U.diretor, "select ficha_aluno($1)", [U.aluno]);
  res.push(["com o histórico partilhado, a escola vê também o que fez antes", [f2.temas[0].respondidas, f2.sessoes.length], [3, 2]]);
  const vistas = await como(U.aluno, "select quem, escola from consultas_ao_meu_progresso()", [], "aal1");
  res.push(["o aluno vê quem consultou a sua ficha", vistas, [{ quem: "Diretor", escola: "Escola HP" }, { quem: "Ana (instrutora)", escola: "Escola HP" }]]);
  res.push(["o aluno 2 não vê consultas de outros", (await como(U.aluno2, "select count(*)::int n from consultas_ao_meu_progresso()", [], "aal1"))[0].n, 0]);
  res.push(["o aluno não abre fichas", erro(await como(U.aluno2, "select ficha_aluno($1)", [U.aluno], "aal1"), "sem acesso"), true]);

  // Sair da escola e tirar da equipa
  await um(U.aluno, "select sair_da_escola()", [], "aal1");
  res.push(["o aluno sai: a escola deixa de o ver e a atribuição acaba",
    [(await lista(U.diretor)).map((r) => r.alcunha), (await db.query("select count(*)::int n from instructor_students")).rows[0].n, erro(await como(U.instr, "select ficha_aluno($1)", [U.aluno]), "sem acesso")], [["Tiago"], 0, true]]);
  res.push(["depois de sair, pode entrar noutra escola", (await um(U.aluno, "select entrar_na_escola($1)", [codB], "aal1")).nome, "Escola B"]);
  await como(U.diretor, "select desativar_membro($1, $2)", [esc, U.instr]);
  res.push(["a instrutora tirada da equipa deixa de criar códigos", erro(await como(U.instr, "select criar_codigo_alunos($1)", [esc]), "sem acesso"), true]);
  await como(U.diretor, "select anular_codigo($1)", [cod]);
  res.push(["código anulado já não serve", [(await um(U.intruso, "select ver_codigo($1)", [cod], "aal1")).estado, erro(await como(U.intruso, "select entrar_na_escola($1)", [cod], "aal1"), "já não é válido")], ["expirado", true]]);
  res.push(["tudo fica no registo de auditoria",
    (await db.query("select acao, count(*)::int n from audit_log group by acao order by acao")).rows.map((r) => r.acao),
    ["aceitar_convite", "anular_codigo", "anular_convite", "atribuir_instrutor", "convidar_equipa", "criar_codigo", "criar_escola", "desativar_membro", "entrar_na_escola", "partilhar_historico", "rever_pergunta", "sair_da_escola", "ver_aluno"]]);
  res.push(["ninguém escreve diretamente nas associações", erro(await como(U.aluno2, "update enrollments set partilha_historico = false", [], "aal1")), true]);
  relatorio(res);
})();
