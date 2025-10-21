# 📋 Guía de Auditoría y Trazabilidad - Sistema ERP

## 🎯 Objetivo

El sistema registra **automáticamente** todas las operaciones críticas realizadas sobre los pedidos para mantener una **trazabilidad completa** y cumplir con requisitos de auditoría.

---

## 🗄️ Tabla de Auditoría: `erp.AuditLog`

### **Estructura**

```sql
CREATE TABLE erp.AuditLog (
    Id BIGINT IDENTITY PRIMARY KEY,
    UserId INT NULL,                    -- Usuario que ejecutó la acción
    Entity NVARCHAR(40) NULL,          -- Entidad afectada (e.g., "Orders")
    EntityId INT NULL,                  -- ID del registro afectado
    Action NVARCHAR(30) NULL,          -- Tipo de acción (CREATE, UPDATE, CONFIRM, CANCEL)
    At DATETIME2 NOT NULL,             -- Timestamp UTC de la operación
    Payload NVARCHAR(MAX) NULL,        -- JSON con detalles específicos
    CONSTRAINT FK_AuditLog_Users FOREIGN KEY (UserId) REFERENCES sec.Users(Id)
);
```

### **Índices**
- `IX_AuditLog_UserId` - Búsqueda por usuario
- `IX_AuditLog_Entity_EntityId` - Búsqueda por entidad y su ID

---

## ✅ Eventos Auditados Automáticamente

### **1. CREATE - Creación de Pedido**
**Cuándo:** Al crear un nuevo pedido mediante `POST /api/v1/orders`

**Información registrada:**
```json
{
  "orderNumber": "ORD-20251021-0001",
  "CustomerId": 1,
  "LineCount": 3
}
```

**Código que lo ejecuta:**
```csharp
await LogAuditAsync(userId, "Orders", order.Id, "CREATE",
    JsonSerializer.Serialize(new { orderNumber, dto.CustomerId, LineCount = dto.Lines.Count }));
```

---

### **2. UPDATE - Modificación de Pedido**
**Cuándo:** Al actualizar un pedido (solo si está en estado "Nuevo") mediante `PUT /api/v1/orders/{id}`

**Información registrada:**
```json
{
  "CustomerId": 2,
  "LineCount": 2
}
```

**Código que lo ejecuta:**
```csharp
await LogAuditAsync(userId, "Orders", order.Id, "UPDATE",
    JsonSerializer.Serialize(new { dto.CustomerId, LineCount = dto.Lines.Count }));
```

---

### **3. CONFIRM - Confirmación de Pedido**
**Cuándo:** Al confirmar un pedido (reserva stock) mediante `POST /api/v1/orders/{id}/confirm`

**Información registrada:**
```json
{
  "ConfirmedAt": "2025-10-21T15:30:00Z"
}
```

**Impacto:**
- ✅ Cambia estado a "Confirmado"
- ✅ Reserva stock (incrementa `Reserved` en `erp.Stocks`)
- ✅ Registra timestamp de confirmación
- ✅ Audita quién confirmó y cuándo

**Código que lo ejecuta:**
```csharp
await LogAuditAsync(userId, "Orders", order.Id, "CONFIRM",
    JsonSerializer.Serialize(new { ConfirmedAt = order.ConfirmedAt }));
```

---

### **4. CANCEL - Anulación de Pedido**
**Cuándo:** Al anular un pedido (libera stock) mediante `POST /api/v1/orders/{id}/cancel`

**Información registrada:**
```json
{
  "CanceledAt": "2025-10-21T16:45:00Z"
}
```

**Impacto:**
- ✅ Cambia estado a "Anulado"
- ✅ Libera stock (decrementa `Reserved` en `erp.Stocks`)
- ✅ Registra timestamp de anulación
- ✅ Audita quién anuló y cuándo

**Código que lo ejecuta:**
```csharp
await LogAuditAsync(userId, "Orders", order.Id, "CANCEL",
    JsonSerializer.Serialize(new { CanceledAt = order.CanceledAt }));
```

---

## 🔍 Consultas de Trazabilidad

### **Ver historial completo de un pedido**

```sql
USE DBIAFASE2;

DECLARE @OrderId INT = 1;

SELECT 
    a.At AS FechaHora,
    u.Username AS Usuario,
    u.Role AS Rol,
    a.Action AS Accion,
    a.Payload AS Detalles
FROM erp.AuditLog a
LEFT JOIN sec.Users u ON a.UserId = u.Id
WHERE a.Entity = 'Orders' 
  AND a.EntityId = @OrderId
ORDER BY a.At ASC;
```

### **Ver quién confirmó pedidos hoy**

```sql
SELECT 
    o.Number AS NumeroPedido,
    c.Name AS Cliente,
    u.Username AS ConfirmadoPor,
    a.At AS FechaConfirmacion
FROM erp.AuditLog a
INNER JOIN erp.Orders o ON a.EntityId = o.Id
INNER JOIN erp.Customers c ON o.CustomerId = c.Id
INNER JOIN sec.Users u ON a.UserId = u.Id
WHERE a.Action = 'CONFIRM'
  AND a.Entity = 'Orders'
  AND CAST(a.At AS DATE) = CAST(GETUTCDATE() AS DATE)
ORDER BY a.At DESC;
```

### **Ver actividad por usuario**

```sql
SELECT 
    u.Username AS Usuario,
    a.Action AS Accion,
    COUNT(*) AS TotalOperaciones,
    MAX(a.At) AS UltimaOperacion
FROM erp.AuditLog a
INNER JOIN sec.Users u ON a.UserId = u.Id
WHERE a.Entity = 'Orders'
GROUP BY u.Username, a.Action
ORDER BY u.Username, TotalOperaciones DESC;
```

