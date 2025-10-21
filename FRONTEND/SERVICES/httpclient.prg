*==============================================
* HTTPCLIENT.PRG - Versión Simplificada
*==============================================

DEFINE CLASS HttpClient AS Custom
    oConfig = NULL
    oLogger = NULL
    
    PROCEDURE Init
        THIS.oConfig = CREATEOBJECT("AppConfig")
        THIS.oLogger = CREATEOBJECT("Logger")
    ENDPROC
    
    *-- GET Request Simple
    PROCEDURE Get(tcEndpoint, tcToken)
        LOCAL lcUrl, loHttp, lcResponse, lnStatus, loResult
        
        lcUrl = THIS.oConfig.ApiBaseUrl + tcEndpoint
        loResult = NULL
        
        loHttp = CREATEOBJECT("MSXML2.XMLHTTP.6.0")
        loHttp.Open("GET", lcUrl, .F.)
        loHttp.setRequestHeader("Content-Type", "application/json")
        
        IF !EMPTY(tcToken)
            loHttp.setRequestHeader("Authorization", "Bearer " + tcToken)
        ENDIF
        
        loHttp.Send()
        
        lnStatus = loHttp.Status
        lcResponse = loHttp.ResponseText
        
        loResult = THIS.CreateResponse(lnStatus, lcResponse)
        
        RETURN loResult
    ENDPROC
    
    *-- POST Request Simple
    PROCEDURE Post(tcEndpoint, tcBody, tcToken)
        LOCAL lcUrl, loHttp, lcResponse, lnStatus, loResult
        
        lcUrl = THIS.oConfig.ApiBaseUrl + tcEndpoint
        loResult = NULL
        
        loHttp = CREATEOBJECT("MSXML2.XMLHTTP.6.0")
        loHttp.Open("POST", lcUrl, .F.)
        loHttp.setRequestHeader("Content-Type", "application/json")
        
        IF !EMPTY(tcToken)
            loHttp.setRequestHeader("Authorization", "Bearer " + tcToken)
        ENDIF
        
        loHttp.Send(tcBody)
        
        lnStatus = loHttp.Status
        lcResponse = loHttp.ResponseText
        
        loResult = THIS.CreateResponse(lnStatus, lcResponse)
        
        RETURN loResult
    ENDPROC
    
    *-- PUT Request Simple
    PROCEDURE Put(tcEndpoint, tcBody, tcToken)
        LOCAL lcUrl, loHttp, lcResponse, lnStatus, loResult
        
        lcUrl = THIS.oConfig.ApiBaseUrl + tcEndpoint
        loResult = NULL
        
        loHttp = CREATEOBJECT("MSXML2.ServerXMLHTTP.6.0")
        loHttp.Open("PUT", lcUrl, .F.)
        loHttp.setRequestHeader("Content-Type", "application/json")
        
        IF !EMPTY(tcToken)
            loHttp.setRequestHeader("Authorization", "Bearer " + tcToken)
        ENDIF
        
        loHttp.Send(tcBody)
        
        lnStatus = loHttp.Status
        lcResponse = loHttp.ResponseText
        
        loResult = THIS.CreateResponse(lnStatus, lcResponse)
        
        RETURN loResult
    ENDPROC
    
    *-- Crear objeto de respuesta
    PROCEDURE CreateResponse(tnStatus, tcBody)
        LOCAL loResponse
        loResponse = CREATEOBJECT("Empty")
        ADDPROPERTY(loResponse, "Status", tnStatus)
        ADDPROPERTY(loResponse, "Body", tcBody)
        ADDPROPERTY(loResponse, "Success", BETWEEN(tnStatus, 200, 299))
        RETURN loResponse
    ENDPROC
    
    PROCEDURE CreateErrorResponse(tnStatus, tcMessage)
        LOCAL loResponse
        loResponse = CREATEOBJECT("Empty")
        ADDPROPERTY(loResponse, "Status", tnStatus)
        ADDPROPERTY(loResponse, "Body", '{"Message":"' + tcMessage + '"}')
        ADDPROPERTY(loResponse, "Success", .F.)
        RETURN loResponse
    ENDPROC
ENDDEFINE