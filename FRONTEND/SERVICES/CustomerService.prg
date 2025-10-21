*==============================================
* CUSTOMERSERVICE.PRG - Servicio de Clientes
*==============================================

SET PROCEDURE TO "SERVICES\HttpClient.prg" ADDITIVE
SET PROCEDURE TO "STATE\SessionState.prg" ADDITIVE

DEFINE CLASS CustomerService AS Custom
    oHttp = NULL
    oSession = NULL
    
    PROCEDURE Init
        THIS.oHttp = CREATEOBJECT("HttpClient")
        THIS.oSession = CREATEOBJECT("SessionState")
    ENDPROC
    
    *-- Obtener clientes activos
    PROCEDURE GetActiveCustomers
        LOCAL lcEndpoint, lcToken, loResponse
        
        lcEndpoint = "/customers?active=true"
        lcToken = THIS.oSession.GetToken()
        
        IF EMPTY(lcToken)
            RETURN THIS.CreateErrorResult(401, "No autenticado")
        ENDIF
        
        loResponse = THIS.oHttp.Get(lcEndpoint, lcToken)
        
        IF !loResponse.Success
            RETURN THIS.CreateErrorResult(loResponse.Status, "Error al obtener clientes")
        ENDIF
        
        RETURN THIS.ParseCustomers(loResponse.Body)
    ENDPROC
    
    *-- Parsear lista de clientes
    PROCEDURE ParseCustomers(tcJson)
        LOCAL loResult
        *-- Parser simple
        loResult = CREATEOBJECT("Empty")
        ADDPROPERTY(loResult, "Success", .T.)
        ADDPROPERTY(loResult, "Data", tcJson)
        RETURN loResult
    ENDPROC
    
    PROCEDURE CreateErrorResult(tnStatus, tcMessage)
        LOCAL loResult
        loResult = CREATEOBJECT("Empty")
        ADDPROPERTY(loResult, "Success", .F.)
        ADDPROPERTY(loResult, "Message", tcMessage)
        RETURN loResult
    ENDPROC
ENDDEFINE