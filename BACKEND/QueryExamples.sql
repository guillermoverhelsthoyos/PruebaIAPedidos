-- ===========================================
-- EJEMPLOS DE CONSULTAS Y USO DE PROCEDIMIENTOS
-- Sistema ERP - Gestión de Pedidos
-- ===========================================

USE [NombreDeTuBaseDeDatos]; -- Cambiar por el nombre de tu base de datos
GO

-- ===========================================
-- EJEMPLOS DE USO DE PROCEDIMIENTOS ALMACENADOS
-- ===========================================

-- ========================================
-- 1. CREAR UN NUEVO PEDIDO
-- ========================================

DECLARE @OrderId INT;

EXEC erp.sp_CreateOrder 
    @OrderNumber = 'ORD-2025-0100',
    @CustomerId = 1,
    @UserId = 1,
    @OrderId = @OrderId OUTPUT;

SELECT @OrderId AS 'ID del Pedido Creado';
GO

-- ========================================
-- 2. AGREGAR LÍNEAS AL PEDIDO
-- ========================================

DECLARE @OrderLineId INT;

-- Agregar primera línea
EXEC erp.sp_AddOrderLine
    @OrderId = 1, -- Usar el ID del pedido creado anteriormente
    @ProductId = 1,
    @Qty = 2,
    @UserId = 1,
    @OrderLineId = @OrderLineId OUTPUT;

-- Agregar segunda línea
EXEC erp.sp_AddOrderLine
    @OrderId = 1,
    @ProductId = 4,
    @Qty = 3,
    @UserId = 1,
    @OrderLineId = @OrderLineId OUTPUT;

SELECT @OrderLineId AS 'ID de la Última Línea Agregada';
GO

-- ========================================
-- 3. CONFIRMAR UN PEDIDO
-- ========================================

EXEC erp.sp_ConfirmOrder
    @OrderId = 1,
    @UserId = 5; -- Usuario supervisor
GO

-- ========================================
-- 4. ANULAR UN PEDIDO
-- ========================================

EXEC erp.sp_CancelOrder
    @OrderId = 6,
    @UserId = 5,
    @Reason = 'Cliente solicitó cancelación';
GO

-- ========================================
-- 5. OBTENER DETALLES DE UN PEDIDO
-- ========================================

EXEC erp.sp_GetOrderDetails
    @OrderId = 1;
GO

-- ========================================
-- 6. REPORTE DE PEDIDOS POR ESTADO
-- ========================================

-- Todos los pedidos nuevos
EXEC erp.sp_OrdersByStatus
    @Status = 0;

-- Todos los pedidos confirmados en los últimos 30 días
EXEC erp.sp_OrdersByStatus
    @Status = 1,
    @DateFrom = DATEADD(DAY, -30, GETDATE());

-- Todos los pedidos (sin filtro de estado)
EXEC erp.sp_OrdersByStatus;
GO

-- ========================================
-- 7. REPORTE DE STOCK
-- ========================================

-- Stock con umbral de alerta en 20 unidades
EXEC erp.sp_StockReport
    @LowStockThreshold = 20;
GO

-- ===========================================
-- CONSULTAS ÚTILES ADICIONALES
-- ===========================================

-- ========================================
-- Listar todos los usuarios activos
-- ========================================
SELECT 
    Id,
    Username,
    Role,
    IsActive,
    CreatedAt
FROM sec.Users
WHERE IsActive = 1
ORDER BY Username;
GO

-- ========================================
-- Clientes con más pedidos
-- ========================================
SELECT 
    c.Id,
    c.Name AS CustomerName,
    c.TaxId,
    COUNT(o.Id) AS TotalOrders,
    SUM(CASE WHEN o.Status = 1 THEN 1 ELSE 0 END) AS ConfirmedOrders,
    SUM(CASE WHEN o.Status = 0 THEN 1 ELSE 0 END) AS PendingOrders
FROM erp.Customers c
LEFT JOIN erp.Orders o ON c.Id = o.CustomerId
GROUP BY c.Id, c.Name, c.TaxId
ORDER BY TotalOrders DESC;
GO

-- ========================================
-- Productos más vendidos
-- ========================================
SELECT TOP 10
    p.Id,
    p.Sku,
    p.Name AS ProductName,
    p.Price,
    SUM(ol.Qty) AS TotalQuantitySold,
    SUM(ol.LineTotal) AS TotalRevenue,
    COUNT(DISTINCT ol.OrderId) AS NumberOfOrders
FROM erp.Products p
INNER JOIN erp.OrderLines ol ON p.Id = ol.ProductId
INNER JOIN erp.Orders o ON ol.OrderId = o.Id
WHERE o.Status = 1 -- Solo pedidos confirmados
GROUP BY p.Id, p.Sku, p.Name, p.Price
ORDER BY TotalQuantitySold DESC;
GO

-- ========================================
-- Pedidos con su total y número de líneas
-- ========================================
SELECT 
    o.Id,
    o.Number AS OrderNumber,
    c.Name AS CustomerName,
    CASE o.Status
        WHEN 0 THEN 'Nuevo'
        WHEN 1 THEN 'Confirmado'
        WHEN 2 THEN 'Anulado'
    END AS Status,
    COUNT(ol.Id) AS LineCount,
    SUM(ol.LineTotal) AS TotalAmount,
    o.CreatedAt,
    o.ConfirmedAt
FROM erp.Orders o
INNER JOIN erp.Customers c ON o.CustomerId = c.Id
LEFT JOIN erp.OrderLines ol ON o.Id = ol.OrderId
GROUP BY 
    o.Id, o.Number, c.Name, o.Status, 
    o.CreatedAt, o.ConfirmedAt
ORDER BY o.CreatedAt DESC;
GO

