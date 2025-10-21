*==============================================
* PAGEDRESULT.PRG - Resultado Paginado
*==============================================

DEFINE CLASS PagedResult AS Custom
    Items = NULL
    Page = 1
    PageSize = 10
    Total = 0
    TotalPages = 0
    
    PROCEDURE Init
        DIMENSION THIS.Items[1]
        THIS.Items[1] = NULL
    ENDPROC
    
    *-- Parsear desde JSON
    PROCEDURE ParseFromJson(tcJson)
        *-- Extraer valores del JSON
        THIS.Page = VAL(THIS.ExtractValue(tcJson, "Page"))
        THIS.PageSize = VAL(THIS.ExtractValue(tcJson, "PageSize"))
        THIS.Total = VAL(THIS.ExtractValue(tcJson, "Total"))
        
        IF THIS.PageSize > 0
            THIS.TotalPages = CEILING(THIS.Total / THIS.PageSize)
        ENDIF
        
        *-- Items se procesarían aquí con un parser JSON completo
    ENDPROC
    
    PROCEDURE ExtractValue(tcJson, tcKey)
        LOCAL lnStart, lnEnd
        lnStart = AT('"' + tcKey + '":', tcJson)
        IF lnStart = 0
            RETURN ""
        ENDIF
        
        lnStart = AT(':', tcJson, lnStart) + 1
        lnEnd = AT(',', tcJson, lnStart)
        IF lnEnd = 0
            lnEnd = AT('}', tcJson, lnStart)
        ENDIF
        
        RETURN ALLTRIM(SUBSTR(tcJson, lnStart, lnEnd - lnStart))
    ENDPROC
ENDDEFINE