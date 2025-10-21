-- ===========================================
-- SCRIPT DE DATOS DE EJEMPLO
-- Sistema ERP - Gestión de Pedidos
-- ===========================================

USE [DBIAFASE2];
GO

PRINT '===========================================';
PRINT 'INSERTANDO DATOS DE EJEMPLO...';
PRINT '===========================================';

-- ===========================================
-- USUARIOS DE PRUEBA (sec.Users)
-- ===========================================

-- Nota: Los hashes de contraseña son ejemplos. En producción, usar un algoritmo seguro como bcrypt o PBKDF2
INSERT INTO sec.Users (Username, PasswordHash, Role, IsActive)
VALUES 
    ('admin', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Admin123!')), 'Administrador', 1),
    ('vendedor01', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Vendedor123!')), 'Vendedor', 1),
    ('vendedor02', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Vendedor123!')), 'Vendedor', 1),
    ('bodeguero', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Bodega123!')), 'Bodeguero', 1),
    ('supervisor', CONVERT(VARBINARY(256), HASHBYTES('SHA2_256', 'Super123!')), 'Supervisor', 1);

PRINT 'Usuarios insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
GO

-- ===========================================
-- CLIENTES (erp.Customers)
-- ===========================================

INSERT INTO erp.Customers (Name, TaxId, IsActive)
VALUES 
    ('Distribuidora Nacional S.A.', '20123456789', 1),
    ('Comercial El Progreso EIRL', '20987654321', 1),
    ('Importaciones del Norte SAC', '20456789123', 1),
    ('Supermercados Unidos S.A.', '20789123456', 1),
    ('Ferretería La Construcción EIRL', '20321654987', 1),
    ('Textiles del Sur SAC', '20654987321', 1),
    ('Alimentos Peruanos S.A.', '20147258369', 1),
    ('Tecnología y Sistemas SAC', '20369258147', 1);

PRINT 'Clientes insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
GO

-- ===========================================
-- PRODUCTOS (erp.Products)
-- ===========================================

INSERT INTO erp.Products (Sku, Name, Price)
VALUES 
    ('PROD-001', 'Laptop HP ProBook 450 G8', 2500.00),
    ('PROD-002', 'Mouse Inalámbrico Logitech M185', 25.50),
    ('PROD-003', 'Teclado Mecánico RGB', 89.99),
    ('PROD-004', 'Monitor LED 24 pulgadas', 350.00),
    ('PROD-005', 'Disco Duro Externo 1TB', 120.00),
    ('PROD-006', 'Memoria USB 32GB', 18.50),
    ('PROD-007', 'Cable HDMI 2.0 - 2 metros', 15.75),
    ('PROD-008', 'Webcam Full HD 1080p', 75.00),
    ('PROD-009', 'Audífonos Bluetooth', 45.99),
    ('PROD-010', 'Router WiFi Dual Band', 125.00),
    ('PROD-011', 'Impresora Multifuncional HP', 450.00),
    ('PROD-012', 'Silla Ergonómica de Oficina', 280.00),
    ('PROD-013', 'Escritorio de Madera 120x60cm', 350.00),
    ('PROD-014', 'Lámpara LED de Escritorio', 35.00),
    ('PROD-015', 'Organizador de Cables', 12.50);

PRINT 'Productos insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
GO

-- ===========================================
-- INVENTARIO (erp.Stocks)
-- ===========================================

INSERT INTO erp.Stocks (ProductId, OnHand, Reserved)
VALUES 
    (1, 50, 5),
    (2, 150, 10),
    (3, 80, 8),
    (4, 100, 12),
    (5, 200, 15),
    (6, 500, 25),
    (7, 300, 20),
    (8, 75, 5),
    (9, 120, 10),
    (10, 90, 8),
    (11, 40, 4),
    (12, 60, 6),
    (13, 45, 3),
    (14, 100, 10),
    (15, 250, 15);

PRINT 'Inventarios insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
GO

-- ===========================================
-- PEDIDOS (erp.Orders)
-- ===========================================

-- Pedidos con diferentes estados
INSERT INTO erp.Orders (Number, CustomerId, Status, CreatedAt, ConfirmedAt, CanceledAt)
VALUES 
    -- Pedidos Nuevos (Status = 0)
    ('ORD-2025-0001', 1, 0, DATEADD(DAY, -5, GETDATE()), NULL, NULL),
    ('ORD-2025-0002', 2, 0, DATEADD(DAY, -4, GETDATE()), NULL, NULL),
    
    -- Pedidos Confirmados (Status = 1)
    ('ORD-2025-0003', 3, 1, DATEADD(DAY, -10, GETDATE()), DATEADD(DAY, -9, GETDATE()), NULL),
    ('ORD-2025-0004', 4, 1, DATEADD(DAY, -8, GETDATE()), DATEADD(DAY, -7, GETDATE()), NULL),
    ('ORD-2025-0005', 5, 1, DATEADD(DAY, -6, GETDATE()), DATEADD(DAY, -5, GETDATE()), NULL),
    
    -- Pedidos Anulados (Status = 2)
    ('ORD-2025-0006', 6, 2, DATEADD(DAY, -15, GETDATE()), NULL, DATEADD(DAY, -14, GETDATE())),
    
    -- Más pedidos variados
    ('ORD-2025-0007', 7, 0, DATEADD(DAY, -2, GETDATE()), NULL, NULL),
    ('ORD-2025-0008', 8, 1, DATEADD(DAY, -12, GETDATE()), DATEADD(DAY, -11, GETDATE()), NULL),
    ('ORD-2025-0009', 1, 1, DATEADD(DAY, -3, GETDATE()), DATEADD(DAY, -2, GETDATE()), NULL),
    ('ORD-2025-0010', 2, 0, DATEADD(DAY, -1, GETDATE()), NULL, NULL);

PRINT 'Pedidos insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
GO

-- ===========================================
-- LÍNEAS DE PEDIDO (erp.OrderLines)
-- ===========================================

-- Líneas para el pedido ORD-2025-0001
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (1, 1, 2, 2500.00),
    (1, 4, 2, 350.00),
    (1, 2, 5, 25.50);

-- Líneas para el pedido ORD-2025-0002
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (2, 11, 1, 450.00),
    (2, 6, 10, 18.50),
    (2, 7, 5, 15.75);

-- Líneas para el pedido ORD-2025-0003
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (3, 12, 5, 280.00),
    (3, 13, 5, 350.00),
    (3, 14, 10, 35.00);

-- Líneas para el pedido ORD-2025-0004
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (4, 1, 3, 2500.00),
    (4, 5, 5, 120.00),
    (4, 8, 3, 75.00);

-- Líneas para el pedido ORD-2025-0005
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (5, 9, 10, 45.99),
    (5, 10, 5, 125.00),
    (5, 15, 20, 12.50);

-- Líneas para el pedido ORD-2025-0006 (Anulado)
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (6, 3, 2, 89.99),
    (6, 4, 2, 350.00);

-- Líneas para el pedido ORD-2025-0007
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (7, 2, 20, 25.50),
    (7, 6, 30, 18.50),
    (7, 7, 25, 15.75);

-- Líneas para el pedido ORD-2025-0008
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (8, 11, 2, 450.00),
    (8, 1, 1, 2500.00);

-- Líneas para el pedido ORD-2025-0009
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (9, 12, 3, 280.00),
    (9, 13, 3, 350.00);

-- Líneas para el pedido ORD-2025-0010
INSERT INTO erp.OrderLines (OrderId, ProductId, Qty, UnitPrice)
VALUES 
    (10, 5, 10, 120.00),
    (10, 6, 50, 18.50);

PRINT 'Líneas de pedido insertadas: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
GO

-- ===========================================
-- REGISTROS DE AUDITORÍA (erp.AuditLog)
-- ===========================================

-- Ejemplos de registros de auditoría
INSERT INTO erp.AuditLog (UserId, Entity, EntityId, Action, Payload)
VALUES 
    (1, 'Orders', 1, 'CREATE', '{"OrderNumber":"ORD-2025-0001","CustomerId":1}'),
    (2, 'Orders', 2, 'CREATE', '{"OrderNumber":"ORD-2025-0002","CustomerId":2}'),
    (1, 'Orders', 3, 'CREATE', '{"OrderNumber":"ORD-2025-0003","CustomerId":3}'),
    (1, 'Orders', 3, 'CONFIRM', '{"OrderNumber":"ORD-2025-0003","ConfirmedAt":"' + CONVERT(VARCHAR, DATEADD(DAY, -9, GETDATE()), 120) + '"}'),
    (3, 'Orders', 4, 'CREATE', '{"OrderNumber":"ORD-2025-0004","CustomerId":4}'),
    (3, 'Orders', 4, 'CONFIRM', '{"OrderNumber":"ORD-2025-0004","ConfirmedAt":"' + CONVERT(VARCHAR, DATEADD(DAY, -7, GETDATE()), 120) + '"}'),
    (5, 'Orders', 6, 'CREATE', '{"OrderNumber":"ORD-2025-0006","CustomerId":6}'),
    (5, 'Orders', 6, 'CANCEL', '{"OrderNumber":"ORD-2025-0006","Reason":"Cliente canceló la orden"}'),
    (2, 'Products', 1, 'UPDATE', '{"Field":"Price","OldValue":2400.00,"NewValue":2500.00}'),
    (4, 'Stocks', 5, 'ADJUST', '{"ProductId":5,"OnHand":200,"Adjustment":"+50"}');

PRINT 'Registros de auditoría insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
GO

-- ===========================================
-- RESUMEN DE DATOS INSERTADOS
-- ===========================================

PRINT '===========================================';
PRINT 'RESUMEN DE DATOS INSERTADOS:';
PRINT '===========================================';

SELECT 'sec.Users' AS Tabla, COUNT(*) AS Total FROM sec.Users
UNION ALL
SELECT 'erp.Customers', COUNT(*) FROM erp.Customers
UNION ALL
SELECT 'erp.Products', COUNT(*) FROM erp.Products
UNION ALL
SELECT 'erp.Stocks', COUNT(*) FROM erp.Stocks
UNION ALL
SELECT 'erp.Orders', COUNT(*) FROM erp.Orders
UNION ALL
SELECT 'erp.OrderLines', COUNT(*) FROM erp.OrderLines
UNION ALL
SELECT 'erp.AuditLog', COUNT(*) FROM erp.AuditLog;

PRINT '===========================================';
PRINT 'DATOS DE EJEMPLO INSERTADOS EXITOSAMENTE';
PRINT '===========================================';
GO
