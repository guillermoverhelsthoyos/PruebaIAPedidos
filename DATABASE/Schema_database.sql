-- ===========================================
-- SCRIPT DE CREACI�N DE BASE DE DATOS ERP
-- INSTRUMENTO DE EVALUACI�N � RETO 1: GESTION DE PEDIDOS
-- ===========================================

-- ===========================================
-- CREACI�N DE ESQUEMAS
-- ===========================================

-- Esquema de seguridad
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'sec')
BEGIN
    EXEC('CREATE SCHEMA sec');
END
GO

-- Esquema de l�gica de negocio ERP
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'erp')
BEGIN
    EXEC('CREATE SCHEMA erp');
END
GO

-- ===========================================
-- ESQUEMA SEC (SEGURIDAD)
-- ===========================================

-- Tabla: Users
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Users' AND schema_id = SCHEMA_ID('sec'))
BEGIN
    CREATE TABLE sec.Users (
        Id INT IDENTITY PRIMARY KEY,
        Username NVARCHAR(80) UNIQUE NOT NULL,
        PasswordHash VARBINARY(256) NOT NULL,
        Role NVARCHAR(40) NULL,
        IsActive BIT NOT NULL DEFAULT(1),
        CreatedAt DATETIME2 NOT NULL DEFAULT(SYSUTCDATETIME())
    );
    PRINT 'Tabla sec.Users creada exitosamente.';
END
GO

-- ===========================================
-- ESQUEMA ERP (L�GICA DE NEGOCIO)
-- ===========================================

-- Tabla: Customers
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Customers' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.Customers (
        Id INT IDENTITY PRIMARY KEY,
        Name NVARCHAR(120) NOT NULL,
        TaxId NVARCHAR(32) UNIQUE NOT NULL,
        IsActive BIT NOT NULL DEFAULT(1),
        CreatedAt DATETIME2 NOT NULL DEFAULT(SYSUTCDATETIME())
    );
    PRINT 'Tabla erp.Customers creada exitosamente.';
END
GO

-- Tabla: Products
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Products' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.Products (
        Id INT IDENTITY PRIMARY KEY,
        Sku NVARCHAR(40) UNIQUE NOT NULL,
        Name NVARCHAR(120) NOT NULL,
        Price DECIMAL(18,2) NOT NULL CHECK(Price >= 0),
        CreatedAt DATETIME2 NOT NULL DEFAULT(SYSUTCDATETIME())
    );
    PRINT 'Tabla erp.Products creada exitosamente.';
END
GO

-- Tabla: Stocks
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Stocks' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.Stocks (
        ProductId INT PRIMARY KEY,
        OnHand INT NOT NULL CHECK(OnHand >= 0),
        Reserved INT NOT NULL CHECK(Reserved >= 0),
        CONSTRAINT FK_Stocks_Products FOREIGN KEY (ProductId) REFERENCES erp.Products(Id)
    );
    PRINT 'Tabla erp.Stocks creada exitosamente.';
END
GO

-- Tabla: Orders
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Orders' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.Orders (
        Id INT IDENTITY PRIMARY KEY,
        Number NVARCHAR(30) UNIQUE NOT NULL,
        CustomerId INT NOT NULL,
        Status TINYINT NOT NULL, /* 0 = Nuevo, 1 = Confirmado, 2 = Anulado */
        CreatedAt DATETIME2 NOT NULL DEFAULT(SYSUTCDATETIME()),
        ConfirmedAt DATETIME2 NULL,
        CanceledAt DATETIME2 NULL,
        CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerId) REFERENCES erp.Customers(Id)
    );
    PRINT 'Tabla erp.Orders creada exitosamente.';
END
GO

-- Tabla: OrderLines
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'OrderLines' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.OrderLines (
        Id INT IDENTITY PRIMARY KEY,
        OrderId INT NOT NULL,
        ProductId INT NOT NULL,
        Qty INT NOT NULL CHECK(Qty > 0),
        UnitPrice DECIMAL(18,2) NOT NULL CHECK(UnitPrice >= 0),
        LineTotal AS (Qty * UnitPrice) PERSISTED,
        CONSTRAINT FK_OrderLines_Orders FOREIGN KEY (OrderId) REFERENCES erp.Orders(Id),
        CONSTRAINT FK_OrderLines_Products FOREIGN KEY (ProductId) REFERENCES erp.Products(Id)
    );
    PRINT 'Tabla erp.OrderLines creada exitosamente.';
END
GO

-- Tabla: AuditLog
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'AuditLog' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.AuditLog (
        Id BIGINT IDENTITY PRIMARY KEY,
        UserId INT NULL,
        Entity NVARCHAR(40) NULL,
        EntityId INT NULL,
        Action NVARCHAR(30) NULL,
        At DATETIME2 NOT NULL DEFAULT(SYSUTCDATETIME()),
        Payload NVARCHAR(MAX) NULL,
        CONSTRAINT FK_AuditLog_Users FOREIGN KEY (UserId) REFERENCES sec.Users(Id)
    );
    PRINT 'Tabla erp.AuditLog creada exitosamente.';
END
GO

-- ===========================================
-- INDICES ADICIONALES (RECOMENDADOS)
-- ===========================================

-- �ndices para mejorar el rendimiento de consultas comunes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Orders_CustomerId' AND object_id = OBJECT_ID('erp.Orders'))
BEGIN
    CREATE INDEX IX_Orders_CustomerId ON erp.Orders(CustomerId);
    PRINT '�ndice IX_Orders_CustomerId creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Orders_Status' AND object_id = OBJECT_ID('erp.Orders'))
