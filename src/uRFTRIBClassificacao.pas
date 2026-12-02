unit uRFTRIBClassificacao;

interface

uses
  System.SysUtils,
  uRFTRIBDecimal,
  uRFTRIBRepositorio;

type
  ERFTRIBClassificacao = class(Exception);
  ERFTRIBClassificacaoNaoEncontrada = class(ERFTRIBClassificacao);
  ERFTRIBAliquotaNaoEncontrada = class(ERFTRIBClassificacao);
  ERFTRIBReducaoNaoEncontrada = class(ERFTRIBClassificacao);

  TRFTRIBClassificacao = record
    ID: Int64;
    Codigo: string;
    CST: string;
    TipoAliquota: string;
    PermiteIBSCBS: Boolean;
    PermiteReducao: Boolean;
  end;

  TRFTRIBDiferimento = record
    TemDiferimento: Boolean;
    Percentual: TRFTRIBDecimal;
    ExpressaoValor: string;
  end;

  TRFTRIBClassificacaoService = class
  private
    FRepositorio: TRFTRIBRepositorio;
    function DataSQL(AData: TDateTime): string;
    function LerAliquotaReferencia(
      const AValor: string;
      ATributoId: Int64;
      const AData: string): TRFTRIBDecimal;
  public
    constructor Create(ARepositorio: TRFTRIBRepositorio);
    function BuscarPorCodigo(
      const ACodigo: string;
      ATributoId: Int64;
      AData: TDateTime): TRFTRIBClassificacao;
    function BuscarCodigoPorNCM(
      const ANCM: string;
      AData: TDateTime): string;
    function BuscarPercentualReducao(
      const ACodigo: string;
      ATributoId: Int64;
      AData: TDateTime): TRFTRIBDecimal;
    function BuscarDiferimento(
      const ACodigo: string;
      AData: TDateTime): TRFTRIBDiferimento;
    function BuscarAliquotaReferenciaPercentual(
      ATributoId: Int64;
      AData: TDateTime): TRFTRIBDecimal;
    function BuscarAliquotaAplicavelPercentual(
      ATributoId: Int64;
      const AUF: string;
      AMunicipioId: Int64;
      AData: TDateTime): TRFTRIBDecimal;
  end;

implementation

uses
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uRFTRIBAvaliadorExpressao;

constructor TRFTRIBClassificacaoService.Create(
  ARepositorio: TRFTRIBRepositorio);
begin
  inherited Create;
  if not Assigned(ARepositorio) then
    raise ERFTRIBClassificacao.Create(
      'O repositorio de regras nao foi informado.');
  FRepositorio := ARepositorio;
end;

function TRFTRIBClassificacaoService.DataSQL(AData: TDateTime): string;
begin
  if AData <= 0 then
    raise ERFTRIBClassificacao.Create(
      'A data de referencia e invalida.');
  Result := FormatDateTime('yyyy-mm-dd', AData);
end;

function TRFTRIBClassificacaoService.BuscarPorCodigo(
  const ACodigo: string;
  ATributoId: Int64;
  AData: TDateTime): TRFTRIBClassificacao;
var
  LQuery: TFDQuery;
  LCodigo: string;
  LData: string;
