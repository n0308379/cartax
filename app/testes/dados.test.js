// Testes da camada de dados: TOTP (RFC 6238), regras comuns, adaptador local e
// adaptador Supabase com um cliente simulado (confirma que chama a API certa).
// Uso: node app/testes/dados.test.js
const T = require("../totp.js");
const D = require("../dados.js");
const Local = require("../dados-local.js");
const Supa = require("../dados-supabase.js");

const res = [];
const t = (nome, obtido, esperado) => res.push([nome, obtido, esperado]);

(async () => {
  // TOTP: vetores de teste do RFC 6238 (SHA-1, 8 dígitos)
  const seg = T.paraBase32(new TextEncoder().encode("12345678901234567890"));
  for (const [s, esp] of [[59, "94287082"], [1111111109, "07081804"], [1234567890, "89005924"], [2000000000, "69279037"]]) {
    t("TOTP RFC 6238 em t=" + s, await T.codigo(seg, s, 8), esp);
  }
  t("código do passo anterior ainda é aceite", await T.verificar(seg, await T.codigo(seg, 1000), 1030), true);
  t("código de há dois passos é recusado", await T.verificar(seg, await T.codigo(seg, 1000), 1065), false);

  // Regras comuns
  t("registo válido sem erros", D.validarRegisto({ email: "a@b.pt", password: "abcdef12", alcunha: "Rita", declara16: true, aceitaTermos: true }), {});
  t("registo inválido aponta os 5 campos", Object.keys(D.validarRegisto({ email: "x", password: "curta", alcunha: "", declara16: false, aceitaTermos: false })).sort(),
    ["aceitaTermos", "alcunha", "declara16", "email", "password"]);
  const base = { perfil: { declara_16_anos: true, aceitou_termos_em: "x" }, papeis: [], fatores: [], aal: "aal1", escolaAluno: null };
  t("aluno sem 2.º fator: nada a fazer", D.segundoFator(base), null);
  t("equipa sem 2.º fator: tem de inscrever", D.segundoFator({ ...base, papeis: [{ perfil: "instrutor" }] }), "inscrever");
  t("com app registada e sessão aal1: tem de confirmar", D.segundoFator({ ...base, fatores: [{ id: 1 }] }), "confirmar");
  t("com app registada e sessão aal2: nada a fazer", D.segundoFator({ ...base, fatores: [{ id: 1 }], aal: "aal2" }), null);
  t("sem escola: versão grátis", D.versao(base), "gratis");
  t("com escola: versão para escolas", D.versao({ ...base, escolaAluno: { id: "e" } }), "escola");
  t("perfil do Google por completar", D.perfilPorCompletar({ ...base, perfil: { declara_16_anos: false } }), true);

  // Adaptador local (com relógio controlado)
  let agora = 1_800_000_000;
  const L = Local.criar({ relogio: () => agora });
  t("registo local", (await L.registar({ email: "Rita@Mail.pt", password: "abcdef12", alcunha: "Rita", declara16: true, aceitaTermos: true, versaoTermos: "v" })).ok, true);
  t("email repetido é recusado", (await L.registar({ email: "rita@mail.pt", password: "abcdef12", alcunha: "R", declara16: true, aceitaTermos: true })).erro, "Já existe uma conta com este email.");
  let s = await L.sessao();
  t("sessão depois do registo: versão grátis, aal1", [s.perfil.alcunha, D.versao(s), s.aal], ["Rita", "gratis", "aal1"]);
  await L.sair();
  t("depois de sair não há sessão", await L.sessao(), null);
  t("password errada é recusada", (await L.entrar({ email: "rita@mail.pt", password: "errada123" })).erro, "Email ou password errados.");
  t("entrar com email em maiúsculas", (await L.entrar({ email: "RITA@mail.pt", password: "abcdef12" })).ok, true);
  L.demo.tornarInstrutor();
  s = await L.sessao();
  t("instrutor sem app: tem de inscrever", D.segundoFator(s), "inscrever");
  const ins = await L.mfaInscrever("Telemóvel");
  t("inscrição devolve segredo e endereço otpauth", [ins.segredo.length, ins.uri.startsWith("otpauth://totp/CartaX")], [32, true]);
  t("código errado é recusado", !!(await L.mfaVerificar(ins.id, "000000")).erro || (await T.codigo(ins.segredo, agora)) === "000000", true);
  t("código certo ativa e sobe a sessão a aal2", (await L.mfaVerificar(ins.id, await T.codigo(ins.segredo, agora))).ok, true);
  s = await L.sessao();
  t("depois de confirmar: nada a fazer", [D.segundoFator(s), s.aal, s.fatores.length], [null, "aal2", 1]);
  await L.sair(); await L.entrar({ email: "rita@mail.pt", password: "abcdef12" });
  s = await L.sessao();
  t("novo login pede o código", D.segundoFator(s), "confirmar");
  t("remover a app sem aal2 é recusado", !!(await L.mfaRemover(s.fatores[0].id)).erro, true);
  agora += 90;
  t("código de outro momento é recusado", !!(await L.mfaVerificar(s.fatores[0].id, await T.codigo(ins.segredo, agora - 120))).erro, true);
  t("código atual é aceite", (await L.mfaVerificar(s.fatores[0].id, await T.codigo(ins.segredo, agora))).ok, true);
  t("campos protegidos não se alteram", !!(await L.alterarPerfil({ revisor_certificado: true })).erro, true);
  await L.alterarPerfil({ licenca_instrutor: "IMT-1" });
  t("licença guardada, por confirmar", [(await L.sessao()).perfil.licenca_instrutor, (await L.sessao()).perfil.revisor_certificado], ["IMT-1", false]);
  L.demo.associarEscola();
  t("aluno associado: versão para escolas", D.versao(await L.sessao()), "escola");

  // Adaptador Supabase com cliente simulado
  const chamadas = [];
  const resposta = (data, error = null) => Promise.resolve({ data, error });
  const consulta = (tabela) => {
    const q = { _t: tabela, select: () => q, eq: () => q, update: (c) => { chamadas.push(["update", tabela, c]); return q; },
      maybeSingle: () => resposta(tabela === "profiles" ? { alcunha: "Ana", declara_16_anos: true, aceitou_termos_em: "x" } : tabela === "enrollments" ? { school_id: "e1", schools: { nome: "Escola HP" } } : null),
      then: (ok) => ok({ data: tabela === "school_members" ? [{ perfil: "instrutor", school_id: "e1", schools: { nome: "Escola HP" } }] : null, error: null }) };
    return q;
  };
  const fatores = [{ id: "f1", factor_type: "totp", status: "verified", friendly_name: "Telemóvel", created_at: "x" }, { id: "f0", factor_type: "totp", status: "unverified" }];
  const cliente = {
    from: consulta,
    auth: {
      signUp: (p) => { chamadas.push(["signUp", p]); return resposta({ session: null }); },
      signInWithPassword: () => resposta(null, { message: "Invalid login credentials" }),
      signOut: () => resposta(null),
      getSession: () => resposta({ session: { user: { id: "u1", email: "ana@x.pt" } } }),
      getUser: () => resposta({ user: { id: "u1" } }),
      refreshSession: () => resposta(null),
      resetPasswordForEmail: (e, o) => { chamadas.push(["reset", e, o]); return resposta(null); },
      updateUser: () => resposta(null),
      onAuthStateChange: () => ({ data: { subscription: { unsubscribe() {} } } }),
      mfa: {
        getAuthenticatorAssuranceLevel: () => resposta({ currentLevel: "aal1", nextLevel: "aal2" }),
        listFactors: () => resposta({ all: fatores, totp: fatores.filter((f) => f.status === "verified") }),
        enroll: (p) => { chamadas.push(["enroll", p]); return resposta({ id: "f2", totp: { secret: "ABC", uri: "otpauth://x", qr_code: "data:image/svg+xml;utf-8,<svg/>" } }); },
        unenroll: (p) => { chamadas.push(["unenroll", p.factorId]); return resposta(null); },
        challengeAndVerify: (p) => resposta(null, p.code === "123456" ? null : { message: "Invalid TOTP code entered" }),
      },
    },
  };
  const S = Supa.criar({ cliente });
  const rr = await S.registar({ email: " ana@x.pt ", password: "abcdef12", alcunha: " Ana ", declara16: true, aceitaTermos: true, versaoTermos: "v" });
  const meta = chamadas.find((c) => c[0] === "signUp")[1].options.data;
  t("signUp envia a declaração e os termos nos metadados", [meta.alcunha, meta.declara_16_anos, !!meta.aceitou_termos_em], ["Ana", true, true]);
  t("sem sessão no signUp: pede para confirmar o email", rr.confirmarEmail, true);
  t("erro de login traduzido", (await S.entrar({ email: "a", password: "b" })).erro, "Email ou password errados.");
  s = await S.sessao();
  t("sessão Supabase: papéis, escola, aal e só fatores verificados",
    [s.papeis[0].nomeEscola, s.escolaAluno.nome, s.aal, s.fatores.map((f) => f.id), D.segundoFator(s)],
    ["Escola HP", "Escola HP", "aal1", ["f1"], "confirmar"]);
  const e = await S.mfaInscrever("Telemóvel");
  t("inscrição apaga a inscrição abandonada e devolve o QR do Supabase",
    [chamadas.filter((c) => c[0] === "unenroll").map((c) => c[1]), e.qr.startsWith("data:image/svg+xml")], [["f0"], true]);
  t("código errado traduzido", (await S.mfaVerificar("f1", "000000")).erro, "Código errado ou expirado. Experimenta o código que aparece agora na app.");
  t("código certo aceite", (await S.mfaVerificar("f1", "123 456")).ok, true);
  await S.alterarPerfil({ alcunha: "Ana B" });
  t("alterar perfil faz update em profiles", chamadas.find((c) => c[0] === "update")[1], "profiles");

  const semTabela = Supa.criar({ cliente: { auth: cliente.auth, from: () => ({ select: () => ({ limit: () => Promise.resolve({ error: { code: "PGRST205", message: "Could not find the table 'public.profiles' in the schema cache" } }) }) }) } });
  t("base sem as tabelas: pede para correr os scripts", /scripts 0001 e 0002/.test((await semTabela.verificarBase()).erro), true);
  const semRede = Supa.criar({ cliente: { auth: cliente.auth, from: () => ({ select: () => ({ limit: () => Promise.resolve({ error: { message: "TypeError: Failed to fetch" } }) }) }) } });
  t("sem rede: mensagem de ligação", /ligar ao servidor/.test((await semRede.verificarBase()).erro), true);
  const comTabela = Supa.criar({ cliente: { auth: cliente.auth, from: () => ({ select: () => ({ limit: () => Promise.resolve({ error: null, count: 0 }) }) }) } });
  t("base com as tabelas: ok", (await comTabela.verificarBase()).ok, true);

  // Revisão no modo local (com as perguntas do site)
  const C = { banco: require("../../cenas/banco.js"), semCena: require("../../cenas/perguntas_sem_cena.js"),
              explicacoes: require("../../cenas/explicacoes.js"), programa: require("../../cenas/programa.js") };
  let agora2 = 1_800_000_000;
  const R = Local.criar({ conteudo: C, relogio: () => agora2 });
  await R.registar({ email: "aluno@x.pt", password: "abcdef12", alcunha: "Aluno", declara16: true, aceitaTermos: true });
  t("aluno não tem perguntas para rever", (await R.listaRevisao()).lista.length, 0);
  await R.sair();
  await R.registar({ email: "inst@x.pt", password: "abcdef12", alcunha: "Inst", declara16: true, aceitaTermos: true });
  R.demo.tornarInstrutor();
  t("instrutor sem 2.º fator não tem perguntas para rever", (await R.listaRevisao()).lista.length, 0);
  const fi = await R.mfaInscrever(); await R.mfaVerificar(fi.id, await T.codigo(fi.segredo, agora2));
  const lr = (await R.listaRevisao()).lista;
  t("instrutor com 2.º fator vê as 200, por ordem", [lr.length, lr[0].codigo, lr[199].codigo, lr.filter((q) => q.tipo_cena === "ilustracao").length], [200, "1.1", "16.20", 62]);
  const f11 = (await R.perguntaParaRever("1.1")).pergunta;
  t("ficha local: 3 opções, 2 ajudas, cena e base legal", [f11.opcoes.length, f11.opcoes.filter((o) => o.explicacao).length, f11.cenas[0].tipo, !!f11.artigo], [3, 2, "ilustracao", true]);
  t("pedir correção sem comentário é recusado", (await R.rever("1.2", "alteracao", " ")).erro, "Escreve o que tem de ser corrigido.");
  t("aprovação sem licença confirmada fica registada", (await R.rever("1.1", "aprovada")).resultado, "registada");
  R.demo.confirmarLicenca();
  t("aprovação com licença confirmada publica", (await R.rever("1.3", "aprovada")).resultado, "publicada");
  t("publicada já não se revê", (await R.rever("1.3", "aprovada")).erro, "Esta versão já não está em revisão.");
  await R.rever("1.2", "alteracao", "Falta o artigo");
  t("com pedido de correção, a aprovação não publica", (await R.rever("1.2", "aprovada")).resultado, "registada");
  const l12 = (await R.listaRevisao()).lista.find((q) => q.codigo === "1.2");
  t("lista local: estado, contagens e a minha decisão", [l12.estado, l12.aprovacoes, l12.pedidos, l12.minha], ["a_rever", 1, 1, "aprovada"]);

  // Revisão no modo Supabase (cliente simulado): chama as funções da 0003
  const rpcs = [];
  const SR = Supa.criar({ cliente: { ...cliente, rpc: (nome, args) => { rpcs.push([nome, args]);
    if (nome === "rever_pergunta" && args.decisao === "alteracao" && !args.comentario) return resposta(null, { message: "Escreve o que tem de ser corrigido." });
    return resposta(nome === "lista_revisao" ? [{ codigo: "1.1" }] : nome === "rever_pergunta" ? "publicada" : { codigo: "1.1" }); } } });
  t("lista usa lista_revisao", [(await SR.listaRevisao()).lista.length, rpcs[0][0]], [1, "lista_revisao"]);
  t("ficha usa pergunta_para_rever", [(await SR.perguntaParaRever("v1")).pergunta.codigo, rpcs[1]], ["1.1", ["pergunta_para_rever", { versao: "v1" }]]);
  t("rever usa rever_pergunta", [(await SR.rever("v1", "aprovada", "")).resultado, rpcs[2]], ["publicada", ["rever_pergunta", { versao: "v1", decisao: "aprovada", comentario: null }]]);
  t("erro da base chega ao instrutor", (await SR.rever("v1", "alteracao", "")).erro, "Escreve o que tem de ser corrigido.");

  // Percurso no modo local: só as publicadas, correção sem mostrar antes a resposta certa, progresso por conta
  const P = Local.criar({ conteudo: C });
  await P.registar({ email: "pratica@x.pt", password: "abcdef12", alcunha: "Pr", declara16: true, aceitaTermos: true });
  let pc = (await P.percurso()).temas;
  t("percurso local: 16 temas, nenhuma pergunta publicada ainda", [pc.length, pc[0].nome, pc.reduce((a, x) => a + x.disponiveis, 0)], [16, "Prioridades em cruzamentos", 0]);
  P.demo.publicarTodas();
  pc = (await P.percurso()).temas;
  t("depois de publicar todas: 200 disponíveis, nenhuma respondida", [pc.reduce((a, x) => a + x.disponiveis, 0), pc.reduce((a, x) => a + x.respondidas, 0)], [200, 0]);
  const pq = (await P.perguntasDoTema(pc[0].nivel)).perguntas;
  t("perguntas do tema 1, sem a resposta certa", [pq.length, pq[0].codigo, pq[0].opcoes.length, pq.some((q) => q.opcoes.some((o) => "correta" in o)), pq[0].cenas[0].tipo, pq[0].minha],
    [pc[0].disponiveis, "1.1", 3, false, "ilustracao", null]);
  const ps = (await P.iniciarSessao(pc[0].nivel)).sessao;
  const r11 = await P.responder(ps, "1.1", "1.1#2");
  t("resposta errada: correção com a ajuda da opção escolhida", [r11.certa, r11.tentativa, r11.opcao_certa, r11.ajuda === C.explicacoes["1.1"].erradas["1"], !!r11.regra, !!r11.artigo], [false, 1, "1.1#1", true, true, true]);
  const r11b = await P.responder(ps, "1.1", "1.1#1");
  t("segunda tentativa certa, sem ajuda", [r11b.certa, r11b.tentativa, r11b.ajuda], [true, 2, null]);
  await P.responder(ps, "1.2", "1.2#1");
  t("opção de outra pergunta é recusada", (await P.responder(ps, "1.2", "1.1#1")).erro, "Resposta inválida.");
  t("fim da sessão: 50 % certas à primeira", (await P.terminarSessao(ps)).pct, 50);
  t("sessão terminada não aceita respostas", !!(await P.responder(ps, "1.3", "1.3#1")).erro, true);
  pc = (await P.percurso()).temas;
  t("progresso: 2 respondidas, 2 dominadas", [pc[0].respondidas, pc[0].dominadas], [2, 2]);
  t("a pergunta traz a minha última resposta", (await P.perguntasDoTema(pc[0].nivel)).perguntas.slice(0, 3).map((q) => q.minha), [true, true, null]);
  await P.sair();
  await P.registar({ email: "outro@x.pt", password: "abcdef12", alcunha: "Ou", declara16: true, aceitaTermos: true });
  t("outra conta começa do zero", (await P.percurso()).temas[0].respondidas, 0);
  t("língua: português por omissão, inglês aceite, outras não",
    [(await P.sessao()).perfil.lingua, (await P.alterarPerfil({ lingua: "en" })).ok, (await P.sessao()).perfil.lingua, !!(await P.alterarPerfil({ lingua: "fr" })).erro], ["pt", true, "en", true]);

  // Percurso no modo Supabase (cliente simulado): chama as funções da 0004
  const rp = [];
  const SP = Supa.criar({ cliente: { ...cliente, rpc: (nome, args) => { rp.push([nome, args]);
    if (nome === "percurso") return resposta([{ nivel: "n1", tema_n: 1, disponiveis: 3 }]);
    if (nome === "perguntas_do_tema") return resposta([{ versao: "v1", opcoes: [{ id: "o1", texto: "a" }] }]);
    if (nome === "iniciar_sessao") return resposta("s1");
    if (nome === "responder") return resposta(args.opcao === "o9" ? null : { certa: false, opcao_certa: "o2", tentativa: 1, ajuda: "x" }, args.opcao === "o9" ? { message: "sem acesso" } : null);
    if (nome === "terminar_sessao") return resposta("66.67");
    return resposta(null, { code: "PGRST202", message: "Could not find the function public." + nome }); } } });
  t("percurso usa percurso()", [(await SP.percurso()).temas[0].disponiveis, rp[0][0]], [3, "percurso"]);
  t("perguntas do tema pedem a língua", [(await SP.perguntasDoTema("n1", "en")).perguntas.length, rp[1]], [1, ["perguntas_do_tema", { nivel: "n1", lingua_pedida: "en" }]]);
  t("iniciar sessão", (await SP.iniciarSessao("n1")).sessao, "s1");
  t("responder envia a opção e devolve a correção", [(await SP.responder("s1", "v1", "o1", "pt")).opcao_certa, rp[3]], ["o2", ["responder", { sessao: "s1", versao: "v1", opcao: "o1", lingua_pedida: "pt" }]]);
  t("sessão de outro ou terminada: mensagem clara", (await SP.responder("s1", "v1", "o9")).erro, "Esta sessão já terminou. Volta ao percurso e começa outra.");
  t("terminar devolve a percentagem", (await SP.terminarSessao("s1")).pct, 66.67);
  const sem0004 = Supa.criar({ cliente: { ...cliente, rpc: (nome) => resposta(null, { code: "PGRST202", message: "Could not find the function public." + nome + " without parameters in the schema cache" }) } });
  t("base sem a 0004: pede para correr o script", (await sem0004.percurso()).erro, "A base de dados ainda não tem o percurso. Corre o script 0004 no SQL Editor do Supabase.");
  t("sessão Supabase sem língua no perfil fica em português", (await S.sessao()).perfil.lingua, "pt");

  let ok = 0;
  for (const [n, g, x] of res) { const p = JSON.stringify(g) === JSON.stringify(x); if (p) ok++; console.log((p ? "OK   " : "FALHA") + " " + n + (p ? "" : " (obtido " + JSON.stringify(g) + ", esperado " + JSON.stringify(x) + ")")); }
  console.log(ok + "/" + res.length + " testes passaram");
  if (ok !== res.length) process.exitCode = 1;
})();
