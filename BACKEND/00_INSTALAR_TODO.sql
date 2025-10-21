-- =====================================================
-- SCRIPT COMPLETO DE INSTALACIÓN
-- Base de Datos: DBIAFASE2
-- Servidor: ANALISTAERP2
-- =====================================================

USE [DBIAFASE2];
GO

PRINT '===========================================';
PRINT 'INSTALANDO BASE DE DATOS ERP EN DBIAFASE2';
PRINT '===========================================';

-- ===========================================
-- PASO 1: CREACIÓN DE ESQUEMAS
-- ===========================================

PRINT 'Creando esquemas...';

-- Esquema de seguridad
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'sec')
BEGIN
    EXEC('CREATE SCHEMA sec');
    PRINT '  ✓ Esquema sec creado';
END
ELSE
    PRINT '  → Esquema sec ya existe';
GO

-- Esquema de lógica de negocio ERP
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'erp')
BEGIN
    EXEC('CREATE SCHEMA erp');
    PRINT '  ✓ Esquema erp creado';
END
ELSE
    PRINT '  → Esquema erp ya existe';
GO

-- ===========================================
-- PASO 2: CREACIÓN DE TABLAS
-- ===========================================

PRINT 'Creando tablas...';

-- Tabla: sec.Users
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
    PRINT '  ✓ Tabla sec.Users creada';
END
ELSE
    PRINT '  → Tabla sec.Users ya existe';
GO

-- Tabla: erp.Customers
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Customers' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.Customers (
        Id INT IDENTITY PRIMARY KEY,
        Name NVARCHAR(120) NOT NULL,
        TaxId NVARCHAR(32) UNIQUE NOT NULL,
        IsActive BIT NOT NULL DEFAULT(1),
        CreatedAt DATETIME2 NOT NULL DEFAULT(SYSUTCDATETIME())
    );
    PRINT '  ✓ Tabla erp.Customers creada';
END
ELSE
    PRINT '  → Tabla erp.Customers ya existe';
GO

-- Tabla: erp.Products
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Products' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.Products (
        Id INT IDENTITY PRIMARY KEY,
        Sku NVARCHAR(40) UNIQUE NOT NULL,
        Name NVARCHAR(120) NOT NULL,
        Price DECIMAL(18,2) NOT NULL CHECK(Price >= 0),
        CreatedAt DATETIME2 NOT NULL DEFAULT(SYSUTCDATETIME())
    );
    PRINT '  ✓ Tabla erp.Products creada';
END
ELSE
    PRINT '  → Tabla erp.Products ya existe';
GO

-- Tabla: erp.Stocks
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Stocks' AND schema_id = SCHEMA_ID('erp'))
BEGIN
    CREATE TABLE erp.Stocks (
        ProductId INT PRIMARY KEY,
        OnHand INT NOT NULL CHECK(OnHand >= 0),
        Reserved INT NOT NULL CHECK(Reserved >= 0),
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT FK_Stocks_Products FOREIGN KEY (ProductId) REFERENCES erp.Products(Id)
    );
    PRINT '  ✓ Tabla erp.Stocks creada';
END
ELSE
    PRINT '  → Tabla erp.Stocks ya existe';
GO

-- Tabla: erp.Orders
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
    
    CREATE INDEX IX_Orders_CustomerId ON erp.Orders(CustomerId);
    CREATE INDEX IX_Orders_Status ON erp.Orders(Status);
    
    PRINT '  ✓ Tabla erp.Orders creada';
END
ELSE
    PRINT '  → Tabla erp.Orders ya existe';
GO

-- Tabla: erp.OrderLines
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
    
    CREATE INDEX IX_OrderLines_OrderId ON erp.OrderLines(OrderId);
    CREATE INDEX IX_OrderLines_ProductId ON erp.OrderLines(ProductId);
    
    PRINT '  ✓ Tabla erp.OrderLines creada';
END
ELSE
    PRINT '  → Tabla erp.OrderLines ya existe';
GO

-- Tabla: erp.AuditLog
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
    
    CREATE INDEX IX_AuditLog_UserId ON erp.AuditLog(UserId);
    CREATE INDEX IX_AuditLog_Entity_EntityId ON erp.AuditLog(Entity, EntityId);
    
    PRINT '  ✓ Tabla erp.AuditLog creada';
END
ELSE
    PRINT '  → Tabla erp.AuditLog ya existe';
GO

-- ===========================================
-- PASO 3: INSERTAR DATOS DE EJEMPLO
-- ===========================================

PRINT 'Insertando datos de ejemplo...';

-- Usuarios de prueba
IF NOT EXISTS (SELECT 1 FROM sec.Users WHERE Username = 'admin')
BEGIN
    INSERT INTO sec.Users (Username, PasswordHash, Role, IsActive)
    VALUES 
        ('admin', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Admin123!')), 'Administrador', 1),
        ('vendedor01', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Vendedor123!')), 'Vendedor', 1),
        ('vendedor02', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Vendedor123!')), 'Vendedor', 1),
        ('bodeguero', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Bodega123!')), 'Bodeguero', 1),
        ('supervisor', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Super123!')), 'Supervisor', 1);
    
    PRINT '  ✓ ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' usuarios insertados';
END
ELSE
    PRINT '  → Usuarios ya existen';
GO

-- Clientes
IF NOT EXISTS (SELECT 1 FROM erp.Customers)
BEGIN
    INSERT INTO erp.Customers (Name, TaxId, IsActive)
    VALUES 
        ('Distribuidora Nacional S.A.', '20123456789', 1),
        ('Comercial El Progreso EIRL', '20987654321', 1),
        ('Importaciones del Norte SAC', '20456789123', 1),
        ('Supermercados Unidos S.A.', '20789123456', 1),
        ('Ferretería La Construcción EIRL', '20321654987', 1);
    
    PRINT '  ✓ ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' clientes insertados';
END
ELSE
    PRINT '  → Clientes ya existen';
GO

-- Productos
IF NOT EXISTS (SELECT 1 FROM erp.Products)
BEGIN
    INSERT INTO erp.Products (Sku, Name, Price)
    VALUES 
        ('PROD-001', 'Laptop HP ProBook 450 G8', 2500.00),
        ('PROD-002', 'Mouse Inalámbrico Logitech M185', 25.50),
        ('PROD-003', 'Teclado Mecánico RGB', 89.99),
        ('PROD-004', 'Monitor LED 24 pulgadas', 350.00),
        ('PROD-005', 'Disco Duro Externo 1TB', 120.00);
    
    PRINT '  ✓ ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' productos insertados';
    
    -- Stock inicial
    INSERT INTO erp.Stocks (ProductId, OnHand, Reserved)
    SELECT Id, 100, 0 FROM erp.Products;
    
    PRINT '  ✓ Stock inicial creado';
END
ELSE
    PRINT '  → Productos ya existen';
GO

PRINT '===========================================';
PRINT '✓ INSTALACIÓN COMPLETADA EXITOSAMENTE';
PRINT '===========================================';
PRINT '';
PRINT 'Usuarios disponibles:';
PRINT '  • admin / Admin123!';
PRINT '  • vendedor01 / Vendedor123!';
PRINT '  • supervisor / Super123!';
PRINT '';
PRINT 'API configurada en: ANALISTAERP2\DBIAFASE2';
PRINT '===========================================';
GO
