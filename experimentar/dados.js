/* Gerado por experimentar/gerar.js a partir do banco. Não editar à mão. */
window.CartaXExperiencia = {
 "perguntas": [
  {
   "id": "4.1",
   "tema": "Peões, ciclistas e passadeiras",
   "enunciado": "Um peão já começou a atravessar na passadeira à tua frente. O que fazes?",
   "opcoes": [
    [
     "Paras antes da passadeira e deixas que atravesse",
     true
    ],
    [
     "Passas atrás dele, se houver espaço",
     false
    ],
    [
     "Buzinas para ele se despachar",
     false
    ]
   ],
   "cena": {
    "peca": "passadeira_rua",
    "elementos": [
     {
      "id": "tu",
      "tipo": "ligeiro",
      "lugar": "via",
      "avanco": 0.4,
      "tu": true
     },
     {
      "id": "peao",
      "tipo": "peao",
      "lugar": "passadeira",
      "avanco": 0.5
     }
    ],
    "elementos_criticos": [
     "passadeira à tua frente",
     "peão a meio da passadeira"
    ]
   },
   "explicacao": "O peão que já iniciou a travessia tem de a poder concluir em segurança. Passar perto ou buzinar põe-no em perigo.",
   "artigo": "Código da Estrada, art. 103.º, n.º 2",
   "erradas": {
    "1": "O peão que já iniciou a travessia tem de a poder concluir em segurança. Passar atrás dele, mesmo com espaço, põe-no em risco: paras antes da passadeira e esperas.",
    "2": "Buzinar não apressa a travessia: assusta o peão e pode provocar uma queda. Paras antes da passadeira e esperas que conclua a travessia."
   },
   "exemplo": "Ao aproximares-te de uma passadeira, reduz a velocidade e observa os passeios: um peão parado junto à passadeira pode começar a atravessar."
  },
  {
   "id": "15.19",
   "tema": "Princípios gerais",
   "enunciado": "Num cruzamento sem sinais, um ciclista aproxima-se pela tua direita. Quem passa primeiro?",
   "opcoes": [
    [
     "O ciclista: vem da tua direita",
     true
    ],
    [
     "Tu: os automóveis têm prioridade sobre as bicicletas",
     false
    ],
    [
     "Quem for mais depressa",
     false
    ]
   ],
   "cena": {
    "peca": "cruzamento_x",
    "elementos": [
     {
      "id": "tu",
      "tipo": "ligeiro",
      "lugar": "sul",
      "avanco": 0.95,
      "tu": true
     },
     {
      "id": "ciclista",
      "tipo": "bicicleta",
      "lugar": "este",
      "avanco": 0.8
     }
    ],
    "elementos_criticos": [
     "cruzamento sem sinais nem semáforos",
     "ciclista a vir da tua direita"
    ]
   },
   "explicacao": "Num cruzamento sem sinais, o condutor cede a passagem aos veículos que se apresentem pela sua direita. As bicicletas também são veículos, por isso a regra aplica-se a elas da mesma forma.",
   "artigo": "Código da Estrada, art. 30.º, n.º 1",
   "erradas": {
    "1": "Os automóveis não têm prioridade sobre as bicicletas: o ciclista que vem da direita passa primeiro.",
    "2": "A velocidade não dá prioridade: a regra é ceder a passagem a quem vem da direita."
   },
   "exemplo": "Os ciclistas podem ser difíceis de ver atrás de carros estacionados ou sebes. Abranda à aproximação de cruzamentos sem visibilidade."
  },
  {
   "id": "10.8",
   "tema": "Sinais verticais",
   "enunciado": "Tens um sinal STOP e a via em que vais entrar está completamente livre. O que fazes?",
   "opcoes": [
    [
     "Paras e só depois avanças",
     true
    ],
    [
     "Avanças devagar, sem parar",
     false
    ],
    [
     "Só paras se vier algum veículo",
     false
    ]
   ],
   "cena": {
    "peca": "entroncamento_t",
    "sinais": {
     "sul": "stop"
    },
    "elementos": [
     {
      "id": "tu",
      "tipo": "ligeiro",
      "lugar": "sul",
      "avanco": 1,
      "tu": true
     }
    ],
    "elementos_criticos": [
     "sinal STOP e linha de paragem na tua via",
     "sem outros veículos"
    ]
   },
   "explicacao": "Com o sinal STOP, o condutor é obrigado a parar antes de entrar no cruzamento ou entroncamento, mesmo sem trânsito. Depois, cede a passagem a quem circula na outra via.",
   "artigo": "RST, art. 21.º (B2)",
   "erradas": {
    "1": "Com STOP, abrandar não chega: a paragem é obrigatória, mesmo que a via esteja livre.",
    "2": "A paragem não depende do trânsito: com STOP, paras sempre."
   },
   "exemplo": "Paras na linha de paragem. Se dali não vires a outra via, avanças devagar, já depois de teres parado, até teres visibilidade."
  },
  {
   "id": "2.1",
   "tema": "Rotundas",
   "enunciado": "Vais entrar numa rotunda. Um ligeiro já circula nela e aproxima-se pela tua esquerda. O que fazes?",
   "opcoes": [
    [
     "Cedes-lhe a passagem e só entras quando houver espaço",
     true
    ],
    [
     "Entras, porque ele vem da esquerda",
     false
    ],
    [
     "Entras e ele abranda",
     false
    ]
   ],
   "cena": {
    "peca": "rotunda_2vias",
    "elementos": [
     {
      "id": "tu",
      "tipo": "ligeiro",
      "lugar": "entrada_sul",
      "avanco": 1,
      "tu": true
     },
     {
      "id": "rotunda",
      "tipo": "ligeiro",
      "lugar": "via_exterior",
      "avanco": 0.86
     }
    ],
    "elementos_criticos": [
     "tu na entrada, junto à linha de cedência",
     "ligeiro na rotunda a aproximar-se da tua entrada"
    ]
   },
   "explicacao": "Ao entrar, cede-se a passagem a quem já circula na rotunda, seja qual for a via em que esteja.",
   "artigo": "Art. 14.º-A, n.º 1, al. a)",
   "erradas": {
    "1": "À entrada da rotunda não se aplica a regra da direita. Quem entra cede a passagem aos veículos que já circulam na rotunda.",
    "2": "Entrar obrigando quem circula na rotunda a abrandar é não ceder a passagem. Só entras quando não obrigas ninguém a alterar a velocidade ou a trajetória."
   },
   "exemplo": "A obrigação de ceder vale para quem circula em qualquer via da rotunda, interior ou exterior."
  },
  {
   "id": "3.1",
   "tema": "Autoestrada",
   "enunciado": "Estás na via de aceleração para entrar na autoestrada. Um ligeiro circula na via de trânsito da direita, perto de ti. O que fazes?",
   "opcoes": [
    [
     "Cedes-lhe a passagem e entras atrás dele",
     true
    ],
    [
     "Entras, porque estás à direita dele",
     false
    ],
    [
     "Paras no fim da via de aceleração",
     false
    ]
   ],
   "cena": {
    "peca": "entrada_autoestrada",
    "mostrar_angulo_morto": true,
    "elementos": [
     {
      "id": "tu",
      "tipo": "ligeiro",
      "lugar": "via_aceleracao",
      "avanco": 0.5,
      "tu": true,
      "estado": {
       "pisca": "esquerdo"
      }
     },
     {
      "id": "lado",
      "tipo": "ligeiro",
      "lugar": "faixa_direita",
      "junto_a": "tu",
      "posicao": "ao_lado",
      "variar": {
       "posicao": [
        "ao_lado",
        "angulo_morto",
        "a_frente"
       ]
      }
     }
    ],
    "elementos_criticos": [
     "tu na via de aceleração",
     "ligeiro na via de trânsito da direita, ao teu lado, à tua frente ou no ângulo morto",
     "zona do ângulo morto assinalada"
    ]
   },
   "explicacao": "Quem entra numa autoestrada pelo ramal de acesso cede a passagem a quem nela circula. A regra da direita não se aplica.",
   "artigo": "Art. 31.º, n.º 1, al. b)",
   "erradas": {
    "1": "A regra da direita não se aplica à entrada na autoestrada. Quem entra pelo ramal de acesso cede a passagem a quem já circula na autoestrada.",
    "2": "Parar no fim da via de aceleração obriga a entrar depois quase sem velocidade, o que é perigoso. Ajustas a velocidade e entras no primeiro espaço seguro, atrás do ligeiro."
   },
   "exemplo": "Antes de entrar, confirma pelo espelho e olhando por cima do ombro: um veículo no ângulo morto não aparece no espelho."
  }
 ],
 "missao": {
  "id": "rua",
  "nome": "Rua com carros estacionados",
  "ambiente": "dia",
  "estrada": "rua",
  "perigos": [
   {
    "tipo": "carro_sai",
    "t0": 3.2,
    "dica": "Um carro estacionado com o pisca ligado e alguém ao volante vai sair. Abranda e prepara-te para lhe dar espaço."
   },
   {
    "tipo": "bola_crianca",
    "t0": 8.6,
    "dica": "Uma bola a rolar para a estrada quase sempre traz uma criança atrás. Quem a viu na bola ganhou mais um segundo para travar."
   }
  ]
 }
};
