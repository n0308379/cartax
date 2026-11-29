-- CartaX · conteúdo base: 200 perguntas do Banco de Perguntas, em revisão.
-- Gerado por supabase/dados/gerar_perguntas.js a partir de cenas/*.js. Não editar à mão.
-- Correr no SQL Editor depois das migrações 0001 a 0003. Pode correr-se de novo sem duplicar.
-- Parte 3 de 4: perguntas 12.1 a 14.10.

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

-- 12.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.1$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Os passageiros do banco de trás têm de usar o cinto de segurança?$cx$, $cx$Código da Estrada, art. 82.º, n.º 1 e 2$cx$, $cx$O condutor e os passageiros transportados em automóveis são obrigados a usar os cintos e demais dispositivos de segurança, nos bancos da frente e de trás, dentro e fora das localidades. As exceções estão fixadas em regulamento.$cx$, $cx$Num choque, um passageiro de trás sem cinto é projetado para a frente e pode ferir gravemente quem vai nos bancos da frente.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim: o condutor e todos os passageiros são obrigados a usá-lo$cx$, true, null),
    (2, $cx$Não: só é obrigatório nos bancos da frente$cx$, false, $cx$O cinto é obrigatório em todos os lugares que o tenham, incluindo os de trás.$cx$),
    (3, $cx$Só fora das localidades$cx$, false, $cx$A obrigação vale dentro e fora das localidades.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.2$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vais levar uma criança de 8 anos, com 1,25 m de altura. Como deve viajar?$cx$, $cx$Código da Estrada, art. 55.º, n.º 1 e 2$cx$, $cx$As crianças com menos de 12 anos e menos de 135 cm de altura devem ir seguras por um sistema de retenção homologado e adaptado ao seu tamanho e peso e, em regra, no banco de trás.$cx$, $cx$O assento elevatório põe a criança à altura certa para o cinto passar pelo ombro e pela anca, e não pelo pescoço e pela barriga.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Num sistema de retenção homologado, adaptado ao tamanho e peso, no banco de trás$cx$, true, null),
    (2, $cx$Só com o cinto do carro, no banco de trás$cx$, false, $cx$Com menos de 12 anos e menos de 135 cm, o cinto sozinho não serve: é obrigatório um sistema de retenção, como uma cadeira ou um assento elevatório.$cx$),
    (3, $cx$No banco da frente, com o cinto do carro$cx$, false, $cx$Esta criança tem de ir num sistema de retenção e, em regra, no banco de trás.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.3$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Uma criança de 11 anos tem 1,40 m de altura. Pode viajar só com o cinto do carro?$cx$, $cx$Código da Estrada, art. 55.º, n.º 1$cx$, $cx$O sistema de retenção é obrigatório para as crianças com menos de 12 anos e com menos de 135 cm de altura. Com 1,40 m, a criança já pode usar o cinto de segurança como um adulto.$cx$, $cx$Confirma que o cinto passa pelo meio do ombro e pela anca. Se passar pelo pescoço, a criança ainda beneficia de um assento elevatório.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim: com 135 cm ou mais, o sistema de retenção já não é obrigatório$cx$, true, null),
    (2, $cx$Não: até aos 12 anos é sempre obrigatória uma cadeirinha$cx$, false, $cx$A lei junta a idade e a altura: com 135 cm ou mais, mesmo antes dos 12 anos, basta o cinto de segurança.$cx$),
    (3, $cx$Não: até aos 150 cm é obrigatório um assento elevatório$cx$, false, $cx$Em Portugal, o limite de altura é 135 cm, não 150 cm.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.4$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Podes levar um bebé de 1 ano no banco da frente?$cx$, $cx$Código da Estrada, art. 55.º, n.º 2, alínea a)$cx$, $cx$Em regra, as crianças vão no banco de trás. Uma criança com menos de 3 anos pode ir à frente se for num sistema de retenção virado para a retaguarda e com a almofada de ar (airbag) frontal do passageiro desativada.$cx$, $cx$Antes de pôr a cadeirinha à frente, confirma no painel ou no manual que o airbag do passageiro está mesmo desligado.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim, numa cadeirinha virada para trás e com o airbag do passageiro desativado$cx$, true, null),
    (2, $cx$Sim, numa cadeirinha virada para a frente, com o airbag ligado$cx$, false, $cx$Com o airbag ativo, a cadeirinha à frente é perigosa: ao disparar, o airbag pode ferir gravemente o bebé.$cx$),
    (3, $cx$Sim, ao colo de um adulto com cinto$cx$, false, $cx$A criança tem de ir num sistema de retenção próprio. Ao colo, num choque, o adulto não a consegue segurar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.5$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O teu carro tem 5 lugares. Podes levar 6 pessoas, se uma for uma criança ao colo?$cx$, $cx$Código da Estrada, art. 54.º, n.º 3 e 4$cx$, $cx$É proibido transportar pessoas em número que exceda a lotação do veículo e levar passageiros fora dos assentos.$cx$, $cx$A lotação está no documento do veículo. Cada passageiro precisa de um lugar com cinto e, se for uma criança pequena, do sistema de retenção adequado.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido exceder a lotação e levar passageiros fora dos assentos$cx$, true, null),
    (2, $cx$Sim: as crianças pequenas não contam para a lotação$cx$, false, $cx$Todas as pessoas contam para a lotação, incluindo as crianças, e cada uma precisa do seu lugar.$cx$),
    (3, $cx$Sim, em viagens curtas dentro da localidade$cx$, false, $cx$A proibição não depende da distância: vale em qualquer viagem.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.6
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.6$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Num motociclo, quem tem de usar capacete?$cx$, $cx$Código da Estrada, art. 82.º, n.º 3 e 4$cx$, $cx$Os condutores e passageiros de motociclos, ciclomotores, triciclos e quadriciclos devem proteger a cabeça com capacete de modelo oficialmente aprovado, salvo se o veículo tiver caixa rígida.$cx$, $cx$O capacete tem de ir bem apertado: solto, pode sair da cabeça numa queda.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O condutor e o passageiro$cx$, true, null),
    (2, $cx$Só o condutor$cx$, false, $cx$O passageiro também é obrigado a usar capacete aprovado.$cx$),
    (3, $cx$Só fora das localidades$cx$, false, $cx$A obrigação vale em qualquer via, dentro e fora das localidades.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.7
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.7$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Que equipamento é obrigatório levar num automóvel ligeiro?$cx$, $cx$Código da Estrada, art. 88.º, n.º 1$cx$, $cx$Os automóveis devem estar equipados com um sinal de pré-sinalização de perigo e um colete, ambos retrorrefletores.$cx$, $cx$Guarda o colete num sítio onde o consigas apanhar sem sair do carro, por exemplo na porta ou debaixo do banco.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O sinal de pré-sinalização de perigo (triângulo) e um colete retrorrefletor$cx$, true, null),
    (2, $cx$Um extintor e um estojo de primeiros socorros$cx$, false, $cx$O extintor e o estojo de primeiros socorros são úteis, mas o equipamento que o Código exige é o triângulo e o colete.$cx$),
    (3, $cx$Só o colete retrorrefletor$cx$, false, $cx$O colete não chega: também é obrigatório o sinal de pré-sinalização de perigo.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.8
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.8$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O carro ficou imobilizado na faixa de rodagem. Onde colocas o sinal de pré-sinalização de perigo (triângulo)?$cx$, $cx$Código da Estrada, art. 88.º, n.º 2 e 3$cx$, $cx$O sinal de pré-sinalização de perigo coloca-se a uma distância nunca inferior a 30 m da retaguarda do veículo, de forma a ficar bem visível a pelo menos 100 m.$cx$, $cx$Se o carro ficar logo a seguir a uma curva, coloca o triângulo de forma a ser visto antes dela, para que quem vem atrás o veja a tempo.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A pelo menos 30 m atrás do veículo, bem visível a pelo menos 100 m$cx$, true, null),
    (2, $cx$Encostado à traseira do veículo$cx$, false, $cx$Junto ao carro, o aviso chega tarde: quem vem atrás precisa de tempo para abrandar e se desviar.$cx$),
    (3, $cx$Em cima do tejadilho do veículo$cx$, false, $cx$O sinal coloca-se no pavimento, atrás do veículo, a pelo menos 30 m.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.9
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.9$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quando é obrigatório vestir o colete retrorrefletor?$cx$, $cx$Código da Estrada, art. 88.º, n.º 2 e 4$cx$, $cx$Quem coloca o sinal de pré-sinalização de perigo, com o veículo imobilizado na faixa de rodagem, deve usar o colete retrorrefletor, de dia ou de noite, em qualquer via.$cx$, $cx$Veste o colete ainda dentro do carro, antes de abrires a porta.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Quando sais do carro imobilizado na faixa de rodagem para colocar o triângulo$cx$, true, null),
    (2, $cx$Só à noite$cx$, false, $cx$De dia o colete também é obrigatório: torna-te visível para quem vem, mesmo com boa luz.$cx$),
    (3, $cx$Só na autoestrada$cx$, false, $cx$A obrigação vale em qualquer via, não só na autoestrada.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.10
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.10$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'situacao', 'ilustracao', $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O carro avariou numa estrada. O que fazes primeiro?$cx$, $cx$Código da Estrada, art. 87.º$cx$, $cx$Em caso de avaria, o condutor deve estacionar o veículo regularmente ou, se não for possível, retirá-lo da faixa de rodagem, e assinalar a sua presença com as luzes avisadoras de perigo e os dispositivos de sinalização. É proibido reparar veículos na via pública, salvo o indispensável para os remover.$cx$, $cx$Se o carro não sair da faixa de rodagem, além dos quatro piscas, veste o colete e coloca o triângulo a pelo menos 30 m atrás.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Se possível, tiras o carro da faixa de rodagem e ligas os quatro piscas$cx$, true, null),
    (2, $cx$Ficas na faixa de rodagem, dentro do carro, à espera de ajuda$cx$, false, $cx$Ficar na faixa de rodagem é perigoso. Se puderes, tira o carro da faixa; quem não estiver a ajudar a removê-lo não deve ficar na faixa.$cx$),
    (3, $cx$Começas a reparar a avaria ali mesmo, na faixa de rodagem$cx$, false, $cx$É proibido reparar o veículo na via pública, salvo o indispensável para o remover.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","elementos":[{"id":"tu","tipo":"ligeiro","lugar":"junto_berma","avanco":0.45,"tu":true,"estado":{"pisca":"ambos"}}],"elementos_criticos":["o teu carro junto à berma, com os quatro piscas"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["o teu carro junto à berma, com os quatro piscas"]$cx$::jsonb, 'em_revisao' from v;

-- 12.11
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.11$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Que documentos tens de levar contigo quando conduzes?$cx$, $cx$Código da Estrada, art. 85.º$cx$, $cx$O condutor deve ser portador do documento de identificação pessoal, do título de condução e do certificado de seguro, e ainda dos documentos de identificação e de registo de propriedade do veículo.$cx$, $cx$Se não tiveres algum documento contigo, podes apresentá-lo à autoridade indicada pelo agente no prazo de oito dias.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Identificação pessoal, carta de condução, certificado de seguro e documentos do veículo$cx$, true, null),
    (2, $cx$Só a carta de condução$cx$, false, $cx$A carta não chega: a lei exige também identificação pessoal, seguro e documentos do veículo.$cx$),
    (3, $cx$A carta e os documentos do veículo; o seguro pode ficar em casa$cx$, false, $cx$O certificado de seguro também tem de ir contigo.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.12
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.12$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$De dia, começa a chover com força e a visibilidade fica fraca. Que luzes usas?$cx$, $cx$Código da Estrada, art. 61.º, n.º 1$cx$, $cx$Durante o dia, sempre que as condições meteorológicas ou ambientais tornem a visibilidade insuficiente, como chuva intensa, nevoeiro ou fumo, os condutores devem usar as luzes como se fosse de noite; em marcha e com outros veículos à vista, são as de cruzamento.$cx$, $cx$Com as luzes acesas, não só vês melhor como és visto mais cedo por quem vem de frente ou vai sair de um cruzamento.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$As luzes de cruzamento (médios)$cx$, true, null),
    (2, $cx$Nenhumas: é de dia$cx$, false, $cx$A obrigação de usar luzes não depende só da hora: com visibilidade insuficiente, também é obrigatória de dia.$cx$),
    (3, $cx$Só as luzes de presença (mínimos)$cx$, false, $cx$Os mínimos não chegam com o carro em marcha: servem sobretudo para a paragem e o estacionamento.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.13
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.13$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$De noite, numa estrada sem iluminação, segues a cerca de 60 m de outro carro. Que luzes usas?$cx$, $cx$Código da Estrada, art. 61.º, n.º 1, alínea b), e n.º 6$cx$, $cx$As luzes de cruzamento são obrigatórias, entre outros casos, quando se circula a menos de 100 m do veículo da frente. Os máximos encandeariam o condutor da frente pelos espelhos.$cx$, $cx$Depois de ultrapassares, quando o outro carro ficar a mais de 100 m e não vier ninguém de frente, podes voltar aos máximos.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Médios (luzes de cruzamento)$cx$, true, null),
    (2, $cx$Máximos (luzes de estrada)$cx$, false, $cx$A menos de 100 m do veículo da frente, os máximos são proibidos: encandeiam o condutor pelos espelhos.$cx$),
    (3, $cx$Mínimos (luzes de presença)$cx$, false, $cx$Os mínimos não iluminam a estrada: em marcha, de noite, usas médios ou máximos, conforme o caso.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.14
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.14$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Entras de dia num túnel sinalizado. Que luzes tens de usar?$cx$, $cx$Código da Estrada, art. 61.º, n.º 4$cx$, $cx$É obrigatório usar as luzes de cruzamento durante o dia nos túneis sinalizados como tal.$cx$, $cx$Ao entrar no túnel, tira os óculos de sol, se os usares, e mantém mais distância: os olhos demoram uns segundos a adaptar-se.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$As luzes de cruzamento (médios)$cx$, true, null),
    (2, $cx$Nenhumas, se o túnel estiver iluminado$cx$, false, $cx$Mesmo com iluminação no túnel, as luzes de cruzamento são obrigatórias: tornam-te visível aos outros.$cx$),
    (3, $cx$Os máximos$cx$, false, $cx$Os máximos encandeiam quem vem de frente e quem segue à tua frente dentro do túnel.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.15
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.15$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quando podes ligar a luz de nevoeiro da retaguarda?$cx$, $cx$Código da Estrada, art. 60.º, n.º 2, e art. 61.º, n.º 1, alínea d), e n.º 2$cx$, $cx$A luz de nevoeiro da retaguarda serve para tornar o veículo mais visível em caso de nevoeiro intenso. É proibido usar as luzes de nevoeiro sem justificação meteorológica ou ambiental.$cx$, $cx$Quando o nevoeiro levantar, desliga logo a luz de nevoeiro traseira.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Em caso de nevoeiro intenso ou de visibilidade muito reduzida$cx$, true, null),
    (2, $cx$Sempre que chove$cx$, false, $cx$Com chuva normal, a luz de nevoeiro traseira encandeia quem vem atrás e pode ser confundida com as luzes de travagem.$cx$),
    (3, $cx$À noite, em estradas sem iluminação$cx$, false, $cx$A noite, por si só, não justifica as luzes de nevoeiro: usas os médios ou os máximos.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.16
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.16$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$De noite, estacionas numa estrada sem iluminação, onde o carro não se vê bem a 100 m. Que luzes deixas acesas?$cx$, $cx$Código da Estrada, art. 61.º, n.º 1, alínea a)$cx$, $cx$Durante a paragem ou o estacionamento, em locais cuja iluminação não permita reconhecer facilmente o veículo a 100 m, devem usar-se as luzes de presença.$cx$, $cx$Sempre que possível, estaciona fora da faixa de rodagem. Se ficares nela, as luzes de presença ajudam a que te vejam.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$As luzes de presença (mínimos)$cx$, true, null),
    (2, $cx$As luzes de cruzamento (médios)$cx$, false, $cx$Os médios servem para circular. Com o carro estacionado num local escuro, a lei pede as luzes de presença.$cx$),
    (3, $cx$Nenhumas: o carro está estacionado$cx$, false, $cx$Num local escuro, um carro estacionado sem luzes pode não ser visto a tempo por quem vem.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.17
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.17$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$De noite, numa estrada sem iluminação, não tens ninguém à frente nem a vir em sentido contrário. Que luzes usas?$cx$, $cx$Código da Estrada, art. 60.º, n.º 1, e art. 61.º, n.º 1, alínea c)$cx$, $cx$De noite, as luzes de estrada (máximos) usam-se em todos os casos em que não são obrigatórias as de cruzamento: sem iluminação suficiente, sem ninguém a cruzar e sem veículo à frente a menos de 100 m.$cx$, $cx$Assim que surgir alguém de frente ou te aproximares a menos de 100 m de outro veículo, passas para os médios.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Máximos (luzes de estrada)$cx$, true, null),
    (2, $cx$Médios (luzes de cruzamento)$cx$, false, $cx$Os médios iluminam até cerca de 30 m. Sem ninguém por perto, a lei manda usar os máximos, que iluminam pelo menos 100 m.$cx$),
    (3, $cx$Luzes de nevoeiro$cx$, false, $cx$As luzes de nevoeiro só se usam com nevoeiro ou visibilidade reduzida, não por ser de noite.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.18
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.18$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Levas bicicletas num suporte na traseira e elas tapam a chapa de matrícula e uma luz. Está correto?$cx$, $cx$Código da Estrada, art. 56.º, n.º 3, alínea g)$cx$, $cx$Nos veículos de passageiros, a carga não pode prejudicar a identificação dos dispositivos de sinalização, de iluminação e da chapa de matrícula.$cx$, $cx$Antes de arrancar, dá uma volta ao carro e confirma que a matrícula e as luzes de trás se veem bem.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: a carga não pode tapar a matrícula nem as luzes$cx$, true, null),
    (2, $cx$Sim, se for uma viagem curta$cx$, false, $cx$A duração da viagem não muda nada: a matrícula e as luzes têm de estar sempre visíveis.$cx$),
    (3, $cx$Sim, se as bicicletas estiverem bem presas$cx$, false, $cx$Estar bem presa é obrigatório, mas não chega: a carga também não pode tapar a matrícula nem as luzes.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.19
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.19$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Levas uma escada no tejadilho, presa só com uma corda frouxa, e ela abana. Podes seguir assim?$cx$, $cx$Código da Estrada, art. 56.º, n.º 2 e 3, alíneas a) e b)$cx$, $cx$A carga deve ir disposta de forma a assegurar o equilíbrio do veículo e a não poder cair sobre a via nem oscilar de forma perigosa.$cx$, $cx$Usa cintas próprias, bem apertadas, e volta a verificá-las depois dos primeiros quilómetros.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: a carga tem de ir presa de forma a não cair nem oscilar$cx$, true, null),
    (2, $cx$Sim, se fores devagar$cx$, false, $cx$Mesmo devagar, uma carga mal presa pode soltar-se e cair para a estrada.$cx$),
    (3, $cx$Sim, se a escada não passar da largura do carro$cx$, false, $cx$Caber na largura do carro não chega: a carga tem de ir bem presa.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 12.20
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$12.20$cx$, (select id from levels where school_id is null and ordem = 12 limit 1), $cx$O condutor e o veículo$cx$, 'conhecimento', null, $cx$III$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Vais com o carro muito carregado. O que muda na condução?$cx$, $cx$Código da Estrada, art. 56.º, n.º 3, alínea a); boa prática$cx$, $cx$Com mais peso, o veículo precisa de mais distância para travar e fica mais sensível nas curvas e ao vento. A carga deve ir distribuída de forma a assegurar o equilíbrio do veículo.$cx$, $cx$Põe os objetos mais pesados em baixo e o mais à frente possível na bagageira, e ajusta a pressão dos pneus se o manual do carro o indicar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A distância de travagem aumenta e o carro fica menos estável nas curvas$cx$, true, null),
    (2, $cx$Nada: o carro foi feito para levar carga$cx$, false, $cx$O carro aguenta a carga dentro dos limites, mas trava e curva pior do que vazio.$cx$),
    (3, $cx$Podes travar mais tarde, porque o peso ajuda a parar$cx$, false, $cx$O peso extra aumenta a distância de travagem: tens de travar mais cedo, não mais tarde.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.1$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'situacao', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Segues atrás de um trator lento e a linha ao centro da estrada é contínua. Podes pisá-la ou transpô-la para o ultrapassar?$cx$, $cx$RST, art. 60.º (M1)$cx$, $cx$A linha contínua (M1) significa para o condutor a proibição de a pisar ou transpor e, quando separa sentidos de trânsito, o dever de circular à sua direita.$cx$, $cx$Mantém a distância e espera: a linha contínua acaba e, com linha descontínua e boa visibilidade, poderás ultrapassar em segurança.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: a linha contínua não pode ser pisada nem transposta$cx$, true, null),
    (2, $cx$Sim, se não vier ninguém em sentido contrário$cx$, false, $cx$A linha contínua proíbe pisá-la ou transpô-la mesmo sem trânsito em sentido contrário: costuma marcar troços sem visibilidade suficiente.$cx$),
    (3, $cx$Sim, porque o trator é muito lento$cx$, false, $cx$A velocidade do veículo da frente não muda a regra: com linha contínua, esperas por um troço onde a ultrapassagem seja permitida.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","linha_central":"continua","elementos":[{"id":"trator","tipo":"trator","lugar":"via","avanco":0.6},{"id":"tu","tipo":"ligeiro","lugar":"via","junto_a":"trator","posicao":"atras","tu":true}],"elementos_criticos":["linha contínua ao centro da estrada","trator à tua frente"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["linha contínua ao centro da estrada","trator à tua frente"]$cx$::jsonb, 'em_revisao' from v;

-- 13.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.2$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'situacao', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$A linha ao centro é mista: do teu lado está a parte descontínua e do outro lado a contínua. Podes transpô-la para ultrapassar o trator?$cx$, $cx$RST, art. 60.º (M3)$cx$, $cx$A linha mista (M3) tem para cada condutor o significado da linha que lhe estiver mais próxima. Se do teu lado for descontínua, podes transpô-la para fazer uma manobra, como ultrapassar, se for seguro.$cx$, $cx$Para quem vem em sentido contrário, a linha mais próxima é a contínua: esse condutor não a pode transpor. Por isso, ao ultrapassares, tens de voltar à tua via a tempo.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim, se for seguro: vale a linha que está mais perto de ti$cx$, true, null),
    (2, $cx$Não: a parte contínua proíbe sempre a ultrapassagem$cx$, false, $cx$A parte contínua vale para quem a tem do seu lado. Do teu lado, a linha é descontínua.$cx$),
    (3, $cx$Só se a linha do outro lado também for descontínua$cx$, false, $cx$Não é preciso que as duas linhas sejam descontínuas: conta a que está do teu lado.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"estrada_2sentidos","linha_central":"mista_descontinua_do_teu_lado","elementos":[{"id":"trator","tipo":"trator","lugar":"via","avanco":0.6},{"id":"tu","tipo":"ligeiro","lugar":"via","junto_a":"trator","posicao":"atras","tu":true}],"elementos_criticos":["linha mista ao centro, descontínua do teu lado","trator à tua frente"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["linha mista ao centro, descontínua do teu lado","trator à tua frente"]$cx$::jsonb, 'em_revisao' from v;

-- 13.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.3$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$A linha descontínua ao centro da estrada passa a ter traços mais compridos e mais juntos (linha de aviso). O que anuncia?$cx$, $cx$RST, art. 60.º (M4)$cx$, $cx$A linha descontínua de aviso (M4) indica a aproximação de uma linha contínua ou de uma passagem estreita.$cx$, $cx$Se vires a linha de aviso a meio de uma ultrapassagem, termina-a depressa ou desiste, e volta à tua via antes de a linha passar a contínua.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Que se aproxima uma linha contínua ou uma passagem estreita$cx$, true, null),
    (2, $cx$Que começa uma via reservada a autocarros$cx$, false, $cx$As vias reservadas a autocarros têm sinalização própria. A linha de aviso anuncia uma linha contínua ou uma passagem estreita.$cx$),
    (3, $cx$Que a partir dali podes ultrapassar sem restrições$cx$, false, $cx$É o contrário: a linha de aviso diz que a possibilidade de ultrapassar vai acabar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.4$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Junto ao passeio há uma linha amarela contínua. O que significa?$cx$, $cx$RST, art. 62.º (M12)$cx$, $cx$A linha amarela contínua (M12) junto ao limite da faixa de rodagem indica que é proibido parar ou estacionar desse lado.$cx$, $cx$Nem para deixar sair um passageiro podes parar junto a uma linha amarela contínua.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Que é proibido parar ou estacionar desse lado da faixa de rodagem$cx$, true, null),
    (2, $cx$Que só é proibido estacionar$cx$, false, $cx$Só proibir o estacionamento é a linha amarela descontínua. A contínua proíbe também parar.$cx$),
    (3, $cx$Que o lugar é reservado a cargas e descargas$cx$, false, $cx$Os lugares de cargas e descargas têm marcação própria. A linha amarela contínua proíbe parar e estacionar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.5$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Junto ao passeio há uma linha amarela descontínua. Podes parar um instante para deixar sair um passageiro?$cx$, $cx$RST, art. 62.º (M13)$cx$, $cx$A linha amarela descontínua (M13) indica que é proibido estacionar desse lado da faixa de rodagem. A paragem, pelo tempo necessário para entrarem ou saírem passageiros, é permitida.$cx$, $cx$Se o passageiro demorar e tiveres de sair do carro, deixa de ser paragem e passa a ser estacionamento, que aqui é proibido.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim: a linha amarela descontínua só proíbe estacionar$cx$, true, null),
    (2, $cx$Não: proíbe parar e estacionar$cx$, false, $cx$Proibir parar e estacionar é a linha amarela contínua. A descontínua só proíbe estacionar.$cx$),
    (3, $cx$Sim, e podes estacionar até 15 minutos$cx$, false, $cx$Não há tolerância de minutos: estacionar é proibido junto a esta linha.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.6
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.6$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Uma área com riscas brancas oblíquas (zebrado), limitada por linha contínua, separa a tua via de uma saída. Podes passar por cima dela?$cx$, $cx$RST, art. 64.º, n.º 1$cx$, $cx$As raias oblíquas (M17) significam a proibição de entrar na área por elas abrangida.$cx$, $cx$Se as raias forem limitadas por linha descontínua, a regra é menos rígida: podes atravessá-las só para manobras que manifestamente não apresentem perigo, mas não podes estacionar nelas.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido entrar na área das raias oblíquas$cx$, true, null),
    (2, $cx$Sim, se chegares atrasado à saída$cx$, false, $cx$Chegar atrasado à saída não te deixa entrar no zebrado. Segues em frente e voltas pela saída seguinte.$cx$),
    (3, $cx$Sim, se não houver trânsito$cx$, false, $cx$A proibição vale com ou sem trânsito.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.7
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.7$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Estás numa via de trânsito limitada por linhas contínuas, com uma seta pintada no chão a apontar para a esquerda. Podes seguir em frente?$cx$, $cx$RST, art. 63.º, n.º 1$cx$, $cx$As setas de seleção (M15) são obrigatórias quando estão em vias de trânsito limitadas por linhas contínuas: obrigam a seguir no sentido ou num dos sentidos que indicam.$cx$, $cx$Escolhe a via cedo, quando as linhas ainda são descontínuas. Se te enganares, segue a seta e volta mais à frente.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: tens de seguir no sentido indicado pela seta$cx$, true, null),
    (2, $cx$Sim, se sinalizares com o pisca$cx$, false, $cx$O pisca não muda a obrigação: nesta via, tens de seguir para onde a seta aponta.$cx$),
    (3, $cx$Sim: as setas no pavimento são só indicações$cx$, false, $cx$Entre linhas contínuas, as setas são obrigatórias.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.8
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.8$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O semáforo tem a luz amarela a piscar. O que fazes?$cx$, $cx$RST, art. 71.º, n.º 1$cx$, $cx$A luz amarela intermitente autoriza a passagem, desde que os condutores o façam com especial prudência. Valem os outros sinais que lá houver e, se não houver, as regras gerais de prioridade.$cx$, $cx$É comum de madrugada ou quando o semáforo está avariado. Procura o sinal que vale nessa entrada, como um STOP ou uma cedência de passagem.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Passas com especial prudência, respeitando os sinais e as regras de prioridade$cx$, true, null),
    (2, $cx$Paras sempre, como no vermelho$cx$, false, $cx$A luz amarela a piscar não obriga a parar: obriga a passar com especial prudência.$cx$),
    (3, $cx$Passas sem abrandar: o semáforo está desligado$cx$, false, $cx$O amarelo intermitente é um aviso de perigo: obriga a moderar e a ceder a passagem a quem tiver prioridade.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.9
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.9$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O semáforo está vermelho, mas ao lado acende-se uma luz suplementar com uma seta verde para a direita. Podes virar à direita?$cx$, $cx$RST, art. 69.º, n.º 2, e art. 70.º, n.º 1$cx$, $cx$A seta verde numa luz suplementar permite seguir no sentido indicado, independentemente da indicação das luzes do sistema principal. A manobra faz-se com cuidado, sem prejudicar os peões nem os outros veículos que passam.$cx$, $cx$Quando a seta verde se apaga, volta a valer o vermelho do semáforo principal também para quem vira à direita.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Sim, com cuidado, respeitando os peões e os outros veículos$cx$, true, null),
    (2, $cx$Não: o vermelho manda sempre parar$cx$, false, $cx$A seta verde suplementar autoriza a passagem nesse sentido, mesmo com o vermelho aceso no semáforo principal.$cx$),
    (3, $cx$Sim, e tens prioridade sobre todos$cx$, false, $cx$A seta verde não te dá prioridade: os peões que atravessam e os outros veículos continuam a ter de ser respeitados.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.10
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.10$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa passagem de nível, a luz vermelha está a piscar. O que significa?$cx$, $cx$RST, art. 71.º, n.º 2 e 3$cx$, $cx$A luz vermelha intermitente significa para os condutores a obrigatoriedade de parar. Usa-se, por exemplo, em passagens de nível, na entrada de pontes móveis e na saída de veículos de bombeiros ou ambulâncias.$cx$, $cx$Mesmo que a cancela ainda esteja aberta, paras quando a luz vermelha começa a piscar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Que é obrigatório parar$cx$, true, null),
    (2, $cx$Que podes passar com cuidado$cx$, false, $cx$A luz vermelha, fixa ou a piscar, obriga a parar. Passar com cuidado é o significado do amarelo intermitente.$cx$),
    (3, $cx$Que a passagem de nível vai abrir$cx$, false, $cx$A luz vermelha a piscar avisa que vai passar um comboio ou que a passagem está a fechar: tens de parar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.11
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.11$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'situacao', 'ilustracao', $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa entrada de cruzamento há um sinal STOP e um semáforo a funcionar, verde para ti. O que prevalece?$cx$, $cx$Código da Estrada, art. 7.º, n.º 1 e 2$cx$, $cx$As prescrições dos sinais prevalecem sobre as regras de trânsito e há uma hierarquia entre sinais: sinalização temporária, sinais luminosos, sinais verticais e, por fim, marcas rodoviárias. Com o semáforo a funcionar, é ele que vale.$cx$, $cx$O STOP serve para quando o semáforo está desligado ou com o amarelo a piscar: aí, passa a ser ele a mandar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O semáforo: os sinais luminosos prevalecem sobre os sinais verticais$cx$, true, null),
    (2, $cx$O STOP: tens de parar na mesma$cx$, false, $cx$Com o semáforo a funcionar, o STOP fica sem efeito: o sinal luminoso prevalece sobre o vertical.$cx$),
    (3, $cx$A regra da prioridade à direita$cx$, false, $cx$As regras gerais de prioridade só valem quando não há sinais. Aqui há um semáforo a funcionar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
insert into scenes (version_id, tipo, descricao, versao_desenhador, elementos_criticos, estado)
select v.id, 'ilustracao', $cx${"peca":"cruzamento_x","sinais":{"sul":"stop"},"semaforos":{"sul":"verde"},"elementos":[{"id":"tu","tipo":"ligeiro","lugar":"sul","avanco":0.85,"tu":true}],"elementos_criticos":["sinal STOP na tua entrada","semáforo verde na tua entrada"]}$cx$::jsonb, $cx$0.7.0$cx$, $cx$["sinal STOP na tua entrada","semáforo verde na tua entrada"]$cx$::jsonb, 'em_revisao' from v;

-- 13.12
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.12$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa zona de obras, um sinal temporário de fundo amarelo limita a velocidade a 50 km/h, mas mais atrás havia um sinal fixo de 90 km/h. Qual cumpres?$cx$, $cx$Código da Estrada, art. 7.º, n.º 2; RST, art. 90.º$cx$, $cx$A sinalização temporária está no topo da hierarquia dos sinais e prevalece sobre os sinais luminosos, os sinais verticais e as marcas. Os sinais temporários de perigo, de prescrição específica, de pré-sinalização e de direção têm fundo amarelo.$cx$, $cx$Nas obras há muitas vezes trabalhadores e máquinas perto da via. Respeita o limite temporário até ao sinal que lhe põe fim.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O temporário: a sinalização temporária prevalece sobre a permanente$cx$, true, null),
    (2, $cx$O fixo de 90 km/h, porque é o sinal permanente$cx$, false, $cx$O sinal fixo deixa de valer enquanto houver sinalização temporária: é ela que manda na zona de obras.$cx$),
    (3, $cx$O que te parecer mais adequado$cx$, false, $cx$Não é uma escolha: a sinalização temporária é obrigatória e prevalece.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.13
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.13$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Dentro de uma localidade, quando podes usar a buzina?$cx$, $cx$Código da Estrada, art. 22.º$cx$, $cx$Os sinais sonoros devem ser breves e só se usam em caso de perigo iminente. Fora das localidades, também se podem usar para avisar um condutor de que o vais ultrapassar e em curvas, cruzamentos e lombas de pouca visibilidade.$cx$, $cx$Dentro das localidades, durante a noite, os sinais sonoros são substituídos por sinais luminosos.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Só em caso de perigo iminente$cx$, true, null),
    (2, $cx$Para cumprimentar alguém que conheces$cx$, false, $cx$A buzina não serve para cumprimentar: só se usa em caso de perigo iminente.$cx$),
    (3, $cx$Para avisar que vais ultrapassar$cx$, false, $cx$Avisar que vais ultrapassar só é permitido fora das localidades. Dentro delas, a buzina é só para perigo iminente.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.14
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.14$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Numa zona de obras, há linhas amarelas pintadas no pavimento que não coincidem com as linhas brancas. Quais segues?$cx$, $cx$RST, art. 91.º, n.º 1; Código da Estrada, art. 7.º, n.º 2$cx$, $cx$As marcas rodoviárias da sinalização temporária têm o mesmo significado das outras, mas são amarelas. Como a sinalização temporária prevalece, são elas que deves seguir.$cx$, $cx$Nas obras, as vias de trânsito costumam ficar mais estreitas ou desviadas. Reduz a velocidade e segue as linhas amarelas com atenção.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$As amarelas: são as marcas da sinalização temporária$cx$, true, null),
    (2, $cx$As brancas: são as marcas definitivas$cx$, false, $cx$Enquanto durarem as obras, as marcas brancas que contrariem as amarelas deixam de valer.$cx$),
    (3, $cx$As que te parecerem mais seguras$cx$, false, $cx$Não é uma escolha: as marcas temporárias amarelas são obrigatórias.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.15
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.15$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-b$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um agente de trânsito, de frente para ti, levanta o braço na vertical com a palma da mão virada para ti. O que fazes?$cx$, $cx$RST, art. 103.º, alínea a); Código da Estrada, art. 7.º, n.º 3$cx$, $cx$O braço levantado verticalmente, com a palma da mão para a frente, manda parar o trânsito que vem de frente para o agente. As ordens dos agentes prevalecem sobre os sinais e as regras de trânsito.$cx$, $cx$Com o braço estendido na horizontal, o agente manda parar o trânsito que vem por trás dele. Se fizer os dois gestos ao mesmo tempo, manda parar o trânsito nos dois sentidos.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Paras$cx$, true, null),
    (2, $cx$Avanças com cuidado$cx$, false, $cx$Este gesto manda parar quem vem de frente para o agente. Só avanças quando ele te mandar avançar.$cx$),
    (3, $cx$Viras à direita$cx$, false, $cx$O gesto não indica direção: manda parar.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.16
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.16$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$A que distância mínima de um cruzamento podes parar ou estacionar?$cx$, $cx$Código da Estrada, art. 49.º, n.º 1, alínea b)$cx$, $cx$É proibido parar ou estacionar a menos de 5 m para um e outro lado dos cruzamentos, entroncamentos e rotundas.$cx$, $cx$Um carro parado mesmo na esquina obriga quem vira a abrir a curva e esconde os peões que vão atravessar.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$5 m$cx$, true, null),
    (2, $cx$2 m$cx$, false, $cx$2 m é pouco: um carro tão perto do cruzamento tapa a visibilidade e dificulta as manobras. O mínimo é 5 m.$cx$),
    (3, $cx$15 m$cx$, false, $cx$15 m não é a regra geral dos cruzamentos. O mínimo é 5 m para um e outro lado.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.17
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.17$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Junto a um sinal de paragem de autocarros, onde é proibido parar ou estacionar?$cx$, $cx$Código da Estrada, art. 49.º, n.º 1, alínea c)$cx$, $cx$É proibido parar ou estacionar a menos de 5 m para a frente e 25 m para trás dos sinais que indicam a paragem dos veículos de transporte coletivo de passageiros.$cx$, $cx$Se o autocarro não conseguir encostar, os passageiros têm de sair no meio da faixa de rodagem.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A menos de 5 m para a frente e 25 m para trás do sinal$cx$, true, null),
    (2, $cx$Só mesmo em frente ao sinal$cx$, false, $cx$A proibição abrange uma zona maior: 25 m antes do sinal, para o autocarro encostar, e 5 m depois, para sair.$cx$),
    (3, $cx$A menos de 50 m para cada lado do sinal$cx$, false, $cx$A zona proibida é de 25 m para trás e 5 m para a frente do sinal, não 50 m.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.18
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.18$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Dentro de uma localidade, numa rua sem lugares de estacionamento marcados, como estacionas?$cx$, $cx$Código da Estrada, art. 48.º, n.º 4$cx$, $cx$Dentro das localidades, a paragem e o estacionamento fazem-se nos locais destinados a esse fim. Na falta deles, fazem-se na faixa de rodagem, o mais próximo possível do respetivo limite direito, paralelamente a este e no sentido da marcha.$cx$, $cx$Deixa espaço para os outros veículos saírem e trava bem o carro, sobretudo em ruas inclinadas.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$O mais perto possível do limite direito da faixa, paralelamente a ele e no sentido da marcha$cx$, true, null),
    (2, $cx$Em qualquer lado, desde que não tapes entradas de garagem$cx$, false, $cx$Não basta não tapar garagens: o estacionamento faz-se junto ao limite direito, paralelo a ele e no sentido da marcha.$cx$),
    (3, $cx$No sentido contrário ao da marcha, se houver espaço$cx$, false, $cx$Estacionar em sentido contrário ao da marcha não é permitido nestas condições.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.19
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.19$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Fora das localidades, onde deves fazer a paragem e o estacionamento?$cx$, $cx$Código da Estrada, art. 48.º, n.º 3$cx$, $cx$Fora das localidades, a paragem e o estacionamento devem fazer-se fora das faixas de rodagem. Só quando isso não for possível se pode parar o mais perto possível do limite direito da faixa.$cx$, $cx$Procura uma área de descanso, uma berma larga ou um caminho lateral antes de parares.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Fora da faixa de rodagem$cx$, true, null),
    (2, $cx$Na faixa de rodagem, junto à berma$cx$, false, $cx$Fora das localidades, a regra é parar e estacionar fora da faixa de rodagem, porque os outros circulam mais depressa.$cx$),
    (3, $cx$Em qualquer lado, desde que ligues os quatro piscas$cx$, false, $cx$Os quatro piscas não tornam o local adequado: a paragem e o estacionamento fazem-se fora da faixa de rodagem.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 13.20
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$13.20$cx$, (select id from levels where school_id is null and ordem = 13 limit 1), $cx$Marcas, semáforos e estacionamento$cx$, 'conhecimento', null, $cx$I-c$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Podes estacionar à frente da entrada de uma garagem?$cx$, $cx$Código da Estrada, art. 50.º, n.º 1, alínea c)$cx$, $cx$É proibido estacionar nos lugares por onde se faça o acesso de pessoas ou veículos a propriedades, parques ou lugares de estacionamento.$cx$, $cx$Também é proibido estacionar em segunda fila e nos lugares reservados, por exemplo a pessoas com deficiência.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Não: é proibido estacionar nos acessos a propriedades e garagens$cx$, true, null),
    (2, $cx$Sim, por pouco tempo e com os quatro piscas ligados$cx$, false, $cx$Sair do carro e deixá-lo ali, mesmo por pouco tempo, é estacionar. Os quatro piscas não o tornam permitido.$cx$),
    (3, $cx$Sim, se a garagem estiver fechada$cx$, false, $cx$A garagem fechada pode abrir a qualquer momento: o acesso tem de estar sempre livre.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.1
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.1$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Qual é a idade mínima para obter a carta de condução de categoria B?$cx$, $cx$Regulamento da Habilitação Legal para Conduzir (Decreto-Lei n.º 138/2012), artigo a confirmar$cx$, $cx$Para a categoria B, a idade mínima é de 18 anos. Os 16 anos são a idade mínima da categoria B1, que é outra.$cx$, $cx$Podes começar a preparar-te antes, mas a carta de categoria B só é emitida a partir dos 18 anos.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$18 anos$cx$, true, null),
    (2, $cx$17 anos$cx$, false, $cx$Aos 17 anos ainda não se pode obter a carta de categoria B. A idade mínima é 18 anos.$cx$),
    (3, $cx$16 anos$cx$, false, $cx$16 anos é a idade mínima da categoria B1, não da categoria B.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.2
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.2$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Com a carta de categoria B, que automóveis podes conduzir?$cx$, $cx$Código da Estrada, art. 123.º (número a confirmar); Regulamento da Habilitação Legal para Conduzir$cx$, $cx$A categoria B habilita a conduzir automóveis com massa máxima autorizada não superior a 3500 kg e com lotação até 9 lugares, incluindo o do condutor.$cx$, $cx$Uma carrinha de 9 lugares com 3500 kg ou menos pode ser conduzida com a carta B; um miniautocarro de 12 lugares não pode.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Automóveis com massa máxima autorizada até 3500 kg, com lugar até 9 pessoas, incluindo o condutor$cx$, true, null),
    (2, $cx$Automóveis até 7500 kg$cx$, false, $cx$Acima de 3500 kg já são precisas outras categorias, como a C1 ou a C.$cx$),
    (3, $cx$Automóveis até 3500 kg, com lugar até 12 pessoas$cx$, false, $cx$O limite de lugares da categoria B é 9, incluindo o condutor. Para mais passageiros, são precisas as categorias D1 ou D.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.3
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.3$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quanto tempo dura o regime probatório de quem tira a primeira carta?$cx$, $cx$Código da Estrada, art. 122.º$cx$, $cx$O título de condução emitido a quem não estava habilitado a conduzir fica sujeito a regime probatório durante os três primeiros anos da sua validade.$cx$, $cx$Durante o regime probatório, o limite de álcool no sangue é 0,2 g/l, mais baixo do que o geral.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$3 anos$cx$, true, null),
    (2, $cx$1 ano$cx$, false, $cx$O regime probatório dura 3 anos, não 1.$cx$),
    (3, $cx$2 anos$cx$, false, $cx$O regime probatório já foi de 2 anos, mas passou a 3 anos em 2017.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.4
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.4$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Em regime probatório, o que leva ao cancelamento da carta de condução?$cx$, $cx$Código da Estrada, art. 130.º (número a confirmar)$cx$, $cx$O título em regime probatório é cancelado se o condutor for condenado por crime rodoviário, ou por uma contraordenação muito grave ou duas graves, praticadas nesse período. Para voltar a conduzir, tem de fazer novo exame e começa novo regime probatório.$cx$, $cx$Conduzir com 0,5 g/l de álcool no sangue em regime probatório é contraordenação muito grave: basta uma para perder a carta.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Um crime rodoviário, uma contraordenação muito grave ou duas graves$cx$, true, null),
    (2, $cx$Só um crime rodoviário$cx$, false, $cx$Não é só o crime: uma contraordenação muito grave ou duas graves também levam ao cancelamento.$cx$),
    (3, $cx$Três contraordenações leves$cx$, false, $cx$As contraordenações leves não levam ao cancelamento. O que conta são as graves, as muito graves e os crimes.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.5
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.5$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Com quantos pontos começa uma carta de condução?$cx$, $cx$Código da Estrada, art. 148.º$cx$, $cx$No sistema de carta por pontos, quem obtém a carta de condução recebe 12 pontos.$cx$, $cx$Podes consultar os teus pontos no Portal das Contraordenações Rodoviárias ou no gov.pt.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$12 pontos$cx$, true, null),
    (2, $cx$15 pontos$cx$, false, $cx$15 pontos é o máximo que se pode atingir ao ganhar pontos por bom comportamento, não o valor inicial.$cx$),
    (3, $cx$20 pontos$cx$, false, $cx$A carta começa com 12 pontos.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.6
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.6$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Quantos pontos perde, em regra, um condutor condenado por uma contraordenação muito grave?$cx$, $cx$Código da Estrada, art. 148.º$cx$, $cx$Em regra, uma contraordenação grave tira 2 pontos, uma muito grave tira 4 e um crime rodoviário tira 6. Algumas infrações, como as de álcool, têm valores próprios.$cx$, $cx$Conduzir com 0,8 a menos de 1,2 g/l de álcool no sangue é contraordenação muito grave, mas tira 5 pontos, mais do que a regra.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$4 pontos$cx$, true, null),
    (2, $cx$2 pontos$cx$, false, $cx$2 pontos é o valor habitual de uma contraordenação grave. A muito grave tira 4.$cx$),
    (3, $cx$6 pontos$cx$, false, $cx$6 pontos é o valor de um crime rodoviário. A contraordenação muito grave tira 4.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.7
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.7$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Passam 3 anos sem contraordenações graves, muito graves nem crimes rodoviários. O que acontece aos pontos?$cx$, $cx$Código da Estrada, art. 148.º$cx$, $cx$Ao fim de cada período de 3 anos sem contraordenações graves ou muito graves nem crimes rodoviários, o condutor ganha 3 pontos, até ao máximo de 15.$cx$, $cx$Na revalidação da carta, quem frequentar voluntariamente uma ação de formação de segurança rodoviária e não tiver crimes pode ganhar mais 1 ponto, até 16.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Ganhas 3 pontos, até ao máximo de 15$cx$, true, null),
    (2, $cx$Voltas automaticamente aos 12 pontos$cx$, false, $cx$Não há reposição automática nos 12: ganhas 3 pontos por cada período de 3 anos sem infrações, até 15.$cx$),
    (3, $cx$Nada: os pontos só se perdem$cx$, false, $cx$Os pontos também se ganham: 3 por cada 3 anos sem infrações graves, muito graves ou crimes.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.8
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.8$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Um condutor ficou com 3 pontos na carta. O que lhe acontece?$cx$, $cx$Código da Estrada, art. 148.º$cx$, $cx$Com 4 ou 5 pontos, o condutor tem de frequentar uma ação de formação de segurança rodoviária. Com 3 pontos ou menos, tem de fazer de novo a prova teórica do exame. Se faltar sem justificação ou reprovar, abre-se o processo de cassação.$cx$, $cx$A ação de formação e a nova prova teórica são pagas pelo condutor.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Tem de repetir a prova teórica do exame de condução$cx$, true, null),
    (2, $cx$A carta é logo cassada$cx$, false, $cx$A cassação só acontece com 0 pontos, ou se o condutor faltar ou reprovar na prova teórica a que é obrigado.$cx$),
    (3, $cx$Nada, enquanto tiver pontos$cx$, false, $cx$Mesmo com pontos, abaixo de certos valores há obrigações: formação com 4 ou 5 pontos, prova teórica com 3 ou menos.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.9
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.9$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$O que acontece quando um condutor fica com 0 pontos?$cx$, $cx$Código da Estrada, art. 148.º$cx$, $cx$Com 0 pontos, o título de condução é cassado e o condutor fica impedido de obter nova carta durante 2 anos. Depois disso, tem de fazer novo exame de condução.$cx$, $cx$Em dez anos de carta por pontos, alguns milhares de condutores ficaram sem carta por terem chegado aos 0 pontos.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$A carta é cassada e fica 2 anos sem poder obter uma nova$cx$, true, null),
    (2, $cx$Paga uma coima e recupera os pontos$cx$, false, $cx$Não há forma de comprar os pontos de volta: com 0 pontos, a carta é cassada.$cx$),
    (3, $cx$Só tem de frequentar uma ação de formação$cx$, false, $cx$A ação de formação é para quem fica com 4 ou 5 pontos. Com 0 pontos, a carta é cassada.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

-- 14.10
with q as (
  insert into questions (codigo, level_id, tema, tipo, tipo_cena, unidade)
  select $cx$14.10$cx$, (select id from levels where school_id is null and ordem = 14 limit 1), $cx$Diversos e o veículo$cx$, 'conhecimento', null, $cx$VI$cx$
  on conflict (codigo) do nothing
  returning id),
v as (
  insert into question_versions (question_id, numero, enunciado, artigo, regra, exemplo, estado)
  select id, 1, $cx$Como se classificam as contraordenações rodoviárias?$cx$, $cx$Código da Estrada, art. 136.º (número a confirmar)$cx$, $cx$As contraordenações rodoviárias classificam-se em leves, graves e muito graves. As graves e as muito graves podem ter, além da coima, a sanção acessória de inibição de conduzir e tiram pontos da carta.$cx$, $cx$Os crimes rodoviários, como conduzir com 1,2 g/l ou mais de álcool, não são contraordenações: são julgados em tribunal e têm penas próprias.$cx$, 'em_revisao' from q
  returning id),
o as (
  insert into options (version_id, ordem, texto, correta, explicacao)
  select v.id, x.ordem, x.texto, x.correta, x.explicacao from v, (values
    (1, $cx$Leves, graves e muito graves$cx$, true, null),
    (2, $cx$Simples e agravadas$cx$, false, $cx$A classificação das contraordenações rodoviárias é em leves, graves e muito graves.$cx$),
    (3, $cx$Só graves e muito graves$cx$, false, $cx$Também há contraordenações leves: são as que a lei não classifica como graves nem como muito graves.$cx$)) as x(ordem, texto, correta, explicacao)
  returning id)
select count(*) from v, o;

