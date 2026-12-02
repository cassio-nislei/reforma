unit uRTCVersaoBase;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client;

const
  { Versao minima da base de regras aceita pelo motor de calculo. }
  VERSAO_BASE_MINIMA = 'V0066';

type
  EVersaoBaseInvalida = class(Exception);

{ Le a versao corrente da base de regras (VERSAO_BASE_DADO) e compara com
  VERSAO_BASE_MINIMA. Retorna True somente quando a base e compativel.
  Em caso de falha de leitura ou de versao insuficiente, retorna False e
  preenche AMensagem com o motivo. }
function ValidarVersaoBase(const AConnection: TFDConnection; out AVersao,
  AMensagem: string): Boolean;

implementation

uses
  FireDAC.Comp.DataSet;

function SomenteDigitos(const AVersao: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(AVersao) do
    if AVersao[I] in ['0'..'9'] then
      Result := Result + AVersao[I];
end;

function ValidarVersaoBase(const AConnection: TFDConnection; out AVersao,
  AMensagem: string): Boolean;
var
  LQuery: TFDQuery;
  LNumero: Integer;
  LNumeroMinimo: Integer;
begin
  AVersao := '';
  AMensagem := '';
  Result := False;

  if not Assigned(AConnection) then
  begin
    AMensagem := 'Base de regras: conexao nao estabelecida.';
    Exit;
  end;

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text :=
        'SELECT VRBD_VERSAO_BASE_DADO FROM VERSAO_BASE_DADO ' +
        'ORDER BY VRBD_ID DESC LIMIT 1';
      LQuery.Open;
      if LQuery.Eof then
      begin
        AMensagem := 'Base de regras: VERSAO_BASE_DADO nao possui registro.';
        Exit;
      end;
      AVersao := Trim(LQuery.FieldByName('VRBD_VERSAO_BASE_DADO').AsString);
    except
      on E: Exception do
      begin
        AMensagem := 'Base de regras: falha ao ler a versao da base. ' + E.Message;
        Exit;
      end;
    end;
  finally
    LQuery.Free;
  end;

  LNumero := StrToIntDef(SomenteDigitos(AVersao), -1);
  LNumeroMinimo := StrToIntDef(SomenteDigitos(VERSAO_BASE_MINIMA), 0);

  if LNumero < 0 then
  begin
    AMensagem := Format('Base de regras: versao "%s" nao reconhecida. ' +
      'Versao minima exigida: %s.', [AVersao, VERSAO_BASE_MINIMA]);
    Exit;
  end;

  if LNumero < LNumeroMinimo then
  begin
    AMensagem := Format('Base de regras: versao "%s" e anterior a versao minima %s. ' +
      'Atualize calculadora.db antes de emitir documentos fiscais.',
      [AVersao, VERSAO_BASE_MINIMA]);
    Exit;
  end;

  Result := True;
end;

end.
