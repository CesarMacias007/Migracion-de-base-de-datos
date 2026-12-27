-- ============================================================================
-- Migración de Base de Datos: MariaDB -> Microsoft SQL Server (T-SQL)
-- Base de datos: inventario_legacy
-- Descripción: Script reproducible con estructura, restricciones, índices,
--              columna calculada, 75 registros, vista, procedimiento almacenado
--              y triggers adaptados a SQL Server.
-- ============================================================================

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_ID(N'inventario_legacy') IS NULL
BEGIN
    CREATE DATABASE inventario_legacy;
END;
GO

USE inventario_legacy;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Limpieza previa para garantizar reproducibilidad
DROP VIEW IF EXISTS dbo.vista_inventario;
DROP PROCEDURE IF EXISTS dbo.consultar_ventas_cliente;
DROP TABLE IF EXISTS dbo.detalle_venta;
DROP TABLE IF EXISTS dbo.ventas;
DROP TABLE IF EXISTS dbo.productos;
DROP TABLE IF EXISTS dbo.clientes;
DROP TABLE IF EXISTS dbo.proveedores;
DROP TABLE IF EXISTS dbo.categorias;
GO

-- ============================================================================
-- 1. Creación de tablas, restricciones e índices
-- ============================================================================

CREATE TABLE dbo.categorias (
    id_categoria INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_categorias PRIMARY KEY,
    nombre       NVARCHAR(100)     NOT NULL CONSTRAINT UQ_categorias_nombre UNIQUE,
    descripcion  NVARCHAR(MAX)     NULL
);
GO

CREATE TABLE dbo.proveedores (
    id_proveedor INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_proveedores PRIMARY KEY,
    nombre       NVARCHAR(150)     NOT NULL,
    telefono     VARCHAR(20)       NULL,
    correo       NVARCHAR(100)     NULL
);
GO

CREATE TABLE dbo.clientes (
    id_cliente INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_clientes PRIMARY KEY,
    nombre     NVARCHAR(150)     NOT NULL,
    cedula     VARCHAR(10)       NULL CONSTRAINT UQ_clientes_cedula UNIQUE,
    correo     NVARCHAR(100)     NULL,
    activo     BIT               NOT NULL CONSTRAINT DF_clientes_activo DEFAULT (1)
);
GO

CREATE TABLE dbo.productos (
    id_producto    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_productos PRIMARY KEY,
    id_categoria   INT               NOT NULL,
    id_proveedor   INT               NOT NULL,
    nombre         NVARCHAR(150)     NOT NULL,
    precio         DECIMAL(10,2)     NOT NULL CONSTRAINT CHK_productos_precio CHECK (precio >= 0),
    stock          INT               NOT NULL CONSTRAINT DF_productos_stock DEFAULT (0)
                                              CONSTRAINT CHK_productos_stock CHECK (stock >= 0),
    estado         VARCHAR(10)       NOT NULL CONSTRAINT DF_productos_estado DEFAULT ('ACTIVO')
                                              CONSTRAINT CHK_productos_estado CHECK (estado IN ('ACTIVO', 'INACTIVO')),
    fecha_registro DATETIME2(0)      NULL     CONSTRAINT DF_productos_fecha_registro DEFAULT (CURRENT_TIMESTAMP),
    CONSTRAINT FK_productos_categorias  FOREIGN KEY (id_categoria) REFERENCES dbo.categorias(id_categoria),
    CONSTRAINT FK_productos_proveedores FOREIGN KEY (id_proveedor) REFERENCES dbo.proveedores(id_proveedor)
);
GO

CREATE INDEX idx_producto_nombre ON dbo.productos(nombre);
GO

CREATE TABLE dbo.ventas (
    id_venta   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ventas PRIMARY KEY,
    id_cliente INT               NOT NULL,
    fecha      DATETIME2(0)      NULL     CONSTRAINT DF_ventas_fecha DEFAULT (CURRENT_TIMESTAMP),
    total      DECIMAL(12,2)     NOT NULL CONSTRAINT DF_ventas_total DEFAULT (0),
    CONSTRAINT FK_ventas_clientes FOREIGN KEY (id_cliente) REFERENCES dbo.clientes(id_cliente)
);
GO

CREATE INDEX idx_venta_fecha ON dbo.ventas(fecha);
GO

CREATE TABLE dbo.detalle_venta (
    id_detalle      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_detalle_venta PRIMARY KEY,
    id_venta        INT               NOT NULL,
    id_producto     INT               NOT NULL,
    cantidad        INT               NOT NULL CONSTRAINT CHK_detalle_cantidad CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2)     NOT NULL CONSTRAINT CHK_detalle_precio CHECK (precio_unitario >= 0),
    subtotal        AS (CAST(cantidad * precio_unitario AS DECIMAL(12,2))) PERSISTED,
    CONSTRAINT FK_detalle_ventas    FOREIGN KEY (id_venta)    REFERENCES dbo.ventas(id_venta),
    CONSTRAINT FK_detalle_productos FOREIGN KEY (id_producto) REFERENCES dbo.productos(id_producto)
);
GO

