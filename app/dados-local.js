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
                    versao_termos: versaoTermos, licenca_instrutor: null, revisor_certificado: false, papel_plataforma: null },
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
          id: u.id, email: u.email, perfil: { ...u.perfil },
          papeis: u.papeis.map((p) => ({ ...p })),
          escolaAluno: u.escolaAluno ? { ...u.escolaAluno } : null,
          aal: d.sessao.aal,
          fatores: u.fatores.filter((f) => f.estado === "verified").map((f) => ({ id: f.id, nome: f.nome, criado_em: f.criado_em })),
        };
      },

      async alterarPerfil(campos) {
        const d = ler(); const u = atual(d);
        if (!u) return { erro: "Sessão terminada." };
        const permitidos = ["alcunha", "licenca_instrutor", "declara_16_anos", "aceitou_termos_em", "versao_termos"];
        for (const k of Object.keys(campos)) if (!permitidos.includes(k)) return { erro: "Campo não permitido: " + k };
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

      aoMudar(f) { ouvintes.add(f); return () => ouvintes.delete(f); },

      // Só no modo local: atalhos para experimentar os vários tipos de conta.
      demo: {
        tornarInstrutor() {
          const d = ler(); const u = atual(d); if (!u) return;
          if (!u.papeis.length) u.papeis.push({ escola: ESCOLA_DEMO.id, nomeEscola: ESCOLA_DEMO.nome, perfil: "instrutor" });
          gravar(d); avisar("USER_UPDATED");
        },
        associarEscola() {
          const d = ler(); const u = atual(d); if (!u) return;
          u.escolaAluno = { id: ESCOLA_DEMO.id, nome: ESCOLA_DEMO.nome };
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
