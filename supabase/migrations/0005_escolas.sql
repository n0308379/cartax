-- CartaX · 0005 · Escolas: criar escolas, convidar a equipa e os alunos, e o painel essencial
--
-- 1. A CartaX (administrador da plataforma) cria a escola e recebe o link de convite do
--    primeiro administrador da escola. A escola fica ativa: no piloto, a CartaX confirma a
--    certidão e o alvará à mão antes de a criar.
-- 2. O administrador da escola convida a equipa por link. O link só serve à pessoa com esse
--    email, depois de o confirmar. Não há envio automático de emails: a escola copia o link e
--    envia-o pelo meio que quiser (no futuro, uma Edge Function pode enviá-lo).
-- 3. A equipa cria códigos para os alunos. O aluno entra na escola com o código e escolhe se a
--    escola vê o que já tinha feito antes (partilha do histórico). Pode sair quando quiser.
-- 4. Painel: lista de alunos e ficha de cada aluno; cada consulta da ficha fica registada e o
--    aluno vê quem consultou o seu progresso.
--
-- Os tokens dos convites nunca ficam guardados: só o hash (sha256). Tudo se escreve pelas funções.

-- Auxiliares -------------------------------------------------------------------------

-- NIF/NIPC português: 9 dígitos e dígito de controlo (módulo 11).
create function nipc_valido(n text) returns boolean
language plpgsql immutable as $$
declare s int := 0; r int;
begin
  if n !~ '^\d{9}$' then return false; end if;
  for i in 1..8 loop s := s + substr(n, i, 1)::int * (10 - i); end loop;
  r := s % 11;
  return substr(n, 9, 1)::int = case when r < 2 then 0 else 11 - r end;
end $$;

create function hash_token(token text) returns text
language sql immutable as $$ select encode(sha256(convert_to(token, 'UTF8')), 'hex'); $$;

-- Email com a primeira letra e o domínio visíveis (para o ecrã do convite).
create function email_mascarado(e text) returns text
language sql immutable as $$
  select left(e, 1) || '•••@' || split_part(e, '@', 2);
$$;

-- Código de 8 caracteres sem letras que se confundem (0/O, 1/I/L).
create function novo_codigo() returns text
language plpgsql volatile as $$
declare a text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'; b bytea := uuid_send(gen_random_uuid()); c text := '';
begin
  for i in 0..7 loop c := c || substr(a, 1 + get_byte(b, i) % length(a), 1); end loop;
  return c;
end $$;

-- O email da sessão, confirmado (sem confirmação, um convite não se aceita).
create function email_confirmado() returns text
language sql stable security definer set search_path = public as $$
  select lower(u.email) from auth.users u where u.id = auth.uid() and u.email_confirmed_at is not null;
$$;

alter table school_invites   add column criado_em timestamptz not null default now();
alter table enrollment_codes add column criado_por uuid references auth.users on delete set null,
                             add column criado_em timestamptz not null default now(),
                             add column anulado_em timestamptz,
                             add column usos int not null default 0;
alter table school_invites drop constraint school_invites_criado_por_fkey,
  add constraint school_invites_criado_por_fkey foreign key (criado_por) references auth.users on delete set null;

revoke all on school_invites, enrollment_codes from anon, authenticated;
revoke insert, update, delete on enrollments from anon, authenticated;

-- 1. Escolas criadas pela plataforma --------------------------------------------------

create policy plataforma_le_escolas on schools for select using (eh_plataforma('admin'));

create function criar_convite(escola uuid, email text, perfil perfil_escola) returns text
language plpgsql security definer set search_path = public as $$
declare t text := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
        e text := lower(trim(email));
begin
  if e !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'Email inválido.'; end if;
  if exists (select 1 from school_members m join auth.users u on u.id = m.user_id
             where m.school_id = escola and m.ativo and lower(u.email) = e) then
    raise exception 'Esta pessoa já faz parte da equipa.';
  end if;
  -- Um convite novo para o mesmo email substitui o anterior (o link antigo deixa de servir).
  delete from school_invites i where i.school_id = escola and i.email = e and i.aceite_em is null;
  insert into school_invites (school_id, email, perfil, token_hash, criado_por)
  values (escola, e, perfil, hash_token(t), auth.uid());
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id, detalhe)
  values (auth.uid(), 'convidar_equipa', 'convite', e, escola, jsonb_build_object('perfil', perfil));
  return t;