begin
  LCodigo := Trim(ACodigo);
  if LCodigo = '' then
    raise ERFTRIBClassificacao.Create(
      'O codigo cClassTrib nao foi informado.');
  if ATributoId <= 0 then
    raise ERFTRIBClassificacao.Create(
      'O identificador do tributo e invalido.');
  LData := DataSQL(AData);

  LQuery := FRepositorio.NovaConsulta(
    'SELECT ct.CLTR_ID, ct.CLTR_CD, ct.CLTR_TIPO_ALIQUOTA, ' +
    'st.SITR_CD, st.SITR_IND_GIBSCBS, st.SITR_IND_GRED ' +
    'FROM CLASSIFICACAO_TRIBUTARIA ct ' +
    'JOIN SITUACAO_TRIBUTARIA st ON ct.CLTR_SITR_ID = st.SITR_ID ' +
    'JOIN TRIBUTO_SITUACAO_TRIBUTARIA tst ON tst.TRST_SITR_ID = st.SITR_ID ' +
    'JOIN TRIBUTO tb ON tst.TRST_TBTO_ID = tb.TBTO_ID ' +
    'WHERE ct.CLTR_CD = :codigo ' +
    'AND tb.TBTO_ID = :tributo ' +
    'AND ct.CLTR_INICIO_VIGENCIA <= :data_ct_ini ' +
    'AND (ct.CLTR_FIM_VIGENCIA IS NULL OR ' +
    'ct.CLTR_FIM_VIGENCIA >= :data_ct_fim) ' +
    'AND st.SITR_INICIO_VIGENCIA <= :data_st_ini ' +
    'AND (st.SITR_FIM_VIGENCIA IS NULL OR ' +
    'st.SITR_FIM_VIGENCIA >= :data_st_fim) ' +
    'AND tst.TRST_INICIO_VIGENCIA <= :data_tst_ini ' +
    'AND (tst.TRST_FIM_VIGENCIA IS NULL OR ' +
    'tst.TRST_FIM_VIGENCIA >= :data_tst_fim) ' +
    'AND tb.TBTO_INICIO_VIGENCIA <= :data_tb_ini ' +
    'AND (tb.TBTO_FIM_VIGENCIA IS NULL OR ' +
    'tb.TBTO_FIM_VIGENCIA >= :data_tb_fim)');
  try
    LQuery.ParamByName('codigo').AsString := LCodigo;
    LQuery.ParamByName('tributo').AsLargeInt := ATributoId;
    LQuery.ParamByName('data_ct_ini').AsString := LData;
    LQuery.ParamByName('data_ct_fim').AsString := LData;
    LQuery.ParamByName('data_st_ini').AsString := LData;
    LQuery.ParamByName('data_st_fim').AsString := LData;
    LQuery.ParamByName('data_tst_ini').AsString := LData;
    LQuery.ParamByName('data_tst_fim').AsString := LData;
    LQuery.ParamByName('data_tb_ini').AsString := LData;
    LQuery.ParamByName('data_tb_fim').AsString := LData;
    LQuery.Open;
    if LQuery.Eof then
      raise ERFTRIBClassificacaoNaoEncontrada.CreateFmt(
        'Classificacao %s nao encontrada para o tributo %d em %s.',
        [LCodigo, ATributoId, LData]);

    if LQuery.FieldByName('SITR_IND_GIBSCBS').IsNull or
      LQuery.FieldByName('SITR_IND_GRED').IsNull then
      raise ERFTRIBClassificacao.CreateFmt(
        'Indicadores da situacao tributaria da classificacao %s estao vazios.',
        [LCodigo]);

    Result.ID := LQuery.FieldByName('CLTR_ID').AsLargeInt;
    Result.Codigo := LQuery.FieldByName('CLTR_CD').AsString;
    Result.CST := LQuery.FieldByName('SITR_CD').AsString;
    Result.TipoAliquota :=
      LQuery.FieldByName('CLTR_TIPO_ALIQUOTA').AsString;
    if Trim(Result.TipoAliquota) = '' then
      raise ERFTRIBClassificacao.CreateFmt(
        'Tipo de aliquota vazio para a classificacao %s.', [LCodigo]);
    Result.PermiteIBSCBS :=
      LQuery.FieldByName('SITR_IND_GIBSCBS').AsInteger <> 0;
    Result.PermiteReducao :=
      LQuery.FieldByName('SITR_IND_GRED').AsInteger <> 0;

    LQuery.Next;
    if not LQuery.Eof then
      raise ERFTRIBClassificacao.CreateFmt(
        'Mais de uma classificacao %s esta vigente para o tributo %d em %s.',
        [LCodigo, ATributoId, LData]);
  finally
    LQuery.Free;
  end;
end;

function TRFTRIBClassificacaoService.BuscarCodigoPorNCM(
  const ANCM: string;
  AData: TDateTime): string;
var
  LQuery: TFDQuery;
  LNCM: string;
  LData: string;
  I: Integer;
