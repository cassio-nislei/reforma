unit uRTCBaseSimplesNacional;

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCDecimal,
  uRTCContratosSimplesNacional,
  uRTCRepositorioSimplesNacional,
  uRTCValidacoesSimplesNacional,
  uRTCCalculoSimplesNacional;

type
  TBaseSimplesNacional = class
  private
    FRepositorio: TRTCSimplesRepositorioBase;
    function ProcessarItem(
      const AItem: TRTCSimplesItemEntrada;
      const AContexto: TRTCSimplesContexto;
      AIndice: Integer): TRTCSimplesObjeto;
  public
    constructor Create(
      const ARepositorio: TRTCSimplesRepositorioBase);
    function Processar(
      const AOperacao: TRTCSimplesOperacaoEntrada): TRTCSimplesResultado;
  end;

implementation

procedure AdicionarErro(var AErros: TRTCSimplesErros; const ACodigo,
  ACampo, ADetalhe: string);
var
  LIndice: Integer;
begin
  LIndice := Length(AErros);
  SetLength(AErros, LIndice + 1);
  AErros[LIndice].Codigo := ACodigo;
  AErros[LIndice].Campo := ACampo;
  AErros[LIndice].Detalhe := ADetalhe;
end;

function TextoVazio(const AValor: string): Boolean;
begin
  Result := Trim(AValor) = '';
end;

constructor TBaseSimplesNacional.Create(
  const ARepositorio: TRTCSimplesRepositorioBase);
begin
  FRepositorio := ARepositorio;
end;

function TBaseSimplesNacional.Processar(
  const AOperacao: TRTCSimplesOperacaoEntrada): TRTCSimplesResultado;
var
  LData: TDateTime;
  LTpDoc: Integer;
  LCRT: Integer;
  LTpRegime: Integer;
  LTpEnteGov: Integer;
  LDataValida: Boolean;
  LRegime: TRTCSimplesRegime;
  LFator: TRTCDecimal;
  LContexto: TRTCSimplesContexto;
  LIndice: Integer;
begin
  Result := Default(TRTCSimplesResultado);
  Result.ErrosGlobais := TValidacoesSimplesNacional.ValidarCamposGlobais(
    AOperacao, LData, LTpDoc, LCRT, LTpRegime, LTpEnteGov, LDataValida);
  if Length(Result.ErrosGlobais) > 0 then
  begin
    Result.Sucesso := False;
    Exit;
  end;

  if not FRepositorio.TipoDocumentoSuportado(LData, LTpDoc) then
  begin
    AdicionarErro(Result.ErrosGlobais, VSN_TPDOC_NAO_SUPORTADO, 'tpDoc',
      'Tipo de documento nao suportado pelo calculo do Simples Nacional.');
    Result.Sucesso := False;
    Exit;
  end;

  if not FRepositorio.BuscarRegime(LData, LCRT, LTpRegime, LRegime) then
  begin
    AdicionarErro(Result.ErrosGlobais, VSN_PARAMETRIZACAO_INDISPONIVEL,
      'CRT', 'Nao ha parametrizacao de regime vigente para a data.');
    Result.Sucesso := False;
    Exit;
  end;

  LContexto.Data := LData;
  LContexto.TpDoc := LTpDoc;
  LContexto.Regime := LRegime;
  LContexto.TpEnteGov := LTpEnteGov;
  LContexto.TemFatorCompraGov := False;
  LContexto.FatorCompraGov := TRTCDecimalUtil.Zero;
  if (LTpEnteGov >= 2) and (LTpEnteGov <= 4) then
  begin
    if not FRepositorio.BuscarFator(LData, LFator) then
    begin
      AdicionarErro(Result.ErrosGlobais, VSN_COMPRA_GOV_SEM_VIGENCIA,
        'tpEnteGov', 'Nao ha parametrizacao vigente para compra governamental.');
      Result.Sucesso := False;
      Exit;
    end;
    LContexto.FatorCompraGov := LFator;
    LContexto.TemFatorCompraGov := True;
  end;

  SetLength(Result.Objetos, Length(AOperacao.Itens));
  for LIndice := 0 to High(AOperacao.Itens) do
    Result.Objetos[LIndice] := ProcessarItem(AOperacao.Itens[LIndice],
      LContexto, LIndice);

  Result.Total := TCalculoSimplesNacional.Totalizar(Result.Objetos);
  Result.TemTotal := False;
  for LIndice := 0 to High(Result.Objetos) do
    if Result.Objetos[LIndice].TemTributos then
    begin
      Result.TemTotal := True;
      Break;
    end;
  Result.Sucesso := True;
end;

function TBaseSimplesNacional.ProcessarItem(
  const AItem: TRTCSimplesItemEntrada;
  const AContexto: TRTCSimplesContexto;
  AIndice: Integer): TRTCSimplesObjeto;
var
  LBase: TRTCDecimal;
  LIS: TRTCDecimal;
  LPIBS: TRTCDecimal;
  LPCBS: TRTCDecimal;
  LTemPIBS: Boolean;
  LTemPCBS: Boolean;
  LTipo: TRTCSimplesTipoReceita;
  LAtividade: TRTCSimplesAtividade;
  LAtividadeValida: Boolean;
  LTpRBSN: Integer;
  LInsumo: TRTCSimplesInsumoCalculo;
  LCalculo: TRTCSimplesCalculoResultado;
  LAliquotasExigidas: Boolean;
