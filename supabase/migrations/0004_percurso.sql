-- CartaX · 0004 · Percurso do aluno e base para o inglês (passo 3 da versão do piloto)
--
-- 1. Traduções: cada versão aprovada em português pode ter uma tradução em inglês, revista
--    por uma pessoa antes de aparecer. Uma versão nova em português não herda a tradução
--    da anterior: fica sem inglês até ser traduzida de novo.
-- 2. Língua preferida no perfil.
-- 3. Percurso: o aluno pratica por tema, só com perguntas publicadas. A correção é feita
--    na base de dados, para o progresso que a escola vê ser fiável.

-- 1. Traduções -------------------------------------------------------------------

create table version_translations (
  version_id   uuid not null references question_versions on delete cascade,
  lingua       text not null check (lingua in ('en')),
  enunciado    text not null,
  regra        text,
  artigo       text,
  exemplo      text,
  estado       estado_versao not null default 'rascunho',
  tradutor_id  uuid references auth.users,
  revisor_id   uuid references auth.users,
  aprovada_em  timestamptz,
  primary key (version_id, lingua),
  check (revisor_id is null or tradutor_id is null or revisor_id <> tradutor_id)
);

create table option_translations (
  option_id  uuid not null references options on delete cascade,
  lingua     text not null check (lingua in ('en')),
  texto      text not null,
  explicacao text,
  primary key (option_id, lingua)
);

alter table version_translations enable row level security;
alter table option_translations  enable row level security;

-- Uma tradução publicada vê-se quando a versão em português se vê; os revisores veem também as por publicar.
create policy ler_traducoes on version_translations for select using (
  (estado = 'publicada' and exists (select 1 from question_versions v where v.id = version_id))
  or pode_rever());
create policy ler_traducoes_opcoes on option_translations for select using (
  exists (select 1 from options o join version_translations t
          on t.version_id = o.version_id and t.lingua = option_translations.lingua
          where o.id = option_id));
revoke insert, update, delete on version_translations, option_translations from anon, authenticated;

-- 2. Língua preferida ------------------------------------------------------------------

alter table profiles add column lingua text not null default 'pt' check (lingua in ('pt', 'en'));
grant update (lingua) on profiles to authenticated;

-- 3. Percurso ---------------------------------------------------------------------------

-- A atividade só se escreve pelas funções abaixo, que corrigem as respostas na base de dados.
revoke insert, update, delete on lesson_sessions, answers from anon, authenticated;

-- A resposta certa e as ajudas não chegam ao browser antes de o aluno responder:
-- quem pratica só lê o texto das opções; a correção vem de responder().
revoke select on options from anon, authenticated;
grant select (id, version_id, ordem, texto) on options to anon, authenticated;

-- Quem revê continua a ver tudo na ficha (pergunta_para_rever), através desta função.
create function opcoes_completas(versao uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('ordem', o.ordem, 'texto', o.texto,
           'correta', o.correta, 'explicacao', o.explicacao) order by o.ordem), '[]'::jsonb)
  from options o join question_versions v on v.id = o.version_id join questions q on q.id = v.question_id
  where o.version_id = versao and (
    (pode_rever() and q.school_id is null)
    or eh_plataforma('conteudo')
    or (v.autor_id = auth.uid() and sessao_aal2())
    or (q.school_id is not null and eh_membro(q.school_id, '{revisor}')));
$$;

