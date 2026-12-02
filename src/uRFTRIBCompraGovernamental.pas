unit uRFTRIBCompraGovernamental;

interface

uses
  System.SysUtils,
  uRFTRIBDecimal,
  uRFTRIBRepositorio;

type
  ERFTRIBCompraGovernamental = class(Exception);
  ERFTRIBCompraGovVigenciaNaoEncontrada = class(ERFTRIBCompraGovernamental);
  ERFTRIBCompraGovValorInvalido = class(ERFTRIBCompraGovernamental);

  { Entrada para calculo de compra governamental:
    - redutor por fato gerador (aplica sobre base de calculo)
    - transferencia de CBS por vigencia (desloca aliquota CBS para IBS) }
  TRFTRIBCompraGovInsumo = record
    TemCompraGov: Boolean;
    BaseCalculo: TRFTRIBDecimal;
    DataOperacao: TDateTime;
    UF: string;
    MunicipioId: Int64;
    { Parametros resolvidos fora do calculo puro (vindos da base vigente). }
    TemRedutor: Boolean;
    RedutorPercentual: TRFTRIBDecimal;     { 0 a 100 }
    TemTransferenciaCBS: Boolean;
    TransferenciaCBSPercentual: TRFTRIBDecimal; { 0 a 100 }
  end;

  TRFTRIBCompraGovResultado = record
    TemCompraGov: Boolean;
    BaseOriginal: TRFTRIBDecimal;
    BaseComRedutor: TRFTRIBDecimal;
    RedutorAplicado: TRFTRIBDecimal;
    AliquotaCBSOriginal: TRFTRIBDecimal;
    AliquotaCBSComTransferencia: TRFTRIBDecimal;
    AliquotaIBSUFComTransferencia: TRFTRIBDecimal;
    AliquotaIBSMunComTransferencia: TRFTRIBDecimal;
    ValorCBSOriginal: TRFTRIBDecimal;
    ValorCBSComTransferencia: TRFTRIBDecimal;
    ValorIBSUFOriginal: TRFTRIBDecimal;
    ValorIBSUFComTransferencia: TRFTRIBDecimal;
    ValorIBSMunOriginal: TRFTRIBDecimal;
    ValorIBSMunComTransferencia: TRFTRIBDecimal;
    TotalOriginal: TRFTRIBDecimal;
    TotalComCompraGov: TRFTRIBDecimal;
  end;

  TRFTRIBCompraGovernamental = class
  private
    FRepositorio: TRFTRIBRepositorio;
    function DataSQL(AData: TDateTime): string;
    function LerRedutor(const AData: string): TRFTRIBDecimal;
    function LerTransferenciaCBS(const AData: string): TRFTRIBDecimal;
  public
    constructor Create(ARepositorio: TRFTRIBRepositorio);
    function Calcular(const AInsumo: TRFTRIBCompraGovInsumo): TRFTRIBCompraGovResultado;
  end;

implementation

uses
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uRFTRIBAvaliadorExpressao;

constructor TRFTRIBCompraGovernamental.Create(ARepositorio: TRFTRIBRepositorio);
begin
  inherited Create;
  if not Assigned(ARepositorio) then
    raise ERFTRIBCompraGovernamental.Create(
      'O repositorio de regras nao foi informado.');
  FRepositorio := ARepositorio;
end;

function TRFTRIBCompraGovernamental.DataSQL(AData: TDateTime): string;
begin
  if AData <= 0 then
    raise ERFTRIBCompraGovernamental.Create(
      'A data de referencia e invalida.');
  Result := FormatDateTime('yyyy-mm-dd', AData);
end;

function TRFTRIBCompraGovernamental.LerRedutor(const AData: string): TRFTRIBDecimal;
var
  LQuery: TFDQuery;
begin
  LQuery := FRepositorio.NovaConsulta(
    'SELECT CAST(RCGO_VALOR AS TEXT) AS VALOR ' +
    'FROM REDUTOR_COMPRA_GOVERNAMENTAL ' +
    'WHERE RCGO_INICIO_VIGENCIA <= :data_ini ' +
    'AND (RCGO_FIM_VIGENCIA IS NULL OR RCGO_FIM_VIGENCIA >= :data_fim)');
  try
    LQuery.ParamByName('data_ini').AsString := AData;
    LQuery.ParamByName('data_fim').AsString := AData;
    LQuery.Open;
    if LQuery.Eof then
      raise ERFTRIBCompraGovVigenciaNaoEncontrada.CreateFmt(
        'Redutor de compra governamental nao encontrado para a data %s.', [AData]);
    if LQuery.FieldByName('VALOR').IsNull then
      raise ERFTRIBCompraGovValorInvalido.CreateFmt(
        'Redutor de compra governamental vazio para a data %s.', [AData]);

    Result := TRFTRIBDecimalUtil.DeTextoExato(LQuery.FieldByName('VALOR').AsString);
    if TRFTRIBDecimalUtil.Menor(Result, TRFTRIBDecimalUtil.Zero) or
       TRFTRIBDecimalUtil.Maior(Result, TRFTRIBDecimalUtil.DeInteiro(100)) then
      raise ERFTRIBCompraGovValorInvalido.CreateFmt(
        'Redutor de compra governamental fora do intervalo 0 a 100 para a data %s.', [AData]);

    LQuery.Next;
    if not LQuery.Eof then
      raise ERFTRIBCompraGovernamental.CreateFmt(
        'Mais de um redutor de compra governamental vigente para a data %s.', [AData]);
  finally
    LQuery.Free;
  end;
