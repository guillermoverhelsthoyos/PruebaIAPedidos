# 🚀 Guía de Instalación Rápida
## Sistema ERP - Gestión de Pedidos

---

## 📋 Tabla de Contenidos
1. [Requisitos](#requisitos)
2. [Diagrama de Relaciones](#diagrama-de-relaciones)
3. [Pasos de Instalación](#pasos-de-instalación)
4. [Verificación de la Instalación](#verificación-de-la-instalación)
5. [Flujo de Trabajo del Sistema](#flujo-de-trabajo-del-sistema)

---

## ✅ Requisitos

- **SQL Server**: 2016 o superior
- **Permisos**: DBO o sysadmin en la base de datos destino
- **Cliente SQL**: SQL Server Management Studio (SSMS) o Azure Data Studio

---

## 🗂️ Diagrama de Relaciones

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         ESQUEMA: sec (Seguridad)                        │
└─────────────────────────────────────────────────────────────────────────┘

    ┌──────────────────────┐
    │     sec.Users        │
    ├──────────────────────┤
    │ • Id (PK)            │
    │ • Username (UQ)      │
    │ • PasswordHash       │
    │ • Role               │
    │ • IsActive           │
    │ • CreatedAt          │
    └──────────┬───────────┘
               │
               │ FK (UserId)
               │
               ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                     ESQUEMA: erp (Lógica de Negocio)                    │
└─────────────────────────────────────────────────────────────────────────┘

    ┌──────────────────────┐
    │   erp.Customers      │
    ├──────────────────────┤         ┌──────────────────────┐
    │ • Id (PK)            │         │   erp.Products       │
    │ • Name               │         ├──────────────────────┤
    │ • TaxId (UQ)         │         │ • Id (PK)            │
    │ • IsActive           │         │ • Sku (UQ)           │
    │ • CreatedAt          │         │ • Name               │
    └──────────┬───────────┘         │ • Price              │
               │                     │ • CreatedAt          │
               │ FK (CustomerId)     └──────────┬───────────┘
               │                                │
               ↓                                │ FK (ProductId)
    ┌──────────────────────┐                   │
    │    erp.Orders        │                   ↓
    ├──────────────────────┤         ┌──────────────────────┐
    │ • Id (PK)            │         │   erp.Stocks         │
    │ • Number (UQ)        │         ├──────────────────────┤
    │ • CustomerId (FK)    │         │ • ProductId (PK,FK)  │
    │ • Status             │         │ • OnHand             │
    │ • CreatedAt          │         │ • Reserved           │
    │ • ConfirmedAt        │         └──────────────────────┘
    │ • CanceledAt         │
    └──────────┬───────────┘
               │
               │ FK (OrderId)
               ↓
    ┌──────────────────────┐
    │  erp.OrderLines      │
    ├──────────────────────┤
    │ • Id (PK)            │◄─────┐
    │ • OrderId (FK)       │      │ FK (ProductId)
    │ • ProductId (FK)     │──────┘
    │ • Qty                │
    │ • UnitPrice          │
    │ • LineTotal (CALC)   │
    └──────────────────────┘

    ┌──────────────────────┐
    │   erp.AuditLog       │
    ├──────────────────────┤
    │ • Id (PK)            │
    │ • UserId (FK)        │◄────────── Referencias: sec.Users
    │ • Entity             │
    │ • EntityId           │
    │ • Action             │
    │ • At                 │
    │ • Payload            │
    └──────────────────────┘
```

### Leyenda:
- **PK**: Primary Key (Clave Primaria)
- **FK**: Foreign Key (Clave Foránea)
- **UQ**: Unique (Único)
- **CALC**: Calculated/Computed (Campo Calculado)

---

## 📦 Pasos de Instalación

### Paso 1: Crear o Seleccionar Base de Datos

```sql
-- Opción A: Crear nueva base de datos
CREATE DATABASE ERPDatabase;
GO

-- Opción B: Usar base de datos existente
USE [NombreDeTuBaseDeDatos];
GO
```

### Paso 2: Ejecutar Script de Estructura

Ejecutar el archivo: **`DatabaseSchema.sql`**

Este script:
- ✅ Crea los esquemas `sec` y `erp`
- ✅ Crea todas las tablas con sus restricciones
- ✅ Define claves primarias, foráneas y únicas
- ✅ Crea índices para optimización
- ✅ Establece valores por defecto

```sql
-- Ejecutar desde SSMS o Azure Data Studio
-- Archivo: DatabaseSchema.sql
```

### Paso 3: Cargar Datos de Ejemplo (Opcional)

Ejecutar el archivo: **`SampleData.sql`**

Este script inserta:
- 5 usuarios de prueba
- 8 clientes
- 15 productos
- Stock inicial para todos los productos
- 10 pedidos de ejemplo con diferentes estados
- Líneas de detalle para cada pedido
- Registros de auditoría

```sql
-- Ejecutar desde SSMS o Azure Data Studio
-- Archivo: SampleData.sql
```

### Paso 4: Crear Procedimientos Almacenados

Ejecutar el archivo: **`StoredProcedures.sql`**

Este script crea:
- `sp_CreateOrder` - Crear pedidos
- `sp_AddOrderLine` - Agregar líneas
- `sp_ConfirmOrder` - Confirmar pedidos
- `sp_CancelOrder` - Anular pedidos
- `sp_GetOrderDetails` - Consultar detalles
- `sp_OrdersByStatus` - Reportes
- `sp_StockReport` - Inventario

```sql
-- Ejecutar desde SSMS o Azure Data Studio
-- Archivo: StoredProcedures.sql
```

---

## ✔️ Verificación de la Instalación

Ejecutar las siguientes consultas para verificar:

```sql
-- 1. Verificar esquemas creados
SELECT name FROM sys.schemas WHERE name IN ('sec', 'erp');

-- 2. Verificar tablas creadas
SELECT 
    s.name AS Schema_Name,
    t.name AS Table_Name,
    p.rows AS Row_Count
FROM sys.tables t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
INNER JOIN sys.partitions p ON t.object_id = p.object_id
WHERE s.name IN ('sec', 'erp') AND p.index_id IN (0,1)
ORDER BY s.name, t.name;

-- 3. Verificar procedimientos almacenados
SELECT 
    s.name AS Schema_Name,
    o.name AS Procedure_Name
FROM sys.objects o
INNER JOIN sys.schemas s ON o.schema_id = s.schema_id
WHERE o.type = 'P' AND s.name = 'erp'
ORDER BY o.name;

-- 4. Verificar relaciones (Foreign Keys)
SELECT 
    fk.name AS FK_Name,
    OBJECT_NAME(fk.parent_object_id) AS Table_Name,
    COL_NAME(fc.parent_object_id, fc.parent_column_id) AS Column_Name,
    OBJECT_NAME(fk.referenced_object_id) AS Referenced_Table,
    COL_NAME(fc.referenced_object_id, fc.referenced_column_id) AS Referenced_Column
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fc ON fk.object_id = fc.constraint_object_id
ORDER BY Table_Name;
```

### Resultado Esperado:

**Esquemas:** 2 (sec, erp)  
**Tablas:** 7 (Users, Customers, Products, Stocks, Orders, OrderLines, AuditLog)  
**Procedimientos:** 7  
**Claves Foráneas:** 6

---

## 🔄 Flujo de Trabajo del Sistema

### 1️⃣ **Creación de Pedido**

```
Usuario Autenticado
       ↓
Seleccionar Cliente
       ↓
Crear Pedido (Status=0: Nuevo)
       ↓
Agregar Líneas de Productos
       ↓
Pedido Guardado
```

**SQL:**
```sql
EXEC erp.sp_CreateOrder 
    @OrderNumber = 'ORD-2025-0100',
    @CustomerId = 1,
    @UserId = 1,
    @OrderId = @OrderId OUTPUT;

EXEC erp.sp_AddOrderLine
    @OrderId = @OrderId,
    @ProductId = 1,
    @Qty = 2,
    @UserId = 1,
    @OrderLineId = @LineId OUTPUT;
```

### 2️⃣ **Confirmación de Pedido**

```
Pedido en Estado Nuevo
       ↓
Validar Stock Disponible
       ↓
Reservar Stock
       ↓
Cambiar Status a 1 (Confirmado)
       ↓
Registrar Auditoría
```

**SQL:**
```sql
EXEC erp.sp_ConfirmOrder
    @OrderId = @OrderId,
    @UserId = 1;
```

### 3️⃣ **Anulación de Pedido**

```
Pedido Existente
       ↓
Validar Estado Actual
       ↓
Liberar Stock (si estaba reservado)
       ↓
Cambiar Status a 2 (Anulado)
       ↓
Registrar Auditoría
```

**SQL:**
```sql
EXEC erp.sp_CancelOrder
    @OrderId = @OrderId,
    @UserId = 1,
    @Reason = 'Cliente solicitó cancelación';
```

---

## 📊 Estados del Pedido

| Código | Estado | Descripción | Acciones Permitidas |
|--------|--------|-------------|---------------------|
| **0** | Nuevo | Pedido creado, no confirmado | Agregar líneas, Confirmar, Anular |
| **1** | Confirmado | Pedido confirmado y procesado | Anular (libera stock) |
| **2** | Anulado | Pedido cancelado | Ninguna |

---

## 🔐 Roles de Usuario

| Role | Permisos Típicos |
|------|------------------|
| **Administrador** | Acceso completo al sistema |
| **Vendedor** | Crear y consultar pedidos |
| **Bodeguero** | Gestión de inventario |
| **Supervisor** | Confirmar y anular pedidos |

---

## 📁 Archivos del Proyecto

| Archivo | Descripción |
|---------|-------------|
| `DatabaseSchema.sql` | Script principal de creación de estructura |
| `SampleData.sql` | Datos de ejemplo para pruebas |
| `StoredProcedures.sql` | Procedimientos almacenados |
| `QueryExamples.sql` | Ejemplos de consultas y uso |
| `CleanupScript.sql` | Limpieza y mantenimiento |
| `README.md` | Documentación completa del sistema |
| `INSTALLATION_GUIDE.md` | Esta guía de instalación |

---

## 🛠️ Tareas Post-Instalación

### Configuración de Seguridad

1. **Cambiar contraseñas de usuarios de prueba**
2. **Configurar permisos por rol**
3. **Habilitar cifrado de datos sensibles**
4. **Configurar backups automáticos**

### Optimización

1. **Revisar y ajustar índices según uso real**
2. **Configurar mantenimiento de estadísticas**
3. **Implementar políticas de retención de auditoría**
4. **Monitorear rendimiento de consultas**

---

## 📞 Soporte y Recursos

- **Documentación completa**: Ver `README.md`
- **Ejemplos de uso**: Ver `QueryExamples.sql`
- **Limpieza de datos**: Ver `CleanupScript.sql`

---

## ✨ Características Principales

- ✅ **Gestión completa de pedidos** (Crear, Confirmar, Anular)
- ✅ **Control de inventario en tiempo real**
- ✅ **Auditoría completa de operaciones**
- ✅ **Validaciones de integridad de datos**
- ✅ **Procedimientos almacenados para operaciones comunes**
- ✅ **Índices optimizados para consultas frecuentes**
- ✅ **Campos calculados para totales automáticos**
- ✅ **Soporte para múltiples roles de usuario**

---

## 📝 Notas Importantes

> ⚠️ **Seguridad**: Los ejemplos usan SHA2_256 para las contraseñas. En producción, use algoritmos más seguros como bcrypt o PBKDF2.

> 💡 **Performance**: Los índices incluidos están optimizados para operaciones comunes. Ajuste según su caso de uso.

> 🔄 **Auditoría**: Todos los cambios importantes se registran automáticamente en `erp.AuditLog`.

> 📦 **Stock**: El sistema valida automáticamente disponibilidad antes de confirmar pedidos.

---

**Versión**: 1.0  
**Fecha**: Octubre 2025  
**Proyecto**: INSTRUMENTO DE EVALUACIÓN – RETO 1: GESTION DE PEDIDOS

---

## 🎯 ¡Listo para Usar!

Una vez completados todos los pasos, el sistema estará completamente funcional y listo para gestionar pedidos.

Para comenzar a usar el sistema, consulte los ejemplos en `QueryExamples.sql`.
