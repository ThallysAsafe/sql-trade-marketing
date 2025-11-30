-- 1. CRIAR TABELA PRODUTOS
CREATE TABLE tb_lista_desejos (
    id_produto INT,
    nome_produto VARCHAR(100),
    preco_alvo DECIMAL(10,2),
    marca VARCHAR(50)
);

-- 2. INSERIR PRODUTOS
INSERT INTO tb_lista_desejos (id_produto, nome_produto, preco_alvo, marca) VALUES (1, 'iPhone 15 Pro', 6500.00, 'Apple');
INSERT INTO tb_lista_desejos (id_produto, nome_produto, preco_alvo, marca) VALUES (2, 'Smart TV 50 4K', 2200.00, 'Samsung');
INSERT INTO tb_lista_desejos (id_produto, nome_produto, preco_alvo, marca) VALUES (3, 'Geladeira Frost Free', 3500.00, 'Brastemp');

-- 3. CRIAR TABELA ESTOQUE (PARA O JOIN)
CREATE TABLE tb_estoque (
    id_produto INT,
    loja VARCHAR(50),
    quantidade INT
);

-- 4. INSERIR DADOS NO ESTOQUE
INSERT INTO tb_estoque (id_produto, loja, quantidade) VALUES (1, 'Loja Centro', 10);
INSERT INTO tb_estoque (id_produto, loja, quantidade) VALUES (1, 'Site', 50);
INSERT INTO tb_estoque (id_produto, loja, quantidade) VALUES (2, 'Loja Centro', 5);

-- 5. FAZER O JOIN (CRUZAR AS DUAS TABELAS)
SELECT tb_lista_desejos.nome_produto, tb_estoque.loja, tb_estoque.quantidade
FROM tb_lista_desejos
INNER JOIN tb_estoque ON tb_lista_desejos.id_produto = tb_estoque.id_produto;

-- 6. DELETAR UM ITEM
DELETE FROM tb_lista_desejos
WHERE id_produto = 2;

-- 7. APAGAR AS TABELAS
DROP TABLE tb_lista_desejos;
DROP TABLE tb_estoque;