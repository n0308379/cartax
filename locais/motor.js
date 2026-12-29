/* CartaX · Conduzir num sítio real.
   A geometria vem do OpenStreetMap (locais/<id>.js, gerado por locais/gerar.js); os sinais, as passadeiras e os percursos
   são escritos à mão em locais/percursos.js. O carro segue o percurso; o aluno trava, acelera e usa o pisca.
   Uso: CartaXLocal.montar(elemento, idDoLocal, resultado => …) · .comecar(n, semente) · .parar() */
(function () {
"use strict";
const LARG = 360, ALT = 460, K = 7;                       // píxeis por metro
const V = { chegar: 7.6, anel: 6.1, gas: 12, max: 30 / 3.6 }, TRAVA = 6.5, ACEL = 2.6, PARTIDA = 37;   // m/s, m/s² e metros até à linha
const COR = { chao: "#CFC8B6", lote: "#DDD5C1", muro: "#B7AC94", passeio: "#E6E1D5", lancil: "#A39C8A", estrada: "#4a4e55", tinta: "#F1EDE2", relva: "#86AB69", mata: "#5E8F55", casa: "#C58468", casaB: "#A96C53", tu: "#5b9be6", ambar: "#f2b634", mau: "#d63d2f", bom: "#44a96d" };
const CARROS = ["#c9c3b4", "#a35b4a", "#8f9498", "#efece4", "#33383f"];
const graus = (a) => a * 180 / Math.PI, volta = (a) => ((a % 360) + 360) % 360;
const DIC = {
  ceder: ["Ceder a passagem à entrada", "À entrada da rotunda cedes a quem já circula nela. Trava antes da linha, olha para a esquerda e entra só quando houver espaço."],
  peao: ["Deixar passar o peão", "O peão já tinha começado a atravessar. Paras antes da passadeira e só avanças quando ele sair da tua frente."],
  cedo: ["Pisca no momento certo", "Ligaste o pisca antes de passares a saída anterior à tua. Quem espera para entrar pode pensar que vais sair ali e avançar."],
  sair: ["Pisca à direita para sair", "Para sair, liga o pisca à direita. Quem espera para entrar precisa de saber que vais sair."],
  veloc: ["Velocidade até 30 km/h na rotunda", "Esta rotunda é pequena e tem saídas muito juntas. Circula devagar: aqui contámos até 30 km/h."],
};

/* ---------- caminhos ---------- */
function suavizar(pts, passo = .5) {                       // curva que passa por todos os pontos, de meio em meio metro
  const n = pts.length, o = [], d = pts.slice(1).map((p, i) => Math.hypot(p[0] - pts[i][0], p[1] - pts[i][1]) || .01);
  // a direção em cada ponto pesa mais o troço mais curto: sem isto, um troço comprido faz a curva sair da rua
  const dir = pts.map((p, i) => [0, 1].map((k) => { const a = i ? (p[k] - pts[i - 1][k]) / d[i - 1] : null, b = i < n - 1 ? (pts[i + 1][k] - p[k]) / d[i] : null; return a === null ? b : b === null ? a : (a * d[i] + b * d[i - 1]) / (d[i - 1] + d[i]); }));
  const forca = pts.map((_, i) => Math.min(d[i - 1] || d[i], d[i] || d[i - 1]));   // e a curva fica junto ao ponto: as retas continuam retas
  for (let i = 0; i < n - 1; i++) {
    const m = Math.max(1, Math.round(d[i] / passo));
    for (let q = 0; q < m; q++) { const t = q / m, t2 = t * t, t3 = t2 * t; o.push([0, 1].map((k) => (2 * t3 - 3 * t2 + 1) * pts[i][k] + (t3 - 2 * t2 + t) * forca[i] * dir[i][k] + (3 * t2 - 2 * t3) * pts[i + 1][k] + (t3 - t2) * forca[i + 1] * dir[i + 1][k])); }
  }
  o.push(pts[n - 1]); return o;
}
function desviar(pts, m) {                                 // desloca m metros para a direita de quem segue a linha
  return pts.map((p, i) => { const a = pts[Math.max(0, i - 1)], b = pts[Math.min(pts.length - 1, i + 1)], l = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1; return [p[0] + (b[1] - a[1]) / l * m, p[1] - (b[0] - a[0]) / l * m]; });
}
function Caminho(pts) {
  const p = suavizar(pts), s = [0]; for (let i = 1; i < p.length; i++) s.push(s[i - 1] + Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]));
  const total = s[s.length - 1];
  const em = (q) => {
    q = Math.max(0, Math.min(total - .01, q)); let a = 0, b = s.length - 1; while (b - a > 1) { const m = (a + b) >> 1; if (s[m] <= q) a = m; else b = m; }
    const f = (q - s[a]) / ((s[b] - s[a]) || 1), x = p[a][0] + (p[b][0] - p[a][0]) * f, y = p[a][1] + (p[b][1] - p[a][1]) * f;
    const i = Math.max(0, a - 1), j = Math.min(p.length - 1, b + 1); return { x, y, a: Math.atan2(p[j][1] - p[i][1], p[j][0] - p[i][0]) };
  };
  const perto = (x, y, de = 0) => { let m = 1e9, r = 0; for (let i = 0; i < p.length; i++) { if (s[i] < de) continue; const d = Math.hypot(p[i][0] - x, p[i][1] - y); if (d < m - 1e-6) { m = d; r = s[i]; } } return r; };
  return { p, s, total, em, perto };
}

