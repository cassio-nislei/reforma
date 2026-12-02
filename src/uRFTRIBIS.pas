unit uRFTRIBIS;

interface

uses
  System.SysUtils,
  System.DateUtils,
  System.Generics.Collections,
  Data.DB,
  uRFTRIBDecimal,
  uRFTRIBRepositorio,
  uRFTRIBValidacao;

type
  ERFTRIBIS = class(Exception);
  ERFTRIBISEntradaInvalida = class(ERFTRIBIS);
  ERFTRBISConfiguracaoAusente = class(ERFTRIBIS);

  TRFTRIBISParametros = record
    NCM: string;
    CClassTrib: string;
    Data: TDateTime;
    BaseCalculo: TRFTRIBDecimal;
    Quantidade: TRFTRIBDecimal;
    QuantidadeIS: TRFTRIBDecimal;
    UnidadeIS: string;
    AliquotaAdValoremInformada: TRFTRIBDecimal;
    AliquotaAdRemInformada: TRFTRIBDecimal;
    GrupoISInformado: Boolean;
    TpDoc: Integer;
  end;

  TRFTRIBISResultado = record
    TemIS: Boolean;
    CSTIS: string;
    CClassTribIS: string;
    VBCIS: TRFTRIBDecimal;
    PIS: TRFTRIBDecimal;
    AdRemIS: TRFTRIBDecimal;
    QTrib: TRFTRIBDecimal;
    UTrib: string;
    VIS: TRFTRIBDecimal;
    Validacoes: TRFTRIBValidacoes;
    procedure Clear;
  end;

  TRFTRIBISService = class
  private
    FRepositorio: TRFTRIBRepositorio;
    function DataSQL(AData: TDateTime): string;
    function NormalizarNCM(const ANCM: string): string;
    procedure ValidarNCM(const ANCM, AData: string);
    function BuscarAliquota(const ASQL, ANCM, AData: string;
      out AEncontrada, ADefinida: Boolean; out AUnidade: string): TRFTRIBDecimal;
    procedure BuscarClassificacao(const ACodigo, ANCM, AData: string;
      out ACST, AClass: string; out AId: Int64);
    procedure BuscarExpressoes(AId: Int64; const AData: string;
      out ABase, ACalculado, ADevido: string);
  public
    constructor Create(ARepositorio: TRFTRIBRepositorio);
    function Calcular(const AParametros: TRFTRIBISParametros): TRFTRIBISResultado;
    function Validar(const AParametros: TRFTRIBISParametros;
      out AValidacoes: TRFTRIBValidacoes): Boolean;
  end;

implementation

uses
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uRFTRIBAvaliadorExpressao;

const
  TRIBUTO_IS = 1;

procedure TRFTRIBISResultado.Clear;
begin
  TemIS := False;
  CSTIS := '';
  CClassTribIS := '';
  VBCIS := TRFTRIBDecimalUtil.Zero;
  PIS := TRFTRIBDecimalUtil.Zero;
  AdRemIS := TRFTRIBDecimalUtil.Zero;
  QTrib := TRFTRIBDecimalUtil.Zero;
  UTrib := '';
  VIS := TRFTRIBDecimalUtil.Zero;
  Validacoes := nil;
end;

constructor TRFTRIBISService.Create(ARepositorio: TRFTRIBRepositorio);
begin
  inherited Create;
  if not Assigned(ARepositorio) then
    raise ERFTRIBISEntradaInvalida.Create('O repositorio de regras nao foi informado.');
  FRepositorio := ARepositorio;
end;

function TRFTRIBISService.DataSQL(AData: TDateTime): string;
begin
  if AData <= 0 then
    raise ERFTRIBISEntradaInvalida.Create('A data do fato gerador e invalida.');
  Result := FormatDateTime('yyyy-mm-dd', AData);
end;

