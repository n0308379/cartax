/* CartaX · liga a ficha de revisão à base de dados (Supabase), sem login.
   A CartaX cria um link pessoal para cada instrutor (app → Plataforma CartaX → Revisões).
   Com o link (ficha.html?r=…), a ficha mostra as perguntas da base de dados e grava lá cada decisão,
   por confirmar (migração 0009). Sem link, a ficha só mostra as perguntas e manda para a app, com login.
   ?modo=local usa os dados guardados neste browser (para testar). */
(function () {
  "use strict";
  const CHAVE = "cartax.linkRevisao";
  const cfg = window.CARTAX_CONFIG || {};
  const q = new URLSearchParams(location.search);
  const local = q.get("modo") === "local";
  const lembrar = (t) => { try { if (t) localStorage.setItem(CHAVE, t); else localStorage.removeItem(CHAVE); } catch (e) { /* sem armazenamento: vale até fechar a página */ } };

  // O token sai do endereço, para não ficar à vista nem ir atrás quando se partilha a página.
  let token = q.get("r");
  if (token) {
    lembrar(token); q.delete("r");
    history.replaceState(null, "", location.pathname + (q.toString() ? "?" + q : ""));
  } else { try { token = localStorage.getItem(CHAVE); } catch (e) { token = null; } }

  const carregar = (src) => new Promise((ok, falha) => { const s = document.createElement("script"); s.src = src; s.onload = ok; s.onerror = falha; document.head.appendChild(s); });
  let pronto = null;
  function dados() {
    if (!pronto) pronto = (async () => {
      if (local) { await carregar("../app/totp.js"); await carregar("../app/dados-local.js"); return window.CartaXDadosLocal.criar(); }
      const S = window.CartaXDadosSupabase;
      return S.criar({ cliente: S.clienteSemLogin(cfg.supabaseUrl, cfg.supabaseKey || cfg.supabaseAnonKey) });
    })();
    return pronto;
  }

  window.CartaXRevisao = {
    local,
    temLink: () => !!token,
    async abrir() {
      const r = await (await dados()).perguntasDoLink(token);
      if (r.invalido) { token = null; lembrar(null); }
      return r;
    },
    async rever(versao, decisao, comentario) { return (await dados()).reverPorLink(token, versao, decisao, comentario); },
    endereco: (codigo) => location.pathname + "?" + (local ? "modo=local&" : "") + (codigo ? "q=" + encodeURIComponent(codigo) : ""),
    naApp: (codigo) => "../app/?" + (local ? "modo=local&" : "") + "rever=" + encodeURIComponent(codigo),
  };
})();