end $$;
revoke execute on function criar_convite(uuid, text, perfil_escola) from public, anon, authenticated;

-- A CartaX cria a escola e recebe o token do convite do primeiro administrador.
create function criar_escola(nome text, nipc text, email_admin text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare escola uuid; t text;
begin
  if not eh_plataforma('admin') then raise exception 'sem acesso'; end if;
  if coalesce(trim(criar_escola.nome), '') = '' then raise exception 'Falta o nome da escola.'; end if;
  if not nipc_valido(trim(criar_escola.nipc)) then raise exception 'NIPC inválido.'; end if;
  if exists (select 1 from schools s where s.nipc = trim(criar_escola.nipc)) then raise exception 'Já existe uma escola com este NIPC.'; end if;
  insert into schools (nome, nipc, estado, verificacao)
  values (trim(criar_escola.nome), trim(criar_escola.nipc), 'ativa', jsonb_build_object('manual', true, 'por', auth.uid(), 'em', now()))
  returning id into escola;
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id)
  values (auth.uid(), 'criar_escola', 'escola', escola::text, escola);
  t := criar_convite(escola, email_admin, 'admin');
  return jsonb_build_object('escola', escola, 'token', t);
end $$;

create function escolas_da_plataforma() returns table (
  escola uuid, nome text, nipc text, estado estado_escola, alunos int, equipa int, convites_pendentes int, criado_em timestamptz)
language sql stable security definer set search_path = public as $$
  select s.id, s.nome, s.nipc, s.estado,
         (select count(*)::int from enrollments e where e.school_id = s.id and e.estado = 'ativa'),
         (select count(*)::int from school_members m where m.school_id = s.id and m.ativo),
         (select count(*)::int from school_invites i where i.school_id = s.id and i.aceite_em is null and i.expira_em > now()),
         s.criado_em
  from schools s where eh_plataforma('admin')
  order by s.criado_em desc;
$$;

-- 2. Convites da equipa ---------------------------------------------------------------------

-- O administrador da escola (ou a CartaX) convida alguém para a equipa.
create function convidar_equipa(escola uuid, email text, perfil perfil_escola) returns text
language plpgsql security definer set search_path = public as $$
begin
  if not (eh_membro(escola, '{admin}') or eh_plataforma('admin')) then raise exception 'sem acesso'; end if;
  if not exists (select 1 from schools s where s.id = escola and s.estado = 'ativa') then raise exception 'A escola não está ativa.'; end if;
  return criar_convite(escola, email, perfil);
end $$;

create function convites_da_escola(escola uuid) returns table (
  convite uuid, email text, perfil perfil_escola, criado_em timestamptz, expira_em timestamptz)
language sql stable security definer set search_path = public as $$
  select i.id, i.email, i.perfil, i.criado_em, i.expira_em from school_invites i
  where i.school_id = escola and i.aceite_em is null and i.expira_em > now()
    and (eh_membro(escola, '{admin}') or eh_plataforma('admin'))
  order by i.criado_em desc;
$$;

create function anular_convite(convite uuid) returns void
language plpgsql security definer set search_path = public as $$
declare escola uuid;
begin
  select school_id into escola from school_invites where id = convite and aceite_em is null;
  if escola is null or not (eh_membro(escola, '{admin}') or eh_plataforma('admin')) then raise exception 'sem acesso'; end if;
  delete from school_invites where id = convite;
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id)
  values (auth.uid(), 'anular_convite', 'convite', convite::text, escola);
end $$;

-- O que o link mostra antes de aceitar (também sem sessão: o token é secreto).
create function ver_convite(token text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'escola', s.nome, 'perfil', i.perfil, 'email', email_mascarado(i.email),
    'estado', case when i.aceite_em is not null then 'aceite' when i.expira_em <= now() then 'expirado'
                   when s.estado <> 'ativa' then 'escola_inativa' else 'valido' end,
    'meu', i.email = email_confirmado())
  from school_invites i join schools s on s.id = i.school_id
  where i.token_hash = hash_token(token);
