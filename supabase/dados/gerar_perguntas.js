// Gera perguntas_base.sql a partir dos ficheiros do site (cenas/*.js): as 200 perguntas do
// Banco de Perguntas como conteúdo base, em revisão. Pode correr-se mais de uma vez: as
// perguntas que já existem (mesmo código) ficam como estão.
// Uso: node supabase/dados/gerar_perguntas.js
const fs = require("fs");
const path = require("path");
const raiz = path.join(__dirname, "..", "..", "cenas");
const BANCO = require(path.join(raiz, "banco.js"));
const SEM = require(path.join(raiz, "perguntas_sem_cena.js"));
const EXPL = require(path.join(raiz, "explicacoes.js"));
const PROG = require(path.join(raiz, "programa.js"));
const VERSAO_DESENHADOR = require(path.join(raiz, "desenhador.js")).versao;

const TAG = "$cx$";
const txt = (s) => {
  if (s === null || s === undefined) return "null";
  const t = String(s);
  if (t.includes(TAG)) throw new Error("texto com " + TAG + ": " + t);
  return TAG + t + TAG;
};
const ordemCodigo = (c) => c.split(".").map(Number);
const todas = [...BANCO.map((q) => ({ ...q, comCena: true })), ...SEM.map((q) => ({ ...q, comCena: false }))]
  .sort((a, b) => { const x = ordemCodigo(a.id), y = ordemCodigo(b.id); return x[0] - y[0] || x[1] - y[1]; });

const temas = {};
for (const q of todas) temas[q.id.split(".")[0]] = q.tema;

const linhas = [];
linhas.push("-- CartaX · conteúdo base: " + todas.length + " perguntas do Banco de Perguntas, em revisão.");
linhas.push("-- Gerado por supabase/dados/gerar_perguntas.js a partir de cenas/*.js. Não editar à mão.");
linhas.push("-- Correr no SQL Editor depois das migrações 0001 a 0003. Pode correr-se de novo sem duplicar.");
linhas.push("");
linhas.push("-- Um nível por tema (conteúdo base).");
for (const [n, nome] of Object.entries(temas)) {
  linhas.push(`insert into levels (nome, ordem) select ${txt(nome)}, ${n} where not exists (select 1 from levels where school_id is null and ordem = ${n});`);
}
linhas.push("");

let nCenas = 0, nFotos = 0;
for (const q of todas) {
  const e = EXPL[q.id];
  if (!e) throw new Error("sem explicação: " + q.id);
  const { explicacao, artigo, erradas, exemplo } = e;
  const unidade = PROG.pergunta[q.id] || null;
  const foto = !q.comCena && /fotografia/i.test(q.imagem || "");
  const tipo = q.comCena ? (q.id.startsWith("10.") ? "sinal" : "situacao") : "conhecimento";
  const tipoCena = q.comCena ? "ilustracao" : foto ? "fotografia" : null;
  const opcoes = q.opcoes.map(([texto, certa], i) => ({ ordem: i + 1, texto, certa }));
  if (opcoes.filter((o) => o.certa).length !== 1) throw new Error("certa ≠ 1: " + q.id);
  let k = 0;
  const valoresOpcoes = opcoes.map((o) => {
    const ajuda = o.certa ? null : erradas[String(++k)];
    return `(${o.ordem}, ${txt(o.texto)}, ${o.certa}, ${txt(ajuda)})`;
  }).join(",\n    ");

  linhas.push(`-- ${q.id}`);
  linhas.push(`with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select ${txt(q.id)}, (select id from levels where school_id is null and ordem = ${q.id.split(".")[0]} limit 1), ${txt(q.tema)}, '${tipo}', ${tipoCena ? `'${tipoCena}'` : "null"}, ${txt(unidade)}
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, ${txt(q.enunciado)}, ${txt(artigo)}, ${txt(explicacao)}, ${txt(exemplo)}, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    ${valoresOpcoes}) as x(ordem, texto, correta, explicacao)
  returning id)`);
  if (q.comCena) {
    nCenas++;
    linhas.push(`insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', ${txt(JSON.stringify(q.cena))}::jsonb, ${txt(VERSAO_DESENHADOR)}, ${txt(JSON.stringify(q.cena.elementos_criticos || []))}::jsonb, 'em_revisao' from v;`);
  } else if (foto) {
    nFotos++;
    linhas.push(`insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', ${txt(q.imagem.replace(/^Fotografia IA\s*·\s*/i, ""))}, 'rascunho' from v;`);
  } else {
    linhas.push(`select count(*) from v, o;`);
  }
  linhas.push("");
}

// Em 4 partes de 50 perguntas, para o SQL Editor do Supabase não ter de engolir tudo de uma vez.
// Cada parte cria também os níveis (se faltarem), por isso as partes podem correr por qualquer ordem.
const cabecalho = linhas.slice(0, linhas.indexOf("") + 1 + Object.keys(temas).length + 2);
const blocos = linhas.slice(cabecalho.length).join("\n").split(/\n(?=-- \d+\.\d+\n)/);
for (const f of fs.readdirSync(__dirname)) if (/^perguntas_base.*\.sql$/.test(f)) fs.unlinkSync(path.join(__dirname, f));
const PARTES = 4, porParte = Math.ceil(blocos.length / PARTES);
for (let i = 0; i < PARTES; i++) {
  const parte = blocos.slice(i * porParte, (i + 1) * porParte);
  const primeiro = parte[0].match(/-- (\S+)/)[1], ultimo = parte[parte.length - 1].match(/-- (\S+)/)[1];
  const conteudo = [...cabecalho.slice(0, 3), `-- Parte ${i + 1} de ${PARTES}: perguntas ${primeiro} a ${ultimo}.`, ...cabecalho.slice(3), parte.join("\n"), ""].join("\n");
  fs.writeFileSync(path.join(__dirname, `perguntas_base_${i + 1}.sql`), conteudo);
}
console.log(`perguntas_base.sql: ${todas.length} perguntas, ${nCenas} com ilustração, ${nFotos} com fotografia por fazer, ${Object.keys(temas).length} temas`);
