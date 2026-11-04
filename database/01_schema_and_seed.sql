-- =============================================================================
-- SISTEMA DE INVENTARIO UPN - BASE DE DATOS SQL SERVER
-- =============================================================================

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'BD_INVENTARIO_UPN')
BEGIN
    CREATE DATABASE BD_INVENTARIO_UPN;
END
GO

USE BD_INVENTARIO_UPN;
GO

-- =============================================================================
-- 1. TABLAS MAESTRAS Y TRANSACCIONALES
-- =============================================================================

IF OBJECT_ID('dbo.Inventario', 'U') IS NOT NULL DROP TABLE dbo.Inventario;
IF OBJECT_ID('dbo.Producto', 'U') IS NOT NULL DROP TABLE dbo.Producto;
IF OBJECT_ID('dbo.Usuario', 'U') IS NOT NULL DROP TABLE dbo.Usuario;
IF OBJECT_ID('dbo.Area', 'U') IS NOT NULL DROP TABLE dbo.Area;
IF OBJECT_ID('dbo.Unidad', 'U') IS NOT NULL DROP TABLE dbo.Unidad;
IF OBJECT_ID('dbo.TipoMovimiento', 'U') IS NOT NULL DROP TABLE dbo.TipoMovimiento;
GO

CREATE TABLE dbo.TipoMovimiento (
    cod_tipo_movimiento VARCHAR(10) NOT NULL PRIMARY KEY,
    dsc_tipo            VARCHAR(50) NOT NULL
);

CREATE TABLE dbo.Unidad (
    cod_unidad VARCHAR(10) NOT NULL PRIMARY KEY,
    dsc_unidad VARCHAR(50) NOT NULL
);

CREATE TABLE dbo.Area (
    cod_area      VARCHAR(10)  NOT NULL PRIMARY KEY,
    dsc_area      VARCHAR(100) NOT NULL,
    dsc_ubicacion VARCHAR(250) NOT NULL
);

CREATE TABLE dbo.Usuario (
    cod_usuario VARCHAR(20)  NOT NULL PRIMARY KEY,
    dsc_usuario VARCHAR(100) NOT NULL,
    dsc_clave   VARCHAR(100) NOT NULL
);

CREATE TABLE dbo.Producto (
    cod_producto VARCHAR(15)  NOT NULL PRIMARY KEY,
    dsc_producto VARCHAR(150) NOT NULL,
    cod_unidad   VARCHAR(10)  NOT NULL,
    cod_area     VARCHAR(10)  NOT NULL,
    ctd_stock    INT          NOT NULL DEFAULT 0,
    CONSTRAINT FK_Producto_Unidad FOREIGN KEY (cod_unidad) REFERENCES dbo.Unidad(cod_unidad),
    CONSTRAINT FK_Producto_Area   FOREIGN KEY (cod_area)   REFERENCES dbo.Area(cod_area)
);

CREATE TABLE dbo.Inventario (
    num_inventario      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    cod_producto        VARCHAR(15)       NOT NULL,
    cod_tipo_movimiento VARCHAR(10)       NOT NULL,
    fch_movimiento      DATETIME          NOT NULL DEFAULT GETDATE(),
    ctd_movimiento      INT               NOT NULL,
    cod_usuario         VARCHAR(20)       NOT NULL,
    CONSTRAINT FK_Inventario_Producto       FOREIGN KEY (cod_producto)        REFERENCES dbo.Producto(cod_producto),
    CONSTRAINT FK_Inventario_TipoMovimiento FOREIGN KEY (cod_tipo_movimiento) REFERENCES dbo.TipoMovimiento(cod_tipo_movimiento),
    CONSTRAINT FK_Inventario_Usuario        FOREIGN KEY (cod_usuario)         REFERENCES dbo.Usuario(cod_usuario)
);
GO

-- =============================================================================
-- 2. DATOS SEMILLA (SEED DATA EXTRAÍDA DE PRODUCCIÓN)
-- =============================================================================

INSERT INTO dbo.TipoMovimiento (cod_tipo_movimiento, dsc_tipo) VALUES
('ING', 'INGRESO'),
('SAL', 'SALIDA');

INSERT INTO dbo.Unidad (cod_unidad, dsc_unidad) VALUES
('FRA', 'Frasco'),
('PAQ', 'Paquete'),
('TAB', 'Tableta');