$$;

create function aceitar_convite(token text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare c school_invites%rowtype; e text := email_confirmado(); nome_escola text;
begin
  if auth.uid() is null then raise exception 'sem acesso'; end if;
  select * into c from school_invites where token_hash = hash_token(token);
  if not found then raise exception 'Este convite não existe ou foi substituído por outro.'; end if;
  if c.aceite_em is not null then raise exception 'Este convite já foi usado.'; end if;
  if c.expira_em <= now() then raise exception 'Este convite expirou. Pede um novo à escola.'; end if;
  if e is null then raise exception 'Confirma primeiro o teu email (abre o link que recebeste ao criar a conta).'; end if;
  if e <> c.email then raise exception 'Este convite é para outro email. Entra com a conta de %.', email_mascarado(c.email); end if;
  select s.nome into nome_escola from schools s where s.id = c.school_id and s.estado = 'ativa';
  if nome_escola is null then raise exception 'A escola não está ativa.'; end if;
  insert into school_members (school_id, user_id, perfil, ativo) values (c.school_id, auth.uid(), c.perfil, true)
  on conflict (school_id, user_id) do update set perfil = excluded.perfil, ativo = true;
  update school_invites set aceite_em = now() where id = c.id;
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id, detalhe)
  values (auth.uid(), 'aceitar_convite', 'convite', c.id::text, c.school_id, jsonb_build_object('perfil', c.perfil));
  return jsonb_build_object('escola', c.school_id, 'nome', nome_escola, 'perfil', c.perfil);
end $$;

-- A equipa da escola, para o administrador: quem é, o papel e a licença.
create function equipa_da_escola(escola uuid) returns table (
  utilizador uuid, alcunha text, email text, perfil perfil_escola, ativo boolean,
  licenca_instrutor text, licenca_confirmada_em timestamptz)
language sql stable security definer set search_path = public as $$
  select m.user_id, p.alcunha, u.email, m.perfil, m.ativo, p.licenca_instrutor, p.licenca_confirmada_em
  from school_members m join profiles p on p.id = m.user_id join auth.users u on u.id = m.user_id
  where m.school_id = escola and (eh_membro(escola, '{admin}') or eh_plataforma('admin'))
  order by m.ativo desc, m.perfil, p.alcunha;
$$;

-- Tirar alguém da equipa (fica registado; volta com um convite novo). A escola nunca fica sem administrador.
create function desativar_membro(escola uuid, utilizador uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not (eh_membro(escola, '{admin}') or eh_plataforma('admin')) then raise exception 'sem acesso'; end if;
  if exists (select 1 from school_members m where m.school_id = escola and m.user_id = utilizador and m.perfil = 'admin' and m.ativo)
     and (select count(*) from school_members m where m.school_id = escola and m.perfil = 'admin' and m.ativo) = 1 then
    raise exception 'A escola ficaria sem administrador. Convida outro administrador primeiro.';
  end if;
  update school_members set ativo = false where school_id = escola and user_id = utilizador;
  if not found then raise exception 'Esta pessoa não faz parte da equipa.'; end if;
  delete from instructor_students where school_id = escola and instructor_id = utilizador;
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id)
  values (auth.uid(), 'desativar_membro', 'perfil', utilizador::text, escola);
end $$;

-- 3. Códigos para os alunos --------------------------------------------------------------------

create function criar_codigo_alunos(escola uuid, dias int default 30) returns text
language plpgsql security definer set search_path = public as $$
declare c text;
begin
  if not eh_membro(escola, '{admin,secretaria,instrutor}') then raise exception 'sem acesso'; end if;
  if not exists (select 1 from schools s where s.id = escola and s.estado = 'ativa') then raise exception 'A escola não está ativa.'; end if;
  if dias not between 1 and 180 then raise exception 'O código vale entre 1 e 180 dias.'; end if;
  loop
    c := novo_codigo();
    exit when not exists (select 1 from enrollment_codes where codigo = c);
  end loop;
  insert into enrollment_codes (codigo, school_id, expira_em, criado_por)
  values (c, escola, now() + make_interval(days => dias), auth.uid());
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id)
  values (auth.uid(), 'criar_codigo', 'codigo', c, escola);
  return c;
