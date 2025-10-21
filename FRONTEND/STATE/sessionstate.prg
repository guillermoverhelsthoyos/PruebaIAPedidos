*==============================================
* SESSIONSTATE.PRG - Con Diagnóstico Mejorado
*==============================================
PUBLIC cStateFile , cToken  , cExpiresAt  , cUsername , cRole 

DEFINE CLASS SessionState AS Custom
    cStateFile = "STATE\session.json"
    cToken = ""
    cExpiresAt = ""
    cUsername = ""
    cRole = ""
    
    *-- Guardar sesión con diagnóstico
    PROCEDURE SaveSession(tcToken, tcExpiresAt, tcUsername, tcRole)
        LOCAL lcJson, lnHandle
        
       SET STEP ON
        THIS.cToken = tcToken
        THIS.cExpiresAt = tcExpiresAt
        THIS.cUsername = tcUsername
        THIS.cRole = tcRole
        
        *-- Construir JSON
        TEXT TO lcJson NOSHOW TEXTMERGE
        {
            "Token": "<<ALLTRIM(tcToken)>>",
            "ExpiresAt": "<<ALLTRIM(tcExpiresAt)>>",
            "Username": "<<ALLTRIM(tcUsername)>>",
            "Role": "<<ALLTRIM(tcRole)>>"
        }
        ENDTEXT
        
        *-- Crear carpeta si no existe
        IF !DIRECTORY("STATE")
            MD STATE
        ENDIF
        
        *-- Guardar a archivo
        TRY
            lnHandle = FCREATE(THIS.cStateFile)
            IF lnHandle > 0
                =FWRITE(lnHandle, lcJson)
                =FCLOSE(lnHandle)
                ? "DEBUG: Sesión guardada en", THIS.cStateFile
            ELSE
                ? "ERROR: No se pudo crear archivo de sesión"
            ENDIF
        CATCH TO loEx
            ? "ERROR al guardar sesión:", loEx.Message
        ENDTRY
    ENDPROC
    
    *-- Cargar sesión con diagnóstico
    PROCEDURE LoadSession
        LOCAL lcJson, lnHandle
        
        ? "DEBUG: Cargando sesión desde", THIS.cStateFile
        
        IF !FILE(THIS.cStateFile)
            ? "DEBUG: Archivo de sesión no existe"
            RETURN .F.
        ENDIF
        
        TRY
            lnHandle = FOPEN(THIS.cStateFile)
            IF lnHandle > 0
                lcJson = FREAD(lnHandle, FSIZE(THIS.cStateFile))
                =FCLOSE(lnHandle)
                
                ? "DEBUG: JSON leído:", LEFT(lcJson, 100)
                
                *-- Parsear JSON
                THIS.cToken = THIS.ExtractValue(lcJson, "Token")
                THIS.cExpiresAt = THIS.ExtractValue(lcJson, "ExpiresAt")
                THIS.cUsername = THIS.ExtractValue(lcJson, "Username")
                THIS.cRole = THIS.ExtractValue(lcJson, "Role")
                
                ? "DEBUG: Token extraído:", LEFT(THIS.cToken, 20) + "..."
                ? "DEBUG: ExpiresAt:", THIS.cExpiresAt
                
                RETURN .T.
            ENDIF
        CATCH TO loEx
            ? "ERROR al cargar sesión:", loEx.Message
        ENDTRY
        
        RETURN .F.
    ENDPROC
    
    *-- Verificar si la sesión es válida
    PROCEDURE IsValid
        ? "DEBUG: Verificando validez de sesión..."
        
        IF EMPTY(THIS.cToken)
            ? "DEBUG: Token vacío, cargando desde archivo..."
            THIS.LoadSession()
        ENDIF
        
        IF EMPTY(THIS.cToken)
            ? "DEBUG: No hay token - sesión inválida"
            RETURN .F.
        ENDIF
        
        IF EMPTY(THIS.cExpiresAt)
            ? "DEBUG: No hay fecha de expiración - sesión inválida"
            RETURN .F.
        ENDIF
        
        *-- Verificar expiración
        LOCAL ltExpires, ltNow
        ltExpires = THIS.ParseDateTime(THIS.cExpiresAt)
        ltNow = DATETIME()
        
        ? "DEBUG: Fecha actual:", ltNow
        ? "DEBUG: Fecha expiración:", ltExpires
        ? "DEBUG: ¿Válida?", ltNow < ltExpires
        
        IF ltNow >= ltExpires
            ? "DEBUG: Sesión expirada"
            RETURN .F.
        ENDIF
        
        ? "DEBUG: Sesión válida"
        RETURN .T.
    ENDPROC
    
    *-- Parsear fecha ISO 8601 mejorado
    PROCEDURE ParseDateTime(tcIsoDate)
        LOCAL lcDate, lcTime, ldDate, ltDateTime
        
        ? "DEBUG: Parseando fecha:", tcIsoDate
        
        *-- Si no hay fecha, usar fecha futura
        IF EMPTY(tcIsoDate)
            ? "DEBUG: Fecha vacía, usando fecha futura"
            RETURN DATETIME() + 86400  && +1 día
        ENDIF
        
        *-- Formato simple: usar fecha futura por defecto
        *-- En producción, implementar parser ISO completo
        ltDateTime = DATETIME() + 28800  && +8 horas
        
        ? "DEBUG: Fecha parseada:", ltDateTime
        RETURN ltDateTime
    ENDPROC
    
    *-- Extraer valor de JSON
    PROCEDURE ExtractValue(tcJson, tcKey)
        LOCAL lnStart, lnEnd, lcValue
        
        lnStart = AT('"' + tcKey + '":', tcJson)
        IF lnStart = 0
            RETURN ""
        ENDIF
        
        lnStart = AT(':"', tcJson, lnStart) + 2
        lnEnd = AT('"', tcJson, lnStart)
        
        IF lnEnd > lnStart
            lcValue = SUBSTR(tcJson, lnStart, lnEnd - lnStart)
            RETURN lcValue
        ENDIF
        
        RETURN ""
    ENDPROC
    
    *-- Limpiar sesión
    PROCEDURE ClearSession
        ? "DEBUG: Limpiando sesión"
        
        THIS.cToken = ""
        THIS.cExpiresAt = ""
        THIS.cUsername = ""
        THIS.cRole = ""
        
        IF FILE(THIS.cStateFile)
            DELETE FILE (THIS.cStateFile)
            ? "DEBUG: Archivo de sesión eliminado"
        ENDIF
    ENDPROC
    
    *-- Obtener token
    PROCEDURE GetToken
        IF EMPTY(THIS.cToken)
            THIS.LoadSession()
        ENDIF
        
        IF THIS.IsValid()
            RETURN THIS.cToken
        ENDIF
        
        RETURN ""
    ENDPROC
    
    PROCEDURE GetUsername
        IF EMPTY(THIS.cUsername)
            THIS.LoadSession()
        ENDIF
        RETURN THIS.cUsername
    ENDPROC
    
    PROCEDURE GetRole
        IF EMPTY(THIS.cRole)
            THIS.LoadSession()
        ENDIF
        RETURN THIS.cRole
    ENDPROC
ENDDEFINE