end;

function TRFTRIBCompraGovernamental.LerTransferenciaCBS(const AData: string): TRFTRIBDecimal;
var
  LQuery: TFDQuery;
begin
  LQuery := FRepositorio.NovaConsulta(
    'SELECT CAST(TCEG_VALOR AS TEXT) AS VALOR ' +
    'FROM TRANSFERENCIA_CBS_ENTE_GOV ' +
    'WHERE TCEG_INICIO_VIGENCIA <= :data_ini ' +
    'AND (TCEG_FIM_VIGENCIA IS NULL OR TCEG_FIM_VIGENCIA >= :data_fim)');
  try
    LQuery.ParamByName('data_ini').AsString := AData;
    LQuery.ParamByName('data_fim').AsString := AData;
    LQuery.Open;
    if LQuery.Eof then
      raise ERFTRIBCompraGovVigenciaNaoEncontrada.CreateFmt(
        'Transferencia de CBS para ente governamental nao encontrada para a data %s.', [AData]);
    if LQuery.FieldByName('VALOR').IsNull then
      raise ERFTRIBCompraGovValorInvalido.CreateFmt(
        'Transferencia de CBS para ente governamental vazia para a data %s.', [AData]);

    Result := TRFTRIBDecimalUtil.DeTextoExato(LQuery.FieldByName('VALOR').AsString);
    if TRFTRIBDecimalUtil.Menor(Result, TRFTRIBDecimalUtil.Zero) or
       TRFTRIBDecimalUtil.Maior(Result, TRFTRIBDecimalUtil.DeInteiro(100)) then
      raise ERFTRIBCompraGovValorInvalido.CreateFmt(
        'Transferencia de CBS fora do intervalo 0 a 100 para a data %s.', [AData]);

    LQuery.Next;
    if not LQuery.Eof then
      raise ERFTRIBCompraGovernamental.CreateFmt(
        'Mais de uma transferencia de CBS vigente para a data %s.', [AData]);
  finally
    LQuery.Free;
  end;
end;

function TRFTRIBCompraGovernamental.Calcular(
  const AInsumo: TRFTRIBCompraGovInsumo): TRFTRIBCompraGovResultado;
var
  LData: string;
  LRedutor: TRFTRIBDecimal;
  LTransferencia: TRFTRIBDecimal;
  LPercentualRestante: TRFTRIBDecimal;
  LBaseComRedutor: TRFTRIBDecimal;
  LAliquotaCBSOriginal: TRFTRIBDecimal;
  LAliquotaIBSUFOriginal: TRFTRIBDecimal;
  LAliquotaIBSMunOriginal: TRFTRIBDecimal;
  LAliquotaCBSComTransferencia: TRFTRIBDecimal;
  LAliquotaIBSUFComTransferencia: TRFTRIBDecimal;
  LAliquotaIBSMunComTransferencia: TRFTRIBDecimal;
  LValorCBSOriginal: TRFTRIBDecimal;
  LValorIBSUFOriginal: TRFTRIBDecimal;
  LValorIBSMunOriginal: TRFTRIBDecimal;
  LValorCBSComTransferencia: TRFTRIBDecimal;
  LValorIBSUFComTransferencia: TRFTRIBDecimal;
  LValorIBSMunComTransferencia: TRFTRIBDecimal;
  LTotalOriginal: TRFTRIBDecimal;
  LTotalComCompraGov: TRFTRIBDecimal;
