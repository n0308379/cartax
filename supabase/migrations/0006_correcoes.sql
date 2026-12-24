-- CartaX · 0006 · Correções das perguntas e revisões feitas na ficha sem login
--
-- 1. A CartaX (conteúdo ou administrador da plataforma) trata os pedidos de correção: escreve
--    a versão nova da pergunta, que volta à revisão. A versão anterior fica retirada (se estava
--    publicada, continua a aparecer aos alunos até a nova ser aprovada).
-- 2. As revisões feitas na ficha sem login (Google Forms) entram como «por confirmar». Quem
--    as fez confirma-as com login na ficha de revisão da app; passam então a revisões normais.
--    Só se confirmam se o texto não mudou desde a revisão.

create function eh_conteudo() returns boolean
language sql stable security definer set search_path = public as $$
  select eh_plataforma('conteudo') or eh_plataforma('admin');
$$;

-- 1. Correções ------------------------------------------------------------------------------

-- Publicar uma versão nova retira a anterior (antes ficava também «publicada»).
create or replace function rever_pergunta(versao uuid, decisao text, comentario text default null) returns text
language plpgsql security definer set search_path = public as $$
declare
  v question_versions;
  q questions;
  certificado boolean;
  pedidos int;
begin
  if not pode_rever() then raise exception 'sem acesso'; end if;
  select * into v from question_versions where id = versao for update;
  if not found then raise exception 'Pergunta não encontrada.'; end if;
  select * into q from questions where id = v.question_id;
  if q.school_id is not null then raise exception 'sem acesso'; end if;
  if v.estado not in ('rascunho', 'em_revisao', 'a_rever') then raise exception 'Esta versão já não está em revisão.'; end if;
  if v.autor_id = auth.uid() then raise exception 'Ninguém revê uma pergunta que escreveu.'; end if;
  if decisao not in ('aprovada', 'alteracao') then raise exception 'Decisão inválida.'; end if;
  if decisao = 'alteracao' and coalesce(trim(comentario), '') = '' then
    raise exception 'Escreve o que tem de ser corrigido.';
  end if;

  select coalesce(p.revisor_certificado, false) into certificado from profiles p where p.id = auth.uid();
  insert into reviews (version_id, revisor_id, decisao, comentario, revisor_certificado)
  values (versao, auth.uid(), decisao, nullif(trim(comentario), ''), certificado);
  insert into audit_log (actor_id, acao, entidade, entidade_id, detalhe)
  values (auth.uid(), 'rever_pergunta', 'question_version', versao::text,
          jsonb_build_object('codigo', q.codigo, 'decisao', decisao, 'certificado', certificado));

  select count(*) into pedidos from reviews r where r.version_id = versao and r.decisao = 'alteracao';
  if decisao = 'aprovada' and certificado and pedidos = 0 then
    update question_versions set estado = 'retirada'
     where question_id = v.question_id and estado = 'publicada' and id <> versao;
    update question_versions set estado = 'publicada', revisor_id = auth.uid(), aprovada_em = now() where id = versao;
    update questions set versao_publicada_id = versao where id = v.question_id;
    update scenes set estado = 'publicada', revisor_id = auth.uid(), aprovada_em = now()
     where version_id = versao and tipo = 'ilustracao';
    return 'publicada';
  end if;
  if decisao = 'alteracao' and v.estado <> 'a_rever' then
    update question_versions set estado = 'a_rever' where id = versao;
  end if;
  return 'registada';
end $$;

-- A versão mais recente de uma pergunta base.
create function versao_mais_recente(pergunta uuid) returns uuid
language sql stable security definer set search_path = public as $$
  select v.id from question_versions v where v.question_id = pergunta order by v.numero desc limit 1;
$$;

-- Pedidos de correção por tratar: a versão mais recente está «a rever».
create function pedidos_de_correcao() returns table (
  versao uuid, codigo text, tema text, numero int, enunciado text, publicada boolean, pedidos jsonb)
language sql stable security definer set search_path = public as $$
  select v.id, q.codigo, q.tema, v.numero, v.enunciado, q.versao_publicada_id is not null,
         (select jsonb_agg(jsonb_build_object('revisor', p.alcunha, 'comentario', r.comentario, 'criado_em', r.criado_em) order by r.criado_em)
            from reviews r left join profiles p on p.id = r.revisor_id
           where r.version_id = v.id and r.decisao = 'alteracao')
  from questions q join question_versions v on v.id = versao_mais_recente(q.id)
  where eh_conteudo() and q.school_id is null and v.estado = 'a_rever'
  order by case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 1)::int end,
           case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 2)::int end;
$$;

