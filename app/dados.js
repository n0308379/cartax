/* CartaX · camada de dados da app. Escolhe o adaptador:
   - Supabase, se app/config.js tiver o URL e a chave pública do projeto;
   - local (contas guardadas neste browser), se não tiver. Serve para desenvolver sem servidor.
   Os ecrãs só usam esta interface e as regras comuns daqui. */
(function (raiz) {
  "use strict";
  const VERSAO_TERMOS = "2026-11-rascunho";

  // Validação do registo, igual nos dois modos (a base de dados volta a verificar a idade e os termos).
  function validarRegisto({ email, password, alcunha, declara16, aceitaTermos }) {
    const erros = {};
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(String(email || "").trim())) erros.email = "Escreve um email válido.";
    if (String(password || "").length < 8 || !/[A-Za-z]/.test(password) || !/\d/.test(password)) erros.password = "Usa pelo menos 8 caracteres, com letras e números.";
    const a = String(alcunha || "").trim();
    if (a.length < 2 || a.length > 30) erros.alcunha = "Escolhe uma alcunha entre 2 e 30 caracteres.";
    if (!declara16) erros.declara16 = "A CartaX é para quem tem 16 anos ou mais.";
    if (!aceitaTermos) erros.aceitaTermos = "Para criar conta, aceita os termos de utilização.";
    return erros;
  }

  // Faz parte da equipa de uma escola ou da plataforma? Nesse caso o segundo fator é obrigatório.
  const eEquipa = (s) => !!s && ((s.papeis && s.papeis.length > 0) || !!(s.perfil && s.perfil.papel_plataforma));

  // O que falta quanto ao segundo fator:
  //  'confirmar' - tem app autenticadora registada, mas esta sessão ainda não foi confirmada com um código;
  //  'inscrever' - é da equipa e ainda não registou a app autenticadora (obrigatório);
  //  null        - nada a fazer.
  function segundoFator(s) {
    if (!s) return null;
    if (s.fatores.length > 0 && s.aal !== "aal2") return "confirmar";
    if (eEquipa(s) && s.fatores.length === 0) return "inscrever";
    return null;
  }

  // Versão da app: associado a uma escola parceira, versão para escolas; senão, versão grátis (BR-70, BR-71, BR-73).
  const versao = (s) => (s && s.escolaAluno ? "escola" : "gratis");

  // Perfil por completar (por exemplo, quem entrou pelo Google e ainda não declarou a idade nem aceitou os termos).
  const perfilPorCompletar = (s) => !!s && (!s.perfil.declara_16_anos || !s.perfil.aceitou_termos_em);

  function criar(config = raiz.CARTAX_CONFIG || {}) {
    const chave = config.supabaseKey || config.supabaseAnonKey;   // chave publicável (ou a antiga anon)
    if (config.supabaseUrl && chave && raiz.CartaXDadosSupabase && raiz.supabase) {
      return raiz.CartaXDadosSupabase.criar({ url: config.supabaseUrl, chave });
    }
    return raiz.CartaXDadosLocal.criar();
  }

  const api = { criar, validarRegisto, segundoFator, versao, eEquipa, perfilPorCompletar, VERSAO_TERMOS };
  raiz.CartaXDados = api;
  if (typeof module === "object" && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
