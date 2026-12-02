// ============================================================================
// UNIT: Persistência de Dados de Reforma Tributária IBS/CBS no Firebird
// ============================================================================
// Procedimentos para alimentar a tabela NFE_DETALHES com todos os campos
// de Reforma Tributária extraídos do IBSCBS do ACBrNFe
// ============================================================================

unit uPersistenciaReformaIBSCBS;

interface

uses
  System.SysUtils, System.Classes,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  ACBrNFe,
  uIntegracaoNFeReforma;

type
  TPersistenciaReformaIBSCBS = class
  private
    FConnection: TFDConnection;
    FQuery: TFDQuery;
    { Verifica se uma coluna existe na tabela (Firebird) }
    function ColunaExiste(const ATabela, ACampo: string): Boolean;
    { Verifica se todas as colunas do Imposto Seletivo ja existem na tabela }
    function ColunasISExistentes(const ATabela: string): Boolean;
  public
    constructor Create(AConnection: TFDConnection);
    destructor Destroy; override;

    // Procedimento principal para inserir/atualizar dados de reforma
    // Recebe objeto TIBSCBSNFe completo com todos os 70+ campos calculados
    procedure SalvarDadosReformaIBSCBS(
      ANumNota: Integer;
      ASequItem: Integer;
      ATipoDoc: string;        // Novo parâmetro para TIPO_DOC
      ACRT: Integer;           // Novo parâmetro para CRT (Código de Regime Tributário)
      AIBSCBS: TIBSCBSNFe      // Objeto completo com todos os campos de reforma
    );

    // Procedimento para atualizar totalizadores em NFE_MASTER
    procedure AtualizarTotalizadores(ANumNota: Integer);
  end;

implementation

constructor TPersistenciaReformaIBSCBS.Create(AConnection: TFDConnection);
begin
  inherited Create;
  FConnection := AConnection;
  FQuery := TFDQuery.Create(nil);
  FQuery.Connection := FConnection;
end;

destructor TPersistenciaReformaIBSCBS.Destroy;
begin
  FQuery.Free;
  inherited;
end;

// ============================================================================
// Verifica se uma coluna existe na tabela (Firebird)
// ============================================================================
// Tolerante: se a consulta ao dicionario de metadados falhar, assume que a
// coluna nao existe (a gravacao do IS simplesmente sera omitida).
function TPersistenciaReformaIBSCBS.ColunaExiste(const ATabela, ACampo: string): Boolean;
begin
  Result := False;
  if FConnection = nil then
    Exit;

  try
    FQuery.SQL.Clear;
    FQuery.SQL.Add('SELECT 1 FROM RDB$RELATION_FIELDS ' +
                   'WHERE RDB$RELATION_NAME = :TABELA ' +
                   '  AND RDB$FIELD_NAME = :CAMPO ' +
                   '  AND RDB$SYSTEM_FLAG = 0 ' +
                   'ROWS 1');
    FQuery.ParamByName('TABELA').AsString := UpperCase(ATabela);
    FQuery.ParamByName('CAMPO').AsString := UpperCase(ACampo);
    FQuery.Open;
    Result := not FQuery.Eof;
    FQuery.Close;
  except
    Result := False;
  end;
end;

// ============================================================================
// Verifica se todas as colunas do Imposto Seletivo ja existem na tabela
// ============================================================================
function TPersistenciaReformaIBSCBS.ColunasISExistentes(const ATabela: string): Boolean;
begin
  Result := ColunaExiste(ATabela, 'CST_IS') and
            ColunaExiste(ATabela, 'CCLASS_TRIB_IS') and
            ColunaExiste(ATabela, 'VBC_IS') and
            ColunaExiste(ATabela, 'PIS') and
            ColunaExiste(ATabela, 'ADREM_IS') and
            ColunaExiste(ATabela, 'UTRIB_IS') and
            ColunaExiste(ATabela, 'QTRIB_IS') and
            ColunaExiste(ATabela, 'VIS');
end;

