unit uRFTRIBAvaliadorExpressao;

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
  uRFTRIBDecimal;

type
  ERFTRIBAvaliadorExpressao = class(Exception)
  end;

  ERFTRIBAvaliadorExpressaoVariavelNaoDefinida = class(ERFTRIBAvaliadorExpressao)
  end;

  ERFTRIBAvaliadorExpressaoDivisaoPorZero = class(ERFTRIBAvaliadorExpressao)
  end;

  TRFTRIBAvaliadorExpressao = class
  public
    class function Avaliar(
      const AExpressao: string;
      const AVariaveis: TDictionary<string, TRFTRIBDecimal>): TRFTRIBDecimal; static;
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
  TRFTRIBParserExpressao = class
  private
    FExpressao: string;
    FPosicao: Integer;
    FVariaveis: TDictionary<string, TRFTRIBDecimal>;
    function ExpressaoE(): TRFTRIBDecimal;
    function Termo(): TRFTRIBDecimal;
    function Fator(): TRFTRIBDecimal;
    function Numero(): TRFTRIBDecimal;
    function Variavel(): TRFTRIBDecimal;
    procedure Espacos;
  end;

class function TRFTRIBAvaliadorExpressao.Avaliar(
  const AExpressao: string;
  const AVariaveis: TDictionary<string, TRFTRIBDecimal>): TRFTRIBDecimal;
var
  LParser: TRFTRIBParserExpressao;
  LResultado: TRFTRIBDecimal;
begin
  if Trim(AExpressao) = '' then
    raise ERFTRIBAvaliadorExpressao.Create(
      'A expressao aritmetica esta vazia.');

  if Assigned(AVariaveis) and
     AVariaveis.TryGetValue(Trim(AExpressao), Result) then
    Exit;

  LParser := TRFTRIBParserExpressao.Create;
  try
    LParser.FExpressao := AExpressao;
    LParser.FPosicao := 1;
    LParser.FVariaveis := AVariaveis;
    LResultado := LParser.ExpressaoE;
    LParser.Espacos;
    if LParser.FPosicao <= Length(LParser.FExpressao) then
      raise ERFTRIBAvaliadorExpressao.CreateFmt(
        'Expressao invalida near position %d: %s',
        [LParser.FPosicao, AExpressao]);
    Result := TRFTRIBDecimalUtil.Arredondar(LResultado, 8);
  finally
    LParser.Free;
  end;
end;

procedure TRFTRIBParserExpressao.Espacos;
begin
  while (FPosicao <= Length(FExpressao)) and
    CharInSet(FExpressao[FPosicao], [' ', #9, #10, #13]) do
    Inc(FPosicao);
end;

function TRFTRIBParserExpressao.ExpressaoE(): TRFTRIBDecimal;
var
  LValor: TRFTRIBDecimal;
  LOperador: Char;
begin
  LValor := Termo;
  while True do
  begin
    Espacos;
    if FPosicao > Length(FExpressao) then
      Break;

    LOperador := FExpressao[FPosicao];
    if not CharInSet(LOperador, ['+', '-']) then
      Break;

    Inc(FPosicao);
    if LOperador = '+' then
      LValor := TRFTRIBDecimalUtil.SomarExato(LValor, Termo)
    else
      LValor := TRFTRIBDecimalUtil.SubtrairExato(LValor, Termo);
  end;
  Result := LValor;
end;

function TRFTRIBParserExpressao.Termo(): TRFTRIBDecimal;
var
  LValor: TRFTRIBDecimal;
begin
  LValor := Fator;
  while True do
  begin
    Espacos;
    if FPosicao > Length(FExpressao) then
      Break;
    if not CharInSet(FExpressao[FPosicao], ['*', '/']) then
      Break;

    if FExpressao[FPosicao] = '*' then
    begin
      Inc(FPosicao);
      LValor := TRFTRIBDecimalUtil.MultiplicarExato(LValor, Fator);
    end
    else
    begin
      Inc(FPosicao);
      try
        LValor := TRFTRIBDecimalUtil.DividirDecimal128(LValor, Fator);
      except
        on E: ERFTRIBDecimalDivisaoPorZero do
          raise ERFTRIBAvaliadorExpressaoDivisaoPorZero.Create(
            'Divisao por zero na expressao: ' + FExpressao);
      end;
    end;
  end;
  Result := LValor;
end;

function TRFTRIBParserExpressao.Fator(): TRFTRIBDecimal;
begin
  Espacos;
  if FPosicao > Length(FExpressao) then
    raise ERFTRIBAvaliadorExpressao.Create('Expressao aritmetica incompleta');

  if FExpressao[FPosicao] = '+' then
  begin
    Inc(FPosicao);
    Result := Fator;
  end
  else if FExpressao[FPosicao] = '-' then
  begin
    Inc(FPosicao);
    Result := TRFTRIBDecimalUtil.SubtrairExato(
      TRFTRIBDecimalUtil.Zero,
      Fator);
  end
  else if FExpressao[FPosicao] = '(' then
  begin
    Inc(FPosicao);
    Result := ExpressaoE;
    Espacos;
    if (FPosicao > Length(FExpressao)) or (FExpressao[FPosicao] <> ')') then
      raise ERFTRIBAvaliadorExpressao.Create('Parentese nao fechado na expressao');
    Inc(FPosicao);
  end
  else if EhInicioNumero(FExpressao[FPosicao]) then
    Result := Numero
  else if CharInSet(FExpressao[FPosicao], ['a'..'z', 'A'..'Z', '_']) then
    Result := Variavel
  else
    raise ERFTRIBAvaliadorExpressao.CreateFmt(
      'Caractere invalido na expressao: %s',
      [FExpressao[FPosicao]]);
end;

function TRFTRIBParserExpressao.Numero(): TRFTRIBDecimal;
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
    raise ERFTRIBAvaliadorExpressao.CreateFmt('Numero invalido: %s', [LTexto]);

  if (LSeparador > 0) and (Pos('.', Copy(LTexto, LSeparador + 1)) > 0) then
    raise ERFTRIBAvaliadorExpressao.CreateFmt('Numero invalido: %s', [LTexto]);

  if (LSeparador > 0) and
     ((LSeparador = Length(LTexto)) or
      not EhDigito(LTexto[LSeparador + 1])) then
    raise ERFTRIBAvaliadorExpressao.CreateFmt('Numero invalido: %s', [LTexto]);

  Result := TRFTRIBDecimalUtil.DeTextoExato(LTexto);
end;

function TRFTRIBParserExpressao.Variavel(): TRFTRIBDecimal;
var
  LInicio: Integer;
  LNome: string;
  LValor: TRFTRIBDecimal;
begin
  LInicio := FPosicao;
  while (FPosicao <= Length(FExpressao)) and
    CharInSet(FExpressao[FPosicao], ['a'..'z', 'A'..'Z', '0'..'9', '_']) do
    Inc(FPosicao);

  LNome := Copy(FExpressao, LInicio, FPosicao - LInicio);
  if FVariaveis = nil then
    raise ERFTRIBAvaliadorExpressaoVariavelNaoDefinida.CreateFmt(
      'Variavel nao definida: %s',
      [LNome]);

  if not FVariaveis.TryGetValue(LNome, LValor) then
    raise ERFTRIBAvaliadorExpressaoVariavelNaoDefinida.CreateFmt(
      'Variavel nao definida: %s',
      [LNome]);

  Result := LValor;
end;

end.
