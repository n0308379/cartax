/* CartaX · códigos de 6 dígitos das apps autenticadoras (TOTP, RFC 6238), para o modo local.
   No modo Supabase quem gera e verifica é o Supabase Auth; este ficheiro só serve para
   desenvolver e testar sem servidor, com uma app autenticadora verdadeira. */
(function (raiz) {
  "use strict";
  const ALFABETO = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
  const cripto = raiz.crypto || (typeof require === "function" ? require("crypto").webcrypto : null);

  function paraBase32(bytes) {
    let bits = 0, valor = 0, saida = "";
    for (const b of bytes) {
      valor = (valor << 8) | b; bits += 8;
      while (bits >= 5) { saida += ALFABETO[(valor >>> (bits - 5)) & 31]; bits -= 5; }
    }
    if (bits > 0) saida += ALFABETO[(valor << (5 - bits)) & 31];
    return saida;
  }

  function deBase32(texto) {
    const limpo = texto.toUpperCase().replace(/[\s=-]/g, "");
    let bits = 0, valor = 0; const saida = [];
    for (const c of limpo) {
      const i = ALFABETO.indexOf(c);
      if (i < 0) throw new Error("Segredo inválido");
      valor = (valor << 5) | i; bits += 5;
      if (bits >= 8) { saida.push((valor >>> (bits - 8)) & 255); bits -= 8; }
    }
    return new Uint8Array(saida);
  }

  function novoSegredo() {
    const b = new Uint8Array(20);
    cripto.getRandomValues(b);
    return paraBase32(b);
  }

  // Código para o instante t (em segundos), com passo de 30 s.
  async function codigo(segredoBase32, t = Date.now() / 1000, digitos = 6) {
    const passo = Math.floor(t / 30);
    const msg = new Uint8Array(8);
    let x = passo;
    for (let i = 7; i >= 0; i--) { msg[i] = x & 255; x = Math.floor(x / 256); }
    const chave = await cripto.subtle.importKey("raw", deBase32(segredoBase32), { name: "HMAC", hash: "SHA-1" }, false, ["sign"]);
    const h = new Uint8Array(await cripto.subtle.sign("HMAC", chave, msg));
    const o = h[19] & 15;
    const n = ((h[o] & 127) << 24) | (h[o + 1] << 16) | (h[o + 2] << 8) | h[o + 3];
    return String(n % 10 ** digitos).padStart(digitos, "0");
  }

  // Aceita o código do passo atual e dos vizinhos (relógios ligeiramente desacertados).
  async function verificar(segredoBase32, cod, t = Date.now() / 1000) {
    const limpo = String(cod || "").replace(/\s/g, "");
    if (!/^\d{6}$/.test(limpo)) return false;
    for (const d of [0, -30, 30]) if ((await codigo(segredoBase32, t + d)) === limpo) return true;
    return false;
  }

  function uri(segredo, conta, emissor = "CartaX") {
    return "otpauth://totp/" + encodeURIComponent(emissor + ":" + conta) +
      "?secret=" + segredo + "&issuer=" + encodeURIComponent(emissor) + "&algorithm=SHA1&digits=6&period=30";
  }

  const api = { paraBase32, deBase32, novoSegredo, codigo, verificar, uri };
  raiz.CartaXTOTP = api;
  if (typeof module === "object" && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
