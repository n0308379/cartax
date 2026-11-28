-- CartaX · 0002 · Contas, perfis e verificação em dois passos (passo 1 da versão do piloto)
--
-- 1. Regras de acesso (RLS) em todas as tabelas. A 0001 só as tinha em 5 das 24.
--    Uma tabela com RLS e sem política não se lê nem se escreve pela API;
--    as Edge Functions, com a chave de serviço, continuam a poder.
-- 2. Os poderes de escola e de plataforma só valem numa sessão confirmada
--    com o segundo fator (aal2). O aluno vê os seus próprios dados sem MFA.
-- 3. O perfil é criado no registo, com a declaração de 16 anos e os termos.
-- 4. Licença de instrutor, confirmada pelo administrador da escola.

-- 1. RLS em todas as tabelas -------------------------------------------------

alter table profiles            enable row level security;
alter table schools             enable row level security;
alter table school_members      enable row level security;
alter table school_invites      enable row level security;
alter table enrollment_codes    enable row level security;
alter table classes             enable row level security;
alter table class_students      enable row level security;
alter table instructor_students enable row level security;
alter table levels              enable row level security;
alter table questions           enable row level security;
alter table options             enable row level security;
alter table scenes              enable row level security;
alter table reviews             enable row level security;
alter table generation_jobs     enable row level security;
alter table sim_runs            enable row level security;
alter table hazard_runs         enable row level security;
alter table xp_events           enable row level security;
alter table assignments         enable row level security;
alter table friendships         enable row level security;

-- 2. Segundo fator ------------------------------------------------------------

-- A sessão foi confirmada com o segundo fator (app autenticadora)?
create function sessao_aal2() returns boolean
language sql stable as $$
  select coalesce(auth.jwt() ->> 'aal', 'aal1') = 'aal2';
$$;

create or replace function eh_membro(escola uuid, perfis perfil_escola[]) returns boolean
language sql stable security definer set search_path = public as $$
  select sessao_aal2() and exists (
    select 1 from school_members m
    where m.school_id = escola and m.user_id = auth.uid()
      and m.ativo and m.perfil = any(perfis));
$$;

create or replace function eh_plataforma(papel text) returns boolean
language sql stable security definer set search_path = public as $$
  select sessao_aal2() and exists (
    select 1 from profiles p where p.id = auth.uid() and p.papel_plataforma = papel);
$$;

-- Os rascunhos são escritos por equipa: o autor também precisa do segundo fator.
drop policy ler_rascunhos on question_versions;
create policy ler_rascunhos on question_versions for select using (
  (autor_id = auth.uid() and sessao_aal2())
  or eh_plataforma('conteudo')
  or exists (select 1 from questions q
             where q.id = question_id and q.school_id is not null
               and eh_membro(q.school_id, '{revisor}')));

-- 3. Perfil criado no registo ---------------------------------------------------

alter table profiles
  add column licenca_instrutor      text,
  add column licenca_confirmada_por uuid references auth.users,
  add column licenca_confirmada_em  timestamptz;

-- No registo por email, a conta só é criada com a declaração de 16 anos e os termos
-- aceites (vêm nos metadados do signUp). No registo pelo Google (mais tarde),
-- o perfil fica por completar e a app pede os dois antes de continuar.
create function criar_perfil() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  m        jsonb := coalesce(new.raw_user_meta_data, '{}');
  por_email boolean := coalesce(new.raw_app_meta_data ->> 'provider', 'email') = 'email';
  declara  boolean := coalesce((m ->> 'declara_16_anos')::boolean, false);
  termos   timestamptz := nullif(m ->> 'aceitou_termos_em', '')::timestamptz;
begin
  if por_email and not declara then
    raise exception 'É preciso ter 16 anos ou mais para criar conta.';
  end if;
  if por_email and termos is null then
    raise exception 'É preciso aceitar os termos de utilização.';
  end if;
  insert into profiles (id, alcunha, declara_16_anos, aceitou_termos_em, versao_termos)
  values (new.id, coalesce(nullif(trim(m ->> 'alcunha'), ''), 'Aluno'), declara, termos, m ->> 'versao_termos');
  return new;
end $$;

create trigger perfil_ao_registar after insert on auth.users
  for each row execute function criar_perfil();

