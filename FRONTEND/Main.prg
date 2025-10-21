*==============================================
* MAIN.PRG - Programa Principal
*==============================================
* Punto de entrada de la aplicación

CLEAR
SET TALK OFF
SET SAFETY OFF
SET CENTURY ON
SET DATE TO DMY
SET HOURS TO 24

SET DEFAULT TO "c:\ofimatica\ia fase 2 prueba 1\frontend"

*-- Establecer rutas
SET DEFAULT TO (SYS(5) + SYS(2003))
SET PATH TO SERVICES, MODELS, STATE, UTILS, UI

*-- Cargar procedimientos
SET PROCEDURE TO Config.prg ADDITIVE
SET PROCEDURE TO SERVICES\HttpClient.prg ADDITIVE
SET PROCEDURE TO SERVICES\AuthService.prg ADDITIVE
SET PROCEDURE TO SERVICES\OrderService.prg ADDITIVE
SET PROCEDURE TO SERVICES\CustomerService.prg ADDITIVE
SET PROCEDURE TO STATE\SessionState.prg ADDITIVE
SET PROCEDURE TO UTILS\Logger.prg ADDITIVE
SET PROCEDURE TO UTILS\Paging.prg ADDITIVE
SET PROCEDURE TO MODELS\OrderDto.prg ADDITIVE
SET PROCEDURE TO MODELS\OrderLineDto.prg ADDITIVE
SET PROCEDURE TO MODELS\PagedResult.prg ADDITIVE

*-- Inicializar configuración
PUBLIC goConfig
goConfig = CREATEOBJECT("AppConfig")

*-- Verificar sesión existente
PUBLIC goSession
goSession = CREATEOBJECT("SessionState")

IF goSession.IsValid()
    *-- Ya hay sesión válida, ir directo a pedidos
    DO FORM UI\frmPedidos
ELSE
    *-- Mostrar login
    DO FORM UI\frmLogin
ENDIF

READ EVENTS

*-- Cleanup
CLEAR ALL
CLEAR MEMORY
QUIT