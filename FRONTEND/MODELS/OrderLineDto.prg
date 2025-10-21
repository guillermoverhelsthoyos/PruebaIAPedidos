*==============================================
* ORDERLINEDTO.PRG - DTO de Línea de Pedido
*==============================================

DEFINE CLASS OrderLineDto AS Custom
    Id = 0
    ProductId = 0
    Sku = ""
    Name = ""
    Qty = 0
    UnitPrice = 0.00
    LineTotal = 0.00
    
    *-- Inicializar
    PROCEDURE Init(tnProductId, tcSku, tcName, tnQty, tnUnitPrice)
        IF !EMPTY(tnProductId)
            THIS.ProductId = tnProductId
            THIS.Sku = tcSku
            THIS.Name = tcName
            THIS.Qty = tnQty
            THIS.UnitPrice = tnUnitPrice
            THIS.CalculateTotal()
        ENDIF
    ENDPROC
    
    *-- Calcular total
    PROCEDURE CalculateTotal
        THIS.LineTotal = THIS.Qty * THIS.UnitPrice
        RETURN THIS.LineTotal
    ENDPROC
    
    *-- Validar
    PROCEDURE IsValid
        IF THIS.ProductId <= 0
            RETURN .F.
        ENDIF
        
        IF THIS.Qty <= 0
            RETURN .F.
        ENDIF
        
        IF THIS.UnitPrice < 0
            RETURN .F.
        ENDIF
        
        RETURN .T.
    ENDPROC
ENDDEFINE