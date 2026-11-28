/* CartaX · ligação ao Supabase.
   Vazio: a app corre em modo local (contas guardadas só neste browser), para desenvolver e testar.
   Preenchido: a app usa o projeto Supabase indicado.
   Aqui só pode ir o URL do projeto e a chave publicável (sb_publishable_…), que é feita para estar
   no browser: tem os mesmos poderes da antiga chave "anon" e quem decide o acesso são as regras
   da base de dados. NUNCA pôr aqui a chave secreta (sb_secret_…), a antiga "service_role" nem passwords. */
window.CARTAX_CONFIG = {
  // Projeto cartax-dev (desenvolvimento)
  supabaseUrl: "https://ipwanuffsjiliacuemms.supabase.co",
  supabaseKey: "sb_publishable_oKpBWGlIFixvV9lKH08MHw_Y4jwMr2A",
};
