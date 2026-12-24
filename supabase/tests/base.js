// Base comum dos testes: Postgres 17 em memória (PGlite) com uma simulação mínima
// do esquema auth do Supabase e as permissões que o Supabase dá por omissão.
const { PGlite } = require("@electric-sql/pglite");
const fs = require("fs");
const path = require("path");

async function criarBase() {
  const db = new PGlite();
  await db.exec(`
    create schema auth;
    create table auth.users (
      id uuid primary key,
      email text,
      email_confirmed_at timestamptz,
      raw_user_meta_data jsonb not null default '{}',
      raw_app_meta_data  jsonb not null default '{"provider": "email"}'
    );
    create function auth.uid() returns uuid language sql stable as
      $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
    create function auth.jwt() returns jsonb language sql stable as
      $$ select coalesce(nullif(current_setting('request.jwt.claims', true), ''), '{}')::jsonb $$;
    create role anon;
    create role authenticated;
    grant usage on schema public, auth to anon, authenticated;
    grant execute on all functions in schema auth to anon, authenticated;
    -- como no Supabase: tudo concedido por omissão, a proteção vem das regras de acesso
    alter default privileges in schema public grant all on tables to anon, authenticated;
    alter default privileges in schema public grant all on sequences to anon, authenticated;
    alter default privileges in schema public grant execute on functions to anon, authenticated;
  `);
  const dir = path.join(__dirname, "..", "migrations");
  for (const f of fs.readdirSync(dir).filter((f) => f.endsWith(".sql")).sort()) {
    await db.exec(fs.readFileSync(path.join(dir, f), "utf8"));
  }

  // Corre uma consulta como um utilizador autenticado. aal: 'aal1' (só password) ou 'aal2' (com o segundo fator).
  async function como(user, sql, params, aal = "aal2") {
    await db.exec("set role authenticated");
    await db.query("select set_config('request.jwt.claim.sub', $1, false)", [user]);
    await db.query("select set_config('request.jwt.claims', $1, false)", [JSON.stringify({ sub: user, aal })]);
    try { return (await db.query(sql, params)).rows; }
    catch (e) { return "ERRO: " + e.message; }
    finally { await db.exec("reset role"); }
  }

  // Cria um utilizador como o signUp do Supabase (o perfil é criado pelo gatilho).
  // email: por omissão <últimos 4 do id>@teste.pt, já confirmado.
  async function criarUtilizador(id, meta = {}, provider = "email", email = null, confirmado = true) {
    const m = { alcunha: "u", declara_16_anos: true, aceitou_termos_em: new Date().toISOString(), versao_termos: "v0", ...meta };
    await db.query("insert into auth.users (id, email, email_confirmed_at, raw_user_meta_data, raw_app_meta_data) values ($1, $2, $3, $4, $5)",
      [id, email || id.slice(-4) + "@teste.pt", confirmado ? new Date().toISOString() : null, JSON.stringify(m), JSON.stringify({ provider })]);
  }

  return { db, como, criarUtilizador };
}

function relatorio(res) {
  let ok = 0;
  for (const [n, got, exp] of res) {
    const p = JSON.stringify(got) === JSON.stringify(exp);
    if (p) ok++;
    console.log((p ? "OK   " : "FALHA") + " " + n + " (obtido " + JSON.stringify(got) + ")");
  }
  console.log(ok + "/" + res.length + " testes passaram");
  if (ok !== res.length) process.exitCode = 1;
}

module.exports = { criarBase, relatorio };
