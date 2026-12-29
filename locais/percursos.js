/* O que o mapa não traz: sinais, passadeiras, nomes a mostrar e percursos de cada local. Coordenadas em metros (ver locais/<id>.js).
   "certeza" diz de onde vem cada coisa: "vista" (fotografias da rua, dezembro de 2026), "mapa" (OpenStreetMap) ou "confirmar" (por ver no local). */
window.CartaXPercursos = {
  "quinta-do-conde-liberdade": {
    nome: "Rotunda da Avenida da Liberdade",
    zona: "Quinta do Conde",
    intro: "Quinta do Conde, à escala, a partir do mapa. O carro segue o caminho. Tu travas, aceleras e usas o pisca.",
    // nó do anel onde cada rua entra ou sai (ver "ligacoes" em locais/<id>.js)
    ligacoes: [
      { id: "aleixoE", no: 25 }, { id: "poenteE", no: 5 }, { id: "nascenteS", no: 15 }, { id: "poenteS", no: 0 },
      { id: "nascenteE", no: 20 }, { id: "liberdadeS", no: 6 }, { id: "liberdadeE", no: 14 },
    ],
    missoes: [
      { id: "fernao-ferro", rot: 0, de: "liberdadeE", para: "poenteS", cruza: ["poenteE", "nascenteS"], peoes: ["liberdade", "poente"], botao: "Vir da Av. da Liberdade",
        missao: "Vai para Fernão Ferro, pela Av. Principal", fim: "A sair para a Av. Principal" },
      { id: "liberdade", rot: 90, de: "nascenteE", para: "liberdadeS", cruza: ["liberdadeE", "poenteS"], peoes: ["liberdade"], botao: "Vir da Av. Principal",
        missao: "Vai para a Av. da Liberdade", fim: "A sair para a Av. da Liberdade" },
    ],
    // carros que circulam sem ligação ao percurso do aluno
    trafego: [["aleixoE", "liberdadeS"], ["aleixoE", "nascenteS"], ["nascenteE", "poenteS"], ["poenteE", "liberdadeS"], ["poenteE", "nascenteS"], ["liberdadeE", "poenteS"], ["liberdadeE", "nascenteS"]],
    avisos: [{ no: 25, quando: "fernao-ferro", texto: "R. António Aleixo: sentido proibido" }],
    passadeiras: [
      { id: "liberdade", certeza: "vista", peao: [[-5, -26], [8.8, -26]], zebra: [[[-3.2, -26], [1, -26]], [[2.9, -26], [7.1, -26]]] },
      { id: "aleixo", certeza: "vista", peao: [[-10.6, 21], [-3, 21.6]], zebra: [[[-9, 21.1], [-4.6, 21.5]]] },
      { id: "poente", certeza: "confirmar", peao: [[-30.8, 7.8], [-31.6, -3.2]], zebra: [[[-31, 5.7], [-31.5, -1.1]]] },
    ],
    sinais: [
      { certeza: "vista", x: 21, y: 9.6, tipos: ["rotunda", "cedencia"] },
      { certeza: "confirmar", x: 12.6, y: -20.5, tipos: ["rotunda", "cedencia"] },
      { certeza: "confirmar", x: -21.5, y: -6.6, tipos: ["rotunda", "cedencia"] },
      { certeza: "confirmar", x: -12.4, y: 18.2, tipos: ["cedencia"] },
      { certeza: "vista", x: -2.4, y: 19.6, tipos: ["proibido"] },
      { certeza: "vista", x: 25.6, y: -.2, tipos: ["contornar"] },
      { certeza: "vista", x: 10, y: -29.4, tipos: ["passadeira"] },
      { certeza: "vista", x: -6.4, y: -22.6, tipos: ["passadeira"] },
      { certeza: "vista", x: -27.4, y: 8.4, tipos: ["passadeira"] },
    ],
    nomes: [
      { texto: "Av. da Liberdade", x: -.9, y: -42, ang: 90 },
      { texto: "Av. Principal", x: 44, y: -2, ang: 0 }, { texto: "Av. Principal", x: -44, y: 1.4, ang: -4 },
      { texto: "R. António Aleixo", x: -10.9, y: 32.6, ang: -70 },
    ],
  },
};
