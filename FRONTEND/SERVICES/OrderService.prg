*==============================================
* ORDERSERVICE.PRG - Servicio de Pedidos
*==============================================

SET PROCEDURE TO "SERVICES\HttpClient.prg" ADDITIVE
SET PROCEDURE TO "STATE\SessionState.prg" ADDITIVE
SET PROCEDURE TO "MODELS\PagedResult.prg" ADDITIVE

DEFINE CLASS OrderService AS Custom
    oHttp = NULL
    oSession = NULL
    
    PROCEDURE Init
        THIS.oHttp = CREATEOBJECT("HttpClient")
        THIS.oSession = CREATEOBJECT("SessionState")
    ENDPROC
    
    *-- Obtener lista de pedidos con filtros
    PROCEDURE GetOrders(tnStatus, tdFrom, tdTo, tnPage, tnPageSize)
        LOCAL lcEndpoint, lcToken, loResponse, lcQuery
        
        *-- Construir query string
        lcQuery = ""
        
        IF !ISNULL(tnStatus) AND tnStatus >= 0
            lcQuery = lcQuery + "&status=" + TRANSFORM(tnStatus)
        ENDIF
        
        IF !EMPTY(tdFrom)
            lcQuery = lcQuery + "&from=" + DTOC(tdFrom, 1)
        ENDIF
        
        IF !EMPTY(tdTo)
            lcQuery = lcQuery + "&to=" + DTOC(tdTo, 1)
        ENDIF
        
        IF !EMPTY(tnPage)
            lcQuery = lcQuery + "&page=" + TRANSFORM(tnPage)
        ENDIF
        
        IF !EMPTY(tnPageSize)
            lcQuery = lcQuery + "&pageSize=" + TRANSFORM(tnPageSize)
        ENDIF
        
        lcQuery = IIF(EMPTY(lcQuery), "", "?" + SUBSTR(lcQuery, 2))
        lcEndpoint = "/orders" + lcQuery
        
        *-- Obtener token
        lcToken = THIS.oSession.GetToken()
        IF EMPTY(lcToken)
            RETURN THIS.CreateErrorResult(401, "No autenticado")
        ENDIF
        
        *-- Llamar API
        loResponse = THIS.oHttp.Get(lcEndpoint, lcToken)
        
        IF !loResponse.Success
            RETURN THIS.HandleErrorResponse(loResponse)
        ENDIF
        
        *-- Parsear respuesta
        RETURN THIS.ParsePagedResult(loResponse.Body)
    ENDPROC
    
    *-- Obtener pedido por ID
    PROCEDURE GetOrderById(tnOrderId)
        LOCAL lcEndpoint, lcToken, loResponse
        
        lcEndpoint = "/orders/" + TRANSFORM(tnOrderId)
        lcToken = THIS.oSession.GetToken()
        
        IF EMPTY(lcToken)
            RETURN THIS.CreateErrorResult(401, "No autenticado")
        ENDIF
        
        loResponse = THIS.oHttp.Get(lcEndpoint, lcToken)
        
        IF !loResponse.Success
            RETURN THIS.HandleErrorResponse(loResponse)
        ENDIF
        
        RETURN THIS.ParseOrderResponse(loResponse.Body)
    ENDPROC
    
    *-- Crear pedido
    PROCEDURE CreateOrder(toOrderDto)
        LOCAL lcBody, lcToken, loResponse
        
        lcBody = THIS.BuildOrderJson(toOrderDto)
        lcToken = THIS.oSession.GetToken()
        
        IF EMPTY(lcToken)
            RETURN THIS.CreateErrorResult(401, "No autenticado")
        ENDIF
        
        loResponse = THIS.oHttp.Post("/orders", lcBody, lcToken)
        
        IF !loResponse.Success
            RETURN THIS.HandleErrorResponse(loResponse)
        ENDIF
        
        RETURN THIS.ParseOrderResponse(loResponse.Body)
    ENDPROC
    
    *-- Actualizar pedido
    PROCEDURE UpdateOrder(tnOrderId, toOrderDto)
        LOCAL lcEndpoint, lcBody, lcToken, loResponse
        
        lcEndpoint = "/orders/" + TRANSFORM(tnOrderId)
        lcBody = THIS.BuildOrderJson(toOrderDto)
        lcToken = THIS.oSession.GetToken()
        
        IF EMPTY(lcToken)
            RETURN THIS.CreateErrorResult(401, "No autenticado")
        ENDIF
        
        loResponse = THIS.oHttp.Put(lcEndpoint, lcBody, lcToken)
        
        IF !loResponse.Success
            RETURN THIS.HandleErrorResponse(loResponse)
        ENDIF
        
        RETURN THIS.ParseOrderResponse(loResponse.Body)
    ENDPROC
    
    *-- Confirmar pedido
    PROCEDURE ConfirmOrder(tnOrderId)
        LOCAL lcEndpoint, lcToken, loResponse
        
        lcEndpoint = "/orders/" + TRANSFORM(tnOrderId) + "/confirm"
        lcToken = THIS.oSession.GetToken()
        
        IF EMPTY(lcToken)
            RETURN THIS.CreateErrorResult(401, "No autenticado")
        ENDIF
        
        loResponse = THIS.oHttp.Post(lcEndpoint, "{}", lcToken)
        
        IF !loResponse.Success
            RETURN THIS.HandleErrorResponse(loResponse)
        ENDIF
        
        RETURN THIS.ParseOrderResponse(loResponse.Body)
    ENDPROC
    
    *-- Anular pedido
    PROCEDURE CancelOrder(tnOrderId)
        LOCAL lcEndpoint, lcToken, loResponse
        
        lcEndpoint = "/orders/" + TRANSFORM(tnOrderId) + "/cancel"
        lcToken = THIS.oSession.GetToken()
        
        IF EMPTY(lcToken)
            RETURN THIS.CreateErrorResult(401, "No autenticado")
        ENDIF
        
        loResponse = THIS.oHttp.Post(lcEndpoint, "{}", lcToken)
        
        IF !loResponse.Success
            RETURN THIS.HandleErrorResponse(loResponse)
        ENDIF
        
        RETURN THIS.ParseOrderResponse(loResponse.Body)
    ENDPROC
    
    *-- Construir JSON de pedido
    PROCEDURE BuildOrderJson(toOrder)
        LOCAL lcJson, lcLines, i
        
        *-- Construir líneas
        lcLines = ""
        FOR i = 1 TO ALEN(toOrder.Lines, 1)
            IF !EMPTY(lcLines)
                lcLines = lcLines + ","
            ENDIF
            
            TEXT TO lcLine NOSHOW TEXTMERGE
            {
                "ProductId": <<toOrder.Lines[i].ProductId>>,
                "Qty": <<toOrder.Lines[i].Qty>>,
                "UnitPrice": <<toOrder.Lines[i].UnitPrice>>
            }
            ENDTEXT
            
            lcLines = lcLines + lcLine
        ENDFOR
        
        *-- JSON completo
        TEXT TO lcJson NOSHOW TEXTMERGE
        {
            "CustomerId": <<toOrder.CustomerId>>,
            "Lines": [<<lcLines>>]
        }
        ENDTEXT
        
        RETURN lcJson
    ENDPROC
    
    *-- Parsear respuesta de pedido
    PROCEDURE ParseOrderResponse(tcJson)
        *-- Implementar parser JSON completo
        *-- Por ahora, retorna el JSON raw
        LOCAL loResult
        loResult = CREATEOBJECT("Empty")
        ADDPROPERTY(loResult, "Success", .T.)
        ADDPROPERTY(loResult, "Data", tcJson)
        RETURN loResult
    ENDPROC
    
    *-- Parsear resultado paginado
    PROCEDURE ParsePagedResult(tcJson)
        LOCAL loResult
        loResult = CREATEOBJECT("PagedResult")
        loResult.ParseFromJson(tcJson)
        RETURN loResult
    ENDPROC
    
    *-- Manejar errores HTTP
    PROCEDURE HandleErrorResponse(toResponse)
        LOCAL lcMessage, lnStatus
        
        lnStatus = toResponse.Status
        
        DO CASE
            CASE lnStatus = 400
                lcMessage = THIS.ExtractMessage(toResponse.Body)
            CASE lnStatus = 401
                THIS.oSession.ClearSession()
                lcMessage = "Sesión expirada"
            CASE lnStatus = 404
                lcMessage = "Pedido no encontrado"
            CASE lnStatus = 409
                lcMessage = THIS.ExtractMessage(toResponse.Body)
                IF EMPTY(lcMessage)
                    lcMessage = "Conflicto: Stock insuficiente o estado inválido"
                ENDIF
            OTHERWISE
                lcMessage = "Error del servidor"
        ENDCASE
        
        RETURN THIS.CreateErrorResult(lnStatus, lcMessage)
    ENDPROC
    
    PROCEDURE ExtractMessage(tcJson)
        LOCAL lcMsg
        lcMsg = STREXTRACT(tcJson, '"Message":"', '"')
        IF EMPTY(lcMsg)
            lcMsg = STREXTRACT(tcJson, '"message":"', '"')
        ENDIF
        RETURN lcMsg
    ENDPROC
    
    PROCEDURE CreateErrorResult(tnStatus, tcMessage)
        LOCAL loResult
        loResult = CREATEOBJECT("Empty")
        ADDPROPERTY(loResult, "Success", .F.)
        ADDPROPERTY(loResult, "Status", tnStatus)
        ADDPROPERTY(loResult, "Message", tcMessage)
        RETURN loResult
    ENDPROC
ENDDEFINE