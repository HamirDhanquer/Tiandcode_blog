#Include "Totvs.ch"

/*/{Protheus.doc} FA080TIT
Valida a confirmação da baixa de títulos a pagar na rotina FINA080.
Bloqueia baixas de fornecedores bloqueados e títulos acima da alçada
sem aprovação prévia.
@type function
@author TI And Code
@since 27/12/2026
@return logical, .T. permite a baixa; .F. bloqueia a operação
/*/
User Function FA080TIT()
    Local aArea      := FWGetArea()
    Local aAreaSA2   := SA2->(FWGetArea())
    Local lRet       := .T.
    Local cFilSA2    := FWxFilial("SA2")
    Local nValLimite := 5000
    Local cMsg       := ""

    // Regra 1: bloqueia baixa para fornecedor bloqueado (A2_MSBLQL == "1")
    SA2->(DbSetOrder(1))
    If SA2->(MsSeek(cFilSA2 + SE2->E2_FORNECE + SE2->E2_LOJA))
        If SA2->A2_MSBLQL == "1"
            cMsg := "Baixa bloqueada: o fornecedor " + AllTrim(SE2->E2_FORNECE) + ;
                "/" + AllTrim(SE2->E2_LOJA) + " encontra-se bloqueado no cadastro (SA2)."
            lRet := .F.
        EndIf
    EndIf

    // Regra 2: exige aprovação em campo customizado para títulos acima de R$ 5.000,00
    If lRet .And. SE2->E2_VALOR > nValLimite .And. SE2->(FieldPos("E2_XAPROV")) > 0
        If SE2->E2_XAPROV != "S"
            cMsg := "Baixa bloqueada: títulos acima de R$ 5.000,00 exigem aprovação " + ;
                "prévia no campo E2_XAPROV."
            lRet := .F.
        EndIf
    EndIf

    // Exibe Help em tela ou registra log estruturado em execuções sem interface
    If !lRet
        If !IsBlind()
            Help("", 1, "FA080TIT", , cMsg, 1, 0)
        Else
            FWLogMsg("WARN", , "FINANCEIRO", "FA080TIT", , "01", cMsg, 0, 0, {})
        EndIf
    EndIf

    // Restaura as áreas na ordem inversa para não desposicionar SE2/SA2
    FWRestArea(aAreaSA2)
    FWRestArea(aArea)

Return lRet