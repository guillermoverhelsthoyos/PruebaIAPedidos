# Sistema ERP - Base de Datos

## Descripción
Sistema de gestión de pedidos ERP con esquemas de seguridad y lógica de negocio.

**INSTRUMENTO DE EVALUACIÓN – RETO 1: GESTION DE PEDIDOS**

---

## Estructura de la Base de Datos

### Esquema `sec` (Seguridad)

#### Tabla: `sec.Users`
Gestión de usuarios del sistema con autenticación y roles.

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| Id | INT IDENTITY | PRIMARY KEY | Identificador único del usuario |
| Username | NVARCHAR(80) | UNIQUE, NOT NULL | Nombre de usuario único |
| PasswordHash | VARBINARY(256) | NOT NULL | Hash de la contraseña (cifrada) |
| Role | NVARCHAR(40) | NULL | Rol del usuario en el sistema |
| IsActive | BIT | NOT NULL, DEFAULT(1) | Estado activo/inactivo del usuario |
| CreatedAt | DATETIME2 | NOT NULL, DEFAULT(SYSUTCDATETIME()) | Fecha de creación |

---

### Esquema `erp` (Lógica de Negocio)

#### Tabla: `erp.Customers`
Gestión de clientes del sistema.

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| Id | INT IDENTITY | PRIMARY KEY | Identificador único del cliente |
| Name | NVARCHAR(120) | NOT NULL | Nombre del cliente |
| TaxId | NVARCHAR(32) | UNIQUE, NOT NULL | Identificación fiscal única |
| IsActive | BIT | NOT NULL, DEFAULT(1) | Estado activo/inactivo del cliente |
| CreatedAt | DATETIME2 | NOT NULL, DEFAULT(SYSUTCDATETIME()) | Fecha de creación |

#### Tabla: `erp.Products`
Catálogo de productos disponibles.

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| Id | INT IDENTITY | PRIMARY KEY | Identificador único del producto |
| Sku | NVARCHAR(40) | UNIQUE, NOT NULL | Código SKU único del producto |
| Name | NVARCHAR(120) | NOT NULL | Nombre del producto |
| Price | DECIMAL(18,2) | NOT NULL, CHECK(Price >= 0) | Precio unitario del producto |
| CreatedAt | DATETIME2 | NOT NULL, DEFAULT(SYSUTCDATETIME()) | Fecha de creación |

#### Tabla: `erp.Stocks`
Control de inventario de productos.

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| ProductId | INT | PRIMARY KEY, FK → Products(Id) | Referencia al producto |
| OnHand | INT | NOT NULL, CHECK(OnHand >= 0) | Cantidad disponible en inventario |
| Reserved | INT | NOT NULL, CHECK(Reserved >= 0) | Cantidad reservada para pedidos |

#### Tabla: `erp.Orders`
Gestión de pedidos de clientes.

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| Id | INT IDENTITY | PRIMARY KEY | Identificador único del pedido |
| Number | NVARCHAR(30) | UNIQUE, NOT NULL | Número único del pedido |
| CustomerId | INT | NOT NULL, FK → Customers(Id) | Referencia al cliente |
| Status | TINYINT | NOT NULL | Estado del pedido (0=Nuevo, 1=Confirmado, 2=Anulado) |
| CreatedAt | DATETIME2 | NOT NULL, DEFAULT(SYSUTCDATETIME()) | Fecha de creación |
| ConfirmedAt | DATETIME2 | NULL | Fecha de confirmación |
| CanceledAt | DATETIME2 | NULL | Fecha de anulación |

**Estados del Pedido:**
- `0` = Nuevo
- `1` = Confirmado
- `2` = Anulado

#### Tabla: `erp.OrderLines`
Líneas de detalle de cada pedido.

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| Id | INT IDENTITY | PRIMARY KEY | Identificador único de la línea |
| OrderId | INT | NOT NULL, FK → Orders(Id) | Referencia al pedido |
| ProductId | INT | NOT NULL, FK → Products(Id) | Referencia al producto |
| Qty | INT | NOT NULL, CHECK(Qty > 0) | Cantidad solicitada |
| UnitPrice | DECIMAL(18,2) | NOT NULL, CHECK(UnitPrice >= 0) | Precio unitario al momento del pedido |
| LineTotal | DECIMAL(18,2) | COMPUTED, PERSISTED | Total de la línea (Qty × UnitPrice) |

