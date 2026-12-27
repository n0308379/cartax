-- CartaX · SÓ PARA O PROJETO DE DESENVOLVIMENTO (cartax-dev). Nunca correr em produção.
-- Desde a 0005 há convites e códigos na app (a CartaX cria a escola em «Plataforma CartaX → Escolas»).
-- Este atalho continua a servir para montar depressa uma escola de teste.
-- Como usar: criar as contas na app primeiro; trocar os emails abaixo; correr no SQL Editor.

-- 1. Uma escola de teste (ativa).
insert into schools (nome, nipc, estado)
values ('Escola de teste', '999999990', 'ativa')
on conflict (nipc) do nothing;

-- 2. Tornar uma conta instrutora dessa escola (a app passa a exigir a verificação em dois passos).
insert into school_members (school_id, user_id, perfil)
select s.id, u.id, 'instrutor'
from schools s, auth.users u
where s.nipc = '999999990' and u.email = 'EMAIL_DO_INSTRUTOR@exemplo.pt'
on conflict do nothing;

-- 3. Associar uma conta de aluno à escola (a app passa a mostrar a versão para escolas).
insert into enrollments (student_id, school_id, estado, aceite_em)
select u.id, s.id, 'ativa', now()
from schools s, auth.users u
where s.nipc = '999999990' and u.email = 'EMAIL_DO_ALUNO@exemplo.pt'
  and not exists (select 1 from enrollments e where e.student_id = u.id and e.estado = 'ativa');

-- 4. (Opcional) Simular a confirmação da licença pela escola, para as aprovações publicarem.
--    Sem isto, as aprovações ficam registadas mas as perguntas não são publicadas.
update profiles set revisor_certificado = true, licenca_confirmada_em = now()
where id = (select id from auth.users where email = 'EMAIL_DO_INSTRUTOR@exemplo.pt');

-- 5. (Opcional) Limpar as revisões e as práticas de teste e voltar a pôr as 200 perguntas em revisão.
-- delete from lesson_sessions;   -- só depois da 0004; apaga também as respostas
-- delete from reviews_importadas;  -- só depois da 0006: revisões por link e da folha antiga
-- delete from review_links;        -- só depois da 0009: links pessoais de revisão
-- delete from reviews;
-- update questions set versao_publicada_id = null;
-- update question_versions set estado = 'em_revisao', revisor_id = null, aprovada_em = null where estado in ('publicada', 'a_rever');
-- update scenes set estado = 'em_revisao', revisor_id = null, aprovada_em = null where tipo = 'ilustracao';

-- Para desfazer a escola de teste:
-- delete from enrollments where school_id = (select id from schools where nipc = '999999990');
-- delete from school_members where school_id = (select id from schools where nipc = '999999990');
