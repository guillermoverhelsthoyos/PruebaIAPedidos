# 🚀 Guía de Inicio Rápido

## Pasos para ejecutar el proyecto

### **1. Restaurar paquetes NuGet**

```bash
dotnet restore
```

### **2. Configurar la cadena de conexión**

Edita `appsettings.json` y actualiza la cadena de conexión según tu servidor SQL Server:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=NOMBRE_DE_TU_SERVIDOR;Database=ERPDatabase;Trusted_Connection=True;TrustServerCertificate=True"
  }
}
```

### **3. Crear la base de datos**

**Opción A: Usando Entity Framework Migrations (Recomendado)**

```bash
# Instalar herramientas de EF (si no las tienes)
dotnet tool install --global dotnet-ef

# Crear migración inicial
dotnet ef migrations add InitialCreate

# Aplicar migración (crea la BD)
dotnet ef database update
```

**Opción B: Usando el script SQL existente**

Ejecuta el archivo `../DatabaseSchema.sql` en SQL Server Management Studio.

### **4. Cargar datos de ejemplo (Opcional)**

Ejecuta el archivo `../SampleData.sql` en SQL Server Management Studio para cargar datos de prueba.

### **5. Ejecutar el proyecto**

```bash
dotnet run
```

O con recarga automática:

```bash
dotnet watch run
```

### **6. Probar la API**

Abre tu navegador en: **`http://localhost:5000`**

Verás la interfaz de **Swagger UI** donde puedes probar todos los endpoints.

---

## 📋 Endpoints Disponibles

### **Pedidos**
- `POST /api/orders` - Crear pedido
- `POST /api/orders/lines` - Agregar línea
- `POST /api/orders/{id}/confirm` - Confirmar pedido
- `POST /api/orders/{id}/cancel` - Anular pedido
- `GET /api/orders/{id}` - Obtener detalles
- `GET /api/orders` - Listar pedidos

### **Productos**
- `GET /api/products` - Listar productos
- `GET /api/products/{id}` - Obtener producto
- `POST /api/products` - Crear producto
- `GET /api/products/low-stock` - Productos con stock bajo

### **Clientes**
- `GET /api/customers` - Listar clientes
- `GET /api/customers/{id}` - Obtener cliente
- `POST /api/customers` - Crear cliente

---

## 💡 Ejemplo Completo: Crear un Pedido

### **1. Crear Cliente**

```http
POST http://localhost:5000/api/customers
Content-Type: application/json

{
  "Name": "Distribuidora Nacional S.A.",
  "TaxId": "20123456789"
}
```

### **2. Crear Producto**

```http
POST http://localhost:5000/api/products
Content-Type: application/json

{
  "Sku": "PROD-001",
  "Name": "Laptop HP ProBook",
  "Price": 2500.00,
  "InitialStock": 50
}
```

### **3. Crear Pedido**

```http
POST http://localhost:5000/api/orders
Content-Type: application/json

{
  "OrderNumber": "ORD-2025-0001",
  "CustomerId": 1,
  "UserId": 1
}
```

Respuesta:
```json
{
  "OrderId": 1,
  "Message": "Pedido creado exitosamente"
}
```

### **4. Agregar Productos al Pedido**

```http
POST http://localhost:5000/api/orders/lines
Content-Type: application/json

{
  "OrderId": 1,
  "ProductId": 1,
  "Qty": 2,
  "UserId": 1
}
```

### **5. Confirmar Pedido**

```http
POST http://localhost:5000/api/orders/1/confirm
Content-Type: application/json

{
  "OrderId": 1,
  "UserId": 1
}
```

### **6. Ver Detalles del Pedido**

```http
GET http://localhost:5000/api/orders/1
```

---

## 🛠️ Comandos Útiles

```bash
# Compilar el proyecto
dotnet build

# Ejecutar
dotnet run

# Ejecutar con recarga automática
dotnet watch run

# Limpiar build
dotnet clean

# Crear nueva migración
dotnet ef migrations add NombreMigracion

# Aplicar migraciones
dotnet ef database update

# Revertir migración
dotnet ef database update MigracionAnterior

# Ver SQL de migración
dotnet ef migrations script

# Eliminar última migración (no aplicada)
dotnet ef migrations remove
```

---

## 📁 Estructura del Proyecto

```
Pedidos_IA/
├── Domain/              # Entidades del negocio
├── Application/         # Lógica de aplicación
│   ├── DTOs/           # Objetos de transferencia
│   ├── Interfaces/     # Contratos de servicios
│   └── Services/       # Implementación de lógica
├── Infrastructure/      # Acceso a datos
│   ├── Data/           # DbContext
│   └── Repositories/   # Repositorios
└── Controllers/         # Endpoints API
```

---

## ⚠️ Problemas Comunes

### **Error de conexión a SQL Server**

```
Verifica que SQL Server esté ejecutándose:
- Abre SQL Server Management Studio
- Verifica el nombre del servidor
- Actualiza la cadena de conexión en appsettings.json
```

### **Error en migraciones**

```bash
# Si hay problemas, elimina la carpeta Migrations y vuelve a crear
Remove-Item -Recurse -Force Migrations
dotnet ef migrations add InitialCreate
dotnet ef database update
```

### **Puerto ya en uso**

```bash
# Cambia el puerto en Properties/launchSettings.json
# o especifica uno diferente:
dotnet run --urls "http://localhost:5001"
```

---

## 📚 Documentación

- **README_CLEAN_ARCHITECTURE.md** - Documentación completa de la arquitectura
- **ARCHITECTURE_DIAGRAM.md** - Diagrama visual de la arquitectura
- **Swagger UI** - Documentación interactiva en http://localhost:5000

---

## ✅ Checklist de Verificación

- [ ] SQL Server instalado y ejecutándose
- [ ] .NET 8.0 SDK instalado
- [ ] Paquetes NuGet restaurados (`dotnet restore`)
- [ ] Cadena de conexión configurada en `appsettings.json`
- [ ] Base de datos creada (migrations o script SQL)
- [ ] Datos de ejemplo cargados (opcional)
- [ ] Proyecto compilado sin errores (`dotnet build`)
- [ ] Aplicación ejecutándose (`dotnet run`)
- [ ] Swagger UI accesible en navegador

---

## 🎉 ¡Listo!

Tu API REST con Clean Architecture está funcionando.

Prueba los endpoints en Swagger o usa herramientas como:
- **Swagger UI** (incluido en el proyecto)
- **Postman**
- **Thunder Client** (extensión de VS Code)
- **curl**

---

**¡Feliz codificación!** 🚀
