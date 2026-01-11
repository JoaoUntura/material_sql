--Views

--View -> tabela virtual criada apartir de uma query sql. Toda vez que a view é consultada como uma tabela, a query é rodada novamente

create view estudo.view_total_pedidos as
select pedido.id as pedido_id, pedido.data_pedido, array_agg(produto.nome) as produtos, sum( ip.quantidade * ip.preco_unitario) as total_pedido, c.id as cliente_id, c.nome as cliente
from estudo.itens_pedido ip
join estudo.pedidos pedido on ip.pedido_id = pedido.id
join estudo.produtos produto on ip.produto_id = produto.id
join estudo.clientes c on pedido.cliente_id = c.id
group by pedido.id, c.id;

-- Mesma coisa que rodar a query novamente, porem podemos trata-la como uma tabela, mesmo sendo virtual
select * from estudo.view_total_pedidos;
select v.cliente, v.total_pedido from estudo.view_total_pedidos v;

--E ate realizar querys mais complexas em cima

select v.pedido_id, v.total_pedido,  sum(v.total_pedido) over() as faturamento, 
round((v.total_pedido / sum(v.total_pedido) over()), 2) * 100 as participacao
from estudo.view_total_pedidos v
order by participacao desc;

--Materalized view -> tabela FISICA em DISCO criada a partir de uma quey sql. toda vez que é consultada, retornara os dados do ultimo refresh
--refresh - roda a query novamente e atualiza a tabela da materalizes
-- mais performatica pois evita rodar novas queries, porem exige refresh constante para dados atualizados
create MATERIALIZED view estudo.materalized_view_total_pedidos as
select pedido.id as pedido_id, pedido.data_pedido, array_agg(produto.nome) as produtos, sum( ip.quantidade * ip.preco_unitario) as total_pedido, c.id as cliente_id, c.nome as cliente
from estudo.itens_pedido ip
join estudo.pedidos pedido on ip.pedido_id = pedido.id
join estudo.produtos produto on ip.produto_id = produto.id
join estudo.clientes c on pedido.cliente_id = c.id
group by pedido.id, c.id;

--Como uma tabela normal
select * from estudo.materalized_view_total_pedidos mvtp;

--Após essas inserções a materalizes view vai estar desatualizada
insert into estudo.pedidos("cliente_id", "data_pedido", "status") values (1, CURRENT_DATE, 'FINALIZADO') returning id;

insert into estudo.itens_pedido("pedido_id", "produto_id", "quantidade", "preco_unitario") 
values( 13, 1, 2, (select p.preco from estudo.produtos p where p.id = 1) )
returning  *;

--Atualizada pois roda query tota vez, trazendo os dados novos
select * from estudo.view_total_pedidos vtp;

--Desatualizada pois ultimo refresh foi anterior a inserção
select * from estudo.materalized_view_total_pedidos mvtp;

--Atualizando-a com os dados novos, rodando novamente a query
refresh materialized view estudo.materalized_view_total_pedidos;

--Atualizada
select * from estudo.materalized_view_total_pedidos mvtp;


--Indices nas materialized views -> uteis para melhorar performance assim como em toda tabela fisica
create unique index on estudo.materalized_view_total_pedidos(pedido_id);
create index on estudo.materalized_view_total_pedidos(cliente_id);


--Estratégias de refresh (CONCURRENTLY) -> permite que leituras continuem acontecendo durante a atualização:
--Necessita de pelo menos um unique index na mview
refresh materialized view CONCURRENTLY estudo.materalized_view_total_pedidos;



