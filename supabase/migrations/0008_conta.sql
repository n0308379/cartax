-- CartaX · 0008 · Direitos sobre os dados (RGPD): exportar os meus dados e apagar a minha conta
--
-- Exportar: tudo o que a CartaX guarda sobre a pessoa, num só ficheiro JSON.
-- Apagar: apaga a conta e, em cascata, o perfil, as associações às escolas, o progresso, o
-- simulador e as missões. Não se apaga pela app uma conta que faz parte do histórico do
-- conteúdo (revisões, versões escritas, traduções, gerações de imagens) nem o último
-- administrador de uma escola: nesses casos a pessoa escreve à CartaX, que retira os dados
-- pessoais e deixa o histórico anónimo.
-- O registo de auditoria guarda só o identificador de quem fez cada ação e fica, como prova
-- do que aconteceu (por exemplo, quem consultou a ficha de um aluno).

create function exportar_os_meus_dados() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'exportado_em', now(),
    'conta', (select jsonb_build_object('email', u.email, 'criada_em', p.criado_em, 'alcunha', p.alcunha,
                'declara_16_anos', p.declara_16_anos, 'aceitou_termos_em', p.aceitou_termos_em, 'versao_termos', p.versao_termos,
                'lingua', p.lingua, 'licenca_instrutor', p.licenca_instrutor, 'licenca_confirmada_em', p.licenca_confirmada_em,
                'papel_plataforma', p.papel_plataforma)
              from profiles p join auth.users u on u.id = p.id where p.id = auth.uid()),
    'escolas_como_aluno', coalesce((select jsonb_agg(jsonb_build_object('escola', s.nome, 'estado', e.estado, 'desde', e.aceite_em,
                'ate', e.terminada_em, 'partilha_historico', e.partilha_historico) order by e.aceite_em)
              from enrollments e join schools s on s.id = e.school_id where e.student_id = auth.uid()), '[]'::jsonb),
    'equipa', coalesce((select jsonb_agg(jsonb_build_object('escola', s.nome, 'papel', m.perfil, 'ativo', m.ativo))
              from school_members m join schools s on s.id = m.school_id where m.user_id = auth.uid()), '[]'::jsonb),
    'sessoes', coalesce((select jsonb_agg(jsonb_build_object('inicio', ls.inicio, 'fim', ls.fim, 'tema', l.nome,
                'pct_primeira_tentativa', ls.pct_primeira_tentativa,
                'respostas', (select coalesce(jsonb_agg(jsonb_build_object('pergunta', q.codigo, 'certa', a.certa,
                                'tentativa', a.tentativa, 'em', a.criado_em) order by a.criado_em), '[]'::jsonb)
                              from answers a join question_versions v on v.id = a.version_id join questions q on q.id = v.question_id
                              where a.session_id = ls.id)) order by ls.inicio)
              from lesson_sessions ls left join levels l on l.id = ls.level_id where ls.student_id = auth.uid()), '[]'::jsonb),
    'simulador', coalesce((select jsonb_agg(jsonb_build_object('cenario', x.cenario, 'certas', x.certas, 'total', x.total,
                'decisoes', x.decisoes, 'em', x.criado_em) order by x.criado_em)
              from sim_runs x where x.student_id = auth.uid()), '[]'::jsonb),
    'missoes', coalesce((select jsonb_agg(jsonb_build_object('missao', x.missao, 'pontos', x.pontos, 'maximo', x.maximo,
                'detecoes', x.detecoes, 'em', x.criado_em) order by x.criado_em)
              from hazard_runs x where x.student_id = auth.uid()), '[]'::jsonb),
    'consultas_ao_meu_progresso', coalesce((select jsonb_agg(jsonb_build_object('quando', c.quando, 'quem', c.quem, 'escola', c.escola))
              from consultas_ao_meu_progresso() c), '[]'::jsonb),
    'revisoes_que_fiz', coalesce((select jsonb_agg(jsonb_build_object('pergunta', q.codigo, 'versao', v.numero, 'decisao', r.decisao,
                'comentario', r.comentario, 'em', r.criado_em) order by r.criado_em)
              from reviews r join question_versions v on v.id = r.version_id join questions q on q.id = v.question_id
              where r.revisor_id = auth.uid()), '[]'::jsonb),
    'acoes_registadas', coalesce((select jsonb_agg(jsonb_build_object('acao', a.acao, 'em', a.criado_em) order by a.criado_em)
              from audit_log a where a.actor_id = auth.uid()), '[]'::jsonb))
  where auth.uid() is not null;
$$;

-- O que impede apagar a conta pela app (vazio = pode apagar).
create function porque_nao_apagar() returns text
language sql stable security definer set search_path = public as $$
  select case
    when exists (select 1 from reviews where revisor_id = auth.uid())
      or exists (select 1 from question_versions where autor_id = auth.uid() or revisor_id = auth.uid())
      or exists (select 1 from version_translations where tradutor_id = auth.uid() or revisor_id = auth.uid())
      or exists (select 1 from scenes where revisor_id = auth.uid())
      or exists (select 1 from generation_jobs where criado_por = auth.uid())
      or exists (select 1 from questions where criado_por = auth.uid())
      then 'A tua conta tem revisões ou textos de perguntas registados, que fazem parte do histórico do conteúdo. Escreve à CartaX (skyxlee.eunice.lee@gmail.com): retiramos os teus dados pessoais e o histórico fica anónimo.'
    when exists (select 1 from school_members m where m.user_id = auth.uid() and m.ativo and m.perfil = 'admin'
                 and (select count(*) from school_members x where x.school_id = m.school_id and x.ativo and x.perfil = 'admin') = 1)
      then 'És o único administrador de uma escola. Convida outro administrador antes de apagares a conta.'
  end;
$$;

create function apagar_a_minha_conta(confirmacao text) returns void
language plpgsql security definer set search_path = public as $$
declare motivo text; eu uuid := auth.uid();
begin
  if eu is null then raise exception 'sem acesso'; end if;
  if confirmacao is distinct from 'APAGAR' then raise exception 'Escreve APAGAR para confirmar.'; end if;
  motivo := porque_nao_apagar();
  if motivo is not null then raise exception '%', motivo; end if;
  -- Ligações sem cascata: ficam sem a pessoa.
  update profiles set licenca_confirmada_por = null where licenca_confirmada_por = eu;
  update school_invites set criado_por = null where criado_por = eu;
  update enrollment_codes set criado_por = null where criado_por = eu;
  update assignments set criado_por = null where criado_por = eu;
  update reviews_importadas set confirmada_por = null where confirmada_por = eu;
  delete from instructor_students where instructor_id = eu;
  insert into audit_log (actor_id, acao, entidade, entidade_id) values (eu, 'apagar_conta', 'conta', eu::text);
  delete from auth.users where id = eu;
end $$;