-- Tudo o que é preciso para escrever a versão nova (de um pedido, ou de qualquer pergunta pelo código).
create function pergunta_para_corrigir(codigo text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'versao', v.id, 'codigo', q.codigo, 'tema', q.tema, 'numero', v.numero, 'estado', v.estado, 'tipo_cena', q.tipo_cena,
    'enunciado', v.enunciado, 'regra', v.regra, 'artigo', v.artigo, 'exemplo', v.exemplo,
    'publicada', q.versao_publicada_id is not null,
    'opcoes', (select jsonb_agg(jsonb_build_object('texto', o.texto, 'correta', o.correta, 'explicacao', o.explicacao) order by o.ordem)
                 from options o where o.version_id = v.id),
    'cena', (select jsonb_build_object('tipo', c.tipo, 'descricao', c.descricao, 'prompt', c.prompt, 'elementos_criticos', c.elementos_criticos)
               from scenes c where c.version_id = v.id order by c.tipo limit 1),
    'pedidos', coalesce((select jsonb_agg(jsonb_build_object('revisor', p.alcunha, 'comentario', r.comentario, 'criado_em', r.criado_em) order by r.criado_em)
                 from reviews r left join profiles p on p.id = r.revisor_id
                where r.version_id = v.id and r.decisao = 'alteracao'), '[]'::jsonb))
  from questions q join question_versions v on v.id = versao_mais_recente(q.id)
  where eh_conteudo() and q.school_id is null and q.codigo = trim(pergunta_para_corrigir.codigo);
$$;

-- Escreve a versão nova. dados: enunciado, regra, artigo, exemplo,
-- opcoes [{texto, correta, explicacao}] (2 a 4, uma certa, ajuda em cada errada) e, opcional,
-- cena {descricao} (ilustração) ou {prompt} (fotografia). Sem cena, mantém a da versão anterior.
create function corrigir_pergunta(versao uuid, dados jsonb) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v question_versions; q questions; nova uuid; o jsonb; n int := 0; certas int := 0; c scenes;
begin
  if not (eh_conteudo()) then raise exception 'sem acesso'; end if;
  select * into v from question_versions where id = versao for update;
  if not found then raise exception 'Pergunta não encontrada.'; end if;
  select * into q from questions where id = v.question_id;
  if q.school_id is not null then raise exception 'sem acesso'; end if;
  if versao_mais_recente(q.id) <> versao then raise exception 'Já existe uma versão mais recente desta pergunta.'; end if;
  if coalesce(trim(dados->>'enunciado'), '') = '' then raise exception 'Falta o enunciado.'; end if;
  if coalesce(trim(dados->>'regra'), '') = '' then raise exception 'Falta a explicação (a regra).'; end if;
  if coalesce(trim(dados->>'artigo'), '') = '' then raise exception 'Falta a base legal.'; end if;
  if coalesce(trim(dados->>'exemplo'), '') = '' then raise exception 'Falta o exemplo.'; end if;
  if jsonb_typeof(dados->'opcoes') <> 'array' or jsonb_array_length(dados->'opcoes') not between 2 and 4 then
    raise exception 'A pergunta tem de ter entre 2 e 4 respostas.';
  end if;
  for o in select * from jsonb_array_elements(dados->'opcoes') loop
    if coalesce(trim(o->>'texto'), '') = '' then raise exception 'Há uma resposta sem texto.'; end if;
    if coalesce((o->>'correta')::boolean, false) then certas := certas + 1;
    elsif coalesce(trim(o->>'explicacao'), '') = '' then raise exception 'Cada resposta errada precisa da sua ajuda.'; end if;
  end loop;
  if certas <> 1 then raise exception 'Tem de haver exatamente uma resposta certa.'; end if;

  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado, autor_id)
  values (q.id, v.numero + 1, trim(dados->>'enunciado'), trim(dados->>'artigo'), trim(dados->>'regra'),
          trim(dados->>'exemplo'), 'em_revisao', auth.uid())
  returning id into nova;
  for o in select * from jsonb_array_elements(dados->'opcoes') loop
    n := n + 1;
    insert into options (version_id, ordem, texto, correta, explicacao)
    values (nova, n, trim(o->>'texto'), coalesce((o->>'correta')::boolean, false),
            case when coalesce((o->>'correta')::boolean, false) then null else trim(o->>'explicacao') end);
  end loop;
  for c in select * from scenes s where s.version_id = versao loop
    insert into scenes (version_id, tipo, descricao, versao_desenhador, prompt, ficheiro_path, elementos_criticos, estado)
    values (nova, c.tipo,
            case when c.tipo = 'ilustracao' and dados->'cena' ? 'descricao' then dados->'cena'->'descricao' else c.descricao end,
            c.versao_desenhador,
            case when c.tipo = 'fotografia' and dados->'cena' ? 'prompt' then dados->'cena'->>'prompt' else c.prompt end,
            c.ficheiro_path, c.elementos_criticos, 'em_revisao');
  end loop;
  -- A versão anterior sai da revisão; se estava publicada, continua até a nova ser aprovada.
  if v.estado <> 'publicada' then update question_versions set estado = 'retirada' where id = versao; end if;
  insert into audit_log (actor_id, acao, entidade, entidade_id, detalhe)
  values (auth.uid(), 'corrigir_pergunta', 'question_version', nova::text,
          jsonb_build_object('codigo', q.codigo, 'anterior', versao, 'numero', v.numero + 1));
  return nova;
