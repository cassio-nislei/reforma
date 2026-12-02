program TesteRFTRIBSaida;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBBaseCalculo in '..\src\uRFTRIBBaseCalculo.pas',
  uRFTRIBClassificacao in '..\src\uRFTRIBClassificacao.pas',
  uRFTRIBIS in '..\src\uRFTRIBIS.pas',
  uRFTRIBRegimeRegular in '..\src\uRFTRIBRegimeRegular.pas',
  uRFTRIBSaida in '..\src\uRFTRIBSaida.pas';

procedure AssertTrue(ACondicao: Boolean; const ACaso: string);
begin
  if not ACondicao then
    raise Exception.Create(ACaso);
end;

procedure AssertDecimal(
  const AEsperado, ACaso: string;
  const AAtual: TRFTRIBDecimal);
var
  LEsperado: TRFTRIBDecimal;
begin
  LEsperado := TRFTRIBDecimalUtil.DeTextoExato(AEsperado);
  if not TRFTRIBDecimalUtil.Igual(LEsperado, AAtual) then
    raise Exception.CreateFmt(
      '%s: esperado %s, obtido %s.',
      [ACaso, AEsperado, TRFTRIBDecimalUtil.Texto(AAtual)]);
end;

function Decimal(const AValor: string): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.DeTextoExato(AValor);
end;

function Grupo(
  const ACST, ACClassTrib, ABase, AAliquota, AValor: string):
  TRFTRIBCalculoTributo;
begin
  Result := Default(TRFTRIBCalculoTributo);
  Result.GrupoPresente := True;
  Result.CST := ACST;
  Result.CClassTrib := ACClassTrib;
  Result.BaseCalculo := Decimal(ABase);
  Result.AliquotaPercentual := Decimal(AAliquota);
  Result.Valor := Decimal(AValor);
end;

function Item(
  const ABase, ACBS, AIBSUF, AIBSMun: string):
  TRFTRIBRegimeRegularResultado;
begin
  Result := Default(TRFTRIBRegimeRegularResultado);
  Result.BaseCalculo := Decimal(ABase);
  Result.CBS := Grupo('000', '000001', ABase, '0.90', ACBS);
  Result.IBSUF := Grupo('000', '000001', ABase, '0.10', AIBSUF);
  if AIBSMun <> '' then
    Result.IBSMun := Grupo('000', '000001', ABase, '0', AIBSMun);
  Result.ValorIBS := TRFTRIBDecimalUtil.SomarExato(
    Result.IBSUF.Valor, Result.IBSMun.Valor);
  Result.TotalTributos := TRFTRIBDecimalUtil.SomarExato(
    Result.CBS.Valor, Result.ValorIBS);
end;

function ResultadoIS(const ATemIS: Boolean; const AValor: string):
  TRFTRIBISResultado;
begin
  Result := Default(TRFTRIBISResultado);
  Result.TemIS := ATemIS;
  if ATemIS then
  begin
    Result.CSTIS := '000';
    Result.CClassTribIS := '000001';
    Result.VIS := Decimal(AValor);
  end;
end;

procedure TestarTotalizacaoDeItens;
var
  LItens: TRFTRIBItensSaida;
  LSaida: TRFTRIBSaida;
begin
  SetLength(LItens, 2);
  LItens[0] := Item('200', '1.80', '0.20', '0');
  LItens[1] := Item('100', '0.90', '0.10', '');
  LSaida := TRFTRIBSaidaBuilder.Construir(LItens);

  AssertTrue(Length(LSaida.Itens) = 2,
    'a saida deve preservar os itens calculados');
  AssertTrue(LSaida.GrupoCBS and LSaida.GrupoIBSUF and LSaida.GrupoIBSMun,
    'a presenca de grupo deve refletir os grupos publicados nos itens');
  AssertDecimal('300', 'base total', LSaida.TotalBaseCalculo);
  AssertDecimal('2.70', 'CBS total', LSaida.TotalCBS);
  AssertDecimal('0.30', 'IBS-UF total', LSaida.TotalIBSUF);
  AssertDecimal('0', 'IBS-Mun total', LSaida.TotalIBSMun);
  AssertDecimal('0.30', 'IBS total', LSaida.TotalIBS);
  AssertTrue(not LSaida.GrupoIS, 'grupo IS ausente sem resultados IS');
  AssertDecimal('0', 'IS total sem resultados', LSaida.TotalIS);
  AssertDecimal('3', 'total de tributos', LSaida.TotalTributos);
