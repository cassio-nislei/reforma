unit uRTCRepositorioPedagio;

interface

uses
  Data.DB,
  System.Classes,
  System.SysUtils,
{$IF CompilerVersion >= 24}
  System.DateUtils,
{$ELSE}
  DateUtils,
{$ENDIF}
  FireDAC.Comp.Client,
FireDAC.Stan.Def,
FireDAC.Stan.Async,
FireDAC.DApt,
  FireDAC.Phys.SQLite,
FireDAC.Phys.SQLiteDef,
  uRTCDecimal,
  uRTCContratosPedagio;

type
  TRTCPedagioRepositorioBase = class
  public
    function BuscarMunicipio(aCodigo: Int64;
      out aMunicipio: TRTCPedagioMunicipio): Boolean; virtual; abstract;
    function BuscarUF(aSigla: string;
      out aCodigoUF: Integer): Boolean; virtual; abstract;
    function BuscarAliquotaPadrao(aTributo: TRTCPedagioTributo;
      aData: TDateTime; aCodigoUF: Integer; aTemCodigoUF: Boolean;
      aMunicipio: Int64; aTemMunicipio: Boolean;
      out aAliquota: TRTCPedagioAliquota): Boolean; virtual; abstract;
  end;

  TRTCRepositorioPedagio = class(TRTCPedagioRepositorioBase)
  private
    FConnection: TFDConnection;
    function ValorAplicavel(aReferencia, aPadrao: TRTCDecimal;
      aTemPadrao: Boolean; const aForma: string;
      out aValor: TRTCDecimal): Boolean;
  public
    constructor Create; overload;
    constructor Create(const ACaminhoBanco: string); overload;
    destructor Destroy; override;
    function BuscarMunicipio(aCodigo: Int64;
      out aMunicipio: TRTCPedagioMunicipio): Boolean; override;
    function BuscarUF(aSigla: string;
      out aCodigoUF: Integer): Boolean; override;
    function BuscarAliquotaPadrao(aTributo: TRTCPedagioTributo;
      aData: TDateTime; aCodigoUF: Integer; aTemCodigoUF: Boolean;
      aMunicipio: Int64; aTemMunicipio: Boolean;
      out aAliquota: TRTCPedagioAliquota): Boolean; override;
  end;

implementation

uses
  System.Variants;

function DataISO(aData: TDateTime): string;
var
  LAno: Word;
  LMes: Word;
  LDia: Word;
begin
  DecodeDate(aData, LAno, LMes, LDia);
  Result := Format('%.4d-%.2d-%.2d', [LAno, LMes, LDia]);
end;

function DecimalDeBanco(const ATexto: string): TRTCDecimal;
begin
  Result := TRTCDecimalUtil.DeTexto(
    StringReplace(ATexto, ',', '.', [rfReplaceAll]));
end;

function CodigoTributo(aTributo: TRTCPedagioTributo): Integer;
begin
  case aTributo of
    pttCBS: Result := 2;
    pttIBSEstadual: Result := 3;
    pttIBSMunicipal: Result := 4;
  else
    Result := 0;
  end;
end;

constructor TRTCRepositorioPedagio.Create;
begin
  FConnection := TFDConnection.Create(nil);
  FConnection.Params.DriverID := 'SQLite';
  FConnection.Params.Database := 'calculadora.db';
  FConnection.LoginPrompt := False;
  FConnection.Connected := True;
end;

constructor TRTCRepositorioPedagio.Create(
  const ACaminhoBanco: string);
begin
  FConnection := TFDConnection.Create(nil);
  FConnection.Params.DriverID := 'SQLite';
  FConnection.Params.Database := ACaminhoBanco;
  FConnection.LoginPrompt := False;
  FConnection.Connected := True;
end;

destructor TRTCRepositorioPedagio.Destroy;
begin
  FConnection.Connected := False;
  FConnection.Free;
  inherited;
end;

function TRTCRepositorioPedagio.BuscarMunicipio(aCodigo: Int64;
  out aMunicipio: TRTCPedagioMunicipio): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text :=
      'SELECT m.MUNI_CD AS Codigo, m.MUNI_UF_CD AS CodigoUF, ' +
      'u.UF_SIGLA AS UF FROM MUNICIPIO m ' +
      'JOIN UF u ON u.UF_CD = m.MUNI_UF_CD ' +
      'WHERE m.MUNI_CD = :codigo';
    q.ParamByName('codigo').AsLargeInt := aCodigo;
    q.Open;
    Result := not q.Eof;
    if Result then
    begin
      aMunicipio.Codigo := q.FieldByName('Codigo').AsLargeInt;
      aMunicipio.CodigoUF := q.FieldByName('CodigoUF').AsInteger;
      aMunicipio.UF := q.FieldByName('UF').AsString;
    end;
  finally
    q.Free;
  end;
end;

