/* CartaX · adaptador local: contas guardadas neste browser, sem servidor.
   Serve para desenvolver e testar. Tem a mesma interface do adaptador Supabase
   (dados-supabase.js), por isso os ecrãs não sabem em que modo estão.
   As passwords ficam guardadas só como hash (PBKDF2), mas isto não é segurança a sério:
   tudo vive no localStorage deste browser. */
(function (raiz) {
  "use strict";
  const T = raiz.CartaXTOTP || (typeof require === "function" ? require("./totp.js") : null);
  const cripto = raiz.crypto || (typeof require === "function" ? require("crypto").webcrypto : null);
  const CHAVE = "cartax.app.local";
  const ESCOLA_DEMO = { id: "escola-demo", nome: "Escola de demonstração" };

  // Conteúdo base no modo local: as perguntas dos ficheiros do site (cenas/*.js).
  function conteudoDoSite() {
    if (raiz.CartaXBanco) return { banco: raiz.CartaXBanco, semCena: raiz.CartaXSemCena || [], explicacoes: raiz.CartaXExplicacoes || {}, programa: raiz.CartaXPrograma || { pergunta: {} } };
    return null;
  }
  const numeros = (c) => c.split(".").map(Number);
  const todasAsPerguntas = (c) => [...c.banco, ...c.semCena].sort((a, b) => { const x = numeros(a.id), y = numeros(b.id); return x[0] - y[0] || x[1] - y[1]; });
  const tipoCena = (q) => (q.cena ? "ilustracao" : /fotografia/i.test(q.imagem || "") ? "fotografia" : null);

  function criar(opcoes = {}) {
    const memoria = {};
    const armazem = opcoes.armazem || (() => {
      try { if (raiz.localStorage) { raiz.localStorage.setItem("cartax.teste", "1"); return raiz.localStorage; } } catch (e) { /* sem acesso */ }
      return { getItem: (k) => memoria[k] ?? null, setItem: (k, v) => { memoria[k] = String(v); }, removeItem: (k) => { delete memoria[k]; } };
    })();
    const relogio = opcoes.relogio || (() => Date.now() / 1000);
    const ouvintes = new Set();

    const ler = () => { try { return JSON.parse(armazem.getItem(CHAVE)) || { utilizadores: {}, sessao: null }; } catch (e) { return { utilizadores: {}, sessao: null }; } };
    const gravar = (d) => armazem.setItem(CHAVE, JSON.stringify(d));
    const avisar = (evento) => ouvintes.forEach((f) => { try { f(evento); } catch (e) { /* um ouvinte não estraga os outros */ } });
    const id = () => { const b = new Uint8Array(16); cripto.getRandomValues(b); return [...b].map((x) => x.toString(16).padStart(2, "0")).join(""); };

    async function hash(password, sal) {
      const chave = await cripto.subtle.importKey("raw", new TextEncoder().encode(password), "PBKDF2", false, ["deriveBits"]);
      const bits = await cripto.subtle.deriveBits({ name: "PBKDF2", salt: new TextEncoder().encode(sal), iterations: 100000, hash: "SHA-256" }, chave, 256);
      return [...new Uint8Array(bits)].map((x) => x.toString(16).padStart(2, "0")).join("");
    }

    const atual = (d) => (d.sessao && d.utilizadores[d.sessao.id]) || null;
    // Como pode_rever() na base: equipa de uma escola (instrutor, revisor ou admin), com o segundo fator.
    const podeRever = (d, u) => !!u && d.sessao.aal === "aal2" && u.papeis.some((p) => ["instrutor", "revisor", "admin"].includes(p.perfil));
    const estadoDe = (d, codigo) => (d.estados || {})[codigo] || "em_revisao";
    // Progresso de cada conta deste browser: sessões e respostas.
    const progressoDe = (d, u) => {
      d.progresso = d.progresso || {};
      return (d.progresso[u.id] = d.progresso[u.id] || { sessoes: {}, respostas: [] });
    };
    // A resposta mais recente a cada pergunta: true (certa) ou false (errada).
    const ultimasRespostas = (d, u) => {
      const r = {};
      for (const x of ((d.progresso || {})[u.id] || { respostas: [] }).respostas) r[x.codigo] = x.certa;
      return r;
    };

    return {
      modo: "local",

      async verificarBase() { return { ok: true }; },

      async registar({ email, password, alcunha, declara16, aceitaTermos, versaoTermos }) {
        const d = ler();
        const em = String(email || "").trim().toLowerCase();
        if (Object.values(d.utilizadores).some((u) => u.email === em)) return { erro: "Já existe uma conta com este email." };
        const u = {
          id: id(), email: em, sal: id(), criado_em: new Date().toISOString(),
          perfil: { alcunha: alcunha.trim(), declara_16_anos: !!declara16, aceitou_termos_em: aceitaTermos ? new Date().toISOString() : null,
                    versao_termos: versaoTermos, licenca_instrutor: null, revisor_certificado: false, papel_plataforma: null, lingua: "pt" },
          fatores: [], papeis: [], escolaAluno: null,
        };
        u.hash = await hash(password, u.sal);
        d.utilizadores[u.id] = u;
        d.sessao = { id: u.id, aal: "aal1" };
        gravar(d); avisar("SIGNED_IN");
        return { ok: true, confirmarEmail: false };
      },

      async entrar({ email, password }) {
        const d = ler();
        const em = String(email || "").trim().toLowerCase();
        const u = Object.values(d.utilizadores).find((x) => x.email === em);
        if (!u || (await hash(password, u.sal)) !== u.hash) return { erro: "Email ou password errados." };
        d.sessao = { id: u.id, aal: "aal1" };
        gravar(d); avisar("SIGNED_IN");
        return { ok: true };
      },

      async sair() { const d = ler(); d.sessao = null; gravar(d); avisar("SIGNED_OUT"); },

      async sessao() {
        const d = ler(); const u = atual(d);
        if (!u) return null;
        return {
          id: u.id, email: u.email, perfil: { lingua: "pt", ...u.perfil },
          papeis: u.papeis.map((p) => ({ ...p })),
          escolaAluno: u.escolaAluno ? { ...u.escolaAluno } : null,
          aal: d.sessao.aal,
          fatores: u.fatores.filter((f) => f.estado === "verified").map((f) => ({ id: f.id, nome: f.nome, criado_em: f.criado_em })),
        };
      },

      async alterarPerfil(campos) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const permitidos = ["alcunha", "licenca_instrutor", "declara_16_anos", "aceitou_termos_em", "versao_termos", "lingua"];
        for (const k of Object.keys(campos)) if (!permitidos.includes(k)) return { erro: "Campo não permitido: " + k };
        if ("lingua" in campos && !["pt", "en"].includes(campos.lingua)) return { erro: "Língua inválida." };
        if ("licenca_instrutor" in campos && campos.licenca_instrutor !== u.perfil.licenca_instrutor) u.perfil.revisor_certificado = false;
        Object.assign(u.perfil, campos);
        gravar(d); return { ok: true };
      },

      async mfaInscrever(nome) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        u.fatores = u.fatores.filter((f) => f.estado === "verified");   // limpa inscrições abandonadas
        const segredo = T.novoSegredo();
        const f = { id: id(), nome: nome || "App autenticadora", segredo, estado: "unverified", criado_em: new Date().toISOString() };
        u.fatores.push(f); gravar(d);
        return { ok: true, id: f.id, segredo, uri: T.uri(segredo, u.email), qr: null };
      },

      async mfaVerificar(fatorId, cod) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const f = u.fatores.find((x) => x.id === fatorId);
        if (!f) return { erro: "Este dispositivo já não está registado." };
        if (!(await T.verificar(f.segredo, cod, relogio()))) return { erro: "Código errado ou expirado. Experimenta o código que aparece agora na app." };
        f.estado = "verified"; d.sessao.aal = "aal2";
        gravar(d); avisar("MFA_CHALLENGE_VERIFIED");
        return { ok: true };
      },

      async mfaRemover(fatorId) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const f = u.fatores.find((x) => x.id === fatorId);
        if (f && f.estado === "verified" && d.sessao.aal !== "aal2") return { erro: "Confirma primeiro com um código da app autenticadora." };
        u.fatores = u.fatores.filter((x) => x.id !== fatorId);
        if (!u.fatores.some((x) => x.estado === "verified")) d.sessao.aal = "aal1";
        gravar(d); return { ok: true };
      },

      async recuperarPassword() { return { ok: true, aviso: "No modo local não se enviam emails. Cria outra conta ou limpa os dados locais." }; },
      async novaPassword(password) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        u.hash = await hash(password, u.sal); gravar(d); return { ok: true };
      },

      // ---------- Revisão das perguntas (as mesmas regras da migração 0003) ----------
      async listaRevisao() {
        const d = ler(); const u = atual(d);
        if (!podeRever(d, u)) return { ok: true, lista: [] };
        const c = opcoes.conteudo || conteudoDoSite();
        if (!c) return { erro: "As perguntas não foram carregadas." };
        return { ok: true, lista: todasAsPerguntas(c).map((q) => {
          const rs = (d.revisoes || {})[q.id] || [];
          const minhas = rs.filter((r) => r.revisor === u.id);
          return { versao: q.id, codigo: q.id, tema: q.tema, unidade: c.programa.pergunta[q.id] || null,
                   tema_n: numeros(q.id)[0], pergunta_n: numeros(q.id)[1], enunciado: q.enunciado,
                   estado: estadoDe(d, q.id), tipo_cena: tipoCena(q),
                   aprovacoes: rs.filter((r) => r.decisao === "aprovada").length, pedidos: rs.filter((r) => r.decisao === "alteracao").length,
                   minha: minhas.length ? minhas[minhas.length - 1].decisao : null };
        }) };
      },

      async perguntaParaRever(codigo) {
        const d = ler(); const u = atual(d);
        if (!podeRever(d, u)) return { erro: "Não tens acesso a isto." };
        const c = opcoes.conteudo || conteudoDoSite();
        const q = c && [...c.banco, ...c.semCena].find((x) => x.id === codigo);
        if (!q) return { erro: "Pergunta não encontrada." };
        const e = c.explicacoes[q.id] || {};
        let k = 0;
        return { ok: true, pergunta: {
          versao: q.id, codigo: q.id, tema: q.tema, unidade: c.programa.pergunta[q.id] || null, estado: estadoDe(d, q.id),
          enunciado: q.enunciado, regra: e.explicacao, artigo: e.artigo, exemplo: e.exemplo,
          tipo_cena: tipoCena(q),
          opcoes: q.opcoes.map(([texto, certa], i) => ({ ordem: i + 1, texto, correta: !!certa, explicacao: certa ? null : (e.erradas || {})[String(++k)] })),
          cenas: q.cena ? [{ tipo: "ilustracao", descricao: q.cena, elementos_criticos: q.cena.elementos_criticos || [] }]
               : /fotografia/i.test(q.imagem || "") ? [{ tipo: "fotografia", prompt: q.imagem.replace(/^Fotografia IA\s*·\s*/i, "") }] : [],
          revisoes: ((d.revisoes || {})[q.id] || []).map((r) => ({ decisao: r.decisao, comentario: r.comentario, criado_em: r.criado_em, minha: r.revisor === u.id, certificado: r.certificado })),
        } };
      },

      async rever(codigo, decisao, comentario) {
        const d = ler(); const u = atual(d);
        if (!podeRever(d, u)) return { erro: "Não tens acesso a isto. Confirma que entraste com o código da app autenticadora." };
        const estado = estadoDe(d, codigo);
        if (!["rascunho", "em_revisao", "a_rever"].includes(estado)) return { erro: "Esta versão já não está em revisão." };
        if (!["aprovada", "alteracao"].includes(decisao)) return { erro: "Decisão inválida." };
        const com = String(comentario || "").trim();
        if (decisao === "alteracao" && !com) return { erro: "Escreve o que tem de ser corrigido." };
        d.revisoes = d.revisoes || {}; d.estados = d.estados || {};
        const rs = (d.revisoes[codigo] = d.revisoes[codigo] || []);
        const certificado = !!u.perfil.revisor_certificado;
        rs.push({ revisor: u.id, decisao, comentario: com || null, criado_em: new Date().toISOString(), certificado });
        let resultado = "registada";
        if (decisao === "aprovada" && certificado && !rs.some((r) => r.decisao === "alteracao")) { d.estados[codigo] = "publicada"; resultado = "publicada"; }
        else if (decisao === "alteracao") d.estados[codigo] = "a_rever";
        gravar(d);
        return { ok: true, resultado };
      },

      // ---------- Percurso (as mesmas regras da migração 0004) ----------
      // Publicadas são as aprovadas na revisão feita neste browser (ou todas, com demo.publicarTodas).
      // Não há traduções no modo local: tudo fica em português.
      async percurso() {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const c = opcoes.conteudo || conteudoDoSite();
        if (!c) return { erro: "As perguntas não foram carregadas." };
        const ultima = ultimasRespostas(d, u);
        const temas = new Map();
        for (const q of todasAsPerguntas(c)) {
          const n = numeros(q.id)[0];
          if (!temas.has(n)) temas.set(n, { nivel: "tema-" + n, tema_n: n, nome: q.tema, disponiveis: 0, respondidas: 0, dominadas: 0 });
          if (estadoDe(d, q.id) !== "publicada") continue;
          const t = temas.get(n);
          t.disponiveis++;
          if (q.id in ultima) { t.respondidas++; if (ultima[q.id]) t.dominadas++; }
        }
        return { ok: true, temas: [...temas.values()] };
      },

      async perguntasDoTema(nivel) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const c = opcoes.conteudo || conteudoDoSite();
        if (!c) return { erro: "As perguntas não foram carregadas." };
        const ultima = ultimasRespostas(d, u);
        const n = Number(String(nivel).replace("tema-", ""));
        return { ok: true, perguntas: todasAsPerguntas(c)
          .filter((q) => numeros(q.id)[0] === n && estadoDe(d, q.id) === "publicada")
          .map((q) => ({
            versao: q.id, codigo: q.id, tema: q.tema, unidade: c.programa.pergunta[q.id] || null, tipo_cena: tipoCena(q),
            ordem: numeros(q.id)[1], lingua: "pt", enunciado: q.enunciado, minha: q.id in ultima ? ultima[q.id] : null,
            opcoes: q.opcoes.map(([texto], i) => ({ id: q.id + "#" + (i + 1), texto })),
            cenas: q.cena ? [{ tipo: "ilustracao", descricao: q.cena, semente: null, ficheiro: null }]
                 : tipoCena(q) === "fotografia" ? [{ tipo: "fotografia", descricao: null, semente: null, ficheiro: null }] : [],
          })) };
      },

      async iniciarSessao(nivel) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const p = progressoDe(d, u);
        const s = id();
        p.sessoes[s] = { nivel, inicio: new Date().toISOString(), fim: null, pct: null };
        gravar(d);
        return { ok: true, sessao: s };
      },

      async responder(sessao, versao, opcao) {
        const d = ler(); const u = atual(d);
        const p = u && progressoDe(d, u);
        if (!p || !p.sessoes[sessao] || p.sessoes[sessao].fim) return { erro: "Esta sessão já terminou. Volta ao percurso e começa outra." };
        const c = opcoes.conteudo || conteudoDoSite();
        const q = c && todasAsPerguntas(c).find((x) => x.id === versao);
        if (!q || estadoDe(d, q.id) !== "publicada") return { erro: "Esta pergunta não está disponível." };
        const i = Number(String(opcao).split("#")[1]) - 1;
        if (String(opcao).split("#")[0] !== q.id || !q.opcoes[i]) return { erro: "Resposta inválida." };
        const certa = !!q.opcoes[i][1];
        const tentativa = p.respostas.filter((r) => r.sessao === sessao && r.codigo === q.id).length + 1;
        p.respostas.push({ sessao, codigo: q.id, opcao, certa, tentativa, em: new Date().toISOString() });
        gravar(d);
        const e = c.explicacoes[q.id] || {};
        const errada = q.opcoes.slice(0, i + 1).filter((o) => !o[1]).length;   // é a 1.ª, 2.ª… errada
        return { ok: true, certa, tentativa, opcao_certa: q.id + "#" + (q.opcoes.findIndex((o) => o[1]) + 1),
                 ajuda: certa ? null : (e.erradas || {})[String(errada)] || null,
                 regra: e.explicacao || null, artigo: e.artigo || null, exemplo: e.exemplo || null };
      },

      async terminarSessao(sessao) {
        const d = ler(); const u = atual(d);
        const p = u && progressoDe(d, u);
        if (!p || !p.sessoes[sessao]) return { erro: "Sessão não encontrada." };
        const primeiras = p.respostas.filter((r) => r.sessao === sessao && r.tentativa === 1);
        const pct = primeiras.length ? Math.round((10000 * primeiras.filter((r) => r.certa).length) / primeiras.length) / 100 : null;
        Object.assign(p.sessoes[sessao], { fim: p.sessoes[sessao].fim || new Date().toISOString(), pct });
        gravar(d);
        return { ok: true, pct };
      },

      aoMudar(f) { ouvintes.add(f); return () => ouvintes.delete(f); },

      // Só no modo local: atalhos para experimentar os vários tipos de conta.
      demo: {
        tornarInstrutor() {
          const d = ler(); const u = atual(d); if (!u) return;
          if (!u.papeis.length) u.papeis.push({ escola: ESCOLA_DEMO.id, nomeEscola: ESCOLA_DEMO.nome, perfil: "instrutor" });
          gravar(d); avisar("USER_UPDATED");
        },
        confirmarLicenca() {   // no Supabase quem confirma é o administrador da escola
          const d = ler(); const u = atual(d); if (!u) return;
          if (!u.perfil.licenca_instrutor) u.perfil.licenca_instrutor = "DEMO-0001";
          u.perfil.revisor_certificado = true; gravar(d); avisar("USER_UPDATED");
        },
        associarEscola() {
          const d = ler(); const u = atual(d); if (!u) return;
          u.escolaAluno = { id: ESCOLA_DEMO.id, nome: ESCOLA_DEMO.nome };
          gravar(d); avisar("USER_UPDATED");
        },
        publicarTodas() {   // simula a revisão feita: todas as perguntas ficam disponíveis no percurso
          const d = ler(); d.estados = d.estados || {};
          const c = opcoes.conteudo || conteudoDoSite(); if (!c) return;
          for (const q of todasAsPerguntas(c)) d.estados[q.id] = "publicada";
          gravar(d); avisar("USER_UPDATED");
        },
        voltarAluno() {
          const d = ler(); const u = atual(d); if (!u) return;
          u.papeis = []; u.escolaAluno = null; gravar(d); avisar("USER_UPDATED");
        },
        async codigoAtual(fatorId) {   // para os testes automáticos
          const d = ler(); const u = atual(d); const f = u && u.fatores.find((x) => x.id === fatorId);
          return f ? T.codigo(f.segredo, relogio()) : null;
        },
        limpar() { armazem.removeItem(CHAVE); avisar("SIGNED_OUT"); },
      },
    };
  }

  const api = { criar };
  raiz.CartaXDadosLocal = api;
  if (typeof module === "object" && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