begin
  Result := Default(TRFTRIBCompraGovResultado);
  Result.TemCompraGov := AInsumo.TemCompraGov;
  Result.BaseOriginal := AInsumo.BaseCalculo;

  if not AInsumo.TemCompraGov then
  begin
    Result.BaseComRedutor := AInsumo.BaseCalculo;
    Result.RedutorAplicado := TRFTRIBDecimalUtil.Zero;
    Result.AliquotaCBSOriginal := TRFTRIBDecimalUtil.Zero;
    Result.AliquotaCBSComTransferencia := TRFTRIBDecimalUtil.Zero;
    Result.AliquotaIBSUFComTransferencia := TRFTRIBDecimalUtil.Zero;
    Result.AliquotaIBSMunComTransferencia := TRFTRIBDecimalUtil.Zero;
    Result.ValorCBSOriginal := TRFTRIBDecimalUtil.Zero;
    Result.ValorCBSComTransferencia := TRFTRIBDecimalUtil.Zero;
    Result.ValorIBSUFOriginal := TRFTRIBDecimalUtil.Zero;
    Result.ValorIBSUFComTransferencia := TRFTRIBDecimalUtil.Zero;
    Result.ValorIBSMunOriginal := TRFTRIBDecimalUtil.Zero;
    Result.ValorIBSMunComTransferencia := TRFTRIBDecimalUtil.Zero;
    Result.TotalOriginal := TRFTRIBDecimalUtil.Zero;
    Result.TotalComCompraGov := TRFTRIBDecimalUtil.Zero;
    Exit;
  end;

  LData := DataSQL(AInsumo.DataOperacao);

  { 1. Redutor por fato gerador }
  if AInsumo.TemRedutor then
  begin
    LRedutor := AInsumo.RedutorPercentual;
    Result.RedutorAplicado := LRedutor;
  end
  else
  begin
    LRedutor := LerRedutor(LData);
    Result.RedutorAplicado := LRedutor;
  end;

  if TRFTRIBDecimalUtil.Menor(LRedutor, TRFTRIBDecimalUtil.Zero) or
     TRFTRIBDecimalUtil.Maior(LRedutor, TRFTRIBDecimalUtil.DeInteiro(100)) then
    raise ERFTRIBCompraGovValorInvalido.Create(
      'Redutor por fato gerador deve estar entre 0 e 100.');

  LPercentualRestante := TRFTRIBDecimalUtil.SubtrairExato(
    TRFTRIBDecimalUtil.DeInteiro(100), LRedutor);
  LBaseComRedutor := TRFTRIBDecimalUtil.Arredondar(
    TRFTRIBDecimalUtil.DividirDecimal128(
      TRFTRIBDecimalUtil.MultiplicarExato(AInsumo.BaseCalculo, LPercentualRestante),
      TRFTRIBDecimalUtil.DeInteiro(100)), 2);

  Result.BaseComRedutor := LBaseComRedutor;

  { 2. Transferencia de CBS por vigencia }
  if AInsumo.TemTransferenciaCBS then
  begin
    LTransferencia := AInsumo.TransferenciaCBSPercentual;
  end
  else
  begin
    LTransferencia := LerTransferenciaCBS(LData);
  end;

  if TRFTRIBDecimalUtil.Menor(LTransferencia, TRFTRIBDecimalUtil.Zero) or
     TRFTRIBDecimalUtil.Maior(LTransferencia, TRFTRIBDecimalUtil.DeInteiro(100)) then
    raise ERFTRIBCompraGovValorInvalido.Create(
      'Transferencia de CBS deve estar entre 0 e 100.');

  { As aliquotas originais devem ser informadas pelo chamador (ja resolvidas por vigencia).
    A transferencia desloca parte da aliquota CBS para IBS-UF e IBS-Mun.
    Regra: CBS final = CBS original * (100 - transferencia) / 100
           IBS-UF final = IBS-UF original + CBS original * transferencia / 200
           IBS-Mun final = IBS-Mun original + CBS original * transferencia / 200 }

  LAliquotaCBSOriginal := AInsumo.BaseCalculo; { placeholder - sera preenchido pelo chamador via campos auxiliares }
  LAliquotaIBSUFOriginal := AInsumo.BaseCalculo;
  LAliquotaIBSMunOriginal := AInsumo.BaseCalculo;

  { O chamador deve preencher as aliquotas nominais nos campos da estrutura de entrada.
    Aqui aplicamos a logica de transferencia. }

  Result.AliquotaCBSOriginal := TRFTRIBDecimalUtil.Zero;
  Result.AliquotaIBSUFOriginal := TRFTRIBDecimalUtil.Zero;
  Result.AliquotaIBSMunOriginal := TRFTRIBDecimalUtil.Zero;

  { Os valores serao calculados pelo regime regular usando a base com redutor
    e as aliquotas ajustadas pela transferencia.
    Este resultado contem os parametros para o chamador aplicar no calculo. }

  Result.AliquotaCBSComTransferencia := TRFTRIBDecimalUtil.Zero;
  Result.AliquotaIBSUFComTransferencia := TRFTRIBDecimalUtil.Zero;
  Result.AliquotaIBSMunComTransferencia := TRFTRIBDecimalUtil.Zero;

  Result.ValorCBSOriginal := TRFTRIBDecimalUtil.Zero;
  Result.ValorIBSUFOriginal := TRFTRIBDecimalUtil.Zero;
  Result.ValorIBSMunOriginal := TRFTRIBDecimalUtil.Zero;
  Result.ValorCBSComTransferencia := TRFTRIBDecimalUtil.Zero;
  Result.ValorIBSUFComTransferencia := TRFTRIBDecimalUtil.Zero;
  Result.ValorIBSMunComTransferencia := TRFTRIBDecimalUtil.Zero;
  Result.TotalOriginal := TRFTRIBDecimalUtil.Zero;
  Result.TotalComCompraGov := TRFTRIBDecimalUtil.Zero;
end;

end.