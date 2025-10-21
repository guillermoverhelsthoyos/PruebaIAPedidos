# 📐 Diagrama de Arquitectura - Clean Architecture

## Capas del Sistema

```
┌─────────────────────────────────────────────────────────────────────┐
│                           API LAYER                                 │
│                     (Presentation / Controllers)                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐         │
│  │   Orders      │  │   Products    │  │   Customers   │         │
│  │  Controller   │  │   Controller  │  │   Controller  │         │
│  └───────────────┘  └───────────────┘  └───────────────┘         │
│          │                  │                  │                   │
└──────────┼──────────────────┼──────────────────┼───────────────────┘
           │                  │                  │
           ↓                  ↓                  ↓
┌─────────────────────────────────────────────────────────────────────┐
│                      APPLICATION LAYER                              │
│                 (Business Logic / Use Cases)                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐         │
│  │  IOrderService│  │ IProductService│ │ICustomerService│         │
│  └───────┬───────┘  └───────┬───────┘  └───────┬───────┘         │
│          │                   │                   │                  │
│  ┌───────▼───────┐  ┌───────▼───────┐  ┌───────▼───────┐         │
│  │ OrderService  │  │ProductService │  │CustomerService │         │
│  └───────────────┘  └───────────────┘  └───────────────┘         │
│          │                   │                   │                  │
│          └───────────────────┴───────────────────┘                 │
│                              │                                      │
│                    ┌─────────▼──────────┐                          │
│                    │   IUnitOfWork      │                          │
│                    │   IRepository<T>   │                          │
│                    └────────────────────┘                          │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │                          DTOs                                 │ │
│  │  OrderDto, ProductDto, CustomerDto, CreateOrderDto, etc.     │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                     │
└──────────────────────────────┬──────────────────────────────────────┘
                               │
                               ↓
┌─────────────────────────────────────────────────────────────────────┐
│                     INFRASTRUCTURE LAYER                            │
│                  (Data Access / External Services)                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌────────────────────────────────────────────────────┐           │
│  │              ErpDbContext                          │           │
│  │  (Entity Framework Core - DbContext)               │           │
│  └────────────────────┬───────────────────────────────┘           │
│                       │                                            │
│  ┌────────────────────▼───────────────────────────────┐           │
│  │          Repository<T> : IRepository<T>            │           │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐        │           │
│  │  │ Orders   │  │ Products │  │ Customers│        │           │
│  │  │   Repo   │  │   Repo   │  │   Repo   │        │           │
│  │  └──────────┘  └──────────┘  └──────────┘        │           │
│  └────────────────────────────────────────────────────┘           │
│                                                                     │
│  ┌────────────────────────────────────────────────────┐           │
│  │       UnitOfWork : IUnitOfWork                     │           │
│  │  - BeginTransaction()                              │           │
│  │  - Commit()                                        │           │
│  │  - Rollback()                                      │           │
│  └────────────────────────────────────────────────────┘           │
│                                                                     │
└──────────────────────────────┬──────────────────────────────────────┘
                               │
                               ↓
┌─────────────────────────────────────────────────────────────────────┐
│                        DOMAIN LAYER                                 │
│                    (Business Entities / Core)                       │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐          │
│  │   User   │  │ Customer │  │ Product  │  │  Stock   │          │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘          │
│                                                                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐                        │
│  │  Order   │  │OrderLine │  │AuditLog  │                        │
│  └──────────┘  └──────────┘  └──────────┘                        │
│                                                                     │
│  Enums: OrderStatus (New, Confirmed, Canceled)                    │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
                               │
                               ↓
                    ┌──────────────────────┐
                    │   SQL Server DB      │
                    │  - sec.Users         │
                    │  - erp.Customers     │
                    │  - erp.Products      │
                    │  - erp.Stocks        │
                    │  - erp.Orders        │
                    │  - erp.OrderLines    │
                    │  - erp.AuditLog      │
                    └──────────────────────┘
```

---

## 🔄 Flujo de Datos (Ejemplo: Crear Pedido)

