/* CartaX · liga o protótipo (simulador «Ao volante» e missões «Vê o perigo») à conta da app.
   Com a sessão iniciada na app, o resultado de cada volta ou missão fica na conta do aluno
   (migração 0007) e a escola acompanha-o no painel. Sem sessão, nada sai do aparelho.
   Só carrega o cliente do Supabase quando há uma sessão guardada neste browser.
   ?modo=local usa as contas locais da app (para testar). */
(function () {
  "use strict";
  const cfg = window.CARTAX_CONFIG || {};
  const base = (document.currentScript && document.currentScript.src.replace(/[^/]*$/, "")) || "app/";
  const local = new URLSearchParams(location.search).get("modo") === "local" || !(cfg.supabaseUrl && (cfg.supabaseKey || cfg.supabaseAnonKey));
  let pronto = null;

  const temSessaoGuardada = () => {
    try { for (let i = 0; i < localStorage.length; i++) if (/^sb-.+-auth-token$/.test(localStorage.key(i))) return true; } catch (e) { /* sem acesso */ }
    return false;
  };
  const carregar = (src) => new Promise((ok, falha) => {
    if ([...document.scripts].some((s) => s.src === src)) return ok();
    const s = document.createElement("script"); s.src = src; s.onload = ok; s.onerror = falha; document.head.appendChild(s);
  });

  function dados() {
    if (!pronto) pronto = (async () => {
      if (local) {
        await carregar(base + "totp.js"); await carregar(base + "dados-local.js");
        return window.CartaXDadosLocal.criar();
      }
      if (!temSessaoGuardada()) return null;
      await carregar(base + "vendor/supabase-2.119.0.js"); await carregar(base + "dados-supabase.js");
      return window.CartaXDadosSupabase.criar({ url: cfg.supabaseUrl, chave: cfg.supabaseKey || cfg.supabaseAnonKey });
    })().catch(() => null);
    return pronto;
  }

  async function registar(tipo, resultado) {
    try {
      const d = await dados();
      const s = d && (await d.sessao());
      if (!s) return { semConta: true, app: base };
      const r = tipo === "simulador" ? await d.registarSimulador(resultado) : await d.registarMissao(resultado);
      return r.erro ? { erro: r.erro } : { ok: true, alcunha: s.perfil.alcunha };
    } catch (e) {
      return { erro: "Não foi possível guardar na tua conta. Verifica a ligação à internet." };
    }
  }

  window.CartaXConta = {
    registarSimulador: (r) => registar("simulador", r),
    registarMissao: (r) => registar("missao", r),
    // Texto curto para o ecrã do resultado.
    nota(r) {
      if (r.ok) return { texto: "Guardado na tua conta.", tipo: "ok" };
      if (r.semConta) return { texto: "Entra na tua conta para guardar o treino e a tua escola o acompanhar.", link: r.app, tipo: "info" };
      return { texto: r.erro, tipo: "erro" };
    },
  };
})();
