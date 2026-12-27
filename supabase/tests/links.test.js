// Links pessoais de revisão e resumo das revisões (0009): a revisão toda na base de dados.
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
  // Sem sessão, como a ficha aberta por um link.
  const anon = async (sql, p = []) => {
    await db.query("select set_config('request.jwt.claim.sub', '', false), set_config('request.jwt.claims', '', false)");
    await db.exec("set role anon");
    try { const r = (await db.query(sql, p)).rows; return r[0] && Object.values(r[0])[0]; }
    catch (e) { return "ERRO: " + e.message; }
    finally { await db.exec("reset role"); }
  };
  const U = { eunice: "00000000-0000-0000-0000-0000000000e1", ana: "00000000-0000-0000-0000-0000000000c1", aluno: "00000000-0000-0000-0000-0000000000a1" };
  await criarUtilizador(U.eunice, { alcunha: "Eunice" });
  await criarUtilizador(U.ana, { alcunha: "Ana" });
  await criarUtilizador(U.aluno, { alcunha: "Aluno" });
  await db.query("update profiles set papel_plataforma = 'admin' where id = $1", [U.eunice]);
  const versao = async (c) => (await db.query("select v.id from question_versions v join questions q on q.id = v.question_id where q.codigo = $1 order by v.numero desc limit 1", [c])).rows[0].id;
  const estado = async (c) => (await db.query("select v.estado::text e from question_versions v where v.id = $1", [await versao(c)])).rows[0].e;

  // Criar
  const criar = "select criar_link_revisao($1, $2, $3, $4)";
  res.push(["o aluno não cria links", erro(await como(U.aluno, criar, ["X Y", null, null, 30]), "sem acesso"), true]);
  res.push(["sem o 2.º fator, a CartaX não cria links", erro(await como(U.eunice, criar, ["Rui Santos", null, null, 30], "aal1"), "sem acesso"), true]);
  res.push(["sem sessão não se criam links", erro(await anon("select criar_link_revisao('Rui Santos')")), true]);
  res.push(["o nome é obrigatório", erro(await como(U.eunice, criar, [" ", null, null, 30]), "nome do instrutor"), true]);
  res.push(["pergunta que não existe é recusada", erro(await como(U.eunice, criar, ["Rui Santos", null, ["1.1", "99.9"], 30]), "Não existe a pergunta 99.9"), true]);
  res.push(["prazo de 200 dias é recusado", erro(await como(U.eunice, criar, ["Rui Santos", null, null, 200]), "entre 1 e 180"), true]);
  const tok = await um(U.eunice, criar, ["Rui Santos", "Escola Azul", ["3.1", " 1.1", "10.1", "1.1", "9.12", ""], 30]);
  res.push(["link criado com um token de 64 caracteres, guardado só como hash", [tok.length, (await db.query("select count(*)::int n from review_links where token_hash = $1", [tok])).rows[0].n], [64, 0]]);

  // Abrir o link sem login
  const l1 = await anon("select perguntas_do_link($1)", [tok]);
  res.push(["o link mostra o nome, a escola e só as perguntas escolhidas, por ordem", [l1.estado, l1.revisor, l1.escola, l1.perguntas.map((p) => p.codigo)], ["valido", "Rui Santos", "Escola Azul", ["1.1", "3.1", "9.12", "10.1"]]]);
  const p31 = l1.perguntas[1];
  res.push(["cada pergunta traz respostas, ajudas, regra, exemplo, base legal e cena", [p31.opcoes.length, p31.opcoes.filter((o) => o.correta).length, p31.opcoes.filter((o) => o.explicacao).length, !!p31.regra, !!p31.exemplo, !!p31.artigo, !!(p31.cena && p31.cena.descricao), p31.aberta, p31.minha], [3, 1, 2, true, true, true, true, true, null]]);
  res.push(["token errado: nada", await anon("select perguntas_do_link('abc')"), null]);
  res.push(["sem sessão não se lê a tabela dos links nem a das revisões", [erro(await anon("select * from review_links")), erro(await anon("select * from reviews_importadas"))], [true, true]]);

  // Rever pelo link
  const rever = "select rever_por_link($1, $2, $3, $4)";
  res.push(["aprovar grava como por confirmar e não publica", [await anon(rever, [tok, await versao("3.1"), "aprovada", null]), await estado("3.1"), (await db.query("select estado, revisor_nome from reviews_importadas where codigo = '3.1'")).rows], ["registada", "em_revisao", [{ estado: "por_confirmar", revisor_nome: "Rui Santos" }]]]);
  res.push(["pedir correção obriga a comentário", erro(await anon(rever, [tok, await versao("1.1"), "alteracao", "  "]), "Escreve o que tem"), true]);
  res.push(["pergunta fora do link é recusada", erro(await anon(rever, [tok, await versao("2.1"), "aprovada", null]), "não faz parte"), true]);
  res.push(["decisão inválida é recusada", erro(await anon(rever, [tok, await versao("1.1"), "publicada", null]), "Decisão inválida"), true]);
  res.push(["comentário de 2001 caracteres é recusado", erro(await anon(rever, [tok, await versao("1.1"), "alteracao", "x".repeat(2001)]), "demasiado comprido"), true]);
  await anon(rever, [tok, await versao("1.1"), "aprovada", null]);
  await anon(rever, [tok, await versao("1.1"), "alteracao", "A resposta B também pode estar certa."]);
  res.push(["mudar de ideias substitui a revisão anterior", (await db.query("select decisao, comentario from reviews_importadas where codigo = '1.1'")).rows, [{ decisao: "alteracao", comentario: "A resposta B também pode estar certa." }]]);
  res.push(["ao reabrir, o link mostra o que já foi decidido", (await anon("select perguntas_do_link($1)", [tok])).perguntas.map((p) => p.minha && p.minha.decisao), ["alteracao", "aprovada", null, null]]);

  // O que a CartaX vê
  res.push(["a CartaX vê os links ativos e quantas foram feitas", (await como(U.eunice, "select revisor_nome, escola_nome, total, feitas from links_de_revisao()")), [{ revisor_nome: "Rui Santos", escola_nome: "Escola Azul", total: 4, feitas: 2 }]]);
  const todas = await como(U.eunice, "select codigo, decisao, revisor, escola, origem, estado from todas_as_revisoes()");
  res.push(["e todas as revisões, a mais recente primeiro", todas, [
    { codigo: "1.1", decisao: "alteracao", revisor: "Rui Santos", escola: "Escola Azul", origem: "link", estado: "por_confirmar" },
    { codigo: "3.1", decisao: "aprovada", revisor: "Rui Santos", escola: "Escola Azul", origem: "link", estado: "por_confirmar" }]]);
  res.push(["resumo: 200 perguntas, 1 a corrigir, 1 aprovada por confirmar", await um(U.eunice, "select resumo_da_revisao()"), { total: 200, a_corrigir: 1, publicadas: 0, aprovadas_por_confirmar: 1 }]);
  res.push(["o aluno não vê nada disto", [(await como(U.aluno, "select count(*)::int n from todas_as_revisoes()"))[0].n, (await como(U.aluno, "select count(*)::int n from links_de_revisao()"))[0].n, (await um(U.aluno, "select resumo_da_revisao()")).total], [0, 0, 0]]);
  res.push(["sem sessão também não", [erro(await anon("select todas_as_revisoes()")), erro(await anon("select links_de_revisao()"))], [true, true]]);

  // Corrigir: o pedido por link chega ao editor; a versão nova volta ao link
  const pc = await um(U.eunice, "select pergunta_para_corrigir('1.1')");
  res.push(["o editor mostra o pedido feito por link", pc.pedidos.map((x) => [x.revisor, x.comentario]), [["Rui Santos", "A resposta B também pode estar certa."]]]);
  const lc = async () => (await como(U.eunice, "select codigo, pedidos from pedidos_de_correcao()")).map((x) => [x.codigo, x.pedidos.map((p) => p.revisor)]);
  res.push(["o pedido por link está na lista das correções a fazer", await lc(), [["1.1", ["Rui Santos"]]]]);
  const v11 = await versao("1.1");
  const nova = await um(U.eunice, "select corrigir_pergunta($1, $2)", [pc.versao, JSON.stringify({ enunciado: "1.1 revista", regra: pc.regra, artigo: pc.artigo, exemplo: pc.exemplo, opcoes: pc.opcoes })]);
  res.push(["e sai da lista quando se escreve a versão nova", await lc(), []]);
  res.push(["com a versão nova, o pedido antigo fica ultrapassado", (await db.query("select estado from reviews_importadas where codigo = '1.1'")).rows[0].estado, "ultrapassada"]);
  const l2 = await anon("select perguntas_do_link($1)", [tok]);
  res.push(["o link mostra a versão nova, por rever", [l2.perguntas[0].enunciado, l2.perguntas[0].numero, l2.perguntas[0].minha], ["1.1 revista", 2, null]]);
  res.push(["a versão antiga já não se revê", erro(await anon(rever, [tok, v11, "aprovada", null]), "O texto desta pergunta mudou"), true]);
  await anon(rever, [tok, nova, "aprovada", null]);

  // O instrutor passa a ter conta: confirma com login e publica
  const esc = (await db.query("insert into schools (nome, nipc, estado) values ('Escola Azul', '999999990', 'ativa') returning id")).rows[0].id;
  await db.query("insert into school_members values ($1, $2, 'instrutor', true)", [esc, U.ana]);
  await db.query("update profiles set revisor_certificado = true where id = $1", [U.ana]);
  const pcf = await como(U.ana, "select id, confirmavel from revisoes_por_confirmar($1)", [nova]);
  res.push(["a revisão por link da versão 2 confirma-se com login", pcf.map((x) => x.confirmavel), [true]]);
  res.push(["e publica a pergunta", [await um(U.ana, "select confirmar_revisao_importada($1)", [pcf[0].id]), await estado("1.1")], ["publicada", "publicada"]]);
  res.push(["já confirmada, não se muda pelo link", erro(await anon(rever, [tok, nova, "alteracao", "afinal não"])), true]);
  res.push(["na lista fica como revisão com conta, uma só vez", (await como(U.eunice, "select revisor, escola, origem, estado, numero from todas_as_revisoes() where codigo = '1.1' and estado = 'valida'")), [{ revisor: "Ana", escola: "Escola Azul", origem: "conta", estado: "valida", numero: 2 }]]);

  // Link para todas, anular e prazo
  const tokT = await um(U.eunice, criar, ["Marta Reis", null, null, 7]);
  res.push(["sem escolher perguntas, o link abre as 200", (await anon("select perguntas_do_link($1)", [tokT])).perguntas.length, 200]);
  const idT = (await como(U.eunice, "select link from links_de_revisao() where revisor_nome = 'Marta Reis'"))[0].link;
  res.push(["a instrutora não anula links", erro(await como(U.ana, "select anular_link_revisao($1)", [idT]), "sem acesso"), true]);
  await como(U.eunice, "select anular_link_revisao($1)", [idT]);
  res.push(["link anulado: não mostra perguntas nem aceita revisões", [await anon("select perguntas_do_link($1)", [tokT]), erro(await anon(rever, [tokT, await versao("2.1"), "aprovada", null]), "já não é válido")], [{ estado: "expirado" }, true]]);
  await db.query("update review_links set expira_em = now() - interval '1 minute' where revisor_nome = 'Rui Santos'");
  res.push(["fora do prazo: igual", [(await anon("select perguntas_do_link($1)", [tok])).estado, erro(await anon(rever, [tok, await versao("10.1"), "aprovada", null]), "já não é válido")], ["expirado", true]]);
  res.push(["as revisões já feitas ficam", (await como(U.eunice, "select count(*)::int n from todas_as_revisoes() where origem = 'link'"))[0].n, 2]);
  relatorio(res);
})();
