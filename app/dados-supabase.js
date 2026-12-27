/* CartaX · adaptador Supabase: contas reais no Supabase Auth e dados na base de dados.
   Só usa a chave publicável, feita para estar no browser; o que cada pessoa pode
   ler e escrever é decidido pelas regras de acesso da base de dados
   (supabase/migrations/0002_contas_mfa.sql). */
(function (raiz) {
  "use strict";

  // Mensagens do Supabase Auth em português, para o aluno perceber o que fazer.
  function traduzir(erro, opcoes = {}) {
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
    if (/sem acesso/i.test(m) && opcoes.sessaoDePratica) return "Esta sessão já terminou. Volta ao percurso e começa outra.";
    if (/sem acesso/i.test(m)) return "Não tens acesso a isto. Confirma que entraste com o código da app autenticadora e que a tua escola está ativa.";
    if (/could not find the function|PGRST202/i.test(m)) {
      const script = /perguntas_do_link|rever_por_link|link_revisao|links_de_revisao|todas_as_revisoes|resumo_da_revisao/.test(m) ? ["os links de revisão", "0009"]
        : /exportar_os_meus_dados|apagar_a_minha_conta|porque_nao_apagar/.test(m) ? ["os teus dados", "0008"]
        : /registar_simulador|registar_missao|treino_do_aluno/.test(m) ? ["o simulador e as missões", "0007"]
        : /pedidos_de_correcao|corrigir|revisoes_por_confirmar|revisao_importada|revisoes_importadas/.test(m) ? ["as correções", "0006"]
        : /criar_escola|escolas_da_plataforma|convid|convite|equipa_da_escola|desativar_membro|codigo|entrar_na_escola|sair_da_escola|partilhar_historico|alunos_da_escola|ficha_aluno|atribuir_instrutor|consultas_ao_meu/.test(m) ? ["as escolas", "0005"]
        : /percurso|perguntas_do_tema|iniciar_sessao|responder|terminar_sessao/.test(m) ? ["o percurso", "0004"] : ["a revisão", "0003"];
      return "A base de dados ainda não tem " + script[0] + ". Corre o script " + script[1] + " no SQL Editor do Supabase.";
    }
    if (/já não está em revisão|corrigido|escreveu|Decisão inválida|não encontrada|não está disponível|Resposta inválida/i.test(m)) return m;
    return m || "Ocorreu um erro. Tenta de novo.";
  }

  const LINK_INVALIDO = "Este link de revisão já não é válido. Pede um novo à CartaX.";

  // Cliente mínimo para páginas sem login: só chama funções da base de dados, com a chave publicável.
  function clienteSemLogin(url, chave) {
    return { async rpc(nome, args) {
      try {
        const r = await fetch(url + "/rest/v1/rpc/" + nome, { method: "POST", headers: { apikey: chave, "Content-Type": "application/json" }, body: JSON.stringify(args || {}) });
        const corpo = await r.text(); const j = corpo ? JSON.parse(corpo) : null;
        return r.ok ? { data: j, error: null } : { data: null, error: j || { message: "Erro " + r.status } };
      } catch (e) { return { data: null, error: { message: "Não foi possível ligar ao servidor. Verifica a ligação à internet e tenta outra vez." } }; }
    } };
  }

  function criar({ url, chave, cliente } = {}) {
    const sb = cliente || raiz.supabase.createClient(url, chave, {
      auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true },
    });
    // Chamadas às funções da base de dados: { erro } ou { data }.
    async function chamar(nome, args) {
      const { data, error } = await sb.rpc(nome, args);
      return error ? { erro: traduzir(error) } : { data };
    }
    const lista = async (nome, args, campo) => { const r = await chamar(nome, args); return r.erro ? r : { ok: true, [campo]: r.data || [] }; };
    const feito = async (nome, args) => { const r = await chamar(nome, args); return r.erro ? r : { ok: true }; };

    // O perfil, com a língua preferida (migração 0004). Sem a 0004, lê o resto e fica em português.
    const CAMPOS_PERFIL = "alcunha, declara_16_anos, aceitou_termos_em, versao_termos, licenca_instrutor, revisor_certificado, papel_plataforma";
    async function lerPerfil(id) {
      const r = await sb.from("profiles").select(CAMPOS_PERFIL + ", lingua").eq("id", id).maybeSingle();
      if (!r.error) return r;
      const s = await sb.from("profiles").select(CAMPOS_PERFIL).eq("id", id).maybeSingle();
      return { ...s, data: s.data ? { ...s.data, lingua: "pt" } : s.data };
    }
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
          lerPerfil(u.id),
          sb.from("school_members").select("perfil, school_id, schools(nome)").eq("user_id", u.id).eq("ativo", true),
          sb.from("enrollments").select("school_id, aceite_em, partilha_historico, schools(nome)").eq("student_id", u.id).eq("estado", "ativa").maybeSingle(),
          sb.auth.mfa.getAuthenticatorAssuranceLevel(),
          sb.auth.mfa.listFactors(),
        ]);
        return {
          id: u.id, email: u.email,
          perfil: perfil.data ? { lingua: "pt", ...perfil.data } : { alcunha: "", declara_16_anos: false, lingua: "pt" },
          papeis: (papeis.data || []).map((p) => ({ escola: p.school_id, nomeEscola: p.schools && p.schools.nome, perfil: p.perfil })),
          escolaAluno: insc.data ? { id: insc.data.school_id, nome: insc.data.schools && insc.data.schools.nome,
                                     desde: insc.data.aceite_em, partilha_historico: !!insc.data.partilha_historico } : null,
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

      // ---------- Percurso (funções da migração 0004) ----------
      // A correção é feita na base de dados: o browser só recebe a resposta certa depois de o aluno responder.
      async percurso() {
        const { data, error } = await sb.rpc("percurso");
        return error ? { erro: traduzir(error) } : { ok: true, temas: data || [] };
      },

      async perguntasDoTema(nivel, lingua = "pt") {
        const { data, error } = await sb.rpc("perguntas_do_tema", { nivel, lingua_pedida: lingua });
        return error ? { erro: traduzir(error) } : { ok: true, perguntas: data || [] };
      },

      async iniciarSessao(nivel) {
        const { data, error } = await sb.rpc("iniciar_sessao", { nivel });
        return error ? { erro: traduzir(error) } : { ok: true, sessao: data };
      },

      async responder(sessao, versao, opcao, lingua = "pt") {
        const { data, error } = await sb.rpc("responder", { sessao, versao, opcao, lingua_pedida: lingua });
        return error ? { erro: traduzir(error, { sessaoDePratica: true }) } : { ok: true, ...data };
      },

      async terminarSessao(sessao) {
        const { data, error } = await sb.rpc("terminar_sessao", { sessao });
        return error ? { erro: traduzir(error, { sessaoDePratica: true }) } : { ok: true, pct: data == null ? null : Number(data) };
      },

      // ---------- Os meus dados (RGPD, funções da migração 0008) ----------
      async exportarOsMeusDados() {
        const r = await chamar("exportar_os_meus_dados", {});
        return r.erro ? r : { ok: true, dados: r.data };
      },
      async porqueNaoApagar() {
        const r = await chamar("porque_nao_apagar", {});
        return r.erro ? r : { ok: true, motivo: r.data || null };
      },
      async apagarAMinhaConta(confirmacao) {
        const r = await chamar("apagar_a_minha_conta", { confirmacao });
        if (r.erro) return r;
        await sb.auth.signOut({ scope: "local" });   // a conta já não existe: limpa a sessão deste browser
        return { ok: true };
      },

      // ---------- Simulador e missões (funções da migração 0007) ----------
      registarSimulador: ({ cenario, decisoes, certas, total }) => feito("registar_simulador", { cenario, decisoes, certas, total }),
      registarMissao: ({ missao, detecoes, pontos, maximo }) => feito("registar_missao", { missao, detecoes, pontos, maximo }),
      async treinoDoAluno(aluno) {
        const r = await chamar("treino_do_aluno", { aluno });
        return r.erro ? r : { ok: true, treino: r.data || { simulador: [], missoes: [] } };
      },

      // ---------- Correções das perguntas e revisões importadas (funções da migração 0006) ----------
      pedidosDeCorrecao: () => lista("pedidos_de_correcao", {}, "pedidos"),
      async perguntaParaCorrigir(codigo) {
        const r = await chamar("pergunta_para_corrigir", { codigo: String(codigo).trim() });
        return r.erro ? r : r.data ? { ok: true, pergunta: r.data } : { erro: "Pergunta não encontrada." };
      },
      async corrigirPergunta(versao, dados) {
        const r = await chamar("corrigir_pergunta", { versao, dados });
        return r.erro ? r : { ok: true, versao: r.data };
      },
      revisoesPorConfirmar: (versao) => lista("revisoes_por_confirmar", { versao }, "revisoes"),
      revisoesImportadasPorConfirmar: () => lista("revisoes_importadas_por_confirmar", {}, "revisoes"),
      async confirmarRevisaoImportada(importada) {
        const r = await chamar("confirmar_revisao_importada", { importada });
        return r.erro ? r : { ok: true, resultado: r.data };
      },
      descartarRevisaoImportada: (importada) => feito("descartar_revisao_importada", { importada }),

      // ---------- Links de revisão e resumo das revisões (funções da migração 0009) ----------
      async criarLinkRevisao({ revisor, escola, perguntas, dias = 30 }) {
        const r = await chamar("criar_link_revisao", { revisor, escola: escola || null, perguntas: perguntas && perguntas.length ? perguntas : null, dias });
        return r.erro ? r : { ok: true, token: r.data };
      },
      linksDeRevisao: () => lista("links_de_revisao", {}, "links"),
      anularLinkRevisao: (link) => feito("anular_link_revisao", { link }),
      todasAsRevisoes: () => lista("todas_as_revisoes", {}, "revisoes"),
      async resumoDaRevisao() {
        const r = await chamar("resumo_da_revisao", {});
        return r.erro ? r : { ok: true, resumo: r.data };
      },
      // Sem login: o que a ficha (cenas/ficha.html) usa quando se abre por um link de revisão.
      async perguntasDoLink(token) {
        const r = await chamar("perguntas_do_link", { token });
        if (r.erro) return r;
        if (!r.data || r.data.estado !== "valido") return { erro: LINK_INVALIDO, invalido: true };
        return { ok: true, ...r.data };
      },
      reverPorLink: (token, versao, decisao, comentario) => feito("rever_por_link", { token, versao, decisao, comentario: comentario || null }),

      // ---------- Escolas, convites e painel (funções da migração 0005) ----------
      escolasDaPlataforma: () => lista("escolas_da_plataforma", {}, "escolas"),
      async criarEscola({ nome, nipc, emailAdmin }) {
        const r = await chamar("criar_escola", { nome, nipc, email_admin: emailAdmin });
        return r.erro ? r : { ok: true, escola: r.data.escola, token: r.data.token };
      },
      async convidarEquipa(escola, email, perfil) {
        const r = await chamar("convidar_equipa", { escola, email, perfil });
        return r.erro ? r : { ok: true, token: r.data };
      },
      convitesDaEscola: (escola) => lista("convites_da_escola", { escola }, "convites"),
      anularConvite: (convite) => feito("anular_convite", { convite }),
      equipaDaEscola: (escola) => lista("equipa_da_escola", { escola }, "equipa"),
      desativarMembro: (escola, utilizador) => feito("desativar_membro", { escola, utilizador }),
      confirmarLicenca: (instrutor) => feito("confirmar_licenca", { instrutor }),
      async verConvite(token) {
        const r = await chamar("ver_convite", { token });
        return r.erro ? r : r.data ? { ok: true, convite: r.data } : { erro: "Este convite não existe ou foi substituído por outro." };
      },
      async aceitarConvite(token) {
        const r = await chamar("aceitar_convite", { token });
        return r.erro ? r : { ok: true, ...r.data };
      },
      async criarCodigoAlunos(escola, dias = 30) {
        const r = await chamar("criar_codigo_alunos", { escola, dias });
        return r.erro ? r : { ok: true, codigo: r.data };
      },
      codigosDaEscola: (escola) => lista("codigos_da_escola", { escola }, "codigos"),
      anularCodigo: (codigo) => feito("anular_codigo", { codigo }),
      async verCodigo(codigo) {
        const r = await chamar("ver_codigo", { codigo });
        return r.erro ? r : r.data ? { ok: true, ...r.data } : { erro: "Este código não existe. Confirma-o com a tua escola." };
      },
      async entrarNaEscola(codigo, partilhar = false) {
        const r = await chamar("entrar_na_escola", { codigo, partilhar });
        return r.erro ? r : { ok: true, ...r.data };
      },
      partilharHistorico: (partilhar) => feito("partilhar_historico", { partilhar }),
      sairDaEscola: () => feito("sair_da_escola", {}),
      alunosDaEscola: (escola) => lista("alunos_da_escola", { escola }, "alunos"),
      async fichaAluno(aluno) {
        const r = await chamar("ficha_aluno", { aluno });
        return r.erro ? r : { ok: true, ficha: r.data };
      },
      atribuirInstrutor: (aluno, instrutor) => feito("atribuir_instrutor", { aluno, instrutor: instrutor || null }),
      consultasAoMeuProgresso: () => lista("consultas_ao_meu_progresso", {}, "consultas"),

      aoMudar(f) {
        const { data } = sb.auth.onAuthStateChange((evento) => f(evento));
        return () => data.subscription.unsubscribe();
      },

      demo: null,
    };
  }

  const api = { criar, traduzir, clienteSemLogin };
  raiz.CartaXDadosSupabase = api;
  if (typeof module === "object" && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