-- ========================================
-- Stock crítico (productos sin stock disponible)
-- ========================================
SELECT 
    p.Id,
    p.Sku,
    p.Name AS ProductName,
    s.OnHand,
    s.Reserved,
    (s.OnHand - s.Reserved) AS Available
FROM erp.Products p
INNER JOIN erp.Stocks s ON p.Id = s.ProductId
WHERE (s.OnHand - s.Reserved) <= 0
ORDER BY Available ASC;
GO

-- ========================================
-- Historial de auditoría de un pedido específico
-- ========================================
SELECT 
    a.Id,
    a.Action,
    u.Username AS PerformedBy,
    a.At AS ActionDate,
    a.Payload
FROM erp.AuditLog a
LEFT JOIN sec.Users u ON a.UserId = u.Id
WHERE a.Entity = 'Orders' AND a.EntityId = 1
ORDER BY a.At DESC;
GO

-- ========================================
-- Resumen de ventas por cliente (últimos 30 días)
-- ========================================
SELECT 
    c.Id,
    c.Name AS CustomerName,
    COUNT(o.Id) AS OrderCount,
    SUM(ol.LineTotal) AS TotalSales
FROM erp.Customers c
INNER JOIN erp.Orders o ON c.Id = o.CustomerId
INNER JOIN erp.OrderLines ol ON o.Id = ol.OrderId
WHERE o.Status = 1 
  AND o.ConfirmedAt >= DATEADD(DAY, -30, GETDATE())
GROUP BY c.Id, c.Name
ORDER BY TotalSales DESC;
GO

-- ========================================
-- Productos nunca vendidos
-- ========================================
SELECT 
    p.Id,
    p.Sku,
    p.Name AS ProductName,
    p.Price,
    p.CreatedAt
FROM erp.Products p
LEFT JOIN erp.OrderLines ol ON p.Id = ol.ProductId
WHERE ol.Id IS NULL
ORDER BY p.CreatedAt DESC;
GO

-- ========================================
-- Pedidos pendientes de confirmación con antigüedad
-- ========================================
SELECT 
    o.Id,
    o.Number AS OrderNumber,
    c.Name AS CustomerName,
    o.CreatedAt,
    DATEDIFF(DAY, o.CreatedAt, GETDATE()) AS DaysPending,
    SUM(ol.LineTotal) AS TotalAmount
FROM erp.Orders o
INNER JOIN erp.Customers c ON o.CustomerId = c.Id
INNER JOIN erp.OrderLines ol ON o.Id = ol.OrderId
WHERE o.Status = 0 -- Pedidos nuevos
GROUP BY o.Id, o.Number, c.Name, o.CreatedAt
ORDER BY DaysPending DESC;
GO

-- ========================================
-- Análisis de actividad por usuario
-- ========================================
SELECT 
    u.Id,
    u.Username,
    u.Role,
    COUNT(a.Id) AS TotalActions,
    MAX(a.At) AS LastAction
FROM sec.Users u
LEFT JOIN erp.AuditLog a ON u.Id = a.UserId
WHERE u.IsActive = 1
GROUP BY u.Id, u.Username, u.Role
ORDER BY TotalActions DESC;
GO

-- ========================================
-- Valor total del inventario
-- ========================================
SELECT 
    p.Id,
    p.Sku,
    p.Name AS ProductName,
    p.Price,
    s.OnHand,
    s.Reserved,
    (s.OnHand - s.Reserved) AS Available,
    (p.Price * s.OnHand) AS TotalInventoryValue,
    (p.Price * (s.OnHand - s.Reserved)) AS AvailableInventoryValue
FROM erp.Products p
LEFT JOIN erp.Stocks s ON p.Id = s.ProductId
ORDER BY TotalInventoryValue DESC;

-- Resumen total
SELECT 
    SUM(p.Price * ISNULL(s.OnHand, 0)) AS TotalInventoryValue,
    SUM(p.Price * (ISNULL(s.OnHand, 0) - ISNULL(s.Reserved, 0))) AS TotalAvailableValue,
    COUNT(p.Id) AS TotalProducts
FROM erp.Products p
LEFT JOIN erp.Stocks s ON p.Id = s.ProductId;
GO

-- ===========================================
-- CONSULTAS DE VALIDACIÓN DE INTEGRIDAD
-- ===========================================

-- ========================================
-- Verificar productos sin stock registrado
-- ========================================
SELECT 
    p.Id,
    p.Sku,
    p.Name
FROM erp.Products p
LEFT JOIN erp.Stocks s ON p.Id = s.ProductId
WHERE s.ProductId IS NULL;
GO

-- ========================================
-- Verificar pedidos sin líneas
-- ========================================
SELECT 
    o.Id,
    o.Number,
    o.Status
FROM erp.Orders o
LEFT JOIN erp.OrderLines ol ON o.Id = ol.OrderId
WHERE ol.Id IS NULL;
GO

-- ========================================
-- Verificar inconsistencias en stock reservado
-- ========================================
SELECT 
    s.ProductId,
    p.Name AS ProductName,
    s.OnHand,
    s.Reserved,
    ISNULL(SUM(ol.Qty), 0) AS ActualReserved
FROM erp.Stocks s
INNER JOIN erp.Products p ON s.ProductId = p.Id
LEFT JOIN erp.OrderLines ol ON s.ProductId = ol.ProductId
LEFT JOIN erp.Orders o ON ol.OrderId = o.Id AND o.Status = 1 -- Solo pedidos confirmados
GROUP BY s.ProductId, p.Name, s.OnHand, s.Reserved
HAVING s.Reserved <> ISNULL(SUM(ol.Qty), 0);
GO

PRINT '===========================================';
PRINT 'EJEMPLOS DE CONSULTAS EJECUTADOS';
PRINT '===========================================';