// ============================================================================
// Procedimento Principal: SalvarDadosReformaIBSCBS
// ============================================================================
// Recebe objeto TIBSCBSNFe completo com todos os 70+ campos calculados pelo integrador
// Preenche todos os campos da tabela NFE_DETALHES correspondentes à Reforma Tributária
procedure TPersistenciaReformaIBSCBS.SalvarDadosReformaIBSCBS(
  ANumNota: Integer;
  ASequItem: Integer;
  ATipoDoc: string;        // Novo parâmetro para TIPO_DOC
  ACRT: Integer;           // Novo parâmetro para CRT (Código de Regime Tributário)
  AIBSCBS: TIBSCBSNFe      // Objeto completo com todos os campos de reforma
);
var
  vSQL: string;
  vComIS: Boolean;
  vComAjuste: Boolean;
  vComIndicadorAjuste: Boolean;
  LIBSCBS: TIBSCBSNFe;
begin
  LIBSCBS := AIBSCBS;
  try
    // Construir SQL UPDATE para NFE_DETALHES com todos os 70+ campos
    vSQL := 'UPDATE NFE_DETALHES SET ' +
            '  CST_REFORMA = :CST_REFORMA, ' +
            '  CCLASS_TRIB = :CCLASS_TRIB, ' +
            '  CRT_REFORMA = :CRT_REFORMA, ' +
            '  VBC_IBSCBS = :VBC_IBSCBS, ' +
            '  PIBSUF = :PIBSUF, ' +
            '  VIBSUF = :VIBSUF, ' +
            '  PDIF_IBSUF = :PDIF_IBSUF, ' +
            '  VDIF_IBSUF = :VDIF_IBSUF, ' +
            '  VDEVTRIB_IBSUF = :VDEVTRIB_IBSUF, ' +
            '  PREDALIQ_IBSUF = :PREDALIQ_IBSUF, ' +
            '  PALIQEFET_IBSUF = :PALIQEFET_IBSUF, ' +
            '  PIBSMUN = :PIBSMUN, ' +
            '  VIBSMUN = :VIBSMUN, ' +
            '  PDIF_IBSMUN = :PDIF_IBSMUN, ' +
            '  VDIF_IBSMUN = :VDIF_IBSMUN, ' +
            '  VDEVTRIB_IBSMUN = :VDEVTRIB_IBSMUN, ' +
            '  PREDALIQ_IBSMUN = :PREDALIQ_IBSMUN, ' +
            '  PALIQEFET_IBSMUN = :PALIQEFET_IBSMUN, ' +
            '  VIBS_TOTAL = :VIBS_TOTAL, ' +
            '  PCBS = :PCBS, ' +
            '  VCBS = :VCBS, ' +
            '  PDIF_CBS = :PDIF_CBS, ' +
            '  VDIF_CBS = :VDIF_CBS, ' +
            '  VDEVTRIB_CBS = :VDEVTRIB_CBS, ' +
            '  PREDALIQ_CBS = :PREDALIQ_CBS, ' +
            '  PALIQEFET_CBS = :PALIQEFET_CBS, ' +
            '  CSTRIG = :CSTRIG, ' +
            '  CCLASSTRIB_REG = :CCLASSTRIB_REG, ' +
            '  PALIQEFET_REG_IBSUF = :PALIQEFET_REG_IBSUF, ' +
            '  VTRIB_REG_IBSUF = :VTRIB_REG_IBSUF, ' +
            '  PALIQEFET_REG_IBSMUN = :PALIQEFET_REG_IBSMUN, ' +
            '  VTRIB_REG_IBSMUN = :VTRIB_REG_IBSMUN, ' +
            '  PALIQEFET_REG_CBS = :PALIQEFET_REG_CBS, ' +
            '  VTRIB_REG_CBS = :VTRIB_REG_CBS, ' +
            '  QBC_MONO = :QBC_MONO, ' +
            '  ADREM_MONO_CBS = :ADREM_MONO_CBS, ' +
            '  ADREM_MONO_IBS = :ADREM_MONO_IBS, ' +
            '  VCBS_MONO = :VCBS_MONO, ' +
            '  VIBS_MONO = :VIBS_MONO, ' +
            '  QBC_MONO_RETEN = :QBC_MONO_RETEN, ' +
            '  ADREM_MONO_RETEN_IBS = :ADREM_MONO_RETEN_IBS, ' +
            '  VIBS_MONO_RETEN = :VIBS_MONO_RETEN, ' +
            '  VCBS_MONO_RETEN = :VCBS_MONO_RETEN, ' +
            '  QBC_MONO_RET = :QBC_MONO_RET, ' +
            '  ADREM_MONO_RET_IBS = :ADREM_MONO_RET_IBS, ' +
            '  VIBS_MONO_RET = :VIBS_MONO_RET, ' +
            '  VCBS_MONO_RET = :VCBS_MONO_RET, ' +
            '  PDIF_MONO_IBS = :PDIF_MONO_IBS, ' +
            '  VIBS_MONO_DIF = :VIBS_MONO_DIF, ' +
            '  PDIF_MONO_CBS = :PDIF_MONO_CBS, ' +
            '  VCBS_MONO_DIF = :VCBS_MONO_DIF, ' +
            '  VTOT_IBSMONO_ITEM = :VTOT_IBSMONO_ITEM, ' +
            '  VTOT_CBSMONO_ITEM = :VTOT_CBSMONO_ITEM, ' +
            '  VIBS_ESTCRED = :VIBS_ESTCRED, ' +
            '  VCBS_ESTCRED = :VCBS_ESTCRED, ' +
            '  CCREDPRES = :CCREDPRES, ' +
            '  VBC_CREDPRES = :VBC_CREDPRES, ' +
            '  PCREDPRES_CBS = :PCREDPRES_CBS, ' +
            '  VCREDPRES_CBS = :VCREDPRES_CBS, ' +
            '  VCREDPRES_COND_SUS_CBS = :VCREDPRES_COND_SUS_CBS, ' +
            '  PCREDPRES_IBS = :PCREDPRES_IBS, ' +
            '  VCREDPRES_IBS = :VCREDPRES_IBS, ' +
            '  VCREDPRES_COND_SUS_IBS = :VCREDPRES_COND_SUS_IBS, ' +
            '  VCREDPRES_IBSZFM = :VCREDPRES_IBSZFM, ' +
            '  VTRANSFCRED_IBS = :VTRANSFCRED_IBS, ' +
            '  VTRANSFCRED_CBS = :VTRANSFCRED_CBS';

    { ===== Imposto Seletivo (IS) =====
      As colunas do IS sao gravadas somente se ja existirem no banco
      (ver script criar_campos_is_firebird.sql). Assim a persistencia
      continua funcionando em bases que ainda nao foram migradas. }
    vComIS := ColunasISExistentes('NFE_DETALHES');
    if vComIS then
      vSQL := vSQL + ', ' +
              '  CST_IS = :CST_IS, ' +
              '  CCLASS_TRIB_IS = :CCLASS_TRIB_IS, ' +
              '  VBC_IS = :VBC_IS, ' +
              '  PIS = :PIS, ' +
              '  ADREM_IS = :ADREM_IS, ' +
              '  UTRIB_IS = :UTRIB_IS, ' +
              '  QTRIB_IS = :QTRIB_IS, ' +
              '  VIS = :VIS';

    { Ajuste de Competência: as colunas são incluídas somente quando todas
      existem. Sem isso, o UPDATE referencia parâmetros que não fazem parte
      da instrução SQL prepared. }
    vComAjuste := ColunaExiste('NFE_DETALHES', 'VIBS_AJUSTE') and
                  ColunaExiste('NFE_DETALHES', 'VIBSUF_AJUSTE') and
                  ColunaExiste('NFE_DETALHES', 'VIBSMUN_AJUSTE') and
                  ColunaExiste('NFE_DETALHES', 'VCBS_AJUSTE');
    if vComAjuste then
      vSQL := vSQL + ', ' +
              '  VIBS_AJUSTE = :VIBS_AJUSTE, ' +
              '  VIBSUF_AJUSTE = :VIBSUF_AJUSTE, ' +
              '  VIBSMUN_AJUSTE = :VIBSMUN_AJUSTE, ' +
              '  VCBS_AJUSTE = :VCBS_AJUSTE';

    vComIndicadorAjuste := ColunaExiste('NFE_DETALHES', 'PIND_AJUSTE');
    if vComIndicadorAjuste then
      vSQL := vSQL + ', PIND_AJUSTE = :PIND_AJUSTE';

    vSQL := vSQL + ' ' +
            'WHERE ID_NOTA = :ID_NOTA AND SEQUENCIA = :SEQUENCIA';

    FQuery.SQL.Clear;
    FQuery.SQL.Add(vSQL);

    // Parâmetros básicos
    FQuery.ParamByName('ID_NOTA').AsInteger := ANumNota;
    FQuery.ParamByName('SEQUENCIA').AsInteger := ASequItem;
    FQuery.ParamByName('CST_REFORMA').AsString := LIBSCBS.CST;
    FQuery.ParamByName('CCLASS_TRIB').AsString := LIBSCBS.cClassTrib;
    FQuery.ParamByName('CRT_REFORMA').AsInteger := ACRT;
    FQuery.ParamByName('VBC_IBSCBS').AsCurrency := LIBSCBS.vBC;

    // IBS-UF
    FQuery.ParamByName('PIBSUF').AsCurrency := LIBSCBS.AliquotaIBSUF;
    FQuery.ParamByName('VIBSUF').AsCurrency := LIBSCBS.ValorIBSUF;
    FQuery.ParamByName('PDIF_IBSUF').AsCurrency := LIBSCBS.pDifIBSUF;
    FQuery.ParamByName('VDIF_IBSUF').AsCurrency := LIBSCBS.vDifIBSUF;
    FQuery.ParamByName('VDEVTRIB_IBSUF').AsCurrency := LIBSCBS.vDevTribIBSUF;
    FQuery.ParamByName('PREDALIQ_IBSUF').AsCurrency := LIBSCBS.pRedAliqIBSUF;
    FQuery.ParamByName('PALIQEFET_IBSUF').AsCurrency := LIBSCBS.pAliqEfetIBSUF;

    // IBS-Município
    FQuery.ParamByName('PIBSMUN').AsCurrency := LIBSCBS.AliquotaIBSMun;
    FQuery.ParamByName('VIBSMUN').AsCurrency := LIBSCBS.ValorIBSMun;
    FQuery.ParamByName('PDIF_IBSMUN').AsCurrency := LIBSCBS.pDifIBSMun;
    FQuery.ParamByName('VDIF_IBSMUN').AsCurrency := LIBSCBS.vDifIBSMun;
    FQuery.ParamByName('VDEVTRIB_IBSMUN').AsCurrency := LIBSCBS.vDevTribIBSMun;
    FQuery.ParamByName('PREDALIQ_IBSMUN').AsCurrency := LIBSCBS.pRedAliqIBSMun;
    FQuery.ParamByName('PALIQEFET_IBSMUN').AsCurrency := LIBSCBS.pAliqEfetIBSMun;

    // Total IBS
    FQuery.ParamByName('VIBS_TOTAL').AsCurrency := LIBSCBS.TotalIBS;

    // CBS
    FQuery.ParamByName('PCBS').AsCurrency := LIBSCBS.AliquotaCBS;
    FQuery.ParamByName('VCBS').AsCurrency := LIBSCBS.ValorCBS;
    FQuery.ParamByName('PDIF_CBS').AsCurrency := LIBSCBS.pDifCBS;
    FQuery.ParamByName('VDIF_CBS').AsCurrency := LIBSCBS.vDifCBS;
    FQuery.ParamByName('VDEVTRIB_CBS').AsCurrency := LIBSCBS.vDevTribCBS;
    FQuery.ParamByName('PREDALIQ_CBS').AsCurrency := LIBSCBS.pRedAliqCBS;
    FQuery.ParamByName('PALIQEFET_CBS').AsCurrency := LIBSCBS.pAliqEfetCBS;

    // Tributação Regular
    FQuery.ParamByName('CSTRIG').AsInteger :=
      StrToIntDef(LIBSCBS.tributacaoRegularCBS.cst, 0);
    FQuery.ParamByName('CCLASSTRIB_REG').AsString := LIBSCBS.tributacaoRegularCBS.cClassTrib;
    FQuery.ParamByName('PALIQEFET_REG_IBSUF').AsCurrency := LIBSCBS.tributacaoRegularIBSUF.aliquotaEfetiva;
    FQuery.ParamByName('VTRIB_REG_IBSUF').AsCurrency := LIBSCBS.tributacaoRegularIBSUF.tributoDevido;
    FQuery.ParamByName('PALIQEFET_REG_IBSMUN').AsCurrency := LIBSCBS.tributacaoRegularIBSMun.aliquotaEfetiva;
    FQuery.ParamByName('VTRIB_REG_IBSMUN').AsCurrency := LIBSCBS.tributacaoRegularIBSMun.tributoDevido;
    FQuery.ParamByName('PALIQEFET_REG_CBS').AsCurrency := LIBSCBS.tributacaoRegularCBS.aliquotaEfetiva;
    FQuery.ParamByName('VTRIB_REG_CBS').AsCurrency := LIBSCBS.tributacaoRegularCBS.tributoDevido;

    // Monofasia
    FQuery.ParamByName('QBC_MONO').AsCurrency := LIBSCBS.grupoMonofasia.tributoMonofasico.quantidade;
    FQuery.ParamByName('ADREM_MONO_CBS').AsCurrency := LIBSCBS.grupoMonofasia.tributoMonofasico.aliquotaAdRemCBS;
    FQuery.ParamByName('ADREM_MONO_IBS').AsCurrency := LIBSCBS.grupoMonofasia.tributoMonofasico.aliquotaAdRemIBS;
    FQuery.ParamByName('VCBS_MONO').AsCurrency := LIBSCBS.grupoMonofasia.tributoMonofasico.valorCBS;
    FQuery.ParamByName('VIBS_MONO').AsCurrency := LIBSCBS.grupoMonofasia.tributoMonofasico.valorIBS;
    FQuery.ParamByName('QBC_MONO_RETEN').AsCurrency := LIBSCBS.grupoMonofasia.tributoSujeitoRetencao.quantidade;
    FQuery.ParamByName('ADREM_MONO_RETEN_IBS').AsCurrency := LIBSCBS.grupoMonofasia.tributoSujeitoRetencao.aliquotaAdRemIBS;
    FQuery.ParamByName('VIBS_MONO_RETEN').AsCurrency := LIBSCBS.grupoMonofasia.tributoSujeitoRetencao.valorIBS;
    FQuery.ParamByName('VCBS_MONO_RETEN').AsCurrency := LIBSCBS.grupoMonofasia.tributoSujeitoRetencao.valorCBS;
    FQuery.ParamByName('QBC_MONO_RET').AsCurrency := LIBSCBS.grupoMonofasia.tributoRetido.quantidade;
    FQuery.ParamByName('ADREM_MONO_RET_IBS').AsCurrency := LIBSCBS.grupoMonofasia.tributoRetido.aliquotaAdRemIBS;
    FQuery.ParamByName('VIBS_MONO_RET').AsCurrency := LIBSCBS.grupoMonofasia.tributoRetido.valorIBS;
    FQuery.ParamByName('VCBS_MONO_RET').AsCurrency := LIBSCBS.grupoMonofasia.tributoRetido.valorCBS;
    FQuery.ParamByName('PDIF_MONO_IBS').AsCurrency := LIBSCBS.grupoMonofasia.tributoDiferido.aliquotaAdRemIBS;
    FQuery.ParamByName('VIBS_MONO_DIF').AsCurrency := LIBSCBS.grupoMonofasia.tributoDiferido.valorIBS;
    FQuery.ParamByName('PDIF_MONO_CBS').AsCurrency := LIBSCBS.grupoMonofasia.tributoDiferido.aliquotaAdRemCBS;
    FQuery.ParamByName('VCBS_MONO_DIF').AsCurrency := LIBSCBS.grupoMonofasia.tributoDiferido.valorCBS;
    FQuery.ParamByName('VTOT_IBSMONO_ITEM').AsCurrency := LIBSCBS.vIBSMono;
    FQuery.ParamByName('VTOT_CBSMONO_ITEM').AsCurrency := LIBSCBS.vCBSMono;

    // Estorno de Crédito
    FQuery.ParamByName('VIBS_ESTCRED').AsCurrency := LIBSCBS.vIBSEstCred;
    FQuery.ParamByName('VCBS_ESTCRED').AsCurrency := LIBSCBS.vCBSEstCred;

    // Ajuste de Competência (W4.2)
    if vComAjuste then
    begin
      FQuery.ParamByName('VIBS_AJUSTE').AsCurrency := LIBSCBS.ValorAjusteIBS;
      FQuery.ParamByName('VCBS_AJUSTE').AsCurrency := LIBSCBS.ValorAjusteCBS;
      FQuery.ParamByName('VIBSUF_AJUSTE').AsCurrency := LIBSCBS.ValorAjusteIBSUF;
      FQuery.ParamByName('VIBSMUN_AJUSTE').AsCurrency := LIBSCBS.ValorAjusteIBSMun;
    end;
    if vComIndicadorAjuste then
      FQuery.ParamByName('PIND_AJUSTE').AsInteger := LIBSCBS.IndicadorAjuste;

    // Crédito Presumido
    FQuery.ParamByName('CCREDPRES').AsInteger := LIBSCBS.cCredPres;
    FQuery.ParamByName('VBC_CREDPRES').AsCurrency := 0; // Não mapeado diretamente
    FQuery.ParamByName('PCREDPRES_CBS').AsCurrency := 0;
    FQuery.ParamByName('VCREDPRES_CBS').AsCurrency := LIBSCBS.vCredPresCBS;
    FQuery.ParamByName('VCREDPRES_COND_SUS_CBS').AsCurrency := LIBSCBS.vCredPresCondSusCBS;
    FQuery.ParamByName('PCREDPRES_IBS').AsCurrency := 0;
    FQuery.ParamByName('VCREDPRES_IBS').AsCurrency := LIBSCBS.vCredPresIBS;
    FQuery.ParamByName('VCREDPRES_COND_SUS_IBS').AsCurrency := LIBSCBS.vCredPresCondSusIBS;
    FQuery.ParamByName('VCREDPRES_IBSZFM').AsCurrency := LIBSCBS.vCredPresIBSZFM;
    FQuery.ParamByName('VTRANSFCRED_IBS').AsCurrency := LIBSCBS.TransfCredIBS;
    FQuery.ParamByName('VTRANSFCRED_CBS').AsCurrency := LIBSCBS.TransfCredCBS;

    // Imposto Seletivo (IS)
    if vComIS then
    begin
      FQuery.ParamByName('CST_IS').AsString := LIBSCBS.CSTIS;
      FQuery.ParamByName('CCLASS_TRIB_IS').AsString := LIBSCBS.cClassTribIS;
      FQuery.ParamByName('VBC_IS').AsCurrency := LIBSCBS.vBCIS;
      FQuery.ParamByName('PIS').AsCurrency := LIBSCBS.AliquotaIS;
      FQuery.ParamByName('ADREM_IS').AsCurrency := LIBSCBS.AliquotaISAdRem;
      FQuery.ParamByName('UTRIB_IS').AsString := LIBSCBS.uTribIS;
      FQuery.ParamByName('QTRIB_IS').AsCurrency := LIBSCBS.qTribIS;
      FQuery.ParamByName('VIS').AsCurrency := LIBSCBS.ValorIS;
    end;

    // Executar UPDATE
    FQuery.ExecSQL;

  except
    on E: Exception do
      raise Exception.Create('Erro ao salvar dados de reforma IBS/CBS: ' + E.Message);
  end;
