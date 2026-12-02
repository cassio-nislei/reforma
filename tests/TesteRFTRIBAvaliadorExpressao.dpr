program TesteRFTRIBAvaliadorExpressao;

{$APPTYPE CONSOLE}

uses
  System.Generics.Collections,
  System.SysUtils,
  uRFTRIBAvaliadorExpressao in '..\src\uRFTRIBAvaliadorExpressao.pas',
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas';

procedure AssertEquals(const AEsperado, AObtido, ACaso: string);
begin
  if AEsperado <> AObtido then
    raise Exception.CreateFmt(
      '%s: esperado "%s", obtido "%s"', [ACaso, AEsperado, AObtido]);
end;

procedure TestarAritmetica(
  AVariaveis: TDictionary<string, TRFTRIBDecimal>);
begin
  AssertEquals(
    '0.05',
    TRFTRIBDecimalUtil.Texto(TRFTRIBAvaliadorExpressao.Avaliar(
      '5/100', AVariaveis)),
    'divisao entre inteiros');
  AssertEquals(
    '14',
    TRFTRIBDecimalUtil.Texto(TRFTRIBAvaliadorExpressao.Avaliar(
      '2+3*4', AVariaveis)),
    'precedencia de operadores');
  AssertEquals(
    '-2.5',
    TRFTRIBDecimalUtil.Texto(TRFTRIBAvaliadorExpressao.Avaliar(
      '-(2+3)/2', AVariaveis)),
    'unarios e parenteses');
  AssertEquals(
    '1',
    TRFTRIBDecimalUtil.Texto(TRFTRIBAvaliadorExpressao.Avaliar(
      '1/3*3', AVariaveis)),
    'precisao Decimal128 durante a expressao');
end;

procedure TestarExpressoesDaBase(
  AVariaveis: TDictionary<string, TRFTRIBDecimal>);
var
  LExpressoes: array[0..13] of string;
  LIndice: Integer;