create or replace function pergunta_para_rever(versao uuid) returns jsonb
language sql stable as $$
  select jsonb_build_object(
    'versao', v.id, 'codigo', q.codigo, 'tema', q.tema, 'unidade', q.unidade, 'estado', v.estado,
    'enunciado', v.enunciado, 'regra', v.regra, 'artigo', v.artigo, 'exemplo', v.exemplo,
    'tipo_cena', q.tipo_cena,
    'opcoes', opcoes_completas(v.id),
    'cenas', coalesce((select jsonb_agg(jsonb_build_object('tipo', c.tipo, 'descricao', c.descricao,
                 'prompt', c.prompt, 'elementos_criticos', c.elementos_criticos, 'estado', c.estado))
               from scenes c where c.version_id = v.id), '[]'::jsonb),
    'revisoes', coalesce((select jsonb_agg(jsonb_build_object('decisao', r.decisao, 'comentario', r.comentario,
                 'criado_em', r.criado_em, 'minha', r.revisor_id = auth.uid(),
                 'certificado', r.revisor_certificado) order by r.criado_em)
               from reviews r where r.version_id = v.id), '[]'::jsonb))
  from question_versions v
  join questions q on q.id = v.question_id
  where v.id = versao;
$$;

-- A versão está publicada e pode ser vista por esta pessoa (conteúdo base ou da sua escola)?
create function versao_disponivel(versao uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from question_versions v join questions q on q.id = v.question_id
                 where v.id = versao and v.estado = 'publicada' and q.versao_publicada_id = v.id
                   and ve_conteudo_da_escola(q.school_id));
$$;

-- A resposta mais recente de quem pede a cada pergunta (certa ou errada), seja qual for a versão.
-- Conta por pergunta e não por versão, para o progresso não se perder quando sai uma versão nova.
create function ultimas_respostas() returns table (question_id uuid, certa boolean)
language sql stable security definer set search_path = public as $$
  select distinct on (v.question_id) v.question_id, a.certa
  from answers a
  join lesson_sessions s on s.id = a.session_id
  join question_versions v on v.id = a.version_id
  where s.student_id = auth.uid()
  order by v.question_id, a.criado_em desc, a.id desc;
$$;

-- Temas com o número de perguntas disponíveis e o progresso de quem pede.
-- respondidas: perguntas com pelo menos uma resposta; dominadas: a resposta mais recente está certa.
create function percurso() returns table (
  nivel uuid, tema_n int, nome text, disponiveis int, respondidas int, dominadas int)
language sql stable security definer set search_path = public as $$
  with publicadas as (
    select q.id, q.level_id from questions q
    join question_versions v on v.id = q.versao_publicada_id and v.estado = 'publicada'
    where ve_conteudo_da_escola(q.school_id))
  select l.id, l.ordem, l.nome,
         count(p.id)::int,
         count(m.question_id)::int,
         count(m.question_id) filter (where m.certa)::int
  from levels l
  left join publicadas p on p.level_id = l.id
  left join ultimas_respostas() m on m.question_id = p.id
  where auth.uid() is not null and ve_conteudo_da_escola(l.school_id)
  group by l.id, l.ordem, l.nome
  order by l.school_id nulls first, l.ordem;
$$;

-- Perguntas publicadas de um tema, em inglês quando há tradução publicada.
-- Não traz a resposta certa nem as explicações: essas vêm de responder(), depois de a pessoa escolher.
-- Corre com as permissões de quem pede: só devolve o que essa pessoa pode ver.
create function perguntas_do_tema(nivel uuid, lingua_pedida text default 'pt') returns jsonb
language sql stable set search_path = public as $$
  select coalesce(jsonb_agg(p order by (p->>'ordem')::int, p->>'codigo'), '[]'::jsonb)
  from (
    select jsonb_build_object(
      'versao', v.id, 'codigo', q.codigo, 'tema', q.tema, 'unidade', q.unidade, 'tipo_cena', q.tipo_cena,
      'ordem', case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 2)::int else 0 end,
      'lingua', case when t.version_id is not null then t.lingua else 'pt' end,
      'enunciado', coalesce(t.enunciado, v.enunciado),
      'minha', m.certa,   -- a minha última resposta: null (nunca respondi), true (certa) ou false (errada)
      'opcoes', (select jsonb_agg(jsonb_build_object('id', o.id, 'texto', coalesce(ot.texto, o.texto)) order by o.ordem)
                 from options o
                 left join option_translations ot on ot.option_id = o.id and ot.lingua = t.lingua
                 where o.version_id = v.id),
      'cenas', coalesce((select jsonb_agg(jsonb_build_object(
                   'tipo', c.tipo, 'descricao', c.descricao, 'semente', c.semente, 'ficheiro', c.ficheiro_path))
                 from scenes c where c.version_id = v.id and c.estado = 'publicada'), '[]'::jsonb)) as p
    from questions q
    join question_versions v on v.id = q.versao_publicada_id and v.estado = 'publicada'
    left join version_translations t on t.version_id = v.id and t.lingua = lingua_pedida and t.estado = 'publicada'
    left join ultimas_respostas() m on m.question_id = q.id
    where q.level_id = nivel
  ) x;
