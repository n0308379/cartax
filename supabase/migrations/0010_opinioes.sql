-- CartaX · 0010 · Opiniões de quem experimenta a página principal, sem conta
--
-- 1. O formulário «A sua opinião» (página principal, #opiniao) grava aqui por enviar_opiniao(), sem login.
-- 2. Ninguém lê a tabela pela app sem ser administrador da plataforma com o segundo fator.
--    No painel do Supabase: Table Editor → opinioes.
-- 3. O email é opcional e só serve para responder. Apagar a linha apaga tudo o que se guardou.
--
-- Só depende da 0001 e da 0002: pode correr antes da 0004 à 0009.

create table opinioes (
  id         uuid primary key default gen_random_uuid(),
  criado_em  timestamptz not null default now(),
  quem       text not null check (quem in ('aluno', 'condutor', 'instrutor', 'escola', 'outro')),
  usaria     text not null check (usaria in ('sim', 'talvez', 'nao')),
  gostou     text check (length(gostou) <= 1000),
  mudava     text check (length(mudava) <= 1000),
  email      text check (length(email) <= 200)
);
alter table opinioes enable row level security;
revoke all on opinioes from anon, authenticated;
grant select, delete on opinioes to authenticated;
create policy ler_opinioes on opinioes for select using (eh_plataforma('admin'));
create policy apagar_opinioes on opinioes for delete using (eh_plataforma('admin'));

create function enviar_opiniao(quem text, usaria text, gostou text default null, mudava text default null, email text default null) returns void
language plpgsql security definer set search_path = public as $$
declare
  g text := nullif(trim(coalesce(gostou, '')), ''); m text := nullif(trim(coalesce(mudava, '')), ''); e text := nullif(lower(trim(coalesce(email, ''))), '');
begin
  if quem is null or quem not in ('aluno', 'condutor', 'instrutor', 'escola', 'outro') then raise exception 'Diga quem é.'; end if;
  if usaria is null or usaria not in ('sim', 'talvez', 'nao') then raise exception 'Diga se usaria a CartaX.'; end if;
  if length(g) > 1000 or length(m) > 1000 then raise exception 'O texto é demasiado comprido.'; end if;
  if e is not null and (length(e) > 200 or e !~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$') then raise exception 'O email não parece certo.'; end if;
  -- Travão simples contra abusos: a página é pública e não há login.
  if (select count(*) from opinioes o where o.criado_em > now() - interval '1 hour') >= 60 then raise exception 'Demasiadas opiniões de seguida. Tente mais tarde.'; end if;
  insert into opinioes (quem, usaria, gostou, mudava, email) values (quem, usaria, g, m, e);
end $$;
revoke execute on function enviar_opiniao(text, text, text, text, text) from public;
grant execute on function enviar_opiniao(text, text, text, text, text) to anon, authenticated;
