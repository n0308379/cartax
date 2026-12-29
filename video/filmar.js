/* Filma o vídeo da página principal (video/experiencia.mp4) com a própria página a ser usada, em tempo virtual.
     node video/filmar.js --amostra pasta   (só algumas imagens, para ver antes)
     node video/filmar.js                   (vídeo, capa e imagem de partilha)
     node video/filmar.js --partilha        (só a imagem de partilha, a partir da capa)
     node video/filmar.js --vertical pasta  (1080x1920, para o estado do WhatsApp e os Shorts; com --amostra pasta --vertical, só imagens)
   Precisa de playwright, sharp, ffmpeg, Chrome (CHROME=caminho) e das fontes @fontsource/barlow-condensed e @fontsource/atkinson-hyperlegible. */
"use strict";
const http = require("http"), fs = require("fs"), path = require("path"), { spawn, execFileSync } = require("child_process");
const { chromium } = require("playwright"), sharp = require("sharp");
const VERT = process.argv.includes("--vertical"), saida = VERT && process.argv[process.argv.indexOf("--vertical") + 1];
const RAIZ = path.join(__dirname, ".."), FPS = 30, L = 432, A = VERT ? 768 : 540, ESC = 2.5, TOPO = VERT ? 176 : 84;   // ao alto, sobra espaço em cima e em baixo para os botões das redes
const amostra = process.argv[2] === "--amostra" ? process.argv[3] : null, soPartilha = process.argv[2] === "--partilha", capaSite = !amostra && !VERT;
const TMP = amostra || fs.mkdtempSync("/tmp/filme-"); fs.mkdirSync(TMP, { recursive: true });

