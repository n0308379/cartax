-- CartaX · 0009 · Revisão toda na base de dados: links pessoais de revisão e resumo das revisões
--
-- Até aqui, a ficha sem login (cenas/ficha.html) mandava as revisões para um formulário do Google.
-- 1. A CartaX cria um link pessoal para cada instrutor que ainda não tem conta, com as perguntas
--    a rever e um prazo. Com o link, a ficha mostra as perguntas da base de dados e grava cada
--    decisão aqui, sem login. O token só fica guardado como hash, como nos convites.
-- 2. Uma revisão por link entra como «por confirmar» (a mesma tabela das revisões importadas da
--    folha). Não publica nada: publica quando o instrutor a confirma com login e a licença
--    confirmada (BR-35, BR-49, BR-50).
-- 3. A CartaX vê todas as revisões num só sítio, com conta, por link ou vindas da folha antiga.
--
-- Correr depois da 0006.

-- 1. Links de revisão --------------------------------------------------------------------

create table review_links (
  id            uuid primary key default gen_random_uuid(),
  token_hash    text not null unique,
  revisor_nome  text not null,
  escola_nome   text,
  codigos       text[],                 -- perguntas a rever; vazio (null) = todas as do conteúdo base
  criado_por    uuid references auth.users on delete set null,
  criado_em     timestamptz not null default now(),
  expira_em     timestamptz not null,
  anulado_em    timestamptz,
  usado_em      timestamptz             -- última revisão enviada
);
alter table review_links enable row level security;
revoke all on review_links from anon, authenticated;

alter table reviews_importadas
  add column link_id    uuid references review_links on delete set null,
  add column version_id uuid references question_versions on delete cascade;
alter table reviews_importadas drop constraint reviews_importadas_estado_check;
alter table reviews_importadas add constraint reviews_importadas_estado_check
  check (estado in ('por_confirmar', 'confirmada', 'descartada', 'ultrapassada'));
-- Por link, cada versão tem no máximo uma revisão por confirmar: a mais recente substitui a anterior.
create unique index revisao_por_link_unica on reviews_importadas (link_id, version_id) where estado = 'por_confirmar' and link_id is not null;

-- Quando sai uma versão nova da pergunta, as revisões por confirmar da anterior deixam de contar.
create function ultrapassar_revisoes() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update reviews_importadas i set estado = 'ultrapassada', tratada_em = now()
   where i.estado = 'por_confirmar'
     and i.codigo = (select q.codigo from questions q where q.id = new.question_id);
  return new;
end $$;
create trigger versao_nova_ultrapassa_revisoes after insert on question_versions
  for each row when (new.numero > 1) execute function ultrapassar_revisoes();

create function criar_link_revisao(revisor text, escola text default null, perguntas text[] default null, dias int default 30) returns text
language plpgsql security definer set search_path = public as $$
declare
  t text := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  lista text[]; falta text; l uuid;
begin
  if not eh_conteudo() then raise exception 'sem acesso'; end if;
  if coalesce(length(trim(revisor)), 0) not between 2 and 80 then raise exception 'Escreve o nome do instrutor.'; end if;
  if length(coalesce(escola, '')) > 120 then raise exception 'O nome da escola é demasiado comprido.'; end if;
  if dias is null or dias not between 1 and 180 then raise exception 'O link vale entre 1 e 180 dias.'; end if;
  select array_agg(distinct trim(p)) into lista from unnest(perguntas) p where trim(p) <> '';
  select string_agg(p, ', ') into falta from unnest(lista) p
   where not exists (select 1 from questions q where q.codigo = p and q.school_id is null);
  if falta is not null then raise exception 'Não existe a pergunta %.', falta; end if;
  insert into review_links (token_hash, revisor_nome, escola_nome, codigos, criado_por, expira_em)
  values (hash_token(t), trim(revisor), nullif(trim(coalesce(escola, '')), ''), lista, auth.uid(), now() + make_interval(days => dias))
  returning id into l;
  insert into audit_log (actor_id, acao, entidade, entidade_id, detalhe)
  values (auth.uid(), 'criar_link_revisao', 'review_link', l::text, jsonb_build_object('revisor', trim(revisor), 'perguntas', cardinality(lista)));
  return t;
end $$;

create function links_de_revisao() returns table (
  link uuid, revisor_nome text, escola_nome text, codigos text[], total int, feitas int,
  criado_em timestamptz, expira_em timestamptz, usado_em timestamptz)