begin
  LNCM := Trim(ANCM);
  if Length(LNCM) <> 8 then
    raise ERFTRIBClassificacao.Create(
      'O NCM deve conter exatamente oito digitos para resolver a classificacao.');
  for I := 1 to Length(LNCM) do
    if not CharInSet(LNCM[I], ['0'..'9']) then
      raise ERFTRIBClassificacao.Create(
        'O NCM deve conter somente digitos para resolver a classificacao.');
  LData := DataSQL(AData);

  LQuery := FRepositorio.NovaConsulta(
    'SELECT DISTINCT ct.CLTR_CD ' +
    'FROM NCM_APLICAVEL na ' +
    'JOIN CLASSIFICACAO_TRIBUTARIA ct ON ct.CLTR_ID = na.NCMA_CLTR_ID ' +
    'WHERE na.NCMA_NCM_CD = :ncm ' +
    'AND na.NCMA_INICIO_VIGENCIA <= :data_na_ini ' +
    'AND (na.NCMA_FIM_VIGENCIA IS NULL OR ' +
    'na.NCMA_FIM_VIGENCIA >= :data_na_fim) ' +
    'AND ct.CLTR_INICIO_VIGENCIA <= :data_ct_ini ' +
    'AND (ct.CLTR_FIM_VIGENCIA IS NULL OR ' +
    'ct.CLTR_FIM_VIGENCIA >= :data_ct_fim)');
  try
    LQuery.ParamByName('ncm').AsString := LNCM;
    LQuery.ParamByName('data_na_ini').AsString := LData;
    LQuery.ParamByName('data_na_fim').AsString := LData;
    LQuery.ParamByName('data_ct_ini').AsString := LData;
    LQuery.ParamByName('data_ct_fim').AsString := LData;
    LQuery.Open;
    if LQuery.Eof then
      raise ERFTRIBClassificacaoNaoEncontrada.CreateFmt(
        'Nenhuma classificacao vigente encontrada para o NCM %s em %s.',
        [LNCM, LData]);
    Result := Trim(LQuery.FieldByName('CLTR_CD').AsString);
    if Result = '' then
      raise ERFTRIBClassificacao.CreateFmt(
        'A classificacao vigente do NCM %s esta vazia em %s.',
        [LNCM, LData]);

    LQuery.Next;
    if not LQuery.Eof then
      raise ERFTRIBClassificacao.CreateFmt(
        'Mais de uma classificacao vigente foi encontrada para o NCM %s em %s; informe cClassTrib explicitamente.',
        [LNCM, LData]);
  finally
    LQuery.Free;
  end;
end;

function TRFTRIBClassificacaoService.BuscarPercentualReducao(
  const ACodigo: string;
  ATributoId: Int64;
  AData: TDateTime): TRFTRIBDecimal;
var
  LClassificacao: TRFTRIBClassificacao;
  LQuery: TFDQuery;
  LData: string;
begin
  LClassificacao := BuscarPorCodigo(ACodigo, ATributoId, AData);
  if not LClassificacao.PermiteReducao then
    raise ERFTRIBClassificacao.CreateFmt(
      'A classificacao %s nao permite reducao para o tributo %d.',
      [Trim(ACodigo), ATributoId]);

  LData := DataSQL(AData);
  LQuery := FRepositorio.NovaConsulta(
    'SELECT CAST(PERE_VALOR AS TEXT) AS PERCENTUAL ' +
    'FROM PERCENTUAL_REDUCAO ' +
    'WHERE PERE_CLTR_ID = :classificacao ' +
    'AND PERE_TBTO_ID = :tributo ' +
    'AND PERE_INICIO_VIGENCIA <= :data_inicio ' +
    'AND (PERE_FIM_VIGENCIA IS NULL OR PERE_FIM_VIGENCIA >= :data_fim)');
  try
    LQuery.ParamByName('classificacao').AsLargeInt := LClassificacao.ID;
    LQuery.ParamByName('tributo').AsLargeInt := ATributoId;
    LQuery.ParamByName('data_inicio').AsString := LData;
    LQuery.ParamByName('data_fim').AsString := LData;
    LQuery.Open;
    if LQuery.Eof then
      raise ERFTRIBReducaoNaoEncontrada.CreateFmt(
        'Reducao nao encontrada para a classificacao %s, tributo %d e data %s.',
        [Trim(ACodigo), ATributoId, LData]);
    if LQuery.FieldByName('PERCENTUAL').IsNull then
      raise ERFTRIBReducaoNaoEncontrada.CreateFmt(
        'Reducao vazia para a classificacao %s, tributo %d e data %s.',
        [Trim(ACodigo), ATributoId, LData]);

    Result := TRFTRIBDecimalUtil.DeTextoExato(
      LQuery.FieldByName('PERCENTUAL').AsString);
    if TRFTRIBDecimalUtil.Menor(Result, TRFTRIBDecimalUtil.Zero) or
      TRFTRIBDecimalUtil.Maior(
        Result, TRFTRIBDecimalUtil.DeInteiro(100)) then
      raise ERFTRIBClassificacao.CreateFmt(
        'Reducao fora do intervalo de 0 a 100 para a classificacao %s e tributo %d.',
        [Trim(ACodigo), ATributoId]);

    LQuery.Next;
    if not LQuery.Eof then
      raise ERFTRIBClassificacao.CreateFmt(
        'Mais de uma reducao esta vigente para a classificacao %s, tributo %d e data %s.',
        [Trim(ACodigo), ATributoId, LData]);
  finally
    LQuery.Free;
  end;
