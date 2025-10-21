*==============================================
* PAGING.PRG - Control de Paginación
*==============================================

DEFINE CLASS Paging AS Custom
    nCurrentPage = 1
    nPageSize = 10
    nTotalRecords = 0
    nTotalPages = 0
    
    *-- Inicializar
    PROCEDURE Init(tnPageSize)
        IF !EMPTY(tnPageSize)
            THIS.nPageSize = tnPageSize
        ENDIF
    ENDPROC
    
    *-- Establecer total de registros
    PROCEDURE SetTotal(tnTotal)
        THIS.nTotalRecords = tnTotal
        THIS.nTotalPages = CEILING(tnTotal / THIS.nPageSize)
    ENDPROC
    
    *-- Ir a la siguiente página
    PROCEDURE NextPage
        IF THIS.CanGoNext()
            THIS.nCurrentPage = THIS.nCurrentPage + 1
            RETURN .T.
        ENDIF
        RETURN .F.
    ENDPROC
    
    *-- Ir a la página anterior
    PROCEDURE PrevPage
        IF THIS.CanGoPrev()
            THIS.nCurrentPage = THIS.nCurrentPage - 1
            RETURN .T.
        ENDIF
        RETURN .F.
    ENDPROC
    
    *-- Verificar si puede avanzar
    PROCEDURE CanGoNext
        RETURN THIS.nCurrentPage < THIS.nTotalPages
    ENDPROC
    
    *-- Verificar si puede retroceder
    PROCEDURE CanGoPrev
        RETURN THIS.nCurrentPage > 1
    ENDPROC
    
    *-- Ir a primera página
    PROCEDURE FirstPage
        THIS.nCurrentPage = 1
    ENDPROC
    
    *-- Ir a última página
    PROCEDURE LastPage
        THIS.nCurrentPage = THIS.nTotalPages
    ENDPROC
    
    *-- Obtener texto del estado
    PROCEDURE GetStatusText
        LOCAL lcText, lnFrom, lnTo
        
        lnFrom = (THIS.nCurrentPage - 1) * THIS.nPageSize + 1
        lnTo = MIN(THIS.nCurrentPage * THIS.nPageSize, THIS.nTotalRecords)
        
        lcText = "Mostrando " + TRANSFORM(lnFrom) + " - " + ;
                 TRANSFORM(lnTo) + " de " + TRANSFORM(THIS.nTotalRecords) + ;
                 " | Página " + TRANSFORM(THIS.nCurrentPage) + " de " + ;
                 TRANSFORM(THIS.nTotalPages)
        
        RETURN lcText
    ENDPROC
ENDDEFINE