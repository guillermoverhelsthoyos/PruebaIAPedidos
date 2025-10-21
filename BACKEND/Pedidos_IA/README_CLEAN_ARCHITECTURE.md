# 🏗️ Sistema ERP - Clean Architecture

## Arquitectura del Proyecto

Este proyecto implementa **Clean Architecture** con ASP.NET Core 8.0 y Entity Framework Core.

---

## 📁 Estructura del Proyecto

```
Pedidos_IA/
│
├── Domain/                          # Capa de Dominio (Entidades del negocio)
│   └── Entities/
│       ├── User.cs
│       ├── Customer.cs
│       ├── Product.cs
│       ├── Stock.cs
│       ├── Order.cs
│       ├── OrderLine.cs
│       └── AuditLog.cs
│
├── Application/                     # Capa de Aplicación (Lógica de negocio)
│   ├── DTOs/
│   │   ├── Orders/
│   │   │   ├── CreateOrderDto.cs
│   │   │   ├── AddOrderLineDto.cs
│   │   │   ├── OrderDetailsDto.cs
│   │   │   └── ConfirmOrderDto.cs
│   │   ├── Products/
│   │   │   └── ProductDto.cs
│   │   └── Customers/
│   │       └── CustomerDto.cs
│   ├── Interfaces/
│   │   ├── IOrderService.cs
│   │   ├── IProductService.cs
│   │   ├── ICustomerService.cs
│   │   ├── IRepository.cs
│   │   └── IUnitOfWork.cs
│   └── Services/
│       ├── OrderService.cs
│       ├── ProductService.cs
│       └── CustomerService.cs
│
├── Infrastructure/                  # Capa de Infraestructura (Acceso a datos)
│   ├── Data/
│   │   └── ErpDbContext.cs
│   └── Repositories/
│       ├── Repository.cs
│       └── UnitOfWork.cs
│
├── Controllers/                     # Capa de Presentación (API)
│   ├── OrdersController.cs
│   ├── ProductsController.cs
│   └── CustomersController.cs
│
├── Program.cs                       # Configuración de la aplicación
├── appsettings.json                 # Configuración (cadena de conexión)
└── Pedidos_IA.csproj               # Archivo del proyecto
```

---

## 🔄 Flujo de Dependencias

```
API (Controllers)
    ↓
Application (Services)
    ↓
Infrastructure (Repositories)
    ↓
Domain (Entities)
```

**Regla de Dependencia**: Las capas externas dependen de las internas, nunca al revés.

---

## 🚀 Configuración Inicial

### 1. **Instalar Paquetes NuGet**

Los siguientes paquetes ya están incluidos en el `.csproj`:

```xml
<PackageReference Include="Microsoft.EntityFrameworkCore" Version="8.0.0" />
<PackageReference Include="Microsoft.EntityFrameworkCore.SqlServer" Version="8.0.0" />
<PackageReference Include="Microsoft.EntityFrameworkCore.Tools" Version="8.0.0" />
<PackageReference Include="Swashbuckle.AspNetCore" Version="6.4.0" />
```

Ejecuta:
```bash
dotnet restore
```

### 2. **Configurar Cadena de Conexión**

Edita `appsettings.json` y ajusta la cadena de conexión:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=TU_SERVIDOR;Database=ERPDatabase;Trusted_Connection=True;TrustServerCertificate=True"
  }
}
```

### 3. **Crear Base de Datos**

Opción A: **Usar Entity Framework Migrations**

```bash
# Crear la migración inicial
dotnet ef migrations add InitialCreate

# Aplicar la migración
dotnet ef database update
```

Opción B: **Usar el script SQL existente**

Ejecuta el archivo `DatabaseSchema.sql` en SQL Server Management Studio.

### 4. **Ejecutar la Aplicación**

```bash
dotnet run
```

La API estará disponible en:
- **HTTP**: `http://localhost:5000`
- **HTTPS**: `https://localhost:5001`
- **Swagger**: `http://localhost:5000` (raíz del proyecto)

---

## 📊 Endpoints de la API

### **Pedidos (Orders)**

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | `/api/orders` | Crear un nuevo pedido |
| POST | `/api/orders/lines` | Agregar línea al pedido |
| POST | `/api/orders/{id}/confirm` | Confirmar pedido |
| POST | `/api/orders/{id}/cancel` | Anular pedido |
| GET | `/api/orders/{id}` | Obtener detalles del pedido |
| GET | `/api/orders?status={status}` | Obtener pedidos por estado |

### **Productos (Products)**

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/api/products` | Obtener todos los productos |
| GET | `/api/products/{id}` | Obtener producto por ID |
| POST | `/api/products` | Crear nuevo producto |
| GET | `/api/products/low-stock?threshold={n}` | Productos con stock bajo |

### **Clientes (Customers)**

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/api/customers` | Obtener todos los clientes |
| GET | `/api/customers/{id}` | Obtener cliente por ID |
| POST | `/api/customers` | Crear nuevo cliente |

---

## 💡 Ejemplos de Uso

