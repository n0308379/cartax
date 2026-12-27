/* CartaX · ecrãs da escola: entrar com o código, aceitar o convite da equipa, códigos para os
   alunos, equipa, lista e ficha dos alunos, e as escolas da plataforma.
   Usa os ganchos de index.html (window.CartaXApp) e as funções da camada de dados (0005). */
(function () {
  "use strict";
  const app = window.CartaXApp;
  const { $, D } = app;
  const dados = () => app.dados();

  const NOMES = { admin: "Administrador", secretaria: "Secretaria", instrutor: "Instrutor", revisor: "Revisor" };
  const PENDENTE = "cartax.pendente";

  // ---------- Ecrãs ----------
  const html = `
    <!-- Entrar numa escola com o código -->
    <section class="ecra" id="ecra-codigo" hidden>
      <div class="linha"><h1>Entrar na tua escola</h1><button class="link" data-ir="inicio">Voltar</button></div>
      <form id="f-codigo" class="card" novalidate>
        <div class="campo"><label for="cd-codigo">Código da escola</label>
          <input id="cd-codigo" type="text" autocomplete="off" autocapitalize="characters" spellcheck="false" maxlength="12" placeholder="ABCD-2345"></div>
        <p class="erro" id="cd-erro" role="alert"></p>
        <button class="bt sec" type="submit" id="cd-ver">Continuar</button>
      </form>
      <div class="card" id="cd-escola" hidden>
        <p class="label">A tua escola</p>
        <h2 id="cd-nome"></h2>
        <p>Com a escola, tens a CartaX completa, sem limites e sem publicidade. A escola acompanha o teu progresso a partir de hoje.</p>
        <label class="check"><input type="checkbox" id="cd-partilha"><span>A escola também pode ver o que já fiz antes de hoje. <span class="muted small">Podes mudar isto quando quiseres, na tua conta.</span></span></label>
        <p class="erro" id="cd-erro2" role="alert"></p>
        <button class="bt pri" id="cd-entrar">Entrar na escola</button>
      </div>
    </section>

    <!-- Aceitar o convite da equipa -->
    <section class="ecra" id="ecra-convite" hidden>
      <div class="linha"><h1>Convite da escola</h1><button class="link" data-ir="inicio">Agora não</button></div>
      <div class="card">
        <p id="cv-texto"></p>
        <p class="muted small" id="cv-email"></p>
        <p class="aviso" id="cv-aviso" hidden></p>
        <p class="erro" id="cv-erro" role="alert"></p>
        <button class="bt pri" id="cv-aceitar" hidden>Aceitar o convite</button>
        <button class="bt sec" id="cv-sair" data-acao="sair" hidden>Sair desta conta</button>
      </div>
      <p class="muted small">Na equipa de uma escola, a CartaX pede sempre a verificação em dois passos, com uma app autenticadora no telemóvel (grátis).</p>
    </section>

    <!-- Códigos para os alunos -->
    <section class="ecra" id="ecra-codigos" hidden>
      <div class="linha"><h1>Códigos para alunos</h1><button class="link" data-ir="inicio">Voltar</button></div>
      <p class="muted">Cada aluno cria a sua conta e entra na escola com o código ou o link. Envia-o por email, WhatsApp ou como preferires. O mesmo código serve a vários alunos.</p>
      <form id="f-novo-codigo" class="card" novalidate>
        <div class="campo"><label for="nc-dias">Válido durante</label>
          <select id="nc-dias"><option value="30">30 dias</option><option value="90">90 dias</option><option value="180">180 dias</option></select></div>
        <p class="erro" id="nc-erro" role="alert"></p>
        <button class="bt pri" type="submit">Criar código</button>
      </form>
      <div id="cs-lista" class="grupo"></div>
    </section>

    <!-- Equipa -->
    <section class="ecra" id="ecra-equipa" hidden>
      <div class="linha"><h1>Equipa</h1><button class="link" data-ir="inicio">Voltar</button></div>
      <p class="erro" id="eq-erro" role="alert"></p>
      <div class="card"><h2>Na equipa</h2><ul class="lista" id="eq-membros"></ul></div>
      <form id="f-convidar" class="card" novalidate>
        <h2>Convidar para a equipa</h2>
        <p class="muted small">Cada pessoa usa o seu próprio email. O link só serve a quem tiver esse email e vale 7 dias.</p>
        <div class="campo"><label for="cq-email">Email</label><input id="cq-email" type="email" autocomplete="off"></div>
        <div class="campo"><label for="cq-perfil">Papel</label>
          <select id="cq-perfil"><option value="instrutor">Instrutor</option><option value="secretaria">Secretaria</option><option value="revisor">Revisor</option><option value="admin">Administrador</option></select></div>
        <p class="erro" id="cq-erro" role="alert"></p>
        <button class="bt pri" type="submit">Criar o convite</button>
        <div id="cq-resultado"></div>
      </form>
      <div class="card" id="eq-convites-card" hidden><h2>Convites por aceitar</h2><ul class="lista" id="eq-convites"></ul></div>
    </section>

    <!-- Alunos -->
    <section class="ecra" id="ecra-alunos" hidden>
      <div class="linha"><h1>Alunos</h1><button class="link" data-ir="inicio">Voltar</button></div>
      <p class="muted" id="al-resumo"></p>
      <p class="erro" id="al-erro" role="alert"></p>
      <div id="al-lista" class="temas"></div>
    </section>

    <!-- Ficha do aluno -->
    <section class="ecra" id="ecra-ficha" hidden>
      <div class="linha"><button class="link" id="fa-voltar">← Alunos</button></div>
      <div><p class="label">Ficha do aluno</p><h1 id="fa-nome"></h1><p class="muted small" id="fa-desde"></p></div>
      <p class="erro" id="fa-erro" role="alert"></p>
      <div class="card" id="fa-instrutor-card">
        <div class="campo"><label for="fa-instrutor">Instrutor responsável</label><select id="fa-instrutor"></select></div>
        <p class="muted small">O instrutor responsável vê o progresso deste aluno. O administrador vê o de todos.</p>
      </div>
      <p id="fa-instrutor-texto" class="muted small"></p>
      <div class="card"><h2>Progresso por tema</h2><div id="fa-temas" class="temas"></div></div>
      <div class="card"><h2>Para rever</h2><p class="muted small">Perguntas cuja última resposta foi errada.</p><ul class="lista" id="fa-rever"></ul></div>
      <div class="card"><h2>Últimas sessões</h2><ul class="lista" id="fa-sessoes"></ul></div>
      <div class="card"><h2>Simulador e missões</h2><ul class="lista" id="fa-treino"></ul></div>
      <p class="aviso">Esta consulta ficou registada. O aluno pode ver, na conta dele, quem consultou o seu progresso e quando.</p>
    </section>

    <!-- Plataforma: escolas -->
    <section class="ecra" id="ecra-escolas" hidden>
      <div class="linha"><h1>Escolas</h1><button class="link" data-ir="inicio">Voltar</button></div>
      <p class="muted">Antes de criar uma escola, confirma a certidão permanente e o alvará. A escola fica ativa logo; o administrador entra pelo link.</p>
      <form id="f-escola" class="card" novalidate>
        <h2>Nova escola</h2>
        <div class="campo"><label for="ne-nome">Nome</label><input id="ne-nome" type="text" autocomplete="off"></div>
        <div class="campo"><label for="ne-nipc">NIPC</label><input id="ne-nipc" type="text" inputmode="numeric" maxlength="9" autocomplete="off"></div>
        <div class="campo"><label for="ne-email">Email do administrador da escola</label><input id="ne-email" type="email" autocomplete="off"></div>
        <p class="erro" id="ne-erro" role="alert"></p>
        <button class="bt pri" type="submit">Criar a escola</button>
        <div id="ne-resultado"></div>
      </form>
      <p class="erro" id="es-erro" role="alert"></p>
      <div id="es-lista" class="grupo"></div>
    </section>`;
  document.querySelector("main").insertAdjacentHTML("beforeend", html);
  app.ECRAS.push("codigo", "convite", "codigos", "equipa", "alunos", "ficha", "escolas");

  const css = document.createElement("style");
  css.textContent = `
    .partilha{display:grid;gap:8px;background:var(--asphalt);border-radius:10px;padding:12px}
    .partilha input{font-size:14px}
    .partilha .linha{gap:8px;flex-wrap:wrap;justify-content:flex-start}
    .cod-grande{font-family:var(--display);font-weight:800;font-size:28px;letter-spacing:.12em}
    .lista li .acoes{display:flex;gap:10px;flex-wrap:wrap;justify-content:flex-end}
    .lista li .quem{display:grid;gap:2px;min-width:0}
    .lista li .quem span{overflow-wrap:anywhere}
    .pendente{background:var(--asphalt-2);border-radius:10px;padding:10px 12px;font-size:15px}`;
  document.head.appendChild(css);

  // ---------- Auxiliares ----------
  const data = (t) => (t ? new Date(t).toLocaleDateString("pt-PT") : "");
  const haQuanto = (t) => {
    if (!t) return "sem atividade";
    const dias = Math.floor((Date.now() - new Date(t).getTime()) / 864e5);
    return dias <= 0 ? "hoje" : dias === 1 ? "ontem" : "há " + dias + " dias";
  };
  const codigoBonito = (c) => c.slice(0, 4) + "-" + c.slice(4);
  const enderecoApp = () => location.origin + location.pathname.replace(/index\.html$/, "");
  const el = (tag, cls, texto) => { const e = document.createElement(tag); if (cls) e.className = cls; if (texto != null) e.textContent = texto; return e; };
  const botao = (texto, cls, f) => { const b = el("button", cls || "link", texto); b.type = "button"; b.addEventListener("click", f); return b; };

  // A escola da equipa: a primeira em que a pessoa é administradora, senão a primeira.
  const papelNaEscola = (s) => (s.papeis || []).find((p) => p.perfil === "admin") || (s.papeis || [])[0] || null;
  const eAdminPlataforma = (s) => !!(s.perfil && s.perfil.papel_plataforma === "admin");

  async function copiar(texto, b) {
    let ok = false;
    try { await navigator.clipboard.writeText(texto); ok = true; } catch (e) { /* sem acesso à área de transferência */ }
    const antes = b.textContent;
    b.textContent = ok ? "Copiado" : "Seleciona e copia o texto";
    setTimeout(() => { b.textContent = antes; }, 2000);
  }

  // Bloco com o link e a mensagem pronta a enviar, e os botões para copiar ou partilhar.
  function blocoPartilha(link, mensagem) {
    const box = el("div", "partilha");
    const inp = el("input"); inp.type = "text"; inp.readOnly = true; inp.value = link;
    inp.addEventListener("focus", () => inp.select());
    const acoes = el("div", "linha");
    acoes.append(botao("Copiar o link", "link", (ev) => copiar(link, ev.target)),
                 botao("Copiar a mensagem", "link", (ev) => copiar(mensagem, ev.target)));
    if (navigator.share) acoes.append(botao("Partilhar", "link", () => navigator.share({ text: mensagem }).catch(() => {})));
    box.append(inp, acoes);
    return box;
  }

  // Ações que não se desfazem pedem um segundo clique.
  function duasVezes(b, pergunta, acao) {
    let armado = false, t = null; const texto = b.textContent;
    b.addEventListener("click", async () => {
      if (!armado) { armado = true; b.textContent = pergunta; t = setTimeout(() => { armado = false; b.textContent = texto; }, 4000); return; }
      clearTimeout(t); armado = false; b.textContent = texto; b.disabled = true;
      try { await acao(); } finally { b.disabled = false; }
    });
    return b;
  }

  Object.assign(app, { blocoPartilha, duasVezes });

  // ---------- Links de convite, de código e de revisão (?convite=…, ?codigo=… ou ?rever=…) ----------
  (function guardarLink() {
    const q = new URLSearchParams(location.search);
    const p = q.get("convite") ? { tipo: "convite", valor: q.get("convite") } : q.get("codigo") ? { tipo: "codigo", valor: q.get("codigo") }
      : q.get("rever") ? { tipo: "rever", valor: q.get("rever") } : null;
    if (!p) return;
    try { sessionStorage.setItem(PENDENTE, JSON.stringify(p)); } catch (e) { /* sem armazenamento: o link perde-se */ }
    q.delete("convite"); q.delete("codigo"); q.delete("rever");
    history.replaceState(null, "", location.pathname + (q.toString() ? "?" + q : "") + location.hash);
  })();
  const pendente = () => { try { return JSON.parse(sessionStorage.getItem(PENDENTE)); } catch (e) { return null; } };
  const esquecerPendente = () => { try { sessionStorage.removeItem(PENDENTE); } catch (e) { /* nada */ } };

  // Antes de entrar: explica no ecrã de entrada para que serve o link.
  const avisoEntrada = el("p", "pendente"); avisoEntrada.hidden = true;
  document.getElementById("ecra-entrar").prepend(avisoEntrada);
  const avisoRegisto = avisoEntrada.cloneNode(); document.getElementById("ecra-registar").prepend(avisoRegisto);
  app.aoMostrar.push(async (nome) => {
    if (nome !== "entrar" && nome !== "registar") return;
    const p = pendente();
    for (const a of [avisoEntrada, avisoRegisto]) a.hidden = true;
    if (!p || !dados()) return;
    let texto = "";
    if (p.tipo === "rever") texto = "Entra com a tua conta de instrutor para rever a pergunta " + p.valor + ".";
    else if (p.tipo === "codigo") {
      const r = await dados().verCodigo(p.valor);
      texto = r.ok ? "Tens o código da " + r.escola + ". Entra ou cria a tua conta para continuar." : "";
    } else {
      const r = await dados().verConvite(p.valor);
      texto = r.ok ? "A " + r.convite.escola + " convida-te para a equipa. Entra ou cria a conta com o email " + r.convite.email + "." : "";
    }
    for (const a of [avisoEntrada, avisoRegisto]) { a.textContent = texto; a.hidden = !texto; }
  });

  let notaInicio = "";
  app.antesDoInicio.push(async () => {
    const p = pendente();
    if (!p) return false;
    esquecerPendente();
    if (p.tipo === "codigo") { await abrirCodigo(p.valor); return true; }
    if (p.tipo === "rever") {
      if (await app.abrirFichaDe(p.valor)) return true;
      notaInicio = "Para rever perguntas, a tua conta tem de estar na equipa de uma escola parceira. Pede o convite à tua escola ou escreve para skyxlee.eunice.lee@gmail.com.";
      return false;
    }
    await abrirConvite(p.valor); return true;
  });

  // ---------- Aluno: entrar na escola ----------
  let codigoVisto = null;
  async function abrirCodigo(codigo) {
    $("cd-codigo").value = codigo ? codigoBonito(String(codigo).replace(/[\s-]/g, "").toUpperCase()) : "";
    $("cd-erro").textContent = ""; $("cd-erro2").textContent = ""; $("cd-escola").hidden = true; $("cd-partilha").checked = false;
    codigoVisto = null;
    app.mostrar("codigo");
    if (codigo) await verCodigo();
  }
  async function verCodigo() {
    $("cd-erro").textContent = ""; $("cd-escola").hidden = true;
    const c = $("cd-codigo").value.replace(/[\s-]/g, "").toUpperCase();
    if (c.length !== 8) { $("cd-erro").textContent = "O código tem 8 letras e números, como ABCD-2345."; return; }
    const r = await dados().verCodigo(c);
    if (r.erro) { $("cd-erro").textContent = r.erro; return; }
    if (r.estado !== "valido") { $("cd-erro").textContent = r.estado === "expirado" ? "Este código já não é válido. Pede um novo à tua escola." : "A escola não está ativa."; return; }
    codigoVisto = c;
    $("cd-nome").textContent = r.escola;
    $("cd-escola").hidden = false;
  }
  $("f-codigo").addEventListener("submit", (ev) => { ev.preventDefault(); app.aEnviar(ev.target, verCodigo); });
  $("cd-entrar").addEventListener("click", async () => {
    $("cd-erro2").textContent = "";
    $("cd-entrar").disabled = true;
    try {
      const r = await dados().entrarNaEscola(codigoVisto, $("cd-partilha").checked);
      if (r.erro) { $("cd-erro2").textContent = r.erro; return; }
      await app.atualizar();
    } finally { $("cd-entrar").disabled = false; }
  });

  // ---------- Equipa: aceitar o convite ----------
  let conviteAtual = null;
  async function abrirConvite(token) {
    conviteAtual = token;
    for (const id of ["cv-aceitar", "cv-sair", "cv-aviso"]) $(id).hidden = true;
    $("cv-erro").textContent = ""; $("cv-texto").textContent = "A carregar…"; $("cv-email").textContent = "";
    app.mostrar("convite");
    const r = await dados().verConvite(token);
    if (r.erro) { $("cv-texto").textContent = r.erro; return; }
    const c = r.convite;
    $("cv-texto").textContent = "A " + c.escola + " convida-te para a equipa, como " + (NOMES[c.perfil] || c.perfil).toLowerCase() + ".";
    $("cv-email").textContent = "O convite é para o email " + c.email + ".";
    const aviso = { aceite: "Este convite já foi usado.", expirado: "Este convite expirou. Pede um novo à escola.", escola_inativa: "A escola não está ativa." }[c.estado];
    if (aviso) { $("cv-aviso").textContent = aviso; $("cv-aviso").hidden = false; return; }
    if (!c.meu) {
      $("cv-aviso").textContent = "Entraste com a conta " + app.sessao().email + ". Sai e entra (ou cria conta) com o email do convite.";
      $("cv-aviso").hidden = false; $("cv-sair").hidden = false;
      try { sessionStorage.setItem(PENDENTE, JSON.stringify({ tipo: "convite", valor: token })); } catch (e) { /* nada */ }
      return;
    }
    $("cv-aceitar").hidden = false;
  }
  $("cv-aceitar").addEventListener("click", async () => {
    $("cv-aceitar").disabled = true; $("cv-erro").textContent = "";
    try {
      const r = await dados().aceitarConvite(conviteAtual);
      if (r.erro) { $("cv-erro").textContent = r.erro; return; }
      await app.atualizar();   // a equipa passa a precisar do segundo fator
    } finally { $("cv-aceitar").disabled = false; }
  });

  // ---------- Início e conta ----------
  app.noInicio.push((s) => {
    const velha = $("in-nota"); if (velha) velha.remove();
    if (notaInicio) { const n = el("p", "aviso", notaInicio); n.id = "in-nota"; $("in-versao").before(n); notaInicio = ""; }
    const v = $("in-versao");
    if (D.versao(s) === "gratis" && !v.hidden) {
      const f = el("form", "linha"); f.noValidate = true; f.id = "in-codigo-form";
      const lab = el("label", "muted small", "Tens um código da tua escola?"); lab.htmlFor = "in-codigo";
      const inp = el("input"); inp.id = "in-codigo"; inp.type = "text"; inp.placeholder = "ABCD-2345"; inp.maxLength = 12; inp.autocomplete = "off";
      const b = el("button", "bt sec", "Entrar"); b.type = "submit"; b.style.width = "auto";
      f.append(inp, b);
      f.addEventListener("submit", (ev) => { ev.preventDefault(); abrirCodigo(inp.value); });
      v.append(lab, f);
    }
    const eq = $("in-equipa"), p = papelNaEscola(s);
    if (!eq.hidden && p) {
      const acoes = el("div", "grupo");
      acoes.append(botao("Alunos", "bt sec", () => abrirAlunos()));
      if (["admin", "secretaria", "instrutor"].includes(p.perfil)) acoes.append(botao("Códigos para alunos", "bt sec", () => abrirCodigos()));
      if (p.perfil === "admin") acoes.append(botao("Equipa", "bt sec", () => abrirEquipa()));
      acoes.querySelectorAll("button")[0].id = "in-alunos";
      eq.appendChild(acoes);
    }
    const pl = $("in-plataforma");
    pl.hidden = !eAdminPlataforma(s);
    if (!pl.hidden) {
      pl.innerHTML = '<p><span class="selo equipa">Plataforma CartaX</span></p>';
      const b = botao("Escolas", "bt sec", () => abrirEscolas()); b.id = "in-escolas";
      pl.appendChild(b);
    }
  });

  app.naConta.push(async (s) => {
    const box = $("ct-escola");
    box.innerHTML = ""; box.hidden = !s.escolaAluno;
    if (!s.escolaAluno) return;
    const e = s.escolaAluno;
    box.append(el("h2", null, "A tua escola"), el("p", null, e.nome + (e.desde ? " · desde " + data(e.desde) : "")));
    const lab = el("label", "check"); const cb = el("input"); cb.type = "checkbox"; cb.id = "ct-partilha"; cb.checked = !!e.partilha_historico;
    lab.append(cb, el("span", null, "A escola pode ver também o que fiz antes de entrar."));
    const erro = el("p", "erro"); erro.setAttribute("role", "alert");
    cb.addEventListener("change", async () => {
      erro.textContent = "";
      const r = await dados().partilharHistorico(cb.checked);
      if (r.erro) { erro.textContent = r.erro; cb.checked = !cb.checked; }
    });
    box.append(lab, erro);
    box.append(el("h3", null, "Quem viu o meu progresso"));
    const ul = el("ul", "lista"); ul.id = "ct-consultas"; box.append(ul);
    const sair = duasVezes(botao("Sair da escola", "bt mau", () => {}), "Clica de novo para sair da escola", async () => {
      const r = await dados().sairDaEscola();
      if (r.erro) { erro.textContent = r.erro; return; }
      await app.atualizar();
    });
    sair.id = "ct-sair-escola";
    box.append(el("p", "muted small", "Se saíres, a escola deixa de ver o teu progresso. Voltas à versão grátis."), sair);
    const r = await dados().consultasAoMeuProgresso();
    const lista = (r.consultas || []).slice(0, 10);
    if (!lista.length) ul.append(el("li", "muted small", "Ninguém da escola consultou ainda a tua ficha."));
    for (const c of lista) ul.append(el("li", null, data(c.quando) + " · " + (c.quem || "Equipa") + " (" + (c.escola || "escola") + ")"));
  });

  // ---------- Equipa da escola: códigos para os alunos ----------
  let escolaAtual = null;
  const escolaDe = () => { const p = papelNaEscola(app.sessao()); return p ? { id: p.escola, nome: p.nomeEscola, perfil: p.perfil } : null; };
  const mensagemAluno = (nome, c) => "Olá! A " + nome + " usa a CartaX para treinares entre aulas. Cria a tua conta e entra na escola com este link: "
    + enderecoApp() + "?codigo=" + c + " (ou com o código " + codigoBonito(c) + ", em " + enderecoApp() + ").";

  async function abrirCodigos() {
    escolaAtual = escolaDe();
    $("nc-erro").textContent = "";
    await pintarCodigos();
    app.mostrar("codigos");
  }
  async function pintarCodigos() {
    const box = $("cs-lista"); box.innerHTML = "";
    const r = await dados().codigosDaEscola(escolaAtual.id);
    if (r.erro) { $("nc-erro").textContent = r.erro; return; }
    if (!r.codigos.length) box.append(el("p", "muted", "Ainda não há códigos ativos."));
    for (const k of r.codigos) {
      const c = el("div", "card");
      c.append(el("p", "cod-grande", codigoBonito(k.codigo)),
        el("p", "muted small", "Válido até " + data(k.expira_em) + " · usado " + k.usos + (k.usos === 1 ? " vez" : " vezes") + (k.criado_por ? " · criado por " + k.criado_por : "")),
        blocoPartilha(enderecoApp() + "?codigo=" + k.codigo, mensagemAluno(escolaAtual.nome, k.codigo)));
      c.append(duasVezes(botao("Anular este código", "link", () => {}), "Clica de novo para anular", async () => {
        const a = await dados().anularCodigo(k.codigo);
        if (a.erro) { $("nc-erro").textContent = a.erro; return; }
        await pintarCodigos();
      }));
      box.append(c);
    }
  }
  $("f-novo-codigo").addEventListener("submit", (ev) => { ev.preventDefault(); app.aEnviar(ev.target, async () => {
    $("nc-erro").textContent = "";
    const r = await dados().criarCodigoAlunos(escolaAtual.id, Number($("nc-dias").value));
    if (r.erro) { $("nc-erro").textContent = r.erro; return; }
    await pintarCodigos();
  }); });

  // ---------- Equipa da escola: membros e convites ----------
  const mensagemEquipa = (nome, perfil, email, link) => "Olá! Convido-te para a equipa da " + nome + " na CartaX, como " + (NOMES[perfil] || perfil).toLowerCase()
    + ". Cria a conta (ou entra) com este email, " + email + ", e abre este link: " + link + " O link é pessoal e vale 7 dias.";

  async function abrirEquipa() {
    escolaAtual = escolaDe();
    $("eq-erro").textContent = ""; $("cq-erro").textContent = ""; $("cq-resultado").innerHTML = ""; $("cq-email").value = "";
    await pintarEquipa();
    app.mostrar("equipa");
  }
  async function pintarEquipa() {
    const [m, c] = await Promise.all([dados().equipaDaEscola(escolaAtual.id), dados().convitesDaEscola(escolaAtual.id)]);
    if (m.erro || c.erro) { $("eq-erro").textContent = m.erro || c.erro; return; }
    const ul = $("eq-membros"); ul.innerHTML = "";
    const eu = app.sessao().id;
    for (const x of m.equipa.filter((y) => y.ativo)) {
      const li = el("li"); const quem = el("div", "quem");
      quem.append(el("b", null, x.alcunha + (x.utilizador === eu ? " (tu)" : "")), el("span", "muted small", x.email + " · " + (NOMES[x.perfil] || x.perfil)));
      const acoes = el("div", "acoes");
      if (["instrutor", "revisor"].includes(x.perfil)) {
        if (x.licenca_confirmada_em) quem.append(el("span", "muted small", "Licença " + (x.licenca_instrutor || "") + " · confirmada"));
        else if (x.licenca_instrutor) {
          quem.append(el("span", "muted small", "Licença " + x.licenca_instrutor + " · por confirmar"));
          if (x.utilizador !== eu) acoes.append(botao("Confirmar a licença", "link", async () => {
            const r = await dados().confirmarLicenca(x.utilizador);
            if (r.erro) { $("eq-erro").textContent = r.erro; return; }
            await pintarEquipa();
          }));
        } else quem.append(el("span", "muted small", "Ainda não indicou o n.º da licença (na conta dele)."));
      }
      if (x.utilizador !== eu) acoes.append(duasVezes(botao("Tirar da equipa", "link", () => {}), "Clica de novo para confirmar", async () => {
        const r = await dados().desativarMembro(escolaAtual.id, x.utilizador);
        if (r.erro) { $("eq-erro").textContent = r.erro; return; }
        await pintarEquipa();
      }));
      li.append(quem, acoes); ul.append(li);
    }
    const uc = $("eq-convites"); uc.innerHTML = "";
    $("eq-convites-card").hidden = !c.convites.length;
    for (const x of c.convites) {
      const li = el("li"); const quem = el("div", "quem");
      quem.append(el("b", null, x.email), el("span", "muted small", (NOMES[x.perfil] || x.perfil) + " · válido até " + data(x.expira_em)));
      li.append(quem, botao("Anular", "link", async () => {
        const r = await dados().anularConvite(x.convite);
        if (r.erro) { $("eq-erro").textContent = r.erro; return; }
        await pintarEquipa();
      }));
      uc.append(li);
    }
  }
  $("f-convidar").addEventListener("submit", (ev) => { ev.preventDefault(); app.aEnviar(ev.target, async () => {
    $("cq-erro").textContent = ""; $("cq-resultado").innerHTML = "";
    const email = $("cq-email").value.trim(), perfil = $("cq-perfil").value;
    const r = await dados().convidarEquipa(escolaAtual.id, email, perfil);
    if (r.erro) { $("cq-erro").textContent = r.erro; return; }
    const link = enderecoApp() + "?convite=" + r.token;
    $("cq-resultado").append(el("p", "aviso aviso-ok", "Convite criado. Envia este link a " + email + ": é a única vez que aparece."),
      blocoPartilha(link, mensagemEquipa(escolaAtual.nome, perfil, email.toLowerCase(), link)));
    $("cq-email").value = "";
    await pintarEquipa();
  }); });

  // ---------- Painel: lista de alunos ----------
  async function abrirAlunos() {
    escolaAtual = escolaDe();
    $("al-erro").textContent = ""; $("al-lista").innerHTML = ""; $("al-resumo").textContent = "A carregar…";
    app.mostrar("alunos");
    const r = await dados().alunosDaEscola(escolaAtual.id);
    if (r.erro) { $("al-erro").textContent = r.erro; $("al-resumo").textContent = ""; return; }
    const n = r.alunos.length;
    $("al-resumo").textContent = !n ? "Ainda não há alunos. Cria um código em «Códigos para alunos» e envia-o aos alunos."
      : n + (n === 1 ? " aluno" : " alunos") + " na " + escolaAtual.nome + ". A barra mostra as perguntas dominadas (a última resposta está certa).";
    for (const a of r.alunos) {
      const b = el("button", "tema"); b.type = "button";
      const ini = el("span", "n", (a.alcunha || "?").trim().charAt(0).toUpperCase());
      const nome = el("span", "nome", a.alcunha);
      const info = el("span", "info");
      const barra = el("span", "barra"); barra.setAttribute("aria-hidden", "true"); const enc = el("span"); barra.append(enc);
      if (a.pode_ver) {
        info.textContent = a.dominadas + " de " + a.disponiveis + " dominadas · " + haQuanto(a.ultima_atividade)
          + (a.pct_30_dias != null ? " · " + Math.round(a.pct_30_dias) + " % certas à primeira (30 dias)" : "")
          + (a.instrutor_alcunha ? " · " + a.instrutor_alcunha : "");
        enc.style.width = a.disponiveis ? Math.round((100 * a.dominadas) / a.disponiveis) + "%" : "0";
        b.addEventListener("click", () => abrirFicha(a.aluno));
      } else {
        info.textContent = "Desde " + data(a.desde) + " · o progresso só aparece ao administrador e ao instrutor responsável" + (a.instrutor_alcunha ? " (" + a.instrutor_alcunha + ")" : "");
        b.disabled = true;
      }
      b.append(ini, nome, info, barra);
      $("al-lista").append(b);
    }
  }

  // ---------- Painel: ficha do aluno ----------
  async function abrirFicha(aluno) {
    $("fa-erro").textContent = "";
    for (const id of ["fa-temas", "fa-rever", "fa-sessoes", "fa-treino"]) $(id).innerHTML = "";
    const r = await dados().fichaAluno(aluno);
    if (r.erro) { $("al-erro").textContent = r.erro; return; }
    const f = r.ficha;
    $("fa-nome").textContent = f.alcunha;
    $("fa-desde").textContent = "Na escola desde " + data(f.desde) + (f.partilha_historico ? " · partilhou também o que fez antes" : "");
    const admin = escolaAtual.perfil === "admin";
    $("fa-instrutor-card").hidden = !admin;
    $("fa-instrutor-texto").textContent = admin ? "" : "Instrutor responsável: " + (f.instrutor || "nenhum");
    if (admin) {
      const sel = $("fa-instrutor"); sel.innerHTML = "";
      sel.append(new Option("Nenhum", ""));
      const eq = await dados().equipaDaEscola(escolaAtual.id);
      for (const m of (eq.equipa || []).filter((x) => x.ativo && ["instrutor", "revisor"].includes(x.perfil))) {
        const o = new Option(m.alcunha, m.utilizador); o.selected = m.alcunha === f.instrutor; sel.append(o);
      }
      sel.onchange = async () => {
        $("fa-erro").textContent = "";
        const a = await dados().atribuirInstrutor(aluno, sel.value || null);
        if (a.erro) $("fa-erro").textContent = a.erro;
      };
    }
    for (const t of f.temas) {
      const linha = el("div", "tema" + (t.disponiveis && t.dominadas === t.disponiveis ? " feito" : ""));
      const barra = el("span", "barra"); barra.setAttribute("aria-hidden", "true"); const enc = el("span"); barra.append(enc);
      enc.style.width = t.disponiveis ? Math.round((100 * t.dominadas) / t.disponiveis) + "%" : "0";
      linha.append(el("span", "n", String(t.tema_n)), el("span", "nome", t.nome),
        el("span", "info", t.dominadas + " de " + t.disponiveis + " dominadas" + (t.respondidas > t.dominadas ? " · " + (t.respondidas - t.dominadas) + " para rever" : "")), barra);
      $("fa-temas").append(linha);
    }
    if (!f.a_rever.length) $("fa-rever").append(el("li", "muted small", "Nada para rever."));
    for (const q of f.a_rever) {
      const li = el("li"); li.style.display = "block";
      li.append(el("b", null, q.codigo + " "), document.createTextNode(q.enunciado || ""));
      $("fa-rever").append(li);
    }
    if (!f.sessoes.length) $("fa-sessoes").append(el("li", "muted small", "Ainda sem sessões."));
    for (const s of f.sessoes) {
      $("fa-sessoes").append(el("li", null, data(s.inicio) + " · " + (s.tema || "Prática") + " · " + s.respostas + (s.respostas === 1 ? " resposta" : " respostas")
        + (s.pct != null ? " · " + Math.round(s.pct) + " % à primeira" : "")));
    }
    const t = (dados().treinoDoAluno ? await dados().treinoDoAluno(aluno) : { treino: null }).treino || { simulador: [], missoes: [] };
    const treino = [...t.simulador.map((x) => ({ quando: x.criado_em, texto: "Ao volante · " + x.cenario + " · " + x.certas + " de " + x.total + " decisões certas" })),
                    ...t.missoes.map((x) => ({ quando: x.criado_em, texto: "Vê o perigo · " + x.missao + " · " + x.pontos + (x.maximo ? " de " + x.maximo : "") + " pontos" }))]
      .sort((a, b) => (a.quando < b.quando ? 1 : -1)).slice(0, 12);
    if (!treino.length) $("fa-treino").append(el("li", "muted small", "Ainda sem resultados guardados na conta."));
    for (const x of treino) $("fa-treino").append(el("li", null, data(x.quando) + " · " + x.texto));
    app.mostrar("ficha");
  }
  $("fa-voltar").addEventListener("click", () => abrirAlunos());

  // ---------- Plataforma: escolas ----------
  const mensagemAdmin = (nome, email, link) => "Olá! A " + nome + " já está na CartaX. Para entrar como administrador da escola, cria a conta (ou entra) com o email "
    + email + " e abre este link: " + link + " O link é pessoal e vale 7 dias.";

  async function abrirEscolas() {
    $("ne-erro").textContent = ""; $("ne-resultado").innerHTML = ""; $("es-erro").textContent = "";
    await pintarEscolas();
    app.mostrar("escolas");
  }
  async function pintarEscolas() {
    const box = $("es-lista"); box.innerHTML = "";
    const r = await dados().escolasDaPlataforma();
    if (r.erro) { $("es-erro").textContent = r.erro; return; }
    if (!r.escolas.length) box.append(el("p", "muted", "Ainda não há escolas."));
    for (const e of r.escolas) {
      const c = el("div", "card");
      c.append(el("h3", null, e.nome), el("p", "muted small", "NIPC " + e.nipc + " · " + e.alunos + (e.alunos === 1 ? " aluno" : " alunos") + " · equipa de " + e.equipa
        + (e.convites_pendentes ? " · " + e.convites_pendentes + (e.convites_pendentes === 1 ? " convite por aceitar" : " convites por aceitar") : "")));
      const f = el("form", "grupo"); f.noValidate = true; f.hidden = true;
      const inp = el("input"); inp.type = "email"; inp.placeholder = "email do administrador";
      const er = el("p", "erro"); const res = el("div");
      const enviar = el("button", "bt sec", "Criar o link"); enviar.type = "submit";
      f.append(inp, er, enviar, res);
      f.addEventListener("submit", (ev) => { ev.preventDefault(); app.aEnviar(f, async () => {
        er.textContent = ""; res.innerHTML = "";
        const t = await dados().convidarEquipa(e.escola, inp.value, "admin");
        if (t.erro) { er.textContent = t.erro; return; }
        const link = enderecoApp() + "?convite=" + t.token;
        res.append(blocoPartilha(link, mensagemAdmin(e.nome, inp.value.trim().toLowerCase(), link)));
      }); });
      c.append(botao("Novo link para um administrador", "link", () => { f.hidden = !f.hidden; }), f);
      box.append(c);
    }
  }
  $("f-escola").addEventListener("submit", (ev) => { ev.preventDefault(); app.aEnviar(ev.target, async () => {
    $("ne-erro").textContent = ""; $("ne-resultado").innerHTML = "";
    const nome = $("ne-nome").value.trim(), email = $("ne-email").value.trim();
    const r = await dados().criarEscola({ nome, nipc: $("ne-nipc").value.replace(/\s/g, ""), emailAdmin: email });
    if (r.erro) { $("ne-erro").textContent = r.erro; return; }
    const link = enderecoApp() + "?convite=" + r.token;
    $("ne-resultado").append(el("p", "aviso aviso-ok", "Escola criada. Envia este link ao administrador: é a única vez que aparece."),
      blocoPartilha(link, mensagemAdmin(nome, email.toLowerCase(), link)));
    for (const id of ["ne-nome", "ne-nipc", "ne-email"]) $(id).value = "";
    await pintarEscolas();
  }); });

  // ---------- Conta: os meus dados (RGPD) ----------
  const cartaoDados = el("div", "card"); cartaoDados.id = "ct-dados";
  cartaoDados.innerHTML = '<h2>Os teus dados</h2>'
    + '<p class="muted small">Podes descarregar tudo o que a CartaX guarda sobre ti, num ficheiro, ou apagar a tua conta.</p>'
    + '<button class="bt sec" id="ct-exportar" type="button">Descarregar os meus dados</button>'
    + '<p class="erro" id="ct-dados-erro" role="alert"></p>'
    + '<details id="ct-apagar-bloco"><summary class="muted small">Apagar a minha conta</summary>'
    + '<p class="muted small">Apaga a conta, o progresso, o simulador e as missões, e tira-te da escola. Não se desfaz.</p>'
    + '<p class="aviso" id="ct-apagar-motivo" hidden></p>'
    + '<div class="campo"><label for="ct-apagar-conf">Escreve APAGAR para confirmar</label><input id="ct-apagar-conf" type="text" autocomplete="off"></div>'
    + '<button class="bt mau" id="ct-apagar" type="button">Apagar a minha conta</button></details>';
  $("ct-mfa-adicionar").closest(".card").after(cartaoDados);
  app.naConta.push(async () => {
    $("ct-dados-erro").textContent = ""; $("ct-apagar-conf").value = "";
    const r = dados().porqueNaoApagar ? await dados().porqueNaoApagar() : { motivo: null };
    $("ct-apagar-motivo").textContent = r.motivo || ""; $("ct-apagar-motivo").hidden = !r.motivo;
    $("ct-apagar").disabled = !!r.motivo; $("ct-apagar-conf").disabled = !!r.motivo;
  });
  $("ct-exportar").addEventListener("click", async () => {
    $("ct-dados-erro").textContent = "";
    const r = await dados().exportarOsMeusDados();
    if (r.erro) { $("ct-dados-erro").textContent = r.erro; return; }
    const a = document.createElement("a");
    a.href = URL.createObjectURL(new Blob([JSON.stringify(r.dados, null, 2)], { type: "application/json" }));
    a.download = "cartax-os-meus-dados-" + new Date().toISOString().slice(0, 10) + ".json";
    document.body.appendChild(a); a.click(); a.remove();
    setTimeout(() => URL.revokeObjectURL(a.href), 10000);
  });
  $("ct-apagar").addEventListener("click", async () => {
    $("ct-dados-erro").textContent = "";
    if ($("ct-apagar-conf").value.trim() !== "APAGAR") { $("ct-dados-erro").textContent = "Escreve APAGAR para confirmar."; return; }
    $("ct-apagar").disabled = true;
    try {
      const r = await dados().apagarAMinhaConta("APAGAR");
      if (r.erro) { $("ct-dados-erro").textContent = r.erro; return; }
      await app.atualizar();
      const aviso = el("p", "aviso aviso-ok", "A tua conta foi apagada."); aviso.id = "aviso-apagada";
      document.getElementById("ecra-entrar").prepend(aviso);
      setTimeout(() => aviso.remove(), 15000);
    } finally { $("ct-apagar").disabled = false; }
  });

  Object.assign(app.abrir, { alunos: abrirAlunos, codigos: abrirCodigos, equipa: abrirEquipa, escolas: abrirEscolas });
})();
