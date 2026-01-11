create schema estudo;

CREATE TABLE estudo.clientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    cidade VARCHAR(50),
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE estudo.produtos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    preco NUMERIC(10,2) NOT NULL,
    estoque INT NOT NULL
);

CREATE TABLE estudo.pedidos (
    id SERIAL PRIMARY KEY,
    cliente_id INT REFERENCES estudo.clientes(id),
    data_pedido DATE NOT NULL,
    status VARCHAR(20)
);

CREATE TABLE estudo.itens_pedido (
    id SERIAL PRIMARY KEY,
    pedido_id INT REFERENCES estudo.pedidos(id),
    produto_id INT REFERENCES estudo.produtos(id),
    quantidade INT NOT NULL,
    preco_unitario NUMERIC(10,2) NOT NULL
);

/*
Principais tipos de Constraints:
PRIMARY KEY (Chave Primária): Identifica cada registro de forma única na tabela, sendo obrigatória (NOT NULL) e com valores únicos. 
FOREIGN KEY (Chave Estrangeira): Liga duas tabelas, garantindo que os valores de uma coluna correspondam a valores válidos na chave primária de outra tabela, mantendo a integridade referencial. 
UNIQUE (Único): Garante que todos os valores em uma coluna sejam diferentes, permitindo apenas um valor por coluna, exceto NULL. 
NOT NULL (Não Nulo): Impede que uma coluna receba valores nulos (vazios). 
CHECK (Verificação): Define uma condição que os dados devem cumprir (ex: salário > 0), controlando os valores permitidos. 
DEFAULT (Padrão): Define um valor padrão para uma coluna, usado caso nenhum outro valor seja fornecido na inserção. */