unit uRFTRIBRepositorio;

interface

uses
  FireDAC.Comp.Client,
  System.SysUtils;

type
  ERFTRIBRepositorio = class(Exception);

  TRFTRIBRepositorio = class
  private
    FConnection: TFDConnection;
    procedure AbrirBanco(const ACaminhoBanco: string);
  public
    constructor Create; overload;
    constructor Create(const ACaminhoBanco: string); overload;
    destructor Destroy; override;
    function NovaConsulta(const ASQL: string): TFDQuery;
    function LerVersaoBase: string;
  end;

implementation

uses
  FireDAC.Stan.Async,
  FireDAC.Stan.Def,
  FireDAC.DApt,
  FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef;

constructor TRFTRIBRepositorio.Create;
begin
  inherited Create;
  AbrirBanco('calculadora.db');
end;

constructor TRFTRIBRepositorio.Create(const ACaminhoBanco: string);
begin
  inherited Create;
  AbrirBanco(ACaminhoBanco);
end;

procedure TRFTRIBRepositorio.AbrirBanco(const ACaminhoBanco: string);
var
  LCaminhoCompleto: string;
begin
  if Trim(ACaminhoBanco) = '' then
    raise ERFTRIBRepositorio.Create('O caminho do banco de regras esta vazio.');

  LCaminhoCompleto := ExpandFileName(Trim(ACaminhoBanco));
  if not FileExists(LCaminhoCompleto) then
    raise ERFTRIBRepositorio.CreateFmt(
      'Banco de regras nao encontrado: %s', [LCaminhoCompleto]);

  FConnection := TFDConnection.Create(nil);
  try
    FConnection.LoginPrompt := False;
    FConnection.Params.DriverID := 'SQLite';
    FConnection.Params.Database := LCaminhoCompleto;
    FConnection.Params.Values['OpenMode'] := 'ReadOnly';
    FConnection.Connected := True;
  except
    FreeAndNil(FConnection);
    raise;
  end;
end;

destructor TRFTRIBRepositorio.Destroy;
begin
  FreeAndNil(FConnection);
  inherited;
end;

function TRFTRIBRepositorio.NovaConsulta(const ASQL: string): TFDQuery;
begin
  if not Assigned(FConnection) or not FConnection.Connected then
    raise ERFTRIBRepositorio.Create(
      'A conexao com o banco de regras nao esta disponivel.');
  if Trim(ASQL) = '' then
    raise ERFTRIBRepositorio.Create('A consulta SQL esta vazia.');

  Result := TFDQuery.Create(nil);
  try
    Result.Connection := FConnection;
    Result.SQL.Text := ASQL;
  except
    FreeAndNil(Result);
    raise;
  end;
end;

function TRFTRIBRepositorio.LerVersaoBase: string;
var
  LQuery: TFDQuery;
begin
  LQuery := NovaConsulta(
    'SELECT VRBD_VERSAO_BASE_DADO FROM VERSAO_BASE_DADO ' +
    'ORDER BY VRBD_ID DESC LIMIT 1');
  try
    LQuery.Open;
    if LQuery.Eof then
      raise ERFTRIBRepositorio.Create(
        'A tabela VERSAO_BASE_DADO nao possui registro.');

    Result := Trim(LQuery.FieldByName('VRBD_VERSAO_BASE_DADO').AsString);
    if Result = '' then
      raise ERFTRIBRepositorio.Create(
        'A versao da base de regras esta vazia.');
  finally
    LQuery.Free;
  end;
end;

end.