INSERT INTO dbo.Area (cod_area, dsc_area, dsc_ubicacion) VALUES
('AR001', 'Recepción',              'Almacén Principal / Zona General / Pasillo A / Estante 01 / Nivel 01 / Posición 01'),
('AR002', 'Almacenamiento General', 'Almacén Principal / Zona General / Pasillo B / Estante 02 / Nivel 02 / Posición 01'),
('AR003', 'Cirugía',                'Almacén Principal / Zona Médica / Pasillo C / Estante 03 / Nivel 01 / Posición 01'),
('AR004', 'Emergencia',             'Almacén Principal / Zona Médica / Pasillo D / Estante 04 / Nivel 01 / Posición 02'),
('AR005', 'UCI',                    'Almacén Principal / Zona Médica / Pasillo E / Estante 05 / Nivel 02 / Posición 01'),
('AR006', 'Laboratorio',            'Almacén Principal / Zona Médica / Pasillo F / Estante 06 / Nivel 03 / Posición 01'),
('AR007', 'Traumatología',          'Almacén Principal / Zona Médica / Pasillo G / Estante 07 / Nivel 02 / Posición 04'),
('AR008', 'Material Estéril',       'Almacén Principal / Zona Médica / Pasillo H / Estante 08 / Nivel 01 / Posición 01'),
('AR009', 'Refrigerados',           'Almacén Principal / Zona Especial / Pasillo I / Cámara 01 / Nivel 01 / Posición 01'),
('AR010', 'Despacho',               'Almacén Principal / Zona General / Pasillo J / Estante 10 / Nivel 01 / Posición 01');

INSERT INTO dbo.Usuario (cod_usuario, dsc_usuario, dsc_clave) VALUES
('AVEGA',     'ALEXANDER VEGA RAMIREZ',       '123456'),
('BGALVAN',   'BRYAN GALVAN GUERRERO',        '123456'),
('KDELACRUZ', 'KEVIN STEF DE LA CRUZ ESCATE', '123456'),
('MNECIOSUP', 'MARCO KEVIN NECIOSUP PANIBRA', '123456'),
('WCRUZ',     'WILLIAM CRUZ LOPEZ',           '123456'),
('EHUAYLLA',  'EDDY HUAYLLA',                 '123456');

INSERT INTO dbo.Producto (cod_producto, dsc_producto, cod_unidad, cod_area, ctd_stock) VALUES
('PRO0000001', 'PARACETAMOL',      'PAQ', 'AR002', 187),
('PRO0000002', 'IBUPROFENO 500gr', 'PAQ', 'AR006', 363),
('PRO0000003', 'MEDICINA GRIPE',   'FRA', 'AR004', 300),
('PRO0000004', 'EPAMIN',           'FRA', 'AR004', 1500),
('PRO0000005', 'AMORXILILINA',     'FRA', 'AR007', 1000);

SET IDENTITY_INSERT dbo.Inventario ON;
INSERT INTO dbo.Inventario (num_inventario, cod_producto, cod_tipo_movimiento, fch_movimiento, ctd_movimiento, cod_usuario) VALUES
(5,  'PRO0000001', 'ING', '2026-09-25T22:24:44.267', 200,  'BGALVAN'),
(6,  'PRO0000002', 'ING', '2026-09-25T22:25:21.947', 300,  'BGALVAN'),
(7,  'PRO0000002', 'ING', '2026-09-26T10:01:58.997', 20,   'BGALVAN'),
(8,  'PRO0000003', 'ING', '2026-09-26T11:27:23.337', 300,  'BGALVAN'),
(9,  'PRO0000001', 'ING', '2026-09-26T11:28:12.283', 15,   'BGALVAN'),
(10, 'PRO0000001', 'SAL', '2026-09-26T12:13:18.620', 8,    'BGALVAN'),
(11, 'PRO0000002', 'ING', '2026-09-26T13:09:17.280', 20,   'BGALVAN'),
(12, 'PRO0000002', 'ING', '2026-10-02T13:14:53.437', 8,    'BGALVAN'),
(13, 'PRO0000002', 'ING', '2026-10-02T17:28:01.107', 15,   'BGALVAN'),
(14, 'PRO0000001', 'SAL', '2026-10-02T18:11:53.640', 20,   'BGALVAN'),
(15, 'PRO0000001', 'ING', '2026-10-02T18:56:48.877', 10,   'BGALVAN'),
(16, 'PRO0000004', 'ING', '2026-10-02T19:48:10.000', 1000, 'BGALVAN'),
(17, 'PRO0000004', 'ING', '2026-10-02T19:48:33.200', 1000, 'BGALVAN'),
(18, 'PRO0000004', 'SAL', '2026-10-02T19:48:53.367', 500,  'BGALVAN'),
(19, 'PRO0000005', 'ING', '2026-10-11T10:10:51.527', 1000, 'BGALVAN'),
(20, 'PRO0000001', 'ING', '2026-10-11T10:12:36.613', 10,   'BGALVAN'),
(21, 'PRO0000001', 'SAL', '2026-10-11T10:12:59.943', 20,   'BGALVAN');
SET IDENTITY_INSERT dbo.Inventario OFF;
GO