begin
  AVariaveis.Add('quantidade', TRFTRIBDecimalUtil.DeTextoExato('7720'));
  AVariaveis.Add(
    'aliquotaAdRemSecundaria',
    TRFTRIBDecimalUtil.DeTextoExato('0.1922'));
  AVariaveis.Add('pBio', TRFTRIBDecimalUtil.DeTextoExato('0.2'));

  AssertEquals(
    '31.79536931',
    TRFTRIBDecimalUtil.Texto(TRFTRIBAvaliadorExpressao.Avaliar(
      '(5/100)*quantidade*0.4285714*aliquotaAdRemSecundaria',
      AVariaveis)),
    'expressao com variaveis usada nos testes Java');
  AssertEquals(
    '0.25',
    TRFTRIBDecimalUtil.Texto(TRFTRIBAvaliadorExpressao.Avaliar(
      'pBio/(1-pBio)', AVariaveis)),
    'razao pBio da base oficial');

  AVariaveis.Add(
    'precisao',
    TRFTRIBDecimalUtil.DeTextoExato('1.234567891'));
  AssertEquals(
    '1.234567891',
    TRFTRIBDecimalUtil.Texto(TRFTRIBAvaliadorExpressao.Avaliar(
      'precisao', AVariaveis)),
    'variavel isolada preserva sua precisao original');
  AssertEquals(
    '1.23456789',
    TRFTRIBDecimalUtil.Texto(TRFTRIBAvaliadorExpressao.Avaliar(
      'precisao+0', AVariaveis)),
    'resultado composto arredonda ao final para 8 casas');

  AVariaveis.Add('aliquota', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('percentualReducao', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('pRedutorCompraGov', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('aliquotaAdRemPrincipal', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('baseCalculoInformada', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('impostoSeletivoInformado', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('impostoSeletivoCalculado', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('baseCalculo', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('aliquotaAdValorem', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('aliquotaAdRem', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('aliquotaEfetiva', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('variacaoPontoPercentual', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('percentualDiferimento', TRFTRIBDecimalUtil.DeTextoExato('1'));
  AVariaveis.Add('tributoCalculado', TRFTRIBDecimalUtil.DeTextoExato('1'));

  LExpressoes[0] := 'aliquota';
  LExpressoes[1] := '0';
  LExpressoes[2] := 'aliquotaAdRemPrincipal';
  LExpressoes[3] := '(1-pBio)*aliquotaAdRemPrincipal+pBio*aliquotaAdRemSecundaria';
  LExpressoes[4] := 'aliquota*(1-percentualReducao)*(1-pRedutorCompraGov/100)';
  LExpressoes[5] := 'baseCalculoInformada-impostoSeletivoInformado+impostoSeletivoCalculado';
  LExpressoes[6] := 'baseCalculoInformada*0.5';
  LExpressoes[7] := '(baseCalculoInformada-impostoSeletivoInformado+impostoSeletivoCalculado)*(1-100/100)';
  LExpressoes[8] := 'baseCalculo*aliquotaAdValorem+quantidade*aliquotaAdRem';
  LExpressoes[9] := '0';
  LExpressoes[10] := 'baseCalculo*aliquotaEfetiva';
  LExpressoes[11] := 'quantidade*aliquotaAdRemPrincipal';
  LExpressoes[12] := '(variacaoPontoPercentual/100)*quantidade*(pBio/(1-pBio))*aliquotaAdRemSecundaria';
  LExpressoes[13] := '(pBio/(1-pBio))*quantidade*aliquotaAdRemSecundaria';
  for LIndice := Low(LExpressoes) to High(LExpressoes) do
    TRFTRIBAvaliadorExpressao.Avaliar(LExpressoes[LIndice], AVariaveis);

  TRFTRIBAvaliadorExpressao.Avaliar(
    'quantidade*aliquotaAdRemPrincipal*(1-percentualDiferimento)',
    AVariaveis);
  TRFTRIBAvaliadorExpressao.Avaliar('quantidade*aliquota', AVariaveis);
  TRFTRIBAvaliadorExpressao.Avaliar('1.00', AVariaveis);
  TRFTRIBAvaliadorExpressao.Avaliar('tributoCalculado*1.00', AVariaveis);
end;

procedure TestarFalhasExplicitas;
var
  LVariaveis: TDictionary<string, TRFTRIBDecimal>;
  LRejeitada: Boolean;
begin
  LVariaveis := TDictionary<string, TRFTRIBDecimal>.Create;
  try
    LRejeitada := False;
    try
      TRFTRIBAvaliadorExpressao.Avaliar('', LVariaveis);
    except
      on E: ERFTRIBAvaliadorExpressao do
        LRejeitada := True;
    end;
    if not LRejeitada then
      raise Exception.Create('Expressao vazia nao foi rejeitada.');

    LRejeitada := False;
    try
      TRFTRIBAvaliadorExpressao.Avaliar('valor+1', LVariaveis);
    except
      on E: ERFTRIBAvaliadorExpressaoVariavelNaoDefinida do
        LRejeitada := True;
    end;
    if not LRejeitada then
      raise Exception.Create('Variavel ausente nao foi rejeitada.');

    LRejeitada := False;
    try
      TRFTRIBAvaliadorExpressao.Avaliar('1/0', LVariaveis);
    except
      on E: ERFTRIBAvaliadorExpressaoDivisaoPorZero do
        LRejeitada := True;
    end;
    if not LRejeitada then
      raise Exception.Create('Divisao por zero nao foi rejeitada.');

    LRejeitada := False;
    try
      TRFTRIBAvaliadorExpressao.Avaliar('1+*2', LVariaveis);
    except
      on E: ERFTRIBAvaliadorExpressao do
        LRejeitada := True;
    end;
    if not LRejeitada then
      raise Exception.Create('Expressao malformada nao foi rejeitada.');

    LVariaveis.Add(
      'grande1',
      TRFTRIBDecimalUtil.DeTextoExato(StringOfChar('9', 200)));
    LVariaveis.Add(
      'grande2',
      TRFTRIBDecimalUtil.DeTextoExato(StringOfChar('9', 200)));
    LRejeitada := False;
    try
      TRFTRIBAvaliadorExpressao.Avaliar('grande1*grande2', LVariaveis);
    except
      on E: ERFTRIBDecimalOverflow do
        LRejeitada := True;
    end;
    if not LRejeitada then
      raise Exception.Create('Overflow aritmetico nao foi rejeitado.');
  finally
    LVariaveis.Free;
  end;
end;

var
  LVariaveis: TDictionary<string, TRFTRIBDecimal>;

begin
  try
    LVariaveis := TDictionary<string, TRFTRIBDecimal>.Create;
    try
      TestarAritmetica(LVariaveis);
      TestarExpressoesDaBase(LVariaveis);
    finally
      LVariaveis.Free;
    end;

    TestarFalhasExplicitas;
    Writeln('PASS: expressoes da base, Decimal128 e erros explicitos.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