```
1. Cliente HTTP Request
          │
          ↓
   ┌──────────────┐
   │  Controller  │  ← Recibe CreateOrderDto
   └──────┬───────┘
          │ Llama a Service
          ↓
   ┌──────────────┐
   │   Service    │  ← Valida y ejecuta lógica de negocio
   └──────┬───────┘
          │ Usa UnitOfWork
          ↓
   ┌──────────────┐
   │ UnitOfWork   │  ← Maneja transacción
   └──────┬───────┘
          │ Usa Repository
          ↓
   ┌──────────────┐
   │ Repository   │  ← CRUD operations
   └──────┬───────┘
          │ Usa DbContext
          ↓
   ┌──────────────┐
   │  DbContext   │  ← Entity Framework Core
   └──────┬───────┘
          │
          ↓
   ┌──────────────┐
   │  SQL Server  │  ← Base de datos
   └──────────────┘
```

---

## 🎯 Principios SOLID Aplicados

### **S - Single Responsibility Principle**
- Cada clase tiene una única responsabilidad
- `OrderService` solo maneja lógica de pedidos
- `Repository<T>` solo maneja acceso a datos

### **O - Open/Closed Principle**
- Abierto para extensión, cerrado para modificación
- Uso de interfaces permite agregar nuevas implementaciones

### **L - Liskov Substitution Principle**
- Las implementaciones pueden sustituir interfaces
- `Repository<T>` puede sustituir `IRepository<T>`

### **I - Interface Segregation Principle**
- Interfaces específicas por dominio
- `IOrderService`, `IProductService`, `ICustomerService`

### **D - Dependency Inversion Principle**
- Dependencias en abstracciones, no en implementaciones
- Controllers dependen de `IOrderService`, no de `OrderService`

---

## 📦 Dependency Injection (Program.cs)

```csharp
// Infrastructure
builder.Services.AddDbContext<ErpDbContext>(...);
builder.Services.AddScoped<IUnitOfWork, UnitOfWork>();

// Application Services
builder.Services.AddScoped<IOrderService, OrderService>();
builder.Services.AddScoped<IProductService, ProductService>();
builder.Services.AddScoped<ICustomerService, CustomerService>();
```

---

## 🔐 Ventajas de esta Arquitectura

1. **Testabilidad**: Fácil crear tests unitarios con mocks
2. **Mantenibilidad**: Código organizado y fácil de entender
3. **Escalabilidad**: Agregar nuevas features sin afectar existentes
4. **Separación de Concerns**: Cada capa tiene su responsabilidad
5. **Flexibilidad**: Cambiar implementaciones sin afectar otras capas
6. **Independencia de Framework**: Domain no depende de EF o ASP.NET

---

## 🛠️ Tecnologías Utilizadas

- **.NET 8.0**: Framework principal
- **ASP.NET Core Web API**: Capa de presentación
- **Entity Framework Core 8.0**: ORM
- **SQL Server**: Base de datos
- **Swagger/OpenAPI**: Documentación de API
- **Dependency Injection**: Inyección de dependencias nativa

---

## 📝 Patrones de Diseño Implementados

1. **Repository Pattern**: Abstracción del acceso a datos
2. **Unit of Work Pattern**: Gestión de transacciones
3. **Dependency Injection**: Inversión de control
4. **DTO Pattern**: Transferencia de datos entre capas
5. **Service Layer Pattern**: Lógica de negocio centralizada

---

## 🚀 Próximos Pasos

- [ ] Implementar AutoMapper para mapeo de DTOs
- [ ] Agregar FluentValidation para validaciones
- [ ] Implementar JWT Authentication
- [ ] Agregar Unit Tests (xUnit)
- [ ] Implementar CQRS (Command Query Responsibility Segregation)
- [ ] Agregar MediatR para mediación de comandos
- [ ] Implementar Event Sourcing para auditoría avanzada

---

**Arquitectura diseñada siguiendo principios de Clean Architecture de Robert C. Martin**