-- =============================================================================
-- 3. PROCEDIMIENTOS ALMACENADOS (STORED PROCEDURES)
-- =============================================================================

-- 3.1 Logueo de Usuario
CREATE OR ALTER PROCEDURE dbo.usp_LogueoUsuario
    @cod_usuario VARCHAR(20),
    @dsc_clave   VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cod_usuario, dsc_usuario, dsc_clave
    FROM dbo.Usuario
    WHERE cod_usuario = @cod_usuario
      AND dsc_clave   = @dsc_clave;
END
GO

-- 3.2 Combos: Listar Tipos de Movimiento
CREATE OR ALTER PROCEDURE dbo.usp_ListarTipo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cod_tipo_movimiento AS codvar, dsc_tipo AS desvar1
    FROM dbo.TipoMovimiento
    ORDER BY dsc_tipo;
END
GO

-- 3.3 Combos: Listar Unidades
CREATE OR ALTER PROCEDURE dbo.usp_ListarUnidad
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cod_unidad AS codvar, dsc_unidad AS desvar1
    FROM dbo.Unidad
    ORDER BY dsc_unidad;
END
GO

-- 3.4 Combos: Listar Áreas
CREATE OR ALTER PROCEDURE dbo.usp_ListarArea
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cod_area AS codvar, dsc_area AS desvar1
    FROM dbo.Area
    ORDER BY dsc_area;
END
GO

-- 3.5 Combos: Listar Usuarios
CREATE OR ALTER PROCEDURE dbo.usp_ListarUsuario
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cod_usuario AS codvar, dsc_usuario AS desvar1
    FROM dbo.Usuario
    ORDER BY cod_usuario;
END
GO

-- 3.6 Producto: Listar Productos
CREATE OR ALTER PROCEDURE dbo.usp_ListarProducto
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        p.cod_producto,
        p.dsc_producto,
        p.cod_unidad,
        u.dsc_unidad,
        p.cod_area,
        a.dsc_area,
        a.dsc_ubicacion,
        p.ctd_stock
    FROM dbo.Producto p
    INNER JOIN dbo.Unidad u ON p.cod_unidad = u.cod_unidad
    INNER JOIN dbo.Area   a ON p.cod_area   = a.cod_area
    ORDER BY p.dsc_producto ASC;
END
GO

-- 3.7 Producto: Insertar Producto (genera código correlativo PRO000000X)
CREATE OR ALTER PROCEDURE dbo.usp_InsertarProducto
    @dsc_producto VARCHAR(150),
    @cod_unidad   VARCHAR(10),
    @cod_area     VARCHAR(10),
    @ctd_stock    INT,
    @cod_producto_out VARCHAR(15) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @siguiente INT;

        SELECT @siguiente = ISNULL(MAX(CAST(SUBSTRING(cod_producto, 4, 10) AS INT)), 0) + 1
        FROM dbo.Producto WITH (UPDLOCK, HOLDLOCK);

        SET @cod_producto_out = 'PRO' + RIGHT('0000000' + CAST(@siguiente AS VARCHAR(10)), 7);

        INSERT INTO dbo.Producto (cod_producto, dsc_producto, cod_unidad, cod_area, ctd_stock)
        VALUES (@cod_producto_out, @dsc_producto, @cod_unidad, @cod_area, @ctd_stock);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- 3.8 Inventario: Insertar Movimiento (ING suma stock, SAL resta stock)
