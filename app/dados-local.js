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
    const podeRever = (d, u) => !!u && d.sessao.aal === "aal2" && papeisDe(d, u).some((p) => ["instrutor", "revisor", "admin"].includes(p.perfil));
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

    // As perguntas do site com as correções feitas neste browser (0006). Diferença para a base de
    // dados: aqui a correção substitui logo a pergunta (que volta à revisão), mesmo se já estava publicada.
    function conteudoAtual(d) {
      const base = opcoes.conteudo || conteudoDoSite();
      if (!base || !d || !d.correcoes || !Object.keys(d.correcoes).length) return base;
      const aplicar = (q) => { const k = d.correcoes[q.id]; return k ? { ...q, enunciado: k.enunciado, opcoes: k.opcoes, cena: k.cena === undefined ? q.cena : k.cena } : q; };
      const explicacoes = { ...base.explicacoes };
      for (const [codigo, k] of Object.entries(d.correcoes)) explicacoes[codigo] = { explicacao: k.regra, artigo: k.artigo, exemplo: k.exemplo, erradas: k.erradas };
      return { ...base, banco: base.banco.map(aplicar), semCena: base.semCena.map(aplicar), explicacoes };
    }
    const numeroDe = (d, codigo) => ((d.correcoes || {})[codigo] || { numero: 1 }).numero;
    const LINK_INVALIDO = "Este link de revisão já não é válido. Pede um novo à CartaX.";
    const linkValido = (d, token) => (d.linksRevisao || []).find((l) => l.token === token && !l.anulado && l.expira > new Date().toISOString()) || null;
    const eConteudo = (d, u) => aal2(d) && !!u && ["admin", "conteudo"].includes(u.perfil.papel_plataforma);

    // ---------- Escolas (as mesmas regras da migração 0005) ----------
    const agora = () => new Date().toISOString();
    const NOMES_PERFIL = ["admin", "secretaria", "instrutor", "revisor"];
    const listas = (d) => {
      d.escolas = d.escolas || {}; d.membros = d.membros || []; d.convites = d.convites || [];
      d.codigos = d.codigos || {}; d.inscricoes = d.inscricoes || []; d.atribuicoes = d.atribuicoes || []; d.auditoria = d.auditoria || [];
      return d;
    };
    const aal2 = (d) => !!d.sessao && d.sessao.aal === "aal2";
    const papeisDe = (d, u) => listas(d).membros.filter((m) => m.utilizador === u.id && m.ativo)
      .map((m) => ({ escola: m.escola, nomeEscola: (d.escolas[m.escola] || {}).nome, perfil: m.perfil }));
    const membro = (d, u, escola, perfis) => aal2(d) && papeisDe(d, u).some((p) => p.escola === escola && perfis.includes(p.perfil));
    const adminPlataforma = (d, u) => aal2(d) && !!u && u.perfil.papel_plataforma === "admin";
    const inscricaoAtiva = (d, aluno) => listas(d).inscricoes.find((i) => i.aluno === aluno && i.estado === "ativa") || null;
    const registar = (d, u, acao, escola, extra = {}) => listas(d).auditoria.push({ actor: u && u.id, acao, escola, em: agora(), ...extra });
    const nipcValido = (n) => {
      if (!/^\d{9}$/.test(n)) return false;
      let soma = 0; for (let i = 0; i < 8; i++) soma += Number(n[i]) * (9 - i);
      const r = soma % 11; return Number(n[8]) === (r < 2 ? 0 : 11 - r);
    };
    const mascarar = (e) => e[0] + "•••@" + e.split("@")[1];
    const ALFABETO = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
    const novoCodigo = () => { const b = new Uint8Array(8); cripto.getRandomValues(b); return [...b].map((x) => ALFABETO[x % ALFABETO.length]).join(""); };
    const limparCodigo = (c) => String(c || "").replace(/[\s-]/g, "").toUpperCase();
    // Como pode_ver_atividade(): o próprio, ou a equipa com acesso, dentro da partilha do histórico.
    function podeVerAtividade(d, u, aluno, quando) {
      if (!u) return false;
      if (u.id === aluno) return true;
      const i = inscricaoAtiva(d, aluno);
      if (!i || !(i.partilha || quando >= i.aceite)) return false;
      const e = d.escolas[i.escola] || {};
      return membro(d, u, i.escola, ["admin"])
        || (membro(d, u, i.escola, ["instrutor", "revisor"]) && d.atribuicoes.some((a) => a.escola === i.escola && a.instrutor === u.id && a.aluno === aluno))
        || (!!e.opcao_secretaria_detalhe && membro(d, u, i.escola, ["secretaria"]));
    }
    function criarConvite(d, u, escola, email, perfil) {
      const e = String(email || "").trim().toLowerCase();
      if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(e)) return { erro: "Email inválido." };
      if (!NOMES_PERFIL.includes(perfil)) return { erro: "Papel inválido." };
      if (d.membros.some((m) => m.escola === escola && m.ativo && (d.utilizadores[m.utilizador] || {}).email === e)) return { erro: "Esta pessoa já faz parte da equipa." };
      d.convites = d.convites.filter((c) => !(c.escola === escola && c.email === e && !c.aceite));
      const token = id() + id();
      const expira = new Date(Date.now() + 7 * 864e5).toISOString();
      d.convites.push({ id: id(), escola, email: e, perfil, token, criado: agora(), expira, aceite: null });
      registar(d, u, "convidar_equipa", escola);
      return { ok: true, token };
    }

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
          fatores: [],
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
          papeis: papeisDe(d, u),
          escolaAluno: (() => { const i = inscricaoAtiva(d, u.id); return i ? { id: i.escola, nome: (d.escolas[i.escola] || {}).nome, desde: i.aceite, partilha_historico: i.partilha } : null; })(),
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
        const c = conteudoAtual(d);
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
        const c = conteudoAtual(d);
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
        if (((d.correcoes || {})[codigo] || {}).autor === u.id) return { erro: "Ninguém revê uma pergunta que escreveu." };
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
        const c = conteudoAtual(d);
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
        const c = conteudoAtual(d);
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
        const c = conteudoAtual(d);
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

      // ---------- Os meus dados (0008) ----------
      async exportarOsMeusDados() {
        const d = listas(ler()); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const p = (d.progresso || {})[u.id] || { sessoes: {}, respostas: [] };
        const t = (d.treino || {})[u.id] || { simulador: [], missoes: [] };
        const nomeEscola = (id) => (d.escolas[id] || {}).nome;
        return { ok: true, dados: {
          exportado_em: agora(),
          conta: { email: u.email, criada_em: u.criado_em, ...u.perfil },
          escolas_como_aluno: d.inscricoes.filter((i) => i.aluno === u.id).map((i) => ({ escola: nomeEscola(i.escola), estado: i.estado, desde: i.aceite, ate: i.terminada, partilha_historico: i.partilha })),
          equipa: d.membros.filter((m) => m.utilizador === u.id).map((m) => ({ escola: nomeEscola(m.escola), papel: m.perfil, ativo: m.ativo })),
          sessoes: Object.entries(p.sessoes).map(([sid, x]) => ({ inicio: x.inicio, fim: x.fim, pct_primeira_tentativa: x.pct,
            respostas: p.respostas.filter((r) => r.sessao === sid).map((r) => ({ pergunta: r.codigo, certa: r.certa, tentativa: r.tentativa, em: r.em })) })),
          simulador: t.simulador, missoes: t.missoes,
          consultas_ao_meu_progresso: (await this.consultasAoMeuProgresso()).consultas,
          revisoes_que_fiz: Object.entries(d.revisoes || {}).flatMap(([codigo, rs]) => rs.filter((r) => r.revisor === u.id).map((r) => ({ pergunta: codigo, decisao: r.decisao, comentario: r.comentario, em: r.criado_em }))),
        } };
      },
      async porqueNaoApagar() {
        const d = listas(ler()); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const reviu = Object.values(d.revisoes || {}).some((rs) => rs.some((r) => r.revisor === u.id)) || Object.values(d.correcoes || {}).some((k) => k.autor === u.id);
        if (reviu) return { ok: true, motivo: "A tua conta tem revisões ou textos de perguntas registados, que fazem parte do histórico do conteúdo. Escreve à CartaX (skyxlee.eunice.lee@gmail.com): retiramos os teus dados pessoais e o histórico fica anónimo." };
        const unico = d.membros.some((m) => m.utilizador === u.id && m.ativo && m.perfil === "admin" && d.membros.filter((x) => x.escola === m.escola && x.ativo && x.perfil === "admin").length === 1);
        return { ok: true, motivo: unico ? "És o único administrador de uma escola. Convida outro administrador antes de apagares a conta." : null };
      },
      async apagarAMinhaConta(confirmacao) {
        const d = listas(ler()); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        if (confirmacao !== "APAGAR") return { erro: "Escreve APAGAR para confirmar." };
        const m = (await this.porqueNaoApagar()).motivo;
        if (m) return { erro: m };
        delete d.utilizadores[u.id];
        d.membros = d.membros.filter((x) => x.utilizador !== u.id);
        d.inscricoes = d.inscricoes.filter((x) => x.aluno !== u.id);
        d.atribuicoes = d.atribuicoes.filter((x) => x.aluno !== u.id && x.instrutor !== u.id);
        if (d.progresso) delete d.progresso[u.id];
        if (d.treino) delete d.treino[u.id];
        registar(d, u, "apagar_conta", null);
        d.sessao = null; gravar(d); avisar("SIGNED_OUT");
        return { ok: true };
      },

      // ---------- Simulador e missões (0007) ----------
      async registarSimulador({ cenario, decisoes, certas, total }) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        if (!(total >= 1 && total <= 30 && certas >= 0 && certas <= total) || !String(cenario || "").trim()) return { erro: "Resultado inválido." };
        d.treino = d.treino || {}; const t = (d.treino[u.id] = d.treino[u.id] || { simulador: [], missoes: [] });
        t.simulador.push({ cenario: String(cenario).trim(), decisoes, certas, total, criado_em: agora() });
        gravar(d); return { ok: true };
      },
      async registarMissao({ missao, detecoes, pontos, maximo }) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        if (!(maximo >= 1 && maximo <= 200 && pontos >= 0 && pontos <= maximo) || !String(missao || "").trim()) return { erro: "Resultado inválido." };
        d.treino = d.treino || {}; const t = (d.treino[u.id] = d.treino[u.id] || { simulador: [], missoes: [] });
        t.missoes.push({ missao: String(missao).trim(), detecoes, pontos, maximo, criado_em: agora() });
        gravar(d); return { ok: true };
      },
      async treinoDoAluno(aluno) {
        const d = listas(ler()); const u = atual(d);
        if (!u || !(u.id === aluno || podeVerAtividade(d, u, aluno, agora()))) return { ok: true, treino: null };
        const t = (d.treino || {})[aluno] || { simulador: [], missoes: [] };
        const ver = (x) => podeVerAtividade(d, u, aluno, x.criado_em);
        const ultimos = (xs) => xs.filter(ver).slice(-10).reverse();
        return { ok: true, treino: { simulador: ultimos(t.simulador).map(({ decisoes, ...x }) => x), missoes: ultimos(t.missoes).map(({ detecoes, ...x }) => x) } };
      },

      // ---------- Correções das perguntas (0006) ----------
      async pedidosDeCorrecao() {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { ok: true, pedidos: [] };
        const c = conteudoAtual(d);
        const porLink = (codigo) => (d.importadas || []).filter((i) => i.codigo === codigo && i.estado === "por_confirmar" && i.decisao === "alteracao");
        return { ok: true, pedidos: todasAsPerguntas(c).filter((q) => estadoDe(d, q.id) === "a_rever" || porLink(q.id).length).map((q) => ({
          versao: q.id, codigo: q.id, tema: q.tema, numero: ((d.correcoes || {})[q.id] || { numero: 1 }).numero, enunciado: q.enunciado, publicada: false,
          pedidos: ((d.revisoes || {})[q.id] || []).filter((r) => r.decisao === "alteracao")
            .map((r) => ({ revisor: ((d.utilizadores[r.revisor] || {}).perfil || {}).alcunha, comentario: r.comentario, criado_em: r.criado_em }))
            .concat(porLink(q.id).map((i) => ({ revisor: i.revisor_nome, comentario: i.comentario, criado_em: i.feita_em }))),
        })) };
      },

      async perguntaParaCorrigir(codigo) {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { erro: "Não tens acesso a isto." };
        const c = conteudoAtual(d);
        const q = todasAsPerguntas(c).find((x) => x.id === String(codigo).trim());
        if (!q) return { erro: "Pergunta não encontrada." };
        const e = c.explicacoes[q.id] || {};
        let k = 0;
        return { ok: true, pergunta: {
          versao: q.id, codigo: q.id, tema: q.tema, numero: ((d.correcoes || {})[q.id] || { numero: 1 }).numero, estado: estadoDe(d, q.id),
          tipo_cena: tipoCena(q), enunciado: q.enunciado, regra: e.explicacao || "", artigo: e.artigo || "", exemplo: e.exemplo || "",
          publicada: estadoDe(d, q.id) === "publicada",
          opcoes: q.opcoes.map(([texto, certa]) => ({ texto, correta: !!certa, explicacao: certa ? null : (e.erradas || {})[String(++k)] || null })),
          cena: q.cena ? { tipo: "ilustracao", descricao: q.cena } : tipoCena(q) === "fotografia" ? { tipo: "fotografia", prompt: q.imagem || "" } : null,
          pedidos: ((d.revisoes || {})[q.id] || []).filter((r) => r.decisao === "alteracao")
            .map((r) => ({ revisor: ((d.utilizadores[r.revisor] || {}).perfil || {}).alcunha, comentario: r.comentario, criado_em: r.criado_em }))
            .concat((d.importadas || []).filter((i) => i.codigo === q.id && i.estado === "por_confirmar" && i.decisao === "alteracao")
              .map((i) => ({ revisor: i.revisor_nome, comentario: i.comentario, criado_em: i.feita_em }))),
        } };
      },

      async corrigirPergunta(codigo, dados) {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { erro: "Não tens acesso a isto." };
        const t = (x) => String(x || "").trim();
        if (!t(dados.enunciado)) return { erro: "Falta o enunciado." };
        if (!t(dados.regra)) return { erro: "Falta a explicação (a regra)." };
        if (!t(dados.artigo)) return { erro: "Falta a base legal." };
        if (!t(dados.exemplo)) return { erro: "Falta o exemplo." };
        const ops = Array.isArray(dados.opcoes) ? dados.opcoes : [];
        if (ops.length < 2 || ops.length > 4) return { erro: "A pergunta tem de ter entre 2 e 4 respostas." };
        if (ops.some((o) => !t(o.texto))) return { erro: "Há uma resposta sem texto." };
        if (ops.some((o) => !o.correta && !t(o.explicacao))) return { erro: "Cada resposta errada precisa da sua ajuda." };
        if (ops.filter((o) => o.correta).length !== 1) return { erro: "Tem de haver exatamente uma resposta certa." };
        const anterior = (d.correcoes || {})[codigo] || { numero: 1 };
        const erradas = {}; let k = 0;
        for (const o of ops) if (!o.correta) erradas[String(++k)] = t(o.explicacao);
        d.correcoes = d.correcoes || {}; d.estados = d.estados || {}; d.revisoes = d.revisoes || {};
        d.correcoes[codigo] = { numero: anterior.numero + 1, autor: u.id, enunciado: t(dados.enunciado), regra: t(dados.regra), artigo: t(dados.artigo),
          exemplo: t(dados.exemplo), opcoes: ops.map((o) => [t(o.texto), !!o.correta]), erradas,
          cena: dados.cena && dados.cena.descricao !== undefined ? dados.cena.descricao : anterior.cena };
        d.estados[codigo] = "em_revisao"; d.revisoes[codigo] = [];
        for (const i of d.importadas || []) if (i.codigo === codigo && i.estado === "por_confirmar") i.estado = "ultrapassada";
        gravar(d);
        return { ok: true, versao: codigo };
      },

      // ---------- Links de revisão e resumo das revisões (as mesmas regras da migração 0009) ----------
      async criarLinkRevisao({ revisor, escola, perguntas, dias = 30 }) {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { erro: "Não tens acesso a isto." };
        const nome = String(revisor || "").trim();
        if (nome.length < 2 || nome.length > 80) return { erro: "Escreve o nome do instrutor." };
        if (!(dias >= 1 && dias <= 180)) return { erro: "O link vale entre 1 e 180 dias." };
        const pedidas = [...new Set((perguntas || []).map((p) => String(p).trim()).filter(Boolean))];
        const existem = new Set(todasAsPerguntas(conteudoAtual(d)).map((q) => q.id));
        const falta = pedidas.filter((p) => !existem.has(p));
        if (falta.length) return { erro: "Não existe a pergunta " + falta.join(", ") + "." };
        const token = id() + id();
        d.linksRevisao = d.linksRevisao || [];
        d.linksRevisao.push({ id: id(), token, revisor: nome, escola: String(escola || "").trim() || null, codigos: pedidas.length ? pedidas : null,
                              criado: agora(), expira: new Date(Date.now() + dias * 864e5).toISOString(), anulado: null, usado: null });
        registar(d, u, "criar_link_revisao", null); gravar(d);
        return { ok: true, token };
      },
      async linksDeRevisao() {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { ok: true, links: [] };
        const total = todasAsPerguntas(conteudoAtual(d)).length;
        return { ok: true, links: (d.linksRevisao || []).filter((l) => !l.anulado && l.expira > agora()).reverse().map((l) => ({
          link: l.id, revisor_nome: l.revisor, escola_nome: l.escola, codigos: l.codigos, total: l.codigos ? l.codigos.length : total,
          feitas: new Set((d.importadas || []).filter((i) => i.link === l.id && i.estado !== "descartada").map((i) => i.codigo)).size,
          criado_em: l.criado, expira_em: l.expira, usado_em: l.usado })) };
      },
      async anularLinkRevisao(link) {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { erro: "Não tens acesso a isto." };
        const l = (d.linksRevisao || []).find((x) => x.id === link && !x.anulado);
        if (!l) return { erro: "Este link já foi anulado." };
        l.anulado = agora(); registar(d, u, "anular_link_revisao", null); gravar(d);
        return { ok: true };
      },
      async perguntasDoLink(token) {
        const d = ler();
        const l = linkValido(d, token);
        if (!l) return { erro: LINK_INVALIDO, invalido: true };
        const c = conteudoAtual(d);
        return { ok: true, estado: "valido", revisor: l.revisor, escola: l.escola, expira_em: l.expira,
          perguntas: todasAsPerguntas(c).filter((q) => !l.codigos || l.codigos.includes(q.id)).map((q) => {
            const e = c.explicacoes[q.id] || {}; let k = 0;
            const minha = (d.importadas || []).filter((i) => i.link === l.id && i.codigo === q.id && i.numero === numeroDe(d, q.id) && ["por_confirmar", "confirmada"].includes(i.estado)).pop();
            return { versao: q.id + "@" + numeroDe(d, q.id), codigo: q.id, tema: q.tema, numero: numeroDe(d, q.id), tipo_cena: tipoCena(q),
              aberta: ["rascunho", "em_revisao", "a_rever"].includes(estadoDe(d, q.id)), enunciado: q.enunciado, regra: e.explicacao, artigo: e.artigo, exemplo: e.exemplo,
              opcoes: q.opcoes.map(([texto, certa]) => ({ texto, correta: !!certa, explicacao: certa ? null : (e.erradas || {})[String(++k)] || null })),
              cena: q.cena ? { tipo: "ilustracao", descricao: q.cena } : tipoCena(q) === "fotografia" ? { tipo: "fotografia", prompt: q.imagem.replace(/^Fotografia IA\s*·\s*/i, "") } : null,
              minha: minha ? { decisao: minha.decisao, comentario: minha.comentario, em: minha.feita_em } : null };
          }) };
      },
      async reverPorLink(token, versao, decisao, comentario) {
        const d = ler();
        const l = linkValido(d, token);
        if (!l) return { erro: LINK_INVALIDO };
        const [codigo, n] = String(versao).split("@");
        if (l.codigos && !l.codigos.includes(codigo)) return { erro: "Esta pergunta não faz parte do teu link." };
        if (Number(n) !== numeroDe(d, codigo)) return { erro: "O texto desta pergunta mudou. Recarrega a página para veres a versão nova." };
        if (!["rascunho", "em_revisao", "a_rever"].includes(estadoDe(d, codigo))) return { erro: "Esta versão já não está em revisão." };
        if (!["aprovada", "alteracao"].includes(decisao)) return { erro: "Decisão inválida." };
        const com = String(comentario || "").trim();
        if (decisao === "alteracao" && !com) return { erro: "Escreve o que tem de ser corrigido." };
        if (com.length > 2000) return { erro: "O comentário é demasiado comprido (máximo 2000 caracteres)." };
        d.importadas = (d.importadas || []).filter((i) => !(i.link === l.id && i.codigo === codigo && i.numero === Number(n) && i.estado === "por_confirmar"));
        d.importadas.push({ id: Date.now() + Math.random(), link: l.id, codigo, numero: Number(n), decisao, comentario: com || null, revisor_nome: l.revisor, escola: l.escola, feita_em: agora(), estado: "por_confirmar" });
        l.usado = agora(); gravar(d);
        return { ok: true };
      },
      async todasAsRevisoes() {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { ok: true, revisoes: [] };
        const temas = Object.fromEntries(todasAsPerguntas(conteudoAtual(d)).map((q) => [q.id, q.tema]));
        const conta = Object.entries(d.revisoes || {}).flatMap(([codigo, rs]) => rs.map((r) => ({ quando: r.criado_em, codigo, tema: temas[codigo], numero: numeroDe(d, codigo),
          decisao: r.decisao, comentario: r.comentario, revisor: ((d.utilizadores[r.revisor] || {}).perfil || {}).alcunha,
          escola: d.utilizadores[r.revisor] ? papeisDe(d, d.utilizadores[r.revisor]).map((p) => p.nomeEscola).join(", ") || null : null, origem: "conta", estado: "valida", importada: null })));
        const porLink = (d.importadas || []).filter((i) => ["por_confirmar", "ultrapassada"].includes(i.estado)).map((i) => ({ quando: i.feita_em, codigo: i.codigo, tema: temas[i.codigo], numero: i.numero,
          decisao: i.decisao, comentario: i.comentario, revisor: i.revisor_nome, escola: i.escola, origem: "link", estado: i.estado, importada: i.id }));
        return { ok: true, revisoes: [...conta, ...porLink].sort((a, b) => (a.quando < b.quando ? 1 : -1)) };
      },
      async resumoDaRevisao() {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { ok: true, resumo: { total: 0, publicadas: 0, a_corrigir: 0, aprovadas_por_confirmar: 0 } };
        const qs = todasAsPerguntas(conteudoAtual(d));
        const tem = (codigo, decisao) => (d.importadas || []).some((i) => i.codigo === codigo && i.estado === "por_confirmar" && i.decisao === decisao);
        return { ok: true, resumo: { total: qs.length, publicadas: qs.filter((q) => estadoDe(d, q.id) === "publicada").length,
          a_corrigir: qs.filter((q) => estadoDe(d, q.id) === "a_rever" || tem(q.id, "alteracao")).length,
          aprovadas_por_confirmar: qs.filter((q) => ["rascunho", "em_revisao"].includes(estadoDe(d, q.id)) && tem(q.id, "aprovada")).length } };
      },

      // Revisões por link: quem as fez confirma-as com login (no Supabase, também as importadas da folha).
      async revisoesPorConfirmar(codigo) {
        const d = ler(); const u = atual(d);
        if (!podeRever(d, u)) return { ok: true, revisoes: [] };
        return { ok: true, revisoes: (d.importadas || []).filter((i) => i.codigo === codigo && i.estado === "por_confirmar").map((i) => ({ id: i.id, decisao: i.decisao, comentario: i.comentario,
          revisor_nome: i.revisor_nome, feita_em: i.feita_em, confirmavel: i.numero === numeroDe(d, codigo) && ["rascunho", "em_revisao", "a_rever"].includes(estadoDe(d, codigo)) })) };
      },
      async revisoesImportadasPorConfirmar() {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { ok: true, revisoes: [] };
        return { ok: true, revisoes: (d.importadas || []).filter((i) => i.estado === "por_confirmar").map((i) => ({ id: i.id, codigo: i.codigo, decisao: i.decisao, comentario: i.comentario,
          revisor_nome: i.revisor_nome, feita_em: i.feita_em, texto_igual: i.numero === numeroDe(d, i.codigo) })) };
      },
      async confirmarRevisaoImportada(importada) {
        const i = (ler().importadas || []).find((x) => x.id === importada && x.estado === "por_confirmar");
        if (!i) return { erro: "Esta revisão já foi tratada." };
        if (i.numero !== numeroDe(ler(), i.codigo)) return { erro: "O texto mudou desde esta revisão. Revê a pergunta de novo." };
        const r = await this.rever(i.codigo, i.decisao, i.comentario);
        if (r.erro) return r;
        const d = ler(); d.importadas.find((x) => x.id === importada).estado = "confirmada"; gravar(d);
        return r;
      },
      async descartarRevisaoImportada(importada) {
        const d = ler(); const u = atual(d);
        if (!eConteudo(d, u)) return { erro: "Não tens acesso a isto." };
        const i = (d.importadas || []).find((x) => x.id === importada && x.estado === "por_confirmar");
        if (!i) return { erro: "Esta revisão já foi tratada." };
        i.estado = "descartada"; gravar(d); return { ok: true };
      },

      // ---------- Escolas, convites e painel ----------
      async escolasDaPlataforma() {
        const d = listas(ler()); const u = atual(d);
        if (!adminPlataforma(d, u)) return { ok: true, escolas: [] };
        return { ok: true, escolas: Object.values(d.escolas).map((e) => ({
          escola: e.id, nome: e.nome, nipc: e.nipc, estado: e.estado, criado_em: e.criado,
          alunos: d.inscricoes.filter((i) => i.escola === e.id && i.estado === "ativa").length,
          equipa: d.membros.filter((m) => m.escola === e.id && m.ativo).length,
          convites_pendentes: d.convites.filter((c) => c.escola === e.id && !c.aceite && c.expira > agora()).length,
        })).sort((a, b) => (a.criado_em < b.criado_em ? 1 : -1)) };
      },

      async criarEscola({ nome, nipc, emailAdmin }) {
        const d = listas(ler()); const u = atual(d);
        if (!adminPlataforma(d, u)) return { erro: "Não tens acesso a isto." };
        if (!String(nome || "").trim()) return { erro: "Falta o nome da escola." };
        const n = String(nipc || "").trim();
        if (!nipcValido(n)) return { erro: "NIPC inválido." };
        if (Object.values(d.escolas).some((e) => e.nipc === n)) return { erro: "Já existe uma escola com este NIPC." };
        const e = { id: id(), nome: String(nome).trim(), nipc: n, estado: "ativa", criado: agora(), opcao_secretaria_detalhe: false };
        d.escolas[e.id] = e;
        registar(d, u, "criar_escola", e.id);
        const c = criarConvite(d, u, e.id, emailAdmin, "admin");
        if (c.erro) { delete d.escolas[e.id]; return c; }
        gravar(d);
        return { ok: true, escola: e.id, token: c.token };
      },

      async convidarEquipa(escola, email, perfil) {
        const d = listas(ler()); const u = atual(d);
        if (!(membro(d, u, escola, ["admin"]) || adminPlataforma(d, u))) return { erro: "Não tens acesso a isto." };
        const r = criarConvite(d, u, escola, email, perfil);
        if (r.ok) gravar(d);
        return r;
      },

      async convitesDaEscola(escola) {
        const d = listas(ler()); const u = atual(d);
        if (!(membro(d, u, escola, ["admin"]) || adminPlataforma(d, u))) return { ok: true, convites: [] };
        return { ok: true, convites: d.convites.filter((c) => c.escola === escola && !c.aceite && c.expira > agora())
          .map((c) => ({ convite: c.id, email: c.email, perfil: c.perfil, criado_em: c.criado, expira_em: c.expira })).reverse() };
      },

      async anularConvite(convite) {
        const d = listas(ler()); const u = atual(d);
        const c = d.convites.find((x) => x.id === convite && !x.aceite);
        if (!c || !(membro(d, u, c.escola, ["admin"]) || adminPlataforma(d, u))) return { erro: "Não tens acesso a isto." };
        d.convites = d.convites.filter((x) => x !== c);
        registar(d, u, "anular_convite", c.escola); gravar(d);
        return { ok: true };
      },

      async verConvite(token) {
        const d = listas(ler()); const u = atual(d);
        const c = d.convites.find((x) => x.token === token);
        if (!c) return { erro: "Este convite não existe ou foi substituído por outro." };
        const e = d.escolas[c.escola] || {};
        return { ok: true, convite: { escola: e.nome, perfil: c.perfil, email: mascarar(c.email), meu: !!u && u.email === c.email,
          estado: c.aceite ? "aceite" : c.expira <= agora() ? "expirado" : e.estado !== "ativa" ? "escola_inativa" : "valido" } };
      },

      async aceitarConvite(token) {
        const d = listas(ler()); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const c = d.convites.find((x) => x.token === token);
        if (!c) return { erro: "Este convite não existe ou foi substituído por outro." };
        if (c.aceite) return { erro: "Este convite já foi usado." };
        if (c.expira <= agora()) return { erro: "Este convite expirou. Pede um novo à escola." };
        if (u.email !== c.email) return { erro: "Este convite é para outro email. Entra com a conta de " + mascarar(c.email) + "." };
        const e = d.escolas[c.escola];
        if (!e || e.estado !== "ativa") return { erro: "A escola não está ativa." };
        const m = d.membros.find((x) => x.escola === c.escola && x.utilizador === u.id);
        if (m) Object.assign(m, { perfil: c.perfil, ativo: true }); else d.membros.push({ escola: c.escola, utilizador: u.id, perfil: c.perfil, ativo: true });
        c.aceite = agora();
        registar(d, u, "aceitar_convite", c.escola); gravar(d); avisar("USER_UPDATED");
        return { ok: true, escola: c.escola, nome: e.nome, perfil: c.perfil };
      },

      async equipaDaEscola(escola) {
        const d = listas(ler()); const u = atual(d);
        if (!(membro(d, u, escola, ["admin"]) || adminPlataforma(d, u))) return { ok: true, equipa: [] };
        const ordem = (m) => (m.ativo ? 0 : 1) * 10 + NOMES_PERFIL.indexOf(m.perfil);
        return { ok: true, equipa: d.membros.filter((m) => m.escola === escola).sort((a, b) => ordem(a) - ordem(b)).map((m) => {
          const x = d.utilizadores[m.utilizador] || { perfil: {} };
          return { utilizador: m.utilizador, alcunha: x.perfil.alcunha, email: x.email, perfil: m.perfil, ativo: m.ativo,
                   licenca_instrutor: x.perfil.licenca_instrutor || null, licenca_confirmada_em: x.perfil.revisor_certificado ? (x.perfil.licenca_confirmada_em || agora()) : null };
        }) };
      },

      async desativarMembro(escola, utilizador) {
        const d = listas(ler()); const u = atual(d);
        if (!(membro(d, u, escola, ["admin"]) || adminPlataforma(d, u))) return { erro: "Não tens acesso a isto." };
        const m = d.membros.find((x) => x.escola === escola && x.utilizador === utilizador);
        if (!m) return { erro: "Esta pessoa não faz parte da equipa." };
        if (m.perfil === "admin" && m.ativo && d.membros.filter((x) => x.escola === escola && x.perfil === "admin" && x.ativo).length === 1)
          return { erro: "A escola ficaria sem administrador. Convida outro administrador primeiro." };
        m.ativo = false;
        d.atribuicoes = d.atribuicoes.filter((a) => !(a.escola === escola && a.instrutor === utilizador));
        registar(d, u, "desativar_membro", escola); gravar(d);
        return { ok: true };
      },

      async confirmarLicenca(instrutor) {
        const d = listas(ler()); const u = atual(d);
        if (!u || instrutor === u.id) return { erro: "Ninguém confirma a própria licença." };
        const m = d.membros.find((x) => x.utilizador === instrutor && x.ativo && ["instrutor", "revisor"].includes(x.perfil) && membro(d, u, x.escola, ["admin"]));
        if (!m) return { erro: "Não tens acesso a isto." };
        const x = d.utilizadores[instrutor];
        if (!String(x.perfil.licenca_instrutor || "").trim()) return { erro: "O instrutor ainda não indicou o número da licença." };
        Object.assign(x.perfil, { revisor_certificado: true, licenca_confirmada_em: agora() });
        registar(d, u, "confirmar_licenca", m.escola); gravar(d);
        return { ok: true };
      },

      async criarCodigoAlunos(escola, dias = 30) {
        const d = listas(ler()); const u = atual(d);
        if (!membro(d, u, escola, ["admin", "secretaria", "instrutor"])) return { erro: "Não tens acesso a isto." };
        if (!(dias >= 1 && dias <= 180)) return { erro: "O código vale entre 1 e 180 dias." };
        let c; do { c = novoCodigo(); } while (d.codigos[c]);
        d.codigos[c] = { codigo: c, escola, criado: agora(), expira: new Date(Date.now() + dias * 864e5).toISOString(), usos: 0, criadoPor: u.id, anulado: null };
        registar(d, u, "criar_codigo", escola); gravar(d);
        return { ok: true, codigo: c };
      },

      async codigosDaEscola(escola) {
        const d = listas(ler()); const u = atual(d);
        if (!membro(d, u, escola, ["admin", "secretaria", "instrutor"])) return { ok: true, codigos: [] };
        return { ok: true, codigos: Object.values(d.codigos).filter((k) => k.escola === escola && !k.anulado && k.expira > agora())
          .sort((a, b) => (a.criado < b.criado ? 1 : -1))
          .map((k) => ({ codigo: k.codigo, criado_em: k.criado, expira_em: k.expira, usos: k.usos, criado_por: ((d.utilizadores[k.criadoPor] || {}).perfil || {}).alcunha })) };
      },

      async anularCodigo(codigo) {
        const d = listas(ler()); const u = atual(d);
        const k = d.codigos[limparCodigo(codigo)];
        if (!k || k.anulado || !membro(d, u, k.escola, ["admin", "secretaria", "instrutor"])) return { erro: "Não tens acesso a isto." };
        k.anulado = agora(); registar(d, u, "anular_codigo", k.escola); gravar(d);
        return { ok: true };
      },

      async verCodigo(codigo) {
        const d = listas(ler());
        const k = d.codigos[limparCodigo(codigo)];
        if (!k) return { erro: "Este código não existe. Confirma-o com a tua escola." };
        const e = d.escolas[k.escola] || {};
        return { ok: true, escola: e.nome, estado: k.anulado || k.expira <= agora() ? "expirado" : e.estado !== "ativa" ? "escola_inativa" : "valido" };
      },

      async entrarNaEscola(codigo, partilhar = false) {
        const d = listas(ler()); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const k = d.codigos[limparCodigo(codigo)];
        if (!k) return { erro: "Este código não existe. Confirma-o com a tua escola." };
        if (k.anulado || k.expira <= agora()) return { erro: "Este código já não é válido. Pede um novo à tua escola." };
        const e = d.escolas[k.escola];
        if (!e || e.estado !== "ativa") return { erro: "A escola não está ativa." };
        if (d.membros.some((m) => m.escola === k.escola && m.utilizador === u.id && m.ativo)) return { erro: "Já fazes parte da equipa desta escola." };
        const atual2 = inscricaoAtiva(d, u.id);
        if (atual2 && atual2.escola !== k.escola) return { erro: "Já estás associado à escola " + (d.escolas[atual2.escola] || {}).nome + ". Para mudar, sai primeiro dessa escola na tua conta." };
        if (!atual2) {
          d.inscricoes.push({ aluno: u.id, escola: k.escola, estado: "ativa", partilha: !!partilhar, aceite: agora(), terminada: null });
          k.usos++; registar(d, u, "entrar_na_escola", k.escola); gravar(d); avisar("USER_UPDATED");
        }
        return { ok: true, escola: k.escola, nome: e.nome };
      },

      async partilharHistorico(partilhar) {
        const d = listas(ler()); const u = atual(d);
        const i = u && inscricaoAtiva(d, u.id);
        if (!i) return { erro: "Não estás associado a nenhuma escola." };
        i.partilha = !!partilhar; registar(d, u, "partilhar_historico", i.escola); gravar(d);
        return { ok: true };
      },

      async sairDaEscola() {
        const d = listas(ler()); const u = atual(d);
        const i = u && inscricaoAtiva(d, u.id);
        if (!i) return { erro: "Não estás associado a nenhuma escola." };
        Object.assign(i, { estado: "terminada", terminada: agora() });
        d.atribuicoes = d.atribuicoes.filter((a) => !(a.escola === i.escola && a.aluno === u.id));
        registar(d, u, "sair_da_escola", i.escola); gravar(d); avisar("USER_UPDATED");
        return { ok: true };
      },

      async alunosDaEscola(escola) {
        const d = listas(ler()); const u = atual(d);
        if (!membro(d, u, escola, ["admin", "secretaria", "instrutor", "revisor"])) return { ok: true, alunos: [] };
        const c = conteudoAtual(d);
        const disponiveis = c ? todasAsPerguntas(c).filter((q) => estadoDe(d, q.id) === "publicada").length : 0;
        const limite = new Date(Date.now() - 30 * 864e5).toISOString();
        return { ok: true, alunos: d.inscricoes.filter((i) => i.escola === escola && i.estado === "ativa").map((i) => {
          const x = d.utilizadores[i.aluno] || { perfil: {} };
          const a = d.atribuicoes.find((t) => t.escola === escola && t.aluno === i.aluno);
          const pode = podeVerAtividade(d, u, i.aluno, agora());
          const resp = pode ? (((d.progresso || {})[i.aluno] || { respostas: [] }).respostas).filter((r) => podeVerAtividade(d, u, i.aluno, r.em)) : [];
          const ultima = {}; for (const r of resp) ultima[r.codigo] = r.certa;
          const primeiras = resp.filter((r) => r.tentativa === 1 && r.em > limite);
          return { aluno: i.aluno, alcunha: x.perfil.alcunha, desde: i.aceite, partilha_historico: i.partilha,
                   instrutor: a ? a.instrutor : null, instrutor_alcunha: a ? ((d.utilizadores[a.instrutor] || {}).perfil || {}).alcunha : null,
                   pode_ver: pode, disponiveis,
                   ultima_atividade: pode ? ([...(resp.length ? [resp[resp.length - 1].em] : []),
                     ...(((d.treino || {})[i.aluno] || { simulador: [], missoes: [] }).simulador.concat(((d.treino || {})[i.aluno] || { missoes: [] }).missoes)
                       .filter((x) => podeVerAtividade(d, u, i.aluno, x.criado_em)).map((x) => x.criado_em))].sort().pop() || null) : null,
                   respondidas: pode ? Object.keys(ultima).length : null,
                   dominadas: pode ? Object.values(ultima).filter(Boolean).length : null,
                   pct_30_dias: pode && primeiras.length ? Math.round((100 * primeiras.filter((r) => r.certa).length) / primeiras.length) : null };
        }).sort((a, b) => String(a.alcunha).localeCompare(String(b.alcunha))) };
      },

      async fichaAluno(aluno) {
        const d = listas(ler()); const u = atual(d);
        if (!u || aluno === u.id || !podeVerAtividade(d, u, aluno, agora())) return { erro: "Não tens acesso a isto." };
        const i = inscricaoAtiva(d, aluno);
        registar(d, u, "ver_aluno", i.escola, { aluno }); gravar(d);
        const c = conteudoAtual(d) || { banco: [], semCena: [] };
        const qs = todasAsPerguntas(c);
        const p = (d.progresso || {})[aluno] || { sessoes: {}, respostas: [] };
        const resp = p.respostas.filter((r) => podeVerAtividade(d, u, aluno, r.em));
        const ultima = {}; for (const r of resp) ultima[r.codigo] = r;
        const temas = new Map();
        for (const q of qs) {
          const n = numeros(q.id)[0];
          if (!temas.has(n)) temas.set(n, { tema_n: n, nome: q.tema, disponiveis: 0, respondidas: 0, dominadas: 0 });
          const t = temas.get(n);
          if (estadoDe(d, q.id) === "publicada") t.disponiveis++;
          if (ultima[q.id]) { t.respondidas++; if (ultima[q.id].certa) t.dominadas++; }
        }
        const a = d.atribuicoes.find((t) => t.escola === i.escola && t.aluno === aluno);
        const x = d.utilizadores[aluno];
        return { ok: true, ficha: {
          aluno, alcunha: x.perfil.alcunha, desde: i.aceite, partilha_historico: i.partilha,
          instrutor: a ? ((d.utilizadores[a.instrutor] || {}).perfil || {}).alcunha : null,
          temas: [...temas.values()],
          a_rever: Object.values(ultima).filter((r) => !r.certa).sort((m, n) => (m.em < n.em ? 1 : -1))
            .map((r) => ({ codigo: r.codigo, enunciado: (qs.find((q) => q.id === r.codigo) || {}).enunciado, quando: r.em })),
          sessoes: Object.entries(p.sessoes).filter(([sid, s]) => podeVerAtividade(d, u, aluno, s.inicio) && resp.some((r) => r.sessao === sid))
            .sort((m, n) => (m[1].inicio < n[1].inicio ? 1 : -1)).slice(0, 20)
            .map(([sid, s]) => ({ inicio: s.inicio, tema: (temas.get(Number(String(s.nivel).replace("tema-", ""))) || {}).nome || null,
                                  respostas: resp.filter((r) => r.sessao === sid).length, pct: s.pct })),
        } };
      },

      async atribuirInstrutor(aluno, instrutor) {
        const d = listas(ler()); const u = atual(d);
        const i = inscricaoAtiva(d, aluno);
        if (!i || !membro(d, u, i.escola, ["admin"])) return { erro: "Não tens acesso a isto." };
        if (instrutor && !d.membros.some((m) => m.escola === i.escola && m.utilizador === instrutor && m.ativo && ["instrutor", "revisor"].includes(m.perfil)))
          return { erro: "Escolhe um instrutor da equipa." };
        d.atribuicoes = d.atribuicoes.filter((a) => !(a.escola === i.escola && a.aluno === aluno));
        if (instrutor) d.atribuicoes.push({ escola: i.escola, instrutor, aluno });
        registar(d, u, "atribuir_instrutor", i.escola); gravar(d);
        return { ok: true };
      },

      async consultasAoMeuProgresso() {
        const d = listas(ler()); const u = atual(d);
        if (!u) return { ok: true, consultas: [] };
        return { ok: true, consultas: d.auditoria.filter((a) => a.acao === "ver_aluno" && a.aluno === u.id).reverse().slice(0, 100)
          .map((a) => ({ quando: a.em, quem: ((d.utilizadores[a.actor] || {}).perfil || {}).alcunha, escola: (d.escolas[a.escola] || {}).nome })) };
      },

      aoMudar(f) { ouvintes.add(f); return () => ouvintes.delete(f); },

      // Só no modo local: atalhos para experimentar os vários tipos de conta.
      demo: {
        // A escola de demonstração existe sempre que um atalho precisa dela.
        tornarInstrutor() { this._papel("instrutor"); },
        tornarAdminEscola() { this._papel("admin"); },
        _papel(perfil) {
          const d = listas(ler()); const u = atual(d); if (!u) return;
          d.escolas[ESCOLA_DEMO.id] = d.escolas[ESCOLA_DEMO.id] || { ...ESCOLA_DEMO, nipc: "999999990", estado: "ativa", criado: agora(), opcao_secretaria_detalhe: false };
          const m = d.membros.find((x) => x.escola === ESCOLA_DEMO.id && x.utilizador === u.id);
          if (m) Object.assign(m, { perfil, ativo: true }); else d.membros.push({ escola: ESCOLA_DEMO.id, utilizador: u.id, perfil, ativo: true });
          gravar(d); avisar("USER_UPDATED");
        },
        tornarAdminPlataforma() {
          const d = ler(); const u = atual(d); if (!u) return;
          u.perfil.papel_plataforma = "admin"; gravar(d); avisar("USER_UPDATED");
        },
        confirmarLicenca() {   // no Supabase quem confirma é o administrador da escola
          const d = ler(); const u = atual(d); if (!u) return;
          if (!u.perfil.licenca_instrutor) u.perfil.licenca_instrutor = "DEMO-0001";
          u.perfil.revisor_certificado = true; gravar(d); avisar("USER_UPDATED");
        },
        associarEscola() {
          const d = listas(ler()); const u = atual(d); if (!u) return;
          d.escolas[ESCOLA_DEMO.id] = d.escolas[ESCOLA_DEMO.id] || { ...ESCOLA_DEMO, nipc: "999999990", estado: "ativa", criado: agora(), opcao_secretaria_detalhe: false };
          if (!inscricaoAtiva(d, u.id)) d.inscricoes.push({ aluno: u.id, escola: ESCOLA_DEMO.id, estado: "ativa", partilha: false, aceite: agora(), terminada: null });
          gravar(d); avisar("USER_UPDATED");
        },
        publicarTodas() {   // simula a revisão feita: todas as perguntas ficam disponíveis no percurso
          const d = ler(); d.estados = d.estados || {};
          const c = conteudoAtual(d); if (!c) return;
          for (const q of todasAsPerguntas(c)) d.estados[q.id] = "publicada";
          gravar(d); avisar("USER_UPDATED");
        },
        voltarAluno() {
          const d = listas(ler()); const u = atual(d); if (!u) return;
          d.membros = d.membros.filter((m) => m.utilizador !== u.id);
          for (const i of d.inscricoes) if (i.aluno === u.id && i.estado === "ativa") Object.assign(i, { estado: "terminada", terminada: agora() });
          u.perfil.papel_plataforma = null;
          gravar(d); avisar("USER_UPDATED");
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