function TRTCRepositorioPedagio.BuscarUF(aSigla: string;
  out aCodigoUF: Integer): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text := 'SELECT UF_CD FROM UF WHERE UPPER(UF_SIGLA) = UPPER(:sigla)';
    q.ParamByName('sigla').AsString := Trim(aSigla);
    q.Open;
    Result := not q.Eof;
    if Result then
      aCodigoUF := q.Fields[0].AsInteger;
  finally
    q.Free;
  end;
end;

function TRTCRepositorioPedagio.ValorAplicavel(aReferencia, aPadrao: TRTCDecimal;
  aTemPadrao: Boolean; const aForma: string;
  out aValor: TRTCDecimal): Boolean;
begin
  Result := False;
  aValor := aReferencia;
  if not aTemPadrao then
    Exit(True);

  if SameText(aForma, 'SUBSTITUICAO') then
    aValor := aPadrao
  else if SameText(aForma, 'ACRESCIMO') then
    aValor := TRTCDecimalUtil.Somar(aReferencia, aPadrao)
  else if SameText(aForma, 'DECRESCIMO') then
    aValor := TRTCDecimalUtil.Subtrair(aReferencia, aPadrao)
  else
    Exit;
  Result := Copy(TRTCDecimalUtil.Texto(aValor), 1, 1) <> '-';
end;

function TRTCRepositorioPedagio.BuscarAliquotaPadrao(
  aTributo: TRTCPedagioTributo;
  aData: TDateTime; aCodigoUF: Integer; aTemCodigoUF: Boolean;
  aMunicipio: Int64; aTemMunicipio: Boolean;
  out aAliquota: TRTCPedagioAliquota): Boolean;
var
  q: TFDQuery;
  LReferencia: TRTCDecimal;
  LPadrao: TRTCDecimal;
  LTemPadrao: Boolean;
  LForma: string;
  LSQL: string;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    LSQL :=
      'SELECT r.ALRE_VALOR AS Referencia, p.ALPA_VALOR AS Padrao, ' +
      'p.ALPA_FORMA_APLICACAO AS Forma ' +
      'FROM ALIQUOTA_REFERENCIA r ' +
      'LEFT JOIN ALIQUOTA_PADRAO p ON p.ALPA_ALRE_ID = r.ALRE_ID ' +
      'AND ((:municipio IS NULL AND p.ALPA_MUNI_CD IS NULL) OR ' +
      '(:municipio IS NOT NULL AND p.ALPA_MUNI_CD = :municipio)) ' +
      'AND ((:codigoUf IS NULL AND p.ALPA_UF_CD IS NULL) OR ' +
      '(:codigoUf IS NOT NULL AND p.ALPA_UF_CD = :codigoUf)) ' +
      'AND (:data BETWEEN p.ALPA_INICIO_VIGENCIA ' +
      'AND COALESCE(p.ALPA_FIM_VIGENCIA, :data)) ' +
      'WHERE r.ALRE_TBTO_ID = :tributo ' +
      'AND :data BETWEEN r.ALRE_INICIO_VIGENCIA ' +
      'AND COALESCE(r.ALRE_FIM_VIGENCIA, :data) ' +
      'ORDER BY r.ALRE_INICIO_VIGENCIA DESC, p.ALPA_ID DESC';
    q.SQL.Text := LSQL;
    q.ParamByName('tributo').AsInteger := CodigoTributo(aTributo);
    q.ParamByName('data').AsString := DataISO(aData);
    q.ParamByName('codigoUf').DataType := ftInteger;
    if aTemCodigoUF then
      q.ParamByName('codigoUf').AsInteger := aCodigoUF
    else
      q.ParamByName('codigoUf').Clear;
    q.ParamByName('municipio').DataType := ftLargeint;
    if aTemMunicipio then
      q.ParamByName('municipio').AsLargeInt := aMunicipio
    else
      q.ParamByName('municipio').Clear;
    q.Open;
    Result := not q.Eof;
    if not Result then
      Exit;

    LReferencia := DecimalDeBanco(
      q.FieldByName('Referencia').AsString);
    LTemPadrao := not q.FieldByName('Padrao').IsNull;
    if LTemPadrao then
    begin
      LPadrao := DecimalDeBanco(q.FieldByName('Padrao').AsString);
      LForma := q.FieldByName('Forma').AsString;
    end
    else
    begin
      LPadrao := TRTCDecimalUtil.Zero;
      LForma := '';
    end;

    aAliquota.ValorReferencia := LReferencia;
    aAliquota.ValorPadrao := LPadrao;
    aAliquota.TemValorPadrao := LTemPadrao;
    aAliquota.FormaAplicacao := LForma;
    Result := ValorAplicavel(LReferencia, LPadrao, LTemPadrao,
      LForma, aAliquota.ValorAplicavel);
  finally
    q.Free;
  end;
end;

end.
