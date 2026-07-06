-- =========================================================
-- 1. CREACIÓN DE LA BASE DE DATOS Y TABLAS RELACIONADAS
-- =========================================================
CREATE DATABASE IF NOT EXISTS TareaUniversidad;
USE TareaUniversidad;

-- Tabla Padre (Independiente)
CREATE TABLE Clientes (
    cliente_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(100) UNIQUE NOT NULL
);

-- Tabla Hijo (Relacionada mediante Llave Foránea)
CREATE TABLE Pedidos (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    fecha_pedido DATE NOT NULL,
    total DECIMAL(10,2) NOT NULL,
    cliente_id INT,
    CONSTRAINT fk_cliente FOREIGN KEY (cliente_id) 
        REFERENCES Clientes(cliente_id) 
        ON DELETE CASCADE
);

-- =========================================================
-- 2. DESARROLLO DE PROCEDIMIENTOS ALMACENADOS (CRUD)
-- =========================================================

-- [C] - PROCEDIMIENTO PARA CREAR UN PEDIDO (VALIDA RELACIÓN)
DELIMITER //
CREATE PROCEDURE sp_CrearPedido(
    IN p_fecha DATE,
    IN p_total DECIMAL(10,2),
    IN p_cliente_id INT
)
BEGIN
    IF EXISTS (SELECT 1 FROM Clientes WHERE cliente_id = p_cliente_id) THEN
        INSERT INTO Pedidos (fecha_pedido, total, cliente_id) 
        VALUES (p_fecha, p_total, p_cliente_id);
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El cliente no existe.';
    END IF;
END //
DELIMITER ;

-- [R] - PROCEDIMIENTO PARA LEER LA RELACIÓN (INNER JOIN)
DELIMITER //
CREATE PROCEDURE sp_LeerPedidos()
BEGIN
    SELECT 
        p.pedido_id, 
        p.fecha_pedido, 
        p.total, 
        c.nombre AS nombre_cliente
    FROM Pedidos p
    INNER JOIN Clientes c ON p.cliente_id = c.cliente_id;
END //
DELIMITER ;

-- [U] - PROCEDIMIENTO PARA ACTUALIZAR UN PEDIDO
DELIMITER //
CREATE PROCEDURE sp_ActualizarPedido(
    IN p_pedido_id INT,
    IN p_nueva_fecha DATE,
    IN p_nuevo_total DECIMAL(10,2),
    IN p_nuevo_cliente_id INT
)
BEGIN
    IF EXISTS (SELECT 1 FROM Pedidos WHERE pedido_id = p_pedido_id) THEN
        IF EXISTS (SELECT 1 FROM Clientes WHERE cliente_id = p_nuevo_cliente_id) THEN
            UPDATE Pedidos 
            SET fecha_pedido = p_nueva_fecha, 
                total = p_nuevo_total, 
                cliente_id = p_nuevo_cliente_id 
            WHERE pedido_id = p_pedido_id;
        ELSE
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El nuevo cliente no existe.';
        END IF;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El pedido no existe.';
    END IF;
END //
DELIMITER ;

-- [D] - PROCEDIMIENTO PARA ELIMINAR UN PEDIDO
DELIMITER //
CREATE PROCEDURE sp_EliminarPedido(
    IN p_pedido_id INT
)
BEGIN
    IF EXISTS (SELECT 1 FROM Pedidos WHERE pedido_id = p_pedido_id) THEN
        DELETE FROM Pedidos WHERE pedido_id = p_pedido_id;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El pedido no existe.';
    END IF;
END //
DELIMITER ;

-- =========================================================
-- 3. PRUEBAS DE EJECUCIÓN DE LOS PROCEDIMIENTOS
-- =========================================================
-- Insertar datos base en la tabla padre
INSERT INTO Clientes (nombre, correo) VALUES ('Carlos Mendoza', 'carlos@email.com');
INSERT INTO Clientes (nombre, correo) VALUES ('Ana Silva', 'ana@email.com');

-- Probar CREATE usando el procedimiento
CALL sp_CrearPedido('2026-07-05', 150.75, 1);
CALL sp_CrearPedido('2026-07-05', 89.90, 2);

-- Probar READ usando el procedimiento
CALL sp_LeerPedidos();

-- Probar UPDATE usando el procedimiento (Modifica monto y reasigna al cliente 2)
CALL sp_ActualizarPedido(1, '2026-07-06', 199.99, 2);

-- Probar DELETE usando el procedimiento
CALL sp_EliminarPedido(1);