end;

function TRFTRIBClassificacaoService.BuscarDiferimento(
  const ACodigo: string;
  AData: TDateTime): TRFTRIBDiferimento;
var
  LQuery: TFDQuery;
  LCodigo: string;
  LData: string;
  LExpressaoPercentual: string;
  LPercentual: TRFTRIBDecimal;
begin
  Result := Default(TRFTRIBDiferimento);
  Result.Percentual := TRFTRIBDecimalUtil.Zero;
  LCodigo := Trim(ACodigo);
  if LCodigo = '' then
    raise ERFTRIBClassificacao.Create(
      'O codigo cClassTrib nao foi informado para resolver o diferimento.');
  LData := DataSQL(AData);

  LQuery := FRepositorio.NovaConsulta(
    'SELECT COUNT(DISTINCT CLTR_ID) AS TOTAL ' +
    'FROM CLASSIFICACAO_TRIBUTARIA ' +
    'WHERE CLTR_CD = :codigo ' +
    'AND CLTR_INICIO_VIGENCIA <= :data_inicio ' +
    'AND (CLTR_FIM_VIGENCIA IS NULL OR CLTR_FIM_VIGENCIA >= :data_fim)');
  try
    LQuery.ParamByName('codigo').AsString := LCodigo;
    LQuery.ParamByName('data_inicio').AsString := LData;
    LQuery.ParamByName('data_fim').AsString := LData;
    LQuery.Open;
    if LQuery.FieldByName('TOTAL').AsLargeInt = 0 then
      raise ERFTRIBClassificacaoNaoEncontrada.CreateFmt(
        'Classificacao %s nao encontrada em %s.', [LCodigo, LData]);
  finally
    LQuery.Free;
  end;

  LQuery := FRepositorio.NovaConsulta(
    'SELECT DISTINCT tt.TRTR_EXPRESSAO_PERCENTUAL_DIFERIMENTO, ' +
    'tt.TRTR_EXPRESSAO_VALOR_DIFERIMENTO ' +
    'FROM CLASSIFICACAO_TRIBUTARIA ct ' +
    'JOIN TRATAMENTO_CLASSIFICACAO tc ON tc.TRCL_CLTR_ID = ct.CLTR_ID ' +
    'JOIN TRATAMENTO_TRIBUTARIO tt ON tt.TRTR_ID = tc.TRCL_TRTR_ID ' +
    'WHERE ct.CLTR_CD = :codigo ' +
    'AND ct.CLTR_INICIO_VIGENCIA <= :data_ct_inicio ' +
    'AND (ct.CLTR_FIM_VIGENCIA IS NULL OR ' +
    'ct.CLTR_FIM_VIGENCIA >= :data_ct_fim) ' +
    'AND tc.TRCL_INICIO_VIGENCIA <= :data_tc_inicio ' +
    'AND (tc.TRCL_FIM_VIGENCIA IS NULL OR ' +
    'tc.TRCL_FIM_VIGENCIA >= :data_tc_fim) ' +
    'AND tt.TRTR_INICIO_VIGENCIA <= :data_tt_inicio ' +
    'AND (tt.TRTR_FIM_VIGENCIA IS NULL OR ' +
    'tt.TRTR_FIM_VIGENCIA >= :data_tt_fim) ' +
    'AND (tt.TRTR_EXPRESSAO_PERCENTUAL_DIFERIMENTO IS NOT NULL OR ' +
    'tt.TRTR_EXPRESSAO_VALOR_DIFERIMENTO IS NOT NULL)');
  try
    LQuery.ParamByName('codigo').AsString := LCodigo;
    LQuery.ParamByName('data_ct_inicio').AsString := LData;
    LQuery.ParamByName('data_ct_fim').AsString := LData;
    LQuery.ParamByName('data_tc_inicio').AsString := LData;
    LQuery.ParamByName('data_tc_fim').AsString := LData;
    LQuery.ParamByName('data_tt_inicio').AsString := LData;
    LQuery.ParamByName('data_tt_fim').AsString := LData;
    LQuery.Open;
    if LQuery.Eof then
      Exit;

    if LQuery.FieldByName(
      'TRTR_EXPRESSAO_PERCENTUAL_DIFERIMENTO').IsNull or
      LQuery.FieldByName('TRTR_EXPRESSAO_VALOR_DIFERIMENTO').IsNull then
      raise ERFTRIBClassificacao.CreateFmt(
        'O tratamento de diferimento da classificacao %s esta incompleto.',
        [LCodigo]);

    LExpressaoPercentual := Trim(
      LQuery.FieldByName(
        'TRTR_EXPRESSAO_PERCENTUAL_DIFERIMENTO').AsString);
    Result.ExpressaoValor := Trim(
      LQuery.FieldByName('TRTR_EXPRESSAO_VALOR_DIFERIMENTO').AsString);
    if (LExpressaoPercentual = '') or (Result.ExpressaoValor = '') then
      raise ERFTRIBClassificacao.CreateFmt(
        'O tratamento de diferimento da classificacao %s possui expressao vazia.',
        [LCodigo]);

    LPercentual := TRFTRIBAvaliadorExpressao.Avaliar(
      LExpressaoPercentual, nil);
    Result.Percentual := TRFTRIBDecimalUtil.MultiplicarExato(
      LPercentual, TRFTRIBDecimalUtil.DeInteiro(100));
    if TRFTRIBDecimalUtil.Menor(
      Result.Percentual, TRFTRIBDecimalUtil.Zero) or
      TRFTRIBDecimalUtil.Maior(
        Result.Percentual, TRFTRIBDecimalUtil.DeInteiro(100)) then
      raise ERFTRIBClassificacao.CreateFmt(
        'Percentual de diferimento fora do intervalo 0 a 100 para a classificacao %s.',
        [LCodigo]);

    Result.TemDiferimento := True;
    LQuery.Next;
    if not LQuery.Eof then
      raise ERFTRIBClassificacao.CreateFmt(
        'Mais de um tratamento de diferimento esta vigente para a classificacao %s em %s.',
        [LCodigo, LData]);
  finally
    LQuery.Free;
  end;
