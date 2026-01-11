
--COUNT, SUM, AVG, MIN, MAX

select COUNT(p.id) quantidade_pedido from estudo.pedidos p;

select SUM((ip.quantidade * ip.preco_unitario)) as faturamento from estudo.itens_pedido ip;

select avg(p.preco) as preco_medio from estudo.produtos p;

select MIN(p.preco) as produto_mais_barato from estudo.produtos p;

select MAX((ip.quantidade * ip.preco_unitario)) as maior_venda from estudo.itens_pedido ip;

--GROUP BY - agrupa linhas por coluna ou mais;
select extract(year from p.data_pedido) ano, COUNT(p.id) numero_pedidos from estudo.pedidos p group by extract(year from p.data_pedido);

select ip.pedido_id, sum( (ip.preco_unitario * ip.quantidade )) as total_pedido, array_agg(ip.produto_id ) as produtos 
from estudo.itens_pedido ip group by ip.pedido_id order by ip.pedido_id asc;

--multiplas cols
select count(p.id) as num_pedidos, p.cliente_id, p.status from estudo.pedidos p group by p.cliente_id, p.status; 

--HAVING clause -> where em agrupaçoes
select count(p.id) num_pedidos, p.data_pedido from estudo.pedidos p group by p.data_pedido 
having p.data_pedido > '2025-01-05';

--Agregações com DISTINCT
select count(distinct ip.produto_id) from estudo.itens_pedido ip;

--Window Functions (Funções de Janela) --permitem calcular valores relacionados a outras linhas sem colapsar o resultado como o GROUP BY faz
--função() OVER ( PARTITION BY coluna1  -- divide em grupos (opcional) , ORDER BY coluna2 -- ordena dentro de cada grupo, ROWS/RANGE ...-- define a "janela" (opcional))
--over() - tudo, os argumentos servem justamente para filtar 

--Partition by - divide o resultado da query em grupos por aquela coluna e realiza funções sobre esse grupo
select p.id, p.cliente_id, p.data_pedido, count(*) over (partition by p.cliente_id ) as total_compras from estudo.pedidos p;

select ip.id, ip.produto_id, ip.quantidade, ip.pedido_id,  ip.preco_unitario,
sum((ip.preco_unitario * ip.quantidade)) over (partition by ip.pedido_id) as total_pedido --mesma coisa que sum() group by , só que sem quebrar query normal
from estudo.itens_pedido ip;

--RANK() e DENSE_RANK() - Ranking com empates
select p.id, p.nome, rank() over(order by p.preco desc) as rank_preco from estudo.produtos p;

--ROW_NUMBER() -- qual o numero da row seguindo uma order
select p.id, p.nome, p.preco, ROW_NUMBER() OVER(order by p.preco desc) as rank_preco from estudo.produtos p;

--RANKEANDO PEDIDOS MAIS RECENTES -> pode ser usado pra cursor pagination
select p.id, p.data_pedido, p.cliente_id, ROW_NUMBER() over(order by p.data_pedido desc) as posicao_na_orderm from estudo.pedidos p;

--FIRST_VALUE(), LAST_VALUE() primeiro ou ultimo valor
select p.id, p.nome, p.preco, first_value(p.nome) over (order by p.preco desc) as produto_mais_caro from estudo.produtos p;