end;

procedure TestarTotalizacaoIS;
var
  LItens: TRFTRIBItensSaida;
  LIS: TRFTRIBResultadosIS;
  LSaida: TRFTRIBSaida;
begin
  SetLength(LItens, 2);
  LItens[0] := Item('200', '1.80', '0.20', '0');
  LItens[1] := Item('100', '0.90', '0.10', '');
  SetLength(LIS, 2);
  LIS[0] := ResultadoIS(True, '5');
  LIS[1] := ResultadoIS(False, '0');

  LSaida := TRFTRIBSaidaBuilder.ConstruirComIS(LItens, LIS);
  AssertTrue(LSaida.GrupoIS, 'grupo IS deve ser publicado quando aplicavel');
  AssertTrue(Length(LSaida.ItensIS) = 2,
    'resultados IS devem permanecer associados aos itens');
  AssertDecimal('5', 'IS total', LSaida.TotalIS);
  AssertDecimal('8', 'total de tributos incluindo IS',
    LSaida.TotalTributos);
end;

procedure TestarRejeicaoSemItens;
var
  LItens: TRFTRIBItensSaida;
  LRejeitado: Boolean;
begin
  LRejeitado := False;
  try
    TRFTRIBSaidaBuilder.Construir(LItens);
  except
    on E: ERFTRIBSaidaSemItens do
      LRejeitado := True;
  end;
  AssertTrue(LRejeitado, 'saida sem itens deve falhar explicitamente');
end;

procedure TestarRejeicaoGrupoInconsistente;
var
  LItens: TRFTRIBItensSaida;
  LRejeitado: Boolean;
begin
  SetLength(LItens, 1);
  LItens[0] := Item('100', '0.90', '0.10', '');
  LItens[0].IBSMun.Valor := Decimal('0.01');
  LRejeitado := False;
  try
    TRFTRIBSaidaBuilder.Construir(LItens);
  except
    on E: ERFTRIBSaidaInconsistente do
      LRejeitado := Pos('IBS-Mun', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'dados de tributo nao podem ser descartados por um grupo ausente');
end;

procedure TestarReducaoConsistente;
var
  LItens: TRFTRIBItensSaida;
  LSaida: TRFTRIBSaida;
begin
  SetLength(LItens, 1);
  LItens[0] := Item('200', '0.36', '0', '');
  LItens[0].CBS.TemReducao := True;
  LItens[0].CBS.PercentualReducao := Decimal('60');
  LItens[0].CBS.AliquotaEfetiva := Decimal('0.36');
  LSaida := TRFTRIBSaidaBuilder.Construir(LItens);
  AssertTrue(LSaida.Itens[0].CBS.TemReducao,
    'saida deve preservar o grupo de reducao');
end;

procedure TestarRejeicaoReducaoInconsistente;
var
  LItens: TRFTRIBItensSaida;
  LRejeitado: Boolean;
begin
  SetLength(LItens, 1);
  LItens[0] := Item('200', '1.80', '0', '');
  LItens[0].CBS.TemReducao := True;
  LItens[0].CBS.PercentualReducao := Decimal('60');
  LRejeitado := False;
  try
    TRFTRIBSaidaBuilder.Construir(LItens);
  except
    on E: ERFTRIBSaidaInconsistente do
      LRejeitado := Pos('CBS', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'saida deve rejeitar aliquota efetiva inconsistente com pRedAliq');
end;

procedure TestarDiferimentoConsistente;
var
  LItens: TRFTRIBItensSaida;
  LSaida: TRFTRIBSaida;