### **Crear un Pedido Completo**

#### 1. Crear Pedido
```http
POST /api/orders
Content-Type: application/json

{
  "OrderNumber": "ORD-2025-0100",
  "CustomerId": 1,
  "UserId": 1
}
```

**Respuesta:**
```json
{
  "OrderId": 1,
  "Message": "Pedido creado exitosamente"
}
```

#### 2. Agregar Productos
```http
POST /api/orders/lines
Content-Type: application/json

{
  "OrderId": 1,
  "ProductId": 1,
  "Qty": 2,
  "UserId": 1
}
```

#### 3. Confirmar Pedido
```http
POST /api/orders/1/confirm
Content-Type: application/json

{
  "OrderId": 1,
  "UserId": 5
}
```

### **Crear Producto**

```http
POST /api/products
Content-Type: application/json

{
  "Sku": "PROD-001",
  "Name": "Laptop HP ProBook",
  "Price": 2500.00,
  "InitialStock": 50
}
```

### **Crear Cliente**

```http
POST /api/customers
Content-Type: application/json

{
  "Name": "Distribuidora Nacional S.A.",
  "TaxId": "20123456789"
}
```

---

## 🛠️ Comandos Útiles

### **Entity Framework Migrations**

```bash
# Agregar nueva migración
dotnet ef migrations add MigrationName

# Aplicar migraciones
dotnet ef database update

# Revertir última migración
dotnet ef database update PreviousMigration

# Eliminar última migración (no aplicada)
dotnet ef migrations remove

# Ver SQL de una migración
dotnet ef migrations script

# Listar migraciones
dotnet ef migrations list
```

### **Compilación y Ejecución**

```bash
# Compilar
dotnet build

# Ejecutar
dotnet run

# Ejecutar en modo watch (recarga automática)
dotnet watch run

# Publicar para producción
dotnet publish -c Release
```

---

## 🧪 Testing con Swagger

1. Ejecuta la aplicación: `dotnet run`
2. Abre el navegador en `http://localhost:5000`
3. Usa Swagger UI para probar los endpoints

---

## 📋 Principios de Clean Architecture Implementados

### **1. Separation of Concerns**
- Cada capa tiene una responsabilidad única
- Domain: Entidades del negocio
- Application: Lógica de aplicación
- Infrastructure: Acceso a datos
- API: Presentación

### **2. Dependency Inversion**
- Las capas dependen de abstracciones (interfaces)
- Uso de Dependency Injection en `Program.cs`

### **3. Single Responsibility**
- Cada clase tiene una única razón para cambiar
- Servicios específicos por dominio

### **4. Repository Pattern**
- Abstracción del acceso a datos
- Implementación genérica de repositorios

### **5. Unit of Work Pattern**
- Gestión de transacciones
- Control de cambios en múltiples repositorios

---

## 🔒 Validaciones Implementadas

### **Pedidos**
- ✅ Cliente debe existir y estar activo
- ✅ Número de pedido único
- ✅ Pedido debe estar en estado "Nuevo" para agregar líneas
- ✅ Stock disponible antes de confirmar
- ✅ Reserva automática de stock al confirmar
- ✅ Liberación de stock al anular

### **Productos**
- ✅ SKU único
- ✅ Precio no negativo
- ✅ Stock inicial al crear producto

### **Clientes**
- ✅ TaxId único

---

## 📝 Logging

El sistema implementa logging automático:
- Errores en operaciones
- Información de Entity Framework
- Logs de ASP.NET Core

Los logs se pueden consultar en la consola o configurar para archivos.

---

## 🚧 Mejoras Futuras

- [ ] Autenticación y Autorización (JWT)
- [ ] Validación con FluentValidation
- [ ] Implementar AutoMapper para DTOs
- [ ] Unit Tests con xUnit
- [ ] Integration Tests
- [ ] Paginación en listados
- [ ] Filtros avanzados
- [ ] SignalR para notificaciones en tiempo real
- [ ] Caché con Redis
- [ ] Health Checks

---

## 📚 Recursos

- [Clean Architecture - Robert C. Martin](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Entity Framework Core Docs](https://docs.microsoft.com/en-us/ef/core/)
- [ASP.NET Core Web API](https://docs.microsoft.com/en-us/aspnet/core/web-api/)

---

## ✅ Checklist de Verificación

- [x] Estructura de carpetas según Clean Architecture
- [x] Domain Layer: 7 entidades
- [x] Application Layer: DTOs, Interfaces, Servicios
- [x] Infrastructure Layer: DbContext, Repositories, UnitOfWork
- [x] API Layer: 3 controladores
- [x] Dependency Injection configurada
- [x] Entity Framework Core configurado
- [x] Swagger documentación
- [x] Manejo de errores
- [x] Validaciones de negocio
- [x] Transacciones (Unit of Work)
- [x] CORS configurado

---

**Versión**: 1.0  
**Framework**: .NET 8.0  
**ORM**: Entity Framework Core 8.0  
**Arquitectura**: Clean Architecture

---

¡Proyecto listo para usar! 🎉