/* ---------- o local ---------- */
function preparar(mapa, manual) {
  const cx = mapa.anel.reduce((a, p) => a + p[0], 0) / mapa.anel.length, cy = mapa.anel.reduce((a, p) => a + p[1], 0) / mapa.anel.length;
  const raio = mapa.anel.reduce((a, p) => a + Math.hypot(p[0] - cx, p[1] - cy), 0) / mapa.anel.length;
  const ang = (x, y) => volta(graus(Math.atan2(y - cy, x - cx))), nAnel = mapa.anel.length;
  const lig = manual.ligacoes.map((m) => { const l = mapa.ligacoes.find((q) => q.no === m.no); return { ...l, ...m, ang: ang(...mapa.anel[m.no]) }; });
  const saidas = lig.filter((l) => l.tipo === "saida");
  function rota(ide, ids) {
    const e = lig.find((l) => l.id === ide), s = lig.find((l) => l.id === ids);
    const fora = (l, sentido) => {                         // onde a rua tem dois sentidos na mesma faixa, circula-se à direita do eixo
      if (!l.seguimento.length) return sentido > 0 ? l.pontos.slice() : l.pontos.slice().reverse();
      const perto = l.pontos.slice(0, -1), eixo = l.pontos.slice(-1).concat(l.seguimento);
      return sentido > 0 ? perto.concat(desviar(eixo, 1.75)) : desviar(eixo.reverse(), 1.75).concat(perto.reverse());
    };
    const ent = fora(e, -1), sai = fora(s, 1), anel = [];
    for (let i = (e.no + 1) % nAnel; i !== s.no; i = (i + 1) % nAnel) anel.push(mapa.anel[i]);
    const c = Caminho(ent.concat(anel, sai)), r = { ide, ids, c };
    r.sNoE = c.perto(...mapa.anel[e.no]); r.sNoS = c.perto(...mapa.anel[s.no], r.sNoE + 2);
    const dist = (q) => { const p = c.em(q); return Math.hypot(p.x - cx, p.y - cy) - raio; };
    let q = r.sNoE; while (q > 0 && dist(q) < 4.3) q -= .25; r.sBorda = q; r.sLinha = q - 2.6;   // centro do carro parado antes da linha
    q = r.sNoS; while (q < c.total && dist(q) < 4.3) q += .25; r.sFora = q;
    r.angLinha = ang(c.em(r.sBorda).x, c.em(r.sBorda).y); r.angNoE = e.ang; r.angS = s.ang;
    // saída imediatamente anterior à pretendida, se o percurso passar por ela
    const ant = saidas.filter((l) => l !== s && volta(l.ang - e.ang) < volta(s.ang - e.ang)).sort((a, b) => volta(b.ang - e.ang) - volta(a.ang - e.ang))[0];
    r.anterior = ant || null; r.sAnterior = ant ? c.perto(...mapa.anel[ant.no], r.sNoE) : r.sNoE;
    r.pass = manual.passadeiras.map((z) => cruza(c, z)).filter(Boolean);
    return r;
  }
  function cruza(c, z) {                                   // onde o caminho corta a travessia do peão
    const [a, b] = z.peao, dx = b[0] - a[0], dy = b[1] - a[1], L = Math.hypot(dx, dy); let ant = null;
    for (let i = 0; i < c.p.length; i++) {
      const px = c.p[i][0] - a[0], py = c.p[i][1] - a[1], lado = (px * dy - py * dx) / L, ao = (px * dx + py * dy) / L;
      if (ant !== null && ant * lado <= 0 && ao > 0 && ao < L) return { z, s: c.s[i], ao, L }; ant = lado;
    }
    return null;
  }
  return { mapa, manual, cx, cy, raio, ang, lig, rota };
}

