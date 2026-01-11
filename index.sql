--Índices no PostgreSQL

--Um index é uma estrutura de dados separada armazenada em disco (ou memória).
/*
 * Quando você cria um index, o PostgreSQL:

Cria arquivos físicos no disco para armazenar essa estrutura
Mantém uma cópia organizada e estruturada dos dados da coluna indexada
Adiciona ponteiros para as linhas originais na tabela

Quando não usar?
-- Tabelas muito pequenas (< 1000 linhas)
-- Colunas com poucos valores distintos (ex: boolean)
-- Colunas que sofrem muitos UPDATEs
-- Índices que nunca são usados (verificar com pg_stat_user_indexes)

 */

--Criação Básica:

--Index Simples
create index idx_cidade on estudo.clientes(cidade);

--Index composto -> orderm crescente na ordenação, logo primeiras colunas são prioridade
create index idx_nome_email on estudo.clientes(nome, email);

--Index Unique-> previne duplicação
create unique index idx_email on estudo.clientes(email);

--Index parcial -> cobre apenas uma parte da tabela, usando where;
create index idx_status_finalizado on estudo.pedidos(status) where pedidos.status = 'FINALIZADO';
-- função/expressão
CREATE INDEX idx_email_lower ON estudo.clientes(LOWER(email));

--Em substring
CREATE INDEX idx_ano_pedido ON estudo.pedidos(EXTRACT(YEAR FROM data_pedido));

--Usando CONCURRENTLY
--Cria índice SEM bloquear escritas (mais lento, mas não trava produção)
CREATE INDEX CONCURRENTLY idx_cidade ON estudo.clientes(cidade);

--Index Clusterizado

-- Reorganizar fisicamente uma tabela baseada em um índice existente
--Index normal
create index idx_cluster_data_pedido on estudo.pedidos(data_pedido);

--Clusterizar tabela usando o index;
cluster estudo.pedidos using idx_cluster_data_pedido;

-- Ou simplesmente (se já foi clusterizada antes)
cluster estudo.pedidos;
ANALYZE estudo.pedidos


--Não é automático 

insert into estudo.pedidos("cliente_id", "data_pedido", "status") values(2, '2025-01-04', 'FINALIZADO');

--Nova inserção não esta seguindo ordem do cluster
select * from estudo.pedidos;

--Tabela é reorganizada, agora segue ordem fisica
cluster estudo.pedidos;


/* CLUSTER no PostgreSQL é uma operação pontual. 
Depois que você clusteriza, novas inserções e atualizações NÃO mantêm automaticamente a ordem física. 
Com o tempo, a tabela vai ficando "desorganizada" novamente.
Para manter a clusterização:

Você precisa executar CLUSTER periodicamente (manualmente ou via script)
Ou usar VACUUM FULL, que também reorganiza mas é mais pesado
O comando bloqueia a tabela */

--Estrura de Indexes

-- B-tree (Índice Padrão)
--Estrutura de árvore balanceada
/*
 Quando usar:
 
Comparações: =, <, <=, >, >= 
BETWEEN e IN
ORDER BY
Busca prefixo em strings (com LIKE 'texto%')*/

create index idx_data_pedido on estudo.pedidos(data_pedido);
explain select * from estudo.pedidos p where p.data_pedido <= CURRENT_TIMESTAMP order by p.data_pedido desc;
explain select * from estudo.pedidos p where p.data_pedido between '2025-01-01' and '2025-01-10';

create index idx_total_pedidos on estudo.materalized_view_total_pedidos(total_pedido);
explain select * from estudo.materalized_view_total_pedidos mvtp where mvtp.total_pedido >= 200;
 

--Hash
--Tabela hash, otimizada apenas para igualdade exata.

/*Quando usar:

APENAS comparações de igualdade (=)
Dados que não precisam ser ordenados
Pode ser mais rápido que B-tree para igualdade simples*/
create index idx_user_email on estudo.clientes using hash(email);
explain select * from estudo.clientes c where c.email = 'joao@email.com';


--GIN (Generalized Inverted Index)
--Índice invertido, ideal para valores que contêm múltiplos elementos.

/*Quando usar:
Arrays
JSONB
Full-text search (tsvector)
Busca de elementos dentro de coleções*/

select * from estudo.materalized_view_total_pedidos mvtp;

--Arrays
create index idx_gin_produtos on estudo.materalized_view_total_pedidos using gin(produtos);
explain  select * from estudo.materalized_view_total_pedidos m where m.produtos @> ARRAY[cast('Headset' as varchar), cast('Notebook' as varchar)];