end $$;

create function codigos_da_escola(escola uuid) returns table (
  codigo text, criado_em timestamptz, expira_em timestamptz, usos int, criado_por text)
language sql stable security definer set search_path = public as $$
  select k.codigo, k.criado_em, k.expira_em, k.usos, p.alcunha
  from enrollment_codes k left join profiles p on p.id = k.criado_por
  where k.school_id = escola and k.anulado_em is null and k.expira_em > now()
    and eh_membro(escola, '{admin,secretaria,instrutor}')
  order by k.criado_em desc;
$$;

create function anular_codigo(codigo text) returns void
language plpgsql security definer set search_path = public as $$
declare escola uuid;
begin
  select school_id into escola from enrollment_codes k where k.codigo = upper(anular_codigo.codigo) and k.anulado_em is null;
  if escola is null or not eh_membro(escola, '{admin,secretaria,instrutor}') then raise exception 'sem acesso'; end if;
  update enrollment_codes k set anulado_em = now() where k.codigo = upper(anular_codigo.codigo);
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id)
  values (auth.uid(), 'anular_codigo', 'codigo', upper(anular_codigo.codigo), escola);
end $$;

-- Normaliza o que o aluno escreve: maiúsculas, sem espaços nem hífenes.
create function limpar_codigo(c text) returns text
language sql immutable as $$ select upper(regexp_replace(coalesce(c, ''), '[\s-]', '', 'g')); $$;

create function ver_codigo(codigo text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('escola', s.nome,
    'estado', case when k.anulado_em is not null or k.expira_em <= now() then 'expirado'
                   when s.estado <> 'ativa' then 'escola_inativa' else 'valido' end)
  from enrollment_codes k join schools s on s.id = k.school_id
  where k.codigo = limpar_codigo(ver_codigo.codigo);
$$;

-- O aluno entra na escola com o código. partilhar: a escola vê também o que fez antes.
create function entrar_na_escola(codigo text, partilhar boolean default false) returns jsonb
language plpgsql security definer set search_path = public as $$
declare k enrollment_codes%rowtype; nome_escola text; atual record;
begin
  if auth.uid() is null then raise exception 'sem acesso'; end if;
  select * into k from enrollment_codes c where c.codigo = limpar_codigo(entrar_na_escola.codigo);
  if not found then raise exception 'Este código não existe. Confirma-o com a tua escola.'; end if;
  if k.anulado_em is not null or k.expira_em <= now() then raise exception 'Este código já não é válido. Pede um novo à tua escola.'; end if;
  select s.nome into nome_escola from schools s where s.id = k.school_id and s.estado = 'ativa';
  if nome_escola is null then raise exception 'A escola não está ativa.'; end if;
  if exists (select 1 from school_members m where m.school_id = k.school_id and m.user_id = auth.uid() and m.ativo) then
    raise exception 'Já fazes parte da equipa desta escola.';
  end if;
  select e.id, e.school_id, s.nome into atual from enrollments e join schools s on s.id = e.school_id
   where e.student_id = auth.uid() and e.estado = 'ativa';
  if atual.id is not null and atual.school_id <> k.school_id then
    raise exception 'Já estás associado à escola %. Para mudar, sai primeiro dessa escola na tua conta.', atual.nome;
  end if;
  if atual.id is null then
    insert into enrollments (student_id, school_id, estado, partilha_historico, aceite_em)
    values (auth.uid(), k.school_id, 'ativa', partilhar, now());
    update enrollment_codes c set usos = usos + 1 where c.codigo = k.codigo;
    insert into audit_log (actor_id, acao, entidade, entidade_id, school_id, detalhe)
    values (auth.uid(), 'entrar_na_escola', 'aluno', auth.uid()::text, k.school_id,
            jsonb_build_object('codigo', k.codigo, 'partilha_historico', partilhar));
  end if;
  return jsonb_build_object('escola', k.school_id, 'nome', nome_escola);
end $$;

create function partilhar_historico(partilhar boolean) returns void
language plpgsql security definer set search_path = public as $$
declare escola uuid;
begin
  update enrollments set partilha_historico = partilhar
   where student_id = auth.uid() and estado = 'ativa' returning school_id into escola;
  if escola is null then raise exception 'Não estás associado a nenhuma escola.'; end if;
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id, detalhe)
  values (auth.uid(), 'partilhar_historico', 'aluno', auth.uid()::text, escola, jsonb_build_object('partilha_historico', partilhar));
