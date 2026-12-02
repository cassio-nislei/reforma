unit uRTCRepositorioSimplesNacional;

interface

uses
  System.Classes,
  System.SysUtils,
{$IF CompilerVersion >= 24}
  System.DateUtils,
{$ELSE}
  DateUtils,
{$ENDIF}
  FireDAC.Comp.Client,
  FireDAC.Phys.SQLite,
  uRTCDecimal,
  uRTCContratosSimplesNacional;

type
  TRTCSimplesRepositorioBase = class
  public
    function TipoDocumentoSuportado(aData: TDateTime; aTpDoc: Integer): Boolean; virtual; abstract;
    function BuscarTipoReceita(aData: TDateTime; aTpRBSN: Integer;
      out aTipo: TRTCSimplesTipoReceita): Boolean; virtual; abstract;
    function BuscarRegime(aData: TDateTime; aCRT: Integer;
      aTpRegimeIBSCBS: Integer; out aRegime: TRTCSimplesRegime): Boolean; virtual; abstract;
    function BuscarFator(aData: TDateTime; out aFator: TRTCDecimal): Boolean; virtual; abstract;
    function BuscarTpRBSN(aData: TDateTime; aCClassTrib: string;
      out aTpRBSN: Integer): Boolean; virtual; abstract;
    function ClassificacaoAdmissivel(aData: TDateTime; aCClassTrib: string;
      aTpDoc: Integer; out aTpRBSN: Integer): Boolean; virtual; abstract;
    function ClassificacaoNaoImplementada(aData: TDateTime; aCClassTrib: string): Boolean; virtual; abstract;
    function BuscarAtividade(aData: TDateTime; aCAtivSN: string;
      out aAtividade: TRTCSimplesAtividade): Boolean; virtual; abstract;
    function AtividadeAdmissivel(aData: TDateTime; aAtividade: TRTCSimplesAtividade;
      aTpDoc: Integer): Boolean; virtual; abstract;
  end;

  TRTCRepositorioSimplesNacional = class(TRTCSimplesRepositorioBase)
  private
    FConnection: TFDConnection;
  public
    constructor Create; overload;
    constructor Create(const ACaminhoBanco: string); overload;
    destructor Destroy; override;
    function TipoDocumentoSuportado(aData: TDateTime; aTpDoc: Integer): Boolean; override;
    function BuscarTipoReceita(aData: TDateTime; aTpRBSN: Integer;
      out aTipo: TRTCSimplesTipoReceita): Boolean; override;
    function BuscarRegime(aData: TDateTime; aCRT: Integer;
      aTpRegimeIBSCBS: Integer; out aRegime: TRTCSimplesRegime): Boolean; override;
    function BuscarFator(aData: TDateTime; out aFator: TRTCDecimal): Boolean; override;
    function BuscarTpRBSN(aData: TDateTime; aCClassTrib: string;
      out aTpRBSN: Integer): Boolean; override;
    function ClassificacaoAdmissivel(aData: TDateTime; aCClassTrib: string;
      aTpDoc: Integer; out aTpRBSN: Integer): Boolean; override;
    function ClassificacaoNaoImplementada(aData: TDateTime; aCClassTrib: string): Boolean; override;
    function BuscarAtividade(aData: TDateTime; aCAtivSN: string;
      out aAtividade: TRTCSimplesAtividade): Boolean; override;
    function AtividadeAdmissivel(aData: TDateTime; aAtividade: TRTCSimplesAtividade;
      aTpDoc: Integer): Boolean; override;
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

function DestinoValor(const aValor: string): TRTCSimplesDestinoValor;
begin
  if SameText(aValor, 'PENDENTE_SUSPENSO') then
    Result := sdvPendenteSuspenso
  else if SameText(aValor, 'ZERO') then
    Result := sdvZero
  else
    Result := sdvDevido;
end;

constructor TRTCRepositorioSimplesNacional.Create;
begin
  FConnection := TFDConnection.Create(nil);
  FConnection.Params.DriverID := 'SQLite';
  FConnection.Params.Database := 'calculadora.db';
  FConnection.LoginPrompt := False;
  FConnection.Connected := True;
end;

constructor TRTCRepositorioSimplesNacional.Create(
  const ACaminhoBanco: string);
begin
  FConnection := TFDConnection.Create(nil);
  FConnection.Params.DriverID := 'SQLite';
  FConnection.Params.Database := ACaminhoBanco;
  FConnection.LoginPrompt := False;
  FConnection.Connected := True;
end;

destructor TRTCRepositorioSimplesNacional.Destroy;
begin
  FConnection.Connected := False;
  FConnection.Free;
  inherited;
end;

