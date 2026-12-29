// Opiniões da página principal, sem conta (0010).
const { criarBase, relatorio } = require("./base");
(async () => {
  const { db, como, criarUtilizador } = await criarBase();
  const res = [], erro = (r, txt) => typeof r === "string" && r.startsWith("ERRO") && (!txt || r.includes(txt));
  const anon = async (sql, p = []) => {
    await db.query("select set_config('request.jwt.claim.sub', '', false), set_config('request.jwt.claims', '', false)");
    await db.exec("set role anon");
    try { return (await db.query(sql, p)).rows; } catch (e) { return "ERRO: " + e.message; } finally { await db.exec("reset role"); }
  };
  const U = { eunice: "00000000-0000-0000-0000-0000000000e1", aluno: "00000000-0000-0000-0000-0000000000a1" };
  await criarUtilizador(U.eunice, { alcunha: "Eunice" }); await criarUtilizador(U.aluno, { alcunha: "Aluno" });
  await db.query("update profiles set papel_plataforma = 'admin' where id = $1", [U.eunice]);
  const envia = "select enviar_opiniao($1, $2, $3, $4, $5)", total = async () => (await db.query("select count(*)::int n from opinioes")).rows[0].n;

  res.push(["sem conta, envia-se uma opinião", Array.isArray(await anon(envia, ["escola", "sim", "  a rotunda ", "", " Ana@Escola.pt "])), true]);
  res.push(["os espaços e as maiúsculas do email são limpos", (await db.query("select quem, usaria, gostou, mudava, email from opinioes")).rows, [{ quem: "escola", usaria: "sim", gostou: "a rotunda", mudava: null, email: "ana@escola.pt" }]]);
  res.push(["o texto e o email são opcionais", Array.isArray(await anon("select enviar_opiniao('aluno', 'talvez')")), true]);
  res.push(["com sessão também se envia", Array.isArray(await como(U.aluno, envia, ["aluno", "nao", null, "mais perguntas", null], "aal1")), true]);
  res.push(["quem é obrigatório", erro(await anon(envia, ["", "sim", null, null, null]), "quem é"), true]);
  res.push(["se usaria é obrigatório", erro(await anon(envia, ["aluno", null, null, null, null]), "usaria"), true]);
  res.push(["email errado é recusado", erro(await anon(envia, ["aluno", "sim", null, null, "ana@escola"]), "email"), true]);
  res.push(["texto enorme é recusado", erro(await anon(envia, ["aluno", "sim", "x".repeat(1001), null, null]), "comprido"), true]);
  res.push(["sem conta não se lê a tabela", erro(await anon("select * from opinioes"), "permission denied"), true]);
  res.push(["sem conta não se escreve direto na tabela", erro(await anon("insert into opinioes (quem, usaria) values ('aluno', 'sim')"), "permission denied"), true]);
  res.push(["um aluno não vê opiniões", await como(U.aluno, "select * from opinioes"), []]);
  res.push(["a CartaX sem o 2.º fator não vê opiniões", await como(U.eunice, "select * from opinioes", [], "aal1"), []]);
  res.push(["a CartaX vê todas", (await como(U.eunice, "select id from opinioes")).length, 3]);
  await como(U.eunice, "delete from opinioes where email = 'ana@escola.pt'");
  res.push(["a CartaX apaga uma opinião a pedido", await total(), 2]);
  for (let i = 0; i < 58; i++) await anon(envia, ["outro", "sim", null, null, null]);
  res.push(["mais de 60 numa hora são travadas", [erro(await anon(envia, ["outro", "sim", null, null, null]), "Demasiadas"), await total()], [true, 60]]);
  relatorio(res);
})();