end $$;

create function sair_da_escola() returns void
language plpgsql security definer set search_path = public as $$
declare escola uuid;
begin
  update enrollments set estado = 'terminada', terminada_em = now()
   where student_id = auth.uid() and estado = 'ativa' returning school_id into escola;
  if escola is null then raise exception 'Não estás associado a nenhuma escola.'; end if;
  delete from instructor_students where school_id = escola and student_id = auth.uid();
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id)
  values (auth.uid(), 'sair_da_escola', 'aluno', auth.uid()::text, escola);
end $$;

-- 4. Painel essencial ------------------------------------------------------------------------

-- A ver_aluno da 0001 dá lugar à ficha_aluno (mais completa, com o mesmo registo da consulta).
drop function if exists ver_aluno(uuid);

-- O administrador atribui um instrutor responsável a cada aluno (o instrutor passa a ver o
-- progresso desse aluno). instrutor vazio tira a atribuição.
create function atribuir_instrutor(aluno uuid, instrutor uuid) returns void
language plpgsql security definer set search_path = public as $$
declare escola uuid;
begin
  select e.school_id into escola from enrollments e where e.student_id = aluno and e.estado = 'ativa';
  if escola is null or not eh_membro(escola, '{admin}') then raise exception 'sem acesso'; end if;
  if instrutor is not null and not exists (select 1 from school_members m where m.school_id = escola
      and m.user_id = instrutor and m.ativo and m.perfil in ('instrutor', 'revisor')) then
    raise exception 'Escolhe um instrutor da equipa.';
  end if;
  delete from instructor_students i where i.school_id = escola and i.student_id = aluno;
  if instrutor is not null then
    insert into instructor_students (school_id, instructor_id, student_id) values (escola, instrutor, aluno);
  end if;
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id, detalhe)
  values (auth.uid(), 'atribuir_instrutor', 'aluno', aluno::text, escola, jsonb_build_object('instrutor', instrutor));
end $$;

-- Respostas que quem pede pode ver (o aluno, ou a equipa com acesso e dentro da partilha do histórico).
create function respostas_visiveis(aluno uuid) returns table (
  question_id uuid, level_id uuid, certa boolean, tentativa smallint, criado_em timestamptz, session_id uuid)
language sql stable security definer set search_path = public as $$
  select v.question_id, q.level_id, a.certa, a.tentativa, a.criado_em, a.session_id
  from answers a
  join lesson_sessions s on s.id = a.session_id
  join question_versions v on v.id = a.version_id
  join questions q on q.id = v.question_id
  where s.student_id = aluno and pode_ver_atividade(aluno, a.criado_em);
$$;
revoke execute on function respostas_visiveis(uuid) from public, anon, authenticated;

create function perguntas_disponiveis(escola uuid) returns int
language sql stable security definer set search_path = public as $$
  select count(*)::int from questions q join question_versions v on v.id = q.versao_publicada_id and v.estado = 'publicada'
  where q.school_id is null or q.school_id = escola;
$$;

-- Lista de alunos da escola, para a equipa. Os números só aparecem a quem pode ver o progresso
-- desse aluno (administrador; instrutor responsável; secretaria, se a escola o permitir).
create function alunos_da_escola(escola uuid) returns table (
  aluno uuid, alcunha text, desde timestamptz, partilha_historico boolean, instrutor uuid, instrutor_alcunha text,
  pode_ver boolean, ultima_atividade timestamptz, respondidas int, dominadas int, disponiveis int, pct_30_dias numeric)
