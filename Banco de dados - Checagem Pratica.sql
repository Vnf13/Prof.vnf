-- ============================================
-- BANCO DE DADOS: ECOMMERCE
-- Atividade: Trigger e redundância controlada
-- SGBD: MySQL
-- ============================================


DROP DATABASE IF EXISTS Ecommerce;
CREATE DATABASE Ecommerce;
USE Ecommerce;


-- ============================================
-- 1. TABELA CLIENTE
-- ============================================


CREATE TABLE Cliente (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),
    cpf VARCHAR(14) UNIQUE,
    total_compras_acumulado DECIMAL(12,2) DEFAULT 0.00
);


-- ============================================
-- 2. TABELA ITENS
-- ============================================


CREATE TABLE Itens (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    descricao VARCHAR(100) NOT NULL,
    preco DECIMAL(10,2) NOT NULL
);


-- ============================================
-- 3. TABELA PEDIDO
-- ============================================


CREATE TABLE Pedido (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    id_cliente INT NOT NULL,
    data_pedido DATE NOT NULL,
    valor_total DECIMAL(12,2) NOT NULL,
    status VARCHAR(20) NOT NULL,


    FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)
);


-- ============================================
-- 4. TABELA ITENS_PEDIDO
-- ============================================


CREATE TABLE Itens_pedido (
    id_pedido INT NOT NULL,
    id_item INT NOT NULL,
    quantidade INT NOT NULL,


    PRIMARY KEY (id_pedido, id_item),


    FOREIGN KEY (id_pedido)
        REFERENCES Pedido(id_pedido),


    FOREIGN KEY (id_item)
        REFERENCES Itens(id_item)
);


-- ============================================
-- 5. INSERÇÃO DE CLIENTES
-- ============================================


INSERT INTO Cliente
(nome, telefone, cpf) VALUES
('João Silva', '34999990001', '111.111.111-11'),
('Maria Oliveira', '34999990002', '222.222.222-22'),
('Pedro Santos', '34999990003', '333.333.333-33'),
('Ana Costa', '34999990004', '444.444.444-44'),
('Carlos Souza', '34999990005', '555.555.555-55'),
('Juliana Lima', '34999990006', '666.666.666-66'),
('Roberto Alves', '34999990007', '777.777.777-77'),
('Fernanda Rocha', '34999990008', '888.888.888-88'),
('Lucas Martins', '34999990009', '999.999.999-99'),
('Camila Ferreira', '34999990010', '123.456.789-00');


-- ============================================
-- 6. INSERÇÃO DE ITENS
-- ============================================


INSERT INTO Itens (descricao, preco) VALUES
('Notebook', 3500.00),
('Mouse', 50.00),
('Teclado', 120.00),
('Monitor', 950.00),
('Impressora', 780.00),
('Headset', 180.00),
('Webcam', 220.00),
('Pen Drive 32GB', 35.00),
('HD Externo', 450.00),
('Cadeira Gamer', 1200.00),
('Smartphone', 2200.00),
('Tablet', 1500.00),
('Caixa de Som', 250.00),
('Roteador Wi-Fi', 180.00),
('Microfone', 320.00);


-- ============================================
-- 7. INSERÇÃO DE PEDIDOS
-- ============================================


INSERT INTO Pedido
(id_cliente, data_pedido, valor_total, status) VALUES
(1, '2026-01-10', 3550.00, 'Finalizado'),
(2, '2026-01-12', 1070.00, 'Finalizado'),
(3, '2026-01-15', 2235.00, 'Finalizado'),
(1, '2026-02-01', 960.00, 'Finalizado'),
(4, '2026-02-05', 1250.00, 'Pendente'),
(5, '2026-02-10', 400.00, 'Finalizado'),
(6, '2026-02-15', 1750.00, 'Finalizado'),
(2, '2026-02-20', 180.00, 'Cancelado'),
(7, '2026-03-01', 485.00, 'Finalizado'),
(8, '2026-03-05', 570.00, 'Finalizado'),
(9, '2026-03-10', 1000.00, 'Pendente'),
(10, '2026-03-15', 2420.00, 'Finalizado'),
(3, '2026-03-20', 1230.00, 'Finalizado'),
(5, '2026-03-25', 1380.00, 'Finalizado'),
(1, '2026-04-01', 3500.00, 'Pendente');


