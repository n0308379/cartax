/* Gera experimentar/dados.js a partir do banco: só as 5 perguntas da demonstração e uma missão.
   Assim a página pública não carrega as 200 perguntas. Correr depois de mudar uma destas perguntas no banco:
     node experimentar/gerar.js            (escreve dados.js)
     node experimentar/gerar.js --verificar (diz se dados.js está atualizado) */
const fs = require("fs"), path = require("path");
const raiz = path.join(__dirname, "..");
const B = require(path.join(raiz, "cenas/banco.js")), E = require(path.join(raiz, "cenas/explicacoes.js"));
const M = require(path.join(raiz, "missoes/cenarios.js"));

// Uma por situação: passadeira, cruzamento sem sinais, STOP, rotunda e autoestrada. Todas com cena e base legal confirmada.
const PERGUNTAS = ["4.1", "15.19", "10.8", "2.1", "3.1"];
const MISSAO = "rua";

const banco = Array.isArray(B) ? B : B.perguntas;
const perguntas = PERGUNTAS.map((id) => {
  const q = banco.find((x) => x.id === id), e = E[id];
  if (!q || !e || !q.cena) throw new Error("Falta a pergunta " + id + ", a explicação ou a cena.");
  return { id, tema: q.tema, enunciado: q.enunciado, opcoes: q.opcoes, cena: q.cena,
           explicacao: e.explicacao, artigo: e.artigo, erradas: e.erradas, exemplo: e.exemplo };
});
const missao = M.find((m) => m.id === MISSAO);
const texto = "/* Gerado por experimentar/gerar.js a partir do banco. Não editar à mão. */\n"
  + "window.CartaXExperiencia = " + JSON.stringify({ perguntas, missao }, null, 1) + ";\n";
const destino = path.join(__dirname, "dados.js");
if (process.argv.includes("--verificar")) {
  const igual = fs.existsSync(destino) && fs.readFileSync(destino, "utf8") === texto;
  console.log(igual ? "dados.js está atualizado." : "dados.js está desatualizado: corre node experimentar/gerar.js");
  process.exit(igual ? 0 : 1);
}
fs.writeFileSync(destino, texto);
console.log("dados.js: " + perguntas.length + " perguntas e 1 missão.");
