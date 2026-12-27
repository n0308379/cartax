// Só para as revisões antigas: até 27/12/2026 a ficha enviava-as para uma folha do Google. Desde a 0009
// a ficha grava na base de dados. Converte as revisões antigas (folha «CartaX – revisão de perguntas (Respostas)",
// descarregada como CSV) em SQL para correr no SQL Editor do Supabase (migração 0006).
// Cada revisão entra como «por confirmar»; quem a fez confirma-a com login na app.
// Pode correr-se de novo com a folha toda: as revisões que já entraram ficam como estão.
//
// Uso: node supabase/dados/importar_revisoes.js revisoes.csv > supabase/dados/revisoes_importadas.sql
//
// «texto_igual» compara a versão do texto que a ficha mostrou ao revisor com o texto atual do site
// (o mesmo cálculo da ficha). Se o texto mudou, a revisão não se pode confirmar: revê-se de novo.
const fs = require("fs");
const path = require("path");

const raiz = path.join(__dirname, "..", "..", "cenas");
const TAG = "$cx$";
const txt = (s) => {
  if (s === null || s === undefined || s === "") return "null";
  const t = String(s);
  if (t.includes(TAG)) throw new Error("texto com " + TAG + ": " + t);
  return TAG + t + TAG;
};

// A «versão do texto» que a ficha antiga enviava com cada revisão.
function versaoDoTexto(q, ex) {
  const t = JSON.stringify([q.enunciado, q.opcoes, ex.explicacao, ex.artigo, ex.erradas, ex.exemplo]);
  let h = 5381;
  for (let i = 0; i < t.length; i++) h = ((h << 5) + h + t.charCodeAt(i)) >>> 0;
  return ("000000" + h.toString(16)).slice(-6);
}

// CSV com aspas (como o Google Sheets exporta).
function lerCsv(texto) {
  const linhas = []; let linha = [], campo = "", aspas = false;
  for (let i = 0; i < texto.length; i++) {
    const c = texto[i];
    if (aspas) {
      if (c === '"' && texto[i + 1] === '"') { campo += '"'; i++; }
      else if (c === '"') aspas = false;
      else campo += c;
    } else if (c === '"') aspas = true;
    else if (c === ",") { linha.push(campo); campo = ""; }
    else if (c === "\n" || c === "\r") {
      if (c === "\r" && texto[i + 1] === "\n") i++;
      linha.push(campo); campo = "";
      if (linha.some((x) => x !== "")) linhas.push(linha);
      linha = [];
    } else campo += c;
  }
  linha.push(campo);
  if (linha.some((x) => x !== "")) linhas.push(linha);
  return linhas;
}

const normal = (s) => String(s).normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase().trim();

// «24/12/2026 13:39:00» (hora de Lisboa) ou ISO.
function dataSql(s) {
  const m = String(s).trim().match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})[ T](\d{1,2}):(\d{2})(?::(\d{2}))?$/);
  if (m) {
    const z = (n) => String(n).padStart(2, "0");
    return `(timestamp '${m[3]}-${z(m[2])}-${z(m[1])} ${z(m[4])}:${m[5]}:${m[6] || "00"}' at time zone 'Europe/Lisbon')`;
  }
  const d = new Date(s);
  if (isNaN(d)) throw new Error("data que não percebo: " + s);
  return `timestamptz '${d.toISOString()}'`;
}

function gerarSql(csv, conteudo) {
  const linhas = lerCsv(csv);
  if (!linhas.length) return "-- A folha está vazia.\n";
  const cab = linhas[0].map(normal);
  const col = (re) => cab.findIndex((h) => re.test(h));
  const c = { data: col(/carimbo|timestamp|data/), pergunta: col(/^pergunta/), decisao: col(/decis/), comentario: col(/coment/),
              revisor: col(/revisor|nome/), versao: col(/vers/) };
  for (const [k, i] of Object.entries(c)) if (i < 0 && k !== "comentario") throw new Error("Falta a coluna «" + k + "» na folha.");
  const todas = [...conteudo.banco, ...conteudo.semCena];
  const atual = {};
  for (const q of todas) atual[q.id] = versaoDoTexto(q, conteudo.explicacoes[q.id] || {});
  const out = ["-- CartaX · revisões feitas na ficha sem login, por confirmar (migração 0006).",
               "-- Gerado por supabase/dados/importar_revisoes.js. Pode correr-se de novo: as repetidas ficam de fora.",
               "insert into reviews_importadas (codigo, decisao, comentario, revisor_nome, feita_em, versao_texto, texto_igual) values"];
  const valores = []; const avisos = [];
  for (const l of linhas.slice(1)) {
    const codigo = String(l[c.pergunta] || "").trim();
    const dec = normal(l[c.decisao] || "");
    const decisao = /^aprov/.test(dec) ? "aprovada" : /corrig|correc/.test(dec) ? "alteracao" : null;
    const nome = String(l[c.revisor] || "").trim();
    if (!codigo || !decisao || !nome) { avisos.push("linha ignorada: " + l.join(" | ")); continue; }
    if (!(codigo in atual)) { avisos.push("pergunta desconhecida: " + codigo); continue; }
    const versao = String(l[c.versao] || "").trim();
    valores.push(`  (${txt(codigo)}, '${decisao}', ${txt(c.comentario >= 0 ? String(l[c.comentario] || "").trim() : "")}, ${txt(nome)}, ${dataSql(l[c.data])}, ${txt(versao)}, ${versao === atual[codigo]})`);
  }
  if (!valores.length) return out.slice(0, 2).join("\n") + "\n-- Sem revisões para importar.\n" + avisos.map((a) => "-- " + a).join("\n") + "\n";
  return out.join("\n") + "\n" + valores.join(",\n") + "\non conflict (codigo, revisor_nome, feita_em) do nothing;\n"
    + (avisos.length ? avisos.map((a) => "-- " + a).join("\n") + "\n" : "");
}

module.exports = { gerarSql, versaoDoTexto, lerCsv };

if (require.main === module) {
  const ficheiro = process.argv[2];
  if (!ficheiro) { console.error("Uso: node supabase/dados/importar_revisoes.js revisoes.csv > revisoes_importadas.sql"); process.exit(1); }
  const conteudo = { banco: require(path.join(raiz, "banco.js")), semCena: require(path.join(raiz, "perguntas_sem_cena.js")),
                     explicacoes: require(path.join(raiz, "explicacoes.js")) };
  process.stdout.write(gerarSql(fs.readFileSync(ficheiro, "utf8"), conteudo));
}
