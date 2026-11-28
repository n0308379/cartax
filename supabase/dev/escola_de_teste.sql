-- CartaX · SÓ PARA O PROJETO DE DESENVOLVIMENTO (cartax-dev). Nunca correr em produção.
-- Enquanto não há backoffice nem convites, isto simula-os para testar a app com o Supabase.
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

-- Para desfazer:
-- delete from enrollments where school_id = (select id from schools where nipc = '999999990');
-- delete from school_members where school_id = (select id from schools where nipc = '999999990');