--JSONB
CREATE INDEX idx_usuarios_dados ON usuarios USING GIN(dados_json);
SELECT * FROM usuarios WHERE dados_json @> '{"cidade": "São Paulo"}';

-- Para Full-text search
CREATE INDEX idx_artigos_busca ON artigos USING GIN(to_tsvector('portuguese', conteudo));
SELECT * FROM artigos WHERE to_tsvector('portuguese', conteudo) @@ to_tsquery('postgresql');


--GiST (Generalized Search Tree)
--Estrutura flexível para diferentes tipos de dados e operadores.

/*Quando usar:

Dados geométricos (PostGIS)
Full-text search (alternativa ao GIN, mais rapido pra escrita)
Ranges
Busca por proximidade*/
CREATE INDEX idx_localizacoes_geo ON localizacoes USING GIST(coordenadas);
SELECT * FROM localizacoes WHERE ST_DWithin(coordenadas, ponto, 1000);

-- Para ranges
CREATE INDEX idx_reservas_periodo ON reservas USING GIST(periodo);
SELECT * FROM reservas WHERE periodo && '[2024-01-01, 2024-01-31]'::daterange;

-- Para busca de texto (menor que GIN, mas atualiza mais rápido)
CREATE INDEX idx_documentos_busca ON documentos USING GIST(to_tsvector('portuguese', texto));


--BRIN (Block Range Index)
/*Quando usar:

Excelente para dados com ordenação natural (timestamps, IDs sequenciais)
Muito menor que B-tree, ideal para tabelas enormes, como logs que sao inseridos por tempo
Funciona bem quando dados são inseridos cronologicamente
*/
CREATE INDEX idx_brin_data ON logs USING BRIN(data_hora);


-- Manutenção de Índices

--Estastisticas de indices
-- Verificar tamanho dos índices
--Uso de indices
SELECT schemaname as schema, 
relname as tabela, 
indexrelname as index,
idx_scan as usos, 
idx_tup_read as linhas_lidas,
idx_tup_fetch as linhas_buscadas,
pg_size_pretty(pg_relation_size(indexrelid)) as tamanho
FROM pg_stat_user_indexes 
ORDER BY pg_relation_size(indexrelid) DESC;

-- DROP de índices não utilizados
drop index estudo.idx_cidade;

---- Reconstruir índice corrompido/inchado
REINDEX INDEX estudo.idx_user_email;
REINDEX TABLE estudo.clientes;


--FillFactor
/*Sem fillfactor (padrão = 90% ou 100%)
  Com fillfactor = 70% você reserva espaço vazio de propósito, 
  evitando que em UPDATES dados tenham que ser fragmentados entre pages

-Usar em colunas com muitos UPDATEs

Trade-offs do fillfactor:
UPDATEs não fragmentam porém Índice 30% maior, mais páginas para ler
 */

create index idx_nome_fillfactor on estudo.clientes(nome) with (fillfactor = 70);


--EXPLAIN e EXPLAIN ANALYZE

--EXPLAIN (Plano de Execução)
--Mostra como o PostgreSQL PLANEJA executar a query (sem executar)
explain select * from estudo.pedidos p where p.data_pedido < '2025-01-10';

/*
 Observar:

Seq Scan = varredura completa (ruim para tabelas grandes)
Index Scan = usando índice (bom)
cost = estimativa de custo (menor é melhor)
rows = linhas estimadas
 */

--EXPLAIN ANALYZE (Execução Real)
explain analyze select * from estudo.pedidos p where p.data_pedido < '2025-01-10';

/*
Observar:
actual time = tempo real de execução
rows estimado vs real = se muito diferente, pode precisar de ANALYZE
Planning Time vs Execution Time
Index Cond = condição que usou o índice*/


--Flags Úteis do EXPLAIN
explain (analyze, buffers, verbose, costs, timing) select * from estudo.pedidos p where p.data_pedido < '2025-01-10';

-- BUFFERS: mostra uso de cache
-- VERBOSE: mais informações
-- COSTS: mostra custos (padrão: true)
-- TIMING: mostra tempo (padrão: true no ANALYZE)



--ANALYZE
/*
 O comando ANALYZE sozinho (sem EXPLAIN) atualiza as estatísticas da tabela que o PostgreSQL 
 usa para decidir como executar queries da forma mais eficiente.
 */
analyze estudo.pedidos;