-- ============================================================================
-- 2. Inserción de los 75 registros originales
-- ============================================================================

-- 5 categorías
INSERT INTO dbo.categorias (nombre, descripcion) VALUES
(N'Computación',    N'Equipos'),
(N'Periféricos',    N'Accesorios'),
(N'Redes',          N'Conectividad'),
(N'Almacenamiento', N'Discos'),
(N'Oficina',        N'Suministros');
GO

-- 5 proveedores
INSERT INTO dbo.proveedores (nombre, telefono, correo) VALUES
(N'Proveedor Andino',  '0990000001', N'p1@example.com'),
(N'Tecnología Costa',  '0990000002', N'p2@example.com'),
(N'Red Digital',       '0990000003', N'p3@example.com'),
(N'Discos Ecuador',    '0990000004', N'p4@example.com'),
(N'Oficina Central',   '0990000005', NULL);
GO

-- 10 clientes
INSERT INTO dbo.clientes (nombre, cedula, correo, activo) VALUES
(N'Cliente 01', '0000000001', N'cliente1@example.com',  1),
(N'Cliente 02', '0000000002', N'cliente2@example.com',  1),
(N'Cliente 03', '0000000003', N'cliente3@example.com',  1),
(N'Cliente 04', '0000000004', N'cliente4@example.com',  1),
(N'Cliente 05', '0000000005', N'cliente5@example.com',  1),
(N'Cliente 06', '0000000006', N'cliente6@example.com',  1),
(N'Cliente 07', '0000000007', N'cliente7@example.com',  1),
(N'Cliente 08', '0000000008', N'cliente8@example.com',  1),
(N'Cliente 09', '0000000009', N'cliente9@example.com',  1),
(N'Cliente 10', '0000000010', N'cliente10@example.com', 0);
GO

-- 20 productos
INSERT INTO dbo.productos (id_categoria, id_proveedor, nombre, precio, stock, estado) VALUES
(1, 1, N'Laptop',         650, 30, 'ACTIVO'),
(1, 1, N'Monitor',        150, 31, 'ACTIVO'),
(1, 1, N'Mini PC',        350, 32, 'ACTIVO'),
(1, 1, N'Tablet',         220, 33, 'ACTIVO'),
(2, 2, N'Teclado',         25, 34, 'ACTIVO'),
(2, 2, N'Ratón',           15, 35, 'ACTIVO'),
(2, 2, N'Cámara web',      40, 36, 'ACTIVO'),
(2, 2, N'Audífonos',       35, 37, 'ACTIVO'),
(3, 3, N'Router',          60, 38, 'ACTIVO'),
(3, 3, N'Switch',          45, 39, 'ACTIVO'),
(3, 3, N'Cable de red',     5, 40, 'ACTIVO'),
(3, 3, N'Adaptador WiFi',  20, 41, 'ACTIVO'),
(4, 4, N'SSD 500 GB',      55, 42, 'ACTIVO'),
(4, 4, N'SSD 1 TB',        90, 43, 'ACTIVO'),
(4, 4, N'Disco externo',   75, 44, 'ACTIVO'),
(4, 4, N'Memoria USB',     12, 45, 'ACTIVO'),
(5, 5, N'Papel A4',         6, 46, 'ACTIVO'),
(5, 5, N'Grapadora',        8, 47, 'ACTIVO'),
(5, 5, N'Calculadora',     18, 48, 'ACTIVO'),
(5, 5, N'Carpeta',          3, 49, 'INACTIVO');
GO

-- 10 ventas
INSERT INTO dbo.ventas (id_cliente, fecha) VALUES
(1,  '2026-12-01T10:00:00'),
(2,  '2026-12-02T10:00:00'),
(3,  '2026-12-03T10:00:00'),
(4,  '2026-12-04T10:00:00'),
(5,  '2026-12-05T10:00:00'),
(6,  '2026-12-06T10:00:00'),
(7,  '2026-12-07T10:00:00'),
(8,  '2026-12-08T10:00:00'),
(9,  '2026-12-09T10:00:00'),
(10, '2026-12-10T10:00:00');
GO

-- 25 detalles de venta
INSERT INTO dbo.detalle_venta (id_venta, id_producto, cantidad, precio_unitario) VALUES
(1,  1,  1, 650),
(2,  2,  2, 150),
(3,  3,  3, 350),
(4,  4,  1, 220),
(5,  5,  2,  25),
(6,  6,  3,  15),
(7,  7,  1,  40),
(8,  8,  2,  35),
(9,  9,  3,  60),
(10, 10, 1,  45),
(1,  11, 2,   5),
(2,  12, 3,  20),
(3,  13, 1,  55),
(4,  14, 2,  90),
(5,  15, 3,  75),
(6,  16, 1,  12),
(7,  17, 2,   6),
(8,  18, 3,   8),
(9,  19, 1,  18),
(10, 20, 2,   3),
(1,  1,  3, 650),
(2,  2,  1, 150),
(3,  3,  2, 350),
(4,  4,  3, 220),
(5,  5,  1,  25);
GO