end;

// ============================================================================
// Procedimento: AtualizarTotalizadores
// ============================================================================
// Atualiza os totalizadores na tabela NFE_MASTER agregando todos os valores
// dos itens da nota (NFE_DETALHES)
// ============================================================================
procedure TPersistenciaReformaIBSCBS.AtualizarTotalizadores(ANumNota: Integer);
var
  vSQL: string;
  vComISTot: Boolean;
  vComAjusteTot: Boolean;
begin
  try
    // SQL para atualizar os totalizadores agregando todos os itens
    vSQL := 'UPDATE NFE_MASTER SET ' +
            '  TOTAL_BC_IBSCBS = (SELECT COALESCE(SUM(VBC_IBSCBS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_IBSUF = (SELECT COALESCE(SUM(VIBSUF), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_DIF_UF = (SELECT COALESCE(SUM(VDIF_IBSUF), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_DEVTRIB_UF = (SELECT COALESCE(SUM(VDEVTRIB_IBSUF), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_IBSMUN = (SELECT COALESCE(SUM(VIBSMUN), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_DIF_MUN = (SELECT COALESCE(SUM(VDIF_IBSMUN), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_DEVTRIB_MUN = (SELECT COALESCE(SUM(VDEVTRIB_IBSMUN), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CBS = (SELECT COALESCE(SUM(VCBS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_DIF_CBS = (SELECT COALESCE(SUM(VDIF_CBS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_DEVTRIB_CBS = (SELECT COALESCE(SUM(VDEVTRIB_CBS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_IBSMONO = (SELECT COALESCE(SUM(VIBS_MONO), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CBSMONO = (SELECT COALESCE(SUM(VCBS_MONO), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_IBSMONO_RETEN = (SELECT COALESCE(SUM(VIBS_MONO_RETEN), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CBSMONO_RETEN = (SELECT COALESCE(SUM(VCBS_MONO_RETEN), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_IBSMONO_RET = (SELECT COALESCE(SUM(VIBS_MONO_RET), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CBSMONO_RET = (SELECT COALESCE(SUM(VCBS_MONO_RET), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_IBS_ESTCRED = (SELECT COALESCE(SUM(VIBS_ESTCRED), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CBS_ESTCRED = (SELECT COALESCE(SUM(VCBS_ESTCRED), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CREDPRES_CBS = (SELECT COALESCE(SUM(VCREDPRES_CBS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CREDPRES_COND_SUS_CBS = (SELECT COALESCE(SUM(VCREDPRES_COND_SUS_CBS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CREDPRES_IBS = (SELECT COALESCE(SUM(VCREDPRES_IBS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
            '  TOTAL_CREDPRES_COND_SUS_IBS = (SELECT COALESCE(SUM(VCREDPRES_COND_SUS_IBS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA)';

    { ===== Totalizador do Imposto Seletivo (IS) =====
      Gravado somente se as colunas ja existirem no banco
      (ver script criar_campos_is_firebird.sql). }
    vComISTot := ColunaExiste('NFE_MASTER', 'TOTAL_IS') and
                 ColunaExiste('NFE_DETALHES', 'VIS');
    if vComISTot then
      vSQL := vSQL + ', ' +
              '  TOTAL_IS = (SELECT COALESCE(SUM(VIS), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA)';

    vComAjusteTot := ColunaExiste('NFE_MASTER', 'TOTAL_IBS_AJUSTE') and
                     ColunaExiste('NFE_MASTER', 'TOTAL_CBS_AJUSTE') and
                     ColunaExiste('NFE_MASTER', 'TOTAL_IBSUF_AJUSTE') and
                     ColunaExiste('NFE_MASTER', 'TOTAL_IBSMUN_AJUSTE') and
                     ColunaExiste('NFE_DETALHES', 'VIBS_AJUSTE') and
                     ColunaExiste('NFE_DETALHES', 'VCBS_AJUSTE') and
                     ColunaExiste('NFE_DETALHES', 'VIBSUF_AJUSTE') and
                     ColunaExiste('NFE_DETALHES', 'VIBSMUN_AJUSTE');
    if vComAjusteTot then
      vSQL := vSQL + ', ' +
              '  TOTAL_IBS_AJUSTE = (SELECT COALESCE(SUM(VIBS_AJUSTE), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
              '  TOTAL_CBS_AJUSTE = (SELECT COALESCE(SUM(VCBS_AJUSTE), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
              '  TOTAL_IBSUF_AJUSTE = (SELECT COALESCE(SUM(VIBSUF_AJUSTE), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA), ' +
              '  TOTAL_IBSMUN_AJUSTE = (SELECT COALESCE(SUM(VIBSMUN_AJUSTE), 0) FROM NFE_DETALHES WHERE ID_NOTA = :ID_NOTA)';

    vSQL := vSQL + ' ' +
            'WHERE ID_NOTA = :ID_NOTA';

    FQuery.SQL.Clear;
    FQuery.SQL.Add(vSQL);
    FQuery.ParamByName('ID_NOTA').AsInteger := ANumNota;

    // Executar UPDATE
    FQuery.ExecSQL;

  except
    on E: Exception do
      raise Exception.Create('Erro ao atualizar totalizadores de reforma IBS/CBS: ' + E.Message);
  end;
end;

end.

