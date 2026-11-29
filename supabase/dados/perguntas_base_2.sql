-- CartaX · conteúdo base: 200 perguntas do Banco de Perguntas, em revisão.
-- Gerado por supabase/dados/gerar_perguntas.js a partir de cenas/*.js. Não editar à mão.
-- Correr no SQL Editor depois das migrações 0001 a 0003. Pode correr-se de novo sem duplicar.
-- Parte 2 de 4: perguntas 9.11 a 11.20.

-- Um nível por tema (conteúdo base).
insert into levels (nome, ordem) select $cx$Prioridades em cruzamentos$cx$, 1 where not exists (select 1 from levels where school_id is null and ordem = 1);
insert into levels (nome, ordem) select $cx$Rotundas$cx$, 2 where not exists (select 1 from levels where school_id is null and ordem = 2);
insert into levels (nome, ordem) select $cx$Autoestrada$cx$, 3 where not exists (select 1 from levels where school_id is null and ordem = 3);
insert into levels (nome, ordem) select $cx$Peões, ciclistas e passadeiras$cx$, 4 where not exists (select 1 from levels where school_id is null and ordem = 4);
insert into levels (nome, ordem) select $cx$Ultrapassagem$cx$, 5 where not exists (select 1 from levels where school_id is null and ordem = 5);
insert into levels (nome, ordem) select $cx$Veículos em marcha de urgência$cx$, 6 where not exists (select 1 from levels where school_id is null and ordem = 6);
insert into levels (nome, ordem) select $cx$Sinalização$cx$, 7 where not exists (select 1 from levels where school_id is null and ordem = 7);
insert into levels (nome, ordem) select $cx$Condições adversas e distância de segurança$cx$, 8 where not exists (select 1 from levels where school_id is null and ordem = 8);
insert into levels (nome, ordem) select $cx$O condutor$cx$, 9 where not exists (select 1 from levels where school_id is null and ordem = 9);
insert into levels (nome, ordem) select $cx$Sinais verticais$cx$, 10 where not exists (select 1 from levels where school_id is null and ordem = 10);
insert into levels (nome, ordem) select $cx$Regras e manobras$cx$, 11 where not exists (select 1 from levels where school_id is null and ordem = 11);
insert into levels (nome, ordem) select $cx$O condutor e o veículo$cx$, 12 where not exists (select 1 from levels where school_id is null and ordem = 12);
insert into levels (nome, ordem) select $cx$Marcas, semáforos e estacionamento$cx$, 13 where not exists (select 1 from levels where school_id is null and ordem = 13);
insert into levels (nome, ordem) select $cx$Diversos e o veículo$cx$, 14 where not exists (select 1 from levels where school_id is null and ordem = 14);
insert into levels (nome, ordem) select $cx$Princípios gerais$cx$, 15 where not exists (select 1 from levels where school_id is null and ordem = 15);
insert into levels (nome, ordem) select $cx$Outros utentes e a via$cx$, 16 where not exists (select 1 from levels where school_id is null and ordem = 16);

-- 9.11
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.11$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa viagem longa, de quanto em quanto tempo é recomendado fazer uma pausa?$cx$, $cx$Boa prática$cx$, $cx$Recomenda-se uma pausa de cerca de 15 minutos a cada 2 horas de condução, ou antes, se sentires cansaço.$cx$, $cx$Na pausa, sai do carro, caminha um pouco e bebe água. Se tiveres sono, uma sesta curta ajuda mais do que um café.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Cerca de 2 em 2 horas$cx$, true, null),
    (2, $cx$Só quando chegares ao destino$cx$, false, $cx$Conduzir horas seguidas sem parar aumenta o cansaço e o risco. Recomenda-se uma pausa a cada 2 horas.$cx$),
    (3, $cx$De 5 em 5 horas$cx$, false, $cx$5 horas seguidas é demasiado. Recomenda-se uma pausa a cada 2 horas, ou antes, se te sentires cansado.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.12
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.12$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', 'fotografia', $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Começas a sentir sono a conduzir. O que fazes?$cx$, $cx$Boa prática$cx$, $cx$O sono só passa a dormir. Abrir a janela ou aumentar o volume dá uma sensação passageira de alerta, mas não evita adormecer.$cx$, $cx$Na autoestrada, usa as áreas de serviço para parar. A berma é só para emergências.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras num local seguro e descansas$cx$, true, null),
    (2, $cx$Abres a janela e pões o rádio alto$cx$, false, $cx$Janela aberta e rádio alto só dão alerta por alguns minutos. Com sono, a solução é parar e descansar.$cx$),
    (3, $cx$Aceleras para chegar mais depressa$cx$, false, $cx$Acelerar com sono aumenta o risco: tens menos tempo para reagir e o cansaço não passa.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$área de serviço de autoestrada, vista do lugar do condutor$cx$, 'rascunho' from v;

-- 9.13
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.13$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Em que horas é maior o risco de adormecer ao volante?$cx$, $cx$Boa prática$cx$, $cx$O relógio biológico faz baixar a atenção sobretudo de madrugada (por volta das 2h às 6h) e no início da tarde, depois do almoço.$cx$, $cx$Se tiveres de conduzir de madrugada ou depois de uma refeição pesada, dorme bem antes e planeia mais pausas.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$De madrugada e no início da tarde$cx$, true, null),
    (2, $cx$A meio da manhã$cx$, false, $cx$A meio da manhã a atenção costuma estar alta. Os períodos de maior risco são a madrugada e o início da tarde.$cx$),
    (3, $cx$Ao fim da tarde$cx$, false, $cx$O fim da tarde não é o período de maior risco. Os mais perigosos são a madrugada e o início da tarde.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.14
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.14$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$A tua carta tem o código 01 (correção da visão). Esqueceste-te dos óculos em casa. Podes conduzir?$cx$, $cx$A confirmar$cx$, $cx$O código 01 na carta obriga a conduzir com a correção da visão. Sem ela, estás a conduzir sem cumprir as restrições do teu título de condução.$cx$, $cx$Se a tua visão mudar, faz uma nova avaliação: a correção que usas tem de ser a adequada, não uns óculos antigos.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não, enquanto não tiveres os óculos ou as lentes$cx$, true, null),
    (2, $cx$Sim, se vires bem nesse dia$cx$, false, $cx$A restrição vale sempre, mesmo que te pareça que vês bem. O código 01 obriga a usar óculos ou lentes.$cx$),
    (3, $cx$Sim, mas só de dia$cx$, false, $cx$A obrigação não depende da hora. Com o código 01, conduzes sempre com óculos ou lentes.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.15
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.15$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O que acontece ao teu campo de visão útil quando a velocidade aumenta?$cx$, $cx$Boa prática$cx$, $cx$Quanto maior a velocidade, mais o olhar se fixa ao longe e menos se repara no que está dos lados. É o chamado efeito de túnel.$cx$, $cx$É por isso que, perto de escolas e passadeiras, moderar a velocidade te ajuda a ver os peões que surgem dos lados.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Fica mais estreito$cx$, true, null),
    (2, $cx$Fica mais largo$cx$, false, $cx$Com mais velocidade, o campo de visão útil estreita-se, não alarga: vês menos o que acontece dos lados.$cx$),
    (3, $cx$Não muda$cx$, false, $cx$A velocidade muda o que consegues ver: quanto mais depressa, mais estreito o campo de visão útil.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.16
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.16$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Notas que, de há uns tempos para cá, vês mal à noite. O que fazes?$cx$, $cx$A confirmar$cx$, $cx$Alterações da visão ou outras condições de saúde podem afetar a aptidão para conduzir. Quem nota uma alteração deve fazer uma avaliação médica.$cx$, $cx$Com a idade, a visão noturna e a recuperação do encandeamento pioram. Os exames médicos para revalidar a carta servem também para detetar isto.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Vais ao médico e só conduzes à noite se ele confirmar que estás apto$cx$, true, null),
    (2, $cx$Continuas a conduzir, porque de dia vês bem$cx$, false, $cx$Ver bem de dia não chega: à noite também precisas de ver bem para conduzir com segurança. Faz uma avaliação médica.$cx$),
    (3, $cx$Conduzes à noite com os máximos sempre ligados$cx$, false, $cx$Os máximos encandeiam os outros condutores e não corrigem a tua visão. O caminho é a avaliação médica.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.17
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.17$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Acabaste de ter uma discussão e estás muito irritado. O que fazes antes de conduzir?$cx$, $cx$Boa prática$cx$, $cx$A raiva e o stress reduzem a atenção e levam a decisões arriscadas. Antes de conduzir, espera até estares calmo.$cx$, $cx$O mesmo vale para a tristeza ou preocupações fortes: se a cabeça está noutro sítio, a atenção na estrada falha.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Esperas até te acalmares$cx$, true, null),
    (2, $cx$Conduzes mais depressa para descarregar a tensão$cx$, false, $cx$Descarregar a tensão na condução leva a velocidade excessiva e a manobras arriscadas. Espera até te acalmares.$cx$),
    (3, $cx$Conduzes logo: a raiva mantém-te alerta$cx$, false, $cx$A raiva não te deixa mais alerta: estreita a atenção e aumenta a agressividade. Espera até estares calmo.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.18
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.18$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Recebeste uma mensagem no telemóvel. Podes lê-la com o telemóvel na mão enquanto conduzes?$cx$, $cx$Art. 84.º, n.º 1 e 2$cx$, $cx$É proibido usar, durante a marcha, aparelhos que possam prejudicar a condução, como o telemóvel na mão. A exceção são os aparelhos com um só auricular ou com alta voz, sem manuseamento continuado.$cx$, $cx$Parado num semáforo ou numa fila, continuas a conduzir, e a proibição mantém-se. Se precisares mesmo, para o carro num local onde seja permitido.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não$cx$, true, null),
    (2, $cx$Sim, se fores devagar$cx$, false, $cx$A velocidade não muda a proibição: ler no telemóvel tira-te os olhos e a atenção da estrada.$cx$),
    (3, $cx$Sim, numa reta sem trânsito$cx$, false, $cx$A proibição vale em qualquer via, com ou sem trânsito: os olhos saem da estrada na mesma.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.19
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.19$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual é a forma permitida de falar ao telemóvel enquanto conduzes?$cx$, $cx$Art. 84.º, n.º 2$cx$, $cx$A lei só permite aparelhos com um auricular ou com microfone de alta voz, desde que não obriguem a manusear o telemóvel de forma continuada.$cx$, $cx$Mesmo em alta voz, uma conversa difícil tira atenção à estrada. Se a chamada exigir concentração, para num local seguro.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Com alta voz ou um só auricular, sem manusear o telemóvel$cx$, true, null),
    (2, $cx$Com o telemóvel na mão, em chamadas curtas$cx$, false, $cx$Ter o telemóvel na mão é proibido, mesmo em chamadas curtas.$cx$),
    (3, $cx$Com auscultadores nos dois ouvidos$cx$, false, $cx$Auscultadores nos dois ouvidos não são permitidos: impedem-te de ouvir o que se passa à tua volta.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.20
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.20$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', 'fotografia', $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quando deves programar o GPS?$cx$, $cx$Art. 84.º, n.º 1$cx$, $cx$Programar o GPS obriga a manusear o aparelho e a tirar os olhos da estrada. Faz-se antes de arrancar, com o veículo parado.$cx$, $cx$Durante a viagem, usa as indicações de voz e, se precisares de mudar o destino, para num local seguro.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Antes de arrancar, com o carro parado$cx$, true, null),
    (2, $cx$Durante a marcha, numa reta$cx$, false, $cx$Mesmo numa reta, mexer no GPS tira-te os olhos e as mãos da condução.$cx$),
    (3, $cx$Parado num semáforo vermelho$cx$, false, $cx$Parado num semáforo continuas a conduzir, e o sinal pode mudar a qualquer momento. Programa o GPS antes de arrancar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$interior do carro, GPS no tablier, vista do lugar do condutor$cx$, 'rascunho' from v;

-- 10.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.1$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Os sinais de regulamentação transmitem obrigações, restrições ou proibições. Qual destes NÃO é um sinal de regulamentação?$cx$, $cx$RST, art. 6.º e 8.º$cx$, $cx$Os sinais de regulamentação dividem-se em quatro tipos: cedência de passagem, proibição, obrigação e prescrição específica. Os sinais de perigo são uma classe à parte: avisam de condições perigosas, não impõem uma regra.$cx$, $cx$Alguns sinais de cedência de passagem são triangulares, como o de aproximação de rotunda (B7). Parecem sinais de perigo, mas pertencem à regulamentação.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sinal de perigo$cx$, true, null),
    (2, $cx$Sinal de cedência de passagem$cx$, false, $cx$Os sinais de cedência de passagem, como o STOP, são sinais de regulamentação: impõem a obrigação de ceder a passagem.$cx$),
    (3, $cx$Sinal de proibição$cx$, false, $cx$Os sinais de proibição são sinais de regulamentação: proíbem uma manobra ou o trânsito de certos veículos.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 10.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.2$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vês este sinal de perigo. Em regra, a que distância está o perigo que ele anuncia?$cx$, $cx$RST, art. 20.º, n.º 1$cx$, $cx$Os sinais de perigo colocam-se, em regra, a não menos de 150 m nem a mais de 300 m do ponto a que se referem. Se o local não o permitir, um painel adicional indica a distância.$cx$, $cx$Este sinal (A1a) anuncia uma curva perigosa à direita. Ao vê-lo, moderas a velocidade antes de chegares à curva, não dentro dela.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Entre 150 e 300 m$cx$, true, null),
    (2, $cx$Logo a seguir ao sinal$cx$, false, $cx$O sinal de perigo fica antes do perigo, para dar tempo de abrandar. Em regra, o perigo está entre 150 e 300 m depois do sinal.$cx$),
    (3, $cx$A mais de 500 m$cx$, false, $cx$A distância máxima, em regra, é de 300 m. Quando é diferente, um painel adicional por baixo do sinal indica a distância.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"perigo_curva_direita","elementos":[],"elementos_criticos":["sinal A1a (curva à direita) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal A1a (curva à direita) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.3$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal de perigo anuncia o quê?$cx$, $cx$RST, art. 19.º (A24)$cx$, $cx$O sinal A24 anuncia um cruzamento ou entroncamento onde vigora a regra geral da prioridade à direita.$cx$, $cx$Este sinal só excecionalmente se usa dentro das localidades. Ao vê-lo, abrandas e preparas-te para ceder a passagem a quem se apresente pela tua direita.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Um cruzamento ou entroncamento onde vale a prioridade à direita$cx$, true, null),
    (2, $cx$Um cruzamento onde tens prioridade$cx$, false, $cx$Este sinal não te dá prioridade. O cruzamento onde tens prioridade é anunciado por outro sinal (B8), com uma linha mais grossa na tua via.$cx$),
    (3, $cx$Um cruzamento onde é proibido virar$cx$, false, $cx$Este sinal não proíbe manobras: é um sinal de perigo. As proibições de virar usam sinais redondos com orla vermelha.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"perigo_cruzamento","elementos":[],"elementos_criticos":["sinal A24 (cruzamento ou entroncamento) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal A24 (cruzamento ou entroncamento) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.4$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Na tua via aparece este sinal. O que indica?$cx$, $cx$RST, art. 21.º (B8)$cx$, $cx$O sinal B8 anuncia um cruzamento com uma via sem prioridade: os condutores dessa via é que cedem a passagem. A linha grossa representa a tua via.$cx$, $cx$Ter prioridade não dispensa a atenção: antes de entrares no cruzamento, confirma que os outros condutores estão mesmo a ceder.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Um cruzamento com uma via cujos condutores te devem ceder a passagem$cx$, true, null),
    (2, $cx$Um cruzamento onde cedes a passagem a quem vem da direita$cx$, false, $cx$A prioridade à direita é o que vale com o sinal A24, que tem uma cruz com linhas iguais. Aqui, a linha grossa mostra que a tua via tem prioridade.$cx$),
    (3, $cx$O fim da via com prioridade$cx$, false, $cx$O fim da via com prioridade usa o sinal B4, o losango amarelo com riscas. Este sinal anuncia um cruzamento onde tens prioridade.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"cruzamento_sem_prioridade","elementos":[],"elementos_criticos":["sinal B8 (cruzamento com via sem prioridade) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal B8 (cruzamento com via sem prioridade) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.5$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal triangular indica o quê?$cx$, $cx$RST, art. 19.º (A16a)$cx$, $cx$O sinal A16a é um sinal de perigo: anuncia a aproximação de uma passagem de peões. No local da passagem, o sinal é quadrado e azul (H7).$cx$, $cx$Ao ver este sinal, moderas a velocidade e procuras peões junto aos passeios, sobretudo entre carros estacionados.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Que te aproximas de uma passagem de peões$cx$, true, null),
    (2, $cx$Que estás em cima de uma passagem de peões$cx$, false, $cx$O sinal triangular fica antes da passagem, para avisar. No local da passagem, o sinal é quadrado e azul (H7).$cx$),
    (3, $cx$Que o trânsito de peões é proibido$cx$, false, $cx$Este é um sinal de perigo, não de proibição. A proibição de trânsito de peões usa um sinal redondo com orla vermelha (C3l).$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"perigo_peoes","elementos":[],"elementos_criticos":["sinal A16a junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal A16a junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.6
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.6$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vês este sinal na tua via. No próximo cruzamento, quem tem prioridade?$cx$, $cx$RST, art. 21.º (B3)$cx$, $cx$O sinal B3 indica que os condutores da via onde está colocado têm prioridade de passagem na próxima intersecção. Quem vem das outras vias cede a passagem.$cx$, $cx$As outras vias costumam ter sinais de cedência de passagem ou STOP. Mesmo assim, confirma que os outros condutores estão a parar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Tu$cx$, true, null),
    (2, $cx$Quem vier da tua direita$cx$, false, $cx$A prioridade à direita só vale quando não há sinais. Com este sinal, a tua via tem prioridade.$cx$),
    (3, $cx$Quem chegar primeiro$cx$, false, $cx$A ordem de chegada nunca dá prioridade. Com este sinal, és tu quem passa primeiro.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"prioridade","elementos":[],"elementos_criticos":["sinal B3 (via com prioridade) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal B3 (via com prioridade) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.7
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.7$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Circulas numa via com prioridade e passas este sinal. O que muda?$cx$, $cx$RST, art. 21.º (B4)$cx$, $cx$O sinal B4 indica que, a partir dali, a via deixa de ter prioridade. Nos cruzamentos seguintes valem os sinais que lá houver ou, se não houver nenhum, a prioridade à direita.$cx$, $cx$Depois deste sinal, abranda antes do próximo cruzamento: podes ter de ceder a passagem a quem se apresente pela tua direita.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A via deixa de ter prioridade$cx$, true, null),
    (2, $cx$Passas a ter de parar em todos os cruzamentos$cx$, false, $cx$O fim da prioridade não obriga a parar. Só tens de parar onde houver STOP ou quando for preciso para ceder a passagem.$cx$),
    (3, $cx$Começa uma via com prioridade$cx$, false, $cx$As riscas sobre o losango indicam o fim. O início de uma via com prioridade usa o losango amarelo sem riscas (B3).$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"fim_prioridade","elementos":[],"elementos_criticos":["sinal B4 (fim de via com prioridade) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal B4 (fim de via com prioridade) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.8
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.8$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tens um sinal STOP e a via em que vais entrar está completamente livre. O que fazes?$cx$, $cx$RST, art. 21.º (B2)$cx$, $cx$Com o sinal STOP, o condutor é obrigado a parar antes de entrar no cruzamento ou entroncamento, mesmo sem trânsito. Depois, cede a passagem a quem circula na outra via.$cx$, $cx$Paras na linha de paragem. Se dali não vires a outra via, avanças devagar, já depois de teres parado, até teres visibilidade.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras e só depois avanças$cx$, true, null),
    (2, $cx$Avanças devagar, sem parar$cx$, false, $cx$Com STOP, abrandar não chega: a paragem é obrigatória, mesmo que a via esteja livre.$cx$),
    (3, $cx$Só paras se vier algum veículo$cx$, false, $cx$A paragem não depende do trânsito: com STOP, paras sempre.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entroncamento_t","sinais":{"sul":"stop"},"elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":1,"tu":true}],"elementos_criticos":["sinal STOP e linha de paragem na tua via","sem outros veículos"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal STOP e linha de paragem na tua via","sem outros veículos"]$cx$::jsonb, 'em_revisao' from v;

-- 10.9
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.9$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tens um sinal de cedência de passagem e a via em que vais entrar está livre, com boa visibilidade. Tens de parar?$cx$, $cx$RST, art. 21.º (B1)$cx$, $cx$O sinal de cedência de passagem obriga a ceder a passagem a todos os veículos que circulam na via de que te aproximas. Não obriga a parar: só paras se for preciso para ceder.$cx$, $cx$Abranda o suficiente para olhares bem para os dois lados. Se tiveres dúvidas sobre a velocidade de quem vem, cede.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: só paras se for preciso para ceder a passagem$cx$, true, null),
    (2, $cx$Sim: paras sempre, como no STOP$cx$, false, $cx$A paragem obrigatória é só do STOP. Com cedência de passagem, abrandas e paras apenas se for necessário.$cx$),
    (3, $cx$Sim, se houver linha de cedência no chão$cx$, false, $cx$A linha de cedência (os triângulos no chão) marca onde paras, se tiveres de parar. Com a via livre, não te obriga a parar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entroncamento_t","sinais":{"sul":"cedencia"},"elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.9,"tu":true}],"elementos_criticos":["sinal de cedência de passagem e linha de cedência na tua via","sem outros veículos"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal de cedência de passagem e linha de cedência na tua via","sem outros veículos"]$cx$::jsonb, 'em_revisao' from v;

-- 10.10
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.10$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal triangular anuncia o quê?$cx$, $cx$RST, art. 21.º (B7)$cx$, $cx$O sinal B7 anuncia a proximidade de uma rotunda, uma praça onde o trânsito circula em sentido giratório. Pertence aos sinais de cedência de passagem.$cx$, $cx$À entrada da rotunda costuma haver um sinal redondo azul com setas (D4) e um sinal de cedência de passagem.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A proximidade de uma rotunda$cx$, true, null),
    (2, $cx$A obrigação de inverter o sentido de marcha$cx$, false, $cx$As setas em círculo representam a rotunda, não uma inversão de marcha. Este sinal só anuncia que a rotunda está próxima.$cx$),
    (3, $cx$Que tens prioridade ao entrar na rotunda$cx$, false, $cx$Quem entra numa rotunda não tem prioridade: cede a passagem a quem já circula nela.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"aproximacao_rotunda","elementos":[],"elementos_criticos":["sinal B7 (aproximação de rotunda) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal B7 (aproximação de rotunda) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.11
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.11$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal está à entrada de uma rua. O que proíbe?$cx$, $cx$RST, art. 24.º (C1)$cx$, $cx$O sinal C1 (sentido proibido) proíbe transitar no sentido para o qual está orientado. A rua pode ter trânsito no outro sentido.$cx$, $cx$É o sinal que vês no fim de uma rua de sentido único, virado para quem quisesse entrar ao contrário. Na outra ponta, costuma estar o sinal de trânsito de sentido único (H3).$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Entrar na rua nesse sentido$cx$, true, null),
    (2, $cx$Entrar na rua em qualquer dos sentidos$cx$, false, $cx$A proibição nos dois sentidos é dada pelo sinal C2, redondo e branco com orla vermelha. O C1 só proíbe o sentido para onde está virado.$cx$),
    (3, $cx$Estacionar na rua$cx$, false, $cx$O estacionamento proibido usa um sinal azul com orla e barra vermelhas (C15). Este sinal proíbe a entrada.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"sentido_proibido","elementos":[],"elementos_criticos":["sinal C1 (sentido proibido) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal C1 (sentido proibido) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.12
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.12$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal redondo, branco com orla vermelha e sem nenhum símbolo, proíbe o quê?$cx$, $cx$RST, art. 24.º (C2)$cx$, $cx$O sinal C2 (trânsito proibido) proíbe transitar em ambos os sentidos.$cx$, $cx$Um painel adicional por baixo do sinal pode limitar a proibição, por exemplo a certas horas ou deixando passar certos veículos.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O trânsito nos dois sentidos$cx$, true, null),
    (2, $cx$Só a entrada nesse sentido$cx$, false, $cx$Proibir só um sentido é o sinal C1, vermelho com uma barra branca. O C2 proíbe os dois sentidos.$cx$),
    (3, $cx$A paragem e o estacionamento$cx$, false, $cx$A proibição de parar e estacionar usa um sinal azul com uma cruz vermelha (C16).$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"transito_proibido","elementos":[],"elementos_criticos":["sinal C2 (trânsito proibido) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal C2 (trânsito proibido) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.13
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.13$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Passaste este sinal. À tua frente segue um ciclista, devagar. Podes ultrapassá-lo?$cx$, $cx$RST, art. 24.º (C14a)$cx$, $cx$O sinal C14a proíbe ultrapassar outros veículos que não sejam velocípedes, ciclomotores de duas rodas e motociclos sem carro lateral. Ultrapassar um ciclista continua permitido, se for seguro.$cx$, $cx$Ao ultrapassar um ciclista, abranda e deixa pelo menos 1,5 m de distância lateral. Se houver linha contínua, não a podes pisar nem transpor: esperas por um local onde a ultrapassagem seja permitida.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim, se o fizeres em segurança: o sinal não proíbe ultrapassar velocípedes$cx$, true, null),
    (2, $cx$Não: o sinal proíbe ultrapassar qualquer veículo$cx$, false, $cx$O sinal tem exceções: velocípedes, ciclomotores de duas rodas e motociclos sem carro lateral podem ser ultrapassados.$cx$),
    (3, $cx$Só se o ciclista te fizer sinal para passar$cx$, false, $cx$Quem decide se a ultrapassagem é segura és tu, não o ciclista. Um sinal dele não te dispensa de confirmar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"proibido_ultrapassar","elementos":[{"id":"ciclista","tipo":"bicicleta","lugar":"junto_berma","avanco":0.6},{"id":"tu","tipo":"ligeiro","lugar":"via_direita","avanco":0.3,"tu":true}],"elementos_criticos":["sinal C14a (proibição de ultrapassar) junto à estrada","ciclista à tua frente"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal C14a (proibição de ultrapassar) junto à estrada","ciclista à tua frente"]$cx$::jsonb, 'em_revisao' from v;

-- 10.14
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.14$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Com este sinal, podes parar o carro um instante para deixar sair um passageiro?$cx$, $cx$RST, art. 24.º (C15); Código da Estrada, art. 48.º$cx$, $cx$O sinal C15 proíbe estacionar. A paragem, pelo tempo estritamente necessário para a entrada ou saída de passageiros, continua permitida.$cx$, $cx$Paragem é imobilizar o veículo só o tempo necessário para entrarem ou saírem passageiros ou para breves cargas e descargas, com o condutor pronto a seguir. Se sais e deixas o carro, já é estacionamento.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim: o sinal só proíbe estacionar$cx$, true, null),
    (2, $cx$Não: o sinal proíbe parar e estacionar$cx$, false, $cx$Proibir parar e estacionar é o sinal C16, com uma cruz vermelha. Este sinal tem só uma barra: proíbe apenas estacionar.$cx$),
    (3, $cx$Sim, e podes ficar estacionado até 5 minutos$cx$, false, $cx$Não há tolerância de minutos: qualquer imobilização que não seja paragem é estacionamento, e aqui é proibida.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"estacionamento_proibido","elementos":[],"elementos_criticos":["sinal C15 (estacionamento proibido) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal C15 (estacionamento proibido) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.15
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.15$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal, azul com uma cruz vermelha, proíbe o quê?$cx$, $cx$RST, art. 24.º (C16)$cx$, $cx$O sinal C16 proíbe parar ou estacionar quaisquer veículos. Nem a paragem para entrar ou sair passageiros é permitida.$cx$, $cx$Mesmo uma paragem curta, sem saíres do carro, é proibida. O fim da proibição é indicado pelo sinal C21.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Parar e estacionar$cx$, true, null),
    (2, $cx$Só estacionar$cx$, false, $cx$Proibir só o estacionamento é o sinal C15, com uma barra. A cruz proíbe também a paragem.$cx$),
    (3, $cx$O trânsito de todos os veículos$cx$, false, $cx$A proibição de trânsito usa um sinal branco com orla vermelha (C2). Este sinal só trata de parar e estacionar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"paragem_estacionamento_proibidos","elementos":[],"elementos_criticos":["sinal C16 (paragem e estacionamento proibidos) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal C16 (paragem e estacionamento proibidos) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.16
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.16$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal, branco com riscas pretas na diagonal, indica o quê?$cx$, $cx$RST, art. 24.º (C20a)$cx$, $cx$O sinal C20a indica o local a partir do qual cessam todas as proibições impostas antes, por sinalização, aos condutores de veículos em marcha, como um limite de velocidade ou a proibição de ultrapassar.$cx$, $cx$Os limites gerais do Código continuam a valer: dentro de uma localidade, o limite de 50 km/h mantém-se depois deste sinal.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O fim das proibições impostas antes por sinais a veículos em marcha$cx$, true, null),
    (2, $cx$O fim da localidade$cx$, false, $cx$O fim de localidade tem um sinal próprio, de indicação. Este sinal só põe fim a proibições.$cx$),
    (3, $cx$O fim de todas as proibições, incluindo as de estacionar$cx$, false, $cx$As proibições de parar e estacionar não acabam com este sinal: o fim delas é indicado pelo sinal C21.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"fim_proibicoes","elementos":[],"elementos_criticos":["sinal C20a (fim de todas as proibições) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal C20a (fim de todas as proibições) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.17
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.17$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Passas este sinal. Até onde vale a proibição de virar à esquerda?$cx$, $cx$RST, art. 24.º (C11b)$cx$, $cx$O sinal C11b proíbe virar à esquerda na próxima intersecção. Depois dela, a proibição deixa de valer.$cx$, $cx$Este sinal pode estar a alguma distância da intersecção, para teres tempo de escolher a via de trânsito certa.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Só na próxima intersecção$cx$, true, null),
    (2, $cx$Até ao fim da localidade$cx$, false, $cx$A proibição não acompanha a via até ao fim da localidade: aplica-se só à intersecção seguinte.$cx$),
    (3, $cx$Até encontrares um sinal de fim de proibição$cx$, false, $cx$Este sinal não precisa de um sinal de fim: vale só para a próxima intersecção.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"proibido_virar_esquerda","elementos":[],"elementos_criticos":["sinal C11b (proibição de virar à esquerda) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal C11b (proibição de virar à esquerda) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.18
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.18$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal redondo azul, com três setas em círculo, indica o quê?$cx$, $cx$RST, art. 27.º (D4)$cx$, $cx$O sinal D4 indica a entrada numa rotunda, onde vigoram as regras próprias destas intersecções e o trânsito se faz em sentido giratório.$cx$, $cx$Na rotunda circulas no sentido contrário ao dos ponteiros do relógio e, ao entrar, cedes a passagem a quem já circula nela.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A entrada numa rotunda, onde se circula em sentido giratório$cx$, true, null),
    (2, $cx$A obrigação de inverter o sentido de marcha$cx$, false, $cx$As setas mostram o sentido de circulação na rotunda, não uma inversão de marcha.$cx$),
    (3, $cx$Que há uma rotunda mais à frente, ainda a alguma distância$cx$, false, $cx$A aproximação de uma rotunda é anunciada pelo sinal triangular B7. O sinal redondo azul está à entrada da própria rotunda.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"obrigacao_rotunda","elementos":[],"elementos_criticos":["sinal D4 (rotunda) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal D4 (rotunda) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.19
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.19$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal redondo azul, com o número 40, indica o quê?$cx$, $cx$RST, art. 27.º (D8)$cx$, $cx$O sinal D8 obriga a transitar a uma velocidade não inferior à indicada. A cor azul indica obrigação.$cx$, $cx$Circular muito devagar também cria perigo, porque obriga os outros a travar ou a ultrapassar. O fim desta obrigação é indicado pelo sinal D14.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Que não podes circular a menos de 40 km/h$cx$, true, null),
    (2, $cx$Que não podes circular a mais de 40 km/h$cx$, false, $cx$A velocidade máxima usa um sinal redondo branco com orla vermelha (C13). O azul indica uma velocidade mínima.$cx$),
    (3, $cx$Que a velocidade recomendada é de 40 km/h$cx$, false, $cx$A velocidade recomendada usa um sinal quadrado azul (H6). Este sinal é uma obrigação.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"obrigacao_velocidade_minima_40","elementos":[],"elementos_criticos":["sinal D8 (velocidade mínima de 40 km/h) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal D8 (velocidade mínima de 40 km/h) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 10.20
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$10.20$cx$, (select id from levels where school_id is null and ordem = 10 limit 1), $cx$Sinais verticais$cx$, 'sinal', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Este sinal está num separador à tua frente. O que indica?$cx$, $cx$RST, art. 27.º (D3)$cx$, $cx$O sinal D3 obriga a contornar a placa ou o obstáculo pelo lado indicado pela seta. Aqui, a seta aponta para baixo e para a direita: passas pela direita.$cx$, $cx$Encontras este sinal em ilhéus e separadores. Contorná-los pelo lado errado leva-te para o sentido contrário.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Que tens de contornar o separador pela direita$cx$, true, null),
    (2, $cx$Que tens de virar à direita na próxima intersecção$cx$, false, $cx$A obrigação de seguir num sentido usa uma seta direita ou curva (D1). A seta inclinada indica o lado por onde contornas o obstáculo.$cx$),
    (3, $cx$Que a via à direita não tem saída$cx$, false, $cx$A via sem saída tem um sinal quadrado de indicação (H4). Este sinal é de obrigação.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"obrigacao_contornar_direita","elementos":[],"elementos_criticos":["sinal D3 (contornar pela direita) junto à estrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal D3 (contornar pela direita) junto à estrada"]$cx$::jsonb, 'em_revisao' from v;

-- 11.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.1$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Conduzes um ligeiro de passageiros dentro de uma localidade, numa rua sem sinal de limite de velocidade. Qual é a velocidade máxima?$cx$, $cx$Código da Estrada, art. 27.º, n.º 1$cx$, $cx$Dentro das localidades, o limite geral para automóveis ligeiros e motociclos é de 50 km/h. Um sinal pode fixar outro limite numa via concreta.$cx$, $cx$O limite é um máximo, não um objetivo: numa rua estreita, com carros estacionados e peões, a velocidade adequada pode ser bem mais baixa.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$50 km/h$cx$, true, null),
    (2, $cx$40 km/h$cx$, false, $cx$40 km/h não é um limite geral. Dentro das localidades, sem sinal, o limite é de 50 km/h.$cx$),
    (3, $cx$60 km/h$cx$, false, $cx$60 km/h excede o limite geral. Dentro das localidades, sem sinal, o máximo é de 50 km/h.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.2$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Fora das localidades, numa estrada sem sinal de limite, qual é a velocidade máxima de um ligeiro de passageiros sem reboque?$cx$, $cx$Código da Estrada, art. 27.º, n.º 1$cx$, $cx$Fora das localidades, o limite geral dos automóveis ligeiros sem reboque é de 90 km/h. Nas vias reservadas a automóveis e motociclos é de 100 km/h e nas autoestradas de 120 km/h.$cx$, $cx$As vias reservadas a automóveis e motociclos estão sinalizadas à entrada. Sem esse sinal nem outro limite, numa estrada fora das localidades vale o limite de 90 km/h.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$90 km/h$cx$, true, null),
    (2, $cx$100 km/h$cx$, false, $cx$100 km/h é o limite das vias reservadas a automóveis e motociclos, não das estradas comuns fora das localidades.$cx$),
    (3, $cx$80 km/h$cx$, false, $cx$80 km/h fica abaixo do limite geral. Fora das localidades, o máximo para um ligeiro sem reboque é de 90 km/h.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via","avanco":0.4,"tu":true}],"elementos_criticos":["estrada de dois sentidos sem sinal de limite"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["estrada de dois sentidos sem sinal de limite"]$cx$::jsonb, 'em_revisao' from v;

-- 11.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.3$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Conduzes um ligeiro de passageiros com reboque numa autoestrada. Qual é a velocidade máxima?$cx$, $cx$Código da Estrada, art. 27.º, n.º 1$cx$, $cx$Com reboque, os limites gerais dos ligeiros baixam: 50 km/h dentro das localidades, 70 km/h fora delas, 80 km/h nas vias reservadas a automóveis e motociclos e 100 km/h nas autoestradas.$cx$, $cx$O reboque aumenta a distância de travagem e torna o conjunto mais sensível ao vento e às curvas. Mantém mais distância para o veículo da frente.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$100 km/h$cx$, true, null),
    (2, $cx$120 km/h$cx$, false, $cx$120 km/h é o limite de um ligeiro sem reboque. Com reboque, o máximo na autoestrada é de 100 km/h.$cx$),
    (3, $cx$80 km/h$cx$, false, $cx$80 km/h é o limite com reboque nas vias reservadas a automóveis e motociclos. Na autoestrada é de 100 km/h.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.4$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa estrada com limite de 90 km/h, é de noite, chove e há curvas seguidas. A que velocidade circulas?$cx$, $cx$Código da Estrada, art. 24.º, n.º 1$cx$, $cx$O condutor deve regular a velocidade tendo em conta a via, o tempo, a visibilidade e o trânsito, de modo a poder parar no espaço livre e visível à sua frente. O limite é um máximo, não a velocidade a que se deve andar.$cx$, $cx$Se só vês a estrada livre até à próxima curva, tens de conseguir parar antes dela, mesmo que isso obrigue a circular bem abaixo do limite.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$À velocidade que te permita parar no espaço livre e visível à tua frente$cx$, true, null),
    (2, $cx$A 90 km/h, porque é o limite$cx$, false, $cx$O limite é o máximo permitido em boas condições. À noite, com chuva e curvas, a velocidade segura é mais baixa.$cx$),
    (3, $cx$A 80 km/h, sempre 10 km/h abaixo do limite$cx$, false, $cx$Não há uma regra fixa de 10 km/h abaixo do limite. A velocidade certa é a que te deixa parar no espaço que vês livre à frente.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.5$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Em qual destas situações a lei manda moderar especialmente a velocidade?$cx$, $cx$Código da Estrada, art. 25.º, n.º 1$cx$, $cx$A lei manda moderar especialmente a velocidade em vários locais, entre eles à aproximação de escolas, hospitais e creches sinalizados, de passadeiras, de curvas, de cruzamentos e de locais com pouca visibilidade.$cx$, $cx$A lista inclui também as descidas acentuadas, as pontes e os túneis, o piso molhado ou em mau estado e os locais com sinais de perigo.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$À aproximação de uma escola sinalizada$cx$, true, null),
    (2, $cx$Numa reta com boa visibilidade e sem trânsito$cx$, false, $cx$Numa reta livre e com boa visibilidade não há obrigação especial de moderar, desde que respeites o limite e as condições da via.$cx$),
    (3, $cx$Ao entrar na autoestrada pela via de aceleração$cx$, false, $cx$Na via de aceleração ganhas velocidade para entrar com segurança no trânsito da autoestrada, cedendo sempre a passagem.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.6
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.6$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Circulas muito abaixo do limite, sem nenhum motivo, e forma-se uma fila de carros atrás de ti. Estás a cumprir a lei?$cx$, $cx$Código da Estrada, art. 26.º$cx$, $cx$Os condutores não devem transitar em marcha cuja lentidão cause embaraço injustificado aos outros utentes da via. Circular devagar só é correto quando há motivo, como o trânsito, o tempo ou o estado da via.$cx$, $cx$Se tiveres mesmo de seguir devagar, mantém-te o mais à direita possível e facilita a ultrapassagem a quem vem atrás.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido circular tão devagar que se embaracem os outros sem justificação$cx$, true, null),
    (2, $cx$Sim: a lei só fixa velocidades máximas$cx$, false, $cx$A lei também proíbe a lentidão injustificada que embarace os outros. Na autoestrada há, além disso, uma velocidade mínima de 50 km/h.$cx$),
    (3, $cx$Sim, desde que não estejas numa autoestrada$cx$, false, $cx$A proibição da lentidão injustificada vale em todas as vias, não só na autoestrada.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.7
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.7$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa estrada de dois sentidos, sem trânsito, em que posição circulas?$cx$, $cx$Código da Estrada, art. 13.º, n.º 1 e 2$cx$, $cx$A posição de marcha faz-se pelo lado direito da faixa de rodagem, conservando das bermas ou passeios uma distância suficiente para evitar acidentes. O lado esquerdo só se usa para ultrapassar ou mudar de direção.$cx$, $cx$À saída de uma curva ou de uma lomba, um carro que surja em sentido contrário pode vir perto do eixo. Manter-te à direita dá margem aos dois.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Pelo lado direito da faixa de rodagem, a uma distância suficiente da berma$cx$, true, null),
    (2, $cx$Ao centro da faixa de rodagem, com espaço dos dois lados$cx$, false, $cx$Mesmo sem trânsito, o centro da faixa invade o lado de quem vem em sentido contrário, por exemplo à saída de uma curva.$cx$),
    (3, $cx$Junto à berma, quase a tocar-lhe$cx$, false, $cx$Encostado à berma, ficas sem margem para peões, ciclistas ou obstáculos. A lei pede uma distância suficiente da berma.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via","avanco":0.35,"tu":true}],"elementos_criticos":["o teu carro no lado direito da faixa de rodagem","sem outros veículos"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["o teu carro no lado direito da faixa de rodagem","sem outros veículos"]$cx$::jsonb, 'em_revisao' from v;

-- 11.8
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.8$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Na autoestrada, circulas na via de trânsito do meio. A via da direita está livre e não vais ultrapassar ninguém. O que fazes?$cx$, $cx$Código da Estrada, art. 13.º, n.º 3$cx$, $cx$Quando há duas ou mais vias de trânsito no mesmo sentido, o trânsito faz-se pela via mais à direita. As outras só se usam se não houver lugar nela, para ultrapassar ou para mudar de direção.$cx$, $cx$Ficar na via do meio sem motivo obriga quem vem atrás a ultrapassar-te pela esquerda e torna o trânsito menos previsível.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Passas para a via da direita, sinalizando e confirmando que é seguro$cx$, true, null),
    (2, $cx$Ficas na via do meio, porque é a mais segura$cx$, false, $cx$Com a via da direita livre, não há razão para ficar no meio. A regra é circular pela via mais à direita.$cx$),
    (3, $cx$Ficas na via do meio enquanto não passares dos 100 km/h$cx$, false, $cx$A via não se escolhe pela velocidade. Com a via da direita livre, é nela que circulas.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"troco_autoestrada","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"faixa_central","avanco":0.4,"tu":true}],"elementos_criticos":["tu na via de trânsito do meio","nenhum veículo à tua direita"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na via de trânsito do meio","nenhum veículo à tua direita"]$cx$::jsonb, 'em_revisao' from v;

-- 11.9
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.9$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Dentro de uma localidade, numa avenida com duas vias de trânsito no teu sentido, vais virar à esquerda no próximo cruzamento. Que via usas?$cx$, $cx$Código da Estrada, art. 14.º, n.º 2$cx$, $cx$Dentro das localidades, os condutores devem usar a via de trânsito mais conveniente ao seu destino. Só podem mudar de via, com as devidas precauções, para mudar de direção, ultrapassar, parar ou estacionar.$cx$, $cx$As setas pintadas no pavimento costumam indicar para onde segue cada via. Escolhe a via cedo e muda com o pisca e com segurança.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A da esquerda, a mais conveniente ao teu destino$cx$, true, null),
    (2, $cx$A da direita, porque se circula sempre pela direita$cx$, false, $cx$Dentro das localidades, a regra é usar a via mais conveniente ao destino. Para virar à esquerda, é a via da esquerda.$cx$),
    (3, $cx$Qualquer uma, e mudas de via já dentro do cruzamento$cx$, false, $cx$Mudar de via dentro do cruzamento é perigoso: escolhe a via antes, com antecedência.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.10
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.10$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O trânsito está intenso e forma filas nas duas vias do teu sentido. A fila da direita começa a andar mais depressa. Podes passar para ela para avançar mais rápido?$cx$, $cx$Código da Estrada, art. 15.º, n.º 1$cx$, $cx$Quando o trânsito intenso ocupa todas as vias de um sentido e cada veículo depende da marcha dos que o precedem, os condutores não podem sair da sua fila para outra mais à direita, salvo para mudar de direção, parar ou estacionar.$cx$, $cx$Trocar de fila no trânsito parado quase não faz ganhar tempo e aumenta muito o risco de toques laterais.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: em filas paralelas, só passas para a direita para mudar de direção, parar ou estacionar$cx$, true, null),
    (2, $cx$Sim, desde que sinalizes com o pisca$cx$, false, $cx$O pisca não torna a manobra permitida. Em filas paralelas, só passas para a direita para mudar de direção, parar ou estacionar.$cx$),
    (3, $cx$Sim, porque se deve circular pela via mais à direita$cx$, false, $cx$A regra da via mais à direita não se aplica às filas paralelas: aí, passar para a fila da direita para ganhar lugares é proibido.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.11
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.11$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vais virar à direita no próximo cruzamento. Como te posicionas e fazes a manobra?$cx$, $cx$Código da Estrada, art. 43.º, n.º 1$cx$, $cx$Para mudar de direção para a direita, o condutor deve aproximar-se, com a necessária antecedência e quanto possível, do limite direito da faixa de rodagem e fazer a manobra no trajeto mais curto.$cx$, $cx$Antes de virar, confirma o espelho e o ângulo morto do lado direito: ciclistas e motociclos podem vir junto ao passeio.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Aproximas-te com antecedência do limite direito da faixa e viras pelo trajeto mais curto$cx$, true, null),
    (2, $cx$Desvias-te primeiro para a esquerda, para fazer a curva mais aberta$cx$, false, $cx$Abrir para a esquerda antes de virar confunde quem vem atrás e deixa espaço para alguém passar pela tua direita, como um ciclista.$cx$),
    (3, $cx$Ficas ao centro da faixa e viras no último momento$cx$, false, $cx$Virar a partir do centro, à última hora, obriga a uma curva larga e surpreende quem vem atrás.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.9,"tu":true,"estado":{"pisca":"direito"}}],"elementos_criticos":["o teu pisca direito ligado"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["o teu pisca direito ligado"]$cx$::jsonb, 'em_revisao' from v;

-- 11.12
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.12$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa via de dois sentidos, vais virar à esquerda num cruzamento. Antes de virar, onde te posicionas?$cx$, $cx$Código da Estrada, art. 44.º, n.º 1$cx$, $cx$Para mudar de direção para a esquerda, o condutor aproxima-se do eixo da faixa de rodagem, se a via tiver trânsito nos dois sentidos, ou do limite esquerdo, se for de sentido único. Depois entra na outra via pelo lado destinado ao seu sentido.$cx$, $cx$Se a via for de sentido único, aproximas-te do limite esquerdo da faixa de rodagem.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Junto ao eixo da faixa de rodagem, do lado do teu sentido$cx$, true, null),
    (2, $cx$Junto ao limite direito da faixa de rodagem$cx$, false, $cx$Ficar junto à direita para virar à esquerda obriga a atravessar toda a faixa no cruzamento e confunde quem vem atrás.$cx$),
    (3, $cx$Já do lado esquerdo da faixa, no sentido contrário$cx$, false, $cx$Passar para o lado esquerdo antes do cruzamento é circular em sentido contrário. Ficas junto ao eixo, mas do teu lado.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.9,"tu":true,"estado":{"pisca":"esquerdo"}}],"elementos_criticos":["o teu pisca esquerdo ligado"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["o teu pisca esquerdo ligado"]$cx$::jsonb, 'em_revisao' from v;

-- 11.13
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.13$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Num cruzamento entre duas vias com trânsito nos dois sentidos, vais virar à esquerda. Como fazes a manobra em relação ao centro do cruzamento?$cx$, $cx$Código da Estrada, art. 44.º, n.º 2$cx$, $cx$Quando as duas vias têm trânsito nos dois sentidos, a mudança de direção para a esquerda faz-se de modo a dar a esquerda ao centro da intersecção, ou seja, a deixá-lo à tua esquerda.$cx$, $cx$Na prática, avanças até ao centro do cruzamento, contorna-lo pela direita e entras na nova via do lado do teu sentido.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Deixas o centro do cruzamento à tua esquerda$cx$, true, null),
    (2, $cx$Cortas por dentro, deixando o centro do cruzamento à tua direita$cx$, false, $cx$Cortar por dentro leva-te a invadir o lado de quem vai entrar no cruzamento vindo da via para onde viras.$cx$),
    (3, $cx$Tanto faz, desde que sinalizes com o pisca$cx$, false, $cx$O pisca é obrigatório, mas não decide o trajeto: a lei manda deixar o centro do cruzamento à tua esquerda.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.14
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.14$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Na autoestrada, queres passar da via do meio para a via da esquerda. Qual é a ordem certa?$cx$, $cx$Código da Estrada, art. 21.º, n.º 1, e art. 35.º, n.º 1$cx$, $cx$Antes de mudar de via de trânsito, o condutor assinala a intenção com a necessária antecedência e só faz a manobra em local e por forma que não cause perigo ou embaraço ao trânsito.$cx$, $cx$Um veículo no ângulo morto pode não aparecer nos espelhos. Olhar por cima do ombro antes de mudar de via evita o toque lateral.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Espelhos, pisca com antecedência, ângulo morto e só depois a manobra, se for seguro$cx$, true, null),
    (2, $cx$Pisca e manobra logo: o pisca dá-te prioridade$cx$, false, $cx$O pisca avisa, mas não dá prioridade: só mudas de via se não causares perigo ou embaraço a ninguém.$cx$),
    (3, $cx$Manobra primeiro e pisca durante a mudança de via$cx$, false, $cx$O sinal faz-se com antecedência, antes da manobra, para os outros perceberem o que vais fazer.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"troco_autoestrada","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"faixa_central","avanco":0.45,"tu":true,"estado":{"pisca":"esquerdo"}},{"id":"lado","tipo":"ligeiro","lugar":"faixa_esquerda","junto_a":"tu","posicao":"angulo_morto"}],"elementos_criticos":["o teu pisca esquerdo ligado","ligeiro no teu ângulo morto, na via de trânsito da esquerda"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["o teu pisca esquerdo ligado","ligeiro no teu ângulo morto, na via de trânsito da esquerda"]$cx$::jsonb, 'em_revisao' from v;

-- 11.15
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.15$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Estás a chegar a uma curva onde não vês o que vem do outro lado e percebes que te enganaste no caminho. Podes inverter o sentido de marcha antes da curva?$cx$, $cx$Código da Estrada, art. 45.º, n.º 1$cx$, $cx$É proibido inverter o sentido de marcha nas lombas, nas curvas, cruzamentos ou entroncamentos de visibilidade reduzida, nas pontes, passagens de nível e túneis, onde a visibilidade seja insuficiente e quando houver grande intensidade de trânsito.$cx$, $cx$Segue até um local com boa visibilidade e espaço, ou até uma rotunda, e volta para trás aí.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido inverter o sentido de marcha em curvas de visibilidade reduzida$cx$, true, null),
    (2, $cx$Sim, se o fizeres depressa$cx$, false, $cx$A rapidez não resolve: quem vem do outro lado da curva não te vê a tempo de travar.$cx$),
    (3, $cx$Sim, se ligares os quatro piscas$cx$, false, $cx$Os quatro piscas não tornam a manobra permitida nem dão tempo a quem surge da curva para parar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_curva","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via","avanco":0.22,"tu":true}],"elementos_criticos":["curva com mato a tapar a visibilidade","o teu carro antes da curva"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["curva com mato a tapar a visibilidade","o teu carro antes da curva"]$cx$::jsonb, 'em_revisao' from v;

-- 11.16
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.16$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Em qual destes locais é proibido inverter o sentido de marcha?$cx$, $cx$Código da Estrada, art. 45.º, n.º 1, alínea c)$cx$, $cx$A lei proíbe inverter o sentido de marcha nas pontes, passagens de nível e túneis, entre outros locais onde a manobra é perigosa.$cx$, $cx$Onde houver o sinal de proibição de inverter o sentido de marcha (C12), também não a podes fazer, mesmo que o local pareça seguro.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Numa ponte$cx$, true, null),
    (2, $cx$Numa reta larga, com boa visibilidade e sem trânsito$cx$, false, $cx$Numa reta larga, com boa visibilidade e sem trânsito, a inversão é permitida, se não houver sinal a proibi-la e se a fizeres sem perigo.$cx$),
    (3, $cx$Numa rotunda, dando a volta completa$cx$, false, $cx$Dar a volta completa a uma rotunda é uma forma segura e permitida de voltar para trás.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.17
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.17$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quando é permitido fazer marcha atrás?$cx$, $cx$Código da Estrada, art. 46.º, n.º 1$cx$, $cx$A marcha atrás só é permitida como manobra auxiliar ou de recurso e deve fazer-se lentamente e no menor trajeto possível.$cx$, $cx$Estacionar em paralelo é um uso normal da marcha atrás. Recuar uma longa distância para voltar a uma rua que passaste não é: segue em frente e volta por outro caminho.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Só como manobra auxiliar ou de recurso, devagar e no menor trajeto possível$cx$, true, null),
    (2, $cx$Sempre que a via esteja livre, à velocidade que quiseres$cx$, false, $cx$Mesmo com a via livre, a marcha atrás é só uma manobra de recurso, feita devagar e no menor trajeto possível.$cx$),
    (3, $cx$Sempre que ligares os quatro piscas$cx$, false, $cx$Os quatro piscas não autorizam a marcha atrás. Ela só é permitida como manobra auxiliar ou de recurso.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 11.18
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.18$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Na autoestrada, passaste a saída que querias. O que fazes?$cx$, $cx$Código da Estrada, art. 72.º (número a confirmar)$cx$, $cx$Nas autoestradas e nos seus acessos é proibido fazer marcha atrás, tal como inverter o sentido de marcha. Se passaste a saída, segues até à seguinte.$cx$, $cx$Perder uma saída custa uns quilómetros. Planeia o percurso antes de arrancar e passa para a via da direita com antecedência.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Segues até à saída seguinte$cx$, true, null),
    (2, $cx$Paras na berma e fazes marcha atrás até à saída$cx$, false, $cx$Fazer marcha atrás na autoestrada, mesmo na berma, é proibido e muito perigoso: quem vem atrás circula a alta velocidade.$cx$),
    (3, $cx$Esperas que não venha ninguém e invertes o sentido de marcha$cx$, false, $cx$Inverter o sentido de marcha na autoestrada é proibido e pode causar um choque com quem vem atrás ou de frente.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"troco_autoestrada","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"faixa_direita","avanco":0.5,"tu":true}],"elementos_criticos":["o teu carro na via de trânsito da direita da autoestrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["o teu carro na via de trânsito da direita da autoestrada"]$cx$::jsonb, 'em_revisao' from v;

-- 11.19
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.19$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Há um pesado parado na tua via e vem um ligeiro em sentido contrário. Não há espaço para passarem os dois ao mesmo tempo. Quem passa primeiro?$cx$, $cx$Código da Estrada, art. 33.º, n.º 1, alínea a)$cx$, $cx$Se o cruzamento de dois veículos não for possível por haver um obstáculo na via, cede a passagem o condutor que tem de usar a parte esquerda da faixa de rodagem para o contornar.$cx$, $cx$Para atrás do pesado com distância suficiente para veres a estrada e saíres com facilidade depois de o ligeiro passar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O ligeiro: cedes tu, porque tens de usar o lado esquerdo para contornar o pesado$cx$, true, null),
    (2, $cx$Tu, porque já estás junto ao pesado$cx$, false, $cx$Não conta quem está mais perto: quem tem o obstáculo do seu lado é que cede.$cx$),
    (3, $cx$Quem chegar primeiro ao pesado$cx$, false, $cx$Chegar primeiro não dá prioridade aqui: cede quem tem de usar o lado esquerdo para contornar o obstáculo.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","elementos":[{"id":"pesado","tipo":"pesado","lugar":"via","avanco":0.52,"estado":{"pisca":"ambos"}},{"id":"tu","tipo":"ligeiro","lugar":"via","junto_a":"pesado","posicao":"atras","tu":true},{"id":"frente","tipo":"ligeiro","lugar":"sentido_contrario","avanco":0.22}],"elementos_criticos":["pesado parado na tua via, com os quatro piscas","ligeiro em sentido contrário"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["pesado parado na tua via, com os quatro piscas","ligeiro em sentido contrário"]$cx$::jsonb, 'em_revisao' from v;

-- 11.20
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$11.20$cx$, (select id from levels where school_id is null and ordem = 11 limit 1), $cx$Regras e manobras$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa estrada estreita e muito inclinada, não há espaço para dois veículos se cruzarem. Tu vais a descer e vem outro a subir. Quem cede a passagem?$cx$, $cx$Código da Estrada, art. 33.º, n.º 1, alínea b)$cx$, $cx$Numa via estreita onde o cruzamento não é possível, cede, em regra, o condutor que chegar depois ao troço. Nas vias de inclinação acentuada, cede o condutor que desce.$cx$, $cx$Se for preciso recuar até um sítio onde os dois caibam, recua o condutor que estiver mais perto desse sítio.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Tu, que vais a descer$cx$, true, null),
    (2, $cx$O que vem a subir$cx$, false, $cx$Em inclinação acentuada, é quem desce que cede: para quem sobe, parar e voltar a arrancar é mais difícil.$cx$),
    (3, $cx$Quem chegar depois a esse troço$cx$, false, $cx$A regra de quem chega depois vale nas vias estreitas sem inclinação acentuada. Numa descida acentuada, cedes tu.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

