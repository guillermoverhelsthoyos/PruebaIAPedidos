# 📘 Guía de Integración Visual FoxPro - API REST Pedidos

## 🎯 Descripción General

Esta API REST está **optimizada para clientes Visual FoxPro** con:
- ✅ **JWT Authentication** con tokens de larga duración (8 horas)
- ✅ **Headers case-insensitive** (tolera "authorization" o "Authorization")
- ✅ **Respuestas JSON simples y consistentes**
- ✅ **Paginación con header X-Total-Count**
- ✅ **Timeouts configurables**
- ✅ **Manejo de errores con ProblemDetails**

---

## 🔐 Autenticación

### **Endpoint de Login**

```
POST /api/v1/auth/login
Content-Type: application/json

{
  "Username": "admin",
  "Password": "Admin123!"
}
```

### **Respuesta Exitosa (200 OK)**

```json
{
  "Success": true,
  "Data": {
    "Token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "ExpiresAt": "2025-10-21T17:30:00Z",
    "Username": "admin",
    "Role": "Administrador"
  },
  "Message": "Login exitoso"
}
```

### **Respuesta Error (401 Unauthorized)**

```json
{
  "type": "https://tools.ietf.org.html/rfc7235#section-3.1",
  "title": "Unauthorized",
  "status": 401,
  "detail": "Usuario o contraseña inválidos",
  "instance": "/api/v1/auth/login",
  "traceId": "0HN7..."
}
```

---

## 📦 Endpoints Disponibles

### **1. Listar Pedidos (con paginación)**

```
GET /api/v1/orders?status=0&page=1&pageSize=10
Authorization: Bearer {token}
```

**Parámetros de consulta:**
- `status` (opcional): 0=Nuevo, 1=Confirmado, 2=Anulado
- `from` (opcional): Fecha desde (ISO 8601)
- `to` (opcional): Fecha hasta (ISO 8601)
- `page` (opcional): Número de página (default: 1)
- `pageSize` (opcional): Tamaño de página (default: 10)

**Respuesta:**

```json
{
  "Success": true,
  "Data": {
    "Items": [
      {
        "Id": 1,
        "Number": "ORD-20251021-0001",
        "CustomerId": 1,
        "CustomerName": "Distribuidora Nacional S.A.",
        "Status": "Nuevo",
        "StatusCode": 0,
        "TotalAmount": 5700.00,
        "CreatedAt": "2025-10-21T14:30:00Z",
        "Lines": [
          {
            "Id": 1,
            "ProductId": 1,
            "ProductSku": "PROD-001",
            "ProductName": "Laptop HP ProBook",
            "Qty": 2,
            "UnitPrice": 2500.00,
            "LineTotal": 5000.00
          }
        ]
      }
    ],
    "Page": 1,
    "PageSize": 10,
    "Total": 45,
    "TotalPages": 5
  }
}
```

**Headers de respuesta:**
- `X-Total-Count: 45`

---

### **2. Obtener Pedido por ID**

```
GET /api/v1/orders/1
Authorization: Bearer {token}
```

---

### **3. Crear Pedido**

```
POST /api/v1/orders
Authorization: Bearer {token}
Content-Type: application/json

{
  "CustomerId": 1,
  "Lines": [
    {
      "ProductId": 1,
      "Qty": 2,
      "UnitPrice": 2500.00
    },
    {
      "ProductId": 4,
      "Qty": 1,
      "UnitPrice": 350.00
    }
  ]
}
```

**Respuesta (201 Created):**

```json
{
  "Success": true,
  "Data": {
    "Id": 15,
    "Number": "ORD-20251021-0015",
    "Status": "Nuevo",
    "StatusCode": 0,
    "TotalAmount": 5350.00,
    ...
  },
  "Message": "Pedido creado exitosamente"
}
```

---

### **4. Actualizar Pedido (solo si está en estado Nuevo)**

```
PUT /api/v1/orders/15
Authorization: Bearer {token}
Content-Type: application/json

{
  "CustomerId": 1,
  "Lines": [
    {
      "ProductId": 1,
      "Qty": 3,
      "UnitPrice": 2500.00
    }
  ]
}
```

---

### **5. Confirmar Pedido (reserva stock)**

```
POST /api/v1/orders/15/confirm
Authorization: Bearer {token}
```

**Respuesta exitosa:**

```json
{
  "Success": true,
  "Data": {
    "Id": 15,
    "Status": "Confirmado",
    "StatusCode": 1,
    "ConfirmedAt": "2025-10-21T15:00:00Z",
    ...
  },
  "Message": "Pedido confirmado exitosamente"
}
```

**Respuesta con stock insuficiente (409 Conflict):**

```json
{
  "type": "https://httpstatuses.com/409",
  "title": "Stock insuficiente",
  "status": 409,
  "detail": "Stock insuficiente para Laptop HP ProBook. Disponible: 5, Requerido: 10",
  "instance": "/api/v1/orders/15/confirm",
  "traceId": "0HN7..."
}
```

---

### **6. Anular Pedido (libera stock)**

```
POST /api/v1/orders/15/cancel
Authorization: Bearer {token}
```

