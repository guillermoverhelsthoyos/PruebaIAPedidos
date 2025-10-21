*==============================================
* AUTHSERVICE.PRG - Versión Directa
*==============================================

SET PROCEDURE TO "SERVICES\HttpClient.prg" ADDITIVE
SET PROCEDURE TO "STATE\SessionState.prg" ADDITIVE

DEFINE CLASS AuthService AS Custom
    oHttp = NULL
    oSession = NULL
    
    PROCEDURE Init
        THIS.oHttp = CREATEOBJECT("HttpClient")
        THIS.oSession = CREATEOBJECT("SessionState")
    ENDPROC
    
    PROCEDURE Login(tcUsername, tcPassword)
        LOCAL lcBody, loResponse, loResult
        
        TEXT TO lcBody NOSHOW TEXTMERGE
        {
            "Username": "<<ALLTRIM(tcUsername)>>",
            "Password": "<<ALLTRIM(tcPassword)>>"
        }
        ENDTEXT
        
        loResponse = THIS.oHttp.Post("/auth/login", lcBody, "")
        
        IF !loResponse.Success
            loResult = CREATEOBJECT("Empty")
            ADDPROPERTY(loResult, "Success", .F.)
            ADDPROPERTY(loResult, "Message", "Error de conexión")
            RETURN loResult
        ENDIF
        
        RETURN THIS.ParseLoginResponse(loResponse.Body)
    ENDPROC
    
    PROCEDURE ParseLoginResponse(tcJson)
        LOCAL loResult, lcToken, lcUsername, lcRole, lcExpiresAt
        
        loResult = CREATEOBJECT("Empty")
        
        IF '"Success": true' $ tcJson OR '"Success":true' $ tcJson
            
            *-- Extraer directamente
            lcToken = THIS.ExtractDirect(tcJson, "Token")
            lcUsername = THIS.ExtractDirect(tcJson, "Username")
            lcRole = THIS.ExtractDirect(tcJson, "Role")
            lcExpiresAt = THIS.ExtractDirect(tcJson, "ExpiresAt")
            
            IF !EMPTY(lcToken)
                ADDPROPERTY(loResult, "Success", .T.)
                ADDPROPERTY(loResult, "Token", lcToken)
                ADDPROPERTY(loResult, "Username", lcUsername)
                ADDPROPERTY(loResult, "Role", lcRole)
                ADDPROPERTY(loResult, "ExpiresAt", lcExpiresAt)
                ADDPROPERTY(loResult, "Message", "Login exitoso")
                
                THIS.oSession.SaveSession(lcToken, lcExpiresAt, lcUsername, lcRole)
            ELSE
                ADDPROPERTY(loResult, "Success", .F.)
                ADDPROPERTY(loResult, "Message", "No se pudo extraer el token")
            ENDIF
            
        ELSE
            ADDPROPERTY(loResult, "Success", .F.)
            ADDPROPERTY(loResult, "Message", "Credenciales incorrectas")
        ENDIF
        
        RETURN loResult
    ENDPROC
    
    *-- Extractor directo
    PROCEDURE ExtractDirect(tcJson, tcKey)
        LOCAL lnStart, lnEnd, lcPattern
        lcPattern = tcKey + '":"'  && "Token":"
        lnStart = AT(tcKey , tcJson)
        
        mDosToken = SUBSTR(tcJson,lnStart+ LEN(lcPattern))
        mAtDosToken  = AT('"',mDosToken  )
        
        mToken =  SUBSTR(mDosToken,1, mAtDosToken  -1)
        
     ***   lnStart = AT(lcPattern, tcJson)
        
*!*	        IF lnStart > 0
*!*	            lnStart = lnStart + LEN(lcPattern)
*!*	            lnEnd = AT('"', tcJson, lnStart)
*!*	            
*!*	            IF lnEnd > lnStart
*!*	                RETURN SUBSTR(tcJson, lnStart, lnEnd - lnStart)
*!*	            ENDIF
*!*	        ENDIF
        
        RETURN mToken 
    ENDPROC
    
    PROCEDURE IsAuthenticated
        RETURN THIS.oSession.IsValid()
    ENDPROC
    
    PROCEDURE GetToken
        RETURN THIS.oSession.GetToken()
    ENDPROC
ENDDEFINE