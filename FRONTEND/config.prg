*==============================================
* CONFIG.PRG - Configuración Global del Sistema
*==============================================

DEFINE CLASS AppConfig AS Custom
    *-- Configuración de la API
    ApiBaseUrl = "https://localhost:7124/api/v1"
    ApiTimeout = 30000  && 30 segundos
    
    *-- Rutas de archivos
    LogPath = "LOGS\"
    StatePath = "STATE\"
    
    *-- Configuración de paginación
    DefaultPageSize = 10
    MaxPageSize = 100
    
    *-- Configuración de reintentos
    MaxRetries = 1
    RetryDelayMs = 1000
    
    *-- Códigos de estado HTTP
    HTTP_OK = 200
    HTTP_CREATED = 201
    HTTP_BAD_REQUEST = 400
    HTTP_UNAUTHORIZED = 401
    HTTP_NOT_FOUND = 404
    HTTP_CONFLICT = 409
    HTTP_SERVER_ERROR = 500
    HTTP_BAD_GATEWAY = 502
    HTTP_SERVICE_UNAVAILABLE = 503
    
    *-- Mensajes de error
    MSG_LOGIN_FAILED = "Usuario o contraseña incorrectos"
    MSG_SESSION_EXPIRED = "Sesión expirada. Inicie sesión nuevamente"
    MSG_NO_STOCK = "Stock insuficiente para confirmar el pedido"
    MSG_NOT_FOUND = "Pedido no encontrado"
    MSG_INVALID_STATE = "El pedido no se puede modificar en su estado actual"
    MSG_SERVER_ERROR = "Error del servidor. Intente nuevamente"
    
    PROCEDURE Init
        IF !DIRECTORY(THIS.LogPath)
            MD (THIS.LogPath)
        ENDIF
        IF !DIRECTORY(THIS.StatePath)
            MD (THIS.StatePath)
        ENDIF
    ENDPROC
ENDDEFINE