end $$;

-- 2. Revisões feitas na ficha, sem login ------------------------------------------------------

create table reviews_importadas (
  id            bigint generated always as identity primary key,
  codigo        text not null,
  decisao       text not null check (decisao in ('aprovada', 'alteracao')),
  comentario    text,
  revisor_nome  text not null,
  feita_em      timestamptz not null,
  versao_texto  text,            -- a «versão do texto» que a ficha mostrou ao revisor
  texto_igual   boolean not null, -- o texto da pergunta no site ainda era esse quando se importou
  estado        text not null default 'por_confirmar' check (estado in ('por_confirmar', 'confirmada', 'descartada')),
  confirmada_por uuid references auth.users on delete set null,
  tratada_em    timestamptz,
  review_id     uuid references reviews on delete set null,
  importada_em  timestamptz not null default now(),
  unique (codigo, revisor_nome, feita_em)
);
alter table reviews_importadas enable row level security;
revoke all on reviews_importadas from anon, authenticated;

-- As revisões por confirmar de uma pergunta (para a ficha de revisão da app).
-- confirmavel: o texto não mudou e a pergunta ainda está na primeira versão.
create function revisoes_por_confirmar(versao uuid) returns table (
  id bigint, decisao text, comentario text, revisor_nome text, feita_em timestamptz, confirmavel boolean)
language sql stable security definer set search_path = public as $$
  select i.id, i.decisao, i.comentario, i.revisor_nome, i.feita_em,
         i.texto_igual and v.numero = 1 and v.estado in ('rascunho', 'em_revisao', 'a_rever')
  from question_versions v join questions q on q.id = v.question_id
  join reviews_importadas i on i.codigo = q.codigo and i.estado = 'por_confirmar'
  where v.id = versao and q.school_id is null and pode_rever()
  order by i.feita_em;
$$;

-- «Esta revisão é minha»: passa a revisão normal, em nome de quem confirma.
create function confirmar_revisao_importada(importada bigint) returns text
language plpgsql security definer set search_path = public as $$
declare i reviews_importadas; v uuid; num int; r text;
begin
  if not pode_rever() then raise exception 'sem acesso'; end if;
  select * into i from reviews_importadas where id = importada and estado = 'por_confirmar' for update;
  if not found then raise exception 'Esta revisão já foi tratada.'; end if;
  select versao_mais_recente(q.id) into v from questions q where q.codigo = i.codigo and q.school_id is null;
  select numero into num from question_versions where id = v;
  if not i.texto_igual or num <> 1 then raise exception 'O texto mudou desde esta revisão. Revê a pergunta de novo.'; end if;
  r := rever_pergunta(v, i.decisao, coalesce(i.comentario, case when i.decisao = 'alteracao' then '(sem comentário na ficha)' end));
  update reviews_importadas
     set estado = 'confirmada', confirmada_por = auth.uid(), tratada_em = now(),
         review_id = (select id from reviews where version_id = v and revisor_id = auth.uid() order by criado_em desc limit 1)
   where id = importada;
  return r;
end $$;

-- A CartaX descarta uma revisão importada (repetida, de teste ou de quem não está na equipa).
create function descartar_revisao_importada(importada bigint) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not eh_conteudo() then raise exception 'sem acesso'; end if;
  update reviews_importadas set estado = 'descartada', tratada_em = now(), confirmada_por = auth.uid()
   where id = importada and estado = 'por_confirmar';
  if not found then raise exception 'Esta revisão já foi tratada.'; end if;
end $$;

-- Resumo para a CartaX: as revisões importadas por confirmar, por revisor.
create function revisoes_importadas_por_confirmar() returns table (
  id bigint, codigo text, decisao text, comentario text, revisor_nome text, feita_em timestamptz, texto_igual boolean)
language sql stable security definer set search_path = public as $$
  select i.id, i.codigo, i.decisao, i.comentario, i.revisor_nome, i.feita_em, i.texto_igual
  from reviews_importadas i where eh_conteudo() and i.estado = 'por_confirmar'
  order by i.revisor_nome, i.feita_em;
$$;