---

### **7. Listar Clientes**

```
GET /api/v1/customers?active=true
Authorization: Bearer {token}
```

---

## 💻 Código de Ejemplo en Visual FoxPro

### **Clase Helper para consumir la API**

```foxpro
*-- Clase: ApiClient.prg
*-- Propósito: Cliente HTTP para consumir API REST

DEFINE CLASS ApiClient AS Custom
    BaseUrl = "http://localhost:5000/api/v1"
    Token = ""
    Timeout = 30000  && 30 segundos
    
    FUNCTION Init()
        * Crear objeto HTTP
        THIS.oHTTP = CREATEOBJECT("MSXML2.ServerXMLHTTP.6.0")
    ENDFUNC
    
    *-- Login y obtener token
    FUNCTION Login(cUsername, cPassword)
        LOCAL cUrl, cBody, cResponse, oJson
        
        cUrl = THIS.BaseUrl + "/auth/login"
        cBody = '{"Username":"' + ALLTRIM(cUsername) + '",' + ;
                '"Password":"' + ALLTRIM(cPassword) + '"}'
        
        cResponse = THIS.Post(cUrl, cBody, .F.)
        
        IF !EMPTY(cResponse)
            oJson = THIS.ParseJSON(cResponse)
            IF oJson.Success
                THIS.Token = oJson.Data.Token
                RETURN .T.
            ENDIF
        ENDIF
        
        RETURN .F.
    ENDFUNC
    
    *-- GET Request
    FUNCTION Get(cEndpoint)
        LOCAL cUrl, cResponse
        
        cUrl = THIS.BaseUrl + cEndpoint
        
        TRY
            THIS.oHTTP.Open("GET", cUrl, .F.)
            THIS.oHTTP.setRequestHeader("Content-Type", "application/json")
            
            IF !EMPTY(THIS.Token)
                THIS.oHTTP.setRequestHeader("Authorization", "Bearer " + THIS.Token)
            ENDIF
            
            THIS.oHTTP.setTimeouts(THIS.Timeout, THIS.Timeout, THIS.Timeout, THIS.Timeout)
            THIS.oHTTP.Send()
            
            cResponse = THIS.oHTTP.responseText
            RETURN cResponse
            
        CATCH TO oEx
            MESSAGEBOX("Error en GET: " + oEx.Message, 16, "Error HTTP")
            RETURN ""
        ENDTRY
    ENDFUNC
    
    *-- POST Request
    FUNCTION Post(cEndpoint, cBody, lUseAuth)
        LOCAL cUrl, cResponse
        
        IF PCOUNT() < 3
            lUseAuth = .T.
        ENDIF
        
        cUrl = IIF("http" $ cEndpoint, cEndpoint, THIS.BaseUrl + cEndpoint)
        
        TRY
            THIS.oHTTP.Open("POST", cUrl, .F.)
            THIS.oHTTP.setRequestHeader("Content-Type", "application/json")
            
            IF lUseAuth AND !EMPTY(THIS.Token)
                THIS.oHTTP.setRequestHeader("Authorization", "Bearer " + THIS.Token)
            ENDIF
            
            THIS.oHTTP.setTimeouts(THIS.Timeout, THIS.Timeout, THIS.Timeout, THIS.Timeout)
            THIS.oHTTP.Send(cBody)
            
            cResponse = THIS.oHTTP.responseText
            RETURN cResponse
            
        CATCH TO oEx
            MESSAGEBOX("Error en POST: " + oEx.Message, 16, "Error HTTP")
            RETURN ""
        ENDTRY
    ENDFUNC
    
    *-- PUT Request
    FUNCTION Put(cEndpoint, cBody)
        LOCAL cUrl, cResponse
        
        cUrl = THIS.BaseUrl + cEndpoint
        
        TRY
            THIS.oHTTP.Open("PUT", cUrl, .F.)
            THIS.oHTTP.setRequestHeader("Content-Type", "application/json")
            THIS.oHTTP.setRequestHeader("Authorization", "Bearer " + THIS.Token)
            THIS.oHTTP.setTimeouts(THIS.Timeout, THIS.Timeout, THIS.Timeout, THIS.Timeout)
            THIS.oHTTP.Send(cBody)
            
            cResponse = THIS.oHTTP.responseText
            RETURN cResponse
            
        CATCH TO oEx
            MESSAGEBOX("Error en PUT: " + oEx.Message, 16, "Error HTTP")
            RETURN ""
        ENDTRY
    ENDFUNC
    
    *-- Parser JSON simple (requiere VFPJSON o similar)
    FUNCTION ParseJSON(cJson)
        * Implementar con librería VFPJSON o NFJSON
        * Ejemplo con NFJSON:
        * RETURN nfJsonRead(cJson)
        
        * Por ahora, retornar objeto vacío
        RETURN CREATEOBJECT("Empty")
    ENDFUNC
    
ENDDEFINE
```

### **Ejemplo de Uso**

