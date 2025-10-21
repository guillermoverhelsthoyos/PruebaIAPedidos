# 📦 Sistema ERP - Gestión de Pedidos
## INSTRUMENTO DE EVALUACIÓN – RETO 1

---

## 🎯 Resumen Ejecutivo

Este proyecto implementa un **Sistema Completo de Gestión de Pedidos (ERP)** en SQL Server con:

- ✅ **2 Esquemas**: Seguridad (`sec`) y Lógica de Negocio (`erp`)
- ✅ **7 Tablas**: Relaciones completas con integridad referencial
- ✅ **7 Procedimientos Almacenados**: Para operaciones CRUD completas
- ✅ **Auditoría Completa**: Registro de todas las operaciones críticas
- ✅ **Control de Inventario**: Sistema de reserva automática de stock
- ✅ **Datos de Ejemplo**: 10+ pedidos, 15 productos, 8 clientes

---

## 🚀 Inicio Rápido

### **¿Nuevo en el proyecto?** Sigue estos pasos:

1. **Lee**: `INSTALLATION_GUIDE.md` (5 minutos)
2. **Ejecuta**: `DatabaseSchema.sql` (crea la estructura)
3. **Carga**: `SampleData.sql` (datos de prueba)
4. **Instala**: `StoredProcedures.sql` (funcionalidades)
5. **Explora**: `QueryExamples.sql` (aprende a usar el sistema)

### **¿Necesitas documentación completa?**
- Ver: `README.md`

### **¿Quieres limpiar y empezar de nuevo?**
- Usar: `CleanupScript.sql`

---

## 📋 Índice de Archivos

| # | Archivo | Descripción | Orden de Ejecución |
|---|---------|-------------|-------------------|
| 1 | **`00_START_HERE.md`** | Este archivo - Índice del proyecto | - |
| 2 | **`INSTALLATION_GUIDE.md`** | Guía de instalación paso a paso | **LEER PRIMERO** |
| 3 | **`DatabaseSchema.sql`** | Script de creación de estructura | **1º Ejecutar** |
| 4 | **`SampleData.sql`** | Datos de ejemplo para pruebas | **2º Ejecutar** (opcional) |
| 5 | **`StoredProcedures.sql`** | Procedimientos almacenados | **3º Ejecutar** |
| 6 | **`QueryExamples.sql`** | Ejemplos de uso y consultas | Consulta/Aprendizaje |
| 7 | **`CleanupScript.sql`** | Limpieza y mantenimiento | Cuando sea necesario |
| 8 | **`README.md`** | Documentación completa del sistema | Referencia |

---

## 🗂️ Estructura de la Base de Datos

### **Esquema: `sec` (Seguridad)**
```
Users
├── Id (PK)
├── Username (UNIQUE)
├── PasswordHash
├── Role
├── IsActive
└── CreatedAt
```

### **Esquema: `erp` (Lógica de Negocio)**

```
Customers                Orders                   Products
├── Id (PK)             ├── Id (PK)              ├── Id (PK)
├── Name                ├── Number (UNIQUE)      ├── Sku (UNIQUE)
├── TaxId (UNIQUE)      ├── CustomerId (FK)      ├── Name
├── IsActive            ├── Status               ├── Price
└── CreatedAt           ├── CreatedAt            └── CreatedAt
                        ├── ConfirmedAt                 │
                        └── CanceledAt                  │
                               │                        │
                               │                        │
                               ↓                        ↓
OrderLines              Stocks               AuditLog
├── Id (PK)             ├── ProductId (PK,FK) ├── Id (PK)
├── OrderId (FK)        ├── OnHand            ├── UserId (FK)
├── ProductId (FK)      └── Reserved          ├── Entity
├── Qty                                       ├── EntityId
├── UnitPrice                                 ├── Action
└── LineTotal (CALC)                          ├── At
                                              └── Payload
```

---

## 🔄 Flujo del Sistema