end;

function TRFTRIBClassificacaoService.LerAliquotaReferencia(
  const AValor: string;
  ATributoId: Int64;
  const AData: string): TRFTRIBDecimal;
begin
  if Trim(AValor) = '' then
    raise ERFTRIBAliquotaNaoEncontrada.CreateFmt(
      'Aliquota de referencia nao encontrada para o tributo %d em %s.',
      [ATributoId, AData]);
  Result := TRFTRIBDecimalUtil.DeTextoExato(AValor);
  if TRFTRIBDecimalUtil.Menor(Result, TRFTRIBDecimalUtil.Zero) then
    raise ERFTRIBClassificacao.Create(
      'A aliquota de referencia nao pode ser negativa.');
end;

function TRFTRIBClassificacaoService.BuscarAliquotaReferenciaPercentual(
  ATributoId: Int64;
  AData: TDateTime): TRFTRIBDecimal;
var
  LQuery: TFDQuery;
  LData: string;
begin
  if ATributoId <= 0 then
    raise ERFTRIBClassificacao.Create(
      'O identificador do tributo e invalido.');
  LData := DataSQL(AData);
  LQuery := FRepositorio.NovaConsulta(
    'SELECT CAST(ALRE_VALOR AS TEXT) AS ALRE_VALOR ' +
    'FROM ALIQUOTA_REFERENCIA ' +
    'WHERE ALRE_TBTO_ID = :tributo ' +
    'AND ALRE_INICIO_VIGENCIA <= :data_inicio ' +
    'AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= :data_fim)');
  try
    LQuery.ParamByName('tributo').AsLargeInt := ATributoId;
    LQuery.ParamByName('data_inicio').AsString := LData;
    LQuery.ParamByName('data_fim').AsString := LData;
    LQuery.Open;
    if LQuery.Eof then
      raise ERFTRIBAliquotaNaoEncontrada.CreateFmt(
        'Aliquota de referencia nao encontrada para o tributo %d em %s.',
        [ATributoId, LData]);
    if LQuery.FieldByName('ALRE_VALOR').IsNull then
      raise ERFTRIBAliquotaNaoEncontrada.CreateFmt(
        'Aliquota de referencia vazia para o tributo %d em %s.',
        [ATributoId, LData]);

    Result := LerAliquotaReferencia(
      LQuery.FieldByName('ALRE_VALOR').AsString, ATributoId, LData);
    LQuery.Next;
    if not LQuery.Eof then
      raise ERFTRIBClassificacao.CreateFmt(
        'Mais de uma aliquota de referencia esta vigente para o tributo %d em %s.',
        [ATributoId, LData]);
  finally
    LQuery.Free;
  end;
