-- CartaX · 0007 · Simulador «Ao volante» e missões «Vê o perigo» guardados na conta
--
-- O simulador e as missões correm no browser (protótipo); quando há sessão, o resultado fica
-- na conta do aluno. O resultado é o que o browser envia (não há como o recalcular aqui): serve
-- para o aluno e a escola acompanharem o treino, não para certificar nada.
-- A escola vê estes resultados com as mesmas regras do resto da atividade (pode_ver_atividade).

alter table hazard_runs add column maximo int;

create policy ler_simulador on sim_runs for select using (pode_ver_atividade(student_id, criado_em));
create policy ler_missoes on hazard_runs for select using (pode_ver_atividade(student_id, criado_em));
revoke insert, update, delete on sim_runs, hazard_runs from anon, authenticated;

-- Mais de 30 resultados em 10 minutos não é treino: recusa (protege a base de envios em ciclo).
create function demasiados_resultados() returns boolean
language sql stable security definer set search_path = public as $$
  select (select count(*) from sim_runs where student_id = auth.uid() and criado_em > now() - interval '10 minutes')
       + (select count(*) from hazard_runs where student_id = auth.uid() and criado_em > now() - interval '10 minutes') >= 30;
$$;

create function registar_simulador(cenario text, decisoes jsonb, certas int, total int) returns uuid
language plpgsql security definer set search_path = public as $$
declare r uuid;
begin
  if auth.uid() is null then raise exception 'sem acesso'; end if;
  if coalesce(length(trim(cenario)), 0) not between 1 and 60 then raise exception 'Cenário inválido.'; end if;
  if total not between 1 and 30 or certas not between 0 and total then raise exception 'Resultado inválido.'; end if;
  if jsonb_typeof(decisoes) <> 'array' or length(decisoes::text) > 4000 then raise exception 'Resultado inválido.'; end if;
  if demasiados_resultados() then raise exception 'Demasiados resultados seguidos. Faz uma pausa.'; end if;
  insert into sim_runs (student_id, cenario, decisoes, certas, total)
  values (auth.uid(), trim(cenario), decisoes, certas, total) returning id into r;
  return r;
end $$;

create function registar_missao(missao text, detecoes jsonb, pontos int, maximo int) returns uuid
language plpgsql security definer set search_path = public as $$
declare r uuid;
begin
  if auth.uid() is null then raise exception 'sem acesso'; end if;
  if coalesce(length(trim(missao)), 0) not between 1 and 60 then raise exception 'Missão inválida.'; end if;
  if maximo not between 1 and 200 or pontos not between 0 and maximo then raise exception 'Resultado inválido.'; end if;
  if jsonb_typeof(detecoes) <> 'array' or length(detecoes::text) > 4000 then raise exception 'Resultado inválido.'; end if;
  if demasiados_resultados() then raise exception 'Demasiados resultados seguidos. Faz uma pausa.'; end if;
  insert into hazard_runs (student_id, missao, detecoes, pontos, maximo)
  values (auth.uid(), trim(missao), detecoes, pontos, maximo) returning id into r;
  return r;
end $$;

-- Os últimos resultados do simulador e das missões de um aluno, para ele e para a escola
-- (só o que a pessoa pode ver). A consulta da ficha já fica registada em ficha_aluno.
create function treino_do_aluno(aluno uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'simulador', coalesce((select jsonb_agg(jsonb_build_object('cenario', x.cenario, 'certas', x.certas, 'total', x.total, 'criado_em', x.criado_em) order by x.criado_em desc)
                 from (select * from sim_runs s where s.student_id = aluno and pode_ver_atividade(aluno, s.criado_em) order by s.criado_em desc limit 10) x), '[]'::jsonb),
    'missoes', coalesce((select jsonb_agg(jsonb_build_object('missao', x.missao, 'pontos', x.pontos, 'maximo', x.maximo, 'criado_em', x.criado_em) order by x.criado_em desc)
                 from (select * from hazard_runs h where h.student_id = aluno and pode_ver_atividade(aluno, h.criado_em) order by h.criado_em desc limit 10) x), '[]'::jsonb))
  where aluno = auth.uid() or pode_ver_atividade(aluno, now());
$$;

-- A lista de alunos passa a contar também o simulador e as missões na última atividade.
create or replace function alunos_da_escola(escola uuid) returns table (
  aluno uuid, alcunha text, desde timestamptz, partilha_historico boolean, instrutor uuid, instrutor_alcunha text,
  pode_ver boolean, ultima_atividade timestamptz, respondidas int, dominadas int, disponiveis int, pct_30_dias numeric)
language sql stable security definer set search_path = public as $$
  with alunos as (
    select e.student_id, e.aceite_em, e.partilha_historico, pode_ver_atividade(e.student_id, now()) as pode
    from enrollments e
    where e.school_id = escola and e.estado = 'ativa' and eh_membro(escola, '{admin,secretaria,instrutor,revisor}'))
  select a.student_id, p.alcunha, a.aceite_em, a.partilha_historico, i.instructor_id, pi.alcunha, a.pode,
         case when a.pode then greatest(
           (select max(r.criado_em) from respostas_visiveis(a.student_id) r),
           (select max(s.criado_em) from sim_runs s where s.student_id = a.student_id and pode_ver_atividade(a.student_id, s.criado_em)),
           (select max(h.criado_em) from hazard_runs h where h.student_id = a.student_id and pode_ver_atividade(a.student_id, h.criado_em))) end,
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
