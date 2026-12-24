// Correções (0006): versão nova de uma pergunta e revisões feitas na ficha sem login.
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
  const U = { eunice: "00000000-0000-0000-0000-0000000000e1", ana: "00000000-0000-0000-0000-0000000000c1", rui: "00000000-0000-0000-0000-0000000000c2", aluno: "00000000-0000-0000-0000-0000000000a1" };
  await criarUtilizador(U.eunice, { alcunha: "Eunice" });
  await criarUtilizador(U.ana, { alcunha: "Ana" });
  await criarUtilizador(U.rui, { alcunha: "Rui" });
  await criarUtilizador(U.aluno, { alcunha: "Aluno" });
  await db.query("update profiles set papel_plataforma = 'admin' where id = $1", [U.eunice]);
  const esc = (await db.query("insert into schools (nome, nipc, estado) values ('HP', '999999990', 'ativa') returning id")).rows[0].id;
  await db.query("insert into school_members values ($1, $2, 'instrutor', true), ($1, $3, 'instrutor', true)", [esc, U.ana, U.rui]);
  await db.query("update profiles set revisor_certificado = true where id in ($1, $2)", [U.ana, U.rui]);
  const versao = async (c) => (await db.query("select v.id from question_versions v join questions q on q.id = v.question_id where q.codigo = $1 order by v.numero desc limit 1", [c])).rows[0].id;

  // Pedido de correção e versão nova
  await como(U.ana, "select rever_pergunta($1, 'alteracao', 'A resposta B também pode estar certa.')", [await versao("1.2")]);
  res.push(["o aluno não vê os pedidos", (await como(U.aluno, "select count(*)::int n from pedidos_de_correcao()", [], "aal1"))[0].n, 0]);
  res.push(["a instrutora não trata pedidos (é da CartaX)", (await como(U.ana, "select count(*)::int n from pedidos_de_correcao()"))[0].n, 0]);
  const ped = await como(U.eunice, "select codigo, numero, pedidos from pedidos_de_correcao()");
  res.push(["a CartaX vê o pedido com o comentário e quem o fez", [ped.length, ped[0].codigo, ped[0].numero, ped[0].pedidos[0].revisor, ped[0].pedidos[0].comentario], [1, "1.2", 1, "Ana", "A resposta B também pode estar certa."]]);
  const pc = await um(U.eunice, "select pergunta_para_corrigir('1.2')");
  res.push(["a ficha para corrigir traz as respostas, a cena e o pedido", [pc.opcoes.length, pc.opcoes.filter((o) => o.correta).length, !!pc.cena, pc.pedidos.length], [3, 1, true, 1]]);
  const dados = (mud = {}) => JSON.stringify({ enunciado: pc.enunciado + " (revista)", regra: pc.regra, artigo: pc.artigo, exemplo: pc.exemplo,
    opcoes: pc.opcoes.map((o) => ({ texto: o.texto, correta: o.correta, explicacao: o.explicacao })), ...mud });
  res.push(["sem resposta certa é recusada", erro(await como(U.eunice, "select corrigir_pergunta($1, $2)", [pc.versao, dados({ opcoes: pc.opcoes.map((o) => ({ texto: o.texto, correta: false, explicacao: "x" })) })]), "exatamente uma"), true]);
  res.push(["resposta errada sem ajuda é recusada", erro(await como(U.eunice, "select corrigir_pergunta($1, $2)", [pc.versao, dados({ opcoes: pc.opcoes.map((o) => ({ texto: o.texto, correta: o.correta, explicacao: "" })) })]), "ajuda"), true]);
  res.push(["sem base legal é recusada", erro(await como(U.eunice, "select corrigir_pergunta($1, $2)", [pc.versao, dados({ artigo: " " })]), "base legal"), true]);
  res.push(["sem o 2.º fator é recusada", erro(await como(U.eunice, "select corrigir_pergunta($1, $2)", [pc.versao, dados()], "aal1"), "sem acesso"), true]);
  res.push(["a instrutora não escreve versões", erro(await como(U.ana, "select corrigir_pergunta($1, $2)", [pc.versao, dados()]), "sem acesso"), true]);
  const nova = await um(U.eunice, "select corrigir_pergunta($1, $2)", [pc.versao, dados()]);
  const est = (await db.query("select numero, estado::text, coalesce(autor_id = $2, false) autor from question_versions where question_id = (select question_id from question_versions where id = $1) order by numero", [nova, U.eunice])).rows;
  res.push(["versão 2 em revisão, escrita pela CartaX; a 1 retirada", est.map((x) => [x.numero, x.estado, x.autor]), [[1, "retirada", false], [2, "em_revisao", true]]]);
  res.push(["a versão nova leva as respostas e a cena", [(await db.query("select count(*)::int n from options where version_id = $1", [nova])).rows[0].n, (await db.query("select count(*)::int n from scenes where version_id = $1", [nova])).rows[0].n], [3, 1]]);
  res.push(["o pedido sai da lista", (await como(U.eunice, "select count(*)::int n from pedidos_de_correcao()"))[0].n, 0]);
  res.push(["não se corrige uma versão antiga", erro(await como(U.eunice, "select corrigir_pergunta($1, $2)", [pc.versao, dados()]), "mais recente"), true]);
  res.push(["a CartaX não revê o que escreveu", erro(await como(U.eunice, "select rever_pergunta($1, 'aprovada')", [nova])), true]);
  res.push(["a lista de revisão mostra a versão 2", (await como(U.ana, "select enunciado from lista_revisao() where codigo = '1.2'"))[0].enunciado.endsWith("(revista)"), true]);
  res.push(["a instrutora aprova a versão 2 e fica publicada", await um(U.ana, "select rever_pergunta($1, 'aprovada')", [nova]), "publicada"]);

  // Corrigir uma pergunta publicada: a anterior continua até a nova ser aprovada
  await como(U.ana, "select rever_pergunta($1, 'aprovada')", [await versao("1.3")]);
  const p13 = await um(U.eunice, "select pergunta_para_corrigir('1.3')");
  const v13 = await um(U.eunice, "select corrigir_pergunta($1, $2)", [p13.versao, JSON.stringify({ enunciado: "Nova 1.3", regra: p13.regra, artigo: p13.artigo, exemplo: p13.exemplo, opcoes: p13.opcoes })]);
  res.push(["publicada corrigida: a 1 continua publicada para os alunos", [(await db.query("select estado::text from question_versions where id = $1", [p13.versao])).rows[0].estado,
    (await db.query("select versao_publicada_id = $1 ok from questions where codigo = '1.3'", [p13.versao])).rows[0].ok], ["publicada", true]]);
  await como(U.rui, "select rever_pergunta($1, 'aprovada')", [v13]);
  res.push(["aprovada a nova, a antiga fica retirada", (await db.query("select numero, estado::text from question_versions where question_id = (select id from questions where codigo = '1.3') order by numero")).rows.map((x) => x.estado), ["retirada", "publicada"]]);

  // Revisões feitas na ficha sem login
  await db.query(`insert into reviews_importadas (codigo, decisao, comentario, revisor_nome, feita_em, versao_texto, texto_igual) values
    ('2.1', 'aprovada', null, 'Rui Santos', now() - interval '3 days', 'abc123', true),
    ('2.2', 'alteracao', 'Falta o artigo.', 'Rui Santos', now() - interval '3 days', 'def456', true),
    ('2.3', 'aprovada', null, 'Rui Santos', now() - interval '3 days', 'old', false),
    ('1.2', 'aprovada', null, 'Rui Santos', now() - interval '3 days', 'x', true)`);
  res.push(["o aluno não vê as importadas", (await como(U.aluno, "select count(*)::int n from revisoes_por_confirmar($1)", [await versao("2.1")], "aal1"))[0].n, 0]);
  const pcf = await como(U.rui, "select revisor_nome, confirmavel from revisoes_por_confirmar($1)", [await versao("2.1")]);
  res.push(["o instrutor vê a revisão por confirmar da 2.1", pcf, [{ revisor_nome: "Rui Santos", confirmavel: true }]]);
  const id = async (c) => (await db.query("select id from reviews_importadas where codigo = $1", [c])).rows[0].id;
  res.push(["o Rui confirma a aprovação: publica", await um(U.rui, "select confirmar_revisao_importada($1)", [await id("2.1")]), "publicada"]);
  res.push(["fica como revisão normal, em nome do Rui", (await db.query("select r.revisor_id = $1 ok, i.estado from reviews_importadas i join reviews r on r.id = i.review_id where i.codigo = '2.1'", [U.rui])).rows[0], { ok: true, estado: "confirmada" }]);
  res.push(["não se confirma duas vezes", erro(await como(U.rui, "select confirmar_revisao_importada($1)", [await id("2.1")]), "já foi tratada"), true]);
  res.push(["o pedido de correção confirmado põe a 2.2 a rever", [await um(U.rui, "select confirmar_revisao_importada($1)", [await id("2.2")]),
    (await db.query("select v.estado::text from question_versions v join questions q on q.id = v.question_id where q.codigo = '2.2'")).rows[0].estado], ["registada", "a_rever"]]);
  res.push(["texto mudado: não se confirma", [(await como(U.rui, "select confirmavel from revisoes_por_confirmar($1)", [await versao("2.3")]))[0].confirmavel,
    erro(await como(U.rui, "select confirmar_revisao_importada($1)", [await id("2.3")]), "O texto mudou")], [false, true]]);
  res.push(["pergunta já na versão 2: não se confirma", erro(await como(U.rui, "select confirmar_revisao_importada($1)", [await id("1.2")]), "O texto mudou"), true]);
  res.push(["a CartaX vê as que faltam", (await como(U.eunice, "select codigo from revisoes_importadas_por_confirmar()")).map((x) => x.codigo), ["2.3", "1.2"]]);
  res.push(["o instrutor não descarta", erro(await como(U.rui, "select descartar_revisao_importada($1)", [await id("2.3")]), "sem acesso"), true]);
  await como(U.eunice, "select descartar_revisao_importada($1)", [await id("2.3")]);
  res.push(["a CartaX descarta", (await como(U.eunice, "select codigo from revisoes_importadas_por_confirmar()")).map((x) => x.codigo), ["1.2"]]);
  // Importação da folha (CSV)
  const imp = require("../dados/importar_revisoes.js");
  const cenas = path.join(__dirname, "..", "..", "cenas");
  const C = { banco: require(path.join(cenas, "banco.js")), semCena: require(path.join(cenas, "perguntas_sem_cena.js")), explicacoes: require(path.join(cenas, "explicacoes.js")) };
  const q31 = [...C.banco, ...C.semCena].find((q) => q.id === "3.1");
  const h31 = imp.versaoDoTexto(q31, C.explicacoes["3.1"]);
  const csv = 'Carimbo de data/hora,Pergunta,Decisão,Comentário,Revisor,Versão do texto\n'
    + '20/12/2026 10:05:00,3.1,Aprovada,,Rui Santos,' + h31 + '\n'
    + '20/12/2026 10:07:30,3.2,Corrigir,"Falta ""o"" artigo, e a vírgula",Rui Santos,000000\n'
    + '20/12/2026 10:09:00,99.9,Aprovada,,Rui Santos,abc\n';
  const sql = imp.gerarSql(csv, C);
  await db.exec(sql); await db.exec(sql);
  const lidas = (await db.query("select codigo, decisao, comentario, texto_igual, to_char(feita_em at time zone 'UTC', 'HH24:MI') hora from reviews_importadas where codigo in ('3.1', '3.2') order by codigo")).rows;
  res.push(["a folha importa-se (duas vezes sem repetir), com a hora de Lisboa e o texto comparado",
    lidas, [{ codigo: "3.1", decisao: "aprovada", comentario: null, texto_igual: true, hora: "10:05" }, { codigo: "3.2", decisao: "alteracao", comentario: 'Falta "o" artigo, e a vírgula', texto_igual: false, hora: "10:07" }]]);
  res.push(["perguntas desconhecidas ficam de fora, com aviso", sql.includes("-- pergunta desconhecida: 99.9"), true]);
  res.push(["ninguém lê a tabela diretamente", erro(await como(U.eunice, "select * from reviews_importadas")), true]);
  relatorio(res);
})();