$$;

-- Começa uma sessão de prática num tema.
create function iniciar_sessao(nivel uuid) returns uuid
language plpgsql security definer set search_path = public as $$
declare s uuid;
begin
  if auth.uid() is null then raise exception 'sem acesso'; end if;
  if not exists (select 1 from levels l where l.id = nivel and ve_conteudo_da_escola(l.school_id)) then
    raise exception 'Este tema não está disponível.';
  end if;
  insert into lesson_sessions (student_id, level_id) values (auth.uid(), nivel) returning id into s;
  return s;
end $$;

-- Regista uma resposta e devolve a correção: se está certa, qual era a certa, a ajuda da opção
-- escolhida (quando errada), a regra, o exemplo e a base legal. A correção é feita aqui, não no browser.
create function responder(sessao uuid, versao uuid, opcao uuid, lingua_pedida text default 'pt') returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  escolhida options%rowtype;
  certa_id uuid;
  n int;
  v question_versions%rowtype;
  t version_translations%rowtype;
  ajuda text;
begin
  if not exists (select 1 from lesson_sessions s where s.id = sessao and s.student_id = auth.uid() and s.fim is null) then
    raise exception 'sem acesso';
  end if;
  if not versao_disponivel(versao) then raise exception 'Esta pergunta não está disponível.'; end if;
  select * into escolhida from options o where o.id = opcao and o.version_id = versao;
  if not found then raise exception 'Resposta inválida.'; end if;
  select o.id into certa_id from options o where o.version_id = versao and o.correta;
  select count(*) into n from answers a where a.session_id = sessao and a.version_id = versao;
  insert into answers (session_id, version_id, option_id, certa, tentativa)
  values (sessao, versao, opcao, escolhida.correta, n + 1);

  select * into v from question_versions where id = versao;
  select * into t from version_translations
   where version_id = versao and lingua = lingua_pedida and estado = 'publicada';
  if t.version_id is not null then
    select coalesce(ot.explicacao, escolhida.explicacao) into ajuda
      from (select 1) x left join option_translations ot on ot.option_id = opcao and ot.lingua = t.lingua;
  else
    ajuda := escolhida.explicacao;
  end if;
  return jsonb_build_object(
    'certa', escolhida.correta, 'opcao_certa', certa_id, 'tentativa', n + 1,
    'ajuda', case when escolhida.correta then null else ajuda end,
    'regra', coalesce(t.regra, v.regra), 'artigo', coalesce(t.artigo, v.artigo), 'exemplo', coalesce(t.exemplo, v.exemplo));
end $$;

-- Fecha a sessão com a percentagem de respostas certas à primeira tentativa.
create function terminar_sessao(sessao uuid) returns numeric
language plpgsql security definer set search_path = public as $$
declare pct numeric(5, 2);
begin
  if not exists (select 1 from lesson_sessions s where s.id = sessao and s.student_id = auth.uid()) then
    raise exception 'sem acesso';
  end if;
  select round(100.0 * count(*) filter (where certa) / nullif(count(*), 0), 2) into pct
  from answers where session_id = sessao and tentativa = 1;
  update lesson_sessions set fim = now(), pct_primeira_tentativa = pct where id = sessao;
  return pct;
end $$;