```
1. CREAR PEDIDO
   └─> sp_CreateOrder()
       └─> Status = 0 (Nuevo)
       
2. AGREGAR PRODUCTOS
   └─> sp_AddOrderLine()
       └─> Captura precio actual del producto
       
3. CONFIRMAR PEDIDO
   └─> sp_ConfirmOrder()
       ├─> Validar stock disponible
       ├─> Reservar productos
       └─> Status = 1 (Confirmado)
       
4. ANULAR PEDIDO (si es necesario)
   └─> sp_CancelOrder()
       ├─> Liberar stock reservado
       └─> Status = 2 (Anulado)
```

---

## 📊 Características Principales

### **✨ Gestión de Pedidos**
- Crear pedidos nuevos
- Agregar múltiples líneas de productos
- Confirmar pedidos con validación automática de stock
- Anular pedidos y liberar inventario

### **📦 Control de Inventario**
- Seguimiento de stock disponible (`OnHand`)
- Control de stock reservado por pedidos confirmados (`Reserved`)
- Cálculo automático de stock disponible: `Available = OnHand - Reserved`
- Validación automática antes de confirmar pedidos

### **🔐 Seguridad y Auditoría**
- Gestión de usuarios con roles
- Contraseñas cifradas (VARBINARY)
- Registro completo de operaciones en `AuditLog`
- Trazabilidad de todas las acciones críticas

### **💰 Cálculos Automáticos**
- Total de línea: `LineTotal = Qty × UnitPrice` (campo calculado)
- Total de pedido: Suma de todas las líneas
- Validaciones de integridad con CHECK constraints

---

## 🔧 Procedimientos Almacenados Disponibles

| Procedimiento | Función | Parámetros |
|---------------|---------|------------|
| `sp_CreateOrder` | Crear nuevo pedido | OrderNumber, CustomerId, UserId |
| `sp_AddOrderLine` | Agregar línea al pedido | OrderId, ProductId, Qty, UserId |
| `sp_ConfirmOrder` | Confirmar pedido | OrderId, UserId |
| `sp_CancelOrder` | Anular pedido | OrderId, UserId, Reason |
| `sp_GetOrderDetails` | Consultar detalles de pedido | OrderId |
| `sp_OrdersByStatus` | Reporte de pedidos | Status, DateFrom, DateTo |
| `sp_StockReport` | Reporte de inventario | LowStockThreshold |

---

## 💡 Ejemplos Rápidos

### **Crear un Pedido Completo**

```sql
-- 1. Crear pedido
DECLARE @OrderId INT;
EXEC erp.sp_CreateOrder 
    @OrderNumber = 'ORD-2025-0200',
    @CustomerId = 1,
    @UserId = 1,
    @OrderId = @OrderId OUTPUT;

-- 2. Agregar productos
EXEC erp.sp_AddOrderLine @OrderId = @OrderId, @ProductId = 1, @Qty = 2, @UserId = 1;
EXEC erp.sp_AddOrderLine @OrderId = @OrderId, @ProductId = 4, @Qty = 1, @UserId = 1;

-- 3. Confirmar pedido
EXEC erp.sp_ConfirmOrder @OrderId = @OrderId, @UserId = 5;
```

### **Consultar Pedido**

```sql
-- Ver detalles completos
EXEC erp.sp_GetOrderDetails @OrderId = 1;

-- Ver todos los pedidos nuevos
EXEC erp.sp_OrdersByStatus @Status = 0;
```

### **Reporte de Inventario**

```sql
-- Ver productos con stock bajo (menos de 20 unidades disponibles)
EXEC erp.sp_StockReport @LowStockThreshold = 20;
```

---

## 📈 Datos de Ejemplo Incluidos

Después de ejecutar `SampleData.sql`, tendrás:

| Entidad | Cantidad | Detalles |
|---------|----------|----------|
| **Usuarios** | 5 | Admin, 2 Vendedores, Bodeguero, Supervisor |
| **Clientes** | 8 | Empresas variadas con RUC |
| **Productos** | 15 | Electrónica y oficina |
| **Pedidos** | 10 | Estados: 4 Nuevos, 4 Confirmados, 2 Anulados |
| **Líneas** | 24 | Múltiples productos por pedido |
| **Auditoría** | 10+ | Registro de operaciones |

