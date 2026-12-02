unit uRFTRIBDecimal;

interface

uses
  System.SysUtils,
  System.Math;

type
  ERFTRIBDecimalFormatoInvalido = class(Exception)
  end;

  ERFTRIBDecimalOverflow = class(Exception)
  end;

  ERFTRIBDecimalDivisaoPorZero = class(Exception)
  end;

  { Decimal exato representado por texto canonico, independente de locale. }
  TRFTRIBDecimal = record
  private
    FValor: string;
    function GetValor: string;
  public
    property Valor: string read GetValor;
    function IsZero: Boolean;
    class operator Add(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class operator Subtract(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class operator Multiply(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class operator Divide(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class operator Negative(
      AValor: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class operator Implicit(AValor: Integer): TRFTRIBDecimal; static;
    class operator Implicit(AValor: Int64): TRFTRIBDecimal; static;
    class operator Implicit(AValor: Currency): TRFTRIBDecimal; static;
    class operator Implicit(AValor: Extended): TRFTRIBDecimal; static;
    class operator Implicit(const AValor: TRFTRIBDecimal): Currency; static;
    class operator Equal(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class operator NotEqual(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class operator GreaterThan(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class operator LessThan(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class operator GreaterThanOrEqual(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class operator LessThanOrEqual(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
  end;

  TRFTRIBDecimalUtil = class
  public
    class function DeTexto(const AValor: string): TRFTRIBDecimal; static;
    class function DeTextoExato(const AValor: string): TRFTRIBDecimal; static;
    class function DeInteiro(AValor: Int64): TRFTRIBDecimal; static;
    class function DeCurrency(AValor: Currency): TRFTRIBDecimal; static;
    class function Um: TRFTRIBDecimal; static;
    class function Zero: TRFTRIBDecimal; static;
    class function Negativo(const AValor: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function Texto(const AValor: TRFTRIBDecimal): string; static;
    class function Somar(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function SomarExato(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function Subtrair(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function SubtrairExato(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function Multiplicar(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function MultiplicarExato(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function Dividir(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function DividirDecimal128(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function MultiplicarPorCem(
      const AValor: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function DividirPorCem(
      const AValor: TRFTRIBDecimal): TRFTRIBDecimal; static;
    class function Arredondar(
      const AValor: TRFTRIBDecimal;
      ADecimais: Integer): TRFTRIBDecimal; static;
    class function Igual(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class function Diferente(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class function Menor(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class function Maior(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class function MenorOuIgual(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class function MaiorOuIgual(
      A: TRFTRIBDecimal;
      B: TRFTRIBDecimal): Boolean; static;
    class function FormatarMoeda(
      const AValor: TRFTRIBDecimal): string; static;
    class function FormatarAliquota(
      const AValor: TRFTRIBDecimal): string; static;
    class function FormatarQuantidade(
      const AValor: TRFTRIBDecimal): string; static;
    class function CurrencyParaDecimal(
      AValor: Currency): TRFTRIBDecimal; static;
    class function DecimalParaCurrency(
      const AValor: TRFTRIBDecimal): Currency; static;
    class function ParaDouble(
      const AValor: TRFTRIBDecimal): Double; static;
  end;

const
  { Precisao dos calculos intermediarios, igual a ArredondamentoUtils.java. }
  PRECISAO_INTERNA = 8;
  { Quantidade de digitos significativos do MathContext.DECIMAL128 do Java. }
  PRECISAO_DECIMAL128 = 34;

implementation

const
  MAX_DIGITOS = 256;
  PRECISAO_DIVISAO = 40;

type
  TRFTRIBPartesDecimal = record
    Negativo: Boolean;
    Inteiro: string;
    Fracao: string;
  end;

function RemoverZerosEsquerda(const AValor: string): string;
begin
  Result := AValor;
  while (Length(Result) > 1) and (Result[1] = '0') do
    Delete(Result, 1, 1);
end;

function CompararAbs(
  A: string;
  B: string): Integer;
var
  LTotal: Integer;
begin
  LTotal := Length(A) - Length(B);
  if LTotal <> 0 then
    Exit(LTotal);
  Result := CompareStr(A, B);
end;

function SomarAbs(
  A: string;
  B: string): string;
var
  LIndice: Integer;
  LDigitosB: string;
  LSoma: Integer;
  LCarry: Integer;
  LResultado: string;
begin
  LIndice := Length(A);
  LDigitosB := B;
  LResultado := '';
  LCarry := 0;
  while (LIndice > 0) or (Length(LDigitosB) > 0) do
  begin
    LSoma := LCarry;
    if LIndice > 0 then
    begin
      LSoma := Ord(A[LIndice]) - Ord('0');
      LSoma := LSoma + LCarry;
      Dec(LIndice);
    end;
    if Length(LDigitosB) > 0 then
    begin
      LSoma := LSoma + Ord(LDigitosB[Length(LDigitosB)]) - Ord('0');
      Delete(LDigitosB, Length(LDigitosB), 1);
    end;
    LResultado := Chr(Ord('0') + (LSoma mod 10)) + LResultado;
    LCarry := LSoma div 10;
  end;
  if LCarry > 0 then
    LResultado := Chr(Ord('0') + LCarry) + LResultado;
  Result := RemoverZerosEsquerda(LResultado);
end;

function SubtrairAbs(
  A: string;
  B: string): string;
var
  LValor: string;
  LDigitosB: string;
  LIndice: Integer;
  LIndiceEmprestimo: Integer;
  LSubtracao: Integer;
  LEmprestimo: Boolean;
  LResultado: string;
begin
  if CompararAbs(A, B) < 0 then
    raise ERFTRIBDecimalOverflow.Create(
      'Subtracao interna invalida: minuendo menor que subtraendo');

  LValor := A;
  LDigitosB := B;
  LIndice := Length(LValor);
  LResultado := '';
  while LIndice > 0 do
  begin
    LSubtracao := Ord(LValor[LIndice]) - Ord('0');
    if Length(LDigitosB) > 0 then
    begin
      LSubtracao := LSubtracao -
        (Ord(LDigitosB[Length(LDigitosB)]) - Ord('0'));
      Delete(LDigitosB, Length(LDigitosB), 1);
    end;
    LEmprestimo := False;
    if LSubtracao < 0 then
    begin
      LSubtracao := LSubtracao + 10;
      LEmprestimo := True;
    end;
    LResultado := Chr(Ord('0') + LSubtracao) + LResultado;
    Dec(LIndice);
    if LEmprestimo then
    begin
      LIndiceEmprestimo := LIndice;
      while (LIndiceEmprestimo > 0) and
        (LValor[LIndiceEmprestimo] = '0') do
      begin
        LValor[LIndiceEmprestimo] := '9';
        Dec(LIndiceEmprestimo);
      end;
      if LIndiceEmprestimo > 0 then
        LValor[LIndiceEmprestimo] :=
          Chr(Ord(LValor[LIndiceEmprestimo]) - 1);
    end;
  end;
  Result := RemoverZerosEsquerda(LResultado);
end;

function MultiplicarPorDigito(
  A: string;
  ADigito: Integer): string;
var
  LIndice: Integer;
  LProduto: Integer;
  LCarry: Integer;
  LResultado: string;
begin
  LIndice := Length(A);
  LResultado := '';
  LCarry := 0;
  while LIndice > 0 do
  begin
    LProduto := (Ord(A[LIndice]) - Ord('0')) * ADigito + LCarry;
    LResultado := Chr(Ord('0') + (LProduto mod 10)) + LResultado;
    LCarry := LProduto div 10;
    Dec(LIndice);
  end;
  while LCarry > 0 do
  begin
    LResultado := Chr(Ord('0') + (LCarry mod 10)) + LResultado;
    LCarry := LCarry div 10;
  end;
  Result := RemoverZerosEsquerda(LResultado);
end;

function MultiplicarAbs(
  A: string;
  B: string): string;
var
  LJ: Integer;
  LPosicao: Integer;
  LParte: string;
  LDeslocada: string;
begin
  Result := '0';
  LPosicao := 0;
  for LJ := Length(B) downto 1 do
  begin
    if B[LJ] <> '0' then
    begin
      LParte := MultiplicarPorDigito(A, Ord(B[LJ]) - Ord('0'));
      LDeslocada := LParte + StringOfChar('0', LPosicao);
      Result := SomarAbs(Result, LDeslocada);
    end;
    Inc(LPosicao);
  end;
end;

function DividirAbs(
  ANumerador: string;
  ADenominador: string;
  out AResto: string): string;
var
  LIndice: Integer;
  LResto: string;
  LQuociente: string;
  LDigito: Integer;
begin
  if ADenominador = '0' then
    raise ERFTRIBDecimalDivisaoPorZero.Create('Divisao por zero');

  LResto := '0';
  LQuociente := '';
  for LIndice := 1 to Length(ANumerador) do
  begin
    LResto := SomarAbs(MultiplicarAbs(LResto, '10'), ANumerador[LIndice]);
    LDigito := 0;
    while CompararAbs(LResto, ADenominador) >= 0 do
    begin
      LResto := SubtrairAbs(LResto, ADenominador);
      Inc(LDigito);
    end;
    LQuociente := LQuociente + Chr(Ord('0') + LDigito);
  end;
  AResto := LResto;
  Result := RemoverZerosEsquerda(LQuociente);
end;

function ExtrairPartes(const AValor: string): TRFTRIBPartesDecimal;
var
  LIndice: Integer;
  LInicio: Integer;
  LInicioInteiro: Integer;
  LFimInteiro: Integer;
  LTexto: string;
  LSeparador: Integer;
  LQuantidadeDigitos: Integer;
begin
  LTexto := Trim(AValor);
  if LTexto = '' then
    raise ERFTRIBDecimalFormatoInvalido.Create('Valor decimal vazio');

  Result.Negativo := False;
  LIndice := 1;
  if CharInSet(LTexto[LIndice], ['+', '-']) then
  begin
    Result.Negativo := LTexto[LIndice] = '-';
    Inc(LIndice);
  end;
  if LIndice > Length(LTexto) then
    raise ERFTRIBDecimalFormatoInvalido.CreateFmt(
      'Valor decimal invalido: %s',
      [AValor]);

  LInicio := LIndice;
  while (LIndice <= Length(LTexto)) and
    CharInSet(LTexto[LIndice], ['0'..'9']) do
    Inc(LIndice);
  LInicioInteiro := LInicio;
  LFimInteiro := LIndice - 1;
  LQuantidadeDigitos := LIndice - LInicio;

  LSeparador := 0;
  if (LIndice <= Length(LTexto)) and (LTexto[LIndice] = '.') then
  begin
    LSeparador := LIndice;
    Inc(LIndice);
    LInicio := LIndice;
    while (LIndice <= Length(LTexto)) and
      CharInSet(LTexto[LIndice], ['0'..'9']) do
      Inc(LIndice);
    LQuantidadeDigitos := LQuantidadeDigitos + (LIndice - LInicio);
  end;

  if (LQuantidadeDigitos = 0) or (LIndice <= Length(LTexto)) then
    raise ERFTRIBDecimalFormatoInvalido.CreateFmt(
      'Valor decimal invalido: %s',
      [AValor]);

  if LSeparador > 0 then
  begin
    Result.Inteiro := RemoverZerosEsquerda(Copy(
      LTexto,
      LInicioInteiro,
      LFimInteiro - LInicioInteiro + 1));
    Result.Fracao := Copy(LTexto, LSeparador + 1, Length(LTexto) - LSeparador);
  end
  else
  begin
    Result.Inteiro := RemoverZerosEsquerda(Copy(
      LTexto,
      LInicioInteiro,
      LFimInteiro - LInicioInteiro + 1));
    Result.Fracao := '';
  end;
  if (LSeparador > 0) and (Result.Fracao = '') then
    raise ERFTRIBDecimalFormatoInvalido.CreateFmt(
      'Valor decimal invalido: %s',
      [AValor]);
  if Result.Inteiro = '' then
    Result.Inteiro := '0';
  if Length(Result.Inteiro) + Length(Result.Fracao) > MAX_DIGITOS then
    raise ERFTRIBDecimalOverflow.CreateFmt(
      'Valor decimal excede %d digitos',
      [MAX_DIGITOS]);
end;

function MontarPartes(
  AInteiro: string;
  AFracao: string;
  ANegativo: Boolean): TRFTRIBPartesDecimal;
begin
  Result.Negativo := ANegativo;
  Result.Inteiro := AInteiro;
  Result.Fracao := AFracao;
end;

function MontarTexto(
  const APartes: TRFTRIBPartesDecimal): string;
var
  LInteiro: string;
  LFracao: string;
begin
  LInteiro := RemoverZerosEsquerda(APartes.Inteiro);
  LFracao := APartes.Fracao;
  while (Length(LFracao) > 0) and
    (LFracao[Length(LFracao)] = '0') do
    Delete(LFracao, Length(LFracao), 1);

  if (LInteiro = '0') and (LFracao = '') then
    Exit('0');

  Result := LInteiro;
  if LFracao <> '' then
    Result := Result + '.' + LFracao;
  if APartes.Negativo then
    Result := '-' + Result;
end;

function CompararDecimais(
  const A: string;
  const B: string): Integer;
var
  LPartesA: TRFTRIBPartesDecimal;
  LPartesB: TRFTRIBPartesDecimal;
  LZeroA: Boolean;
  LZeroB: Boolean;
  LEscala: Integer;
  LFracaoA: string;
  LFracaoB: string;
  LResultado: Integer;
begin
  LPartesA := ExtrairPartes(A);
  LPartesB := ExtrairPartes(B);
  LZeroA := (LPartesA.Inteiro = '0') and (LPartesA.Fracao = '');
  LZeroB := (LPartesB.Inteiro = '0') and (LPartesB.Fracao = '');

  if LZeroA and LZeroB then
    Exit(0);
  if LZeroA then
  begin
    if LPartesB.Negativo then
      Exit(1)
    else
      Exit(-1);
  end;
  if LZeroB then
  begin
    if LPartesA.Negativo then
      Exit(-1)
    else
      Exit(1);
  end;
  if LPartesA.Negativo <> LPartesB.Negativo then
  begin
    if LPartesA.Negativo then
      Exit(-1)
    else
      Exit(1);
  end;

  if CompararAbs(LPartesA.Inteiro, LPartesB.Inteiro) <> 0 then
  begin
    LResultado := CompararAbs(LPartesA.Inteiro, LPartesB.Inteiro);
    if LPartesA.Negativo then
      LResultado := -LResultado;
    Result := LResultado;
    Exit;
  end;

  LEscala := Max(Length(LPartesA.Fracao), Length(LPartesB.Fracao));
  LFracaoA := LPartesA.Fracao +
    StringOfChar('0', LEscala - Length(LPartesA.Fracao));
  LFracaoB := LPartesB.Fracao +
    StringOfChar('0', LEscala - Length(LPartesB.Fracao));
  LResultado := CompareStr(LFracaoA, LFracaoB);
  if (LResultado <> 0) and LPartesA.Negativo then
    LResultado := -LResultado;
  Result := LResultado;
end;

function ArredondarTextoMagnitude(
  AInteiro: string;
  AFracao: string;
  ADecimais: Integer): TRFTRIBPartesDecimal;
var
  LInteiro: string;
  LFracao: string;
  LProximo: string;
  LResto: string;
  LUltimoDigito: string;
  LArredonda: Boolean;
  LImpar: Boolean;
begin
  LInteiro := RemoverZerosEsquerda(AInteiro);
  LFracao := AFracao;

  if Length(LFracao) <= ADecimais then
  begin
    while Length(LFracao) < ADecimais do
      LFracao := LFracao + '0';
    Exit(MontarPartes(LInteiro, LFracao, False));
  end;

  LProximo := Copy(LFracao, ADecimais + 1, 1);
  LResto := Copy(LFracao, ADecimais + 2, Length(LFracao) - ADecimais - 1);
  LArredonda := False;
  if LProximo > '5' then
    LArredonda := True
  else if LProximo = '5' then
  begin
    { Em HALF_EVEN, zeros à direita do 5 não alteram o empate. O resto só
      força arredondamento para cima quando contém algum dígito diferente
      de zero. Exemplo: 1.2500 deve permanecer 1.2. }
    if (LResto <> '') and
       (LResto <> StringOfChar('0', Length(LResto))) then
      LArredonda := True
    else
    begin
      if ADecimais > 0 then
      begin
        LUltimoDigito := Copy(LFracao, ADecimais, 1);
        LImpar := Pos(LUltimoDigito[1], '13579') > 0;
      end
      else
        LImpar := Pos(
          Copy(LInteiro, Length(LInteiro), 1)[1], '13579') > 0;
      LArredonda := LImpar;
    end;
  end;

  LFracao := Copy(LFracao, 1, ADecimais);
  if LArredonda then
  begin
    LFracao := SomarAbs(LFracao, '1');
    if Length(LFracao) > ADecimais then
    begin
      LFracao := Copy(LFracao, 2, ADecimais);
      LInteiro := SomarAbs(LInteiro, '1');
    end;
    while Length(LFracao) < ADecimais do
      LFracao := '0' + LFracao;
  end;
  Result := MontarPartes(LInteiro, LFracao, False);
end;

function ArredondarTexto(
  const AValor: string;
  ADecimais: Integer): string;
var
  LPartes: TRFTRIBPartesDecimal;
  LArredondado: TRFTRIBPartesDecimal;
begin
  if ADecimais < 0 then
    raise ERFTRIBDecimalFormatoInvalido.Create(
      'Quantidade de decimais nao pode ser negativa');
  if ADecimais > 18 then
    raise ERFTRIBDecimalFormatoInvalido.Create(
      'Quantidade de decimais excede o limite suportado');

  LPartes := ExtrairPartes(AValor);
  LArredondado := ArredondarTextoMagnitude(
    LPartes.Inteiro,
    LPartes.Fracao,
    ADecimais);
  LArredondado.Negativo := LPartes.Negativo and
    ((LArredondado.Inteiro <> '0') or (LArredondado.Fracao <> ''));
  Result := MontarTexto(LArredondado);
end;

function AdicionarTexto(
  A: string;
  B: string): string;
var
  LPartesA: TRFTRIBPartesDecimal;
  LPartesB: TRFTRIBPartesDecimal;
  LEscala: Integer;
  LCoeeficienteA: string;
  LCoeeficienteB: string;
  LResultado: string;
  LNegativo: Boolean;
begin
  LPartesA := ExtrairPartes(A);
  LPartesB := ExtrairPartes(B);
  LEscala := Max(Length(LPartesA.Fracao), Length(LPartesB.Fracao));
  LCoeeficienteA := LPartesA.Inteiro + LPartesA.Fracao +
    StringOfChar('0', LEscala - Length(LPartesA.Fracao));
  LCoeeficienteB := LPartesB.Inteiro + LPartesB.Fracao +
    StringOfChar('0', LEscala - Length(LPartesB.Fracao));
  LCoeeficienteA := RemoverZerosEsquerda(LCoeeficienteA);
  LCoeeficienteB := RemoverZerosEsquerda(LCoeeficienteB);

  if LPartesA.Negativo = LPartesB.Negativo then
  begin
    LResultado := SomarAbs(LCoeeficienteA, LCoeeficienteB);
    LNegativo := LPartesA.Negativo;
  end
  else if CompararAbs(LCoeeficienteA, LCoeeficienteB) >= 0 then
  begin
    LResultado := SubtrairAbs(LCoeeficienteA, LCoeeficienteB);
    LNegativo := LPartesA.Negativo;
  end
  else
  begin
    LResultado := SubtrairAbs(LCoeeficienteB, LCoeeficienteA);
    LNegativo := LPartesB.Negativo;
  end;

  while Length(LResultado) <= LEscala do
    LResultado := '0' + LResultado;
  Result := MontarTexto(MontarPartes(
    Copy(LResultado, 1, Length(LResultado) - LEscala),
    Copy(LResultado, Length(LResultado) - LEscala + 1, LEscala),
    LNegativo));
end;

function SubtrairTexto(
  A: string;
  B: string): string;
var
  LPartesB: TRFTRIBPartesDecimal;
begin
  LPartesB := ExtrairPartes(B);
  Result := AdicionarTexto(A, MontarTexto(MontarPartes(
    LPartesB.Inteiro,
    LPartesB.Fracao,
    not LPartesB.Negativo)));
end;

function MultiplicarTexto(
  A: string;
  B: string): string;
var
  LPartesA: TRFTRIBPartesDecimal;
  LPartesB: TRFTRIBPartesDecimal;
  LCoeeficiente: string;
  LEscala: Integer;
  LResultado: string;
begin
  LPartesA := ExtrairPartes(A);
  LPartesB := ExtrairPartes(B);
  LCoeeficiente := MultiplicarAbs(
    LPartesA.Inteiro + LPartesA.Fracao,
    LPartesB.Inteiro + LPartesB.Fracao);
  LEscala := Length(LPartesA.Fracao) + Length(LPartesB.Fracao);
  while Length(LCoeeficiente) <= LEscala do
    LCoeeficiente := '0' + LCoeeficiente;
  LResultado := MontarTexto(MontarPartes(
    Copy(LCoeeficiente, 1, Length(LCoeeficiente) - LEscala),
    Copy(LCoeeficiente, Length(LCoeeficiente) - LEscala + 1, LEscala),
    LPartesA.Negativo xor LPartesB.Negativo));
  Result := ArredondarTexto(LResultado, PRECISAO_INTERNA);
end;

function DividirTexto(
  A: string;
  B: string): string;
var
  LPartesA: TRFTRIBPartesDecimal;
  LPartesB: TRFTRIBPartesDecimal;
  LNumerador: string;
  LDenominador: string;
  LQuocienteInteiro: string;
  LResto: string;
  LFracao: string;
  LTemporario: string;
  LDigito: Integer;
  LIndice: Integer;
  LResultado: string;
begin
  LPartesA := ExtrairPartes(A);
  LPartesB := ExtrairPartes(B);
  if (LPartesB.Inteiro = '0') and (LPartesB.Fracao = '') then
    raise ERFTRIBDecimalDivisaoPorZero.Create('Divisao por zero');

  LNumerador := LPartesA.Inteiro + LPartesA.Fracao +
    StringOfChar('0', Length(LPartesB.Fracao));
  LDenominador := LPartesB.Inteiro + LPartesB.Fracao +
    StringOfChar('0', Length(LPartesA.Fracao));
  LNumerador := RemoverZerosEsquerda(LNumerador);
  LDenominador := RemoverZerosEsquerda(LDenominador);

  LQuocienteInteiro := DividirAbs(LNumerador, LDenominador, LResto);
  LFracao := '';
  for LIndice := 1 to PRECISAO_DIVISAO do
  begin
    if LResto = '0' then
      Break;
    LTemporario := MultiplicarAbs(LResto, '10');
    LResultado := DividirAbs(LTemporario, LDenominador, LResto);
    if LResultado = '0' then
      LDigito := 0
    else
      LDigito := Ord(LResultado[1]) - Ord('0');
    LFracao := LFracao + Chr(Ord('0') + LDigito);
  end;

  LResultado := MontarTexto(MontarPartes(
    LQuocienteInteiro,
    LFracao,
    LPartesA.Negativo xor LPartesB.Negativo));
  Result := ArredondarTexto(LResultado, PRECISAO_INTERNA);
end;

function MultiplicarTextoExato(
  A: string;
  B: string): string;
var
  LPartesA: TRFTRIBPartesDecimal;
  LPartesB: TRFTRIBPartesDecimal;
  LCoeeficiente: string;
  LEscala: Integer;
begin
  LPartesA := ExtrairPartes(A);
  LPartesB := ExtrairPartes(B);
  LCoeeficiente := MultiplicarAbs(
    LPartesA.Inteiro + LPartesA.Fracao,
    LPartesB.Inteiro + LPartesB.Fracao);
  LEscala := Length(LPartesA.Fracao) + Length(LPartesB.Fracao);
  while Length(LCoeeficiente) <= LEscala do
    LCoeeficiente := '0' + LCoeeficiente;
  Result := MontarTexto(MontarPartes(
    Copy(LCoeeficiente, 1, Length(LCoeeficiente) - LEscala),
    Copy(LCoeeficiente, Length(LCoeeficiente) - LEscala + 1, LEscala),
    LPartesA.Negativo xor LPartesB.Negativo));
end;

function ContarDigitosSignificativos(
  const AInteiro: string;
  const AFracao: string): Integer;
var
  LCoeficiente: string;
begin
  LCoeficiente := RemoverZerosEsquerda(AInteiro + AFracao);
  if LCoeficiente = '0' then
    Result := 0
  else
    Result := Length(LCoeficiente);
end;

function ArredondarDecimal128(
  const AInteiro: string;
  const AFracao: string;
  ANegativo: Boolean;
  ARestoNaoZero: Boolean): string;
var
  LCoeficiente: string;
  LRetido: string;
  LDescartado: string;
  LRestante: string;
  LUltimoDigito: Char;
  LPrimeiroDescartado: Char;
  LDescartados: Integer;
  LEscala: Integer;
  LArredonda: Boolean;
  LPartes: TRFTRIBPartesDecimal;
begin
  LCoeficiente := RemoverZerosEsquerda(AInteiro + AFracao);
  if LCoeficiente = '0' then
    Exit('0');
  if Length(LCoeficiente) <= PRECISAO_DECIMAL128 then
    Exit(MontarTexto(MontarPartes(AInteiro, AFracao, ANegativo)));

  LDescartados := Length(LCoeficiente) - PRECISAO_DECIMAL128;
  LRetido := Copy(LCoeficiente, 1, PRECISAO_DECIMAL128);
  LDescartado := Copy(
    LCoeficiente,
    PRECISAO_DECIMAL128 + 1,
    Length(LCoeficiente) - PRECISAO_DECIMAL128);
  LPrimeiroDescartado := LDescartado[1];
  LRestante := Copy(LDescartado, 2, Length(LDescartado) - 1);
  LUltimoDigito := LRetido[Length(LRetido)];

  LArredonda := LPrimeiroDescartado > '5';
  if LPrimeiroDescartado = '5' then
  begin
    if (Pos('1', LRestante) > 0) or (Pos('2', LRestante) > 0) or
       (Pos('3', LRestante) > 0) or (Pos('4', LRestante) > 0) or
       (Pos('5', LRestante) > 0) or (Pos('6', LRestante) > 0) or
       (Pos('7', LRestante) > 0) or (Pos('8', LRestante) > 0) or
       (Pos('9', LRestante) > 0) or ARestoNaoZero then
      LArredonda := True
    else
      LArredonda := Pos(LUltimoDigito, '13579') > 0;
  end;

  if LArredonda then
    LRetido := SomarAbs(LRetido, '1');

  LEscala := Length(AFracao) - LDescartados;
  if LEscala < 0 then
  begin
    LRetido := LRetido + StringOfChar('0', -LEscala);
    LEscala := 0;
  end;
  while Length(LRetido) <= LEscala do
    LRetido := '0' + LRetido;
  LPartes := MontarPartes(
    Copy(LRetido, 1, Length(LRetido) - LEscala),
    Copy(LRetido, Length(LRetido) - LEscala + 1, LEscala),
    ANegativo);
  Result := MontarTexto(LPartes);
end;

function DividirTextoDecimal128(
  A: string;
  B: string): string;
var
  LPartesA: TRFTRIBPartesDecimal;
  LPartesB: TRFTRIBPartesDecimal;
  LNumerador: string;
  LDenominador: string;
  LQuocienteInteiro: string;
  LResto: string;
  LFracao: string;
  LTemporario: string;
  LDigito: Integer;
  LIndice: Integer;
  LResultado: string;
  LLimiteDigitos: Integer;
  LNegativo: Boolean;
begin
  LPartesA := ExtrairPartes(A);
  LPartesB := ExtrairPartes(B);
  if (LPartesB.Inteiro = '0') and (LPartesB.Fracao = '') then
    raise ERFTRIBDecimalDivisaoPorZero.Create('Divisao por zero');

  LNumerador := LPartesA.Inteiro + LPartesA.Fracao +
    StringOfChar('0', Length(LPartesB.Fracao));
  LDenominador := LPartesB.Inteiro + LPartesB.Fracao +
    StringOfChar('0', Length(LPartesA.Fracao));
  LNumerador := RemoverZerosEsquerda(LNumerador);
  LDenominador := RemoverZerosEsquerda(LDenominador);
  LQuocienteInteiro := DividirAbs(LNumerador, LDenominador, LResto);
  LFracao := '';
  LLimiteDigitos := (MAX_DIGITOS * 2) + PRECISAO_DECIMAL128 + 1;

  for LIndice := 1 to LLimiteDigitos do
  begin
    if (LResto = '0') or
       (ContarDigitosSignificativos(LQuocienteInteiro, LFracao) >
        PRECISAO_DECIMAL128) then
      Break;
    LTemporario := MultiplicarAbs(LResto, '10');
    LResultado := DividirAbs(LTemporario, LDenominador, LResto);
    if LResultado = '0' then
      LDigito := 0
    else
      LDigito := Ord(LResultado[1]) - Ord('0');
    LFracao := LFracao + Chr(Ord('0') + LDigito);
  end;

  if (LResto <> '0') and
     (ContarDigitosSignificativos(LQuocienteInteiro, LFracao) <=
      PRECISAO_DECIMAL128) then
    raise ERFTRIBDecimalOverflow.Create(
      'A divisao excede o limite de precisao decimal suportado');

  LNegativo := LPartesA.Negativo xor LPartesB.Negativo;
  LResultado := ArredondarDecimal128(
    LQuocienteInteiro, LFracao, LNegativo, LResto <> '0');
  if Length(LResultado) > MAX_DIGITOS + 2 then
    raise ERFTRIBDecimalOverflow.CreateFmt(
      'Resultado da divisao excede %d digitos', [MAX_DIGITOS]);
  Result := LResultado;
end;

function CriarDecimal(const AValor: string): TRFTRIBDecimal;
begin
  Result.FValor := ArredondarTexto(AValor, PRECISAO_INTERNA);
end;

function CriarDecimalExato(const AValor: string): TRFTRIBDecimal;
var
  LPartes: TRFTRIBPartesDecimal;
begin
  LPartes := ExtrairPartes(AValor);
  Result.FValor := MontarTexto(LPartes);
end;

function FormatarCasas(
  const AValor: TRFTRIBDecimal;
  ADecimais: Integer): string;
var
  LTexto: string;
  LPosicao: Integer;
begin
  LTexto := TRFTRIBDecimalUtil.Texto(
    TRFTRIBDecimalUtil.Arredondar(AValor, ADecimais));
  LPosicao := Pos('.', LTexto);
  if LPosicao = 0 then
  begin
    Result := LTexto + '.' + StringOfChar('0', ADecimais);
    Exit;
  end;
  while Length(LTexto) - LPosicao < ADecimais do
    LTexto := LTexto + '0';
  Result := LTexto;
end;

function TRFTRIBDecimal.IsZero: Boolean;
begin
  Result := (FValor = '') or (FValor = '0');
end;

function TRFTRIBDecimal.GetValor: string;
begin
  if FValor = '' then
    Result := '0'
  else
    Result := FValor;
end;

class function TRFTRIBDecimalUtil.DeTexto(
  const AValor: string): TRFTRIBDecimal;
begin
  Result := CriarDecimal(AValor);
end;

class function TRFTRIBDecimalUtil.DeTextoExato(
  const AValor: string): TRFTRIBDecimal;
begin
  Result := CriarDecimalExato(AValor);
end;

class function TRFTRIBDecimalUtil.DeInteiro(
  AValor: Int64): TRFTRIBDecimal;
begin
  Result := CriarDecimal(IntToStr(AValor));
end;

class function TRFTRIBDecimalUtil.DeCurrency(
  AValor: Currency): TRFTRIBDecimal;
begin
  Result := CurrencyParaDecimal(AValor);
end;

class function TRFTRIBDecimalUtil.Um: TRFTRIBDecimal;
begin
  Result := DeInteiro(1);
end;

class function TRFTRIBDecimalUtil.Zero: TRFTRIBDecimal;
begin
  Result.FValor := '0';
end;

class function TRFTRIBDecimalUtil.Negativo(
  const AValor: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := Subtrair(Zero, AValor);
end;

class function TRFTRIBDecimalUtil.Texto(
  const AValor: TRFTRIBDecimal): string;
begin
  if AValor.FValor = '' then
    Result := '0'
  else
    Result := AValor.FValor;
end;

class function TRFTRIBDecimalUtil.Somar(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := CriarDecimal(AdicionarTexto(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)));
end;

class function TRFTRIBDecimalUtil.SomarExato(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := CriarDecimalExato(AdicionarTexto(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)));
end;

class function TRFTRIBDecimalUtil.Subtrair(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := CriarDecimal(SubtrairTexto(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)));
end;

class function TRFTRIBDecimalUtil.SubtrairExato(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := CriarDecimalExato(SubtrairTexto(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)));
end;

class function TRFTRIBDecimalUtil.Multiplicar(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := CriarDecimal(MultiplicarTexto(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)));
end;

class function TRFTRIBDecimalUtil.MultiplicarExato(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := CriarDecimalExato(MultiplicarTextoExato(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)));
end;

class function TRFTRIBDecimalUtil.Dividir(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := CriarDecimal(DividirTexto(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)));
end;

class function TRFTRIBDecimalUtil.DividirDecimal128(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := CriarDecimalExato(DividirTextoDecimal128(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)));
end;

class function TRFTRIBDecimalUtil.MultiplicarPorCem(
  const AValor: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.Multiplicar(
    AValor,
    TRFTRIBDecimalUtil.DeInteiro(100));
end;

class function TRFTRIBDecimalUtil.DividirPorCem(
  const AValor: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.Dividir(
    AValor,
    TRFTRIBDecimalUtil.DeInteiro(100));
end;

class function TRFTRIBDecimalUtil.Arredondar(
  const AValor: TRFTRIBDecimal;
  ADecimais: Integer): TRFTRIBDecimal;
begin
  Result := CriarDecimal(ArredondarTexto(
    TRFTRIBDecimalUtil.Texto(AValor),
    ADecimais));
end;

class function TRFTRIBDecimalUtil.Igual(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := CompararDecimais(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)) = 0;
end;

class function TRFTRIBDecimalUtil.Diferente(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := not Igual(A, B);
end;

class function TRFTRIBDecimalUtil.Menor(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := CompararDecimais(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)) < 0;
end;

class function TRFTRIBDecimalUtil.Maior(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := CompararDecimais(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)) > 0;
end;

class function TRFTRIBDecimalUtil.MenorOuIgual(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := CompararDecimais(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)) <= 0;
end;

class function TRFTRIBDecimalUtil.MaiorOuIgual(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := CompararDecimais(
    TRFTRIBDecimalUtil.Texto(A),
    TRFTRIBDecimalUtil.Texto(B)) >= 0;
end;

class function TRFTRIBDecimalUtil.FormatarMoeda(
  const AValor: TRFTRIBDecimal): string;
begin
  Result := FormatarCasas(AValor, 2);
end;

class function TRFTRIBDecimalUtil.FormatarAliquota(
  const AValor: TRFTRIBDecimal): string;
var
  LTexto: string;
begin
  LTexto := FormatarCasas(AValor, 4);
  while (Length(LTexto) > 0) and
    (LTexto[Length(LTexto)] = '0') and
    (LTexto[Length(LTexto) - 1] <> '.') do
    Delete(LTexto, Length(LTexto), 1);
  while (Length(LTexto) - Pos('.', LTexto) < 2) and
    (Pos('.', LTexto) > 0) do
    LTexto := LTexto + '0';
  Result := LTexto;
end;

class function TRFTRIBDecimalUtil.FormatarQuantidade(
  const AValor: TRFTRIBDecimal): string;
var
  LTexto: string;
  LTextoOriginal: string;
  LPosicao: Integer;
begin
  LTexto := FormatarCasas(AValor, 4);
  LTextoOriginal := Texto(AValor);
  LPosicao := Pos('.', LTexto);
  if LPosicao = 0 then
  begin
    Result := LTexto;
    Exit;
  end;
  if (Copy(LTexto, LPosicao + 1, 4) = '0000') and
    (Pos('.', LTextoOriginal) = 0) then
    Result := Copy(LTexto, 1, LPosicao - 1)
  else
    Result := LTexto;
end;

{ Formata um inteiro escalado por 10^4 como texto decimal com ponto
  (locale-independente). }
function EscaladoParaTexto(AEscalado: Int64): string;
var
  LInteiro: Int64;
  LFracao: Int64;
begin
  LInteiro := AEscalado div 10000;
  LFracao := Abs(AEscalado) mod 10000;
  Result := IntToStr(LInteiro) + '.' + Format('%.4d', [LFracao]);
end;

class function TRFTRIBDecimalUtil.CurrencyParaDecimal(
  AValor: Currency): TRFTRIBDecimal;
var
  LEscalado: Int64;
  LEscaladoDecimal: Extended;
begin
  LEscaladoDecimal := Round(Extended(AValor) * 10000);
  if LEscaladoDecimal > High(Int64) then
    raise ERFTRIBDecimalOverflow.Create(
      'Valor Currency excede o limite suportado');
  if LEscaladoDecimal < Low(Int64) then
    raise ERFTRIBDecimalOverflow.Create(
      'Valor Currency excede o limite suportado');
  LEscalado := Round(LEscaladoDecimal);
  Result := DeTexto(EscaladoParaTexto(LEscalado));
end;

class function TRFTRIBDecimalUtil.DecimalParaCurrency(
  const AValor: TRFTRIBDecimal): Currency;
var
  LTexto: string;
  LInteiro: string;
  LFracao: string;
  LNegativo: Boolean;
  LEscalado: Int64;
  LEscaladoDecimal: Extended;
  LPos: Integer;
begin
  LTexto := Texto(Arredondar(AValor, 4));
  LNegativo := (Copy(LTexto, 1, 1) = '-');
  if LNegativo then
    Delete(LTexto, 1, 1);

  LPos := Pos('.', LTexto);
  if LPos > 0 then
  begin
    LInteiro := Copy(LTexto, 1, LPos - 1);
    LFracao := Copy(LTexto, LPos + 1, Length(LTexto) - LPos);
  end
  else
  begin
    LInteiro := LTexto;
    LFracao := '';
  end;

  if LInteiro = '' then
    LInteiro := '0';
  while Length(LFracao) < 4 do
    LFracao := LFracao + '0';
  LFracao := Copy(LFracao, 1, 4);

  if not TryStrToInt64(LInteiro, LEscalado) then
    raise ERFTRIBDecimalOverflow.Create(
      'Valor decimal excede o limite suportado por Currency');
  LEscaladoDecimal := Extended(LEscalado) * 10000 +
    StrToInt64(LFracao);
  if LEscaladoDecimal > High(Int64) then
    raise ERFTRIBDecimalOverflow.Create(
      'Valor decimal excede o limite suportado por Currency');
  if LEscaladoDecimal < Low(Int64) then
    raise ERFTRIBDecimalOverflow.Create(
      'Valor decimal excede o limite suportado por Currency');
  LEscalado := Trunc(LEscaladoDecimal);
  if LNegativo then
    LEscalado := -LEscalado;
  Result := LEscalado / 10000;
end;

class function TRFTRIBDecimalUtil.ParaDouble(
  const AValor: TRFTRIBDecimal): Double;
var
  LFormatSettings: TFormatSettings;
begin
  LFormatSettings := TFormatSettings.Create('en-US');
  Result := StrToFloat(Texto(AValor), LFormatSettings);
end;

class operator TRFTRIBDecimal.Add(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.Somar(A, B);
end;

class operator TRFTRIBDecimal.Subtract(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.Subtrair(A, B);
end;

class operator TRFTRIBDecimal.Multiply(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.Multiplicar(A, B);
end;

class operator TRFTRIBDecimal.Divide(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.Dividir(A, B);
end;

class operator TRFTRIBDecimal.Negative(
  AValor: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.Negativo(AValor);
end;

class operator TRFTRIBDecimal.Implicit(AValor: Integer): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.DeInteiro(AValor);
end;

class operator TRFTRIBDecimal.Implicit(AValor: Int64): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.DeInteiro(AValor);
end;

class operator TRFTRIBDecimal.Implicit(AValor: Currency): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.CurrencyParaDecimal(AValor);
end;

class operator TRFTRIBDecimal.Implicit(AValor: Extended): TRFTRIBDecimal;
var
  LFormatSettings: TFormatSettings;
begin
  LFormatSettings := TFormatSettings.Create('en-US');
  Result := TRFTRIBDecimalUtil.DeTexto(FloatToStr(AValor, LFormatSettings));
end;

class operator TRFTRIBDecimal.Implicit(
  const AValor: TRFTRIBDecimal): Currency;
begin
  Result := TRFTRIBDecimalUtil.DecimalParaCurrency(AValor);
end;

class operator TRFTRIBDecimal.Equal(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := TRFTRIBDecimalUtil.Igual(A, B);
end;

class operator TRFTRIBDecimal.NotEqual(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := not TRFTRIBDecimalUtil.Igual(A, B);
end;

class operator TRFTRIBDecimal.GreaterThan(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := TRFTRIBDecimalUtil.Maior(A, B);
end;

class operator TRFTRIBDecimal.LessThan(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := TRFTRIBDecimalUtil.Menor(A, B);
end;

class operator TRFTRIBDecimal.GreaterThanOrEqual(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := TRFTRIBDecimalUtil.MaiorOuIgual(A, B);
end;

class operator TRFTRIBDecimal.LessThanOrEqual(
  A: TRFTRIBDecimal;
  B: TRFTRIBDecimal): Boolean;
begin
  Result := TRFTRIBDecimalUtil.MenorOuIgual(A, B);
end;

end.