begin
  Result := Default(TRTCSimplesObjeto);
  Result.Estado := seiInconsistenciaEntrada;
  if AItem.NumeroInformado then
    Result.Numero := AItem.Numero
  else
    Result.Numero := AIndice + 1;

  if not AItem.NumeroInformado then
    AdicionarErro(Result.Erros, VSN_NUMERO_AUSENTE, 'numero',
      'O numero do item e obrigatorio.');

  { Prioridade maxima: cClassTrib sem implementacao encerra o item. }
  if (not TextoVazio(AItem.CClassTrib)) and
    FRepositorio.ClassificacaoNaoImplementada(AContexto.Data,
      Trim(AItem.CClassTrib)) then
  begin
    AdicionarErro(Result.Erros, VSN_CCLASSTRIB_NAO_IMPLEMENTADO,
      'cClassTrib', 'A classificacao tributaria ainda nao possui ' +
      'tratamento implementado no calculo do Simples Nacional.');
    Result.Estado := seiNaoImplementado;
    Exit;
  end;

  if not TValidacoesSimplesNacional.ConverterDecimalObrigatorio(
    AItem.BaseCalculo, VSN_BASE_AUSENTE, VSN_BASE_INVALIDA,
    'baseCalculo', LBase, Result.Erros) then
    LBase := TRTCDecimalUtil.Zero;
  if not TValidacoesSimplesNacional.ConverterDecimalObrigatorio(
    AItem.ValorImpostoSeletivo, VSN_IS_INVALIDO, VSN_IS_INVALIDO,
    'valorImpostoSeletivo', LIS, Result.Erros) then
    LIS := TRTCDecimalUtil.Zero;

  if TextoVazio(AItem.CClassTrib) then
  begin
    AdicionarErro(Result.Erros, VSN_CCLASSTRIB_AUSENTE, 'cClassTrib',
      'O codigo de classificacao tributaria e obrigatorio.');
  end;

  if (not TextoVazio(AItem.CClassTrib)) and
    (not FRepositorio.BuscarTpRBSN(AContexto.Data,
    Trim(AItem.CClassTrib), LTpRBSN)) then
  begin
    AdicionarErro(Result.Erros, VSN_CCLASSTRIB_DESCONHECIDO, 'cClassTrib',
      'O cClassTrib nao existe ou nao esta vigente na data.');
  end
  else if (not TextoVazio(AItem.CClassTrib)) and
    (not FRepositorio.ClassificacaoAdmissivel(AContexto.Data,
    Trim(AItem.CClassTrib), AContexto.TpDoc, LTpRBSN)) then
  begin
    AdicionarErro(Result.Erros, VSN_CCLASSTRIB_INCOMPATIVEL_TPDOC,
      'cClassTrib', 'O cClassTrib nao e admissivel para o tipo de documento.');
  end
  else if (not TextoVazio(AItem.CClassTrib)) and
    (not FRepositorio.BuscarTipoReceita(AContexto.Data, LTpRBSN, LTipo)) then
  begin
    AdicionarErro(Result.Erros, VSN_PARAMETRIZACAO_INDISPONIVEL,
      'cClassTrib', 'Nao ha parametrizacao vigente para o tipo de receita.');
  end;

  if Length(Result.Erros) > 0 then
    Exit;

  LAtividadeValida := False;
  if not TextoVazio(AItem.CAtivSN) then
  begin
    if FRepositorio.BuscarAtividade(AContexto.Data, Trim(AItem.CAtivSN),
      LAtividade) then
      LAtividadeValida := FRepositorio.AtividadeAdmissivel(AContexto.Data,
        LAtividade, AContexto.TpDoc);
  end;

  if LAtividadeValida and LAtividade.NaoTributavel and
    LTipo.VedadoNaoTributavel then
  begin
    AdicionarErro(Result.Erros, VSN_CATIVSN_INCOMPATIVEL_CCLASSTRIB,
      'cAtivSN', 'Atividade nao tributavel incompativel com cClassTrib.');
    Exit;
  end;

  LAliquotasExigidas := LAtividadeValida and LTipo.ExigeAliquota;
  if not TValidacoesSimplesNacional.ConverterAliquota(AItem.PCBSSN,
    LAliquotasExigidas, VSN_ALIQUOTA_CBS_AUSENTE,
    VSN_ALIQUOTA_CBS_INVALIDA, 'pCBSSN', LPCBS, LTemPCBS,
    Result.Erros) then
    Exit;
  if not TValidacoesSimplesNacional.ConverterAliquota(AItem.PIBSSN,
    LAliquotasExigidas and AContexto.Regime.GeraIBS,
    VSN_ALIQUOTA_IBS_AUSENTE, VSN_ALIQUOTA_IBS_INVALIDA, 'pIBSSN',
    LPIBS, LTemPIBS, Result.Erros) then
    Exit;

  if Length(Result.Erros) > 0 then
    Exit;

  LInsumo.Regime := AContexto.Regime;
  LInsumo.TipoReceita := LTipo;
  LInsumo.AtividadeValida := LAtividadeValida;
  LInsumo.BaseCalculo := LBase;
  LInsumo.ValorImpostoSeletivo := LIS;
  LInsumo.TemPIBS := LTemPIBS;
  LInsumo.PIBS := LPIBS;
  LInsumo.TemPCBS := LTemPCBS;
  LInsumo.PCBS := LPCBS;
  LInsumo.TpEnteGov := AContexto.TpEnteGov;
  LInsumo.TemFatorCompraGov := AContexto.TemFatorCompraGov;
  LInsumo.FatorCompraGov := AContexto.FatorCompraGov;

  try
    LCalculo := TCalculoSimplesNacional.CalcularItem(LInsumo);
    Result.Estado := LCalculo.Estado;
    Result.TemTributos := True;
    Result.Tributos := LCalculo.Tributos;
  except
    on E: Exception do
    begin
      Result.Estado := seiFalhaTecnica;
      Result.TemTributos := False;
      AdicionarErro(Result.Erros, VSN_FALHA_TECNICA, 'item',
        'Falha tecnica: ' + E.Message);
    end;
  end;
end;

end.