-- Actualización inicial de totales en ventas
UPDATE v
SET v.total = (
    SELECT COALESCE(SUM(d.subtotal), 0)
    FROM dbo.detalle_venta d
    WHERE d.id_venta = v.id_venta
)
FROM dbo.ventas v;
GO

-- ============================================================================
-- 3. Vista, procedimiento almacenado y triggers
-- ============================================================================

CREATE VIEW dbo.vista_inventario
AS
SELECT
    p.id_producto,
    p.nombre,
    c.nombre AS categoria,
    p.stock,
    p.precio,
    p.stock * p.precio AS valor
FROM dbo.productos p
INNER JOIN dbo.categorias c ON p.id_categoria = c.id_categoria;
GO

CREATE OR ALTER PROCEDURE dbo.consultar_ventas_cliente
    @p_cliente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM dbo.ventas
    WHERE id_cliente = @p_cliente
    ORDER BY fecha;
END;
GO

-- Triggers basados en conjuntos (tablas virtuales inserted / deleted)
CREATE OR ALTER TRIGGER dbo.trg_detalle_insert
ON dbo.detalle_venta
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v
    SET v.total = v.total + agg.delta
    FROM dbo.ventas v
    INNER JOIN (
        SELECT id_venta, SUM(subtotal) AS delta
        FROM inserted
        GROUP BY id_venta
    ) agg ON v.id_venta = agg.id_venta;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_detalle_delete
ON dbo.detalle_venta
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v
    SET v.total = v.total - agg.delta
    FROM dbo.ventas v
    INNER JOIN (
        SELECT id_venta, SUM(subtotal) AS delta
        FROM deleted
        GROUP BY id_venta
    ) agg ON v.id_venta = agg.id_venta;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_detalle_update
ON dbo.detalle_venta
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE v
    SET v.total = v.total - agg.delta_old
    FROM dbo.ventas v
    INNER JOIN (
        SELECT id_venta, SUM(subtotal) AS delta_old
        FROM deleted
        GROUP BY id_venta
    ) agg ON v.id_venta = agg.id_venta;

    UPDATE v
    SET v.total = v.total + agg.delta_new
    FROM dbo.ventas v
    INNER JOIN (
        SELECT id_venta, SUM(subtotal) AS delta_new
        FROM inserted
        GROUP BY id_venta
    ) agg ON v.id_venta = agg.id_venta;
END;
GO

-- ============================================================================
-- 4. Consultas de verificación de conteos e integridad
-- ============================================================================

SELECT 'categorias'    AS tabla, COUNT(*) AS registros FROM dbo.categorias
UNION ALL
SELECT 'proveedores',   COUNT(*) FROM dbo.proveedores
UNION ALL
SELECT 'clientes',      COUNT(*) FROM dbo.clientes
UNION ALL
SELECT 'productos',     COUNT(*) FROM dbo.productos
UNION ALL
SELECT 'ventas',        COUNT(*) FROM dbo.ventas
UNION ALL
SELECT 'detalle_venta', COUNT(*) FROM dbo.detalle_venta;

SELECT SUM(total) AS total_ventas FROM dbo.ventas;
SELECT SUM(stock * precio) AS valor_inventario FROM dbo.productos;

-- Pruebas de vista y procedimiento
SELECT * FROM dbo.vista_inventario ORDER BY id_producto;
EXEC dbo.consultar_ventas_cliente @p_cliente = 1;
GO

/*
-- Bloque opcional de prueba de triggers y restricciones (dentro de transacción reversible)
BEGIN TRAN;
    -- 1) Prueba trigger INSERT (+100 a venta 1: 2610 -> 2710)
    INSERT INTO dbo.detalle_venta (id_venta, id_producto, cantidad, precio_unitario)
    VALUES (1, 5, 4, 25);
    SELECT id_venta, total AS total_tras_insert FROM dbo.ventas WHERE id_venta = 1;

    -- 2) Prueba trigger UPDATE (4*25=100 -> 6*25=150; 2710 -> 2760)
    UPDATE dbo.detalle_venta
    SET cantidad = 6
    WHERE id_detalle = SCOPE_IDENTITY();
    SELECT id_venta, total AS total_tras_update FROM dbo.ventas WHERE id_venta = 1;

    -- 3) Prueba trigger DELETE (elimina último detalle; 2760 -> 2610)
    DELETE FROM dbo.detalle_venta
    WHERE id_detalle = (SELECT MAX(id_detalle) FROM dbo.detalle_venta);
    SELECT id_venta, total AS total_tras_delete FROM dbo.ventas WHERE id_venta = 1;
ROLLBACK TRAN;
*/
