/* CartaX · ecrãs do conteúdo: pedidos de correção, versão nova de uma pergunta e as revisões
   feitas na ficha sem login (por confirmar). Usa os ganchos de index.html e a migração 0006. */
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
      <div class="card" id="co-importadas-card" hidden>
        <h2>Revisões da ficha por confirmar</h2>
        <p class="muted small">Feitas na ficha sem login. Cada instrutor confirma as suas na ficha de revisão da app. Descarta as repetidas, as de teste ou as de quem não está na equipa.</p>
        <ul class="lista" id="co-importadas"></ul>
      </div>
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
  app.ECRAS.push("correcoes", "corrigir");

  const el = (tag, cls, texto) => { const e = document.createElement(tag); if (cls) e.className = cls; if (texto != null) e.textContent = texto; return e; };
  const botao = (texto, cls, f) => { const b = el("button", cls || "link", texto); b.type = "button"; b.addEventListener("click", f); return b; };
  const data = (t) => (t ? new Date(t).toLocaleDateString("pt-PT") : "");
  const eConteudo = (s) => !!(s && s.perfil && ["admin", "conteudo"].includes(s.perfil.papel_plataforma));

  // ---------- Início: botão na área da plataforma ----------
  app.noInicio.push((s) => {
    if (!eConteudo(s)) return;
    const pl = $("in-plataforma");
    if (pl.hidden || !pl.innerHTML) { pl.innerHTML = '<p><span class="selo equipa">Plataforma CartaX</span></p>'; pl.hidden = false; }
    const b = botao("Correções das perguntas", "bt sec", () => abrirCorrecoes()); b.id = "in-correcoes";
    pl.appendChild(b);
  });

  // ---------- Lista dos pedidos ----------
  async function abrirCorrecoes(msg) {
    $("co-erro").textContent = ""; $("co-ok").hidden = !msg; $("co-ok").textContent = msg || "";
    const box = $("co-lista"); box.innerHTML = "";
    app.mostrar("correcoes");
    const [r, im] = await Promise.all([dados().pedidosDeCorrecao(), dados().revisoesImportadasPorConfirmar()]);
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
    const lista = (im.revisoes || []);
    $("co-importadas-card").hidden = !lista.length;
    const ui = $("co-importadas"); ui.innerHTML = "";
    for (const x of lista) {
      const li = el("li"); const quem = el("div", "quem");
      quem.append(el("b", null, x.codigo + " · " + (x.decisao === "aprovada" ? "aprovada" : "pedido de correção")),
        el("span", "muted small", x.revisor_nome + " · " + data(x.feita_em) + (x.comentario ? " · «" + x.comentario + "»" : "") + (x.texto_igual ? "" : " · o texto mudou desde então")));
      li.append(quem, botao("Descartar", "link", async () => {
        const d = await dados().descartarRevisaoImportada(x.id);
        if (d.erro) { $("co-erro").textContent = d.erro; return; }
        await abrirCorrecoes();
      }));
      ui.append(li);
    }
  }
  $("f-corrigir-codigo").addEventListener("submit", (ev) => { ev.preventDefault(); if ($("cc-codigo").value.trim()) abrirCorrigir($("cc-codigo").value); });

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

  // ---------- Ficha de revisão: revisões feitas na ficha sem login ----------
  app.naFichaRevisao.push(async (ficha) => {
    const velho = $("rf-importadas"); if (velho) velho.remove();
    const r = await dados().revisoesPorConfirmar(ficha.versao);
    if (r.erro || !r.revisoes.length) return;
    const card = el("div", "card"); card.id = "rf-importadas";
    card.append(el("h3", null, "Revisões na ficha, por confirmar"),
      el("p", "muted small", "Feitas na ficha sem login. Se uma é tua, confirma-a: passa a contar como a tua revisão."));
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

  Object.assign(app.abrir, { correcoes: abrirCorrecoes });
})();
