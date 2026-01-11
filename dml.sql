--DML (Data Manipulation Language)


--select
select * from estudo.clientes;
select * from estudo.pedidos;
select * from estudo.produtos;
select * from estudo.itens_pedido;

--select distinc, para valores unicos
select distinct cidade from estudo.clientes;

--where, para filtar valores
select * from estudo.clientes where cidade = 'São Paulo';

--Operadores de comparação (=, !=, <, >, <=, >=)
select * from estudo.itens_pedido ip where ip.preco_unitario >= 1000;

--Operadores lógicos (AND, OR, NOT)
select * from estudo.itens_pedido where preco_unitario > 100 and quantidade = 2;

--IN operator, lista de possiveis valores
select * from estudo.clientes where cidade in ('São Paulo', 'Campinas');

--BETWEEN operator para range de valores
select * from estudo.pedidos where data_pedido between '2025-01-04' and '2025-01-08';

--LIKE e ILIKE, procurar por padroes em colunas
select id, nome from estudo.produtos where nome ilike '%mo%' or nome like '%o';--Tem mo no nome, sem case sensitive, ou termina com o.

--IS NULL, IS NOT NULL, procurar por valores nulos ou não nulos
select * from estudo.clientes where nome is not null;

--ORDER BY (ASC, DESC), ordenar dados ascendente ou descendente
select * from estudo.pedidos order by data_pedido desc;

--LIMIT e OFFSET, limita quandos dados retornam e começa query a partir de um numero de linhas;
select * from estudo.pedidos limit 5; -- retona só 5
select * from estudo.pedidos order by data_pedido desc offset 5;--começa a apartir do 6 elemento
--usados para paginação
--page 1 ->  offset = page - 1 * limit
select * from estudo.pedidos order by data_pedido desc offset 0 limit 5;
--page 2 ->  offset = page - 1 * limit
select * from estudo.pedidos order by data_pedido desc offset 5 limit 5;

--RETURNING clause, retorna dados modificados
insert into estudo.produtos("nome", "preco", "estoque") values ('Monitor 165hz', 1500.99, 200), ('Mouse Pad', 50, 400)
returning id, nome;


--Funções de string (CONCAT, UPPER, LOWER, TRIM, LENGTH, SUBSTRING)
select CONCAT(estudo.clientes.nome, ' - ' , estudo.clientes.email) as name_email from estudo.clientes;
select UPPER(estudo.produtos.nome) from estudo.produtos;
select LOWER(p.nome) from estudo.produtos p;
select c.nome, LENGTH(c.nome) as tamanho_nome from estudo.clientes c where LENGTH(c.nome) > 5; --comprimento de string
select c.nome, substring(c.nome, 1, 1) as letra_inicial from estudo.clientes c; --string, inicio, quantos chars


--Funções numéricas (ROUND, CEIL, FLOOR, ABS, MOD)
select p.nome, round(p.preco, 1) as preco_arredondado from estudo.produtos p where p.id = 9;

select p.nome, ceil(p.preco) as preco_pra_cima from estudo.produtos p where p.id = 9;

select p.nome, floor(p.preco) as preco_pra_baixo from estudo.produtos p where p.id = 9;

--Funções de data (NOW, CURRENT_DATE, EXTRACT, DATE_TRUNC, AGE)
select NOW() as agora, p.data_pedido  from estudo.pedidos p;
select CURRENT_DATE as data_atual, p.data_pedido  from estudo.pedidos p where p.data_pedido < CURRENT_DATE;
select extract(month from p.data_pedido) as mes, extract(day from p.data_pedido) as dia, p.data_pedido from estudo.pedidos p;
select DATE_TRUNC('day', NOW()) as dia_arrendondado_pra_baixo;
select p.data_pedido, now() as hoje, age(now(), p.data_pedido) as tempo_ultimo_pedido from estudo.pedidos p;

--CAST() converter tipos
select p.preco, cast(p.preco as text) as preco_em_texto from estudo.produtos p;


--COALESCE() - retorna o primeiro valor nao null
--podemos usar em coluna, para caso null, passamos valor como fallback
select p.id, p.cliente_id, p.data_pedido, COALESCE(p.status, 'Status não definido') from estudo.pedidos p;


--CASE WHEN - switch do sql
select p.nome, p.estoque,
case 
	when p.estoque <= 10 then 'ESTOQUE BAIXO'
	when p.estoque > 10 and p.estoque <= 30 then 'ESTOQUE PROXIMO DE BAIXO'
	when p.estoque >= 200 then 'ESTOQUE MUITO ALTO'
	else 'ESTOQUE NORMAL'
end as nivel_estoque
from estudo.produtos p
order by p.estoque asc;



