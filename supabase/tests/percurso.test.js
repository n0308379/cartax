// Percurso do aluno (0004): prática por tema, correção na base de dados, progresso e traduções em inglês.
const fs = require("fs");
const path = require("path");
const { criarBase, relatorio } = require("./base");
(async () => {
  const { db, como, criarUtilizador } = await criarBase();
  const dir = path.join(__dirname, "..", "dados");
  for (let i = 1; i <= 4; i++) await db.exec(fs.readFileSync(path.join(dir, `perguntas_base_${i}.sql`), "utf8"));
  const res = [];
  const erro = (r, txt) => typeof r === "string" && r.startsWith("ERRO") && (!txt || r.includes(txt));

  const U = {
    cert: "00000000-0000-0000-0000-0000000000b2",
    aluno: "00000000-0000-0000-0000-0000000000a1", outro: "00000000-0000-0000-0000-0000000000a2",
  };
  for (const id of Object.values(U)) await criarUtilizador(id);
  const esc = (await db.query("insert into schools (nome, nipc, estado) values ('HP', '500000001', 'ativa') returning id")).rows[0].id;
  await db.query("insert into school_members values ($1,$2,'instrutor',true)", [esc, U.cert]);
  await db.query("update profiles set revisor_certificado = true where id = $1", [U.cert]);
  const versao = async (codigo) => (await db.query(
    "select v.id from question_versions v join questions q on q.id = v.question_id where q.codigo = $1 order by v.numero desc limit 1", [codigo])).rows[0].id;
  const opcao = async (codigo, certa) => (await db.query(
    "select o.id from options o where o.version_id = $1 and o.correta = $2 order by o.ordem limit 1", [await versao(codigo), certa])).rows[0].id;
  const nivel = async (n) => (await db.query("select id from levels where school_id is null and ordem = $1", [n])).rows[0].id;
  for (const c of ["1.1", "1.2", "1.3", "2.1"]) await como(U.cert, "select rever_pergunta($1, 'aprovada')", [await versao(c)]);
  const N1 = await nivel(1);

  // O percurso só mostra o que está publicado
  const p0 = await como(U.aluno, "select * from percurso()", [], "aal1");
  res.push(["16 temas no percurso", p0.length, 16]);
  res.push(["tema 1 com 3 publicadas e o 2 com 1, sem respostas",
    [p0[0].tema_n, p0[0].disponiveis, p0[0].respondidas, p0[1].disponiveis, p0[2].disponiveis], [1, 3, 0, 1, 0]]);
  await db.query("select set_config('request.jwt.claim.sub', '', false), set_config('request.jwt.claims', '', false)");
  await db.exec("set role anon");
  res.push(["sem sessão, não há percurso", (await db.query("select count(*)::int n from percurso()")).rows[0].n, 0]);
  await db.exec("reset role");

  const pt = (await como(U.aluno, "select perguntas_do_tema($1) p", [N1], "aal1"))[0].p;
  res.push(["perguntas do tema 1: as 3 publicadas, por ordem", pt.map((p) => p.codigo), ["1.1", "1.2", "1.3"]]);
  res.push(["cada uma com 3 opções e sem a resposta certa", pt.map((p) => [p.opcoes.length, p.opcoes.some((o) => "correta" in o || "explicacao" in o)]), [[3, false], [3, false], [3, false]]]);
  res.push(["a 1.1 traz a cena para desenhar, em português", [pt[0].lingua, pt[0].cenas[0].tipo, !!pt[0].cenas[0].descricao], ["pt", "ilustracao", true]]);
  res.push(["o aluno não lê a resposta certa diretamente", erro(await como(U.aluno, "select correta from options limit 1", [], "aal1"), "permission denied"), true]);
  res.push(["mas lê o texto das opções publicadas", (await como(U.aluno, "select count(*)::int n from options", [], "aal1"))[0].n, 12]);
  res.push(["nem pela ficha de revisão", (await como(U.aluno, "select pergunta_para_rever($1) f", [await versao("1.1")], "aal1"))[0].f.opcoes, []]);
  res.push(["quem revê continua a ver a certa e as ajudas na ficha",
    (await como(U.cert, "select pergunta_para_rever($1) f", [await versao("1.1")]))[0].f.opcoes.map((o) => [o.correta, !!o.explicacao]), [[true, false], [false, true], [false, true]]]);

  // Sessão e respostas
  res.push(["ninguém escreve sessões diretamente", erro(await como(U.aluno, "insert into lesson_sessions (student_id) values ($1)", [U.aluno], "aal1")), true]);
  res.push(["nem respostas", erro(await como(U.aluno, "insert into answers (session_id, version_id, certa, tentativa) select id, $1, true, 1 from lesson_sessions limit 1", [await versao("1.1")], "aal1")), true]);
  const s1 = (await como(U.aluno, "select iniciar_sessao($1) s", [N1], "aal1"))[0].s;
  const r1 = (await como(U.aluno, "select responder($1, $2, $3) r", [s1, await versao("1.1"), await opcao("1.1", false)], "aal1"))[0].r;
  res.push(["resposta errada: corrigida na base, com a ajuda, a regra e a base legal",
    [r1.certa, r1.tentativa, r1.opcao_certa === await opcao("1.1", true), !!r1.ajuda, !!r1.regra, !!r1.artigo, !!r1.exemplo], [false, 1, true, true, true, true, true]]);
  const r2 = (await como(U.aluno, "select responder($1, $2, $3) r", [s1, await versao("1.1"), await opcao("1.1", true)], "aal1"))[0].r;
  res.push(["segunda tentativa certa, sem ajuda", [r2.certa, r2.tentativa, r2.ajuda], [true, 2, null]]);
  res.push(["1.2 certa à primeira", (await como(U.aluno, "select responder($1, $2, $3) r", [s1, await versao("1.2"), await opcao("1.2", true)], "aal1"))[0].r.tentativa, 1]);
  res.push(["pergunta por publicar é recusada",
    erro(await como(U.aluno, "select responder($1, $2, $3)", [s1, await versao("1.4"), await opcao("1.4", true)], "aal1"), "não está disponível"), true]);
  res.push(["opção de outra pergunta é recusada",
    erro(await como(U.aluno, "select responder($1, $2, $3)", [s1, await versao("1.3"), await opcao("1.1", true)], "aal1"), "inválida"), true]);
  res.push(["outro aluno não responde na sessão de outro",
    erro(await como(U.outro, "select responder($1, $2, $3)", [s1, await versao("1.3"), await opcao("1.3", true)], "aal1"), "sem acesso"), true]);
  res.push(["fim da sessão: 50 % certas à primeira", Number((await como(U.aluno, "select terminar_sessao($1) p", [s1], "aal1"))[0].p), 50]);
  res.push(["sessão terminada não aceita respostas",
    erro(await como(U.aluno, "select responder($1, $2, $3)", [s1, await versao("1.3"), await opcao("1.3", true)], "aal1"), "sem acesso"), true]);

  // Progresso
  const t1 = async (u) => (await como(u, "select disponiveis, respondidas, dominadas from percurso() where tema_n = 1", [], "aal1"))[0];
  res.push(["progresso guardado na conta: 2 respondidas, 2 dominadas", await t1(U.aluno), { disponiveis: 3, respondidas: 2, dominadas: 2 }]);
  const s2 = (await como(U.aluno, "select iniciar_sessao($1) s", [N1], "aal1"))[0].s;
  await como(U.aluno, "select responder($1, $2, $3)", [s2, await versao("1.1"), await opcao("1.1", false)], "aal1");
  res.push(["errar outra vez a 1.1 tira-a das dominadas", await t1(U.aluno), { disponiveis: 3, respondidas: 2, dominadas: 1 }]);
  res.push(["o progresso de cada aluno é só seu", await t1(U.outro), { disponiveis: 3, respondidas: 0, dominadas: 0 }]);
  res.push(["cada pergunta traz a minha última resposta",
    (await como(U.aluno, "select perguntas_do_tema($1) p", [N1], "aal1"))[0].p.map((q) => q.minha), [false, true, null]]);
  res.push(["outro aluno não vê as respostas de outro",
    [(await como(U.outro, "select perguntas_do_tema($1) p", [N1], "aal1"))[0].p.map((q) => q.minha), (await como(U.outro, "select count(*)::int n from ultimas_respostas()", [], "aal1"))[0].n], [[null, null, null], 0]]);
  res.push(["outro aluno não vê as sessões de outro", (await como(U.outro, "select count(*)::int n from lesson_sessions", [], "aal1"))[0].n, 0]);

  // Versão nova da pergunta: o progresso conta por pergunta e não se perde
  await db.query(`with q as (select id from questions where codigo = '1.2'),
    v as (insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
          select id, 2, 'Enunciado revisto', 'art.', 'regra', 'exemplo', 'publicada' from q returning id, question_id),
    o as (insert into options (version_id, ordem, texto, correta) select v.id, x.o, x.t, x.c from v,
          (values (1, 'a', true), (2, 'b', false), (3, 'c', false)) x(o, t, c))
    update questions set versao_publicada_id = (select id from v) where id = (select question_id from v)`);
  await db.query("update question_versions set estado = 'retirada' where numero = 1 and question_id = (select id from questions where codigo = '1.2')");
  res.push(["versão nova da 1.2: continua respondida e dominada", await t1(U.aluno), { disponiveis: 3, respondidas: 2, dominadas: 1 }]);
  res.push(["a prática passa a mostrar a versão nova", (await como(U.aluno, "select perguntas_do_tema($1) p", [N1], "aal1"))[0].p[1].enunciado, "Enunciado revisto"]);

  // Inglês
  const v11 = await versao("1.1");
  await db.query(`insert into version_translations (version_id, lingua, enunciado, regra, artigo, exemplo)
    values ($1, 'en', 'At this junction, who goes first?', 'Rule in English', 'Highway Code (Código da Estrada), art. 30', 'Example in English')`, [v11]);
  await db.query(`insert into option_translations (option_id, lingua, texto, explicacao)
    select id, 'en', 'EN ' || ordem, case when correta then null else 'Help in English' end from options where version_id = $1`, [v11]);
  const en = async () => (await como(U.aluno, "select perguntas_do_tema($1, 'en') p", [N1], "aal1"))[0].p;
  res.push(["tradução por rever não aparece: fica em português", (await en())[0].lingua, "pt"]);
  res.push(["quem revê lê a tradução por rever; o aluno não",
    [(await como(U.cert, "select count(*)::int n from version_translations"))[0].n, (await como(U.aluno, "select count(*)::int n from version_translations", [], "aal1"))[0].n], [1, 0]]);
  res.push(["ninguém escreve traduções diretamente",
    erro(await como(U.cert, "update version_translations set estado = 'publicada'")), true]);
  await db.query("update version_translations set estado = 'publicada'");
  const e = await en();
  res.push(["tradução publicada: a 1.1 em inglês, a 1.2 sem tradução fica em português",
    [e[0].lingua, e[0].enunciado, e[0].opcoes[0].texto, e[1].lingua], ["en", "At this junction, who goes first?", "EN 1", "pt"]]);
  const s3 = (await como(U.aluno, "select iniciar_sessao($1) s", [N1], "aal1"))[0].s;
  const r3 = (await como(U.aluno, "select responder($1, $2, $3, 'en') r", [s3, v11, await opcao("1.1", false)], "aal1"))[0].r;
  res.push(["correção em inglês", [r3.ajuda, r3.regra, r3.artigo], ["Help in English", "Rule in English", "Highway Code (Código da Estrada), art. 30"]]);
  res.push(["em português continua igual", (await como(U.aluno, "select perguntas_do_tema($1) p", [N1], "aal1"))[0].p[0].lingua, "pt"]);

  // Língua preferida
  res.push(["o aluno escolhe inglês", (await como(U.aluno, "update profiles set lingua = 'en' where id = $1 returning lingua", [U.aluno], "aal1"))[0].lingua, "en"]);
  res.push(["só português ou inglês", erro(await como(U.aluno, "update profiles set lingua = 'fr' where id = $1", [U.aluno], "aal1")), true]);
  relatorio(res);
})();