begin
  SetLength(LItens, 1);
  LItens[0] := Item('200', '0', '0', '');
  LItens[0].CBS.AliquotaPercentual := Decimal('8.40');
  LItens[0].CBS.TemReducao := True;
  LItens[0].CBS.PercentualReducao := Decimal('60');
  LItens[0].CBS.AliquotaEfetiva := Decimal('3.36');
  LItens[0].CBS.TemDiferimento := True;
  LItens[0].CBS.PercentualDiferimento := Decimal('100');
  LItens[0].CBS.ValorDiferido := Decimal('6.72');
  LSaida := TRFTRIBSaidaBuilder.Construir(LItens);
  AssertTrue(LSaida.Itens[0].CBS.TemDiferimento,
    'saida deve preservar o diferimento');
  AssertDecimal('6.72', 'valor diferido preservado',
    LSaida.Itens[0].CBS.ValorDiferido);
end;

procedure TestarRejeicaoDiferimentoInconsistente;
var
  LItens: TRFTRIBItensSaida;
  LRejeitado: Boolean;
begin
  SetLength(LItens, 1);
  LItens[0] := Item('200', '0', '0', '');
  LItens[0].CBS.AliquotaPercentual := Decimal('8.40');
  LItens[0].CBS.TemReducao := True;
  LItens[0].CBS.PercentualReducao := Decimal('60');
  LItens[0].CBS.AliquotaEfetiva := Decimal('3.36');
  LItens[0].CBS.TemDiferimento := True;
  LItens[0].CBS.PercentualDiferimento := Decimal('100');
  LItens[0].CBS.ValorDiferido := Decimal('6.72');
  LItens[0].CBS.Valor := Decimal('0.01');
  LRejeitado := False;
  try
    TRFTRIBSaidaBuilder.Construir(LItens);
  except
    on E: ERFTRIBSaidaInconsistente do
      LRejeitado := Pos('diferimento', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'saida deve rejeitar valor liquido inconsistente com o diferimento');
end;

procedure TestarRejeicaoQuantidadeISInconsistente;
var
  LItens: TRFTRIBItensSaida;
  LIS: TRFTRIBResultadosIS;
  LRejeitado: Boolean;
begin
  SetLength(LItens, 2);
  LItens[0] := Item('200', '1.80', '0.20', '0');
  LItens[1] := Item('100', '0.90', '0.10', '');
  SetLength(LIS, 1);
  LIS[0] := ResultadoIS(True, '5');
  LRejeitado := False;
  try
    TRFTRIBSaidaBuilder.ConstruirComIS(LItens, LIS);
  except
    on E: ERFTRIBSaidaInconsistente do
      LRejeitado := Pos('quantidade de resultados IS', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'resultados IS devem corresponder aos itens para evitar total incompleto');
end;

procedure TestarRejeicaoGrupoISAusenteComDados;
var
  LItens: TRFTRIBItensSaida;
  LIS: TRFTRIBResultadosIS;
  LRejeitado: Boolean;
begin
  SetLength(LItens, 1);
  LItens[0] := Item('100', '0.90', '0.10', '');
  SetLength(LIS, 1);
  LIS[0] := ResultadoIS(False, '0');
  LIS[0].VIS := Decimal('0.01');
  LRejeitado := False;
  try
    TRFTRIBSaidaBuilder.ConstruirComIS(LItens, LIS);
  except
    on E: ERFTRIBSaidaInconsistente do
      LRejeitado := Pos('grupo IS esta marcado como ausente', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'dados de IS nao podem ser descartados por um grupo marcado como ausente');
end;

begin
  try
    TestarTotalizacaoDeItens;
    TestarTotalizacaoIS;
    TestarRejeicaoSemItens;
    TestarRejeicaoGrupoInconsistente;
    TestarReducaoConsistente;
    TestarRejeicaoReducaoInconsistente;
    TestarDiferimentoConsistente;
    TestarRejeicaoDiferimentoInconsistente;
    TestarRejeicaoQuantidadeISInconsistente;
    TestarRejeicaoGrupoISAusenteComDados;
    Writeln('PASS: saida por item, grupos e totalizadores CBS/IBS/IS.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