language sql stable security definer set search_path = public as $$
  select l.id, l.revisor_nome, l.escola_nome, l.codigos,
         coalesce(cardinality(l.codigos), (select count(*)::int from questions q where q.school_id is null)),
         (select count(distinct i.codigo)::int from reviews_importadas i where i.link_id = l.id and i.estado <> 'descartada'),
         l.criado_em, l.expira_em, l.usado_em
  from review_links l
  where eh_conteudo() and l.anulado_em is null and l.expira_em > now()
  order by l.criado_em desc;
$$;

create function anular_link_revisao(link uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not eh_conteudo() then raise exception 'sem acesso'; end if;
  update review_links l set anulado_em = now() where l.id = link and l.anulado_em is null;
  if not found then raise exception 'Este link já foi anulado.'; end if;
  insert into audit_log (actor_id, acao, entidade, entidade_id)
  values (auth.uid(), 'anular_link_revisao', 'review_link', link::text);
end $$;

-- 2. O que o link permite, sem login ---------------------------------------------------------

-- As perguntas do link, na versão mais recente, com tudo o que o instrutor tem de ver.
-- Token errado: null. Link fora de prazo ou anulado: só o estado.
create function perguntas_do_link(token text) returns jsonb
language sql stable security definer set search_path = public as $$
  select case when l.anulado_em is not null or l.expira_em <= now()
    then jsonb_build_object('estado', 'expirado')
    else jsonb_build_object(
      'estado', 'valido', 'revisor', l.revisor_nome, 'escola', l.escola_nome, 'expira_em', l.expira_em,
      'perguntas', coalesce((
        select jsonb_agg(p order by (p->>'tema_n')::int, (p->>'pergunta_n')::int) from (
          select jsonb_build_object(
            'versao', v.id, 'codigo', q.codigo, 'tema', q.tema, 'numero', v.numero, 'tipo_cena', q.tipo_cena,
            'tema_n', case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 1)::int end,
            'pergunta_n', case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 2)::int end,
            'aberta', v.estado in ('rascunho', 'em_revisao', 'a_rever'),
            'enunciado', v.enunciado, 'regra', v.regra, 'artigo', v.artigo, 'exemplo', v.exemplo,
            'opcoes', (select jsonb_agg(jsonb_build_object('texto', o.texto, 'correta', o.correta, 'explicacao', o.explicacao) order by o.ordem)
                         from options o where o.version_id = v.id),
            'cena', (select jsonb_build_object('tipo', c.tipo, 'descricao', c.descricao, 'prompt', c.prompt)
                       from scenes c where c.version_id = v.id order by c.tipo limit 1),
            'minha', (select jsonb_build_object('decisao', i.decisao, 'comentario', i.comentario, 'em', i.feita_em)
                        from reviews_importadas i
                       where i.link_id = l.id and i.version_id = v.id and i.estado in ('por_confirmar', 'confirmada')
                       order by i.feita_em desc limit 1)) as p
          from questions q join question_versions v on v.id = versao_mais_recente(q.id)
          where q.school_id is null and (l.codigos is null or q.codigo = any (l.codigos))) x), '[]'::jsonb)) end
  from review_links l where l.token_hash = hash_token(token);
$$;

create function rever_por_link(token text, versao uuid, decisao text, comentario text default null) returns text
language plpgsql security definer set search_path = public as $$
declare l review_links; v question_versions; q questions; com text := nullif(trim(coalesce(comentario, '')), '');
begin
  select * into l from review_links r where r.token_hash = hash_token(token) for update;
  if not found or l.anulado_em is not null or l.expira_em <= now() then
    raise exception 'Este link de revisão já não é válido. Pede um novo à CartaX.';
  end if;
  select * into v from question_versions where id = versao;
  if not found then raise exception 'Pergunta não encontrada.'; end if;
  select * into q from questions where id = v.question_id;
  if q.school_id is not null or not (l.codigos is null or q.codigo = any (l.codigos)) then
    raise exception 'Esta pergunta não faz parte do teu link.';
  end if;
  if versao_mais_recente(q.id) <> versao then raise exception 'O texto desta pergunta mudou. Recarrega a página para veres a versão nova.'; end if;
  if v.estado not in ('rascunho', 'em_revisao', 'a_rever') then raise exception 'Esta versão já não está em revisão.'; end if;
  if decisao is null or decisao not in ('aprovada', 'alteracao') then raise exception 'Decisão inválida.'; end if;
  if decisao = 'alteracao' and com is null then raise exception 'Escreve o que tem de ser corrigido.'; end if;
  if length(com) > 2000 then raise exception 'O comentário é demasiado comprido (máximo 2000 caracteres).'; end if;
  if exists (select 1 from reviews_importadas i where i.link_id = l.id and i.version_id = versao and i.estado = 'confirmada') then
    raise exception 'Já confirmaste esta revisão com a tua conta. Para a mudar, entra na app.';
  end if;
  delete from reviews_importadas i where i.link_id = l.id and i.version_id = versao and i.estado = 'por_confirmar';
  insert into reviews_importadas (codigo, decisao, comentario, revisor_nome, feita_em, texto_igual, link_id, version_id)
  values (q.codigo, decisao, com, l.revisor_nome, clock_timestamp(), true, l.id, versao);
  update review_links set usado_em = now() where id = l.id;
  return 'registada';