---

## 🎓 Aprendizaje y Referencia

### **Para Principiantes:**
1. Leer `INSTALLATION_GUIDE.md` (diagrama visual incluido)
2. Ejecutar los scripts en orden
3. Explorar `QueryExamples.sql` para aprender

### **Para Desarrolladores:**
1. Revisar `DatabaseSchema.sql` para estructura
2. Estudiar `StoredProcedures.sql` para lógica de negocio
3. Consultar `README.md` para detalles técnicos

### **Para DBAs:**
1. Revisar índices en `DatabaseSchema.sql`
2. Configurar mantenimiento con `CleanupScript.sql`
3. Monitorear auditoría en `erp.AuditLog`

---

## ⚠️ Notas Importantes

> **🔐 Seguridad**: Los ejemplos usan SHA2_256. En producción, usa bcrypt o PBKDF2.

> **💾 Backups**: Configura backups automáticos antes de usar en producción.

> **📊 Performance**: Índices incluidos. Ajusta según tu caso de uso real.

> **🔍 Auditoría**: Implementa política de retención para `AuditLog`.

---

## 🛠️ Mantenimiento

### **Limpiar Datos (Mantener Estructura)**
```sql
-- Ejecutar CleanupScript.sql (OPCIÓN 1)
-- Elimina datos pero mantiene tablas y procedimientos
```

### **Reset Completo**
```sql
-- Ejecutar CleanupScript.sql (OPCIONES 2, 3, 4)
-- Descomentar secciones según necesidad
-- Elimina tablas, procedimientos y/o esquemas
```

### **Recargar Datos**
```sql
-- 1. Limpiar con CleanupScript.sql
-- 2. Reejecutar SampleData.sql
```

---

## 📞 Soporte

### **¿Tienes dudas?**
1. Consulta `README.md` (documentación completa)
2. Revisa `QueryExamples.sql` (ejemplos prácticos)
3. Lee `INSTALLATION_GUIDE.md` (guía paso a paso)

### **¿Encontraste un problema?**
1. Verifica el orden de ejecución de scripts
2. Revisa mensajes de error en SSMS
3. Valida relaciones y restricciones

---

## ✅ Checklist de Instalación

- [ ] Leí `INSTALLATION_GUIDE.md`
- [ ] Creé/seleccioné la base de datos
- [ ] Ejecuté `DatabaseSchema.sql` ✅
- [ ] Verifiqué que se crearon 2 esquemas y 7 tablas
- [ ] Ejecuté `SampleData.sql` (opcional) ✅
- [ ] Verifiqué que se insertaron datos
- [ ] Ejecuté `StoredProcedures.sql` ✅
- [ ] Verifiqué que se crearon 7 procedimientos
- [ ] Probé ejemplos de `QueryExamples.sql`
- [ ] ¡Sistema listo para usar! 🎉

---

## 🎯 Objetivo del Proyecto

**INSTRUMENTO DE EVALUACIÓN – RETO 1: GESTIÓN DE PEDIDOS**

Este sistema implementa una solución completa de gestión de pedidos con:
- Arquitectura de dos capas (Seguridad + Negocio)
- Integridad referencial completa
- Auditoría y trazabilidad
- Validaciones automáticas
- Procedimientos almacenados para operaciones comunes
- Optimización mediante índices

---

## 🌟 Características Destacadas

1. **Transaccional**: Todas las operaciones son ACID-compliant
2. **Auditable**: Registro completo de operaciones
3. **Validado**: Constraints y checks en todas las tablas
4. **Optimizado**: Índices estratégicos para consultas frecuentes
5. **Documentado**: Comentarios y documentación completa
6. **Probado**: Datos de ejemplo para validación
7. **Mantenible**: Scripts de limpieza y mantenimiento

---

**Versión**: 1.0  
**Fecha**: Octubre 2025  
**Autor**: Sistema ERP - Gestión de Pedidos  

---

## 🚀 ¡Comienza Ahora!

**Próximo paso**: Abre `INSTALLATION_GUIDE.md` y sigue las instrucciones.

**¡Éxito con tu proyecto!** 🎉
