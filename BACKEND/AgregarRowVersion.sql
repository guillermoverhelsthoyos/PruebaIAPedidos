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
    
    PRINT '  ✓ Columna RowVersion agregada a erp.Stocks';
END
ELSE
BEGIN
    PRINT '  → Columna RowVersion ya existe en erp.Stocks';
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
    
    PRINT '  ✓ Columna RowVersion agregada a erp.Orders';
END
ELSE
BEGIN
    PRINT '  → Columna RowVersion ya existe en erp.Orders';
END
GO

-- =====================================================
-- VERIFICACIÓN
-- =====================================================

PRINT '';
PRINT '===========================================';
PRINT 'VERIFICACIÓN DE COLUMNAS';
PRINT '===========================================';
PRINT '';

SELECT 
    s.name AS Esquema,
    t.name AS Tabla,
    c.name AS Columna,
    ty.name AS TipoDato,
    CASE 
        WHEN c.is_rowguidcol = 1 THEN 'Sí'
        ELSE 'No'
    END AS EsRowGuid,
    CASE 
        WHEN ty.name = 'timestamp' THEN 'Sí (ROWVERSION)'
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
PRINT '  erp     | Orders | RowVersion | timestamp | Sí (ROWVERSION)';
PRINT '  erp     | Stocks | RowVersion | timestamp | Sí (ROWVERSION)';
PRINT '';

-- =====================================================
-- INSTRUCCIONES FINALES
-- =====================================================

PRINT '===========================================';
PRINT '✓ PROCESO COMPLETADO EXITOSAMENTE';
PRINT '===========================================';
PRINT '';
PRINT 'PRÓXIMOS PASOS:';
PRINT '  1. Verifica que las 2 columnas aparezcan arriba';
PRINT '  2. Reinicia la aplicación .NET (Ctrl+C y dotnet run)';
PRINT '  3. Prueba crear/confirmar pedidos desde Swagger';
PRINT '';
PRINT 'NOTA:';
PRINT '  - Las columnas RowVersion se actualizan automáticamente';
PRINT '  - SQL Server asigna un valor único en cada UPDATE';
PRINT '  - Entity Framework las usa para concurrencia optimista';
PRINT '  - Cualquier conflicto retornará HTTP 409 Conflict';
PRINT '';
PRINT '===========================================';
GO