-- ============================================
-- 8. INSERÇÃO DOS ITENS DOS PEDIDOS
-- ============================================


INSERT INTO Itens_pedido
(id_pedido, id_item, quantidade) VALUES
(1, 1, 1),
(1, 2, 1),
(2, 4, 1),
(2, 3, 1),
(3, 11, 1),
(3, 8, 1),
(4, 5, 1),
(4, 2, 1),
(5, 10, 1),
(6, 7, 1),
(6, 14, 1),
(7, 12, 1),
(7, 13, 1),
(8, 6, 1),
(9, 9, 1),
(9, 8, 1),
(10, 15, 1),
(10, 13, 1),
(11, 4, 1),
(11, 2, 1),
(12, 11, 1),
(12, 7, 1),
(13, 5, 1),
(13, 9, 1),
(14, 10, 1),
(14, 6, 1),
(15, 1, 1);


-- ============================================
-- 9. INICIALIZAÇÃO DO TOTAL ACUMULADO
-- Considera somente pedidos finalizados
-- ============================================


UPDATE Cliente C
SET total_compras_acumulado = (
    SELECT COALESCE(SUM(P.valor_total), 0)
    FROM Pedido P
    WHERE P.id_cliente = C.id_cliente
      AND P.status = 'Finalizado'
);


-- ============================================
-- 10. TRIGGER PARA UPDATE DO PEDIDO
-- ============================================


DELIMITER $$


CREATE TRIGGER trg_atualizar_total_cliente
AFTER UPDATE ON Pedido
FOR EACH ROW
BEGIN


    -- Atualiza o cliente relacionado ao pedido
    UPDATE Cliente
    SET total_compras_acumulado = (
        SELECT COALESCE(SUM(valor_total), 0)
        FROM Pedido
        WHERE id_cliente = NEW.id_cliente
          AND status = 'Finalizado'
    )
    WHERE id_cliente = NEW.id_cliente;


    -- Caso o pedido tenha sido transferido
    -- para outro cliente, atualiza também o anterior
    IF OLD.id_cliente <> NEW.id_cliente THEN


        UPDATE Cliente
        SET total_compras_acumulado = (
            SELECT COALESCE(SUM(valor_total), 0)
            FROM Pedido
            WHERE id_cliente = OLD.id_cliente
              AND status = 'Finalizado'
        )
        WHERE id_cliente = OLD.id_cliente;


    END IF;


END$$


DELIMITER ;


-- ============================================
-- 11. CONSULTA PARA VERIFICAR OS TOTAIS
-- ============================================


SELECT
    id_cliente,
    nome,
    total_compras_acumulado
FROM Cliente;


-- ============================================
-- 12. TESTE DA TRIGGER
-- ============================================


-- Antes da alteração:
SELECT * FROM Cliente WHERE id_cliente = 1;


-- Altera o valor do pedido 1:
UPDATE Pedido
SET valor_total = 4000.00
WHERE id_pedido = 1;


-- Depois da alteração:
SELECT * FROM Cliente WHERE id_cliente = 1;


-- ============================================
-- 13. TESTE DE ALTERAÇÃO DO STATUS
-- ============================================


-- Cancela um pedido que estava finalizado:
UPDATE Pedido
SET status = 'Cancelado'
WHERE id_pedido = 4;


-- Verifica novamente o total acumulado:
SELECT
    nome,
    total_compras_acumulado
FROM Cliente;


-- ============================================
-- FIM DO SCRIPT
-- ============================================


--Questão 1:


    UPDATE Cliente
    SET total_compras_acumulado = (
        SELECT SUM(valor_total)
        FROM Pedido
        WHERE id_cliente = Pedido.id_cliente
    )
    WHERE id_cliente = Pedido.id_cliente;