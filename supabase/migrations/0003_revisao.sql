-- CartaX · 0003 · Revisão das perguntas com login (passo 2 da versão do piloto)
--
-- Os instrutores das escolas parceiras revêem o conteúdo base dentro da app:
-- aprovam ou pedem correção, com comentário. Uma versão só é publicada quando
-- um instrutor com a licença confirmada (revisor certificado) a aprova e não há
-- pedidos de correção por resolver (BR-35, BR-49, BR-50).

-- 1. Conteúdo base -------------------------------------------------------------

-- O conteúdo base é escrito pela equipa da CartaX, sem autor individual na base de dados.
alter table question_versions alter column autor_id drop not null;

-- Unidade do programa da prova teórica (I-a, I-b, I-c, II, III, IV, V, VI).
alter table questions add column unidade text;

-- Fotografia ou vídeo ainda por fazer: a descrição fica em prompt e o ficheiro vem depois.
-- (a cena de ilustração guarda a descrição para o desenhador em descricao)

-- Quem fez cada revisão era revisor certificado nesse momento?
alter table reviews add column revisor_certificado boolean not null default false;

-- 2. Quem pode rever ---------------------------------------------------------------

-- Instrutores, revisores e administradores de uma escola parceira ativa, ou a equipa
-- de conteúdo da plataforma; sempre numa sessão confirmada com o segundo fator.
create function pode_rever() returns boolean
language sql stable security definer set search_path = public as $$
  select sessao_aal2() and (
    exists (select 1 from school_members m join schools s on s.id = m.school_id
            where m.user_id = auth.uid() and m.ativo and s.estado = 'ativa'
              and m.perfil in ('instrutor', 'revisor', 'admin'))
    or eh_plataforma('conteudo'));
$$;

-- Os revisores leem as versões do conteúdo base ainda por publicar
-- (as opções e as cenas seguem a versão, pelas políticas da 0002).
create policy rever_conteudo_base on question_versions for select using (
  pode_rever() and exists (select 1 from questions q where q.id = question_id and q.school_id is null));

-- As revisões leem-se por quem revê (para ver o que os colegas já disseram); só se escrevem pela função.
create policy ler_revisoes on reviews for select using (revisor_id = auth.uid() or pode_rever());
revoke insert, update, delete on reviews from anon, authenticated;

-- 3. Rever uma pergunta -----------------------------------------------------------

-- decisao: 'aprovada' ou 'alteracao' (pedir correção, com comentário obrigatório).
-- Devolve 'publicada' quando a aprovação publica a versão, ou 'registada'.
create function rever_pergunta(versao uuid, decisao text, comentario text default null) returns text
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

-- 4. Leitura para os ecrãs de revisão (com as regras de acesso de quem pede) ------

-- Lista: a versão mais recente de cada pergunta base, com o resumo das revisões.
create function lista_revisao() returns table (
  versao uuid, codigo text, tema text, unidade text, tema_n int, pergunta_n int,
  enunciado text, estado estado_versao, tipo_cena tipo_cena,
  aprovacoes int, pedidos int, minha text)
language sql stable as $$
  select v.id, q.codigo, q.tema, q.unidade,
         case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 1)::int end,
         case when q.codigo ~ '^\d+\.\d+$' then split_part(q.codigo, '.', 2)::int end,
         v.enunciado, v.estado, q.tipo_cena,
         (select count(*) from reviews r where r.version_id = v.id and r.decisao = 'aprovada')::int,
         (select count(*) from reviews r where r.version_id = v.id and r.decisao = 'alteracao')::int,
         (select r.decisao from reviews r where r.version_id = v.id and r.revisor_id = auth.uid()
           order by r.criado_em desc limit 1)
  from question_versions v
  join questions q on q.id = v.question_id
  where q.school_id is null
    and v.numero = (select max(v2.numero) from question_versions v2 where v2.question_id = v.question_id)
  order by 5, 6, 2;
$$;

-- Ficha completa de uma versão: pergunta, opções com as ajudas, cenas e revisões.
create function pergunta_para_rever(versao uuid) returns jsonb
language sql stable as $$
  select jsonb_build_object(
    'versao', v.id, 'codigo', q.codigo, 'tema', q.tema, 'unidade', q.unidade, 'estado', v.estado,
    'enunciado', v.enunciado, 'regra', v.regra, 'artigo', v.artigo, 'exemplo', v.exemplo,
    'tipo_cena', q.tipo_cena,
    'opcoes', coalesce((select jsonb_agg(jsonb_build_object('ordem', o.ordem, 'texto', o.texto,
                 'correta', o.correta, 'explicacao', o.explicacao) order by o.ordem)
               from options o where o.version_id = v.id), '[]'::jsonb),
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
