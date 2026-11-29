/* CartaX · adaptador Supabase: contas reais no Supabase Auth e dados na base de dados.
   Só usa a chave pública (anon), feita para estar no browser; o que cada pessoa pode
   ler e escrever é decidido pelas regras de acesso da base de dados
   (supabase/migrations/0002_contas_mfa.sql). */
(function (raiz) {
  "use strict";

  // Mensagens do Supabase Auth em português, para o aluno perceber o que fazer.
  function traduzir(erro) {
    const m = String((erro && (erro.message || erro.msg)) || erro || "");
    if (/already registered|already been registered/i.test(m)) return "Já existe uma conta com este email.";
    if (/invalid login credentials/i.test(m)) return "Email ou password errados.";
    if (/email not confirmed/i.test(m)) return "Ainda não confirmaste o email. Abre o link que te enviámos.";
    if (/password should be at least|weak password/i.test(m)) return "A password é demasiado fraca. Usa pelo menos 8 caracteres, com letras e números.";
    if (/16 anos/i.test(m)) return "É preciso ter 16 anos ou mais para criar conta.";
    if (/termos/i.test(m)) return "É preciso aceitar os termos de utilização.";
    if (/database error saving new user/i.test(m)) return "Não foi possível criar a conta. Confirma a idade e os termos e tenta de novo.";
    if (/invalid totp|invalid code|expired/i.test(m)) return "Código errado ou expirado. Experimenta o código que aparece agora na app.";
    if (/rate limit|too many/i.test(m)) return "Demasiadas tentativas. Espera um pouco e tenta de novo.";
    if (/aal2|assurance level/i.test(m)) return "Confirma primeiro com um código da app autenticadora.";
    if (/sem acesso/i.test(m)) return "Não tens acesso a isto. Confirma que entraste com o código da app autenticadora e que a tua escola está ativa.";
    if (/could not find the function|PGRST202/i.test(m)) return "A base de dados ainda não tem a revisão. Corre o script 0003 no SQL Editor do Supabase.";
    if (/já não está em revisão|corrigido|escreveu|Decisão inválida|não encontrada/i.test(m)) return m;
    return m || "Ocorreu um erro. Tenta de novo.";
  }

  function criar({ url, chave, cliente } = {}) {
    const sb = cliente || raiz.supabase.createClient(url, chave, {
      auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true },
    });
    const enderecoApp = () => (raiz.location ? raiz.location.origin + raiz.location.pathname : "");

    return {
      modo: "supabase",
      cliente: sb,

      // A base de dados já tem as tabelas da CartaX (migrações 0001 e 0002)?
      async verificarBase() {
        const { error } = await sb.from("profiles").select("id", { head: true, count: "exact" }).limit(1);
        if (!error) return { ok: true };
        if (/PGRST205|42P01|could not find the table|does not exist/i.test((error.code || "") + " " + (error.message || ""))) {
          return { erro: "A base de dados ainda não tem as tabelas da CartaX. Corre os scripts 0001 e 0002 no SQL Editor do Supabase." };
        }
        return { erro: "Não foi possível ligar ao servidor. Verifica a ligação à internet e recarrega a página." };
      },

      async registar({ email, password, alcunha, declara16, aceitaTermos, versaoTermos }) {
        const { data, error } = await sb.auth.signUp({
          email: String(email).trim(), password,
          options: {
            data: { alcunha: alcunha.trim(), declara_16_anos: !!declara16,
                    aceitou_termos_em: aceitaTermos ? new Date().toISOString() : "", versao_termos: versaoTermos },
            emailRedirectTo: enderecoApp(),
          },
        });
        if (error) return { erro: traduzir(error) };
        // Com a confirmação de email ligada, o Supabase não devolve sessão até o aluno abrir o link.
        return { ok: true, confirmarEmail: !data.session };
      },

      async entrar({ email, password }) {
        const { error } = await sb.auth.signInWithPassword({ email: String(email).trim(), password });
        return error ? { erro: traduzir(error) } : { ok: true };
      },

      async sair() { await sb.auth.signOut(); },

      async sessao() {
        const { data: { session } } = await sb.auth.getSession();
        if (!session) return null;
        const u = session.user;
        const [perfil, papeis, insc, nivel, fatores] = await Promise.all([
          sb.from("profiles").select("alcunha, declara_16_anos, aceitou_termos_em, versao_termos, licenca_instrutor, revisor_certificado, papel_plataforma").eq("id", u.id).maybeSingle(),
          sb.from("school_members").select("perfil, school_id, schools(nome)").eq("user_id", u.id).eq("ativo", true),
          sb.from("enrollments").select("school_id, schools(nome)").eq("student_id", u.id).eq("estado", "ativa").maybeSingle(),
          sb.auth.mfa.getAuthenticatorAssuranceLevel(),
          sb.auth.mfa.listFactors(),
        ]);
        return {
          id: u.id, email: u.email,
          perfil: perfil.data || { alcunha: "", declara_16_anos: false },
          papeis: (papeis.data || []).map((p) => ({ escola: p.school_id, nomeEscola: p.schools && p.schools.nome, perfil: p.perfil })),
          escolaAluno: insc.data ? { id: insc.data.school_id, nome: insc.data.schools && insc.data.schools.nome } : null,
          aal: (nivel.data && nivel.data.currentLevel) || "aal1",
          fatores: ((fatores.data && fatores.data.totp) || []).map((f) => ({ id: f.id, nome: f.friendly_name, criado_em: f.created_at })),
        };
      },

      async alterarPerfil(campos) {
        const { data: { user } } = await sb.auth.getUser();
        if (!user) return { erro: "Sessão terminada." };
        const { error } = await sb.from("profiles").update(campos).eq("id", user.id);
        return error ? { erro: traduzir(error) } : { ok: true };
      },

      async mfaInscrever(nome) {
        // Apaga inscrições que ficaram a meio (o Supabase não aceita duas com o mesmo nome).
        const lista = await sb.auth.mfa.listFactors();
        for (const f of (lista.data && lista.data.all) || []) {
          if (f.factor_type === "totp" && f.status === "unverified") await sb.auth.mfa.unenroll({ factorId: f.id });
        }
        const { data, error } = await sb.auth.mfa.enroll({
          factorType: "totp", issuer: "CartaX",
          friendlyName: (nome || "App autenticadora") + " · " + new Date().toISOString().slice(0, 16).replace("T", " "),
        });
        if (error) return { erro: traduzir(error) };
        return { ok: true, id: data.id, segredo: data.totp.secret, uri: data.totp.uri, qr: data.totp.qr_code };
      },

      async mfaVerificar(fatorId, codigo) {
        const { error } = await sb.auth.mfa.challengeAndVerify({ factorId: fatorId, code: String(codigo).replace(/\s/g, "") });
        return error ? { erro: traduzir(error) } : { ok: true };
      },

      async mfaRemover(fatorId) {
        const { error } = await sb.auth.mfa.unenroll({ factorId: fatorId });
        if (error) return { erro: traduzir(error) };
        await sb.auth.refreshSession();
        return { ok: true };
      },

      async recuperarPassword(email) {
        const { error } = await sb.auth.resetPasswordForEmail(String(email).trim(), { redirectTo: enderecoApp() + "#nova-password" });
        return error ? { erro: traduzir(error) } : { ok: true };
      },

      async novaPassword(password) {
        const { error } = await sb.auth.updateUser({ password });
        return error ? { erro: traduzir(error) } : { ok: true };
      },

      // ---------- Revisão das perguntas (funções da migração 0003) ----------
      async listaRevisao() {
        const { data, error } = await sb.rpc("lista_revisao");
        return error ? { erro: traduzir(error) } : { ok: true, lista: data || [] };
      },

      async perguntaParaRever(versao) {
        const { data, error } = await sb.rpc("pergunta_para_rever", { versao });
        if (error) return { erro: traduzir(error) };
        return data ? { ok: true, pergunta: data } : { erro: "Pergunta não encontrada." };
      },

      async rever(versao, decisao, comentario) {
        const { data, error } = await sb.rpc("rever_pergunta", { versao, decisao, comentario: comentario || null });
        return error ? { erro: traduzir(error) } : { ok: true, resultado: data };
      },

      aoMudar(f) {
        const { data } = sb.auth.onAuthStateChange((evento) => f(evento));
        return () => data.subscription.unsubscribe();
      },

      demo: null,
    };
  }

  const api = { criar, traduzir };
  raiz.CartaXDadosSupabase = api;
  if (typeof module === "object" && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
