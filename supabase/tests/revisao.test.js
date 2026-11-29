// Revisão das perguntas com login (0003) e carregamento das 200 perguntas base.
const fs = require("fs");
const path = require("path");
const { criarBase, relatorio } = require("./base");
(async () => {
  const { db, como, criarUtilizador } = await criarBase();
  const dir = path.join(__dirname, "..", "dados");
  // Partes por ordem inversa, e a 1.ª duas vezes, para provar que não dependem da ordem nem duplicam.
  for (const f of ["perguntas_base_4.sql", "perguntas_base_3.sql", "perguntas_base_2.sql", "perguntas_base_1.sql", "perguntas_base_1.sql"]) {
    await db.exec(fs.readFileSync(path.join(dir, f), "utf8"));
  }
  const n = async (sql) => (await db.query(sql)).rows[0].n;
  const res = [];
  res.push(["200 perguntas, 200 versões em revisão", [await n("select count(*)::int n from questions"), await n("select count(*)::int n from question_versions where estado = 'em_revisao'")], [200, 200]]);
  res.push(["600 opções, uma certa por pergunta", [await n("select count(*)::int n from options"), await n("select count(*)::int n from options where correta")], [600, 200]]);
  res.push(["as erradas têm todas ajuda", await n("select count(*)::int n from options where not correta and coalesce(explicacao, '') = ''"), 0]);
  res.push(["62 ilustrações e 10 fotografias por fazer", [await n("select count(*)::int n from scenes where tipo = 'ilustracao'"), await n("select count(*)::int n from scenes where tipo = 'fotografia'")], [62, 10]]);
  res.push(["16 níveis, um por tema", await n("select count(*)::int n from levels"), 16]);
  res.push(["unidades do programa", (await db.query("select unidade, count(*)::int n from questions group by 1 order by 1")).rows.map((r) => r.unidade + ":" + r.n).join(" "),
    "I-a:15 I-b:40 I-c:55 II:20 III:26 IV:15 V:14 VI:15"]);

  const U = {
    instr: "00000000-0000-0000-0000-0000000000b1", cert: "00000000-0000-0000-0000-0000000000b2",
    aluno: "00000000-0000-0000-0000-0000000000a1", outra: "00000000-0000-0000-0000-0000000000b3",
  };
  for (const id of Object.values(U)) await criarUtilizador(id);
  const esc = (await db.query("insert into schools (nome, nipc, estado) values ('HP', '500000001', 'ativa') returning id")).rows[0].id;
  const pend = (await db.query("insert into schools (nome, nipc, estado) values ('Por verificar', '500000002', 'pendente') returning id")).rows[0].id;
  await db.query("insert into school_members values ($1,$2,'instrutor',true),($1,$3,'instrutor',true),($4,$5,'instrutor',true)", [esc, U.instr, U.cert, pend, U.outra]);
  await db.query("update profiles set revisor_certificado = true where id = $1", [U.cert]);
  const versao = async (codigo) => (await db.query("select v.id from question_versions v join questions q on q.id = v.question_id where q.codigo = $1", [codigo])).rows[0].id;

  // Leitura
  res.push(["instrutor com 2.º fator vê as 200 por rever", (await como(U.instr, "select count(*)::int n from lista_revisao()"))[0].n, 200]);
  res.push(["instrutor sem 2.º fator não vê nenhuma", (await como(U.instr, "select count(*)::int n from lista_revisao()", [], "aal1"))[0].n, 0]);
  res.push(["aluno não vê as perguntas por publicar", (await como(U.aluno, "select count(*)::int n from lista_revisao()", [], "aal1"))[0].n, 0]);
  res.push(["instrutor de escola por verificar não vê", (await como(U.outra, "select count(*)::int n from lista_revisao()"))[0].n, 0]);
  const ficha = (await como(U.instr, "select pergunta_para_rever($1) f", [await versao("1.1")]))[0].f;
  res.push(["ficha traz opções com ajudas e a cena", [ficha.codigo, ficha.opcoes.length, ficha.opcoes.filter((o) => o.explicacao).length, ficha.cenas[0].tipo, !!ficha.cenas[0].descricao.peca], ["1.1", 3, 2, "ilustracao", true]]);
  res.push(["lista vem por ordem de tema e número", (await como(U.instr, "select codigo from lista_revisao() limit 3")).map((r) => r.codigo), ["1.1", "1.2", "1.3"]]);

  // Revisão
  res.push(["pedir correção sem comentário é recusado",
    String(await como(U.instr, "select rever_pergunta($1, 'alteracao', '  ')", [await versao("1.2")])).includes("corrigido"), true]);
  res.push(["instrutor sem licença confirmada aprova: fica registada, não publica",
    (await como(U.instr, "select rever_pergunta($1, 'aprovada') r", [await versao("1.1")]))[0].r, "registada"]);
  res.push(["a versão continua em revisão", await n(`select count(*)::int n from question_versions where estado = 'em_revisao' and id = '${await versao("1.1")}'`), 1]);
  res.push(["instrutor certificado aprova: publica", (await como(U.cert, "select rever_pergunta($1, 'aprovada') r", [await versao("1.1")]))[0].r, "publicada"]);
  res.push(["versão publicada, cena publicada, pergunta aponta para ela",
    (await db.query(`select v.estado::text e, (select estado::text from scenes where version_id = v.id) c, q.versao_publicada_id = v.id p
      from question_versions v join questions q on q.id = v.question_id where q.codigo = '1.1'`)).rows[0], { e: "publicada", c: "publicada", p: true }]);
  res.push(["aluno vê a pergunta publicada e as opções",
    (await como(U.aluno, "select (select count(*) from question_versions)::int v, (select count(*) from options)::int o", [], "aal1"))[0], { v: 1, o: 3 }]);
  res.push(["versão publicada já não se revê",
    String(await como(U.instr, "select rever_pergunta($1, 'aprovada')", [await versao("1.1")])).includes("já não está em revisão"), true]);
  res.push(["pedido de correção passa a «a rever»",
    [(await como(U.instr, "select rever_pergunta($1, 'alteracao', 'Falta o artigo') r", [await versao("1.2")]))[0].r,
     await n(`select count(*)::int n from question_versions where estado = 'a_rever' and id = '${await versao("1.2")}'`)], ["registada", 1]]);
  res.push(["com pedido de correção por resolver, a aprovação não publica",
    (await como(U.cert, "select rever_pergunta($1, 'aprovada') r", [await versao("1.2")]))[0].r, "registada"]);
  const l = (await como(U.instr, "select aprovacoes, pedidos, minha from lista_revisao() where codigo = '1.2'"))[0];
  res.push(["lista mostra aprovações, pedidos e a minha decisão", l, { aprovacoes: 1, pedidos: 1, minha: "alteracao" }]);
  res.push(["ficha mostra as revisões, com a minha marcada",
    (await como(U.instr, "select pergunta_para_rever($1) f", [await versao("1.2")]))[0].f.revisoes.map((r) => [r.decisao, r.minha]), [["alteracao", true], ["aprovada", false]]]);
  res.push(["sem 2.º fator não se revê",
    String(await como(U.instr, "select rever_pergunta($1, 'aprovada')", [await versao("1.3")], "aal1")).includes("sem acesso"), true]);
  res.push(["aluno não revê", String(await como(U.aluno, "select rever_pergunta($1, 'aprovada')", [await versao("1.3")])).includes("sem acesso"), true]);
  res.push(["ninguém escreve revisões diretamente",
    String(await como(U.instr, "insert into reviews (version_id, revisor_id, decisao) values ($1, $2, 'aprovada')", [await versao("1.3"), U.instr])).startsWith("ERRO"), true]);
  res.push(["cada revisão fica na auditoria", await n("select count(*)::int n from audit_log where acao = 'rever_pergunta'"), 4]);
  relatorio(res);
})();
