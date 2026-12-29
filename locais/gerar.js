/* Tira de um ficheiro do OpenStreetMap (map.osm) a geometria de uma rotunda e do que está à volta, em metros.
     node locais/gerar.js <map.osm> <latitude> <longitude> <id> > locais/<id>.js
   O ficheiro map.osm não vai para o repositório. Os dados são © contribuidores do OpenStreetMap (ODbL 1.0):
   a página que os usa tem de mostrar o crédito. Nomes de lojas e telefones ficam de fora. */
const fs = require("fs");
const [, , ficheiro, lat, lon, id] = process.argv;
if (!id) { console.error("Uso: node locais/gerar.js <map.osm> <lat> <lon> <id>"); process.exit(1); }
const osm = fs.readFileSync(ficheiro, "utf8"), LAT = Number(lat), LON = Number(lon), RAIO = 115;
const attr = (s, k) => { const m = s.match(new RegExp("\\b" + k + '="([^"]*)"')); return m ? m[1] : null; };
const desc = (s) => s.replace(/&quot;/g, '"').replace(/&apos;/g, "'").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&amp;/g, "&");
const tags = (s) => { const o = {}; for (const m of (s || "").matchAll(/<tag k="([^"]*)" v="([^"]*)"\/>/g)) o[desc(m[1])] = desc(m[2]); return o; };
const nos = new Map(), vias = [];
for (const m of osm.matchAll(/<node\b([^>]*?)(\/>|>([\s\S]*?)<\/node>)/g)) {
  nos.set(attr(m[1], "id"), { x: (attr(m[1], "lon") - LON) * 111320 * Math.cos(LAT * Math.PI / 180), y: (attr(m[1], "lat") - LAT) * 110990, t: tags(m[3]) });
}
for (const m of osm.matchAll(/<way\b[^>]*>([\s\S]*?)<\/way>/g)) vias.push({ n: [...m[1].matchAll(/<nd ref="(\d+)"\/>/g)].map((x) => x[1]).filter((r) => nos.has(r)), t: tags(m[1]) });
const P = (n) => { const p = nos.get(n); return [Math.round(p.x * 10) / 10, Math.round(p.y * 10) / 10]; };
const perto = (v, r) => v.n.some((n) => Math.hypot(nos.get(n).x, nos.get(n).y) < r);
const corta = (ns) => { const o = []; for (const n of ns) { o.push(P(n)); if (Math.hypot(nos.get(n).x, nos.get(n).y) > RAIO) break; } return o; };

// Anel: junta os troços da rotunda mais próxima, na ordem em que se circula
const trocos = vias.filter((v) => v.t.junction === "roundabout" && perto(v, 40)); let anel = trocos.shift().n.slice();
while (anel[0] !== anel[anel.length - 1]) { const i = trocos.findIndex((v) => v.n[0] === anel[anel.length - 1]); if (i < 0) throw new Error("O anel não fecha."); anel = anel.concat(trocos.splice(i, 1)[0].n.slice(1)); }
anel.pop(); const noAnel = new Set(anel);
const ruas = vias.filter((v) => ["primary", "secondary", "tertiary", "residential", "unclassified"].includes(v.t.highway) && v.t.junction !== "roundabout" && perto(v, RAIO));
const ligacoes = [];
for (const v of ruas) {
  const ini = noAnel.has(v.n[0]), fim = noAnel.has(v.n[v.n.length - 1]); if (!ini && !fim) continue;
  if (v.t.oneway !== "yes") throw new Error("Ligação de dois sentidos: ainda não suportada.");
  const fora = ini ? v.n : v.n.slice().reverse(), ponta = fora[fora.length - 1];   // do anel para fora
  const seg = ruas.find((r) => r !== v && r.t.oneway !== "yes" && (r.n[0] === ponta || r.n[r.n.length - 1] === ponta));
  let resto = [], r = seg, p = ponta;
  while (r) { const ns = r.n[0] === p ? r.n : r.n.slice().reverse(); resto = resto.concat(ns.slice(1)); p = ns[ns.length - 1]; if (Math.hypot(nos.get(p).x, nos.get(p).y) > RAIO) break; const a = r; r = ruas.find((q) => q !== a && q.t.oneway !== "yes" && q.t.name === a.t.name && (q.n[0] === p || q.n[q.n.length - 1] === p)); }
  ligacoes.push({ rua: v.t.name, tipo: ini ? "saida" : "entrada", no: anel.indexOf(ini ? v.n[0] : v.n[v.n.length - 1]), pontos: corta(fora), seguimento: corta(resto) });
}
const usadas = new Set(ligacoes.map((l) => l.rua));
const poli = (f) => vias.filter((v) => f(v.t) && v.n[0] === v.n[v.n.length - 1] && perto(v, 95)).map((v) => v.n.map(P));
const dados = {
  id, centro: { lat: LAT, lon: LON }, credito: "© contribuidores do OpenStreetMap",
  anel: anel.map(P), ligacoes,
  ruas: ruas.filter((v) => !v.n.some((n) => noAnel.has(n))).map((v) => ({ rua: v.t.name || "", um: v.t.oneway === "yes", principal: usadas.has(v.t.name), pontos: v.n.map(P) })),
  edificios: poli((t) => t.building && t.building !== "no"),
  lotes: poli((t) => t.barrier === "wall" || t.barrier === "fence"),
  verdes: poli((t) => t.landuse === "grass" || t.natural === "grassland" || t.landuse === "allotments"),
  matas: poli((t) => t.natural === "wood"),
  arvores: [...nos.values()].filter((n) => n.t.natural === "tree" && Math.hypot(n.x, n.y) < RAIO).map((n) => [Math.round(n.x * 10) / 10, Math.round(n.y * 10) / 10]),
};
process.stdout.write("/* Gerado por locais/gerar.js. Dados © contribuidores do OpenStreetMap, sob a Open Database License (ODbL) 1.0:\n   https://www.openstreetmap.org/copyright · Coordenadas em metros a partir do centro (x para leste, y para norte). */\n"
  + "(window.CartaXLocais = window.CartaXLocais || {})[" + JSON.stringify(id) + "] = " + JSON.stringify(dados) + ";\n");