```foxpro
*-- Ejemplo de uso de la API

LOCAL oApi, lSuccess, cResponse, oResult

*-- Crear instancia del cliente
oApi = CREATEOBJECT("ApiClient")
oApi.BaseUrl = "http://localhost:5000/api/v1"

*-- 1. LOGIN
lSuccess = oApi.Login("admin", "Admin123!")

IF !lSuccess
    MESSAGEBOX("Error al autenticar", 16, "Error")
    RETURN
ENDIF

MESSAGEBOX("Autenticación exitosa. Token: " + LEFT(oApi.Token, 50) + "...", 64, "OK")

*-- 2. LISTAR CLIENTES ACTIVOS
cResponse = oApi.Get("/customers?active=true")
? "Clientes:"
? cResponse

*-- 3. LISTAR PEDIDOS (página 1)
cResponse = oApi.Get("/orders?page=1&pageSize=10")
? "Pedidos:"
? cResponse

*-- 4. CREAR PEDIDO
cBody = '{' + ;
    '"CustomerId": 1,' + ;
    '"Lines": [' + ;
        '{"ProductId": 1, "Qty": 2, "UnitPrice": 2500.00},' + ;
        '{"ProductId": 4, "Qty": 1, "UnitPrice": 350.00}' + ;
    ']' + ;
'}'

cResponse = oApi.Post("/orders", cBody)
? "Nuevo pedido:"
? cResponse

*-- 5. CONFIRMAR PEDIDO (ejemplo con ID 1)
cResponse = oApi.Post("/orders/1/confirm", "")
? "Confirmación:"
? cResponse

*-- 6. ANULAR PEDIDO (ejemplo con ID 2)
cResponse = oApi.Post("/orders/2/cancel", "")
? "Anulación:"
? cResponse
```

---

## ⚠️ Códigos de Error

| Código | Descripción | Cuándo ocurre |
|--------|-------------|---------------|
| **200** | OK | Operación exitosa |
| **201** | Created | Recurso creado exitosamente |
| **400** | Bad Request | Datos de entrada inválidos |
| **401** | Unauthorized | Token inválido o ausente |
| **404** | Not Found | Recurso no encontrado |
| **409** | Conflict | Conflicto de stock, estado o concurrencia |
| **500** | Internal Server Error | Error del servidor |

---

## 🔍 Validaciones

### **Al crear pedido:**
- ✅ Cliente debe existir y estar activo
- ✅ Debe tener al menos 1 línea
- ✅ Qty > 0
- ✅ UnitPrice >= 0
- ✅ Productos deben existir

### **Al confirmar pedido:**
- ✅ Pedido debe estar en estado "Nuevo"
- ✅ Debe haber stock suficiente
- ✅ OnHand - Reserved >= Qty
- ✅ Si falla, retorna 409 con detalle

### **Al anular pedido:**
- ✅ Pedido debe estar en estado "Confirmado"
- ✅ Libera exactamente lo reservado

---

## 🔄 Idempotencia

Las operaciones `confirm` y `cancel` son **idempotentes**:

```
POST /api/v1/orders/1/confirm  → 200 OK (confirmado)
POST /api/v1/orders/1/confirm  → 200 OK (ya estaba confirmado, sin error)
POST /api/v1/orders/1/confirm  → 200 OK (sin efectos duplicados)
```

---

## 📊 Paginación

```
GET /api/v1/orders?page=2&pageSize=20
```

**Respuesta incluye:**
- `Items`: Array de pedidos
- `Page`: Página actual
- `PageSize`: Tamaño de página
- `Total`: Total de registros
- `TotalPages`: Total de páginas

**Header:**
- `X-Total-Count: 150`

---

## 🛡️ Seguridad

- **JWT Token**: Válido por 8 horas
- **HTTPS**: Recomendado en producción
- **CORS**: Habilitado para cualquier origen
- **Headers case-insensitive**: Compatible con VFP

---

## 📝 Notas para Visual FoxPro

1. **Usar MSXML2.ServerXMLHTTP.6.0** para requests HTTP
2. **Guardar el token** después del login
3. **Incluir token en todas las peticiones** (excepto /auth/login)
4. **Manejar timeouts** (30 segundos recomendado)
5. **Parsear JSON** con VFPJSON o NFSON
6. **Manejar códigos HTTP** 200, 401, 404, 409, 500

---

## 🚀 Ejemplo Completo de Flujo

```foxpro
*-- Flujo completo: Crear y confirmar pedido

LOCAL oApi, cResponse

oApi = CREATEOBJECT("ApiClient")

*-- 1. Login
IF !oApi.Login("admin", "Admin123!")
    RETURN .F.
ENDIF

*-- 2. Crear pedido
cBody = '{"CustomerId":1,"Lines":[{"ProductId":1,"Qty":2,"UnitPrice":2500}]}'
cResponse = oApi.Post("/orders", cBody)

*-- Parsear respuesta para obtener ID
* oResult = nfJsonRead(cResponse)
* nOrderId = oResult.Data.Id

*-- 3. Confirmar pedido
cResponse = oApi.Post("/orders/" + TRANSFORM(nOrderId) + "/confirm", "")

? "Pedido confirmado:", cResponse
```

---

**¡API lista para integrarse con Visual FoxPro!** 🎉