end $$;

-- 3. Confirmar com login: também as revisões por link -------------------------------------------

create or replace function revisoes_por_confirmar(versao uuid) returns table (
  id bigint, decisao text, comentario text, revisor_nome text, feita_em timestamptz, confirmavel boolean)
language sql stable security definer set search_path = public as $$
  select i.id, i.decisao, i.comentario, i.revisor_nome, i.feita_em,
         case when i.version_id is not null then i.version_id = v.id else i.texto_igual and v.numero = 1 end
           and v.estado in ('rascunho', 'em_revisao', 'a_rever')
  from question_versions v join questions q on q.id = v.question_id
  join reviews_importadas i on i.codigo = q.codigo and i.estado = 'por_confirmar'
  where v.id = versao and q.school_id is null and pode_rever()
  order by i.feita_em;
$$;

create or replace function confirmar_revisao_importada(importada bigint) returns text
language plpgsql security definer set search_path = public as $$
declare i reviews_importadas; v uuid; num int; r text;
begin
  if not pode_rever() then raise exception 'sem acesso'; end if;
  select * into i from reviews_importadas where id = importada and estado = 'por_confirmar' for update;
  if not found then raise exception 'Esta revisão já foi tratada.'; end if;
  select versao_mais_recente(q.id) into v from questions q where q.codigo = i.codigo and q.school_id is null;
  select numero into num from question_versions where id = v;
  if (i.version_id is not null and i.version_id <> v) or (i.version_id is null and (not i.texto_igual or num <> 1)) then
    raise exception 'O texto mudou desde esta revisão. Revê a pergunta de novo.';
  end if;
  r := rever_pergunta(v, i.decisao, coalesce(i.comentario, case when i.decisao = 'alteracao' then '(sem comentário na ficha)' end));
  update reviews_importadas
     set estado = 'confirmada', confirmada_por = auth.uid(), tratada_em = now(),
         review_id = (select id from reviews where version_id = v and revisor_id = auth.uid() order by criado_em desc limit 1)
   where id = importada;
  return r;
end $$;

-- O editor da versão nova mostra também o que foi pedido por link ou na folha antiga.
create or replace function pergunta_para_corrigir(codigo text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'versao', v.id, 'codigo', q.codigo, 'tema', q.tema, 'numero', v.numero, 'estado', v.estado, 'tipo_cena', q.tipo_cena,
    'enunciado', v.enunciado, 'regra', v.regra, 'artigo', v.artigo, 'exemplo', v.exemplo,
    'publicada', q.versao_publicada_id is not null,
    'opcoes', (select jsonb_agg(jsonb_build_object('texto', o.texto, 'correta', o.correta, 'explicacao', o.explicacao) order by o.ordem)
                 from options o where o.version_id = v.id),
    'cena', (select jsonb_build_object('tipo', c.tipo, 'descricao', c.descricao, 'prompt', c.prompt, 'elementos_criticos', c.elementos_criticos)
               from scenes c where c.version_id = v.id order by c.tipo limit 1),
    'pedidos', coalesce((select jsonb_agg(jsonb_build_object('revisor', x.revisor, 'comentario', x.comentario, 'criado_em', x.em) order by x.em)
                 from (select p.alcunha as revisor, r.comentario, r.criado_em as em
                         from reviews r left join profiles p on p.id = r.revisor_id
                        where r.version_id = v.id and r.decisao = 'alteracao'
                       union all
                       select i.revisor_nome, i.comentario, i.feita_em from reviews_importadas i
                        where i.codigo = q.codigo and i.estado = 'por_confirmar' and i.decisao = 'alteracao') x), '[]'::jsonb))
  from questions q join question_versions v on v.id = versao_mais_recente(q.id)
  where eh_conteudo() and q.school_id is null and q.codigo = trim(pergunta_para_corrigir.codigo);
$$;