language sql stable security definer set search_path = public as $$
  with alunos as (
    select e.student_id, e.aceite_em, e.partilha_historico, pode_ver_atividade(e.student_id, now()) as pode
    from enrollments e
    where e.school_id = escola and e.estado = 'ativa' and eh_membro(escola, '{admin,secretaria,instrutor,revisor}'))
  select a.student_id, p.alcunha, a.aceite_em, a.partilha_historico, i.instructor_id, pi.alcunha, a.pode,
         case when a.pode then (select max(r.criado_em) from respostas_visiveis(a.student_id) r) end,
         case when a.pode then (select count(distinct r.question_id)::int from respostas_visiveis(a.student_id) r) end,
         case when a.pode then (select count(*)::int from (
             select distinct on (r.question_id) r.certa from respostas_visiveis(a.student_id) r
             order by r.question_id, r.criado_em desc) u where u.certa) end,
         perguntas_disponiveis(escola),
         case when a.pode then (select round(100.0 * count(*) filter (where r.certa) / nullif(count(*), 0), 0)
             from respostas_visiveis(a.student_id) r where r.tentativa = 1 and r.criado_em > now() - interval '30 days') end
  from alunos a
  join profiles p on p.id = a.student_id
  left join instructor_students i on i.school_id = escola and i.student_id = a.student_id
  left join profiles pi on pi.id = i.instructor_id
  order by p.alcunha;
$$;

-- Ficha do aluno: progresso por tema, perguntas a rever e sessões. Cada consulta fica registada.
create function ficha_aluno(aluno uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare escola uuid; r jsonb;
begin
  if aluno = auth.uid() or not pode_ver_atividade(aluno, now()) then raise exception 'sem acesso'; end if;
  select e.school_id into escola from enrollments e where e.student_id = aluno and e.estado = 'ativa';
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id)
  values (auth.uid(), 'ver_aluno', 'aluno', aluno::text, escola);
  with resp as (select * from respostas_visiveis(aluno)),
  ultimas as (select distinct on (question_id) question_id, level_id, certa, criado_em from resp order by question_id, criado_em desc)
  select jsonb_build_object(
    'aluno', aluno, 'alcunha', p.alcunha, 'desde', e.aceite_em, 'partilha_historico', e.partilha_historico,
    'instrutor', (select pi.alcunha from instructor_students i join profiles pi on pi.id = i.instructor_id
                  where i.school_id = escola and i.student_id = aluno),
    'temas', (select jsonb_agg(jsonb_build_object('tema_n', l.ordem, 'nome', l.nome,
                'disponiveis', (select count(*) from questions q join question_versions v on v.id = q.versao_publicada_id and v.estado = 'publicada' where q.level_id = l.id),
                'respondidas', (select count(*) from ultimas u where u.level_id = l.id),
                'dominadas', (select count(*) from ultimas u where u.level_id = l.id and u.certa)) order by l.ordem)
              from levels l where l.school_id is null or l.school_id = escola),
    'a_rever', coalesce((select jsonb_agg(jsonb_build_object('codigo', q.codigo, 'enunciado', v.enunciado, 'quando', u.criado_em)
                  order by u.criado_em desc)
              from ultimas u join questions q on q.id = u.question_id
              left join question_versions v on v.id = q.versao_publicada_id
              where not u.certa), '[]'::jsonb),
    'sessoes', coalesce((select jsonb_agg(x order by x->>'inicio' desc) from (
                select jsonb_build_object('inicio', s.inicio, 'tema', l.nome,
                  'respostas', (select count(*) from resp where resp.session_id = s.id),
                  'pct', s.pct_primeira_tentativa) x
                from lesson_sessions s left join levels l on l.id = s.level_id
                where s.student_id = aluno and pode_ver_atividade(aluno, s.inicio)
                  and exists (select 1 from resp where resp.session_id = s.id)
                order by s.inicio desc limit 20) y), '[]'::jsonb))
  into r
  from profiles p join enrollments e on e.student_id = p.id and e.estado = 'ativa'
  where p.id = aluno;
  return r;
end $$;

-- O aluno vê quem da escola consultou a sua ficha, e quando.
create function consultas_ao_meu_progresso() returns table (quando timestamptz, quem text, escola text)
language sql stable security definer set search_path = public as $$
  select a.criado_em, p.alcunha, s.nome
  from audit_log a left join profiles p on p.id = a.actor_id left join schools s on s.id = a.school_id
  where a.acao = 'ver_aluno' and a.entidade_id = auth.uid()::text
  order by a.criado_em desc limit 100;
$$;