function TRTCRepositorioSimplesNacional.TipoDocumentoSuportado(aData: TDateTime;
  aTpDoc: Integer): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text := 'SELECT COUNT(*) FROM TIPO_DFE_CALCULO_SIMPLES_NACIONAL t ' +
      'JOIN TIPO_DFE td ON td.TPDF_ID = t.TDCS_TPDF_ID ' +
      'WHERE td.TPDF_TIPO = :tpDoc ' +
      'AND :data BETWEEN t.TDCS_INICIO_VIGENCIA AND COALESCE(t.TDCS_FIM_VIGENCIA, :data) ' +
      'AND :data BETWEEN td.TPDF_INICIO_VIGENCIA AND COALESCE(td.TPDF_FIM_VIGENCIA, :data)';
    q.ParamByName('tpDoc').AsInteger := aTpDoc;
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := q.Fields[0].AsInteger > 0;
  finally
    q.Free;
  end;
end;

function TRTCRepositorioSimplesNacional.BuscarTipoReceita(
  aData: TDateTime; aTpRBSN: Integer; out aTipo: TRTCSimplesTipoReceita): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text :=
      'SELECT TRBS_CD AS Codigo, TRBS_DESCRICAO AS Descricao, ' +
      'TRBS_IN_COMPOE_RECEITA AS CompoeReceita, ' +
      'TRBS_IN_IS_COMPOE_RECEITA AS ISCompoeReceita, ' +
      'TRBS_FATOR_RECEITA AS FatorReceita, ' +
      'TRBS_IN_PENDENTE_SUSPENSO AS PendenteSuspenso, ' +
      'TRBS_IN_EXIGE_ALIQUOTA AS ExigeAliquota, ' +
      'TRBS_IN_VEDADO_NAO_TRIBUTAVEL AS VedadoNaoTributavel ' +
      'FROM TIPO_RECEITA_BRUTA_SIMPLES_NACIONAL t ' +
      'WHERE TRBS_CD = :cod ' +
      'AND :data BETWEEN TRBS_INICIO_VIGENCIA ' +
      'AND COALESCE(TRBS_FIM_VIGENCIA, :data) ' +
      'ORDER BY TRBS_INICIO_VIGENCIA DESC';
    q.ParamByName('cod').AsInteger := aTpRBSN;
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := not q.Eof;
    if Result then
    begin
      aTipo.Codigo := q.FieldByName('Codigo').AsInteger;
      aTipo.Descricao := q.FieldByName('Descricao').AsString;
      aTipo.CompoeReceita := q.FieldByName('CompoeReceita').AsInteger <> 0;
      aTipo.ISCompoeReceita := q.FieldByName('ISCompoeReceita').AsInteger <> 0;
      aTipo.FatorReceita := TRTCDecimalUtil.DeTexto(q.FieldByName('FatorReceita').AsString);
      aTipo.PendenteSuspenso := q.FieldByName('PendenteSuspenso').AsInteger <> 0;
      aTipo.ExigeAliquota := q.FieldByName('ExigeAliquota').AsInteger <> 0;
      aTipo.VedadoNaoTributavel :=
        q.FieldByName('VedadoNaoTributavel').AsInteger <> 0;
    end;
  finally
    q.Free;
  end;
end;