/* ---------- simulação ---------- */
let raiz = null, aoAcabar = () => {}, L = null, S = null, camada = null;
function aleatorio(sem) { let a = sem >>> 0; return () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const noAnel = (c) => c.s > c.r.sLinha + .5 && c.s < c.r.sFora;
function conflito(eu) {                                    // alguém no anel vai passar à minha frente?
  return S.carros.some((o) => {
    if (o === eu || !noAnel(o)) return false;
    const p = o.r.c.em(o.s), t = L.ang(p.x, p.y), atras = volta(eu.r.angLinha - t), ateNo = volta(eu.r.angNoE + 6 - eu.r.angLinha);
    if (volta(t - eu.r.angLinha) <= ateNo) return o.s > o.r.sBorda + 1;     // já está à minha frente
    if (atras > 62) return false;
    const sai = volta(o.r.angS - t); return !(sai < atras - 4 || o.s > o.r.sNoS - 1);   // se sair antes, não conta
  });
}
function obstaculo(eu, soAluno) {                          // distância livre à frente, no meu próprio caminho
  eu.por = null;
  for (let d = 2.6; d < 4.5 + eu.v * 1.3; d += .7) {
    const q = eu.r.c.em(eu.s + d);
    for (const o of S.carros) {
      if (o === eu || (soAluno && !o.eu)) continue; const p = o.pos; if (Math.cos(p.a - q.a) < -.5) continue;   // vem em sentido contrário, na via dele
      for (const k of [-1.3, 0, 1.3]) if (Math.hypot(p.x + Math.cos(p.a) * k - q.x, p.y + Math.sin(p.a) * k - q.y) < 1.75) { eu.por = o; return d; } }
  }
  return 99;
}
function peaoNaFrente(c) {                                 // passadeira ocupada no caminho deste carro: distância até ela
  const P = S.peao; if (!P || P.d <= .25) return 99;
  const x = c.r.pass.find((q) => q.z === P.z); if (!x) return 99;
  const ao = P.inv ? x.L - x.ao : x.ao; if (P.d > ao + 2.3 || P.d < ao - 9) return 99;
  const f = x.s - c.s; return f > -.5 ? f : 99;
}
function novoCarro(ro, s) { const c = { r: ro, s, v: 6.5, cor: CARROS[Math.floor(S.al() * CARROS.length)], parado: 0, livre: 0 }; c.pos = ro.c.em(s); return c; }
const ROTAS = {};
const rotaDe = (a, b) => ROTAS[L.mapa.id + a + b] || (ROTAS[L.mapa.id + a + b] = L.rota(a, b));
function outroCarro(perto) {
  const e = L.manual.trafego.filter(([a]) => a !== S.m.de), [a, b] = e[Math.floor(S.al() * e.length)], ro = rotaDe(a, b), s = Math.max(0, ro.sLinha - (perto ? 12 + S.al() * 40 : 58));
  const c = novoCarro(ro, s); if (S.carros.every((o) => Math.hypot(o.pos.x - c.pos.x, o.pos.y - c.pos.y) > 11)) S.carros.push(c);
}
function criar(m, semente) {
  const r = rotaDe(m.de, m.para), al = aleatorio(semente);
  S = { m, r, al, t: 0, fase: "chegar", erros: new Set(), pisca: false, trava: false, gas: false, msg: m.missao, flash: 0, raf: 0, carros: [], peao: null, falta: 1.5, zoom: 1 };
  const eu = { r, s: r.sLinha - PARTIDA, v: V.chegar, eu: true, parado: 0, livre: 0 }; eu.pos = r.c.em(eu.s); S.eu = eu; S.carros.push(eu);
  // dois carros marcados para passar em frente à entrada quando o aluno lá chega
  const ro = rotaDe(...m.cruza), passa = ro.c.perto(...(() => { const p = r.c.em(r.sBorda + 5); return [p.x, p.y]; })(), ro.sLinha), chega = PARTIDA / V.chegar;
  const s1 = passa - (chega + .1 + al() * .9) * 6; S.carros.push(novoCarro(ro, s1)); if (s1 > 22) S.carros.push(novoCarro(ro, s1 - 15 - al() * 5));
  for (let i = 0; i < 3; i++) outroCarro(true);
  const op = r.pass.filter((p) => m.peoes.includes(p.z.id)), p = op[Math.floor(al() * op.length)];
  if (p) S.peao = { z: p.z, x: p, d: 0, inv: p.ao > p.L / 2, anda: false, cor: ["#7b4fa0", "#c0563b", "#2f7f86"][Math.floor(al() * 3)] };
  S.cam = camara();
}
const camara = () => { const p = S.eu.pos; return { x: L.cx + (p.x - L.cx) * .55, y: L.cy + (p.y - L.cy) * .55 }; };
function errar(id) { if (S.erros.has(id)) return; S.erros.add(id); S.flash = 1; S.flashCor = COR.mau; S.msg = { ceder: "Entraste sem ceder a passagem", peao: "O peão já ia a atravessar", cedo: "Pisca cedo de mais", sair: "Saíste sem pisca", veloc: "Mais devagar na rotunda" }[id]; }
function certo(m) { S.flash = 1; S.flashCor = COR.bom; S.msg = m; }

function passo(dt) {
  S.t += dt; S.flash = Math.max(0, S.flash - dt * 1.1);
  const eu = S.eu, r = S.r, P = S.peao;
  if (P) { if (!P.anda && P.x.s - eu.s < 17) P.anda = true; if (P.anda) { P.d += 1.3 * dt; if (P.d > P.x.L) S.peao = null; } }
  for (const c of S.carros) {
    const dentro = noAnel(c); let alvo;
    if (c.eu) alvo = S.trava ? 0 : S.gas ? V.gas : dentro ? V.anel : V.chegar;
    else {
      alvo = dentro ? 5.8 : 7;
      const fl = c.r.sLinha - c.s; if (fl > -.4 && fl < 13 && conflito(c)) alvo = Math.min(alvo, Math.max(0, fl * 1.1));
      const fp = peaoNaFrente(c); if (fp < 11) alvo = Math.min(alvo, Math.max(0, (fp - 3.6) * 1.2));
    }
    c.livre = Math.max(0, c.livre - dt);
    { const o = obstaculo(c, c.livre > 0); if (o < 90) alvo = Math.min(alvo, Math.max(0, (o - 3.4) * 1.1)); }
    c.v += Math.max(-(c.eu ? TRAVA : 7) * dt, Math.min(ACEL * dt, alvo - c.v)); if (c.v < .05) c.v = 0;
    // só há desempate quando os carros se bloqueiam uns aos outros em círculo; numa fila normal, espera-se
    c.parado = c.v < .2 && !(c.eu && S.trava) ? c.parado + dt : 0;
    if (c.parado > 2.2) { let q = c.por, n = 0; while (q && q !== c && n++ < 9) q = q.por; if (q === c) { c.livre = 1.4; c.parado = 0; } }
    c.antes = c.s; c.s += c.v * dt; c.pos = c.r.c.em(c.s);
  }
  S.carros = S.carros.filter((c) => c.eu || c.s < c.r.c.total - 1 && c.s < c.r.sFora + 62);
  S.falta -= dt; if (S.falta <= 0) { S.falta = 2 + S.al() * 3; if (S.carros.length < 6) outroCarro(false); }

  // decisões do aluno
  if (P && eu.antes < P.x.s - 2 && eu.s >= P.x.s - 2) { const ao = P.inv ? P.x.L - P.x.ao : P.x.ao; if (P.d > .25 && P.d < ao + 1.6) errar("peao"); else if (P.d >= ao + 1.6) certo("Boa: deixaste passar o peão"); }
  if (S.fase === "chegar") {
    const f = r.sLinha - eu.s; if (f < 15 && f > 0 && S.msg !== S.aviso && !(P && P.x.s < r.sLinha && P.anda)) S.msg = S.aviso = "Cede a quem circula: olha para a esquerda";
    S.ocupado = conflito(eu) ? (S.ocupado || 0) + dt : 0;    // só conta se já dava para ver o outro carro e parar (tempo de reação)
    if (eu.s >= r.sLinha + .6) { if (S.ocupado > .9) errar("ceder"); else certo("Boa entrada"); S.fase = "anel"; if (S.pisca && r.anterior) errar("cedo"); }
  } else if (S.fase === "anel") {
    if (eu.v > V.max + .15) errar("veloc");
    if (!S.passou && eu.s > r.sAnterior + 2) { S.passou = true; if (r.anterior) S.msg = "Passaste a saída anterior: já podes ligar o pisca"; }
    for (const a of L.manual.avisos) if (a.quando === S.m.id && !S["av" + a.no] && eu.s > r.c.perto(...L.mapa.anel[a.no], r.sNoE) - 9) { S["av" + a.no] = 1; S.msg = a.texto; }
    if (eu.s >= r.sNoS) { if (!S.pisca) errar("sair"); S.fase = "sair"; if (!S.flash) S.msg = S.m.fim; }
  } else if (eu.s > r.sFora + (P || r.pass.some((p) => p.s > r.sNoS && eu.s < p.s + 5) ? 60 : 24)) return terminar();
  const a = camara(), k = Math.min(1, dt * 3.5); S.cam.x += (a.x - S.cam.x) * k; S.cam.y += (a.y - S.cam.y) * k;
}
function terminar() {
  const ids = ["ceder", "peao", S.r.anterior ? "cedo" : null, "sair", "veloc"].filter(Boolean), e = S.erros, m = S.m; cancelAnimationFrame(S.raf);
  const res = { missao: m.id, total: ids.length, certas: ids.filter((i) => !e.has(i)).length, decisoes: ids.map((i) => ({ id: i, ok: !e.has(i), nome: DIC[i][0], porque: DIC[i][1] })) };
  S = null; aoAcabar(res);
}

/* ---------- desenho ---------- */
const DPR = Math.min(2, Math.max(1, window.devicePixelRatio || 1)), MEIO = 88;
function traco(c, pts, larg, cor) { c.beginPath(); pts.forEach((p, i) => i ? c.lineTo(p[0], p[1]) : c.moveTo(p[0], p[1])); c.lineWidth = larg; c.strokeStyle = cor; c.stroke(); }
function area(c, pts, cor, borda, larg) { c.beginPath(); pts.forEach((p, i) => i ? c.lineTo(p[0], p[1]) : c.moveTo(p[0], p[1])); c.closePath(); if (cor) { c.fillStyle = cor; c.fill(); } if (borda) { c.strokeStyle = borda; c.lineWidth = larg || .25; c.stroke(); } }
function pintarMapa(rot) {
  const cv = document.createElement("canvas"), f = K * DPR; cv.width = cv.height = Math.round(MEIO * 2 * f);
  const c = cv.getContext("2d"), M = L.mapa; c.setTransform(f, 0, 0, -f, MEIO * f, MEIO * f); c.lineJoin = c.lineCap = "round";
  c.fillStyle = COR.chao; c.fillRect(-MEIO, -MEIO, MEIO * 2, MEIO * 2);
  M.lotes.forEach((p) => area(c, p, COR.lote, COR.muro, .3)); M.verdes.forEach((p) => area(c, p, COR.relva)); M.matas.forEach((p) => area(c, p, COR.mata));
  const al = aleatorio(7), arv = (x, y, r) => { c.fillStyle = "rgba(30,40,25,.25)"; c.beginPath(); c.arc(x + .5, y - .5, r, 0, 7); c.fill(); c.fillStyle = "#4F8148"; c.beginPath(); c.arc(x, y, r, 0, 7); c.fill(); c.fillStyle = "#6CA062"; c.beginPath(); c.arc(x - r * .28, y + r * .28, r * .5, 0, 7); c.fill(); };
  M.matas.forEach((p) => { const xs = p.map((q) => q[0]), ys = p.map((q) => q[1]), x0 = Math.min(...xs), x1 = Math.max(...xs), y0 = Math.min(...ys), y1 = Math.max(...ys); c.beginPath(); for (let i = 0, n = 0; i < 260 && n < 34; i++) { const x = x0 + al() * (x1 - x0), y = y0 + al() * (y1 - y0); let d = false; for (let a = 0, b = p.length - 1; a < p.length; b = a++) if ((p[a][1] > y) !== (p[b][1] > y) && x < (p[b][0] - p[a][0]) * (y - p[a][1]) / (p[b][1] - p[a][1]) + p[a][0]) d = !d; if (d) { arv(x, y, 1.7 + al() * 1.2); n++; } } });
  const anel = suavizar(M.anel.concat([M.anel[0]])), vias = [];
  M.ruas.forEach((r) => vias.push([suavizar(r.pontos), r.principal ? 7.2 : r.um ? 4.6 : 6, r.principal ? "round" : "butt"]));
  L.lig.forEach((l) => { vias.push([suavizar(l.pontos), 4.4, "round"]); });
  // ilhéus: o espaço entre a entrada e a saída da mesma rua
  L.lig.filter((l) => l.tipo === "entrada").forEach((e) => { const u = L.lig.filter((q) => q.tipo === "saida" && q.rua === e.rua).sort((a, b) => Math.hypot(a.pontos[0][0] - e.pontos[0][0], a.pontos[0][1] - e.pontos[0][1]) - Math.hypot(b.pontos[0][0] - e.pontos[0][0], b.pontos[0][1] - e.pontos[0][1]))[0]; if (u) area(c, suavizar(e.pontos).concat(suavizar(u.pontos).reverse()), COR.passeio); });
  vias.forEach(([p, w, f]) => { c.lineCap = f; traco(c, p, w + 3.6, COR.passeio); }); traco(c, anel, 7.8 + 4, COR.passeio);
  vias.forEach(([p, w, f]) => { c.lineCap = f; traco(c, p, w + .5, COR.lancil); }); traco(c, anel, 8.3, COR.lancil);
  vias.forEach(([p, w, f]) => { c.lineCap = f; traco(c, p, w, COR.estrada); });
  area(c, M.anel, COR.relva); traco(c, anel, 7.8, COR.estrada);
  (L.manual.ilheus || []).forEach((p) => area(c, p, COR.passeio, COR.lancil, .3));
  const dentro = M.anel.map((p) => { const k = 1 - 3.9 / L.raio; return [L.cx + (p[0] - L.cx) * k, L.cy + (p[1] - L.cy) * k]; }); area(c, suavizar(dentro.concat([dentro[0]])), "#93B673", COR.lancil, .35);
  // eixo das ruas com dois sentidos, linhas de cedência e passadeiras
  c.lineCap = "butt"; c.setLineDash([2, 2.4]); M.ruas.filter((r) => r.principal && !r.um).forEach((r) => traco(c, suavizar(r.pontos), .16, COR.tinta)); c.setLineDash([]);
  L.lig.filter((l) => l.tipo === "entrada").forEach((l) => { const s = L.lig.find((q) => q.tipo === "saida" && q.id !== l.id), ro = rotaDe(l.id, s.id), p = ro.c.em(ro.sBorda), nx = -Math.sin(p.a), ny = Math.cos(p.a); c.setLineDash([.6, .4]); traco(c, [[p.x - nx * 2, p.y - ny * 2], [p.x + nx * 2, p.y + ny * 2]], .4, COR.tinta); c.setLineDash([]); });
  L.manual.passadeiras.forEach((z) => z.zebra.forEach(([a, b]) => { const l = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / l, uy = (b[1] - a[1]) / l; for (let d = .25; d + .5 <= l; d += 1) { const x = a[0] + ux * (d + .25), y = a[1] + uy * (d + .25); traco(c, [[x - uy * 1.7, y + ux * 1.7], [x + uy * 1.7, y - ux * 1.7]], .5, COR.tinta); } }));
  M.edificios.forEach((p) => { c.save(); c.translate(.7, -.7); area(c, p, "rgba(40,36,30,.22)"); c.restore(); area(c, p, COR.casa, COR.casaB, .3); });
  M.arvores.forEach((p) => arv(p[0], p[1], 1.1));
  // nomes das ruas, virados para quem conduz
  L.manual.nomes.forEach((n) => { c.save(); c.translate(n.x, n.y); c.scale(1, -1); let a = -n.ang * Math.PI / 180; const vista = Math.cos(a + rot); if (vista < -.05 || (Math.abs(vista) <= .05 && Math.sin(a + rot) > 0)) a += Math.PI; c.rotate(a); c.font = "700 2.3px 'Barlow Condensed', Arial"; c.textAlign = "center"; c.textBaseline = "middle"; c.lineWidth = .5; c.strokeStyle = "rgba(45,48,54,.9)"; c.strokeText(n.texto, 0, 0); c.fillStyle = "#fff"; c.fillText(n.texto, 0, 0); c.restore(); });
  return cv;
}
const SINAIS = {
  cedencia(c) { c.beginPath(); c.moveTo(-8, -7); c.lineTo(8, -7); c.lineTo(0, 7); c.closePath(); c.fillStyle = "#fff"; c.fill(); c.lineWidth = 2.6; c.strokeStyle = "#C8201F"; c.lineJoin = "round"; c.stroke(); },
  proibido(c) { c.fillStyle = "#C8201F"; c.beginPath(); c.arc(0, 0, 8, 0, 7); c.fill(); c.fillStyle = "#fff"; c.fillRect(-5.5, -1.6, 11, 3.2); },
  rotunda(c) { c.fillStyle = "#1D56A8"; c.beginPath(); c.arc(0, 0, 7.5, 0, 7); c.fill(); c.strokeStyle = c.fillStyle = "#fff"; c.lineWidth = 1.5; for (let i = 0; i < 3; i++) { c.save(); c.rotate(i * 2 * Math.PI / 3); c.beginPath(); c.arc(0, 0, 4.2, -.2, 1.25, false); c.stroke(); c.translate(4.2 * Math.cos(-.2), 4.2 * Math.sin(-.2)); c.rotate(-.2); c.beginPath(); c.moveTo(-2, .4); c.lineTo(2, .4); c.lineTo(0, -2.7); c.fill(); c.restore(); } },
  passadeira(c) { c.fillStyle = "#1D56A8"; c.fillRect(-7, -7, 14, 14); c.fillStyle = "#fff"; c.beginPath(); c.moveTo(0, -5.5); c.lineTo(5.6, 4.8); c.lineTo(-5.6, 4.8); c.fill(); c.strokeStyle = "#1b1b1b"; c.lineWidth = 1.2; c.beginPath(); c.moveTo(0, -1); c.lineTo(0, 1.4); c.lineTo(-1.6, 4); c.moveTo(0, 1.4); c.lineTo(1.7, 4); c.stroke(); c.fillStyle = "#1b1b1b"; c.beginPath(); c.arc(0, -2, 1, 0, 7); c.fill(); },
  contornar(c) { c.fillStyle = "#1D56A8"; c.beginPath(); c.arc(0, 0, 7.5, 0, 7); c.fill(); c.strokeStyle = c.fillStyle = "#fff"; c.lineWidth = 2; c.beginPath(); c.moveTo(-3.6, -3.6); c.lineTo(2, 2); c.stroke(); c.beginPath(); c.moveTo(4.4, 4.4); c.lineTo(-.6, 3.2); c.lineTo(3.2, -.6); c.fill(); },
};
function carro(c, p, cor, op) {
  c.save(); c.translate(p.x, p.y); c.rotate(p.a); const ret = (x, y, w, h, r) => { c.beginPath(); c.roundRect ? c.roundRect(x, y, w, h, r) : c.rect(x, y, w, h); c.fill(); };
  c.fillStyle = "rgba(20,20,20,.28)"; ret(-2.3 + .25, -.98 - .25, 4.6, 1.96, .5); c.fillStyle = cor; ret(-2.3, -.98, 4.6, 1.96, .5);
  c.fillStyle = "rgba(10,12,15,.62)"; ret(.35, -.78, .95, 1.56, .2); c.fillStyle = "rgba(10,12,15,.45)"; ret(-1.75, -.74, .6, 1.48, .2);
  if (op.pisca) { c.fillStyle = COR.ambar; for (const x of [2.05, -2.05]) { c.beginPath(); c.arc(x, -.86, .42, 0, 7); c.fill(); } }
  if (op.trava) { c.fillStyle = "#ff3b2e"; c.fillRect(-2.42, -.85, .3, .55); c.fillRect(-2.42, .3, .3, .55); }
  c.restore();
}
function desenhar() {
  const cv = raiz && raiz.querySelector("#lc"); if (!cv || !S) return; const c = cv.getContext("2d"), rot = S.m.rot * Math.PI / 180, piscar = Math.floor(S.t * 3) % 2 === 0;
  if (cv.width !== LARG * DPR) { cv.width = LARG * DPR; cv.height = ALT * DPR; }
  c.setTransform(DPR, 0, 0, DPR, 0, 0); c.fillStyle = COR.chao; c.fillRect(0, 0, LARG, ALT);
  const ox = LARG / 2, oy = ALT * .5;
  c.translate(ox, oy); c.rotate(rot); c.translate(-S.cam.x * K, S.cam.y * K);
  c.imageSmoothingQuality = "high"; c.drawImage(camada, -MEIO * K, -MEIO * K, MEIO * 2 * K, MEIO * 2 * K); c.scale(K, -K);
  for (const o of S.carros) if (!o.eu) carro(c, o.pos, o.cor, { pisca: piscar && o.s > o.r.sAnterior + 2 && o.s < o.r.sFora, trava: o.v < .3 });
  carro(c, S.eu.pos, COR.tu, { pisca: S.pisca && piscar, trava: S.trava });
  if (S.peao) { const [a, b] = S.peao.inv ? S.peao.z.peao.slice().reverse() : S.peao.z.peao, l = S.peao.x.L, x = a[0] + (b[0] - a[0]) * S.peao.d / l, y = a[1] + (b[1] - a[1]) * S.peao.d / l; c.fillStyle = "rgba(20,20,20,.3)"; c.beginPath(); c.arc(x + .2, y - .2, .75, 0, 7); c.fill(); c.fillStyle = S.peao.cor; c.beginPath(); c.arc(x, y, .75, 0, 7); c.fill(); c.fillStyle = "#E8B98F"; c.beginPath(); c.arc(x, y, .4, 0, 7); c.fill(); }
  // sinais e a etiqueta do aluno, sempre direitos
  const ecra = (x, y) => { const px = (x - S.cam.x) * K, py = -(y - S.cam.y) * K; return [ox + px * Math.cos(rot) - py * Math.sin(rot), oy + px * Math.sin(rot) + py * Math.cos(rot)]; };
  c.setTransform(DPR, 0, 0, DPR, 0, 0);
  for (const s of L.manual.sinais) { const [x, y] = ecra(s.x, s.y); if (x < -20 || x > LARG + 20 || y < -20 || y > ALT + 20) continue; s.tipos.forEach((t, i) => { c.save(); c.translate(x, y + i * 15 - (s.tipos.length - 1) * 7.5); SINAIS[t](c); c.restore(); }); }
  const [ex, ey] = ecra(S.eu.pos.x, S.eu.pos.y); c.font = "700 12px 'Atkinson Hyperlegible', Arial"; c.textAlign = "center"; c.textBaseline = "middle"; c.fillStyle = "rgba(20,22,26,.8)"; const tx = ex + (S.fase === "chegar" ? 25 : 0), ty = ey + (S.fase === "chegar" ? 0 : 25); c.beginPath(); c.roundRect ? c.roundRect(tx - 12, ty - 9, 24, 18, 5) : c.rect(tx - 12, ty - 9, 24, 18); c.fill(); c.fillStyle = "#fff"; c.fillText("TU", tx, ty + .5);
  if (S.msg) { c.font = "700 15px 'Atkinson Hyperlegible', Arial"; const w = Math.min(LARG - 16, c.measureText(S.msg).width + 22); c.fillStyle = "rgba(20,22,26,.88)"; c.beginPath(); c.roundRect ? c.roundRect((LARG - w) / 2, 10, w, 32, 8) : c.rect((LARG - w) / 2, 10, w, 32); c.fill(); c.fillStyle = COR.tinta; c.fillText(S.msg, LARG / 2, 27, LARG - 32); }
  if (S.flash > 0) { c.globalAlpha = S.flash; c.strokeStyle = S.flashCor; c.lineWidth = 8; c.strokeRect(4, 4, LARG - 8, ALT - 8); c.globalAlpha = 1; }
  const v = raiz.querySelector("#lkmh"); if (v) v.textContent = Math.round(S.espera ? 0 : S.eu.v * 3.6) + " km/h";
}

/* ---------- comandos ---------- */
const $ = (id) => raiz && raiz.querySelector("#" + id);
function piscar() { if (!S || S.espera) return; S.pisca = !S.pisca; if (S.pisca && S.fase === "anel" && !S.passou && S.r.anterior) errar("cedo"); const b = $("lpis"); if (b) { b.classList.toggle("on", S.pisca); b.setAttribute("aria-pressed", String(S.pisca)); } }
function segurar(id, k) { const b = $(id), liga = (e) => { e.preventDefault(); if (S) S[k] = true; b.classList.add("on"); }, desliga = () => { if (S) S[k] = false; b.classList.remove("on"); }; b.addEventListener("pointerdown", liga); ["pointerup", "pointerleave", "pointercancel"].forEach((n) => b.addEventListener(n, desliga)); }
function tecla(e, baixo) {
  if (!S || S.espera || e.ctrlKey || e.metaKey || e.altKey) return; const m = { ArrowDown: ["trava", "ltra"], ArrowUp: ["gas", "lace"] }[e.key];
  if (m) { e.preventDefault(); S[m[0]] = baixo; const b = $(m[1]); if (b) b.classList.toggle("on", baixo); } else if (e.key === "ArrowRight") { e.preventDefault(); if (baixo && !e.repeat) piscar(); }
}
addEventListener("blur", () => { if (S) S.trava = S.gas = false; ["ltra", "lace"].forEach((i) => $(i) && $(i).classList.remove("on")); });
addEventListener("keydown", (e) => tecla(e, true)); addEventListener("keyup", (e) => tecla(e, false));

function montar(el, id, fim) {
  parar(); raiz = el; aoAcabar = fim || (() => {}); const M = window.CartaXPercursos[id]; L = preparar(window.CartaXLocais[id], M);
  raiz.innerHTML = '<div class="palco-jogo"><canvas id="lc" width="' + LARG + '" height="' + ALT + '" role="img" aria-label="' + M.nome + ', vista de cima"></canvas><a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener" style="position:absolute;left:8px;bottom:8px;font-size:12px;line-height:1.3;padding:3px 7px;border-radius:6px;background:rgba(245,243,238,.9);color:#1C1F26">© OpenStreetMap</a><span class="velocidade" id="lkmh">0 km/h</span>'
    + '<div class="tapa" id="lov"><div><h2>' + M.nome + '</h2><p>' + M.intro + '</p>' + M.missoes.map((m, i) => '<button class="bt pri" type="button" data-m="' + i + '">' + m.botao + '</button>').join("") + '</div></div></div>'
    + '<div class="comandos"><button type="button" class="cmd" id="lpis" aria-pressed="false" style="grid-column:1/-1">Pisca à direita ▶</button><button type="button" class="cmd trava" id="ltra">Travar</button><button type="button" class="cmd acel" id="lace">Acelerar</button></div>'
    + '<p class="nota teclas">No computador: seta → para o pisca, ↓ trava, ↑ acelera.</p>';
  raiz.querySelectorAll("[data-m]").forEach((b) => b.onclick = () => comecar(+b.dataset.m)); $("lpis").onclick = piscar; segurar("ltra", "trava"); segurar("lace", "gas");
  criar(M.missoes[0], 3); S.espera = true; S.msg = ""; camada = pintarMapa(S.m.rot * Math.PI / 180); S.cam = { x: L.cx, y: L.cy - 6 }; desenhar();
  if (document.fonts && document.fonts.load) document.fonts.load("700 20px 'Barlow Condensed'").then(() => { if (S && S.espera) { camada = pintarMapa(S.m.rot * Math.PI / 180); desenhar(); } }).catch(() => {});
}
function comecar(n, semente) {
  const m = L.manual.missoes[n]; $("lov").hidden = true; const b = $("lpis"); b.classList.remove("on"); b.setAttribute("aria-pressed", "false");
  if (S) cancelAnimationFrame(S.raf); criar(m, semente || 1 + Math.floor(Math.random() * 1e6)); camada = pintarMapa(m.rot * Math.PI / 180);
  let antes = performance.now(); const ciclo = (agora) => { if (!S || S.manual) return; const dt = Math.min(.05, (agora - antes) / 1000); antes = agora; passo(dt); if (!S) return; desenhar(); S.raf = requestAnimationFrame(ciclo); };
  desenhar(); S.raf = requestAnimationFrame(ciclo);
}
function parar() { if (S) cancelAnimationFrame(S.raf); S = null; }
window.CartaXLocal = { montar, comecar, parar, _: { estado: () => S, local: () => L, passo, desenhar, piscar, conflito, peaoNaFrente } };
})();
