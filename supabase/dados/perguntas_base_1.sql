-- CartaX · conteúdo base: 200 perguntas do Banco de Perguntas, em revisão.
-- Gerado por supabase/dados/gerar_perguntas.js a partir de cenas/*.js. Não editar à mão.
-- Correr no SQL Editor depois das migrações 0001 a 0003. Pode correr-se de novo sem duplicar.
-- Parte 1 de 4: perguntas 1.1 a 9.10.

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

-- 1.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$1.1$cx$, (select id from levels where school_id is null and ordem = 1 limit 1), $cx$Prioridades em cruzamentos$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Chegas a um cruzamento sem sinais nem semáforos. Um ligeiro aproxima-se pela tua direita. Quem passa primeiro?$cx$, $cx$Art. 30.º$cx$, $cx$Sem sinalização, cede-se a passagem a quem se apresenta pela direita. Ir em frente ou chegar primeiro não dá prioridade.$cx$, $cx$A regra da direita vale nos cruzamentos e entroncamentos sem outra indicação. Havendo agente, semáforo ou sinal, são estes que decidem quem passa.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O ligeiro da direita$cx$, true, null),
    (2, $cx$Tu, porque vais em frente$cx$, false, $cx$Seguir em frente não dá prioridade. Num cruzamento sem sinalização, cedes a passagem aos veículos que se apresentam pela tua direita.$cx$),
    (3, $cx$Quem chegar primeiro ao cruzamento$cx$, false, $cx$A ordem de chegada não dá prioridade. Mesmo que chegues primeiro, cedes a passagem ao veículo que se apresenta pela tua direita.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.95,"tu":true},{"id":"direita","tipo":"ligeiro","lugar":"este","avanco":0.8}],"elementos_criticos":["cruzamento sem sinais nem semáforos","ligeiro a vir da tua direita"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["cruzamento sem sinais nem semáforos","ligeiro a vir da tua direita"]$cx$::jsonb, 'em_revisao' from v;

-- 1.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$1.2$cx$, (select id from levels where school_id is null and ordem = 1 limit 1), $cx$Prioridades em cruzamentos$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$No mesmo cruzamento sem sinais, o ligeiro aproxima-se agora pela tua esquerda. O que acontece?$cx$, $cx$Art. 30.º$cx$, $cx$Para o outro condutor, tu és quem vem da direita. A regra é a mesma, vista do outro lado.$cx$, $cx$Ter prioridade não dispensa a atenção. Antes de entrares no cruzamento, confirma que o outro condutor está a abrandar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Passas tu; é ele que te cede a passagem$cx$, true, null),
    (2, $cx$Cedes-lhe a passagem$cx$, false, $cx$Não tens de ceder. O ligeiro apresenta-se pela tua esquerda: para ele, és tu quem vem da direita, por isso é ele que cede a passagem.$cx$),
    (3, $cx$Param os dois e combinam por gestos$cx$, false, $cx$A prioridade resulta da regra e não de um acordo entre condutores. Parar sem necessidade cria incerteza: avanças, porque o outro condutor te deve ceder a passagem.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.95,"tu":true},{"id":"esquerda","tipo":"ligeiro","lugar":"oeste","avanco":0.8}],"elementos_criticos":["cruzamento sem sinais nem semáforos","ligeiro a vir da tua esquerda"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["cruzamento sem sinais nem semáforos","ligeiro a vir da tua esquerda"]$cx$::jsonb, 'em_revisao' from v;

-- 1.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$1.3$cx$, (select id from levels where school_id is null and ordem = 1 limit 1), $cx$Prioridades em cruzamentos$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tens um sinal STOP. Na via principal, sem sinais, vem um ligeiro. O que fazes?$cx$, $cx$Art. 7.º, n.º 1$cx$, $cx$Os sinais prevalecem sobre as regras gerais. Com STOP, paras sempre e cedes a quem circula na outra via, venha de onde vier.$cx$, $cx$STOP e cedência de passagem obrigam ambos a ceder. A diferença: com STOP paras sempre, mesmo sem trânsito; com cedência de passagem só paras se for necessário.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras e cedes-lhe a passagem$cx$, true, null),
    (2, $cx$Paras e avanças, se ele vier da tua esquerda$cx$, false, $cx$O sinal STOP prevalece sobre a regra da direita. Depois de parar, cedes a passagem a todos os que circulam na via principal, venham da esquerda ou da direita.$cx$),
    (3, $cx$Abrandas e passas se ele estiver longe$cx$, false, $cx$Com STOP, a paragem é obrigatória, mesmo que a via pareça livre ou o veículo esteja longe. Só avanças depois de parar e de confirmar que não obrigas ninguém a abrandar ou a desviar-se.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entroncamento_t","sinais":{"sul":"stop"},"elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":1,"tu":true},{"id":"outro","tipo":"ligeiro","lugar":"oeste","avanco":0.7,"variar":{"lugar":["oeste","este"]}}],"elementos_criticos":["sinal STOP e linha de paragem na tua via","ligeiro na via principal, a vir da esquerda ou da direita"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal STOP e linha de paragem na tua via","ligeiro na via principal, a vir da esquerda ou da direita"]$cx$::jsonb, 'em_revisao' from v;

-- 1.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$1.4$cx$, (select id from levels where school_id is null and ordem = 1 limit 1), $cx$Prioridades em cruzamentos$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tens sinal de cedência de passagem. Na via principal vêm dois ligeiros: um pela direita e outro pela esquerda. A quem cedes?$cx$, $cx$Art. 7.º, n.º 1$cx$, $cx$O sinal de cedência obriga a ceder a todos os que circulam na via com prioridade. A regra da direita deixa de se aplicar.$cx$, $cx$Hierarquia: as ordens dos agentes prevalecem sobre os sinais, e os sinais sobre as regras gerais, como a da direita. Entre sinais, os luminosos prevalecem sobre os verticais, e estes sobre as marcas na estrada.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Aos dois$cx$, true, null),
    (2, $cx$Só ao da direita$cx$, false, $cx$O sinal de cedência de passagem prevalece sobre a regra da direita. Cedes a todos os veículos que circulam na via com prioridade, incluindo o que vem pela esquerda.$cx$),
    (3, $cx$Só ao da esquerda$cx$, false, $cx$A obrigação de ceder abrange os veículos dos dois lados. O ligeiro que vem pela direita também circula na via com prioridade.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","sinais":{"sul":"cedencia"},"elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.95,"tu":true},{"id":"direita","tipo":"ligeiro","lugar":"este","avanco":0.75},{"id":"esquerda","tipo":"ligeiro","lugar":"oeste","avanco":0.7}],"elementos_criticos":["sinal de cedência de passagem na tua entrada","ligeiro a vir da direita","ligeiro a vir da esquerda"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal de cedência de passagem na tua entrada","ligeiro a vir da direita","ligeiro a vir da esquerda"]$cx$::jsonb, 'em_revisao' from v;

-- 1.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$1.5$cx$, (select id from levels where school_id is null and ordem = 1 limit 1), $cx$Prioridades em cruzamentos$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Num cruzamento sem sinais, vais virar à esquerda. Em sentido contrário vem um ligeiro que segue em frente. Quem passa primeiro?$cx$, $cx$A confirmar$cx$, $cx$Quem muda de direção para a esquerda cede a passagem aos veículos que vêm em sentido contrário. O pisca avisa, mas não dá prioridade.$cx$, $cx$Enquanto esperas para virar, mantém as rodas direitas. Se fores embatido por trás, o carro não é empurrado para o trânsito em sentido contrário.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O ligeiro que segue em frente$cx$, true, null),
    (2, $cx$Tu, porque já sinalizaste com o pisca$cx$, false, $cx$Sinalizar não dá prioridade. O pisca anuncia a mudança de direção, mas quem vira à esquerda cede a passagem aos veículos que circulam em sentido contrário.$cx$),
    (3, $cx$Quem estiver mais perto do centro do cruzamento$cx$, false, $cx$A posição no cruzamento não decide a prioridade. Ao mudar de direção para a esquerda, cedes a passagem ao trânsito que vem em sentido contrário.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.95,"tu":true,"estado":{"pisca":"esquerdo"}},{"id":"frente","tipo":"ligeiro","lugar":"norte","avanco":0.9}],"elementos_criticos":["o teu pisca esquerdo ligado","ligeiro em sentido contrário, a seguir em frente"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["o teu pisca esquerdo ligado","ligeiro em sentido contrário, a seguir em frente"]$cx$::jsonb, 'em_revisao' from v;

-- 2.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$2.1$cx$, (select id from levels where school_id is null and ordem = 2 limit 1), $cx$Rotundas$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vais entrar numa rotunda. Um ligeiro já circula nela e aproxima-se pela tua esquerda. O que fazes?$cx$, $cx$Art. 14.º-A, n.º 1, al. a)$cx$, $cx$Ao entrar, cede-se a passagem a quem já circula na rotunda, seja qual for a via em que esteja.$cx$, $cx$A obrigação de ceder vale para quem circula em qualquer via da rotunda, interior ou exterior.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Cedes-lhe a passagem e só entras quando houver espaço$cx$, true, null),
    (2, $cx$Entras, porque ele vem da esquerda$cx$, false, $cx$À entrada da rotunda não se aplica a regra da direita. Quem entra cede a passagem aos veículos que já circulam na rotunda.$cx$),
    (3, $cx$Entras e ele abranda$cx$, false, $cx$Entrar obrigando quem circula na rotunda a abrandar é não ceder a passagem. Só entras quando não obrigas ninguém a alterar a velocidade ou a trajetória.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"rotunda_2vias","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"entrada_sul","avanco":1,"tu":true},{"id":"rotunda","tipo":"ligeiro","lugar":"via_exterior","avanco":0.86}],"elementos_criticos":["tu na entrada, junto à linha de cedência","ligeiro na rotunda a aproximar-se da tua entrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na entrada, junto à linha de cedência","ligeiro na rotunda a aproximar-se da tua entrada"]$cx$::jsonb, 'em_revisao' from v;

-- 2.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$2.2$cx$, (select id from levels where school_id is null and ordem = 2 limit 1), $cx$Rotundas$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Rotunda de duas vias. Vais sair na primeira saída. Que via usas?$cx$, $cx$Art. 14.º-A, n.º 1, al. b)$cx$, $cx$Para sair na primeira saída, ocupa-se a via da direita.$cx$, $cx$Sinaliza com o pisca da direita ao aproximares-te da saída, para avisar quem vem atrás e quem espera para entrar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A via da direita, do início ao fim$cx$, true, null),
    (2, $cx$A via interior, passando para a direita na saída$cx$, false, $cx$Para a primeira saída, ocupas a via da direita desde a entrada. Passar da via interior para a direita junto à saída corta a trajetória de quem lá circula.$cx$),
    (3, $cx$Qualquer uma, desde que use o pisca$cx$, false, $cx$O pisca anuncia a manobra, mas não a torna correta. Para a primeira saída, a regra é ocupar a via da direita.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"rotunda_2vias","saida_destacada":"este","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via_exterior","avanco":0.08,"tu":true,"estado":{"pisca":"direito"}}],"elementos_criticos":["tu na via exterior (da direita)","pisca direito ligado","1.ª saída destacada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na via exterior (da direita)","pisca direito ligado","1.ª saída destacada"]$cx$::jsonb, 'em_revisao' from v;

-- 2.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$2.3$cx$, (select id from levels where school_id is null and ordem = 2 limit 1), $cx$Rotundas$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Rotunda de duas vias. Vais sair na terceira saída. Quando deves passar para a via da direita?$cx$, $cx$Art. 14.º-A, n.º 1, al. c)$cx$, $cx$Para as saídas que não são a primeira, só se ocupa a via da direita depois de passar a saída imediatamente anterior, com as devidas precauções.$cx$, $cx$A regra conta a partir da tua saída: se saíres na quarta, passas para a via da direita depois da terceira.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Depois de passares a segunda saída$cx$, true, null),
    (2, $cx$Logo à entrada$cx$, false, $cx$Ocupar a via da direita desde a entrada só se faz para a primeira saída. Para a terceira, só passas para a direita depois da saída imediatamente anterior, a segunda.$cx$),
    (3, $cx$Em frente à terceira saída$cx$, false, $cx$Mudar de via em frente à saída é tardio e perigoso. Passas para a via da direita depois da saída anterior, progressivamente e com as devidas precauções.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"rotunda_2vias","saida_destacada":"oeste","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via_interior","avanco":0.6,"tu":true}],"elementos_criticos":["tu na via interior, entre a 2.ª e a 3.ª saída","3.ª saída destacada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na via interior, entre a 2.ª e a 3.ª saída","3.ª saída destacada"]$cx$::jsonb, 'em_revisao' from v;

-- 2.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$2.4$cx$, (select id from levels where school_id is null and ordem = 2 limit 1), $cx$Rotundas$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Estás na via interior e chegas à tua saída com um ligeiro na via da direita, ao teu lado. O que fazes?$cx$, $cx$Art. 14.º-A, n.º 1, al. c)$cx$, $cx$Não se sai da rotunda a partir da via interior. Sem espaço para passar à direita, dá-se mais uma volta.$cx$, $cx$Para não teres de dar mais uma volta, planeia a saída: passa para a via da direita logo a seguir à saída anterior à tua.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Continuas na rotunda e sais na volta seguinte$cx$, true, null),
    (2, $cx$Sais à frente dele, com pisca$cx$, false, $cx$Não se sai da rotunda a partir da via interior. Sair à frente do ligeiro corta-lhe a trajetória, mesmo com o pisca ligado.$cx$),
    (3, $cx$Paras na via interior até ele passar$cx$, false, $cx$Parar na via interior para esperar surpreende quem vem atrás. Continuas a circular e sais na volta seguinte.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"rotunda_2vias","saida_destacada":"oeste","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via_interior","avanco":0.72,"tu":true},{"id":"lado","tipo":"ligeiro","lugar":"via_exterior","junto_a":"tu","posicao":"ao_lado"}],"elementos_criticos":["tu na via interior, junto à saída","ligeiro na via exterior, ao teu lado","a tua saída destacada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na via interior, junto à saída","ligeiro na via exterior, ao teu lado","a tua saída destacada"]$cx$::jsonb, 'em_revisao' from v;

-- 2.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$2.5$cx$, (select id from levels where school_id is null and ordem = 2 limit 1), $cx$Rotundas$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um pesado vai sair na terceira saída e circula sempre pela via da direita. Está correto?$cx$, $cx$Art. 14.º-A, n.º 2$cx$, $cx$Pesados, velocípedes e veículos de tração animal podem circular pela via mais à direita, facilitando a saída dos outros.$cx$, $cx$A mesma exceção vale para velocípedes, veículos de tração animal e animais. Atrás de um pesado na via da direita, conta que ele pode não sair na saída seguinte.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim, os pesados podem ocupar a via da direita, sem prejudicar quem sai$cx$, true, null),
    (2, $cx$Não, devia usar a via interior$cx$, false, $cx$Os veículos pesados podem ocupar a via da direita em toda a rotunda. É uma exceção prevista na lei, desde que facilitem a saída a quem circula nas outras vias.$cx$),
    (3, $cx$Só se tiver o pisca direito ligado$cx$, false, $cx$A exceção não depende do pisca. O pesado pode circular pela via da direita e sinaliza a saída como qualquer condutor.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"rotunda_2vias","elementos":[{"id":"pesado","tipo":"pesado","lugar":"via_exterior","avanco":0.38}],"elementos_criticos":["pesado na via exterior (da direita), entre a 1.ª e a 2.ª saída"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["pesado na via exterior (da direita), entre a 1.ª e a 2.ª saída"]$cx$::jsonb, 'em_revisao' from v;

-- 3.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$3.1$cx$, (select id from levels where school_id is null and ordem = 3 limit 1), $cx$Autoestrada$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Estás na via de aceleração para entrar na autoestrada. Um ligeiro circula na via de trânsito da direita, perto de ti. O que fazes?$cx$, $cx$Art. 31.º, n.º 1, al. b)$cx$, $cx$Quem entra numa autoestrada pelo ramal de acesso cede a passagem a quem nela circula. A regra da direita não se aplica.$cx$, $cx$Antes de entrar, confirma pelo espelho e olhando por cima do ombro: um veículo no ângulo morto não aparece no espelho.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Cedes-lhe a passagem e entras atrás dele$cx$, true, null),
    (2, $cx$Entras, porque estás à direita dele$cx$, false, $cx$A regra da direita não se aplica à entrada na autoestrada. Quem entra pelo ramal de acesso cede a passagem a quem já circula na autoestrada.$cx$),
    (3, $cx$Paras no fim da via de aceleração$cx$, false, $cx$Parar no fim da via de aceleração obriga a entrar depois quase sem velocidade, o que é perigoso. Ajustas a velocidade e entras no primeiro espaço seguro, atrás do ligeiro.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entrada_autoestrada","mostrar_angulo_morto":true,"elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via_aceleracao","avanco":0.5,"tu":true,"estado":{"pisca":"esquerdo"}},{"id":"lado","tipo":"ligeiro","lugar":"faixa_direita","junto_a":"tu","posicao":"ao_lado","variar":{"posicao":["ao_lado","angulo_morto","a_frente"]}}],"elementos_criticos":["tu na via de aceleração","ligeiro na via de trânsito da direita, ao teu lado, à tua frente ou no ângulo morto","zona do ângulo morto assinalada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na via de aceleração","ligeiro na via de trânsito da direita, ao teu lado, à tua frente ou no ângulo morto","zona do ângulo morto assinalada"]$cx$::jsonb, 'em_revisao' from v;

-- 3.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$3.2$cx$, (select id from levels where school_id is null and ordem = 3 limit 1), $cx$Autoestrada$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Para que serve a via de aceleração?$cx$, $cx$Art. 31.º, n.º 1, al. b)$cx$, $cx$A via de aceleração permite ajustar a velocidade à do trânsito e escolher o momento de entrar, cedendo a passagem. Termina à frente: não serve para circular até à saída seguinte.$cx$, $cx$Na saída é ao contrário: a via de abrandamento serve para reduzir a velocidade já fora da via de trânsito, e não antes de lá chegares.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Para ganhar velocidade e entrar quando houver espaço na via de trânsito da direita$cx$, true, null),
    (2, $cx$Para circular nela até à saída seguinte$cx$, false, $cx$A via de aceleração termina pouco depois da entrada. Serve para ajustar a velocidade e entrar na autoestrada, não para circular.$cx$),
    (3, $cx$Para entrar à mesma velocidade do ramal$cx$, false, $cx$Entrar à velocidade do ramal obriga quem circula na autoestrada a travar. A via de aceleração serve para aproximar a tua velocidade da do trânsito antes de entrares.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entrada_autoestrada","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via_aceleracao","avanco":0.3,"tu":true,"estado":{"pisca":"esquerdo"}}],"elementos_criticos":["tu na via de aceleração","via de aceleração a terminar à frente"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na via de aceleração","via de aceleração a terminar à frente"]$cx$::jsonb, 'em_revisao' from v;

-- 3.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$3.3$cx$, (select id from levels where school_id is null and ordem = 3 limit 1), $cx$Autoestrada$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual é a velocidade mínima permitida numa autoestrada?$cx$, $cx$Art. 27.º, n.º 6$cx$, $cx$Na autoestrada não se pode circular abaixo de 50 km/h.$cx$, $cx$Na autoestrada há também um limite máximo: 120 km/h para os ligeiros de passageiros, salvo sinalização em contrário.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$50 km/h$cx$, true, null),
    (2, $cx$40 km/h$cx$, false, $cx$40 km/h fica abaixo do mínimo. Na autoestrada, a velocidade mínima é de 50 km/h.$cx$),
    (3, $cx$60 km/h$cx$, false, $cx$O mínimo é 50 km/h. Circular a 60 km/h é permitido, mas não é esse o limite mínimo.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 3.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$3.4$cx$, (select id from levels where school_id is null and ordem = 3 limit 1), $cx$Autoestrada$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Circulas na via de trânsito da direita e vês um ligeiro na via de aceleração, a preparar-se para entrar. O que é mais seguro fazer?$cx$, $cx$Boa prática$cx$, $cx$A prioridade é tua, mas facilitar a entrada evita travagens e situações de risco. Mudar de via de trânsito só se houver espaço e depois de sinalizar.$cx$, $cx$Antes de passares para a via do meio, verifica o espelho e o ângulo morto e sinaliza. Se não houver espaço, ficas na tua via: quem entra é que cede a passagem.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Se for seguro, passar para a via de trânsito do meio e facilitar a entrada$cx$, true, null),
    (2, $cx$Acelerar para ele não entrar à tua frente$cx$, false, $cx$A prioridade é tua, mas acelerar para impedir a entrada cria uma situação de risco. Mantém a velocidade ou facilita a entrada, se for seguro.$cx$),
    (3, $cx$Travar a fundo para o deixar entrar$cx$, false, $cx$Uma travagem brusca pode provocar uma colisão com quem vem atrás. Facilitar a entrada faz-se com antecedência, mudando de via ou ajustando a velocidade aos poucos.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entrada_autoestrada","elementos":[{"id":"entra","tipo":"ligeiro","lugar":"via_aceleracao","avanco":0.55,"estado":{"pisca":"esquerdo"}},{"id":"tu","tipo":"ligeiro","lugar":"faixa_direita","junto_a":"entra","posicao":"atras","tu":true}],"elementos_criticos":["tu na via de trânsito da direita","ligeiro na via de aceleração, à tua frente, com pisca esquerdo","via de trânsito do meio livre"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na via de trânsito da direita","ligeiro na via de aceleração, à tua frente, com pisca esquerdo","via de trânsito do meio livre"]$cx$::jsonb, 'em_revisao' from v;

-- 3.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$3.5$cx$, (select id from levels where school_id is null and ordem = 3 limit 1), $cx$Autoestrada$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Uma ambulância, sem luzes nem sirene, vai entrar na autoestrada. Tu circulas na via de trânsito da direita. Quem tem prioridade?$cx$, $cx$Art. 31.º, n.º 1, al. b)$cx$, $cx$Sem marcha de urgência, a ambulância é um veículo como os outros e cede a passagem ao entrar.$cx$, $cx$Se a mesma ambulância ligar as luzes e a sirene, passa a estar em marcha de urgência: aí és tu que lhe facilitas a passagem (pergunta 6.2).$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Tu, que já circulas na autoestrada$cx$, true, null),
    (2, $cx$A ambulância, por ser um veículo de socorro$cx$, false, $cx$A prioridade dos veículos de socorro depende da marcha de urgência, assinalada com luzes e sirene. Sem elas, a ambulância cede a passagem ao entrar, como qualquer veículo.$cx$),
    (3, $cx$Quem estiver à frente$cx$, false, $cx$Estar à frente não dá prioridade. Quem entra pelo ramal de acesso cede a passagem a quem circula na autoestrada.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entrada_autoestrada","elementos":[{"id":"amb","tipo":"ambulancia","lugar":"via_aceleracao","avanco":0.6,"estado":{"emergencia":false,"pisca":"esquerdo"}},{"id":"tu","tipo":"ligeiro","lugar":"faixa_direita","junto_a":"amb","posicao":"atras","tu":true}],"elementos_criticos":["ambulância na via de aceleração","luzes de emergência apagadas","tu na via de trânsito da direita"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["ambulância na via de aceleração","luzes de emergência apagadas","tu na via de trânsito da direita"]$cx$::jsonb, 'em_revisao' from v;

-- 4.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$4.1$cx$, (select id from levels where school_id is null and ordem = 4 limit 1), $cx$Peões, ciclistas e passadeiras$cx$, 'situacao', 'ilustracao', $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um peão já começou a atravessar na passadeira à tua frente. O que fazes?$cx$, $cx$Código da Estrada, art. 103.º, n.º 2$cx$, $cx$O peão que já iniciou a travessia tem de a poder concluir em segurança. Passar perto ou buzinar põe-no em perigo.$cx$, $cx$Ao aproximares-te de uma passadeira, reduz a velocidade e observa os passeios: um peão parado junto à passadeira pode começar a atravessar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras antes da passadeira e deixas que atravesse$cx$, true, null),
    (2, $cx$Passas atrás dele, se houver espaço$cx$, false, $cx$O peão que já iniciou a travessia tem de a poder concluir em segurança. Passar atrás dele, mesmo com espaço, põe-no em risco: paras antes da passadeira e esperas.$cx$),
    (3, $cx$Buzinas para ele se despachar$cx$, false, $cx$Buzinar não apressa a travessia: assusta o peão e pode provocar uma queda. Paras antes da passadeira e esperas que conclua a travessia.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"passadeira_rua","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via","avanco":0.4,"tu":true},{"id":"peao","tipo":"peao","lugar":"passadeira","avanco":0.5}],"elementos_criticos":["passadeira à tua frente","peão a meio da passadeira"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["passadeira à tua frente","peão a meio da passadeira"]$cx$::jsonb, 'em_revisao' from v;

-- 4.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$4.2$cx$, (select id from levels where school_id is null and ordem = 4 limit 1), $cx$Peões, ciclistas e passadeiras$cx$, 'conhecimento', 'fotografia', $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Aproximas-te de uma passadeira. Um peão está parado no passeio, a olhar para atravessar. O que fazes?$cx$, $cx$Art. 25.º, n.º 1, al. a)$cx$, $cx$À aproximação de uma passadeira, o condutor tem de moderar a velocidade. Um peão à espera pode avançar a qualquer momento.$cx$, $cx$Se outro veículo parar antes da passadeira, abranda e confirma: pode estar a deixar passar um peão que não vês (pergunta 4.3).$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Moderas a velocidade e preparas-te para parar$cx$, true, null),
    (2, $cx$Manténs a velocidade, porque ainda não está na passadeira$cx$, false, $cx$Não é preciso o peão estar na passadeira para teres de moderar a velocidade. A lei manda moderá-la à aproximação das passagens assinaladas para peões.$cx$),
    (3, $cx$Fazes sinal de luzes para ele esperar$cx$, false, $cx$O sinal de luzes não dá ordens a peões e pode ser mal interpretado. Moderas a velocidade e preparas-te para parar, se ele iniciar a travessia.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$rua urbana · peão no passeio junto à passadeira, de costas ou de lado$cx$, 'rascunho' from v;

-- 4.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$4.3$cx$, (select id from levels where school_id is null and ordem = 4 limit 1), $cx$Peões, ciclistas e passadeiras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Na via de trânsito ao lado, um ligeiro está parado mesmo antes de uma passadeira. Podes ultrapassá-lo?$cx$, $cx$Art. 41.º, n.º 1, al. d)$cx$, $cx$Além de proibido, é perigoso: o carro parado pode estar a deixar passar um peão que tu não vês.$cx$, $cx$No Código, a passadeira é uma «passagem assinalada para a travessia de peões». A mesma proibição vale para as passagens assinaladas para velocípedes.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido ultrapassar imediatamente antes e na passadeira$cx$, true, null),
    (2, $cx$Sim, se não vires nenhum peão$cx$, false, $cx$A proibição não depende de veres peões. O veículo parado pode estar a deixar passar um peão que ele te esconde.$cx$),
    (3, $cx$Sim, se buzinares antes$cx$, false, $cx$Buzinar não torna permitida uma ultrapassagem proibida. É proibido ultrapassar imediatamente antes e na passadeira.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"passadeira_avenida","elementos":[{"id":"parado","tipo":"ligeiro","lugar":"faixa_direita","avanco":0.43,"estado":{"travao":true}},{"id":"tu","tipo":"ligeiro","lugar":"faixa_esquerda","junto_a":"parado","posicao":"atras","tu":true},{"id":"peao","tipo":"peao","lugar":"passadeira","avanco":0.25}],"elementos_criticos":["ligeiro parado antes da passadeira, na via de trânsito da direita","tu na via de trânsito da esquerda, atrás dele","peão na passadeira, à frente do carro parado"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["ligeiro parado antes da passadeira, na via de trânsito da direita","tu na via de trânsito da esquerda, atrás dele","peão na passadeira, à frente do carro parado"]$cx$::jsonb, 'em_revisao' from v;

-- 4.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$4.4$cx$, (select id from levels where school_id is null and ordem = 4 limit 1), $cx$Peões, ciclistas e passadeiras$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Queres deixar sair um passageiro e paras a 3 metros de uma passadeira. Está correto?$cx$, $cx$Art. 49.º, n.º 1, al. d)$cx$, $cx$Parar junto à passadeira tapa a visão de peões e condutores. A lei proíbe parar a menos de 5 m antes dela.$cx$, $cx$Paragem é a imobilização pelo tempo estritamente necessário para entrar ou sair passageiros ou para breves operações de carga e descarga. Estacionamento é tudo o que vai além disso. Junto à passadeira, ambos são proibidos.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido parar a menos de 5 m antes de uma passadeira$cx$, true, null),
    (2, $cx$Sim, se for por pouco tempo$cx$, false, $cx$A proibição abrange qualquer paragem, por breve que seja. Deixar sair um passageiro é uma paragem, e a menos de 5 m antes da passadeira não se pode parar.$cx$),
    (3, $cx$Sim, se ligares os quatro piscas$cx$, false, $cx$Os quatro piscas assinalam o veículo, mas não tornam permitida uma paragem proibida.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"passadeira_rua","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"junto_passeio","avanco":0.38,"tu":true,"estado":{"pisca":"ambos"}}],"elementos_criticos":["tu parado junto ao passeio","passadeira logo à frente"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu parado junto ao passeio","passadeira logo à frente"]$cx$::jsonb, 'em_revisao' from v;

-- 4.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$4.5$cx$, (select id from levels where school_id is null and ordem = 4 limit 1), $cx$Peões, ciclistas e passadeiras$cx$, 'situacao', 'ilustracao', $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vais ultrapassar um ciclista numa estrada sem trânsito em sentido contrário. Que distância lateral mínima tens de deixar?$cx$, $cx$Art. 18.º, n.º 3$cx$, $cx$Na ultrapassagem a velocípedes, a lei exige uma distância lateral de pelo menos 1,5 m.$cx$, $cx$Se não houver espaço para deixar 1,5 m, por exemplo porque vem trânsito em sentido contrário, ficas atrás do ciclista até poderes ultrapassar com essa distância.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$1,5 m$cx$, true, null),
    (2, $cx$0,5 m$cx$, false, $cx$0,5 m está muito abaixo do mínimo. Ao ultrapassar um velocípede, a distância lateral tem de ser de pelo menos 1,5 m.$cx$),
    (3, $cx$1 m$cx$, false, $cx$1 m não chega. A lei exige uma distância lateral de pelo menos 1,5 m entre o teu veículo e o velocípede.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","elementos":[{"id":"ciclista","tipo":"bicicleta","lugar":"junto_berma","avanco":0.6},{"id":"tu","tipo":"ligeiro","lugar":"via","avanco":0.3,"tu":true,"estado":{"pisca":"esquerdo"}}],"elementos_criticos":["ciclista junto à berma direita","tu atrás, com pisca esquerdo","sentido contrário livre"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["ciclista junto à berma direita","tu atrás, com pisca esquerdo","sentido contrário livre"]$cx$::jsonb, 'em_revisao' from v;

-- 5.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$5.1$cx$, (select id from levels where school_id is null and ordem = 5 limit 1), $cx$Ultrapassagem$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa estrada de dois sentidos, queres ultrapassar um trator lento. Por que lado o fazes?$cx$, $cx$Art. 36.º, n.º 1$cx$, $cx$A ultrapassagem faz-se pela esquerda.$cx$, $cx$Há casos em que se ultrapassa pela direita, como um veículo que sinalizou que vai virar à esquerda e se encostou ao eixo da faixa de rodagem. Fora desses casos, é pela esquerda.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Pela esquerda$cx$, true, null),
    (2, $cx$Pela direita, pela berma$cx$, false, $cx$A ultrapassagem faz-se pela esquerda. A berma não se destina ao trânsito de veículos, e ultrapassar pela direita surpreende o condutor ultrapassado.$cx$),
    (3, $cx$Pelo lado que tiver mais espaço$cx$, false, $cx$O lado da ultrapassagem não depende do espaço: faz-se pela esquerda. Sem espaço à esquerda, não ultrapassas.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","elementos":[{"id":"trator","tipo":"trator","lugar":"via","avanco":0.6},{"id":"tu","tipo":"ligeiro","lugar":"via","junto_a":"trator","posicao":"atras","tu":true}],"elementos_criticos":["trator à tua frente","sentido contrário livre"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["trator à tua frente","sentido contrário livre"]$cx$::jsonb, 'em_revisao' from v;

-- 5.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$5.2$cx$, (select id from levels where school_id is null and ordem = 5 limit 1), $cx$Ultrapassagem$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Segues atrás de um ligeiro lento e aproximas-te de uma curva onde não vês o que vem do outro lado. Podes ultrapassar?$cx$, $cx$Art. 41.º, n.º 1, al. e)$cx$, $cx$Sem ver o que vem em sentido contrário, não há forma segura de ultrapassar.$cx$, $cx$A mesma proibição vale nas lombas e em qualquer local de visibilidade insuficiente. Só inicias uma ultrapassagem se vires espaço livre para a terminar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido ultrapassar em curvas de visibilidade reduzida$cx$, true, null),
    (2, $cx$Sim, se acelerares bem$cx$, false, $cx$A velocidade não compensa a falta de visibilidade. É proibido ultrapassar em curvas de visibilidade reduzida, porque não vês o que vem em sentido contrário.$cx$),
    (3, $cx$Sim, se buzinares antes da curva$cx$, false, $cx$Buzinar não te dá visibilidade nem torna a ultrapassagem permitida. Esperas até teres visibilidade suficiente.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_curva","elementos":[{"id":"lento","tipo":"ligeiro","lugar":"via","avanco":0.3},{"id":"tu","tipo":"ligeiro","lugar":"via","avanco":0.17,"tu":true}],"elementos_criticos":["curva para a esquerda","mato a tapar a vista para lá da curva","ligeiro lento à tua frente"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["curva para a esquerda","mato a tapar a vista para lá da curva","ligeiro lento à tua frente"]$cx$::jsonb, 'em_revisao' from v;

-- 5.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$5.3$cx$, (select id from levels where school_id is null and ordem = 5 limit 1), $cx$Ultrapassagem$cx$, 'conhecimento', 'fotografia', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Estás a subir uma lomba atrás de um pesado. Podes ultrapassá-lo?$cx$, $cx$Art. 41.º, n.º 1, al. a)$cx$, $cx$Numa lomba não se vê quem vem do outro lado.$cx$, $cx$Tal como nas curvas, a proibição não se aplica se houver duas ou mais vias de trânsito no mesmo sentido e a ultrapassagem não usar a parte da faixa de rodagem destinada ao sentido contrário.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido ultrapassar nas lombas$cx$, true, null),
    (2, $cx$Sim, se o pesado estiver muito lento$cx$, false, $cx$A lentidão do pesado não levanta a proibição. Numa lomba não vês quem vem em sentido contrário, por isso é proibido ultrapassar.$cx$),
    (3, $cx$Sim, se ligares os máximos$cx$, false, $cx$Os máximos não te dão visibilidade para lá da lomba e podem encandear quem vem do outro lado. A proibição de ultrapassar mantém-se.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$estrada de 2 sentidos a subir uma lomba, pesado à frente vista do lugar do condutor$cx$, 'rascunho' from v;

-- 5.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$5.4$cx$, (select id from levels where school_id is null and ordem = 5 limit 1), $cx$Ultrapassagem$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vais a chegar a um cruzamento, atrás de um ligeiro lento. Podes ultrapassá-lo antes do cruzamento?$cx$, $cx$Art. 41.º, n.º 1, al. c)$cx$, $cx$Junto a cruzamentos há veículos a entrar e a mudar de direção que não esperam alguém na via de trânsito do sentido contrário.$cx$, $cx$A proibição não se aplica se houver duas ou mais vias de trânsito no mesmo sentido e a ultrapassagem não usar a parte da faixa de rodagem destinada ao sentido contrário.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido ultrapassar imediatamente antes e nos cruzamentos$cx$, true, null),
    (2, $cx$Sim, se tiveres prioridade$cx$, false, $cx$Ter prioridade no cruzamento não autoriza a ultrapassagem. É proibido ultrapassar imediatamente antes e nos cruzamentos e entroncamentos.$cx$),
    (3, $cx$Sim, se o cruzamento tiver semáforos verdes$cx$, false, $cx$O semáforo verde não levanta a proibição. Também nos cruzamentos com semáforos é proibido ultrapassar imediatamente antes e no próprio cruzamento.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","elementos":[{"id":"lento","tipo":"ligeiro","lugar":"sul","avanco":0.75},{"id":"tu","tipo":"ligeiro","lugar":"sul","junto_a":"lento","posicao":"atras","tu":true}],"elementos_criticos":["cruzamento logo à frente","ligeiro lento à tua frente"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["cruzamento logo à frente","ligeiro lento à tua frente"]$cx$::jsonb, 'em_revisao' from v;

-- 5.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$5.5$cx$, (select id from levels where school_id is null and ordem = 5 limit 1), $cx$Ultrapassagem$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Antes de começar uma ultrapassagem, o que tens de confirmar?$cx$, $cx$A confirmar$cx$, $cx$A ultrapassagem só é segura com espaço livre suficiente, os espelhos verificados e a manobra sinalizada.$cx$, $cx$Também tens de poder regressar à tua via de trânsito sem prejudicar o veículo ultrapassado. Se não houver espaço para isso, não inicias a ultrapassagem.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Que o espaço à frente está livre, que ninguém te está a ultrapassar, e sinalizar com o pisca$cx$, true, null),
    (2, $cx$Só que não vem ninguém em sentido contrário$cx$, false, $cx$Não basta olhar para o sentido contrário. Também tens de confirmar que tens espaço livre à frente, que ninguém começou a ultrapassar-te e sinalizar a manobra.$cx$),
    (3, $cx$Que o carro da frente te deu sinal para passar$cx$, false, $cx$O sinal de outro condutor não substitui a tua verificação. A responsabilidade pela ultrapassagem é de quem a faz.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 6.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$6.1$cx$, (select id from levels where school_id is null and ordem = 6 limit 1), $cx$Veículos em marcha de urgência$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Uma ambulância, com luzes e sirene ligadas, aproxima-se por trás de ti. O que fazes?$cx$, $cx$A confirmar$cx$, $cx$Os veículos em marcha de urgência têm de passar. O condutor facilita-lhes a passagem sem pôr ninguém em perigo.$cx$, $cx$Desviar-se não é travar de repente: verifica os espelhos, sinaliza e encosta à direita aos poucos. Se não houver espaço, mantém uma marcha previsível até haver.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sinalizas e desvias-te para a direita quando for seguro, facilitando a passagem$cx$, true, null),
    (2, $cx$Aceleras para não a atrasar$cx$, false, $cx$Acelerar aumenta o risco para ti e para a ambulância. Perante um veículo em marcha de urgência, facilitas a passagem, desviando-te quando for seguro.$cx$),
    (3, $cx$Manténs a marcha, porque estás na tua via de trânsito$cx$, false, $cx$Circular na tua via de trânsito não te dispensa de facilitar a passagem. Perante um veículo em marcha de urgência, todos os condutores lhe abrem caminho.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"via","avanco":0.65,"tu":true},{"id":"amb","tipo":"ambulancia","lugar":"via","junto_a":"tu","posicao":"atras","estado":{"emergencia":true}}],"elementos_criticos":["ambulância atrás de ti","luzes de emergência acesas"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["ambulância atrás de ti","luzes de emergência acesas"]$cx$::jsonb, 'em_revisao' from v;

-- 6.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$6.2$cx$, (select id from levels where school_id is null and ordem = 6 limit 1), $cx$Veículos em marcha de urgência$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$A ambulância, com luzes e sirene ligadas, deve ceder a passagem ao entrar na autoestrada?$cx$, $cx$A confirmar$cx$, $cx$Em marcha de urgência, a ambulância tem prioridade, mas não pode pôr os outros em perigo. Quem circula na autoestrada facilita a entrada.$cx$, $cx$O condutor da ambulância também tem deveres: mesmo em marcha de urgência, não pode pôr em perigo os outros utentes da via.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: em marcha de urgência são os outros que lhe facilitam a passagem$cx$, true, null),
    (2, $cx$Sim, como qualquer veículo que entra na autoestrada$cx$, false, $cx$Em marcha de urgência, a ambulância tem prioridade de passagem. São os condutores que circulam na autoestrada que lhe facilitam a entrada.$cx$),
    (3, $cx$Só se a via de trânsito da direita estiver ocupada$cx$, false, $cx$A prioridade em marcha de urgência não depende de haver trânsito. Quem circula na autoestrada facilita-lhe a entrada sempre que for seguro.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entrada_autoestrada","elementos":[{"id":"amb","tipo":"ambulancia","lugar":"via_aceleracao","avanco":0.5,"estado":{"emergencia":true}},{"id":"lado","tipo":"ligeiro","lugar":"faixa_direita","junto_a":"amb","posicao":"ao_lado"}],"elementos_criticos":["ambulância na via de aceleração","luzes de emergência acesas","ligeiro na via de trânsito da direita, ao lado"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["ambulância na via de aceleração","luzes de emergência acesas","ligeiro na via de trânsito da direita, ao lado"]$cx$::jsonb, 'em_revisao' from v;

-- 6.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$6.3$cx$, (select id from levels where school_id is null and ordem = 6 limit 1), $cx$Veículos em marcha de urgência$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tens o semáforo verde. Pela tua esquerda aproxima-se um veículo dos bombeiros com luzes e sirene ligadas. O que fazes?$cx$, $cx$A confirmar$cx$, $cx$O verde não te dá prioridade sobre um veículo em marcha de urgência.$cx$, $cx$Antes de retomares a marcha, confirma se não vem outro veículo de socorro atrás do primeiro: muitas vezes circulam em grupo.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras e deixas passar o veículo dos bombeiros$cx$, true, null),
    (2, $cx$Avanças, porque tens verde$cx$, false, $cx$O sinal verde não te dá prioridade sobre um veículo em marcha de urgência. Paras e deixas passar o veículo dos bombeiros.$cx$),
    (3, $cx$Avanças depressa, para sair do caminho$cx$, false, $cx$Avançar depressa pode pôr-te na trajetória do veículo de socorro. Paras e só avanças depois de ele passar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","semaforos":{"sul":"verde","oeste":"vermelho"},"elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.95,"tu":true},{"id":"bombeiros","tipo":"bombeiros","lugar":"oeste","avanco":0.7,"estado":{"emergencia":true}}],"elementos_criticos":["semáforo verde na tua entrada","veículo dos bombeiros a vir da esquerda","luzes de emergência acesas"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["semáforo verde na tua entrada","veículo dos bombeiros a vir da esquerda","luzes de emergência acesas"]$cx$::jsonb, 'em_revisao' from v;

-- 6.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$6.4$cx$, (select id from levels where school_id is null and ordem = 6 limit 1), $cx$Veículos em marcha de urgência$cx$, 'situacao', 'ilustracao', $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Na autoestrada, segues na via de trânsito da esquerda e uma ambulância em marcha de urgência aproxima-se por trás. O que fazes?$cx$, $cx$A confirmar$cx$, $cx$Libertar a via de trânsito da esquerda é a forma mais segura de deixar passar o veículo de socorro.$cx$, $cx$Com duas ou mais vias de trânsito no mesmo sentido, circula-se pela mais à direita; as outras usam-se para ultrapassar ou quando não há lugar naquela. Depois de a ambulância passar, ficas à direita.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sinalizas e passas para a direita assim que for seguro$cx$, true, null),
    (2, $cx$Travas para ela te ultrapassar pela direita$cx$, false, $cx$Obrigar a ambulância a ultrapassar pela direita é perigoso e imprevisível. Libertas a via de trânsito da esquerda, passando para a direita assim que for seguro.$cx$),
    (3, $cx$Paras na berma da esquerda$cx$, false, $cx$Parar na berma da esquerda, junto ao separador, deixa-te numa posição perigosa e pode bloquear a passagem. Passas para a direita assim que for seguro.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"troco_autoestrada","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"faixa_esquerda","avanco":0.6,"tu":true,"estado":{"pisca":"direito"}},{"id":"amb","tipo":"ambulancia","lugar":"faixa_esquerda","junto_a":"tu","posicao":"atras","estado":{"emergencia":true}},{"id":"outro","tipo":"ligeiro","lugar":"faixa_direita","avanco":0.75}],"elementos_criticos":["tu na via de trânsito da esquerda","ambulância atrás de ti, com luzes acesas","via de trânsito do meio livre"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["tu na via de trânsito da esquerda","ambulância atrás de ti, com luzes acesas","via de trânsito do meio livre"]$cx$::jsonb, 'em_revisao' from v;

-- 6.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$6.5$cx$, (select id from levels where school_id is null and ordem = 6 limit 1), $cx$Veículos em marcha de urgência$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Ao ouvires uma sirene, deves travar a fundo de imediato?$cx$, $cx$Boa prática$cx$, $cx$Uma travagem brusca pode causar um acidente com quem vem atrás. Primeiro percebe-se de onde vem o veículo e só depois se faz a manobra.$cx$, $cx$Usa os espelhos e as janelas para perceber de onde vem a sirene. Se o veículo vier em sentido contrário ou noutra via, pode nem ser preciso desviares-te.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: localizas o veículo, sinalizas e desvias-te com calma e segurança$cx$, true, null),
    (2, $cx$Sim, para mostrar que o deixas passar$cx$, false, $cx$Travar a fundo pode provocar uma colisão com quem vem atrás e não ajuda o veículo de socorro. Primeiro localizas de onde ele vem.$cx$),
    (3, $cx$Sim, e ligas os quatro piscas$cx$, false, $cx$Os quatro piscas não tornam segura uma travagem brusca e podem confundir os outros condutores. Localizas o veículo, sinalizas e desvias-te com calma.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 7.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$7.1$cx$, (select id from levels where school_id is null and ordem = 7 limit 1), $cx$Sinalização$cx$, 'situacao', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um sinal triangular, branco com bordo vermelho, indica o quê?$cx$, $cx$RST, art. 20.º, n.º 3, e quadros anexos ao RST$cx$, $cx$A forma diz o tipo de sinal: triângulo com bordo vermelho é perigo, círculo com bordo vermelho é proibição, círculo azul é obrigação.$cx$, $cx$Dois sinais fogem à regra da forma, para serem reconhecidos de imediato: o STOP é octogonal e o de cedência de passagem é um triângulo invertido.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Perigo à frente$cx$, true, null),
    (2, $cx$Uma proibição$cx$, false, $cx$Os sinais de proibição são redondos, com bordo vermelho. O triângulo com bordo vermelho é um sinal de perigo.$cx$),
    (3, $cx$Uma obrigação$cx$, false, $cx$Os sinais de obrigação são redondos e azuis. O triângulo com bordo vermelho avisa de um perigo.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"perigo","elementos":[],"elementos_criticos":["sinal triangular branco com bordo vermelho"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal triangular branco com bordo vermelho"]$cx$::jsonb, 'em_revisao' from v;

-- 7.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$7.2$cx$, (select id from levels where school_id is null and ordem = 7 limit 1), $cx$Sinalização$cx$, 'situacao', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um sinal redondo, branco com bordo vermelho e o número 50, significa:$cx$, $cx$RST, art. 24.º (C13)$cx$, $cx$Bordo vermelho indica proibição. A velocidade mínima usa um sinal azul.$cx$, $cx$50 km/h é também o limite geral dentro das localidades para os ligeiros, mesmo sem sinal.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Proibido exceder 50 km/h$cx$, true, null),
    (2, $cx$Velocidade recomendada de 50 km/h$cx$, false, $cx$A velocidade recomendada usa um sinal quadrado azul. O sinal redondo com bordo vermelho é de proibição.$cx$),
    (3, $cx$Velocidade mínima de 50 km/h$cx$, false, $cx$A velocidade mínima obrigatória usa um sinal redondo azul. Bordo vermelho indica proibição: não podes exceder 50 km/h.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"sinal_isolado","sinal":"limite_50","elementos":[],"elementos_criticos":["sinal redondo branco com bordo vermelho e o número 50"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal redondo branco com bordo vermelho e o número 50"]$cx$::jsonb, 'em_revisao' from v;

-- 7.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$7.3$cx$, (select id from levels where school_id is null and ordem = 7 limit 1), $cx$Sinalização$cx$, 'situacao', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um sinal redondo azul com uma seta branca a apontar para a direita obriga-te a quê?$cx$, $cx$RST, art. 27.º (D1)$cx$, $cx$Sinais redondos azuis são de obrigação: faz-se o que a seta indica.$cx$, $cx$Se a seta estiver inclinada para baixo, o sinal obriga a contornar uma placa ou obstáculo pelo lado indicado.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A virar à direita$cx$, true, null),
    (2, $cx$A não virar à direita$cx$, false, $cx$A proibição de virar usa um sinal redondo com bordo vermelho e a seta cortada por uma barra. Redondo e azul é obrigação.$cx$),
    (3, $cx$A ceder a passagem a quem vem da direita$cx$, false, $cx$A cedência de passagem assinala-se com um triângulo invertido. O sinal redondo azul com seta obriga a seguir na direção indicada.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"entroncamento_t","sinais":{"sul":"obrigacao_direita"},"elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.85,"tu":true}],"elementos_criticos":["sinal de obrigação de virar à direita na tua via"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal de obrigação de virar à direita na tua via"]$cx$::jsonb, 'em_revisao' from v;

-- 7.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$7.4$cx$, (select id from levels where school_id is null and ordem = 7 limit 1), $cx$Sinalização$cx$, 'conhecimento', 'fotografia', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Num cruzamento, o semáforo está vermelho, mas um agente de trânsito faz-te sinal para avançar. O que fazes?$cx$, $cx$Art. 7.º (número a confirmar)$cx$, $cx$As ordens dos agentes de trânsito prevalecem sobre os sinais e as regras de trânsito.$cx$, $cx$A ordem completa: primeiro os agentes; depois os sinais (temporários, de mensagem variável, luminosos, verticais e marcas, por esta ordem); por fim, as regras gerais de trânsito.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Avanças, obedecendo ao agente$cx$, true, null),
    (2, $cx$Esperas pelo verde$cx$, false, $cx$As ordens dos agentes prevalecem sobre os sinais luminosos. Se o agente te manda avançar, avanças, mesmo com o vermelho.$cx$),
    (3, $cx$Buzinas para confirmar a ordem$cx$, false, $cx$O sinal sonoro não serve para confirmar uma ordem e pode perturbar o agente. A ordem é clara: avanças.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$cruzamento urbano · agente de trânsito de colete refletor, de lado ou de costas, semáforo vermelho visível$cx$, 'rascunho' from v;

-- 7.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$7.5$cx$, (select id from levels where school_id is null and ordem = 7 limit 1), $cx$Sinalização$cx$, 'conhecimento', 'fotografia', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O semáforo passa a amarelo quando já estás muito perto da linha de paragem. O que fazes?$cx$, $cx$A confirmar$cx$, $cx$O amarelo manda parar. Só se avança quando parar já não é possível com segurança.$cx$, $cx$O amarelo fixo vem depois do verde e antes do vermelho. O amarelo intermitente é diferente: não manda parar, obriga a abrandar e a ter especial cuidado.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras, a não ser que já não o consigas fazer em segurança$cx$, true, null),
    (2, $cx$Aceleras para passar antes do vermelho$cx$, false, $cx$O amarelo não é um aviso para acelerar: manda parar. Acelerar para passar aumenta o risco de entrares no cruzamento já com vermelho.$cx$),
    (3, $cx$Paras sempre, mesmo com travagem brusca$cx$, false, $cx$O amarelo manda parar, mas não a qualquer custo. Se já não consegues parar em segurança, por exemplo sem travar bruscamente, avanças.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$semáforo em amarelo, vista do lugar do condutor, linha de paragem perto$cx$, 'rascunho' from v;

-- 8.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$8.1$cx$, (select id from levels where school_id is null and ordem = 8 limit 1), $cx$Condições adversas e distância de segurança$cx$, 'conhecimento', 'fotografia', $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Começa a chover com intensidade. O que fazes à distância para o carro da frente?$cx$, $cx$Art. 18.º, n.º 1$cx$, $cx$Com o piso molhado, precisas de mais espaço para travar. A distância tem de ser suficiente para evitar acidentes se o da frente travar.$cx$, $cx$Na regra dos 2 segundos, com piso molhado conta pelo menos o dobro: 4 segundos (pergunta 8.2).$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Aumentas a distância$cx$, true, null),
    (2, $cx$Manténs a mesma distância$cx$, false, $cx$Com o piso molhado, a distância de travagem aumenta. A distância que bastava com piso seco deixa de ser suficiente.$cx$),
    (3, $cx$Aproximas-te para veres melhor as luzes dele$cx$, false, $cx$Aproximar-te reduz o espaço para travar, precisamente quando precisas de mais. A distância tem de aumentar, não diminuir.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$estrada com chuva intensa, vista do lugar do condutor, ligeiro à frente$cx$, 'rascunho' from v;

-- 8.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$8.2$cx$, (select id from levels where school_id is null and ordem = 8 limit 1), $cx$Condições adversas e distância de segurança$cx$, 'situacao', 'ilustracao', $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Como se mede uma distância de segurança prática com tempo seco?$cx$, $cx$Boa prática (Art. 18.º, n.º 1 só exige «distância suficiente»)$cx$, $cx$A regra dos 2 segundos adapta-se à velocidade: quanto mais depressa, mais metros. Com chuva, deve ser mais.$cx$, $cx$Para contar: quando o veículo da frente passar por um ponto fixo, diz «mil e um, mil e dois». Se chegares ao ponto antes de acabar, estás demasiado perto. Com piso molhado, conta pelo menos o dobro.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Pelo menos 2 segundos atrás do veículo da frente$cx$, true, null),
    (2, $cx$Um carro de distância$cx$, false, $cx$Um comprimento de carro é uma distância fixa e curta, que não acompanha a velocidade. A distância de segurança tem de aumentar com a velocidade.$cx$),
    (3, $cx$10 metros, seja qual for a velocidade$cx$, false, $cx$Uma distância fixa não serve, porque o espaço percorrido enquanto reages aumenta com a velocidade. A 90 km/h, 2 segundos são cerca de 50 metros.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","marcos_berma":[0.62],"elementos":[{"id":"frente","tipo":"ligeiro","lugar":"via","avanco":0.75},{"id":"tu","tipo":"ligeiro","lugar":"via","avanco":0.42,"tu":true}],"elementos_criticos":["dois ligeiros no mesmo sentido","marco na berma entre os dois"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["dois ligeiros no mesmo sentido","marco na berma entre os dois"]$cx$::jsonb, 'em_revisao' from v;

-- 8.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$8.3$cx$, (select id from levels where school_id is null and ordem = 8 limit 1), $cx$Condições adversas e distância de segurança$cx$, 'conhecimento', 'fotografia', $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Estás a conduzir com nevoeiro muito denso e quase não vês nada à frente. O que fazes?$cx$, $cx$A confirmar$cx$, $cx$Os máximos refletem no nevoeiro e encandeiam. Com visibilidade muito reduzida, abranda-se e usam-se as luzes de nevoeiro, desligando-as quando a visibilidade melhorar.$cx$, $cx$As luzes de nevoeiro só se usam com visibilidade muito reduzida. Quando a visibilidade melhorar, desligam-se, sobretudo a de trás, que encandeia quem vem atrás.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Reduzes a velocidade e ligas as luzes de nevoeiro$cx$, true, null),
    (2, $cx$Ligas os máximos para veres mais longe$cx$, false, $cx$Os máximos refletem no nevoeiro e reduzem ainda mais a visibilidade. Usas as luzes de nevoeiro e reduzes a velocidade.$cx$),
    (3, $cx$Segues as luzes traseiras do carro da frente, bem colado a ele$cx$, false, $cx$Seguir colado não deixa espaço para travar se o da frente parar. Reduzes a velocidade e manténs uma distância que te permita parar no espaço que vês.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$estrada com nevoeiro denso, vista do lugar do condutor$cx$, 'rascunho' from v;

-- 8.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$8.4$cx$, (select id from levels where school_id is null and ordem = 8 limit 1), $cx$Condições adversas e distância de segurança$cx$, 'conhecimento', 'fotografia', $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$À noite, com os máximos ligados, aproxima-se um veículo em sentido contrário. O que fazes?$cx$, $cx$A confirmar$cx$, $cx$Os máximos encandeiam quem vem em sentido contrário. Passa-se para os médios ao cruzar com outros veículos.$cx$, $cx$O mesmo vale quando segues atrás de outro veículo: os máximos encandeiam-no pelos espelhos. Também aí usas os médios.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Passas para os médios$cx$, true, null),
    (2, $cx$Manténs os máximos$cx$, false, $cx$Manter os máximos encandeia o condutor que vem em sentido contrário. Ao cruzar com outros veículos, passas para os médios.$cx$),
    (3, $cx$Desligas as luzes por instantes$cx$, false, $cx$Desligar as luzes, mesmo por instantes, deixa-te sem ver e sem seres visto. Passas para os médios.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$estrada à noite, vista do lugar do condutor, faróis de um veículo a aproximar-se$cx$, 'rascunho' from v;

-- 8.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$8.5$cx$, (select id from levels where school_id is null and ordem = 8 limit 1), $cx$Condições adversas e distância de segurança$cx$, 'conhecimento', 'fotografia', $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Sentes que o carro está a perder aderência numa poça de água (aquaplanagem). O que fazes?$cx$, $cx$Boa prática$cx$, $cx$Uma travagem brusca ou um golpe de volante sem aderência fazem o carro despistar-se. Deixa-se o carro abrandar até os pneus voltarem a agarrar.$cx$, $cx$Para evitar a aquaplanagem, reduz a velocidade com chuva forte e verifica a pressão e o piso dos pneus.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Tiras o pé do acelerador, seguras o volante a direito e não travas a fundo$cx$, true, null),
    (2, $cx$Travas a fundo$cx$, false, $cx$Sem aderência, uma travagem a fundo não faz o carro parar e pode fazê-lo despistar-se. Tiras o pé do acelerador e deixas o carro abrandar.$cx$),
    (3, $cx$Viras o volante com força para sair da poça$cx$, false, $cx$Um golpe de volante sem aderência não muda a trajetória e, quando os pneus voltarem a agarrar, o carro pode sair na direção para onde as rodas apontam.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, prompt, estado)
select v.id, 'fotografia', $cx$estrada com poças largas, vista do lugar do condutor$cx$, 'rascunho' from v;

-- 9.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.1$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tens carta há mais de 3 anos e conduzes um ligeiro de passageiros. A partir de que taxa de álcool no sangue estás proibido de conduzir?$cx$, $cx$Art. 81.º$cx$, $cx$Considera-se sob a influência de álcool o condutor com taxa igual ou superior a 0,5 g/l. Para quem está em regime probatório ou é condutor profissional, o limite é 0,2 g/l.$cx$, $cx$O teste no ar expirado mede miligramas por litro; a lei converte-os: 1 mg/l de ar expirado equivale a 2,3 g/l de sangue.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$0,5 g/l$cx$, true, null),
    (2, $cx$0,8 g/l$cx$, false, $cx$0,8 g/l é o limite a partir do qual a infração passa a muito grave. A proibição começa antes, nos 0,5 g/l.$cx$),
    (3, $cx$1,2 g/l$cx$, false, $cx$1,2 g/l é o limite a partir do qual conduzir passa a ser crime. A proibição começa muito antes, nos 0,5 g/l.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.2$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tens carta há um ano. A partir de que taxa de álcool no sangue estás proibido de conduzir?$cx$, $cx$Art. 81.º$cx$, $cx$Nos primeiros 3 anos de carta (regime probatório), o limite é 0,2 g/l, mais baixo do que o geral. O mesmo limite vale para condutores profissionais, como os de táxi, de pesados ou de veículos de socorro.$cx$, $cx$0,2 g/l atinge-se com muito pouco álcool. Em regime probatório, a forma segura é não beber nada antes de conduzir.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$0,2 g/l$cx$, true, null),
    (2, $cx$0,5 g/l$cx$, false, $cx$0,5 g/l é o limite geral. Em regime probatório, o limite é mais baixo: 0,2 g/l.$cx$),
    (3, $cx$0,8 g/l$cx$, false, $cx$0,8 g/l está muito acima do limite. Em regime probatório, a proibição começa nos 0,2 g/l.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.3$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$A partir de que taxa de álcool no sangue conduzir passa a ser crime?$cx$, $cx$Código Penal, art. 292.º$cx$, $cx$Com taxa igual ou superior a 1,2 g/l, a condução é crime, punido com prisão até 1 ano ou multa, além da proibição de conduzir. A partir de 0,5 g/l e abaixo de 1,2 g/l, é contraordenação grave ou muito grave.$cx$, $cx$Na carta por pontos, a contraordenação grave tira 3 pontos, a muito grave tira 5 e o crime tira 6.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$1,2 g/l$cx$, true, null),
    (2, $cx$0,8 g/l$cx$, false, $cx$Entre 0,8 e 1,2 g/l é contraordenação muito grave, não crime. O crime começa nos 1,2 g/l.$cx$),
    (3, $cx$0,5 g/l$cx$, false, $cx$Entre 0,5 e 0,8 g/l é contraordenação grave, não crime. O crime começa nos 1,2 g/l.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.4$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Bebeste álcool num jantar. O que faz baixar a taxa de álcool no sangue?$cx$, $cx$Boa prática$cx$, $cx$O organismo elimina o álcool a um ritmo que não se consegue acelerar. Café, duche ou comida não baixam a taxa: no máximo, disfarçam o cansaço.$cx$, $cx$Se beberes muito à noite, podes ainda estar acima do limite na manhã seguinte. Conta com isso antes de conduzir.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Só o tempo$cx$, true, null),
    (2, $cx$Um café forte$cx$, false, $cx$O café pode fazer-te sentir mais desperto, mas não baixa a taxa de álcool nem torna as reações mais rápidas.$cx$),
    (3, $cx$Um duche frio$cx$, false, $cx$O duche frio não acelera a eliminação do álcool. A taxa só desce com o tempo.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.5$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Bebeste, mas estás abaixo do limite legal. O que acontece à tua condução?$cx$, $cx$Boa prática$cx$, $cx$Mesmo em pequenas quantidades, o álcool aumenta o tempo de reação, reduz o campo visual e dá uma falsa confiança. O limite legal não é um limite seguro.$cx$, $cx$A forma mais segura é combinar antes de sair quem conduz e não bebe, ou outro meio de transporte.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O tempo de reação aumenta e o risco parece menor do que é$cx$, true, null),
    (2, $cx$A concentração melhora$cx$, false, $cx$O álcool não melhora a concentração. Pode dar uma sensação de descontração, mas torna as reações mais lentas.$cx$),
    (3, $cx$Nada: abaixo do limite, o álcool não tem efeito$cx$, false, $cx$O efeito começa antes do limite legal: abaixo dele, já há reações mais lentas e mais confiança do que devia.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.6
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.6$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um agente da autoridade pede-te para fazeres o teste do álcool e tu recusas. O que acontece?$cx$, $cx$Art. 152.º (número a confirmar)$cx$, $cx$O condutor é obrigado a fazer os testes de deteção de álcool e de substâncias psicotrópicas. Recusar é crime de desobediência.$cx$, $cx$Se não concordares com o resultado do primeiro teste, podes pedir uma contraprova, mas não podes recusar o teste.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Cometes um crime de desobediência$cx$, true, null),
    (2, $cx$Nada, se não houver acidente$cx$, false, $cx$O teste pode ser pedido em qualquer fiscalização, haja ou não acidente. Recusar é crime.$cx$),
    (3, $cx$Pagas uma coima leve$cx$, false, $cx$A recusa não é uma simples coima: é crime de desobediência.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.7
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.7$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Podes conduzir sob a influência de drogas (substâncias psicotrópicas)?$cx$, $cx$Art. 81.º; Código Penal, art. 292.º$cx$, $cx$É proibido conduzir sob a influência de substâncias psicotrópicas, e pode ser crime, tal como o álcool a partir de 1,2 g/l.$cx$, $cx$Os efeitos de algumas drogas duram muitas horas depois do consumo, mesmo quando a pessoa já se sente bem.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido$cx$, true, null),
    (2, $cx$Sim, se for pouca quantidade$cx$, false, $cx$Não há quantidade permitida: conduzir sob a influência de drogas é proibido.$cx$),
    (3, $cx$Sim, se não tiveres bebido álcool$cx$, false, $cx$A proibição das drogas não depende do álcool. Juntar os dois agrava ainda mais os efeitos.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.8
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.8$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tomaste um medicamento que pode provocar sonolência. O que fazes?$cx$, $cx$Boa prática$cx$, $cx$Alguns medicamentos reduzem a atenção e os reflexos. O folheto informativo diz se afetam a capacidade de conduzir; em caso de dúvida, pergunta ao médico ou ao farmacêutico.$cx$, $cx$Antialérgicos, calmantes, relaxantes musculares e alguns xaropes para a tosse são exemplos de medicamentos que podem dar sonolência.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Lês o folheto e, se avisar que afeta a condução, não conduzes$cx$, true, null),
    (2, $cx$Conduzes, porque foi receitado pelo médico$cx$, false, $cx$Ser receitado não quer dizer que seja seguro conduzir. Lê o folheto ou pergunta ao médico.$cx$),
    (3, $cx$Bebes um café e conduzes$cx$, false, $cx$O café não anula o efeito do medicamento. Se o folheto avisar, não conduzes.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.9
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.9$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tomaste um medicamento que dá sonolência e bebeste um copo de vinho. O que acontece?$cx$, $cx$Boa prática$cx$, $cx$O álcool e muitos medicamentos reforçam-se: juntos, a sonolência e a lentidão das reações são maiores do que com cada um sozinho.$cx$, $cx$O folheto do medicamento costuma dizer se não se deve beber álcool durante o tratamento. Lê-o antes de conduzir.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Os efeitos podem somar-se e ficar mais fortes$cx$, true, null),
    (2, $cx$O álcool anula o efeito do medicamento$cx$, false, $cx$O álcool não anula o medicamento. Pelo contrário, pode aumentar os efeitos dele.$cx$),
    (3, $cx$Nada, se estiveres abaixo de 0,5 g/l$cx$, false, $cx$Mesmo abaixo do limite legal, o álcool somado ao medicamento pode tornar a condução perigosa.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 9.10
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$9.10$cx$, (select id from levels where school_id is null and ordem = 9 limit 1), $cx$O condutor$cx$, 'conhecimento', null, $cx$II$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual destes é um sinal de que estás cansado ao volante?$cx$, $cx$Boa prática$cx$, $cx$Bocejos repetidos, olhos pesados, falhas de atenção e dificuldade em manter a trajetória são sinais de fadiga. Quando aparecem, é preciso parar.$cx$, $cx$Se não te lembras dos últimos quilómetros que fizeste, a atenção já falhou: para logo que possas.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Bocejar, pestanejar muito e ter dificuldade em manter a trajetória$cx$, true, null),
    (2, $cx$Ter vontade de ouvir música$cx$, false, $cx$Querer ouvir música não indica cansaço. Os sinais são bocejos, olhos pesados e dificuldade em manter a trajetória.$cx$),
    (3, $cx$Ter fome$cx$, false, $cx$A fome não é um sinal de fadiga. Os sinais são bocejos, olhos pesados e dificuldade em manter a trajetória.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