function TRTCRepositorioSimplesNacional.BuscarRegime(
  aData: TDateTime; aCRT: Integer; aTpRegimeIBSCBS: Integer;
  out aRegime: TRTCSimplesRegime): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    if aTpRegimeIBSCBS = 0 then
      q.SQL.Text :=
        'SELECT RASN_CRT AS CRT, RASN_TPREGIMEIBSCBS AS TpRegimeIBSCBS, ' +
        'RASN_DESCRICAO AS Descricao, RASN_IN_GERA_IBS AS GeraIBS, ' +
        'RASN_DESTINO_DEVIDO AS DestinoDevido, ' +
        'RASN_DESTINO_PENDENTE_SUSPENSO AS DestinoPendenteSuspenso ' +
        'FROM REGIME_APURACAO_SIMPLES_NACIONAL ' +
        'WHERE RASN_CRT = :crt AND RASN_TPREGIMEIBSCBS IS NULL ' +
        'AND :data BETWEEN RASN_INICIO_VIGENCIA ' +
        'AND COALESCE(RASN_FIM_VIGENCIA, :data) ' +
        'ORDER BY RASN_INICIO_VIGENCIA DESC'
    else
      q.SQL.Text :=
        'SELECT RASN_CRT AS CRT, RASN_TPREGIMEIBSCBS AS TpRegimeIBSCBS, ' +
        'RASN_DESCRICAO AS Descricao, RASN_IN_GERA_IBS AS GeraIBS, ' +
        'RASN_DESTINO_DEVIDO AS DestinoDevido, ' +
        'RASN_DESTINO_PENDENTE_SUSPENSO AS DestinoPendenteSuspenso ' +
        'FROM REGIME_APURACAO_SIMPLES_NACIONAL ' +
        'WHERE RASN_CRT = :crt AND RASN_TPREGIMEIBSCBS = :tpRegime ' +
        'AND :data BETWEEN RASN_INICIO_VIGENCIA ' +
        'AND COALESCE(RASN_FIM_VIGENCIA, :data) ' +
        'ORDER BY RASN_INICIO_VIGENCIA DESC';
    q.ParamByName('crt').AsInteger := aCRT;
    if aTpRegimeIBSCBS <> 0 then
      q.ParamByName('tpRegime').AsInteger := aTpRegimeIBSCBS;
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := not q.Eof;
    if Result then
    begin
      aRegime.CRT := q.FieldByName('CRT').AsInteger;
      if q.FieldByName('TpRegimeIBSCBS').IsNull then
        aRegime.TpRegimeIBSCBS := 0
      else
        aRegime.TpRegimeIBSCBS := q.FieldByName('TpRegimeIBSCBS').AsInteger;
      aRegime.Descricao := q.FieldByName('Descricao').AsString;
      aRegime.GeraIBS := q.FieldByName('GeraIBS').AsInteger <> 0;
      aRegime.DestinoDevido := DestinoValor(q.FieldByName('DestinoDevido').AsString);
      aRegime.DestinoPendenteSuspenso :=
        DestinoValor(q.FieldByName('DestinoPendenteSuspenso').AsString);
    end;
  finally
    q.Free;
  end;
end;

function TRTCRepositorioSimplesNacional.BuscarFator(aData: TDateTime;
  out aFator: TRTCDecimal): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text := 'SELECT TACG_FATOR AS Fator FROM ' +
      'TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL ' +
      'WHERE :data BETWEEN TACG_INICIO_VIGENCIA ' +
      'AND COALESCE(TACG_FIM_VIGENCIA, :data) ' +
      'ORDER BY TACG_INICIO_VIGENCIA DESC';
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := not q.Eof;
    if Result then
      aFator := TRTCDecimalUtil.DeTexto(q.FieldByName('Fator').AsString);
  finally
    q.Free;
  end;
end;

function TRTCRepositorioSimplesNacional.BuscarTpRBSN(aData: TDateTime;
  aCClassTrib: string; out aTpRBSN: Integer): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text :=
      'SELECT ct.CLTR_TPRBSN AS TpRBSN FROM CLASSIFICACAO_TRIBUTARIA ct ' +
      'WHERE ct.CLTR_CD = :codigo ' +
      'AND :data BETWEEN ct.CLTR_INICIO_VIGENCIA ' +
      'AND COALESCE(ct.CLTR_FIM_VIGENCIA, :data) ' +
      'AND ct.CLTR_SITR_ID IN (SELECT TRST_SITR_ID FROM TRIBUTO_SITUACAO_TRIBUTARIA ' +
      'WHERE TRST_TBTO_ID = 2) ' +
      'ORDER BY ct.CLTR_INICIO_VIGENCIA DESC';
    q.ParamByName('codigo').AsString := aCClassTrib;
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := not q.Eof;
    if Result then
      aTpRBSN := q.FieldByName('TpRBSN').AsInteger;
  finally
    q.Free;
  end;
end;

function TRTCRepositorioSimplesNacional.ClassificacaoAdmissivel(aData: TDateTime;
  aCClassTrib: string; aTpDoc: Integer; out aTpRBSN: Integer): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text :=
      'SELECT COUNT(*) FROM TIPO_DFE_CLASSIFICACAO tdcl ' +
      'JOIN TIPO_DFE td ON td.TPDF_ID = tdcl.TDCL_TPDF_ID ' +
      'JOIN CLASSIFICACAO_TRIBUTARIA ct ON ct.CLTR_ID = tdcl.TDCL_CLTR_ID ' +
      'WHERE ct.CLTR_CD = :codigo AND td.TPDF_TIPO = :tpDoc ' +
      'AND ct.CLTR_SITR_ID IN (SELECT TRST_SITR_ID FROM TRIBUTO_SITUACAO_TRIBUTARIA ' +
      'WHERE TRST_TBTO_ID = 2) ' +
      'AND :data BETWEEN tdcl.TDCL_INICIO_VIGENCIA ' +
      'AND COALESCE(tdcl.TDCL_FIM_VIGENCIA, :data) ' +
      'AND :data BETWEEN ct.CLTR_INICIO_VIGENCIA ' +
      'AND COALESCE(ct.CLTR_FIM_VIGENCIA, :data) ' +
      'AND :data BETWEEN td.TPDF_INICIO_VIGENCIA ' +
      'AND COALESCE(td.TPDF_FIM_VIGENCIA, :data)';
    q.ParamByName('codigo').AsString := aCClassTrib;
    q.ParamByName('tpDoc').AsInteger := aTpDoc;
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := q.Fields[0].AsInteger > 0;
    if Result then
      Result := BuscarTpRBSN(aData, aCClassTrib, aTpRBSN);
  finally
    q.Free;
  end;