function TRFTRIBISService.NormalizarNCM(const ANCM: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(ANCM) do
    if CharInSet(ANCM[I], ['0'..'9']) then
      Result := Result + ANCM[I];
  if (Result <> '') and (Length(Result) < 8) then
    Result := StringOfChar('0', 8 - Length(Result)) + Result;
  if Length(Result) <> 8 then
    raise ERFTRIBISEntradaInvalida.Create('O NCM deve conter oito digitos.');
end;

procedure TRFTRIBISService.ValidarNCM(const ANCM, AData: string);
var
  Q: TFDQuery;
begin
  Q := FRepositorio.NovaConsulta(
    'SELECT 1 FROM NCM WHERE NCM_CD=:ncm AND NCM_INICIO_VIGENCIA<=:data ' +
    'AND (NCM_FIM_VIGENCIA IS NULL OR NCM_FIM_VIGENCIA>=:data) LIMIT 1');
  try
    Q.ParamByName('ncm').AsString := ANCM;
    Q.ParamByName('data').AsString := AData;
    Q.Open;
    if Q.Eof then
      raise ERFTRIBISEntradaInvalida.CreateFmt(
        'NCM %s nao encontrado ou fora de vigencia em %s.', [ANCM, AData]);
  finally
    Q.Free;
  end;
end;

function TRFTRIBISService.BuscarAliquota(
  const ASQL, ANCM, AData: string;
  out AEncontrada, ADefinida: Boolean;
  out AUnidade: string): TRFTRIBDecimal;
var
  Q: TFDQuery;
begin
  AEncontrada := False;
  ADefinida := False;
  AUnidade := '';
  Result := TRFTRIBDecimalUtil.Zero;
  Q := FRepositorio.NovaConsulta(ASQL);
  try
    Q.ParamByName('ncm').AsString := ANCM;
    Q.ParamByName('data').AsString := AData;
    Q.Open;
    if Q.Eof then
      Exit;
    AEncontrada := True;
    if not Q.Fields[0].IsNull then
    begin
      Result := TRFTRIBDecimalUtil.DeTextoExato(Q.Fields[0].AsString);
      if TRFTRIBDecimalUtil.Menor(Result, TRFTRIBDecimalUtil.Zero) then
        raise ERFTRIBIS.Create('A aliquota do IS nao pode ser negativa.');
      ADefinida := True;
    end;
    if Q.FieldCount > 1 then
      AUnidade := Trim(Q.Fields[1].AsString);
  finally
    Q.Free;
  end;
end;

procedure TRFTRIBISService.BuscarClassificacao(
  const ACodigo, ANCM, AData: string; out ACST, AClass: string; out AId: Int64);
var
  Q: TFDQuery;
begin
  Q := FRepositorio.NovaConsulta(
    'SELECT s.SITR_CD, c.CLTR_CD, c.CLTR_ID FROM CLASSIFICACAO_TRIBUTARIA c ' +
    'JOIN SITUACAO_TRIBUTARIA s ON s.SITR_ID=c.CLTR_SITR_ID ' +
    'JOIN TRIBUTO_SITUACAO_TRIBUTARIA t ON t.TRST_SITR_ID=s.SITR_ID ' +
    'WHERE t.TRST_TBTO_ID=1 AND ' +
    '((:codigo <> '''' AND c.CLTR_CD=:codigo) OR ' +
    ' (:codigo = '''' AND EXISTS (SELECT 1 FROM NCM_APLICAVEL n WHERE n.NCMA_CLTR_ID=c.CLTR_ID AND n.NCMA_NCM_CD=:ncm))) ' +
    'AND c.CLTR_INICIO_VIGENCIA<=:data AND (c.CLTR_FIM_VIGENCIA IS NULL OR c.CLTR_FIM_VIGENCIA>=:data) ' +
    'AND s.SITR_INICIO_VIGENCIA<=:data AND (s.SITR_FIM_VIGENCIA IS NULL OR s.SITR_FIM_VIGENCIA>=:data) LIMIT 1');
  try
    Q.ParamByName('codigo').AsString := Trim(ACodigo);
    Q.ParamByName('ncm').AsString := ANCM;
    Q.ParamByName('data').AsString := AData;
    Q.Open;
    if Q.Eof then
      raise ERFTRBISConfiguracaoAusente.CreateFmt(
        'Classificacao tributaria do IS nao encontrada para NCM %s em %s.', [ANCM, AData]);
    ACST := Q.Fields[0].AsString;
    AClass := Q.Fields[1].AsString;
    AId := Q.Fields[2].AsLargeInt;
  finally
    Q.Free;
  end;
end;

procedure TRFTRIBISService.BuscarExpressoes(
  AId: Int64; const AData: string; out ABase, ACalculado, ADevido: string);
var
  Q: TFDQuery;
begin
  Q := FRepositorio.NovaConsulta(
    'SELECT t.TRTR_EXPRESSAO_BASE_CALCULO,t.TRTR_EXPRESSAO_TRIBUTO_CALCULADO,' +
    't.TRTR_EXPRESSAO_TRIBUTO_DEVIDO FROM TRATAMENTO_CLASSIFICACAO c ' +
    'JOIN TRATAMENTO_TRIBUTARIO t ON t.TRTR_ID=c.TRCL_TRTR_ID ' +
    'WHERE c.TRCL_CLTR_ID=:id AND c.TRCL_INICIO_VIGENCIA<=:data AND ' +
    '(c.TRCL_FIM_VIGENCIA IS NULL OR c.TRCL_FIM_VIGENCIA>=:data) ' +
    'ORDER BY c.TRCL_INICIO_VIGENCIA DESC LIMIT 1');
  try
    Q.ParamByName('id').AsLargeInt := AId;
    Q.ParamByName('data').AsString := AData;
    Q.Open;
    if Q.Eof then
      raise ERFTRBISConfiguracaoAusente.CreateFmt(
        'Tratamento tributario do IS nao encontrado para classificacao %d.', [AId]);
    ABase := Q.Fields[0].AsString;
    ACalculado := Q.Fields[1].AsString;
    ADevido := Q.Fields[2].AsString;
    if Trim(ABase) = '' then
      raise ERFTRBISConfiguracaoAusente.Create('Expressao de base do IS esta vazia.');
  finally
    Q.Free;
  end;
end;

function TRFTRIBISService.Calcular(
  const AParametros: TRFTRIBISParametros): TRFTRIBISResultado;
var
  NCM, DataRef, Unidade, CST, Classif, EB, EC, ED: string;
  Data: TDateTime;
  Id: Int64;
  AV, AR: TRFTRIBDecimal;
  TemV, TemR, DefV, DefR: Boolean;
  Vars: TDictionary<string, TRFTRIBDecimal>;
begin
  Result.Clear;
  NCM := NormalizarNCM(AParametros.NCM);
  Data := AParametros.Data;
  DataRef := DataSQL(Data);
  ValidarNCM(NCM, DataRef);
  AV := BuscarAliquota(
    'SELECT a.AADV_VALOR FROM ALIQUOTA_AD_VALOREM_PRODUTO p JOIN ALIQUOTA_AD_VALOREM a ON a.AADV_ID=p.AAVP_AADV_ID ' +
    'WHERE p.AAVP_NCM_CD=SUBSTR(:ncm,1,LENGTH(p.AAVP_NCM_CD)) AND a.AADV_TBTO_ID=1 AND p.AAVP_INICIO_VIGENCIA<=:data AND (p.AAVP_FIM_VIGENCIA IS NULL OR p.AAVP_FIM_VIGENCIA>=:data) ORDER BY LENGTH(p.AAVP_NCM_CD) DESC LIMIT 1',
    NCM, DataRef, TemV, DefV, Unidade);
  AR := BuscarAliquota(
    'SELECT a.AARE_VALOR,u.UNMD_SIGLA FROM ALIQUOTA_AD_REM_PRODUTO p JOIN ALIQUOTA_AD_REM a ON a.AARE_ID=p.AARP_AARE_ID LEFT JOIN UNIDADE_MEDIDA u ON u.UNMD_ID=a.AARE_UNMD_ID ' +
    'WHERE p.AARP_NCM_CD=SUBSTR(:ncm,1,LENGTH(p.AARP_NCM_CD)) AND a.AARE_TBTO_ID=1 AND p.AARP_INICIO_VIGENCIA<=:data AND (p.AARP_FIM_VIGENCIA IS NULL OR p.AARP_FIM_VIGENCIA>=:data) ORDER BY LENGTH(p.AARP_NCM_CD) DESC LIMIT 1',
    NCM, DataRef, TemR, DefR, Unidade);
  if AParametros.AliquotaAdValoremInformada > TRFTRIBDecimalUtil.Zero then
  begin AV := AParametros.AliquotaAdValoremInformada; TemV := True; DefV := True; end;
  if AParametros.AliquotaAdRemInformada > TRFTRIBDecimalUtil.Zero then
  begin AR := AParametros.AliquotaAdRemInformada; TemR := True; DefR := True; end;
  Result.TemIS := TemV or TemR;
  if not Result.TemIS then Exit;
  if (TemV and not DefV) or (TemR and not DefR) then
    raise ERFTRBISConfiguracaoAusente.CreateFmt(
      'Alíquota do IS não definida para NCM %s em %s.', [NCM, DataRef]);
  if AParametros.GrupoISInformado then
    Result.UTrib := Trim(AParametros.UnidadeIS)
  else
    Result.UTrib := Unidade;
  Result.PIS := AV; Result.AdRemIS := AR; Result.QTrib := AParametros.QuantidadeIS;
  RFTRIBValidarIS(NCM, DataRef, YearOf(Data), AParametros.TpDoc, True, DefV or DefR,
    DefR, AParametros.AliquotaAdRemInformada > TRFTRIBDecimalUtil.Zero,
    AParametros.Quantidade, AParametros.QuantidadeIS, Result.UTrib,
    AParametros.GrupoISInformado, Result.Validacoes);
  BuscarClassificacao(AParametros.CClassTrib, NCM, DataRef, CST, Classif, Id);
  Result.CSTIS := CST; Result.CClassTribIS := Classif;
  BuscarExpressoes(Id, DataRef, EB, EC, ED);
  Vars := TDictionary<string, TRFTRIBDecimal>.Create;
  try
    Vars.Add('quantidade', AParametros.QuantidadeIS);
    Vars.Add('baseCalculoInformada', AParametros.BaseCalculo);
    Vars.Add('aliquotaAdValorem', TRFTRIBDecimalUtil.DividirPorCem(AV));
    Vars.Add('aliquotaAdRem', AR);
    Vars.Add('baseCalculo', TRFTRIBDecimalUtil.Zero);
    Vars.Add('tributoCalculado', TRFTRIBDecimalUtil.Zero);
    Result.VBCIS := TRFTRIBAvaliadorExpressao.Avaliar(EB, Vars);
    Vars['baseCalculo'] := Result.VBCIS;
    Vars['tributoCalculado'] := TRFTRIBAvaliadorExpressao.Avaliar(EC, Vars);
    if Trim(ED) = '' then Result.VIS := Vars['tributoCalculado']
    else Result.VIS := TRFTRIBAvaliadorExpressao.Avaliar(ED, Vars);
  finally
    Vars.Free;
  end;
end;

function TRFTRIBISService.Validar(
  const AParametros: TRFTRIBISParametros;
  out AValidacoes: TRFTRIBValidacoes): Boolean;
var
  R: TRFTRIBISResultado;
begin
  R := Calcular(AParametros);
  AValidacoes := R.Validacoes;
  Result := Length(AValidacoes) = 0;
end;

end.