const servir = () => new Promise((ok) => {
  const tipos = { ".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".webp": "image/webp", ".jpg": "image/jpeg" };
  const s = http.createServer((q, r) => { let p = path.normalize(decodeURIComponent(q.url.split("?")[0])); if (p.endsWith("/")) p += "index.html"; const f = path.join(RAIZ, p); if (!f.startsWith(RAIZ) || !fs.existsSync(f)) { r.writeHead(404); return r.end(); } r.writeHead(200, { "content-type": tipos[path.extname(f)] || "application/octet-stream" }); fs.createReadStream(f).pipe(r); }).listen(0, "127.0.0.1", () => ok(s));
});
const fonte = (pacote, nome, peso) => { const d = path.dirname(require.resolve(`@fontsource/${pacote}/package.json`)); return ["latin", "latin-ext"].map((sub) => `@font-face{font-family:'${nome}';font-weight:${peso};src:url(data:font/woff2;base64,${fs.readFileSync(`${d}/files/${pacote}-${sub}-${peso}-normal.woff2`).toString("base64")}) format('woff2');${sub === "latin" ? "unicode-range:U+0000-00FF,U+2000-206F,U+20AC,U+2122,U+2191-2193,U+2212;" : "unicode-range:U+0100-02FF;"}}`).join(""); };
const FONTES = fonte("barlow-condensed", "Barlow Condensed", 600) + fonte("barlow-condensed", "Barlow Condensed", 700) + fonte("atkinson-hyperlegible", "Atkinson Hyperlegible", 400) + fonte("atkinson-hyperlegible", "Atkinson Hyperlegible", 700);

// Corre dentro da página: relógio virtual, acaso fixo e o que o filme acrescenta por cima.
function preparar() {
  let t = 0, fila = [], n = 0, a = 20261229; performance.now = () => t;
  window.requestAnimationFrame = (f) => { fila.push([++n, f]); return n; }; window.cancelAnimationFrame = (id) => { fila = fila.filter((x) => x[0] !== id); };
  Math.random = () => { a = (a + 0x6D2B79F5) >>> 0; let x = a; x = Math.imul(x ^ (x >>> 15), x | 1); x ^= x + Math.imul(x ^ (x >>> 7), x | 61); return ((x ^ (x >>> 14)) >>> 0) / 4294967296; };
  Element.prototype.scrollIntoView = () => {};
  const F = window.FILME = { passar(ms) { t += ms; const f = fila; fila = []; f.forEach((x) => x[1](t)); if (F.alvo && t >= F.quando) { const e = F.alvo; F.alvo = null; e.click(); } F.dedoT = Math.max(0, (F.dedoT || 0) - ms); if (F.dedo) F.dedo.style.opacity = Math.min(1, F.dedoT / 150); } };
  addEventListener("DOMContentLoaded", () => {
    const c = document.createElement("style"); c.textContent = `.top,footer,.teclas,.nota,.cab,#main>.estreito>.barra{display:none!important} html{scrollbar-width:none;scroll-behavior:auto!important} main{padding:${TOPO + 18}px 18px ${A - TOPO - 456 + 60}px!important}
      #f-legenda{position:fixed;inset:0 0 auto 0;box-sizing:border-box;height:${TOPO}px;background:#1C1F26;color:#F5F3EE;font:700 ${VERT ? 36 : 30}px/1.08 'Barlow Condensed';display:flex;align-items:${VERT ? "flex-end" : "center"};padding:0 20px ${VERT ? 14 : 0}px;z-index:50;text-wrap:balance}
      #f-rodape{position:fixed;inset:${TOPO + 456}px 0 0 0;background:#1C1F26;color:#C9CED8;z-index:50;display:${VERT ? "flex" : "none"};justify-content:center;padding-top:18px;font:700 21px/1 'Atkinson Hyperlegible'}
      #f-dedo{position:fixed;width:46px;height:46px;margin:-23px 0 0 -23px;border-radius:50%;background:rgba(30,99,196,.35);border:3px solid rgba(30,99,196,.9);z-index:49;opacity:0;pointer-events:none}
      #f-acao{position:fixed;left:50%;bottom:${A - TOPO - 456 + 58}px;transform:translateX(-50%);z-index:48;font:700 22px/1 'Barlow Condensed';padding:9px 16px;border-radius:999px;color:#fff;opacity:0}
      #f-cartao{position:fixed;inset:0;background:#1C1F26;color:#F5F3EE;z-index:60;display:none;place-items:center;text-align:center;padding:34px} #f-cartao>div{display:grid;gap:22px;justify-items:center}
      #f-cartao .m{font:700 84px/1 'Barlow Condensed';display:flex;gap:10px;align-items:center} #f-cartao .m span{background:#1E63C4;padding:4px 20px 8px;border-radius:14px}
      #f-cartao p{font:700 37px/1.12 'Barlow Condensed';max-width:350px;text-wrap:balance} #f-cartao .u{font:700 25px/1.25 'Atkinson Hyperlegible';color:#F2B634} #f-cartao .s{font:400 21px/1.35 'Atkinson Hyperlegible';color:#C9CED8}
      #f-escuro{position:fixed;inset:0;background:#1C1F26;z-index:70;pointer-events:none;opacity:0}
      body.jogo{background:#1C1F26} body.jogo main{padding:${TOPO}px 0 0!important} body.jogo h1,body.jogo .comandos,body.jogo .perigo{display:none!important} body.jogo .palco-jogo{max-width:none;width:auto;border-radius:0;background:none} body.jogo canvas{height:456px!important;width:auto!important;margin:0 auto} body.jogo .estreito{gap:0;max-width:none}`;
    document.head.append(c);
    for (const id of ["legenda", "rodape", "dedo", "acao", "cartao", "escuro"]) { const d = document.createElement("div"); d.id = "f-" + id; document.body.append(d); F[id] = d; }
    F.rodape.textContent = "cartax.skyxlee.com";
  });
  F.tocar = (sel) => { const e = document.querySelector(sel), r = e.getBoundingClientRect(); F.dedo.style.left = r.left + Math.min(r.width / 2, 200) + "px"; F.dedo.style.top = r.top + r.height / 2 + "px"; F.dedoT = 560; F.alvo = e; F.quando = t + 330; };
  F.rolar = (de, para, k) => { const e = k < 0 ? 0 : k > 1 ? 1 : k * k * (3 - 2 * k); scrollTo(0, de + (para - de) * e); };
  F.ate = (sel, folga) => { const e = document.querySelector(sel); return Math.max(0, e.getBoundingClientRect().top + scrollY - TOPO - folga); };
  F.pilula = (txt, cor) => { F.acao.textContent = txt || ""; F.acao.style.background = cor || "none"; F.acao.style.opacity = txt ? 1 : 0; };
  F.mostrarCartao = (html) => { F.cartao.style.display = "grid"; F.cartao.innerHTML = "<div>" + html + "</div>"; };
}

/* Cada cena: { ancora, dur, velocidade, antes(), quadro(s) } — antes e quadro correm na página; quadro recebe os segundos já passados. */
const CENAS = [
  { nome: "abertura", dur: 2.6, antes() { FILME.mostrarCartao('<div class="m"><span>Carta</span>X</div><p>Treino para a carta, entre as aulas</p>'); }, quadro() {} },
  { nome: "pergunta", ancora: "perguntas", dur: 14.2, antes() { FILME.f = {}; },
    quadro(s) {
      const F = FILME, f = F.f, uma = (k, quando, faz) => { if (!f[k] && s >= quando) { f[k] = 1; faz(); } };
      F.legenda.textContent = s < 5.6 ? TXT.cena : s < 7.4 ? TXT.responde : TXT.explica;
      if (s < 7.4) uma("d", 0, () => { f.alto = F.ate(".enun", 14); }); uma("c1", 1.6, () => F.tocar("#outraCena")); uma("c2", 2.8, () => F.tocar("#outraCena")); uma("c3", 4, () => F.tocar("#outraCena"));
      uma("m1", 5.3, () => { f.de = scrollY; f.para = F.ate(".ops", 14); }); if (s >= 5.3 && s < 6.6) F.rolar(f.de, f.para, (s - 5.3) / .9);
      uma("r", 6.9, () => F.tocar(".op:not([data-o='" + CartaXExperiencia.perguntas[0].opcoes.findIndex((o) => o[1]) + "'])"));
      uma("m2", 8.1, () => { f.de = scrollY; f.para = F.ate("#fb", 14); }); if (s >= 8.1) F.rolar(f.de, f.para, (s - 8.1) / .9);
    } },
  { nome: "rotunda", ancora: "local", velocidade: 1.5, dur: 60, antes() { document.body.classList.add("jogo"); const g = Math.random; Math.random = () => (SEMENTE + .5) / 1e6; document.querySelector('[data-m="0"]').click(); Math.random = g; FILME.f = {}; },
    quadro() {
      const _ = CartaXLocal._, S = _.estado(), F = FILME, f = F.f; if (!S) { document.body.classList.remove("jogo"); F.pilula(); scrollTo(0, 0); return "fim"; }
      const eu = S.eu, r = S.r, P = S.peao, q = r.sLinha - eu.s; let t = false, porque = "";
      if (S.fase === "chegar" && q < 9 && q > -.3 && _.conflito(eu)) { t = true; porque = "ceder"; }
      if (P && P.anda) { const ao = P.inv ? P.x.L - P.x.ao : P.x.ao, d = P.x.s - eu.s; if (d < 11 && d > 2.2 && P.d < ao + 2) { t = true; porque = "peao"; } }
      if (S.fase === "anel" && S.passou && !S.pisca) document.getElementById("lpis").click(); S.trava = t; if (porque) f.ultimo = porque;
      F.pilula(t ? "A travar" : S.pisca ? "Pisca à direita" : "", t ? "#B3261E" : "#A87400");
      F.legenda.textContent = S.fase === "chegar" ? (f.ultimo === "peao" ? TXT.peao : f.ultimo === "ceder" ? TXT.ceder : TXT.rotunda) : S.pisca ? TXT.pisca : TXT.entrou;
      if (S.fase === "sair" && P && P.anda) F.legenda.textContent = TXT.peao;
    } },
  { nome: "decisoes", continua: true, dur: 2.8, antes() {}, quadro() { FILME.legenda.textContent = TXT.avaliada; } },
  { nome: "perigo", ancora: "perigo", velocidade: 1.15, dur: 60, antes() { document.body.classList.add("jogo"); FILME.f = { t: 0 }; document.getElementById("ja").click(); },
    quadro(s, ds) {
      const F = FILME, f = F.f, M = CartaXExperiencia.missao; f.t += ds; F.legenda.textContent = TXT.perigo;
      if (!document.getElementById("hz")) { document.body.classList.remove("jogo"); F.pilula(); return "fim"; }
      f.p = Math.max(0, (f.p || 0) - ds); TOQUES.forEach((q, i) => { if (!f[i] && f.t >= q) { f[i] = 1; f.p = 1; document.getElementById("cv").dispatchEvent(new PointerEvent("pointerdown")); } }); F.pilula(f.p ? "PERIGO" : "", "#B3261E");
      if (f.t > FIM_PERIGO) { F.pilula(); return "fim"; }
    } },
  { nome: "painel", ancora: "painel", dur: 9, antes() { FILME.f = {}; },
    quadro(s) {
      const F = FILME, f = F.f, uma = (k, quando, faz) => { if (!f[k] && s >= quando) { f[k] = 1; faz(); } };
      F.legenda.textContent = s < 3.6 ? TXT.escola : TXT.falha;
      uma("m1", 1.1, () => { f.de = scrollY; f.para = F.ate(".alunos", 70); }); if (s >= 1.1 && s < 3) F.rolar(f.de, f.para, (s - 1.1) / .9);
      uma("a", 3.2, () => F.tocar('[data-i="1"]')); 
      uma("m2", 5.2, () => { f.de = scrollY; f.para = F.ate(".duas .card:nth-of-type(1) .alunos", 14); }); if (s >= 5.2) F.rolar(f.de, f.para, (s - 5.2) / 1.1);
    } },
  { nome: "fim", dur: 4.4, antes() { FILME.mostrarCartao('<div class="m"><span>Carta</span>X</div><p>' + TXT.fim + '</p><div class="u">cartax.skyxlee.com</div><div class="s">' + TXT.nota + '</div>'); }, quadro() {} },
];
const junto = (t) => '<span style="white-space:nowrap;background:none;padding:0">' + t + "</span>";
const TXT = VERT ? { rotunda: "Conseguias fazer esta rotunda?", peao: "Primeiro, deixas passar o peão", ceder: "Depois, cedes a quem já circula", entrou: "É a sério: fica na Quinta do Conde", pisca: "E ligas o pisca na altura certa", avaliada: "No fim, vês o que fizeste bem", perigo: "E aqui, vias o perigo a tempo?",
  cena: "O código também se treina", responde: "Se errares…", explica: "…percebes logo porquê", escola: "A tua escola pode acompanhar-te", falha: "E ver onde precisas de ajuda", fim: "Experimenta e " + junto("diz-nos") + " o que achas", nota: "Grátis, sem conta e sem instalar nada.<br>Ainda em testes." }
  : { rotunda: "Uma rotunda verdadeira, na Quinta do Conde", peao: "Deixar passar o peão", ceder: "Ceder a quem já circula", entrou: "Uma rotunda verdadeira, na Quinta do Conde", pisca: "Pisca na altura certa", avaliada: "No fim, cada decisão é avaliada", perigo: "Ver o perigo antes de ele acontecer",
  cena: "A cena muda: não se decora a imagem", responde: "O aluno responde…", explica: "…e cada erro vem explicado", escola: "A escola acompanha todos os alunos", falha: "E vê onde cada um falha", fim: "Experimente e " + junto("diga-nos") + " o que achou", nota: "Em testes. Procuramos escolas piloto." };
// Ao alto começa logo na rotunda. O estado do WhatsApp leva só a rotunda, o perigo e o fim.
const ORDEM = ["rotunda", "decisoes", "perigo", "pergunta", "painel", "fim"], CURTO = ["rotunda", "perigo-curto", "fim"];
const SEMENTE = Number(process.env.SEMENTE || 78), TOQUES = [4.4, 9.9], FIM_PERIGO = 12.9;

(async () => {
  const s = await servir(), b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ["--no-sandbox"] });
  const p = await b.newPage({ viewport: { width: L, height: A }, deviceScaleFactor: ESC }); p.on("pageerror", (e) => console.log("ERRO", e.message));
  await p.route(/fonts\.(googleapis|gstatic)\.com/, (r) => r.request().url().includes("css2") ? r.fulfill({ contentType: "text/css", body: FONTES }) : r.abort());
  await p.addInitScript(`const TOPO=${TOPO},A=${A},VERT=${VERT};(${preparar})();`); await p.addInitScript(`window.SEMENTE=${SEMENTE};window.TOQUES=${JSON.stringify(TOQUES)};window.FIM_PERIGO=${FIM_PERIGO};window.TXT=${JSON.stringify(TXT)};`);
  const u = `http://127.0.0.1:${s.address().port}/`, ficheiros = []; let total = 0, capa = null;
  if (soPartilha) capa = fs.readFileSync(path.join(__dirname, "experiencia.jpg"));
  const lista = soPartilha ? [] : VERT ? ORDEM.map((n) => ({ ...CENAS.find((c) => c.nome === n), ...(n === "rotunda" ? { velocidade: 1.6 } : n === "perigo" ? { velocidade: 1.25 } : n === "painel" ? { dur: 7.6 } : n === "pergunta" ? { dur: 13 } : n === "fim" ? { dur: 4.6 } : {}) })) : CENAS;
  for (const c of lista) {
    if (!c.continua) { await p.goto("about:blank"); await p.goto(u + "#" + (c.ancora || "inicio")); await p.evaluate(() => Promise.all(["700 20px 'Barlow Condensed'", "600 20px 'Barlow Condensed'", "400 20px 'Atkinson Hyperlegible'", "700 20px 'Atkinson Hyperlegible'"].map((f) => document.fonts.load(f)))); await p.waitForTimeout(150); }
    await p.evaluate(`(${c.antes.toString().replace(/^antes/, "function")})()`); await p.evaluate(`window.QUADRO=${c.quadro.toString().replace(/^quadro/, "function")}`);
    const vel = c.velocidade || 1, n = Math.round(c.dur * FPS), destino = `${TMP}/${c.nome}.mp4`; let ff = null, fim = null, i = 0;
    if (!amostra) { ff = spawn("ffmpeg", ["-v", "error", "-y", "-f", "image2pipe", "-c:v", "mjpeg", "-framerate", String(FPS), "-i", "-", "-c:v", "libx264", "-crf", "21", "-preset", "slow", "-pix_fmt", "yuv420p", "-r", String(FPS), destino], { stdio: ["pipe", "inherit", "inherit"] }); fim = new Promise((ok, no) => ff.on("close", (k) => k ? no(new Error("ffmpeg " + k)) : ok())); }
    for (; i < n; i++) {
      const acabou = await p.evaluate(([seg, ds, resta, entra]) => { const r = QUADRO(seg, ds); if (r) return r; FILME.passar(ds * 1000); FILME.escuro.style.opacity = Math.max(entra ? 1 - seg / .25 : 0, resta < .22 ? 1 - resta / .22 : 0); }, [i / FPS, vel / FPS, (n - 1 - i) / FPS, !c.continua && !(VERT && c === lista[0])]);
      if (acabou) break;
      if (capaSite && c.nome === "rotunda" && !capa && await p.evaluate(() => { const S = CartaXLocal._.estado(); return S && S.eu.s > S.r.sNoE + (S.r.sNoS - S.r.sNoE) * .5; })) {
        const antes = await p.evaluate(() => { const F = FILME, x = [F.legenda.textContent, F.acao.style.opacity]; F.legenda.textContent = "Veja a CartaX em 1 minuto"; F.acao.style.opacity = 0; return x; });
        capa = await p.screenshot({ type: "png" }); await sharp(capa).resize(1080, 1350).jpeg({ quality: 82, mozjpeg: true }).toFile(path.join(__dirname, "experiencia.jpg"));
        await p.evaluate((x) => { FILME.legenda.textContent = x[0]; FILME.acao.style.opacity = x[1]; }, antes);
      }
      if (ff) { const q = await p.screenshot({ type: "jpeg", quality: 92 }); if (!ff.stdin.write(q)) await new Promise((ok) => ff.stdin.once("drain", ok)); }
      else if (i % 45 === 20) await p.screenshot({ path: `${TMP}/${c.nome}-${String(i).padStart(4, "0")}.png` });
    }
    if (ff) { ff.stdin.end(); await fim; ficheiros.push(destino); } total += i / FPS; console.log(c.nome, (i / FPS).toFixed(1) + " s");
  }
  console.log("total", total.toFixed(1) + " s");
  if (VERT && !amostra) {
    fs.mkdirSync(saida, { recursive: true });
    // o perigo mais curto: só o carro que sai do estacionamento, com o fecho a escurecer
    execFileSync("ffmpeg", ["-v", "error", "-y", "-i", `${TMP}/perigo.mp4`, "-t", "6", "-vf", "fade=t=out:st=5.75:d=0.25:color=0x1C1F26", "-c:v", "libx264", "-crf", "21", "-preset", "slow", "-pix_fmt", "yuv420p", "-r", String(FPS), `${TMP}/perigo-curto.mp4`]);
    for (const [nome, partes] of [["CartaX-estado-WhatsApp", CURTO], ["CartaX-YouTube-Shorts", ORDEM]]) {
      fs.writeFileSync(`${TMP}/${nome}.txt`, partes.map((f) => `file '${TMP}/${f}.mp4'`).join("\n"));
      // uma faixa de som em silêncio: há telemóveis e sites que recusam vídeos sem nenhuma
      execFileSync("ffmpeg", ["-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", `${TMP}/${nome}.txt`, "-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo", "-shortest", "-c:v", "copy", "-c:a", "aac", "-b:a", "64k", "-movflags", "+faststart", path.join(saida, nome + ".mp4")]);
    }
  } else if (!amostra && !soPartilha) {
    fs.writeFileSync(`${TMP}/lista.txt`, ficheiros.map((f) => `file '${f}'`).join("\n"));
    execFileSync("ffmpeg", ["-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", `${TMP}/lista.txt`, "-c", "copy", "-movflags", "+faststart", path.join(__dirname, "experiencia.mp4")]);
  }
  if (capa) {                                              // imagem que aparece quando se partilha o link
    const jogo = await sharp(capa).extract({ left: 96, top: 330, width: 888, height: 888 }).resize(630, 630).png().toBuffer(), q = await b.newPage({ viewport: { width: 1200, height: 630 } });
    await q.setContent(`<style>${FONTES}body{margin:0;background:#1C1F26;color:#F5F3EE;width:1200px;height:630px;display:grid;grid-template-columns:570px 630px;align-items:center}div{padding:0 44px;display:grid;gap:26px}b{font:700 104px/1 'Barlow Condensed';display:flex;gap:12px;align-items:center}b i{font-style:normal;background:#1E63C4;border-radius:16px;padding:4px 22px 10px}p{margin:0;font:700 48px/1.1 'Barlow Condensed';text-wrap:balance}small{font:400 25px/1.35 'Atkinson Hyperlegible';color:#C9CED8;text-wrap:balance}em{position:absolute;right:12px;bottom:12px;font:400 17px/1 'Atkinson Hyperlegible';background:rgba(245,243,238,.92);color:#1C1F26;padding:6px 9px;border-radius:7px}img{display:block;width:630px;height:630px}</style><div><b><i>Carta</i>X</b><p>Treino para a carta, entre as aulas</p><small>Experimente sem conta e sem instalar nada</small></div><img src="data:image/png;base64,${jogo.toString("base64")}"><em>© OpenStreetMap</em>`);
    await q.evaluate(() => document.fonts.ready); await q.waitForTimeout(200); await sharp(await q.screenshot()).jpeg({ quality: 84, mozjpeg: true }).toFile(path.join(__dirname, "partilha.jpg"));
  }
  await b.close(); s.close(); if (!amostra) console.log("feito:", TMP);
})().catch((e) => { console.error(e); process.exit(1); });