end;

function TRFTRIBClassificacaoService.BuscarAliquotaAplicavelPercentual(
  ATributoId: Int64;
  const AUF: string;
  AMunicipioId: Int64;
  AData: TDateTime): TRFTRIBDecimal;
var
  LQuery: TFDQuery;
  LQueryUF: TFDQuery;
  LData: string;
  LUF: string;
  LUFId: Int64;
  LValorReferencia: TRFTRIBDecimal;
  LValorPadrao: TRFTRIBDecimal;
  LFormaAplicacao: string;
  LTemValorPadrao: Boolean;
  LTemFormaAplicacao: Boolean;
begin
  if ATributoId <= 0 then
    raise ERFTRIBClassificacao.Create(
      'O identificador do tributo e invalido.');
  if AMunicipioId < 0 then
    raise ERFTRIBClassificacao.Create(
      'O identificador do municipio nao pode ser negativo.');
  LData := DataSQL(AData);
  LUF := Trim(AUF);
  LUFId := 0;

  if LUF <> '' then
  begin
    LQueryUF := FRepositorio.NovaConsulta(
      'SELECT UF_CD FROM UF WHERE UPPER(UF_SIGLA) = UPPER(:sigla)');
    try
      LQueryUF.ParamByName('sigla').AsString := LUF;
      LQueryUF.Open;
      if LQueryUF.Eof then
        raise ERFTRIBClassificacao.CreateFmt(
          'UF %s nao encontrada na base de regras.', [LUF]);
      LUFId := LQueryUF.FieldByName('UF_CD').AsLargeInt;
      LQueryUF.Next;
      if not LQueryUF.Eof then
        raise ERFTRIBClassificacao.CreateFmt(
          'A sigla da UF %s esta duplicada na base de regras.', [LUF]);
    finally
      LQueryUF.Free;
    end;
  end;

  LQuery := FRepositorio.NovaConsulta(
    'SELECT CAST(r.ALRE_VALOR AS TEXT) AS VALOR_REFERENCIA, ' +
    'CAST(p.ALPA_VALOR AS TEXT) AS VALOR_PADRAO, ' +
    'p.ALPA_FORMA_APLICACAO AS FORMA_APLICACAO ' +
    'FROM ALIQUOTA_REFERENCIA r ' +
    'LEFT JOIN ALIQUOTA_PADRAO p ON p.ALPA_ALRE_ID = r.ALRE_ID ' +
    'AND ((:municipio_nulo = 1 AND p.ALPA_MUNI_CD IS NULL) OR ' +
    '(:municipio_nulo = 0 AND p.ALPA_MUNI_CD = :municipio)) ' +
    'AND ((:uf_nula = 1 AND p.ALPA_UF_CD IS NULL) OR ' +
    '(:uf_nula = 0 AND p.ALPA_UF_CD = :uf)) ' +
    'AND p.ALPA_INICIO_VIGENCIA <= :data_padrao_inicio ' +
    'AND (p.ALPA_FIM_VIGENCIA IS NULL OR ' +
    'p.ALPA_FIM_VIGENCIA >= :data_padrao_fim) ' +
    'WHERE r.ALRE_TBTO_ID = :tributo ' +
    'AND r.ALRE_INICIO_VIGENCIA <= :data_referencia_inicio ' +
    'AND (r.ALRE_FIM_VIGENCIA IS NULL OR ' +
    'r.ALRE_FIM_VIGENCIA >= :data_referencia_fim)');
  try
    LQuery.ParamByName('municipio_nulo').AsInteger :=
      Ord(AMunicipioId = 0);
    LQuery.ParamByName('municipio').AsLargeInt := AMunicipioId;
    LQuery.ParamByName('uf_nula').AsInteger := Ord(LUF = '');
    LQuery.ParamByName('uf').AsLargeInt := LUFId;
    LQuery.ParamByName('data_padrao_inicio').AsString := LData;
    LQuery.ParamByName('data_padrao_fim').AsString := LData;
    LQuery.ParamByName('tributo').AsLargeInt := ATributoId;
    LQuery.ParamByName('data_referencia_inicio').AsString := LData;
    LQuery.ParamByName('data_referencia_fim').AsString := LData;
    LQuery.Open;
    if LQuery.Eof then
      raise ERFTRIBAliquotaNaoEncontrada.CreateFmt(
        'Aliquota de referencia nao encontrada para o tributo %d em %s.',
        [ATributoId, LData]);
    if LQuery.FieldByName('VALOR_REFERENCIA').IsNull then
      raise ERFTRIBAliquotaNaoEncontrada.CreateFmt(
        'Aliquota de referencia vazia para o tributo %d em %s.',
        [ATributoId, LData]);

    LValorReferencia := LerAliquotaReferencia(
      LQuery.FieldByName('VALOR_REFERENCIA').AsString, ATributoId, LData);
    LTemValorPadrao := not LQuery.FieldByName('VALOR_PADRAO').IsNull;
    LTemFormaAplicacao :=
      not LQuery.FieldByName('FORMA_APLICACAO').IsNull;

    if LTemValorPadrao <> LTemFormaAplicacao then
      raise ERFTRIBClassificacao.Create(
        'A aliquota padrao e sua forma de aplicacao devem estar definidas juntas.');

    if not LTemValorPadrao then
      Result := LValorReferencia
    else
    begin
      LValorPadrao := TRFTRIBDecimalUtil.DeTextoExato(
        LQuery.FieldByName('VALOR_PADRAO').AsString);
      if TRFTRIBDecimalUtil.Menor(
        LValorPadrao, TRFTRIBDecimalUtil.Zero) then
        raise ERFTRIBClassificacao.Create(
          'A aliquota padrao nao pode ser negativa.');

      LFormaAplicacao :=
        UpperCase(Trim(LQuery.FieldByName('FORMA_APLICACAO').AsString));
      if LFormaAplicacao = 'SUBSTITUICAO' then
        Result := LValorPadrao
      else if LFormaAplicacao = 'ACRESCIMO' then
        Result := TRFTRIBDecimalUtil.SomarExato(
          LValorReferencia, LValorPadrao)
      else if LFormaAplicacao = 'DECRESCIMO' then
        Result := TRFTRIBDecimalUtil.SubtrairExato(
          LValorReferencia, LValorPadrao)
      else
        raise ERFTRIBClassificacao.CreateFmt(
          'Forma de aplicacao da aliquota padrao desconhecida: %s.',
          [LFormaAplicacao]);

      if TRFTRIBDecimalUtil.Menor(
        Result, TRFTRIBDecimalUtil.Zero) then
        raise ERFTRIBClassificacao.Create(
          'A aliquota aplicavel nao pode ser negativa.');
    end;

    LQuery.Next;
    if not LQuery.Eof then
      raise ERFTRIBClassificacao.CreateFmt(
        'Mais de uma aliquota padrao esta vigente para o tributo %d em %s.',
        [ATributoId, LData]);
  finally
    LQuery.Free;
  end;
end;

end.