-- O próprio lê e altera o seu perfil, mas só algumas colunas.
create policy ler_proprio_perfil on profiles for select using (id = auth.uid());
create policy alterar_proprio_perfil on profiles for update
  using (id = auth.uid()) with check (id = auth.uid());
revoke insert, update, delete on profiles from anon, authenticated;
grant update (alcunha, licenca_instrutor, declara_16_anos, aceitou_termos_em, versao_termos)
  on profiles to authenticated;

-- O administrador da escola vê o perfil da sua equipa (alcunha e licença).
create policy ler_perfis_da_equipa on profiles for select using (exists (
  select 1 from school_members m
  where m.user_id = profiles.id and eh_membro(m.school_id, '{admin}')));

-- Cada pessoa vê os seus papéis (a app precisa deles para pedir o segundo fator);
-- o administrador vê a equipa da escola.
create policy ler_os_meus_papeis on school_members for select using (user_id = auth.uid());
create policy ler_equipa on school_members for select using (eh_membro(school_id, '{admin}'));
revoke insert, update, delete on school_members from anon, authenticated;

-- Cada pessoa vê as escolas de que faz parte (equipa ou aluno associado).
create policy ler_as_minhas_escolas on schools for select using (
  exists (select 1 from school_members m where m.school_id = schools.id and m.user_id = auth.uid())
  or exists (select 1 from enrollments e where e.school_id = schools.id and e.student_id = auth.uid()));
revoke insert, update, delete on schools from anon, authenticated;

-- 4. Licença de instrutor ---------------------------------------------------------

-- Se o instrutor mudar o número da licença, a confirmação anterior deixa de valer.
create function licenca_alterada() returns trigger
language plpgsql as $$
begin
  if new.licenca_instrutor is distinct from old.licenca_instrutor then
    new.licenca_confirmada_por := null;
    new.licenca_confirmada_em  := null;
    new.revisor_certificado    := false;
  end if;
  return new;
end $$;

create trigger licenca_alterada before update of licenca_instrutor on profiles
  for each row execute function licenca_alterada();

-- O administrador da escola confirma a licença de um instrutor da sua equipa
-- (nunca a sua). Fica registado no histórico de auditoria.
create function confirmar_licenca(instrutor uuid) returns void
language plpgsql security definer set search_path = public as $$
declare escola uuid; lic text;
begin
  if instrutor = auth.uid() then raise exception 'Ninguém confirma a própria licença.'; end if;
  select m.school_id into escola from school_members m
   where m.user_id = instrutor and m.ativo and m.perfil in ('instrutor', 'revisor')
     and eh_membro(m.school_id, '{admin}')
   limit 1;
  if escola is null then raise exception 'sem acesso'; end if;
  select licenca_instrutor into lic from profiles where id = instrutor;
  if coalesce(trim(lic), '') = '' then
    raise exception 'O instrutor ainda não indicou o número da licença.';
  end if;
  update profiles
     set licenca_confirmada_por = auth.uid(), licenca_confirmada_em = now(), revisor_certificado = true
   where id = instrutor;
  insert into audit_log (actor_id, acao, entidade, entidade_id, school_id, detalhe)
  values (auth.uid(), 'confirmar_licenca', 'perfil', instrutor::text, escola,
          jsonb_build_object('licenca', lic));
end $$;

-- 5. Leitura do conteúdo (com a RLS ligada, as tabelas de conteúdo precisam de política) ----

-- Conteúdo base (school_id vazio) ou de uma escola de que a pessoa faz parte.
create function ve_conteudo_da_escola(escola uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select escola is null
      or eh_membro(escola, '{admin,secretaria,instrutor,revisor}')
      or exists (select 1 from enrollments e
                 where e.school_id = escola and e.student_id = auth.uid() and e.estado = 'ativa');
$$;

create policy ler_niveis on levels for select using (ve_conteudo_da_escola(school_id));
create policy ler_perguntas on questions for select using (ve_conteudo_da_escola(school_id));
-- Opções e cenas seguem a versão: só se veem se a versão se puder ver (publicada, ou rascunho para a equipa).
create policy ler_opcoes on options for select using (
  exists (select 1 from question_versions v where v.id = version_id));
create policy ler_cenas on scenes for select using (
  exists (select 1 from question_versions v
          where v.id = version_id and (scenes.estado = 'publicada' or v.estado <> 'publicada')));
