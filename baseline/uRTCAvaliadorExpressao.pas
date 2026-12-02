unit uRTCAvaliadorExpressao;

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
{$IF CompilerVersion >= 24}
  System.Generics.Collections,
{$ELSE}
  Generics.Collections,
{$ENDIF}
  uRTCDecimal;

type
  ERTCExpressao = class(Exception)
  end;

  ERTCExpressaoVariavelNaoDefinida = class(ERTCExpressao)
  end;

  TRTCAvaliadorExpressao = class
  public
    class function Avaliar(
      const AExpressao: string;
      const AVariaveis: TDictionary<string, TRTCDecimal>): TRTCDecimal; static;
  end;

implementation

function EhDigito(AChar: Char): Boolean;
begin
  Result := (AChar >= '0') and (AChar <= '9');
end;

function EhDigitoOuPonto(AChar: Char): Boolean;
begin
  Result := EhDigito(AChar) or (AChar = '.');
end;

function EhInicioNumero(AChar: Char): Boolean;
begin
  Result := EhDigitoOuPonto(AChar);
end;

type
  TRTCParserExpressao = class
  private
    FExpressao: string;
    FPosicao: Integer;
    FVariaveis: TDictionary<string, TRTCDecimal>;
    function ExpressaoE(): TRTCDecimal;
    function Termo(): TRTCDecimal;
    function Fator(): TRTCDecimal;
    function Numero(): TRTCDecimal;
    function Variavel(): TRTCDecimal;
    procedure Espacos;
  end;

class function TRTCAvaliadorExpressao.Avaliar(
  const AExpressao: string;
  const AVariaveis: TDictionary<string, TRTCDecimal>): TRTCDecimal;
var
  LParser: TRTCParserExpressao;
begin
  if Trim(AExpressao) = '' then
  begin
    Result := TRTCDecimalUtil.Zero;
    Exit;
  end;

  LParser := TRTCParserExpressao.Create;
  try
    LParser.FExpressao := AExpressao;
    LParser.FPosicao := 1;
    LParser.FVariaveis := AVariaveis;
    Result := LParser.ExpressaoE;
    LParser.Espacos;
    if LParser.FPosicao <= Length(LParser.FExpressao) then
      raise ERTCExpressao.CreateFmt(
        'Expressao invalida near position %d: %s',
        [LParser.FPosicao, AExpressao]);
  finally
    LParser.Free;
  end;
end;

procedure TRTCParserExpressao.Espacos;
begin
  while (FPosicao <= Length(FExpressao)) and
    (FExpressao[FPosicao] in [' ', #9, #10, #13]) do
    Inc(FPosicao);
end;

function TRTCParserExpressao.ExpressaoE(): TRTCDecimal;
var
  LValor: TRTCDecimal;
  LOperador: Char;
begin
  LValor := Termo;
  while True do
  begin
    Espacos;
    if FPosicao > Length(FExpressao) then
      Break;

    LOperador := FExpressao[FPosicao];
    if not (LOperador in ['+', '-']) then
      Break;

    Inc(FPosicao);
    if LOperador = '+' then
      LValor := LValor + Termo
    else
      LValor := LValor - Termo;
  end;
  Result := LValor;
end;

function TRTCParserExpressao.Termo(): TRTCDecimal;
var
  LValor: TRTCDecimal;
begin
  LValor := Fator;
  while True do
  begin
    Espacos;
    if FPosicao > Length(FExpressao) then
      Break;
    if not (FExpressao[FPosicao] in ['*', '/']) then
      Break;

    if FExpressao[FPosicao] = '*' then
    begin
      Inc(FPosicao);
      LValor := LValor * Fator;
    end
    else
    begin
      Inc(FPosicao);
      try
        LValor := LValor / Fator;
      except
        on EZeroDivide do
          raise ERTCDecimalDivisaoPorZero.Create(
            'Divisao por zero na expressao: ' + FExpressao);
      end;
    end;
  end;
  Result := LValor;
end;

function TRTCParserExpressao.Fator(): TRTCDecimal;
begin
  Espacos;
  if FPosicao > Length(FExpressao) then
    raise ERTCExpressao.Create('Expressao aritmetica incompleta');

  if FExpressao[FPosicao] = '+' then
  begin
    Inc(FPosicao);
    Result := Fator;
  end
  else if FExpressao[FPosicao] = '-' then
  begin
    Inc(FPosicao);
    Result := -Fator;
  end
  else if FExpressao[FPosicao] = '(' then
  begin
    Inc(FPosicao);
    Result := ExpressaoE;
    Espacos;
    if (FPosicao > Length(FExpressao)) or (FExpressao[FPosicao] <> ')') then
      raise ERTCExpressao.Create('Parentese nao fechado na expressao');
    Inc(FPosicao);
  end
  else if EhInicioNumero(FExpressao[FPosicao]) then
    Result := Numero
  else if (FExpressao[FPosicao] in ['a'..'z', 'A'..'Z', '_']) then
    Result := Variavel
  else
    raise ERTCExpressao.CreateFmt(
      'Caractere invalido na expressao: %s',
      [FExpressao[FPosicao]]);
end;

function TRTCParserExpressao.Numero(): TRTCDecimal;
var
  LInicio: Integer;
  LTexto: string;
  LSeparador: Integer;
  LQuantidadeDigitos: Integer;
begin
  LInicio := FPosicao;
  while (FPosicao <= Length(FExpressao)) and
    EhDigitoOuPonto(FExpressao[FPosicao]) do
    Inc(FPosicao);

  LTexto := Copy(FExpressao, LInicio, FPosicao - LInicio);
  LSeparador := Pos('.', LTexto);

  LQuantidadeDigitos := Length(LTexto);
  if LSeparador > 0 then
    Dec(LQuantidadeDigitos);

  if LQuantidadeDigitos = 0 then
    raise ERTCExpressao.CreateFmt('Numero invalido: %s', [LTexto]);

  if (LSeparador > 0) and (Pos('.', Copy(LTexto, LSeparador + 1)) > 0) then
    raise ERTCExpressao.CreateFmt('Numero invalido: %s', [LTexto]);

  if (LSeparador > 0) and
     ((LSeparador = Length(LTexto)) or
      not EhDigito(LTexto[LSeparador + 1])) then
    raise ERTCExpressao.CreateFmt('Numero invalido: %s', [LTexto]);

  Result := TRTCDecimalUtil.DeTexto(LTexto);
end;

function TRTCParserExpressao.Variavel(): TRTCDecimal;
var
  LInicio: Integer;
  LNome: string;
  LValor: TRTCDecimal;
begin
  LInicio := FPosicao;
  while (FPosicao <= Length(FExpressao)) and
    (FExpressao[FPosicao] in ['a'..'z', 'A'..'Z', '0'..'9', '_']) do
    Inc(FPosicao);

  LNome := Copy(FExpressao, LInicio, FPosicao - LInicio);
  if FVariaveis = nil then
    raise ERTCExpressaoVariavelNaoDefinida.CreateFmt(
      'Variavel nao definida: %s',
      [LNome]);

  if not FVariaveis.TryGetValue(LNome, LValor) then
    raise ERTCExpressaoVariavelNaoDefinida.CreateFmt(
      'Variavel nao definida: %s',
      [LNome]);

  Result := LValor;
end;

end.