-- A lista das correções a fazer inclui também esses pedidos.
create or replace function pedidos_de_correcao() returns table (
  versao uuid, codigo text, tema text, numero int, enunciado text, publicada boolean, pedidos jsonb)
language sql stable security definer set search_path = public as $$
  select v.id, q.codigo, q.tema, v.numero, v.enunciado, q.versao_publicada_id is not null, x.pedidos
  from questions q join question_versions v on v.id = versao_mais_recente(q.id)
  cross join lateral (
    select jsonb_agg(jsonb_build_object('revisor', y.revisor, 'comentario', y.comentario, 'criado_em', y.em) order by y.em) as pedidos
      from (select p.alcunha as revisor, r.comentario, r.criado_em as em
              from reviews r left join profiles p on p.id = r.revisor_id
             where r.version_id = v.id and r.decisao = 'alteracao'
            union all
            select i.revisor_nome, i.comentario, i.feita_em from reviews_importadas i
             where i.codigo = q.codigo and i.estado = 'por_confirmar' and i.decisao = 'alteracao') y) x
  where eh_conteudo() and q.school_id is null
    and (v.estado = 'a_rever' or exists (select 1 from reviews_importadas i
           where i.codigo = q.codigo and i.estado = 'por_confirmar' and i.decisao = 'alteracao'))
  order by case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 1)::int end,
           case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 2)::int end;
$$;

-- 4. Todas as revisões, para a CartaX --------------------------------------------------------------

-- origem: 'conta' (com login), 'link' (link pessoal) ou 'folha' (importada do Google Sheets).
-- estado: 'valida' (com login, na versão atual), 'por_confirmar' ou 'ultrapassada' (a pergunta mudou depois).
create function todas_as_revisoes() returns table (
  quando timestamptz, codigo text, tema text, numero int, decisao text, comentario text,
  revisor text, escola text, origem text, estado text, importada bigint)
language sql stable security definer set search_path = public as $$
  select x.* from (
    select r.criado_em, q.codigo, q.tema, v.numero, r.decisao, r.comentario, p.alcunha,
           (select string_agg(s.nome, ', ') from school_members m join schools s on s.id = m.school_id where m.user_id = r.revisor_id and m.ativo),
           'conta', case when v.id = versao_mais_recente(q.id) then 'valida' else 'ultrapassada' end, null::bigint
    from reviews r join question_versions v on v.id = r.version_id join questions q on q.id = v.question_id
    left join profiles p on p.id = r.revisor_id
    where q.school_id is null
    union all
    select i.feita_em, i.codigo, q.tema, v.numero, i.decisao, i.comentario, i.revisor_nome, l.escola_nome,
           case when i.link_id is not null or i.version_id is not null then 'link' else 'folha' end, i.estado, i.id
    from reviews_importadas i
    left join questions q on q.codigo = i.codigo and q.school_id is null
    left join question_versions v on v.id = i.version_id
    left join review_links l on l.id = i.link_id
    where i.estado in ('por_confirmar', 'ultrapassada')) x
  where eh_conteudo()
  order by 1 desc;
$$;

-- Onde está a revisão das perguntas base.
create function resumo_da_revisao() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'total', count(*),
    'publicadas', count(*) filter (where q.versao_publicada_id is not null),
    'a_corrigir', count(*) filter (where v.estado = 'a_rever' or exists (
        select 1 from reviews_importadas i where i.codigo = q.codigo and i.estado = 'por_confirmar' and i.decisao = 'alteracao')),
    'aprovadas_por_confirmar', count(*) filter (where v.estado in ('rascunho', 'em_revisao') and exists (
        select 1 from reviews_importadas i where i.codigo = q.codigo and i.estado = 'por_confirmar' and i.decisao = 'aprovada')))
  from questions q join question_versions v on v.id = versao_mais_recente(q.id)
  where q.school_id is null and eh_conteudo();
$$;

-- Permissões: o link funciona sem sessão; o resto pede sessão (e verifica quem é).
revoke execute on function criar_link_revisao(text, text, text[], int), links_de_revisao(), anular_link_revisao(uuid),
  todas_as_revisoes(), resumo_da_revisao() from public, anon;
grant execute on function criar_link_revisao(text, text, text[], int), links_de_revisao(), anular_link_revisao(uuid),
  todas_as_revisoes(), resumo_da_revisao() to authenticated;
grant execute on function perguntas_do_link(text), rever_por_link(text, uuid, text, text) to anon, authenticated;
revoke execute on function ultrapassar_revisoes() from public, anon, authenticated;
