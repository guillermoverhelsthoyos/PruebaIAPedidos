-- ===========================================
-- SCRIPT DE CREACIÓN DE BASE DE DATOS ERP
-- INSTRUMENTO DE EVALUACIÓN – RETO 1: GESTION DE PEDIDOS
-- ===========================================

-- ===========================================
-- CREACIÓN DE ESQUEMAS
-- ===========================================

-- Esquema de seguridad
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'sec')
BEGIN
    EXEC('CREATE SCHEMA sec');
END
GO

-- Esquema de lógica de negocio ERP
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
-- ESQUEMA ERP (LÓGICA DE NEGOCIO)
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
        RowVersion ROWVERSION NOT NULL,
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
        RowVersion ROWVERSION NOT NULL,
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

-- Índices para mejorar el rendimiento de consultas comunes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Orders_CustomerId' AND object_id = OBJECT_ID('erp.Orders'))
BEGIN
    CREATE INDEX IX_Orders_CustomerId ON erp.Orders(CustomerId);
    PRINT 'Índice IX_Orders_CustomerId creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Orders_Status' AND object_id = OBJECT_ID('erp.Orders'))
BEGIN
    CREATE INDEX IX_Orders_Status ON erp.Orders(Status);
    PRINT 'Índice IX_Orders_Status creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_OrderLines_OrderId' AND object_id = OBJECT_ID('erp.OrderLines'))
BEGIN
    CREATE INDEX IX_OrderLines_OrderId ON erp.OrderLines(OrderId);
    PRINT 'Índice IX_OrderLines_OrderId creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_OrderLines_ProductId' AND object_id = OBJECT_ID('erp.OrderLines'))
BEGIN
    CREATE INDEX IX_OrderLines_ProductId ON erp.OrderLines(ProductId);
    PRINT 'Índice IX_OrderLines_ProductId creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditLog_UserId' AND object_id = OBJECT_ID('erp.AuditLog'))
BEGIN
    CREATE INDEX IX_AuditLog_UserId ON erp.AuditLog(UserId);
    PRINT 'Índice IX_AuditLog_UserId creado exitosamente.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditLog_Entity_EntityId' AND object_id = OBJECT_ID('erp.AuditLog'))
BEGIN
    CREATE INDEX IX_AuditLog_Entity_EntityId ON erp.AuditLog(Entity, EntityId);
    PRINT 'Índice IX_AuditLog_Entity_EntityId creado exitosamente.';
END
GO

PRINT '===========================================';
PRINT 'ESTRUCTURA DE BASE DE DATOS CREADA EXITOSAMENTE';
PRINT '===========================================';
GO