---

## 📊 Ejemplo de Timeline Completo

Para el pedido ID = 1:

| Paso | Fecha/Hora | Usuario | Acción | Detalles |
|------|------------|---------|--------|----------|
| 1 | 2025-10-21 14:00:00 | vendedor01 | CREATE | {"orderNumber":"ORD-20251021-0001","CustomerId":1,"LineCount":3} |
| 2 | 2025-10-21 14:05:00 | vendedor01 | UPDATE | {"CustomerId":1,"LineCount":2} |
| 3 | 2025-10-21 15:30:00 | supervisor | CONFIRM | {"ConfirmedAt":"2025-10-21T15:30:00Z"} |

---

## 🎯 Beneficios de la Auditoría

### **1. Trazabilidad Completa**
- ✅ Saber quién creó cada pedido
- ✅ Saber quién lo modificó y cuándo
- ✅ Saber quién lo confirmó (reservó stock)
- ✅ Saber quién lo anuló (liberó stock)

### **2. Responsabilidad**
- ✅ Identificar al usuario responsable de cada acción
- ✅ Ver el rol del usuario (Administrador, Vendedor, Supervisor)
- ✅ Detectar patrones de uso o problemas

### **3. Cumplimiento**
- ✅ Cumplir con requisitos legales y de auditoría
- ✅ Generar reportes de actividad
- ✅ Investigar incidentes o errores

### **4. Análisis**
- ✅ Estadísticas de productividad por usuario
- ✅ Tiempos promedio entre creación y confirmación
- ✅ Identificar cuellos de botella

---

## 🔐 Seguridad de la Auditoría

### **Características de Seguridad:**

1. **Solo INSERT**: La auditoría solo permite agregar registros, no modificar ni eliminar
2. **Timestamps UTC**: Todas las fechas en UTC para consistencia global
3. **UserId vinculado**: Cada acción está ligada al usuario autenticado vía JWT
4. **Payload JSON**: Detalles adicionales en formato estructurado
5. **Índices optimizados**: Consultas rápidas por usuario y entidad

### **Permisos Recomendados (SQL Server):**

```sql
-- Solo la aplicación puede insertar en AuditLog
GRANT INSERT ON erp.AuditLog TO [AppUser];

-- Auditores pueden leer pero no modificar
GRANT SELECT ON erp.AuditLog TO [AuditorRole];
DENY UPDATE, DELETE ON erp.AuditLog TO [AuditorRole];
```

---

## 📝 Información Capturada por Operación

### **CREATE**
- Número de pedido generado
- ID del cliente
- Cantidad de líneas

### **UPDATE**
- Nuevo ID de cliente (si cambió)
- Nueva cantidad de líneas

### **CONFIRM**
- Timestamp exacto de confirmación
- Implícito: Stock reservado

### **CANCEL**
- Timestamp exacto de anulación
- Implícito: Stock liberado

---

## 🧪 Probar la Auditoría

### **1. Crear un pedido**
```bash
POST /api/v1/orders
Authorization: Bearer {token}

{
  "CustomerId": 1,
  "Lines": [
    {"ProductId": 1, "Qty": 2, "UnitPrice": 2500}
  ]
}
```

### **2. Verificar en SQL**
```sql
SELECT TOP 1 * 
FROM erp.AuditLog 
WHERE Action = 'CREATE' 
ORDER BY At DESC;
```

### **3. Confirmar el pedido**
```bash
POST /api/v1/orders/1/confirm
Authorization: Bearer {token}
```

### **4. Ver trazabilidad completa**
```sql
SELECT * FROM erp.AuditLog 
WHERE Entity = 'Orders' AND EntityId = 1 
ORDER BY At;
```

---

## 📈 Reportes Sugeridos

### **Reporte Diario de Operaciones**
- Total de pedidos creados
- Total de pedidos confirmados
- Total de pedidos anulados
- Usuarios más activos

### **Reporte de Rendimiento**
- Tiempo promedio entre creación y confirmación
- Pedidos modificados antes de confirmar
- Tasa de anulación

### **Reporte de Auditoría**
- Todas las acciones de un usuario específico
- Todas las acciones en un rango de fechas
- Pedidos con múltiples modificaciones

---

## 🚀 Consultas Avanzadas

Para consultas avanzadas de auditoría, ejecuta el archivo:

**`ConsultasAuditoria.sql`**

Este archivo incluye 10+ consultas predefinidas para:
- Timeline de pedidos
- Actividad por usuario
- Estadísticas diarias
- Top usuarios activos
- Y más...

---

## ✅ Verificación de Implementación

Para verificar que la auditoría funciona correctamente:

1. ✅ Crear un pedido → Verificar registro en `erp.AuditLog` con `Action='CREATE'`
2. ✅ Modificar pedido → Verificar registro con `Action='UPDATE'`
3. ✅ Confirmar pedido → Verificar registro con `Action='CONFIRM'`
4. ✅ Anular pedido → Verificar registro con `Action='CANCEL'`
5. ✅ Verificar que `UserId` corresponde al usuario autenticado
6. ✅ Verificar que `At` tiene timestamp correcto en UTC
7. ✅ Verificar que `Payload` tiene JSON válido

---

## 📚 Referencias

- **Código de implementación**: `Application/Services/OrderServiceV2.cs`
- **Método de auditoría**: `LogAuditAsync()`
- **Tabla**: `erp.AuditLog`
- **Consultas**: `ConsultasAuditoria.sql`

---

**✅ La auditoría está completamente implementada y lista para uso en producción.**
