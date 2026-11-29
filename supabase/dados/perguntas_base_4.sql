-- CartaX · conteúdo base: 200 perguntas do Banco de Perguntas, em revisão.
-- Gerado por supabase/dados/gerar_perguntas.js a partir de cenas/*.js. Não editar à mão.
-- Correr no SQL Editor depois das migrações 0001 a 0003. Pode correr-se de novo sem duplicar.
-- Parte 4 de 4: perguntas 14.11 a 16.20.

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

-- 14.11
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.11$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Além da coima, que sanção pode ter uma contraordenação grave ou muito grave?$cx$, $cx$Código da Estrada, art. 138.º, n.º 1, e art. 147.º$cx$, $cx$As contraordenações graves e muito graves são sancionadas com coima e com a sanção acessória de inibição de conduzir, com durações diferentes conforme a gravidade.$cx$, $cx$Em regra, a inibição vai de 1 mês a 1 ano nas contraordenações graves e de 2 meses a 2 anos nas muito graves.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A inibição de conduzir durante algum tempo$cx$, true, null),
    (2, $cx$Pena de prisão$cx$, false, $cx$A prisão é uma pena dos crimes, não das contraordenações.$cx$),
    (3, $cx$A perda definitiva do automóvel$cx$, false, $cx$A perda definitiva do automóvel não é a sanção acessória das contraordenações graves e muito graves: a sanção é a inibição de conduzir.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.12
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.12$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Tiveste um pequeno acidente, sem feridos. O que és obrigado a fazer?$cx$, $cx$Código da Estrada, art. 89.º, n.º 1$cx$, $cx$O condutor que tenha um acidente deve fornecer aos outros intervenientes a sua identificação e, quando lhe for pedido, mostrar os documentos. Se houver mortos ou feridos, tem também de esperar no local pela autoridade.$cx$, $cx$A declaração amigável de acidente automóvel, preenchida e assinada pelos dois condutores, ajuda a tratar o acidente com o seguro.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Dar a tua identificação aos outros intervenientes e mostrar os documentos, se te pedirem$cx$, true, null),
    (2, $cx$Ir embora, se o teu carro ainda andar$cx$, false, $cx$Sair do local sem te identificares é proibido, mesmo que o carro ande.$cx$),
    (3, $cx$Esperar sempre pela polícia, mesmo sem feridos$cx$, false, $cx$Sem feridos, não és obrigado a esperar pela autoridade: basta identificares-te e trocares os dados.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.13
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.13$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Houve um acidente com feridos em que estiveste envolvido. O que tens de fazer, além de pedir socorro?$cx$, $cx$Código da Estrada, art. 89.º, n.º 2$cx$, $cx$Se do acidente resultarem mortos ou feridos, o condutor deve aguardar no local a chegada de um agente de autoridade.$cx$, $cx$Enquanto esperas, sinaliza o local com os quatro piscas, o colete e o triângulo, e liga 112.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Esperar no local pela chegada da autoridade$cx$, true, null),
    (2, $cx$Tirar os carros e seguir viagem$cx$, false, $cx$Com feridos, não podes seguir viagem: tens de esperar pela autoridade no local.$cx$),
    (3, $cx$Ir à esquadra mais próxima fazer a participação$cx$, false, $cx$Com feridos, tens de esperar no local; a autoridade vem ao acidente.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.14
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.14$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Que seguro é obrigatório para um automóvel circular na via pública?$cx$, $cx$Decreto-Lei n.º 291/2007, art. 4.º$cx$, $cx$Quem puder ser civilmente responsável pelos danos causados por um veículo a motor tem de ter um seguro de responsabilidade civil que cubra essa responsabilidade. É o seguro obrigatório.$cx$, $cx$O seguro obrigatório paga os danos que causas aos outros; os danos no teu próprio carro só ficam cobertos se tiveres coberturas extra.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O seguro de responsabilidade civil$cx$, true, null),
    (2, $cx$O seguro contra todos os riscos$cx$, false, $cx$O seguro contra todos os riscos é facultativo. O obrigatório é o de responsabilidade civil.$cx$),
    (3, $cx$Nenhum, se o carro andar pouco$cx$, false, $cx$O seguro é obrigatório para qualquer veículo a motor que circule, independentemente dos quilómetros que faça.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.15
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.15$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Chegas a um acidente e há um ferido inconsciente que respira, na berma, longe do trânsito. O que fazes?$cx$, $cx$Código Penal, art. 200.º (omissão de auxílio); boa prática de socorro$cx$, $cx$Quem presencia um acidente com feridos deve prestar o auxílio que estiver ao seu alcance. O mais útil é proteger o local, ligar para o 112 e não mexer no ferido, a não ser que corra perigo imediato. Não prestar auxílio a quem precisa pode ser crime de omissão de auxílio.$cx$, $cx$Ao ligar 112, diz onde estás, quantos feridos há e em que estado, e segue as instruções do operador.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sinalizas o local, ligas 112 e não o mexes, salvo se houver perigo imediato$cx$, true, null),
    (2, $cx$Levas o ferido no teu carro ao hospital$cx$, false, $cx$Transportar um ferido sem os cuidados certos pode agravar lesões, por exemplo na coluna. Liga 112 e espera pela ajuda.$cx$),
    (3, $cx$Dás-lhe água para recuperar os sentidos$cx$, false, $cx$Um ferido inconsciente pode engasgar-se: nunca lhe dês de beber.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.16
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.16$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quando tem de ir à primeira inspeção periódica um automóvel ligeiro de passageiros?$cx$, $cx$Regime das inspeções periódicas de veículos (IMT), artigo a confirmar$cx$, $cx$Os automóveis ligeiros de passageiros fazem a primeira inspeção periódica 4 anos após a primeira matrícula. Depois, fazem-na de 2 em 2 anos até aos 8 anos e, a partir daí, todos os anos.$cx$, $cx$Circular com a inspeção em atraso dá coima e o carro pode não estar seguro. A data da próxima inspeção vem na ficha da inspeção anterior.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$4 anos depois da primeira matrícula; depois, de 2 em 2 anos até aos 8 anos e, a seguir, todos os anos$cx$, true, null),
    (2, $cx$2 anos depois da primeira matrícula e, depois, todos os anos$cx$, false, $cx$A primeira inspeção de um ligeiro de passageiros é aos 4 anos, não aos 2.$cx$),
    (3, $cx$5 anos depois da primeira matrícula e, depois, de 5 em 5 anos$cx$, false, $cx$Depois da primeira inspeção, a periodicidade é de 2 anos até aos 8 e anual a partir daí.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.17
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.17$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual é a profundidade mínima legal do piso dos pneus de um automóvel ligeiro?$cx$, $cx$Decreto Regulamentar n.º 7/98, art. 6.º$cx$, $cx$Os pneus dos automóveis ligeiros e dos reboques até 3500 kg devem ter, pelo menos, 1,6 mm de profundidade nos relevos principais do piso.$cx$, $cx$Os indicadores de desgaste são pequenos relevos dentro dos sulcos: quando o piso fica ao nível deles, está no limite legal e é hora de trocar os pneus.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$1,6 mm$cx$, true, null),
    (2, $cx$3 mm$cx$, false, $cx$3 mm é um valor recomendado para trocar os pneus com margem, sobretudo para a chuva, mas o mínimo legal é 1,6 mm.$cx$),
    (3, $cx$0,5 mm$cx$, false, $cx$0,5 mm está muito abaixo do mínimo legal de 1,6 mm: o pneu já quase não escoa água.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.18
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.18$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quando e como deves verificar a pressão dos pneus?$cx$, $cx$Boa prática$cx$, $cx$A pressão dos pneus deve ser verificada com regularidade e com os pneus frios, usando os valores indicados pelo fabricante do veículo. Pneus com pressão errada gastam-se mais, aumentam o consumo e pioram a travagem e a estabilidade.$cx$, $cx$Os valores de pressão costumam estar numa etiqueta na porta do condutor ou na tampa do depósito.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Regularmente, com os pneus frios, seguindo os valores indicados pelo fabricante$cx$, true, null),
    (2, $cx$Logo a seguir a uma viagem longa, com os pneus quentes$cx$, false, $cx$Com os pneus quentes, a pressão sobe e a medição engana. Mede com os pneus frios.$cx$),
    (3, $cx$Só quando o carro vai à inspeção$cx$, false, $cx$A inspeção é de 2 em 2 anos ou anual: é pouco. A pressão deve ser verificada com regularidade, por exemplo uma vez por mês.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.19
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.19$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual destas práticas reduz o consumo de combustível e a poluição?$cx$, $cx$Boa prática (condução ecológica)$cx$, $cx$Conduzir com antecipação, aproveitando o travão-motor e evitando acelerações e travagens bruscas, reduz o consumo, as emissões e o desgaste do carro.$cx$, $cx$Ao ver um semáforo vermelho ao longe, levanta o pé do acelerador mais cedo em vez de chegares depressa e travares.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Antecipar as travagens, usar o travão-motor e manter uma velocidade constante$cx$, true, null),
    (2, $cx$Acelerar a fundo e travar só no último momento$cx$, false, $cx$Acelerar a fundo e travar tarde é o que mais aumenta o consumo e o desgaste dos travões.$cx$),
    (3, $cx$Descer em ponto morto para poupar combustível$cx$, false, $cx$Em ponto morto perdes o travão-motor e o controlo do carro nas descidas. Engrenado, os motores modernos quase não gastam combustível a descer.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.20
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.20$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Acende-se no painel a luz vermelha da pressão do óleo do motor. O que fazes?$cx$, $cx$Boa prática$cx$, $cx$As luzes de aviso vermelhas indicam um problema sério. Com pouca pressão de óleo, o motor pode avariar gravemente em pouco tempo: é preciso parar em segurança e desligá-lo.$cx$, $cx$No manual do carro há o significado de cada luz do painel. Em geral, vermelho quer dizer parar e amarelo quer dizer verificar em breve.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras logo que possível, em local seguro, e desligas o motor$cx$, true, null),
    (2, $cx$Continuas e resolves na próxima revisão$cx$, false, $cx$Continuar a andar com a luz do óleo acesa pode estragar o motor.$cx$),
    (3, $cx$Aceleras para fazer subir a pressão$cx$, false, $cx$Acelerar só aumenta o esforço do motor sem lubrificação suficiente.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.1$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quais são os três elementos do sistema rodoviário?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$O sistema rodoviário junta três elementos que se influenciam: o ser humano (condutor e outros utentes), o veículo e a via com o seu ambiente, como o tempo, a luz e o trânsito. Um acidente resulta quase sempre de uma falha na relação entre eles.$cx$, $cx$À noite, com chuva, numa estrada mal iluminada, mudam o ambiente e a via: o condutor tem de compensar com menos velocidade e mais atenção.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O condutor, o veículo e a via com o seu ambiente$cx$, true, null),
    (2, $cx$O condutor, a polícia e o Código da Estrada$cx$, false, $cx$A polícia e o Código regulam o sistema, mas os seus elementos são o ser humano, o veículo e a via com o seu ambiente.$cx$),
    (3, $cx$O automóvel, o combustível e a estrada$cx$, false, $cx$O combustível não é um elemento do sistema. Os elementos são o ser humano, o veículo e a via com o seu ambiente.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.2$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual é o fator presente na grande maioria dos acidentes rodoviários?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$Os estudos de segurança rodoviária mostram que o fator humano está presente na grande maioria dos acidentes. O estado do veículo e o tempo também contam, mas com menos frequência.$cx$, $cx$Olhar para o telemóvel durante 2 segundos a 50 km/h é percorrer quase 28 m sem ver a estrada.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O comportamento humano: distração, velocidade, álcool, cansaço$cx$, true, null),
    (2, $cx$O mau estado dos veículos$cx$, false, $cx$As avarias causam alguns acidentes, mas muito menos do que os erros e os comportamentos dos condutores.$cx$),
    (3, $cx$O mau tempo$cx$, false, $cx$O mau tempo aumenta o risco, mas o que costuma falhar é a adaptação do condutor a ele, por exemplo na velocidade.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.3$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Por que ordem acontece a resposta do condutor a um perigo?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$A resposta a um perigo tem três fases: perceção (ver e perceber o perigo), decisão (escolher a manobra) e ação (travar, desviar, abrandar). Um atraso em qualquer fase atrasa toda a resposta.$cx$, $cx$Olhar para longe e à volta ajuda a ver os perigos mais cedo e ganha tempo para decidir com calma.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Ver o perigo, decidir o que fazer e agir$cx$, true, null),
    (2, $cx$Agir, ver o perigo e decidir$cx$, false, $cx$Sem ver o perigo, não há em que agir: primeiro vem a perceção, depois a decisão e só então a ação.$cx$),
    (3, $cx$Decidir, agir e só depois ver o perigo$cx$, false, $cx$A decisão depende do que se viu: primeiro vês, depois decides e só então ages.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.4$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O que é o tempo de reação?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$O tempo de reação é o tempo que passa entre o condutor ver um perigo e começar a agir. Num condutor atento, anda à volta de 1 segundo; durante esse tempo, o carro continua à mesma velocidade.$cx$, $cx$Com o pé já perto do travão, por exemplo à aproximação de uma passadeira, reduzes o tempo de reação.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O tempo entre ver um perigo e começar a agir, por exemplo a travar$cx$, true, null),
    (2, $cx$O tempo que o carro demora a parar depois de travares$cx$, false, $cx$O tempo que o carro demora a parar depois de travares corresponde à travagem. O tempo de reação é antes disso.$cx$),
    (3, $cx$O tempo que demoras a fazer uma ultrapassagem$cx$, false, $cx$O tempo de reação não tem a ver com a ultrapassagem: é o tempo entre ver o perigo e começar a agir.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.5$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual destes fatores aumenta o tempo de reação?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$O tempo de reação aumenta com o cansaço, o sono, o álcool, as drogas e alguns medicamentos, e com as distrações, como o telemóvel. Quanto maior o tempo de reação, maior a distância percorrida antes de travar.$cx$, $cx$Uma conversa intensa ao telemóvel, mesmo em alta voz, pode atrasar a reação como se estivesses cansado.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O cansaço, o álcool e a distração$cx$, true, null),
    (2, $cx$Ter as duas mãos no volante$cx$, false, $cx$As duas mãos no volante ajudam a reagir melhor, não aumentam o tempo de reação.$cx$),
    (3, $cx$Conduzir com boa visibilidade$cx$, false, $cx$A boa visibilidade ajuda a ver o perigo mais cedo, não atrasa a reação.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.6
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.6$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Circulas a 50 km/h e tens um tempo de reação de 1 segundo. Que distância percorres antes de começares a travar?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$A distância de reação é a que percorres durante o tempo de reação. A 50 km/h, o carro anda cerca de 14 m por segundo; com 1 segundo de reação, percorres cerca de 14 m antes de travar.$cx$, $cx$Uma conta rápida: divide a velocidade em km/h por 3,6 para teres os metros por segundo. A 90 km/h, são 25 m por segundo.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Cerca de 14 m$cx$, true, null),
    (2, $cx$Cerca de 5 m$cx$, false, $cx$5 m é muito pouco: a 50 km/h percorres quase 14 m por segundo.$cx$),
    (3, $cx$Nenhuma: o carro começa logo a parar$cx$, false, $cx$Durante o tempo de reação ainda não travaste: o carro segue à mesma velocidade.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.7
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.7$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O que é a distância de paragem?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$A distância de paragem é tudo o que o carro percorre desde que o condutor vê o perigo até parar: a distância de reação, enquanto ainda não trava, mais a distância de travagem.$cx$, $cx$A 50 km/h, em piso seco, a distância de paragem de um ligeiro anda à volta de 25 a 30 m; com piso molhado, é bem maior.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A distância de reação somada à distância de travagem$cx$, true, null),
    (2, $cx$Só a distância que o carro percorre a travar$cx$, false, $cx$A distância de travagem é só uma parte: antes dela, ainda percorres a distância de reação.$cx$),
    (3, $cx$A distância ao carro da frente$cx$, false, $cx$A distância ao carro da frente é a distância de segurança, que deve ser suficiente para conseguires parar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.8
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.8$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Se duplicares a velocidade, o que acontece à distância de travagem?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$A distância de travagem cresce com o quadrado da velocidade: ao duplicar a velocidade, fica cerca de quatro vezes maior.$cx$, $cx$Se a 50 km/h precisas de cerca de 15 m para travar, a 100 km/h precisas de cerca de 60 m, nas mesmas condições.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Fica cerca de quatro vezes maior$cx$, true, null),
    (2, $cx$Duplica$cx$, false, $cx$A travagem não cresce na mesma proporção da velocidade: cresce com o seu quadrado. A dobrar a velocidade, quadruplica.$cx$),
    (3, $cx$Mantém-se igual$cx$, false, $cx$Quanto mais depressa vais, mais distância precisas para travar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.9
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.9$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O teu carro tem ABS. Numa travagem de emergência, o que fazes?$cx$, $cx$Boa prática$cx$, $cx$O ABS impede que as rodas bloqueiem, o que permite continuar a dirigir o carro enquanto se trava. Numa emergência, trava-se a fundo e mantém-se o pedal pressionado; a vibração no pedal é normal.$cx$, $cx$O ABS não faz milagres: em piso molhado ou com gravilha, a distância de travagem continua a ser maior.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Travas a fundo, manténs o pedal pressionado e podes desviar com o volante$cx$, true, null),
    (2, $cx$Carregas e largas o pedal várias vezes seguidas$cx$, false, $cx$Carregar e largar o pedal era a técnica para carros sem ABS. Com ABS, isso só aumenta a distância de travagem.$cx$),
    (3, $cx$Travas devagar para o ABS não atuar$cx$, false, $cx$Numa emergência, travar devagar aumenta a distância de paragem. O ABS existe para atuar nessas travagens.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.10
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.10$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O que é conduzir com antecipação?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$Antecipar é procurar a informação cedo, olhando para longe, para os lados e pelos espelhos, para prever o que os outros podem fazer e ter tempo de reagir com calma.$cx$, $cx$Uma bola a rolar para a estrada pode significar uma criança a correr atrás dela: abranda antes de a ver.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Olhar para longe e à volta, prever o que pode acontecer e preparar-te a tempo$cx$, true, null),
    (2, $cx$Arrancar antes dos outros quando o semáforo abre$cx$, false, $cx$Arrancar à pressa não é antecipar: é correr riscos, por exemplo com quem ainda está a passar o cruzamento.$cx$),
    (3, $cx$Olhar só para o carro da frente$cx$, false, $cx$Olhar só para o carro da frente deixa-te sem informação sobre o que acontece mais à frente e dos lados.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.11
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.11$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Segundo o Código da Estrada, quem são os utilizadores vulneráveis?$cx$, $cx$Código da Estrada, art. 1.º, alínea q)$cx$, $cx$O Código da Estrada considera utilizadores vulneráveis os peões e os condutores de velocípedes, em particular as crianças, os idosos, as grávidas e as pessoas com mobilidade reduzida ou com deficiência.$cx$, $cx$Perto de escolas, parques e lares, conta com peões que demoram mais a atravessar ou que podem aparecer de repente.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Os peões e os ciclistas, em especial crianças, idosos, grávidas e pessoas com mobilidade reduzida ou deficiência$cx$, true, null),
    (2, $cx$Os condutores com menos de 3 anos de carta$cx$, false, $cx$Os condutores em regime probatório têm regras próprias, mas não são os utilizadores vulneráveis definidos na lei.$cx$),
    (3, $cx$Os condutores de veículos pesados$cx$, false, $cx$Os condutores de pesados estão protegidos pela carroçaria. Os vulneráveis são os peões e os ciclistas.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.12
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.12$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Num choque a 100 km/h, em comparação com um choque a 50 km/h, a energia do impacto é:$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$A energia de um veículo em movimento cresce com o quadrado da velocidade. A dobrar a velocidade, a energia libertada num choque fica cerca de quatro vezes maior, e as lesões são muito mais graves.$cx$, $cx$Para um peão, ser atingido a 50 km/h é muito mais grave do que a 30 km/h: por isso há zonas de velocidade reduzida perto de escolas.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Cerca de quatro vezes maior$cx$, true, null),
    (2, $cx$Duas vezes maior$cx$, false, $cx$A energia não cresce na mesma proporção da velocidade: cresce com o seu quadrado. A dobrar a velocidade, quadruplica.$cx$),
    (3, $cx$A mesma$cx$, false, $cx$Mais velocidade significa sempre mais energia no choque.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.13
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.13$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual destas situações aumenta a distância de travagem?$cx$, $cx$Princípios gerais (programa da prova teórica, unidade I)$cx$, $cx$A distância de travagem aumenta com a velocidade, com o piso molhado, sujo ou com gelo, com pneus gastos ou com pressão errada, com travões em mau estado e com o veículo muito carregado.$cx$, $cx$Com o piso molhado, a distância de travagem pode chegar a ser o dobro da que precisas com o piso seco.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Piso molhado e pneus gastos$cx$, true, null),
    (2, $cx$Pneus novos com a pressão certa$cx$, false, $cx$Pneus novos com a pressão certa ajudam a travar em menos espaço.$cx$),
    (3, $cx$Piso seco e limpo$cx$, false, $cx$O piso seco e limpo é o que dá mais aderência e menor distância de travagem.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.14
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.14$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-a$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quando deves olhar pelos espelhos retrovisores?$cx$, $cx$Código da Estrada, art. 35.º, n.º 1, e art. 24.º, n.º 2$cx$, $cx$Antes de ultrapassar, mudar de direção ou de via de trânsito, o condutor tem de se certificar de que a manobra não causa perigo ou embaraço. Também não pode abrandar de forma súbita sem antes confirmar que isso não põe em perigo quem vem atrás. Por isso olha-se pelos espelhos com frequência.$cx$, $cx$Antes de travar a fundo por um semáforo amarelo, um olhar pelo espelho diz-te se quem vem atrás está demasiado perto.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Com frequência e sempre antes de abrandar, parar, mudar de direção ou de via$cx$, true, null),
    (2, $cx$Só quando vais ultrapassar$cx$, false, $cx$Os espelhos não são só para ultrapassar: antes de abrandar, parar ou virar, também tens de saber quem vem atrás.$cx$),
    (3, $cx$Só quando alguém buzina atrás de ti$cx$, false, $cx$Se só olhares quando alguém buzina, já é tarde: olha com frequência.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.15
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.15$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Chegas a uma passagem de nível e as barreiras começam a descer. O que fazes?$cx$, $cx$Código da Estrada, art. 67.º, n.º 2$cx$, $cx$O condutor não pode entrar numa passagem de nível enquanto os meios de proteção, como as barreiras, estiverem atravessados na via ou em movimento, nem quando a sinalização ou os agentes ferroviários o proibirem.$cx$, $cx$Numa passagem de nível sem barreiras nem sinais luminosos, só atravessas depois de te certificares de que não se aproxima nenhum comboio.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras antes da passagem de nível$cx$, true, null),
    (2, $cx$Aceleras para passar antes de fecharem$cx$, false, $cx$Com as barreiras em movimento é proibido entrar: podes ficar preso entre elas com o comboio a chegar.$cx$),
    (3, $cx$Passas devagar, com cuidado$cx$, false, $cx$Devagar ou depressa, com as barreiras a descer não podes entrar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.16
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.16$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$As barreiras da passagem de nível estão abertas, mas logo a seguir o trânsito está parado. O que fazes?$cx$, $cx$Código da Estrada, art. 67.º, n.º 1$cx$, $cx$O condutor só pode começar a atravessar uma passagem de nível, mesmo que a sinalização o permita, depois de se certificar de que o trânsito não o vai obrigar a parar em cima dela.$cx$, $cx$Se o carro ficar imobilizado na passagem de nível, tira-o logo de lá; se não conseguires, tira as pessoas e faz tudo para avisar o comboio do obstáculo.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Esperas antes da passagem de nível até haver espaço do outro lado$cx$, true, null),
    (2, $cx$Avanças e paras em cima da linha$cx$, false, $cx$Parar em cima da linha é muito perigoso: se o comboio chegar, não tens para onde ir.$cx$),
    (3, $cx$Avanças até onde puderes, mesmo que fiques parcialmente na linha$cx$, false, $cx$Ficar parcialmente na linha é igualmente perigoso. Só atravessas quando houver espaço para sair totalmente.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.17
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.17$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Dentro de um túnel, podes parar para ver o telemóvel, sem estares numa fila de trânsito?$cx$, $cx$Código da Estrada, art. 49.º, n.º 1, alínea a), e art. 45.º$cx$, $cx$É proibido parar ou estacionar nos túneis, tal como nas pontes, passagens de nível e passagens inferiores ou superiores. Nos túneis também é proibido inverter o sentido de marcha.$cx$, $cx$Se tiveres uma avaria num túnel, liga os quatro piscas, encosta o mais possível e segue as indicações das saídas de emergência e dos postos SOS.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido parar ou estacionar nos túneis$cx$, true, null),
    (2, $cx$Sim, junto à parede e com os quatro piscas$cx$, false, $cx$Os quatro piscas não tornam a paragem permitida: num túnel é proibido parar.$cx$),
    (3, $cx$Sim, se o túnel tiver duas vias de trânsito$cx$, false, $cx$O número de vias não muda nada: é proibido parar num túnel.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.18
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.18$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Dois ciclistas seguem lado a lado numa estrada larga, com boa visibilidade e pouco trânsito. Estão a cometer uma infração?$cx$, $cx$Código da Estrada, art. 90.º, n.º 2$cx$, $cx$Os velocípedes podem circular paralelamente numa via de trânsito, exceto em vias com reduzida visibilidade ou com intensidade de trânsito, desde que não sejam mais de dois lado a lado e não causem perigo ou embaraço ao trânsito.$cx$, $cx$Para os ultrapassares, espera por um local seguro e deixa pelo menos 1,5 m de distância lateral.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: podem circular a par, no máximo dois, se não causarem perigo nem embaraço$cx$, true, null),
    (2, $cx$Sim: os ciclistas têm de seguir sempre em fila$cx$, false, $cx$Nestas condições a lei permite que circulem a par, no máximo dois.$cx$),
    (3, $cx$Não, e podiam ir três lado a lado$cx$, false, $cx$O máximo permitido são dois ciclistas lado a lado.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 15.19
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.19$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'situacao', 'ilustracao', $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Num cruzamento sem sinais, um ciclista aproxima-se pela tua direita. Quem passa primeiro?$cx$, $cx$Código da Estrada, art. 30.º, n.º 1$cx$, $cx$Num cruzamento sem sinais, o condutor cede a passagem aos veículos que se apresentem pela sua direita. As bicicletas também são veículos, por isso a regra aplica-se a elas da mesma forma.$cx$, $cx$Os ciclistas podem ser difíceis de ver atrás de carros estacionados ou sebes. Abranda à aproximação de cruzamentos sem visibilidade.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O ciclista: vem da tua direita$cx$, true, null),
    (2, $cx$Tu: os automóveis têm prioridade sobre as bicicletas$cx$, false, $cx$Os automóveis não têm prioridade sobre as bicicletas: o ciclista que vem da direita passa primeiro.$cx$),
    (3, $cx$Quem for mais depressa$cx$, false, $cx$A velocidade não dá prioridade: a regra é ceder a passagem a quem vem da direita.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.95,"tu":true},{"id":"ciclista","tipo":"bicicleta","lugar":"este","avanco":0.8}],"elementos_criticos":["cruzamento sem sinais nem semáforos","ciclista a vir da tua direita"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["cruzamento sem sinais nem semáforos","ciclista a vir da tua direita"]$cx$::jsonb, 'em_revisao' from v;

-- 15.20
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$15.20$cx$, (select id from levels where school_id is null and ordem = 15 limit 1), $cx$Princípios gerais$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Estacionaste numa rua. Antes de abrires a porta do lado do trânsito, o que fazes?$cx$, $cx$Código da Estrada, art. 53.º; boa prática$cx$, $cx$Entrar, sair ou abrir as portas só pode fazer-se com o veículo imobilizado e de modo a não causar perigo ou embaraço aos outros. Uma porta aberta sem olhar pode derrubar um ciclista ou um motociclista.$cx$, $cx$Abrir a porta com a mão do lado contrário obriga-te a rodar o corpo e a olhar para trás.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Confirmas pelo espelho e por cima do ombro que não vem ninguém, como um ciclista$cx$, true, null),
    (2, $cx$Abres depressa, para incomodar menos tempo$cx$, false, $cx$Abrir depressa sem olhar é o que causa o perigo: primeiro confirma que não vem ninguém.$cx$),
    (3, $cx$Ligas os quatro piscas e abres logo$cx$, false, $cx$Os quatro piscas não substituem o olhar: confirma pelo espelho e por cima do ombro.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.1$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vais virar à direita para uma rua. Há peões a atravessar essa rua, num sítio sem passadeira. O que fazes?$cx$, $cx$Código da Estrada, art. 103.º, n.º 3$cx$, $cx$Ao mudar de direção, mesmo que não haja passagem assinalada, o condutor tem de reduzir a velocidade e, se necessário, parar para deixar passar os peões ou ciclistas que estejam a atravessar a faixa de rodagem da via em que vai entrar.$cx$, $cx$Ao virar à direita ou à esquerda numa esquina, olha para o passeio e para a rua onde vais entrar antes de começares a curva.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Abrandas e, se necessário, paras para os deixar passar$cx$, true, null),
    (2, $cx$Segues: fora da passadeira, a prioridade é tua$cx$, false, $cx$Ao virar, a lei protege os peões que já estão a atravessar a rua onde vais entrar, mesmo sem passadeira.$cx$),
    (3, $cx$Buzinas para saírem da frente$cx$, false, $cx$Buzinar não te dá prioridade e pode assustar os peões. Abrandas e esperas que passem.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.2$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O semáforo passa a verde para ti, mas um idoso ainda está a acabar de atravessar a passadeira à tua frente. O que fazes?$cx$, $cx$Código da Estrada, art. 103.º, n.º 1$cx$, $cx$Numa passadeira regulada por semáforos, o condutor, mesmo que a sinalização lhe permita avançar, tem de deixar passar os peões e os ciclistas que já tenham iniciado a travessia.$cx$, $cx$Pessoas idosas, com crianças ou com mobilidade reduzida podem demorar mais do que o tempo do semáforo. Dá-lhes esse tempo.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Esperas que ele acabe de atravessar$cx$, true, null),
    (2, $cx$Avanças: o verde é teu$cx$, false, $cx$O verde permite-te avançar, mas não sobre quem já está a atravessar. Esperas que termine.$cx$),
    (3, $cx$Avanças devagar, a contorná-lo$cx$, false, $cx$Contornar um peão na passadeira é perigoso e proibido: esperas que acabe de atravessar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.3$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Dentro de uma localidade, um autocarro parado numa paragem liga o pisca para voltar a entrar no trânsito. O que fazes?$cx$, $cx$Código da Estrada, art. 20.º, n.º 1$cx$, $cx$Dentro das localidades, os condutores devem abrandar e, se necessário, parar para permitir que os veículos de transporte coletivo de passageiros retomem a marcha à saída das paragens.$cx$, $cx$Ao passares por um autocarro parado, conta com peões que podem atravessar à frente dele, escondidos pelo autocarro.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Abrandas e, se necessário, paras para o deixar sair$cx$, true, null),
    (2, $cx$Aceleras para passar antes dele$cx$, false, $cx$Acelerar para passar à frente do autocarro é perigoso e contraria a lei, que manda facilitar a saída.$cx$),
    (3, $cx$Buzinas para ele esperar$cx$, false, $cx$Buzinar não muda a regra: dentro das localidades, facilitas a saída do autocarro.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.4$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Aproximas-te de uma escola sinalizada, à hora de saída das aulas. O que fazes?$cx$, $cx$Código da Estrada, art. 25.º, n.º 1, alíneas b) e e)$cx$, $cx$A lei manda moderar especialmente a velocidade à aproximação de escolas sinalizadas e de utilizadores vulneráveis. As crianças são pequenas, difíceis de ver e podem correr para a estrada sem olhar.$cx$, $cx$A 30 km/h, a distância de paragem é cerca de metade da que precisas a 50 km/h. Junto a escolas, isso pode ser a diferença entre parar a tempo ou não.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Moderas a velocidade e contas com crianças a atravessar de repente$cx$, true, null),
    (2, $cx$Manténs a velocidade, se estiver dentro do limite$cx$, false, $cx$Estar dentro do limite não chega: junto a escolas a lei manda moderar especialmente a velocidade.$cx$),
    (3, $cx$Buzinas para as crianças se afastarem da estrada$cx$, false, $cx$A buzina não serve para isso e pode assustar as crianças. Abranda e prepara-te para parar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.5$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um camião à tua frente liga o pisca da direita para virar. Há espaço entre ele e o passeio. O que fazes?$cx$, $cx$Boa prática$cx$, $cx$Os veículos pesados precisam de muito espaço para virar e o condutor tem zonas que não vê, os ângulos mortos, sobretudo do lado direito. Quem fica ao lado ou passa pela direita pode ser apanhado na curva.$cx$, $cx$Regra prática: se não vês os espelhos do camião, o condutor também não te vê a ti.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Ficas atrás dele, a uma distância segura, até completar a manobra$cx$, true, null),
    (2, $cx$Passas pela direita dele antes de ele virar$cx$, false, $cx$Passar pela direita de um pesado que vai virar é muito perigoso: ele pode não te ver e fechar-te contra o passeio.$cx$),
    (3, $cx$Colocas-te ao lado direito dele, para virares ao mesmo tempo$cx$, false, $cx$Ao lado direito de um pesado estás no ângulo morto dele. Fica atrás até ele completar a manobra.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.6
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.6$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Antes de mudares de via de trânsito, já olhaste pelos espelhos. O que falta fazer?$cx$, $cx$Código da Estrada, art. 35.º, n.º 1; boa prática$cx$, $cx$Os espelhos deixam zonas sem cobertura, os ângulos mortos, onde pode estar um motociclo ou uma bicicleta. Antes de mudar de via, tens de te certificar de que a manobra não causa perigo, e um olhar rápido por cima do ombro confirma essa zona.$cx$, $cx$As motas são estreitas e aproximam-se depressa: um segundo para olhar por cima do ombro pode evitar um choque.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Olhar rapidamente por cima do ombro, para o ângulo morto$cx$, true, null),
    (2, $cx$Nada: os espelhos mostram tudo$cx$, false, $cx$Os espelhos não mostram tudo: há zonas laterais que só vês rodando a cabeça.$cx$),
    (3, $cx$Mudar de via devagar, para dar tempo aos outros$cx$, false, $cx$Mudar devagar não resolve: se uma mota estiver no ângulo morto, vais na mesma contra ela.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.7
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.7$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa estrada rural, um rebanho de ovelhas atravessa a estrada à tua frente. O que fazes?$cx$, $cx$Código da Estrada, art. 25.º, n.º 1, alínea f)$cx$, $cx$A lei manda moderar especialmente a velocidade à aproximação de agrupamentos de pessoas ou animais. Os animais reagem de forma imprevisível, e a buzina pode assustá-los.$cx$, $cx$Em zonas rurais, um sinal de perigo com uma vaca ou um animal selvagem avisa que podem aparecer animais na estrada.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Abrandas, paras se necessário e esperas que passe, sem buzinar$cx$, true, null),
    (2, $cx$Buzinas para os animais se afastarem$cx$, false, $cx$A buzina pode assustar os animais e fazê-los correr em qualquer direção, incluindo para o carro.$cx$),
    (3, $cx$Passas devagar pelo meio do rebanho$cx$, false, $cx$Entrar pelo rebanho pode ferir os animais e o pastor. Esperas que a estrada fique livre.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.8
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.8$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Uma trotinete elétrica circula na faixa de rodagem à tua frente. Que regras segue?$cx$, $cx$Código da Estrada, art. 112.º$cx$, $cx$As trotinetes com motor elétrico são equiparadas a velocípedes. Seguem as mesmas regras das bicicletas e beneficiam da mesma proteção, por exemplo na distância lateral de 1,5 m na ultrapassagem.$cx$, $cx$Ao ultrapassares uma trotinete, deixa pelo menos 1,5 m de distância lateral e abranda, como farias com uma bicicleta.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$As mesmas dos velocípedes (bicicletas)$cx$, true, null),
    (2, $cx$As dos peões$cx$, false, $cx$A trotinete que circula na estrada não é um peão: segue as regras dos velocípedes.$cx$),
    (3, $cx$As dos ciclomotores, com carta obrigatória$cx$, false, $cx$As trotinetes elétricas não são ciclomotores: são equiparadas a velocípedes e não precisam de carta.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.9
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.9$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$IV$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Outro condutor muda de via à tua frente sem sinalizar e obriga-te a travar. O que fazes?$cx$, $cx$Boa prática$cx$, $cx$Condução defensiva é contar com os erros dos outros e não responder com mais risco. Retaliar, colar-se atrás ou provocar só aumenta a probabilidade de um acidente.$cx$, $cx$Se um condutor te parecer agressivo, aumenta a distância e deixa-o seguir. Chegar uns segundos mais tarde não tem importância.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Deixas espaço, manténs a calma e segues$cx$, true, null),
    (2, $cx$Encostas-te atrás dele, para ele perceber o erro$cx$, false, $cx$Encostar-te atrás é andar sem distância de segurança: se ele travar, bates.$cx$),
    (3, $cx$Buzinas e fazes sinais de luzes repetidamente$cx$, false, $cx$Buzinar e fazer sinais de luzes repetidamente não corrige o erro e pode gerar um conflito na estrada.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.10
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.10$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual destes veículos não pode circular numa autoestrada?$cx$, $cx$Código da Estrada, art. 72.º, n.º 1$cx$, $cx$Nas autoestradas e nos seus acessos é proibido o trânsito de peões, animais, veículos de tração animal, velocípedes, ciclomotores, motociclos e triciclos até 50 cm³, quadriciclos, veículos agrícolas e veículos que não possam ultrapassar 60 km/h.$cx$, $cx$Se vires um peão ou um ciclista na autoestrada, abranda e mantém distância: é uma situação anormal e perigosa.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Uma bicicleta$cx$, true, null),
    (2, $cx$Um ligeiro com reboque$cx$, false, $cx$Os ligeiros com reboque podem circular na autoestrada, com velocidade máxima própria.$cx$),
    (3, $cx$Um motociclo de 600 cm³$cx$, false, $cx$Os motociclos com mais de 50 cm³ podem circular na autoestrada.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.11
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.11$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa estrada de serra, vês gravilha solta espalhada na curva à tua frente. O que fazes?$cx$, $cx$Código da Estrada, art. 24.º, n.º 1; boa prática$cx$, $cx$A gravilha solta, a areia, as folhas e o óleo reduzem muito a aderência. Abranda-se antes, ainda em reta, e faz-se a curva com movimentos suaves. Travar ou acelerar com força em cima da gravilha pode fazer o carro derrapar.$cx$, $cx$Depois de obras ou de chuva forte em zonas de serra, é comum haver gravilha ou terra na estrada, sobretudo nas curvas.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Abrandas antes da curva, ainda em reta, e fazes a curva sem travar nem acelerar com força$cx$, true, null),
    (2, $cx$Travas a fundo já dentro da curva$cx$, false, $cx$Travar a fundo dentro da curva, em cima da gravilha, faz as rodas perder aderência e o carro pode sair da trajetória.$cx$),
    (3, $cx$Manténs a velocidade: a gravilha não muda a aderência$cx$, false, $cx$A gravilha solta funciona como pequenas esferas debaixo dos pneus: a aderência diminui muito.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.12
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.12$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$De noite, numa estrada sem iluminação, como escolhes a velocidade?$cx$, $cx$Código da Estrada, art. 24.º, n.º 1$cx$, $cx$O condutor tem de regular a velocidade de modo a poder parar o veículo no espaço livre e visível à sua frente. De noite, esse espaço é o que as luzes iluminam, por isso a velocidade tem de ser menor.$cx$, $cx$Os médios iluminam a estrada até cerca de 30 m à frente: a 90 km/h precisas de bem mais do que isso para parar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$De forma a conseguires parar no espaço que vês iluminado à tua frente$cx$, true, null),
    (2, $cx$Pelo limite máximo da estrada, mesmo de noite$cx$, false, $cx$O limite é o máximo permitido, não a velocidade certa: de noite vês menos e tens de conseguir parar a tempo.$cx$),
    (3, $cx$Igual à que usarias de dia$cx$, false, $cx$De noite vês muito menos do que de dia: a velocidade tem de se adaptar a isso.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.13
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.13$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Ao atravessar uma ponte, sentes rajadas de vento lateral forte. O que fazes?$cx$, $cx$Código da Estrada, art. 24.º, n.º 1; boa prática$cx$, $cx$O vento lateral pode desviar o veículo de forma repentina, sobretudo em pontes, viadutos, à saída de túneis e ao ultrapassar ou cruzar pesados. A velocidade deve ser adaptada às condições do tempo, e o volante seguro com as duas mãos.$cx$, $cx$Mangas de vento ao lado da estrada e árvores a abanar são sinais de vento forte: prepara-te antes de chegares à zona exposta.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Seguras o volante com firmeza e abrandas$cx$, true, null),
    (2, $cx$Aceleras para atravessar a ponte mais depressa$cx$, false, $cx$Com mais velocidade, uma rajada desvia-te mais e tens menos tempo para corrigir.$cx$),
    (3, $cx$Largas um pouco o volante, para o carro se ajustar sozinho$cx$, false, $cx$Com o volante solto, uma rajada pode atirar o carro para a outra via. Segura-o com firmeza.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.14
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.14$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa manhã muito fria, onde é mais provável encontrares gelo na estrada?$cx$, $cx$Boa prática$cx$, $cx$As pontes e os viadutos arrefecem mais depressa, porque têm ar por baixo, e as zonas à sombra demoram mais a aquecer. É aí que o gelo se forma primeiro e dura mais tempo.$cx$, $cx$Um piso com ar molhado e brilhante numa manhã de geada pode ser gelo transparente: abranda antes de lá chegares.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Em pontes, viadutos e zonas à sombra$cx$, true, null),
    (2, $cx$Nas retas ao sol$cx$, false, $cx$As zonas ao sol são as primeiras a perder o gelo. O perigo está nas pontes e nas zonas à sombra.$cx$),
    (3, $cx$Dentro dos túneis$cx$, false, $cx$Dentro dos túneis a temperatura costuma ser mais estável; o gelo é mais provável em pontes e zonas à sombra.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.15
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.15$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$A estrada tem neve ou gelo. Como conduzes?$cx$, $cx$Código da Estrada, art. 25.º, n.º 1, alínea j); boa prática$cx$, $cx$Na neve e no gelo a aderência é muito baixa. Arrancar, travar e virar com suavidade, usar mudanças mais altas para as rodas não patinarem e aumentar muito a distância de segurança reduz o risco de perder o controlo.$cx$, $cx$Em zonas de neve, as correntes ou os pneus de inverno aumentam muito a aderência. Coloca as correntes antes de chegares à zona com neve.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Com movimentos suaves, mudanças mais altas e muito mais distância$cx$, true, null),
    (2, $cx$Como de costume, se o carro tiver ABS$cx$, false, $cx$O ABS ajuda a dirigir enquanto travas, mas não cria aderência: no gelo, a distância de travagem continua muito maior.$cx$),
    (3, $cx$Com travagens fortes e curtas, para testar a aderência$cx$, false, $cx$Travagens fortes no gelo fazem o carro deslizar. Trava cedo e com suavidade.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.16
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.16$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$De noite, as luzes de um veículo em sentido contrário encandeiam-te. O que fazes?$cx$, $cx$Boa prática$cx$, $cx$Quando és encandeado, ficas uns segundos sem ver bem. Abrandar e olhar para a berma direita, sem olhar para as luzes, ajuda a manter a trajetória. Se não vês nada, paras.$cx$, $cx$Os vidros e os espelhos sujos aumentam o encandeamento. Mantém o para-brisas limpo, por dentro e por fora.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Abrandas e desvias o olhar para a berma do teu lado direito$cx$, true, null),
    (2, $cx$Ligas os máximos, para ele perceber$cx$, false, $cx$Ligar os máximos encandeia o outro condutor e deixa os dois sem ver: o risco de acidente aumenta.$cx$),
    (3, $cx$Olhas fixamente para as luzes até ele passar$cx$, false, $cx$Olhar para as luzes aumenta o encandeamento e demoras mais a recuperar a visão.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.17
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.17$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Começa a chover depois de vários dias secos. O que muda nos primeiros minutos?$cx$, $cx$Código da Estrada, art. 25.º, n.º 1, alínea j)$cx$, $cx$Nos primeiros minutos de chuva, a água mistura-se com o pó, o óleo e os restos de borracha acumulados no piso, formando uma camada escorregadia. A lei manda moderar especialmente a velocidade nos troços molhados ou com pouca aderência.$cx$, $cx$As marcas pintadas no chão e as tampas de esgoto ficam muito escorregadias com chuva, sobretudo para as motas.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O piso fica especialmente escorregadio$cx$, true, null),
    (2, $cx$Nada: a chuva ainda não chegou a molhar a estrada$cx$, false, $cx$Bastam algumas gotas para misturar a água com a sujidade do piso e o tornar escorregadio.$cx$),
    (3, $cx$O piso fica com mais aderência, porque a chuva limpa a estrada$cx$, false, $cx$Só depois de muita chuva o piso fica mais limpo; no início, a aderência é menor.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.18
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.18$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O carro avaria na autoestrada e consegues encostá-lo na berma. Onde devem esperar as pessoas que vão no carro?$cx$, $cx$Código da Estrada, art. 87.º e art. 88.º; boa prática$cx$, $cx$Na autoestrada, um carro parado na berma pode ser atingido por trás. Ligam-se os quatro piscas, veste-se o colete, sai-se pelo lado da berma e espera-se por trás das guardas de segurança, longe do trânsito. Depois pede-se ajuda pelo posto SOS, pelo 112 ou pela assistência.$cx$, $cx$Os postos SOS ao longo da autoestrada indicam a tua localização exata quando pedes ajuda.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Fora do carro, depois de saírem pelo lado da berma, atrás das guardas de segurança$cx$, true, null),
    (2, $cx$Dentro do carro, com os cintos postos$cx$, false, $cx$Ficar dentro do carro parado na berma é perigoso: se outro veículo bater por trás, quem está lá dentro sofre o impacto.$cx$),
    (3, $cx$Junto à traseira do carro, a fazer sinais aos outros$cx$, false, $cx$Ficar junto à traseira é o sítio mais perigoso: é onde um veículo distraído pode embater.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.19
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.19$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$A estrada à tua frente está alagada e não consegues ver a profundidade da água. O que fazes?$cx$, $cx$Boa prática$cx$, $cx$Uma estrada alagada pode esconder buracos, a falta de piso ou uma corrente forte. Pouca água em movimento chega para arrastar um carro, e a água pode entrar no motor e pará-lo.$cx$, $cx$Se tiveres mesmo de passar por uma poça pouco funda, passa devagar e, a seguir, trava suavemente algumas vezes para secar os travões.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não atravessas: voltas para trás ou procuras outro caminho$cx$, true, null),
    (2, $cx$Atravessas depressa, para o carro não parar$cx$, false, $cx$Entrar depressa levanta uma onda de água que pode entrar no motor e fazê-lo parar, ou fazer o carro perder o controlo.$cx$),
    (3, $cx$Atravessas devagar, porque a água nunca é funda numa estrada$cx$, false, $cx$Não sabes a profundidade da água: uma estrada pode alagar bastante e esconder perigos.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 16.20
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$16.20$cx$, (select id from levels where school_id is null and ordem = 16 limit 1), $cx$Outros utentes e a via$cx$, 'conhecimento', null, $cx$V$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vais descer uma serra com uma descida longa e inclinada. Como controlas a velocidade?$cx$, $cx$Código da Estrada, art. 25.º, n.º 1, alínea g); boa prática$cx$, $cx$Nas descidas longas, a lei manda moderar especialmente a velocidade. Com uma mudança mais baixa, o motor ajuda a segurar o carro (travão-motor) e os travões não aquecem demasiado, o que os pode fazer perder eficácia.$cx$, $cx$Uma regra prática: na descida, usa a mesma mudança que usarias para subir essa encosta.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Engrenas uma mudança mais baixa e usas o travão-motor, travando só quando necessário$cx$, true, null),
    (2, $cx$Pões em ponto morto e travas sempre que for preciso$cx$, false, $cx$Em ponto morto perdes o travão-motor e os travões aquecem e perdem eficácia.$cx$),
    (3, $cx$Manténs a mudança alta e o pé sempre no travão$cx$, false, $cx$Com o pé sempre no travão, os travões aquecem e podem deixar de travar bem a meio da descida.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

