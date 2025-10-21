*==============================================
* ORDERDTO.PRG - Data Transfer Object de Pedido
*==============================================

DEFINE CLASS OrderDto AS Custom
    Id = 0
    Number = ""
    CustomerId = 0
    CustomerName = ""
    Status = 0
    StatusText = ""
    TotalAmount = 0.00
    CreatedAt = .NULL.
    ConfirmedAt = .NULL.
    CanceledAt = .NULL.
    Lines = NULL
    
    PROCEDURE Init
        DIMENSION THIS.Lines[1]
        THIS.Lines[1] = NULL
    ENDPROC
    
    *-- Agregar línea
    PROCEDURE AddLine(toLine)
        LOCAL lnCount
        lnCount = ALEN(THIS.Lines, 1)
        
        IF ISNULL(THIS.Lines[1])
            THIS.Lines[1] = toLine
        ELSE
            DIMENSION THIS.Lines[lnCount + 1]
            THIS.Lines[lnCount + 1] = toLine
        ENDIF
    ENDPROC
    
    *-- Limpiar líneas
    PROCEDURE ClearLines
        DIMENSION THIS.Lines[1]
        THIS.Lines[1] = NULL
    ENDPROC
    
    *-- Obtener texto de estado
    PROCEDURE GetStatusText
        DO CASE
            CASE THIS.Status = 0
                RETURN "Nuevo"
            CASE THIS.Status = 1
                RETURN "Confirmado"
            CASE THIS.Status = 2
                RETURN "Anulado"
            OTHERWISE
                RETURN "Desconocido"
        ENDCASE
    ENDPROC
    
    *-- Verificar si puede editarse
    PROCEDURE CanEdit
        RETURN THIS.Status = 0  && Solo Nuevos
    ENDPROC
    
    *-- Verificar si puede confirmarse
    PROCEDURE CanConfirm
        RETURN THIS.Status = 0  && Solo Nuevos
    ENDPROC
    
    *-- Verificar si puede anularse
    PROCEDURE CanCancel
        RETURN THIS.Status = 1  && Solo Confirmados
    ENDPROC
    
    *-- Calcular total
    PROCEDURE CalculateTotal
        LOCAL lnTotal, i
        lnTotal = 0
        
        FOR i = 1 TO ALEN(THIS.Lines, 1)
            IF !ISNULL(THIS.Lines[i])
                lnTotal = lnTotal + THIS.Lines[i].LineTotal
            ENDIF
        ENDFOR
        
        THIS.TotalAmount = lnTotal
        RETURN lnTotal
    ENDPROC
ENDDEFINE