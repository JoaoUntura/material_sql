
--INNER JOIN OU SÓ JOIN- somente registros batendo nas duas tabelas
select p.id, c.nome, p.status from estudo.pedidos p inner join estudo.clientes c on p.cliente_id = c.id;

--LEFT JOIN - retorna todos os registros da tabela a ESQUERDA, mesmo que nao tenha relaçao encontrada com a direita
select ip.id, p.nome, ip.quantidade from estudo.itens_pedido ip left join estudo.produtos p on ip.produto_id = p.id;

--RIGHT JOIN - retorna todos os registros da tabela a DIREITA, mesmo que nao tenha relaçao encontrada com a esquerda
select ip.id, p.nome, ip.quantidade from estudo.itens_pedido ip right join estudo.produtos p on ip.produto_id = p.id;

--FULL OUTER JOIN - retorna tudo das duas tabelas, idenpendente se relação foi encontrada ou nao
select ip.id, p.status, ip.quantidade from estudo.itens_pedido ip full outer join estudo.pedidos p on ip.pedido_id  = p.id;

--O CROSS JOIN produz o produto cartesiano de duas tabelas, ou seja, combina cada linha da primeira tabela com cada linha da segunda tabela.
--Se a Tabela A tem 5 linhas e a Tabela B tem 3 linhas, o resultado terá 15 linhas (5 × 3)
--Não usa condição de junção (ON)
--Útil para gerar todas as combinações possíveis
select p.id, c.nome from estudo.pedidos p cross join estudo.clientes c;

--O SELF JOIN é quando uma tabela é combinada com ela mesma
--Requer usar aliases diferentes para distinguir as "duas versões" da mesma tabela
/* SELECT f1.nome AS funcionario, f2.nome AS gerente
FROM funcionarios f1
LEFT JOIN funcionarios f2 ON f1.gerente_id = f2.id; */

--JOINS MULTIPLOS - combinação de multiplas tabelas com joins
select c.nome, pedido.data_pedido, pedido.status, produto.nome, produto.preco, ip.quantidade, (produto.preco * ip.quantidade) as total from estudo.itens_pedido ip
left join estudo.produtos produto on ip.produto_id = produto.id
left join estudo.pedidos pedido on ip.pedido_id = pedido.id
left join estudo.clientes c on pedido.cliente_id = c.id