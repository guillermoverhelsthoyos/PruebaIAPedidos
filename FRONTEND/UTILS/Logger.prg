*==============================================
* LOGGER.PRG - Sistema de Logs
*==============================================

DEFINE CLASS Logger AS Custom
    cLogFile = "LOGS\app.log"
    lEnabled = .T.
    
    *-- Registrar request HTTP
    PROCEDURE LogRequest(tcMethod, tcUrl, tcPayload, tnStatus, tcResponse)
        LOCAL lcEntry, lcTimestamp, lcPayloadShort, lcResponseShort
        
        IF !THIS.lEnabled
            RETURN
        ENDIF
        
        lcTimestamp = TTOC(DATETIME(), 1)
        
        *-- Truncar payload para no llenar el log
        lcPayloadShort = IIF(LEN(tcPayload) > 200, ;
                            LEFT(tcPayload, 200) + "...", ;
                            tcPayload)
        
        lcResponseShort = IIF(LEN(tcResponse) > 500, ;
                             LEFT(tcResponse, 500) + "...", ;
                             tcResponse)
        
        TEXT TO lcEntry NOSHOW TEXTMERGE
        [<<lcTimestamp>>] <<tcMethod>> <<tcUrl>>
        Payload: <<lcPayloadShort>>
        Status: <<TRANSFORM(tnStatus)>>
        Response: <<lcResponseShort>>
        ----------------------------------------
        ENDTEXT
        
        THIS.WriteLog(lcEntry)
    ENDPROC
    
    *-- Registrar error
    PROCEDURE LogError(tcMethod, tcUrl, tcError)
        LOCAL lcEntry, lcTimestamp
        
        IF !THIS.lEnabled
            RETURN
        ENDIF
        
        lcTimestamp = TTOC(DATETIME(), 1)
        
        TEXT TO lcEntry NOSHOW TEXTMERGE
        [<<lcTimestamp>>] ERROR: <<tcMethod>> <<tcUrl>>
        Message: <<tcError>>
        ----------------------------------------
        ENDTEXT
        
        THIS.WriteLog(lcEntry)
    ENDPROC
    
    *-- Registrar información general
    PROCEDURE LogInfo(tcMessage)
        LOCAL lcEntry, lcTimestamp
        
        IF !THIS.lEnabled
            RETURN
        ENDIF
        
        lcTimestamp = TTOC(DATETIME(), 1)
        lcEntry = "[" + lcTimestamp + "] INFO: " + tcMessage + CHR(13) + CHR(10)
        
        THIS.WriteLog(lcEntry)
    ENDPROC
    
    *-- Escribir al archivo de log
    PROCEDURE WriteLog(tcEntry)
        LOCAL lnHandle
        
        TRY
            *-- Crear carpeta si no existe
            IF !DIRECTORY("LOGS")
                MD LOGS
            ENDIF
            
            *-- Abrir o crear archivo
            IF FILE(THIS.cLogFile)
                lnHandle = FOPEN(THIS.cLogFile, 2)  && Read/Write
                IF lnHandle > 0
                    =FSEEK(lnHandle, 0, 2)  && Ir al final
                ENDIF
            ELSE
                lnHandle = FCREATE(THIS.cLogFile)
            ENDIF
            
            IF lnHandle > 0
                =FWRITE(lnHandle, tcEntry)
                =FCLOSE(lnHandle)
            ENDIF
            
        CATCH TO loEx
            *-- Silencioso si falla el log
        ENDTRY
    ENDPROC
    
    *-- Limpiar log antiguo
    PROCEDURE ClearLog
        IF FILE(THIS.cLogFile)
            DELETE FILE (THIS.cLogFile)
        ENDIF
    ENDPROC
ENDDEFINE