BEGIN
    CREATE INDEX IX_Orders_Status ON erp.Orders(Status);
    PRINT '�ndice IX_Orders_Status creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_OrderLines_OrderId' AND object_id = OBJECT_ID('erp.OrderLines'))
BEGIN
    CREATE INDEX IX_OrderLines_OrderId ON erp.OrderLines(OrderId);
    PRINT '�ndice IX_OrderLines_OrderId creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_OrderLines_ProductId' AND object_id = OBJECT_ID('erp.OrderLines'))
BEGIN
    CREATE INDEX IX_OrderLines_ProductId ON erp.OrderLines(ProductId);
    PRINT '�ndice IX_OrderLines_ProductId creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditLog_UserId' AND object_id = OBJECT_ID('erp.AuditLog'))
BEGIN
    CREATE INDEX IX_AuditLog_UserId ON erp.AuditLog(UserId);
    PRINT '�ndice IX_AuditLog_UserId creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditLog_Entity_EntityId' AND object_id = OBJECT_ID('erp.AuditLog'))
BEGIN
    CREATE INDEX IX_AuditLog_Entity_EntityId ON erp.AuditLog(Entity, EntityId);
    PRINT '�ndice IX_AuditLog_Entity_EntityId creado exitosamente.';
END
GO

PRINT '===========================================';
PRINT 'ESTRUCTURA DE BASE DE DATOS CREADA EXITOSAMENTE';
PRINT '===========================================';
GO


-- =====================================================
-- AGREGAR COLUMNAS ROWVERSION A TABLAS EXISTENTES
-- Base de Datos: DBIAFASE2
-- Servidor: ANALISTAERP2\SQLEXPRESS2022
-- =====================================================
-- Este script agrega las columnas RowVersion necesarias
-- para la concurrencia optimista en el sistema ERP
-- =====================================================

USE DBIAFASE2;
GO

PRINT '';
PRINT '===========================================';
PRINT 'AGREGANDO COLUMNAS ROWVERSION';
PRINT 'Servidor: ANALISTAERP2\SQLEXPRESS2022';
PRINT 'Base de Datos: DBIAFASE2';
PRINT '===========================================';
PRINT '';

-- =====================================================
-- PASO 1: AGREGAR ROWVERSION A erp.Stocks
-- =====================================================

PRINT 'Procesando erp.Stocks...';

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE object_id = OBJECT_ID('erp.Stocks') 
      AND name = 'RowVersion'
)
BEGIN
    ALTER TABLE erp.Stocks 
    ADD RowVersion ROWVERSION NOT NULL;
    
    PRINT '  ? Columna RowVersion agregada a erp.Stocks';
END
ELSE
BEGIN
    PRINT '  ? Columna RowVersion ya existe en erp.Stocks';
END
GO

-- =====================================================
-- PASO 2: AGREGAR ROWVERSION A erp.Orders
-- =====================================================

PRINT 'Procesando erp.Orders...';

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE object_id = OBJECT_ID('erp.Orders') 
      AND name = 'RowVersion'
)
BEGIN
    ALTER TABLE erp.Orders 
    ADD RowVersion ROWVERSION NOT NULL;
    
    PRINT '  ? Columna RowVersion agregada a erp.Orders';
END
ELSE
BEGIN
    PRINT '  ? Columna RowVersion ya existe en erp.Orders';
END
GO

-- =====================================================
-- VERIFICACI�N
-- =====================================================

PRINT '';
PRINT '===========================================';
PRINT 'VERIFICACI�N DE COLUMNAS';
PRINT '===========================================';
PRINT '';

SELECT 
    s.name AS Esquema,
    t.name AS Tabla,
    c.name AS Columna,
    ty.name AS TipoDato,
    CASE 
        WHEN c.is_rowguidcol = 1 THEN 'S�'
        ELSE 'No'
    END AS EsRowGuid,
    CASE 
        WHEN ty.name = 'timestamp' THEN 'S� (ROWVERSION)'
        ELSE 'No'
    END AS EsRowVersion
FROM sys.columns c
INNER JOIN sys.tables t ON c.object_id = t.object_id
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
INNER JOIN sys.types ty ON c.user_type_id = ty.user_type_id
WHERE s.name = 'erp'
  AND t.name IN ('Stocks', 'Orders')
  AND c.name = 'RowVersion'
ORDER BY t.name;

-- =====================================================
-- RESULTADO ESPERADO
-- =====================================================

PRINT '';
PRINT 'Resultado esperado:';
PRINT '  Esquema | Tabla  | Columna    | TipoDato  | EsRowVersion';
PRINT '  --------|--------|------------|-----------|-------------';
PRINT '  erp     | Orders | RowVersion | timestamp | S� (ROWVERSION)';
PRINT '  erp     | Stocks | RowVersion | timestamp | S� (ROWVERSION)';
PRINT '';

-- =====================================================
-- INSTRUCCIONES FINALES
-- =====================================================

PRINT '===========================================';
PRINT '? PROCESO COMPLETADO EXITOSAMENTE';
PRINT '===========================================';
PRINT '';
PRINT 'PR�XIMOS PASOS:';
PRINT '  1. Verifica que las 2 columnas aparezcan arriba';
PRINT '  2. Reinicia la aplicaci�n .NET (Ctrl+C y dotnet run)';
PRINT '  3. Prueba crear/confirmar pedidos desde Swagger';
PRINT '';
PRINT 'NOTA:';
PRINT '  - Las columnas RowVersion se actualizan autom�ticamente';
PRINT '  - SQL Server asigna un valor �nico en cada UPDATE';
PRINT '  - Entity Framework las usa para concurrencia optimista';
PRINT '  - Cualquier conflicto retornar� HTTP 409 Conflict';
PRINT '';
PRINT '===========================================';
GO
