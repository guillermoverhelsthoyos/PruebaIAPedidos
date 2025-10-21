# 🎯 Frontend Visual FoxPro - Sistema ERP

## 📋 Descripción

Cliente de escritorio en Visual FoxPro para el sistema ERP de gestión de pedidos.
Consume la API REST .NET Core con autenticación JWT Bearer.

**Versión:** 1.0.0  
**Fecha:** Octubre 2025  
**Compatible con:** API .NET 8.0

---

## 🚀 Instalación y Configuración

### **Requisitos del Sistema:**
- Visual FoxPro 9.0 SP2 o superior
- Windows 7 o superior
- Conexión de red al servidor API
- Componente WinHttp.WinHttpRequest.5.1

### **Configuración Inicial:**

1. **Copiar archivos** en una carpeta local
2. **Configurar URL de la API** en `Config.prg`:
   ```foxpro
   ApiBaseUrl = "https://localhost:7124/api/v1"


   FRONTEND/
├── Main.prg              # Programa principal de entrada
├── Config.prg            # Configuración global de la aplicación
├── README.md             # Esta documentación
│
├── SERVICES/             # Servicios de comunicación con API
│   ├── HttpClient.prg    # Cliente HTTP con WinHttpRequest
│   ├── AuthService.prg   # Servicio de autenticación JWT
│   ├── OrderService.prg  # Servicio de gestión de pedidos
│   └── CustomerService.prg # Servicio de gestión de clientes
│
├── MODELS/               # Modelos de datos (DTOs)
│   ├── OrderDto.prg      # Modelo de pedido
│   ├── OrderLineDto.prg  # Modelo de línea de pedido
│   └── PagedResult.prg   # Modelo de resultado paginado
│
├── STATE/                # Gestión de estado de sesión
│   ├── SessionState.prg  # Manejo de sesión JWT
│   └── session.json      # Archivo de sesión (generado automáticamente)
│
├── UI/                   # Formularios de interfaz de usuario
│   ├── frmLogin.scx      # Formulario de inicio de sesión
│   ├── frmPedidos.scx    # Formulario principal de pedidos
│   └── frmPedidoEdit.scx # Formulario de edición de pedidos
│
├── UTILS/                # Utilidades y helpers
│   ├── Logger.prg        # Sistema de logging
│   └── Paging.prg        # Control de paginación
│
└── LOGS/                 # Archivos de log
    └── app.log           # Log de aplicación (generado automáticamente)


    