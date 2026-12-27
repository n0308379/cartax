/* CartaX · ecrãs do conteúdo: todas as revisões e os links para rever sem conta (0009), pedidos
   de correção e versão nova de uma pergunta (0006). Usa os ganchos de index.html. */
(function () {
  "use strict";
  const app = window.CartaXApp;
  const { $ } = app;
  const dados = () => app.dados();

  const html = `
    <!-- Pedidos de correção -->
    <section class="ecra" id="ecra-correcoes" hidden>
      <div class="linha"><h1>Correções</h1><button class="link" data-ir="inicio">Voltar</button></div>
      <p class="muted">Quando um instrutor pede uma correção, escreve aqui a versão nova da pergunta. Ela volta à revisão; quem a escreveu não a pode aprovar.</p>
      <form id="f-corrigir-codigo" class="card linha" novalidate>
        <label for="cc-codigo" class="muted small">Corrigir outra pergunta</label>
        <input id="cc-codigo" type="text" placeholder="ex.: 3.1" maxlength="8" autocomplete="off" style="max-width:8em">
        <button class="bt sec" type="submit" style="width:auto">Abrir</button>
      </form>
      <p class="erro" id="co-erro" role="alert"></p>
      <p class="aviso aviso-ok" id="co-ok" hidden></p>
      <div id="co-lista" class="grupo"></div>
    </section>

    <!-- Todas as revisões e links pessoais -->
    <section class="ecra" id="ecra-revisoes" hidden>
      <div class="linha"><h1>Revisões</h1><button class="link" data-ir="inicio">Voltar</button></div>
      <p class="muted" id="rs-resumo"></p>
      <p class="erro" id="rs-erro" role="alert"></p>
      <form id="f-link-revisao" class="card" novalidate>
        <h2>Link para rever sem conta</h2>
        <p class="muted small">Para um instrutor que ainda não tem conta. O link é pessoal: as revisões ficam com o nome dele, por confirmar. Só publicam quando ele as confirmar na app, com a licença confirmada pela escola.</p>
        <div class="campo"><label for="lr-nome">Nome do instrutor</label><input id="lr-nome" type="text" autocomplete="off" maxlength="80"></div>
        <div class="campo"><label for="lr-escola">Escola <span class="muted small">(opcional)</span></label><input id="lr-escola" type="text" autocomplete="off" maxlength="120"></div>
        <div class="campo"><label for="lr-perguntas">Perguntas <span class="muted small">(vazio: todas)</span></label><input id="lr-perguntas" type="text" autocomplete="off" placeholder="ex.: 3.1, 1.1, 2.4"></div>
        <div class="campo"><label for="lr-dias">Válido durante</label>
          <select id="lr-dias"><option value="30">30 dias</option><option value="90">90 dias</option><option value="180">180 dias</option></select></div>
        <p class="erro" id="lr-erro" role="alert"></p>
        <button class="bt pri" type="submit">Criar o link</button>
        <div id="lr-resultado"></div>
      </form>
      <div class="card" id="rs-links-card" hidden><h2>Links ativos</h2><ul class="lista" id="rs-links"></ul></div>
      <div class="linha"><h2>Todas as revisões</h2><button class="link" id="rs-csv" type="button">Descarregar em CSV</button></div>
      <div class="filtros" role="group" aria-label="Mostrar">
        <button class="filtro" type="button" data-frev="todas" aria-pressed="true">Todas</button>
        <button class="filtro" type="button" data-frev="aprovadas" aria-pressed="false">Aprovações</button>
        <button class="filtro" type="button" data-frev="pedidos" aria-pressed="false">Pedidos de correção</button>
        <button class="filtro" type="button" data-frev="porConfirmar" aria-pressed="false">Por confirmar</button>
      </div>
      <div id="rs-lista" class="grupo"></div>
    </section>

    <!-- Versão nova de uma pergunta -->
    <section class="ecra" id="ecra-corrigir" hidden>
      <div class="linha"><button class="link" id="cr-voltar">← Correções</button></div>
      <div><p class="label" id="cr-cab"></p><h1 id="cr-titulo">Versão nova</h1></div>
      <div class="card" id="cr-pedidos-card" hidden><h2>O que pediram</h2><ul class="lista" id="cr-pedidos"></ul></div>
      <form id="f-corrigir" class="grupo" novalidate>
        <div class="card">
          <div class="campo"><label for="cr-enunciado">Enunciado</label><textarea id="cr-enunciado" rows="3"></textarea></div>
          <h3>Respostas</h3>
          <p class="muted small">Assinala a certa. Cada errada tem a sua ajuda: o que o aluno lê se a escolher.</p>
          <div id="cr-opcoes" class="grupo"></div>
          <button type="button" class="link" id="cr-mais">+ Acrescentar uma resposta</button>
        </div>
        <div class="card">
          <div class="campo"><label for="cr-regra">Explicação (a regra)</label><textarea id="cr-regra" rows="3"></textarea></div>
          <div class="campo"><label for="cr-exemplo">Exemplo</label><textarea id="cr-exemplo" rows="2"></textarea></div>
          <div class="campo"><label for="cr-artigo">Base legal</label><input id="cr-artigo" type="text" autocomplete="off"></div>
        </div>
        <div class="card" id="cr-cena-card" hidden>
          <h3>Cena</h3>
          <div class="cena-pratica" id="cr-desenho"></div>
          <details><summary class="muted small">Descrição da cena para o desenhador (avançado)</summary>
            <textarea id="cr-cena" rows="10" spellcheck="false" style="font-family:ui-monospace,monospace;font-size:13px"></textarea>
            <p class="erro" id="cr-cena-erro"></p>
          </details>
        </div>
        <div class="card" id="cr-foto-card" hidden>
          <div class="campo"><label for="cr-prompt">Fotografia: descrição para gerar a imagem</label><textarea id="cr-prompt" rows="3"></textarea></div>
        </div>
        <p class="erro" id="cr-erro" role="alert"></p>
        <button class="bt pri" type="submit">Enviar a versão nova para revisão</button>
      </form>
    </section>`;
  document.querySelector("main").insertAdjacentHTML("beforeend", html);
  app.ECRAS.push("correcoes", "corrigir", "revisoes");

  const el = (tag, cls, texto) => { const e = document.createElement(tag); if (cls) e.className = cls; if (texto != null) e.textContent = texto; return e; };
  const botao = (texto, cls, f) => { const b = el("button", cls || "link", texto); b.type = "button"; b.addEventListener("click", f); return b; };
  const data = (t) => (t ? new Date(t).toLocaleDateString("pt-PT") : "");
  const eConteudo = (s) => !!(s && s.perfil && ["admin", "conteudo"].includes(s.perfil.papel_plataforma));

  // ---------- Início: botão na área da plataforma ----------
  app.noInicio.push((s) => {
    if (!eConteudo(s)) return;
    const pl = $("in-plataforma");
    if (pl.hidden || !pl.innerHTML) { pl.innerHTML = '<p><span class="selo equipa">Plataforma CartaX</span></p>'; pl.hidden = false; }
    const rv = botao("Revisões das perguntas", "bt sec", () => abrirRevisoes()); rv.id = "in-revisoes";
    const b = botao("Correções das perguntas", "bt sec", () => abrirCorrecoes()); b.id = "in-correcoes";
    pl.append(rv, b);
  });

  // ---------- Lista dos pedidos ----------
  async function abrirCorrecoes(msg) {
    $("co-erro").textContent = ""; $("co-ok").hidden = !msg; $("co-ok").textContent = msg || "";
    const box = $("co-lista"); box.innerHTML = "";
    app.mostrar("correcoes");
    const r = await dados().pedidosDeCorrecao();
    if (r.erro) { $("co-erro").textContent = r.erro; return; }
    if (!r.pedidos.length) box.append(el("p", "muted", "Não há pedidos de correção por tratar."));
    for (const p of r.pedidos) {
      const c = el("div", "card");
      c.append(el("p", "label", "Pergunta " + p.codigo + " · " + p.tema + " · versão " + p.numero), el("p", null, p.enunciado));
      const ul = el("ul", "lista");
      for (const x of p.pedidos || []) { const li = el("li", null, (x.revisor || "Instrutor") + " · " + data(x.criado_em) + " · «" + (x.comentario || "") + "»"); li.style.display = "block"; ul.append(li); }
      c.append(ul, botao("Escrever a versão nova", "bt sec", () => abrirCorrigir(p.codigo)));
      box.append(c);
    }
  }
  $("f-corrigir-codigo").addEventListener("submit", (ev) => { ev.preventDefault(); if ($("cc-codigo").value.trim()) abrirCorrigir($("cc-codigo").value); });

  // ---------- Todas as revisões ----------
  const ORIGEM = { conta: "com conta", link: "por link", folha: "folha antiga" };
  const ESTADO = { valida: "", por_confirmar: "por confirmar", ultrapassada: "texto já mudou" };
  const FILTROS = { todas: () => true, aprovadas: (x) => x.decisao === "aprovada", pedidos: (x) => x.decisao === "alteracao", porConfirmar: (x) => x.estado === "por_confirmar" };
  let revisoes = [], filtro = "todas", mostradas = 50;
  const enderecoFicha = (token) => new URL("../cenas/ficha.html", location.href).href.split(/[?#]/)[0] + "?" + (/[?&]modo=local/.test(location.search) ? "modo=local&" : "") + "r=" + token;
  const mensagemRevisao = (nome, link, quantas, dias) => "Olá, " + nome + ". Aqui está o teu link para rever " + (quantas === 1 ? "uma pergunta" : quantas ? quantas + " perguntas" : "as perguntas") + " da CartaX: " + link
    + "\n\nNão precisas de criar conta. Em cada pergunta, escolhe Aprovar ou Pedir correção. O link é pessoal e vale " + dias + " dias.";

  async function abrirRevisoes() {
    $("lr-erro").textContent = ""; $("lr-resultado").innerHTML = ""; filtro = "todas";
    app.mostrar("revisoes");
    await pintarRevisoes();
  }
  async function pintarRevisoes() {
    $("rs-erro").textContent = "";
    const [t, l, s] = await Promise.all([dados().todasAsRevisoes(), dados().linksDeRevisao(), dados().resumoDaRevisao()]);
    const erro = t.erro || l.erro || s.erro;
    if (erro) { $("rs-erro").textContent = erro; return; }
    const k = s.resumo;
    $("rs-resumo").textContent = k.total + " perguntas: " + k.publicadas + (k.publicadas === 1 ? " publicada, " : " publicadas, ") + k.aprovadas_por_confirmar + (k.aprovadas_por_confirmar === 1 ? " aprovada" : " aprovadas") + " por confirmar e " + k.a_corrigir + " com correção pedida.";
    $("rs-links-card").hidden = !l.links.length;
    const ul = $("rs-links"); ul.innerHTML = "";
    for (const x of l.links) {
      const li = el("li"), quem = el("div", "quem");
      quem.append(el("b", null, x.revisor_nome + (x.escola_nome ? " · " + x.escola_nome : "")),
        el("span", "muted small", x.feitas + " de " + x.total + " feitas · vale até " + data(x.expira_em) + (x.usado_em ? " · última a " + data(x.usado_em) : " · ainda não usado")));
      li.append(quem, app.duasVezes(botao("Anular", "link", () => {}), "Clica de novo para anular", async () => {
        const r = await dados().anularLinkRevisao(x.link);
        if (r.erro) { $("rs-erro").textContent = r.erro; return; }
        await pintarRevisoes();
      }));
      ul.append(li);
    }
    revisoes = t.revisoes; mostradas = 50; pintarLista();
  }
  function pintarLista() {
    document.querySelectorAll("[data-frev]").forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.frev === filtro)));
    const box = $("rs-lista"), vs = revisoes.filter(FILTROS[filtro]); box.innerHTML = "";
    $("rs-csv").hidden = !revisoes.length;
    if (!vs.length) { box.append(el("p", "muted", revisoes.length ? "Nenhuma revisão neste filtro." : "Ainda não há revisões.")); return; }
    for (const x of vs.slice(0, mostradas)) {
      const c = el("div", "card"), chips = el("div", "chips");
      chips.append(el("span", "chip " + (x.decisao === "aprovada" ? "ok" : "cor"), x.decisao === "aprovada" ? "Aprovada" : "Correção pedida"), el("span", "chip", ORIGEM[x.origem]));
      if (ESTADO[x.estado]) chips.append(el("span", "chip", ESTADO[x.estado]));
      c.append(el("p", "label", "Pergunta " + x.codigo + (x.numero ? " · versão " + x.numero : "") + " · " + data(x.quando)),
        el("p", null, (x.revisor || "Instrutor") + (x.escola ? " · " + x.escola : "") + (x.comentario ? ": «" + x.comentario + "»" : "")), chips);
      const acoes = el("div", "linha");
      if (x.decisao === "alteracao" && x.estado !== "ultrapassada") acoes.append(botao("Escrever a versão nova", "link", () => abrirCorrigir(x.codigo)));
      if (x.estado === "por_confirmar") acoes.append(app.duasVezes(botao("Descartar", "link", () => {}), "Clica de novo para descartar", async () => {
        const r = await dados().descartarRevisaoImportada(x.importada);
        if (r.erro) { $("rs-erro").textContent = r.erro; return; }
        await pintarRevisoes();
      }));
      if (acoes.children.length) c.append(acoes);
      box.append(c);
    }
    if (vs.length > mostradas) box.append(botao("Mostrar mais (" + (vs.length - mostradas) + ")", "bt sec", () => { mostradas += 50; pintarLista(); }));
  }
  document.querySelectorAll("[data-frev]").forEach((b) => b.addEventListener("click", () => { filtro = b.dataset.frev; mostradas = 50; pintarLista(); }));

  $("f-link-revisao").addEventListener("submit", (ev) => { ev.preventDefault(); app.aEnviar(ev.target, async () => {
    $("lr-erro").textContent = ""; $("lr-resultado").innerHTML = "";
    const nome = $("lr-nome").value.trim(), dias = Number($("lr-dias").value);
    const perguntas = [...new Set($("lr-perguntas").value.split(/[\s,;]+/).filter(Boolean))];
    const r = await dados().criarLinkRevisao({ revisor: nome, escola: $("lr-escola").value.trim(), perguntas, dias });
    if (r.erro) { $("lr-erro").textContent = r.erro; return; }
    const link = enderecoFicha(r.token);
    $("lr-resultado").append(el("p", "aviso aviso-ok", "Link criado para " + nome + ". Copia-o agora: é a única vez que aparece."), app.blocoPartilha(link, mensagemRevisao(nome, link, perguntas.length, dias)));
    for (const id of ["lr-nome", "lr-perguntas"]) $(id).value = "";
    await pintarRevisoes();
  }); });

  // CSV para o Excel em português: ponto e vírgula e BOM. Um texto que comece por =, +, - ou @ leva um apóstrofo, para o Excel não o ler como fórmula.
  const celula = (v) => { let t = v == null ? "" : String(v); if (/^[=+\-@\t\r]/.test(t)) t = "'" + t; return '"' + t.replace(/"/g, '""') + '"'; };
  $("rs-csv").addEventListener("click", () => {
    const linhas = [["Data", "Pergunta", "Tema", "Versão", "Decisão", "Comentário", "Revisor", "Escola", "Origem", "Estado"]]
      .concat(revisoes.filter(FILTROS[filtro]).map((x) => [new Date(x.quando).toLocaleString("pt-PT"), x.codigo, x.tema, x.numero, x.decisao === "aprovada" ? "Aprovada" : "Correção pedida", x.comentario,
        x.revisor, x.escola, ORIGEM[x.origem], ESTADO[x.estado] || "válida"]));
    const a = document.createElement("a");
    a.href = URL.createObjectURL(new Blob(["\ufeff" + linhas.map((l) => l.map(celula).join(";")).join("\r\n")], { type: "text/csv;charset=utf-8" }));
    a.download = "cartax-revisoes-" + new Date().toISOString().slice(0, 10) + ".csv";
    document.body.appendChild(a); a.click(); a.remove();
    setTimeout(() => URL.revokeObjectURL(a.href), 1000);
  });

  // ---------- Editor da versão nova ----------
  let atual = null;
  function linhaOpcao(o, i) {
    const box = el("div", "partilha"); box.dataset.opcao = "";
    const cab = el("div", "linha");
    const lab = el("label", "check"); lab.style.gridTemplateColumns = "24px auto";
    const r = el("input"); r.type = "radio"; r.name = "cr-certa"; r.checked = !!o.correta;
    lab.append(r, el("span", null, "Certa"));
    cab.append(el("b", null, "Resposta " + "ABCD"[i]), lab);
    const texto = el("textarea"); texto.rows = 2; texto.value = o.texto || ""; texto.dataset.campo = "texto"; texto.setAttribute("aria-label", "Texto da resposta " + "ABCD"[i]);
    const ajuda = el("textarea"); ajuda.rows = 2; ajuda.value = o.explicacao || ""; ajuda.dataset.campo = "ajuda"; ajuda.placeholder = "Ajuda, se o aluno escolher esta";
    ajuda.setAttribute("aria-label", "Ajuda da resposta " + "ABCD"[i]);
    const tirar = botao("Tirar esta resposta", "link", () => { if ($("cr-opcoes").children.length > 2) { box.remove(); renumerar(); } });
    const blocoAjuda = el("div", "grupo"); blocoAjuda.dataset.bloco = "ajuda";
    blocoAjuda.append(el("span", "muted small", "Ajuda, se o aluno escolher esta"), ajuda);
    const mostrarAjuda = () => { blocoAjuda.hidden = r.checked; };
    r.addEventListener("change", () => $("cr-opcoes").querySelectorAll("[data-opcao]").forEach((b) => { b.querySelector("[data-bloco=ajuda]").hidden = b.querySelector("input[type=radio]").checked; }));
    mostrarAjuda();
    box.append(cab, texto, blocoAjuda, tirar);
    return box;
  }
  function renumerar() {
    [...$("cr-opcoes").children].forEach((b, i) => { b.querySelector("b").textContent = "Resposta " + "ABCD"[i]; });
    $("cr-mais").hidden = $("cr-opcoes").children.length >= 4;
  }
  $("cr-mais").addEventListener("click", () => { $("cr-opcoes").append(linhaOpcao({}, $("cr-opcoes").children.length)); renumerar(); });

  function desenhar() {
    $("cr-cena-erro").textContent = "";
    try {
      const d = JSON.parse($("cr-cena").value);
      $("cr-desenho").innerHTML = window.CartaXCenas ? window.CartaXCenas.desenhar(d, { semente: 1 }).svg : "";
      return d;
    } catch (e) { $("cr-cena-erro").textContent = "A descrição não é válida: " + e.message; return undefined; }
  }
  $("cr-cena").addEventListener("input", () => desenhar());

  async function abrirCorrigir(codigo) {
    $("co-erro").textContent = "";
    const r = await dados().perguntaParaCorrigir(codigo);
    if (r.erro) { $("co-erro").textContent = r.erro; return app.mostrar("correcoes"); }
    atual = r.pergunta;
    $("cr-cab").textContent = "Pergunta " + atual.codigo + " · " + atual.tema;
    $("cr-titulo").textContent = "Versão " + (atual.numero + 1) + (atual.publicada ? " (a publicada continua até esta ser aprovada)" : "");
    $("cr-erro").textContent = "";
    $("cr-pedidos-card").hidden = !atual.pedidos.length;
    const ul = $("cr-pedidos"); ul.innerHTML = "";
    for (const x of atual.pedidos) { const li = el("li", null, (x.revisor || "Instrutor") + " · «" + (x.comentario || "") + "»"); li.style.display = "block"; ul.append(li); }
    $("cr-enunciado").value = atual.enunciado || "";
    $("cr-regra").value = atual.regra || ""; $("cr-exemplo").value = atual.exemplo || ""; $("cr-artigo").value = atual.artigo || "";
    $("cr-opcoes").innerHTML = "";
    (atual.opcoes || []).forEach((o, i) => $("cr-opcoes").append(linhaOpcao(o, i)));
    renumerar();
    const cena = atual.cena;
    $("cr-cena-card").hidden = !(cena && cena.tipo === "ilustracao");
    $("cr-foto-card").hidden = !(cena && cena.tipo === "fotografia");
    if (cena && cena.tipo === "ilustracao") { $("cr-cena").value = JSON.stringify(cena.descricao, null, 2); desenhar(); }
    if (cena && cena.tipo === "fotografia") $("cr-prompt").value = cena.prompt || "";
    app.mostrar("corrigir");
  }
  $("cr-voltar").addEventListener("click", () => abrirCorrecoes());

  $("f-corrigir").addEventListener("submit", (ev) => { ev.preventDefault(); app.aEnviar(ev.target, async () => {
    $("cr-erro").textContent = "";
    const opcoes = [...$("cr-opcoes").children].map((b) => ({
      texto: b.querySelector("[data-campo=texto]").value.trim(),
      correta: b.querySelector("input[type=radio]").checked,
      explicacao: b.querySelector("[data-campo=ajuda]").value.trim() || null,
    }));
    const d = { enunciado: $("cr-enunciado").value, regra: $("cr-regra").value, exemplo: $("cr-exemplo").value, artigo: $("cr-artigo").value, opcoes };
    if (atual.cena && atual.cena.tipo === "ilustracao") {
      const descricao = desenhar();
      if (descricao === undefined) { $("cr-erro").textContent = "Corrige a descrição da cena (ou repõe a anterior)."; return; }
      if (JSON.stringify(descricao) !== JSON.stringify(atual.cena.descricao)) d.cena = { descricao };
    }
    if (atual.cena && atual.cena.tipo === "fotografia" && $("cr-prompt").value.trim() !== (atual.cena.prompt || "")) d.cena = { prompt: $("cr-prompt").value.trim() };
    const r = await dados().corrigirPergunta(atual.versao, d);
    if (r.erro) { $("cr-erro").textContent = r.erro; return; }
    await abrirCorrecoes("Versão " + (atual.numero + 1) + " da pergunta " + atual.codigo + " enviada para revisão.");
  }); });

  // ---------- Ficha de revisão: revisões feitas sem conta ----------
  app.naFichaRevisao.push(async (ficha) => {
    const velho = $("rf-importadas"); if (velho) velho.remove();
    const r = await dados().revisoesPorConfirmar(ficha.versao);
    if (r.erro || !r.revisoes.length) return;
    const card = el("div", "card"); card.id = "rf-importadas";
    card.append(el("h3", null, "Revisões sem conta, por confirmar"),
      el("p", "muted small", "Feitas com um link de revisão, sem login. Se uma é tua, confirma-a: passa a contar como a tua revisão."));
    const ul = el("ul", "lista");
    for (const x of r.revisoes) {
      const li = el("li"); const quem = el("div", "quem");
      quem.append(el("b", null, x.revisor_nome + " · " + (x.decisao === "aprovada" ? "aprovou" : "pediu correção")),
        el("span", "muted small", data(x.feita_em) + (x.comentario ? " · «" + x.comentario + "»" : "")));
      if (x.confirmavel) {
        li.append(quem, botao("É minha: confirmar", "link", async (ev) => {
          ev.target.disabled = true;
          const c = await dados().confirmarRevisaoImportada(x.id);
          if (c.erro) { quem.append(el("span", "erro", c.erro)); ev.target.disabled = false; return; }
          app.recarregarFicha();
        }));
      } else {
        quem.append(el("span", "muted small", "O texto mudou desde esta revisão: revê a pergunta de novo."));
        li.append(quem);
      }
      ul.append(li);
    }
    card.append(ul);
    $("rf-decidir").before(card);
  });

  Object.assign(app.abrir, { correcoes: abrirCorrecoes, revisoes: abrirRevisoes });
})();