end;

function TRTCRepositorioSimplesNacional.ClassificacaoNaoImplementada(aData: TDateTime;
  aCClassTrib: string): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text :=
      'SELECT COUNT(*) FROM TRATAMENTO_CLASSIFICACAO tc ' +
      'JOIN TRATAMENTO_TRIBUTARIO tt ON tt.TRTR_ID = tc.TRCL_TRTR_ID ' +
      'JOIN CLASSIFICACAO_TRIBUTARIA ct ON ct.CLTR_ID = tc.TRCL_CLTR_ID ' +
      'WHERE ct.CLTR_CD = :codigo AND tt.TRTR_IN_POSSUI_AJUSTE = 1 ' +
      'AND ct.CLTR_SITR_ID IN (SELECT TRST_SITR_ID FROM TRIBUTO_SITUACAO_TRIBUTARIA ' +
      'WHERE TRST_TBTO_ID = 2) ' +
      'AND :data BETWEEN ct.CLTR_INICIO_VIGENCIA ' +
      'AND COALESCE(ct.CLTR_FIM_VIGENCIA, :data) ' +
      'AND :data BETWEEN tc.TRCL_INICIO_VIGENCIA ' +
      'AND COALESCE(tc.TRCL_FIM_VIGENCIA, :data) ' +
      'AND :data BETWEEN tt.TRTR_INICIO_VIGENCIA ' +
      'AND COALESCE(tt.TRTR_FIM_VIGENCIA, :data)';
    q.ParamByName('codigo').AsString := aCClassTrib;
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := q.Fields[0].AsInteger > 0;
  finally
    q.Free;
  end;
end;

function TRTCRepositorioSimplesNacional.BuscarAtividade(aData: TDateTime;
  aCAtivSN: string; out aAtividade: TRTCSimplesAtividade): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text :=
      'SELECT ATSN_ID AS Id, ATSN_CATIVSN AS CAtivSN, ' +
      'ATSN_IN_NAO_TRIBUTAVEL AS NaoTributavel ' +
      'FROM ATIVIDADE_SIMPLES_NACIONAL WHERE ATSN_CATIVSN = :codigo ' +
      'AND :data BETWEEN ATSN_INICIO_VIGENCIA ' +
      'AND COALESCE(ATSN_FIM_VIGENCIA, :data) ' +
      'ORDER BY ATSN_INICIO_VIGENCIA DESC';
    q.ParamByName('codigo').AsString := aCAtivSN;
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := not q.Eof;
    if Result then
    begin
      aAtividade.Id := q.FieldByName('Id').AsInteger;
      aAtividade.CAtivSN := q.FieldByName('CAtivSN').AsString;
      aAtividade.NaoTributavel := q.FieldByName('NaoTributavel').AsInteger <> 0;
    end;
  finally
    q.Free;
  end;
end;

function TRTCRepositorioSimplesNacional.AtividadeAdmissivel(aData: TDateTime;
  aAtividade: TRTCSimplesAtividade; aTpDoc: Integer): Boolean;
var
  q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := FConnection;
    q.SQL.Text :=
      'SELECT COUNT(*) FROM TIPO_DFE_ATIVIDADE_SIMPLES_NACIONAL t ' +
      'JOIN TIPO_DFE td ON td.TPDF_ID = t.TDAS_TPDF_ID ' +
      'WHERE t.TDAS_ATSN_ID = :atividadeId AND td.TPDF_TIPO = :tpDoc ' +
      'AND :data BETWEEN t.TDAS_INICIO_VIGENCIA ' +
      'AND COALESCE(t.TDAS_FIM_VIGENCIA, :data) ' +
      'AND :data BETWEEN td.TPDF_INICIO_VIGENCIA ' +
      'AND COALESCE(td.TPDF_FIM_VIGENCIA, :data)';
    q.ParamByName('atividadeId').AsInteger := aAtividade.Id;
    q.ParamByName('tpDoc').AsInteger := aTpDoc;
    q.ParamByName('data').AsString := DataISO(aData);
    q.Open;
    Result := q.Fields[0].AsInteger > 0;
  finally
    q.Free;
  end;
end;

end.