CREATE OR ALTER PROCEDURE dbo.usp_InsertarInventario
    @cod_producto        VARCHAR(15),
    @cod_tipo_movimiento VARCHAR(10),
    @ctd_movimiento      INT,
    @cod_usuario         VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF @cod_tipo_movimiento = 'SAL'
        BEGIN
            DECLARE @stock_actual INT;
            SELECT @stock_actual = ctd_stock
            FROM dbo.Producto WITH (UPDLOCK, HOLDLOCK)
            WHERE cod_producto = @cod_producto;

            IF @stock_actual IS NULL OR @stock_actual < @ctd_movimiento
            BEGIN
                RAISERROR('Stock insuficiente para realizar la salida.', 16, 1);
            END

            UPDATE dbo.Producto
            SET ctd_stock = ctd_stock - @ctd_movimiento
            WHERE cod_producto = @cod_producto;
        END
        ELSE IF @cod_tipo_movimiento = 'ING'
        BEGIN
            UPDATE dbo.Producto
            SET ctd_stock = ctd_stock + @ctd_movimiento
            WHERE cod_producto = @cod_producto;
        END

        INSERT INTO dbo.Inventario (cod_producto, cod_tipo_movimiento, fch_movimiento, ctd_movimiento, cod_usuario)
        VALUES (@cod_producto, @cod_tipo_movimiento, GETDATE(), @ctd_movimiento, @cod_usuario);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- 3.9 Inventario: Listar todos los movimientos
CREATE OR ALTER PROCEDURE dbo.usp_ListarInventario
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        i.num_inventario,
        i.cod_producto,
        p.dsc_producto,
        p.cod_unidad,
        u.dsc_unidad,
        p.cod_area,
        a.dsc_area,
        a.dsc_ubicacion,
        i.cod_tipo_movimiento,
        t.dsc_tipo,
        i.fch_movimiento,
        i.ctd_movimiento,
        i.cod_usuario,
        us.dsc_usuario
    FROM dbo.Inventario i
    INNER JOIN dbo.Producto       p  ON i.cod_producto        = p.cod_producto
    INNER JOIN dbo.Unidad         u  ON p.cod_unidad          = u.cod_unidad
    INNER JOIN dbo.Area           a  ON p.cod_area            = a.cod_area
    INNER JOIN dbo.TipoMovimiento t  ON i.cod_tipo_movimiento = t.cod_tipo_movimiento
    INNER JOIN dbo.Usuario        us ON i.cod_usuario         = us.cod_usuario
    ORDER BY i.num_inventario DESC;
END
GO

-- 3.10 Inventario: Listar movimientos por producto
CREATE OR ALTER PROCEDURE dbo.usp_ListarInventarioxProducto
    @cod_producto VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        i.num_inventario,
        i.cod_producto,
        p.dsc_producto,
        p.cod_unidad,
        u.dsc_unidad,
        p.cod_area,
        a.dsc_area,
        a.dsc_ubicacion,
        i.cod_tipo_movimiento,
        t.dsc_tipo,
        i.fch_movimiento,
        i.ctd_movimiento,
        i.cod_usuario,
        us.dsc_usuario
    FROM dbo.Inventario i
    INNER JOIN dbo.Producto       p  ON i.cod_producto        = p.cod_producto
    INNER JOIN dbo.Unidad         u  ON p.cod_unidad          = u.cod_unidad
    INNER JOIN dbo.Area           a  ON p.cod_area            = a.cod_area
    INNER JOIN dbo.TipoMovimiento t  ON i.cod_tipo_movimiento = t.cod_tipo_movimiento
    INNER JOIN dbo.Usuario        us ON i.cod_usuario         = us.cod_usuario
    WHERE i.cod_producto = @cod_producto
    ORDER BY i.num_inventario DESC;
END
GO

-- 3.11 Inventario: Listar movimientos por usuario
CREATE OR ALTER PROCEDURE dbo.usp_ListarInventarioxUsuario
    @cod_usuario VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        i.num_inventario,
        i.cod_producto,
        p.dsc_producto,
        p.cod_unidad,
        u.dsc_unidad,
        p.cod_area,
        a.dsc_area,
        a.dsc_ubicacion,
        i.cod_tipo_movimiento,
        t.dsc_tipo,
        i.fch_movimiento,
        i.ctd_movimiento,
        i.cod_usuario,
        us.dsc_usuario
    FROM dbo.Inventario i
    INNER JOIN dbo.Producto       p  ON i.cod_producto        = p.cod_producto
    INNER JOIN dbo.Unidad         u  ON p.cod_unidad          = u.cod_unidad
    INNER JOIN dbo.Area           a  ON p.cod_area            = a.cod_area
    INNER JOIN dbo.TipoMovimiento t  ON i.cod_tipo_movimiento = t.cod_tipo_movimiento
    INNER JOIN dbo.Usuario        us ON i.cod_usuario         = us.cod_usuario
    WHERE i.cod_usuario = @cod_usuario
    ORDER BY i.num_inventario DESC;
END
GO
