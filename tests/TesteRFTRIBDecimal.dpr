program TesteRFTRIBDecimal;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas';

procedure AssertEquals(const AEsperado, AObtido, ACaso: string);
begin
  if AEsperado <> AObtido then
    raise Exception.CreateFmt(
      '%s: esperado "%s", obtido "%s"', [ACaso, AEsperado, AObtido]);
end;

procedure TestarArredondamentoHalfEven;
begin
  AssertEquals(
    '1.23456788',
    TRFTRIBDecimalUtil.Texto(TRFTRIBDecimalUtil.Arredondar(
      TRFTRIBDecimalUtil.DeTexto('1.234567885'), 8)),
    'empate com digito retido par');
  AssertEquals(
    '1.2345679',
    TRFTRIBDecimalUtil.Texto(TRFTRIBDecimalUtil.Arredondar(
      TRFTRIBDecimalUtil.DeTexto('1.234567895'), 8)),
    'empate com digito retido impar');
  AssertEquals(
    '-1.23456788',
    TRFTRIBDecimalUtil.Texto(TRFTRIBDecimalUtil.Arredondar(
      TRFTRIBDecimalUtil.DeTexto('-1.234567885'), 8)),
    'empate negativo com digito retido par');
  AssertEquals(
    '1.24',
    TRFTRIBDecimalUtil.FormatarMoeda(
      TRFTRIBDecimalUtil.DeTexto('1.235')),
    'formatacao monetaria HALF_EVEN');
  AssertEquals(
    '1.24',
    TRFTRIBDecimalUtil.FormatarMoeda(
      TRFTRIBDecimalUtil.DeTexto('1.245')),
    'formatacao monetaria com digito retido par');
end;

procedure TestarPrecisaoIntermediariaEFormatacao;
begin
  AssertEquals(
    '0.33333333',
    TRFTRIBDecimalUtil.Texto(TRFTRIBDecimalUtil.Dividir(
      TRFTRIBDecimalUtil.DeInteiro(1),
      TRFTRIBDecimalUtil.DeInteiro(3))),
    'divisao na precisao interna de 8 casas');
  AssertEquals(
    '0.208',
    TRFTRIBDecimalUtil.FormatarAliquota(
      TRFTRIBDecimalUtil.DeTexto('0.208')),
    'aliquota com zeros finais removidos');
  AssertEquals(
    '0.20',
    TRFTRIBDecimalUtil.FormatarAliquota(
      TRFTRIBDecimalUtil.DeTexto('0.2000')),
    'aliquota com minimo de duas casas');
  AssertEquals(
    '5',
    TRFTRIBDecimalUtil.FormatarQuantidade(
      TRFTRIBDecimalUtil.DeTexto('5')),
    'quantidade inteira');
  AssertEquals(
    '5.0001',
    TRFTRIBDecimalUtil.FormatarQuantidade(
      TRFTRIBDecimalUtil.DeTexto('5.0001')),
    'quantidade fracionaria');
end;

procedure TestarDivisaoPorZero;
var
  LRejeitada: Boolean;
begin
  LRejeitada := False;
  try
    TRFTRIBDecimalUtil.Dividir(
      TRFTRIBDecimalUtil.DeInteiro(1),
      TRFTRIBDecimalUtil.Zero);
  except
    on E: ERFTRIBDecimalDivisaoPorZero do
      LRejeitada := True;
  end;
  if not LRejeitada then
    raise Exception.Create('Divisao por zero nao foi rejeitada.');
end;

procedure TestarIndependenciaDeLocale;
var
  LSeparadorOriginal: Char;
begin
  LSeparadorOriginal := FormatSettings.DecimalSeparator;
  try
    FormatSettings.DecimalSeparator := ',';
    AssertEquals(
      '1.25',
      TRFTRIBDecimalUtil.Texto(TRFTRIBDecimalUtil.DeTexto('1.25')),
      'parsing decimal canonico com locale usando virgula');
  finally
    FormatSettings.DecimalSeparator := LSeparadorOriginal;
  end;
end;

procedure TestarAritmeticaDecimal128;
var
  LUmTerco: TRFTRIBDecimal;
  LProduto: TRFTRIBDecimal;
begin
  LUmTerco := TRFTRIBDecimalUtil.DividirDecimal128(
    TRFTRIBDecimalUtil.DeInteiro(1),
    TRFTRIBDecimalUtil.DeInteiro(3));
  AssertEquals(
    '0.3333333333333333333333333333333333',
    TRFTRIBDecimalUtil.Texto(LUmTerco),
    'divisao com precisao de 34 digitos');

  LProduto := TRFTRIBDecimalUtil.MultiplicarExato(
    LUmTerco,
    TRFTRIBDecimalUtil.DeInteiro(3));
  AssertEquals(
    '1',
    TRFTRIBDecimalUtil.Texto(TRFTRIBDecimalUtil.Arredondar(LProduto, 8)),
    'operacoes exatas antes do arredondamento final');

  AssertEquals(
    '12345678901234567890123456789012340',
    TRFTRIBDecimalUtil.Texto(TRFTRIBDecimalUtil.DividirDecimal128(
      TRFTRIBDecimalUtil.DeTextoExato(
        '12345678901234567890123456789012345'),
      TRFTRIBDecimalUtil.DeInteiro(1))),
    'empate HALF_EVEN em 34 digitos significativos');
end;

begin
  try
    TestarArredondamentoHalfEven;
    TestarPrecisaoIntermediariaEFormatacao;
    TestarDivisaoPorZero;
    TestarIndependenciaDeLocale;
    TestarAritmeticaDecimal128;
    Writeln('PASS: HALF_EVEN, precisao interna, Decimal128, formatacao, locale e divisao por zero.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