#### Tabla: `erp.AuditLog`
Registro de auditoría de operaciones del sistema.

| Campo | Tipo | Restricciones | Descripción |
|-------|------|---------------|-------------|
| Id | BIGINT IDENTITY | PRIMARY KEY | Identificador único del registro |
| UserId | INT | NULL, FK → sec.Users(Id) | Usuario que realizó la acción |
| Entity | NVARCHAR(40) | NULL | Entidad afectada |
| EntityId | INT | NULL | Identificador de la entidad afectada |
| Action | NVARCHAR(30) | NULL | Acción realizada |
| At | DATETIME2 | NOT NULL, DEFAULT(SYSUTCDATETIME()) | Fecha y hora de la acción |
| Payload | NVARCHAR(MAX) | NULL | Información adicional en formato JSON |

---

## Instalación

### Requisitos Previos
- SQL Server 2016 o superior
- Permisos para crear esquemas y tablas

### Pasos de Instalación

1. **Ejecutar el script principal:**
   ```sql
   -- Ejecutar DatabaseSchema.sql
   ```

2. **Cargar datos de ejemplo (opcional):**
   ```sql
   -- Ejecutar SampleData.sql
   ```

---

## Relaciones Entre Tablas

```
sec.Users
    └─→ erp.AuditLog (UserId)

erp.Customers
    └─→ erp.Orders (CustomerId)

erp.Products
    ├─→ erp.Stocks (ProductId)
    └─→ erp.OrderLines (ProductId)

erp.Orders
    └─→ erp.OrderLines (OrderId)
```

---

## Índices Creados

Para optimizar el rendimiento, se han creado los siguientes índices:

- `IX_Orders_CustomerId` - Búsqueda de pedidos por cliente
- `IX_Orders_Status` - Filtrado de pedidos por estado
- `IX_OrderLines_OrderId` - Obtención de líneas por pedido
- `IX_OrderLines_ProductId` - Consulta de productos en pedidos
- `IX_AuditLog_UserId` - Auditoría por usuario
- `IX_AuditLog_Entity_EntityId` - Auditoría por entidad

---

## Consultas Útiles

### Verificar estructura creada
```sql
-- Listar esquemas
SELECT * FROM sys.schemas WHERE name IN ('sec', 'erp');

-- Listar tablas por esquema
SELECT 
    s.name AS Schema_Name,
    t.name AS Table_Name
FROM sys.tables t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
WHERE s.name IN ('sec', 'erp')
ORDER BY s.name, t.name;
```

### Consultar pedido con sus líneas
```sql
SELECT 
    o.Number AS OrderNumber,
    c.Name AS CustomerName,
    o.Status,
    ol.Qty,
    p.Name AS ProductName,
    ol.UnitPrice,
    ol.LineTotal
FROM erp.Orders o
INNER JOIN erp.Customers c ON o.CustomerId = c.Id
INNER JOIN erp.OrderLines ol ON o.Id = ol.OrderId
INNER JOIN erp.Products p ON ol.ProductId = p.Id
WHERE o.Id = 1;
```

### Verificar inventario disponible
```sql
SELECT 
    p.Sku,
    p.Name,
    s.OnHand,
    s.Reserved,
    (s.OnHand - s.Reserved) AS Available
FROM erp.Products p
LEFT JOIN erp.Stocks s ON p.Id = s.ProductId;
```

---

## Notas de Seguridad

- **PasswordHash**: Almacena contraseñas cifradas. Nunca almacene contraseñas en texto plano.
- **Roles**: Implemente un sistema de roles adecuado según los requisitos del negocio.
- **AuditLog**: Registre todas las operaciones críticas para trazabilidad.

---

## Autor
Sistema desarrollado para el INSTRUMENTO DE EVALUACIÓN – RETO 1: GESTION DE PEDIDOS

---

## Versión
**v1.0** - Octubre 2025
