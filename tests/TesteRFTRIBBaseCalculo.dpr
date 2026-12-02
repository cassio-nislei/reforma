program TesteRFTRIBBaseCalculo;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uRFTRIBBaseCalculo in '..\src\uRFTRIBBaseCalculo.pas',
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas';

procedure AssertEquals(
  const AEsperado, AObtido, ACaso: string);
begin
  if AEsperado <> AObtido then
    raise Exception.CreateFmt(
      '%s: esperado "%s", obtido "%s"', [ACaso, AEsperado, AObtido]);
end;

procedure AssertTrue(ACondicao: Boolean; const ACaso: string);
begin
  if not ACondicao then
    raise Exception.Create(ACaso);
end;

function D(const AValor: string): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.DeTextoExato(AValor);
end;

procedure TestarCatalogoEBaseRegular2026;
var
  LComponentes: TRFTRIBComponentesBaseCalculo;
  LResultado: TRFTRIBResultadoBaseCalculo;
  LElementos: TRFTRIBElementosBaseCalculo;
begin
  LElementos := TRFTRIBBaseCalculo.Elementos;
  AssertEquals('15', IntToStr(Length(LElementos)), 'quantidade de componentes');
  AssertEquals('vProd', LElementos[0].Tag, 'primeiro componente do catalogo');
  AssertEquals('vISSQN', LElementos[14].Tag, 'ultimo componente do catalogo');

  LComponentes.vProd := D('1000');
  LComponentes.vFrete := D('50');
  LComponentes.vSeg := D('20');
  LComponentes.vOutro := D('10');
  LComponentes.vII := D('150');
  LComponentes.vIS := D('30');
  LComponentes.vDesc := D('40');
  LComponentes.vPIS := D('9.25');
  LComponentes.vCOFINS := D('46.25');
  LComponentes.vICMS := D('180');
  LComponentes.vICMSUFDest := D('20');
  LComponentes.vFCP := D('10');
  LComponentes.vFCPUFDest := D('5');
  LComponentes.vICMSMono := D('100');
  LComponentes.vISSQN := D('30');

  LResultado := TRFTRIBBaseCalculo.Calcular(
    LComponentes, 2026, rnBem, RFTRIB_TP_DOC_NFE);
  AssertEquals('819.5', TRFTRIBDecimalUtil.Texto(LResultado.BaseRG),
    'base regular de bem em 2026');
  AssertEquals('819.5', TRFTRIBDecimalUtil.Texto(LResultado.BaseIS),
    'base IS de bem em 2026');
  AssertEquals('1040', TRFTRIBDecimalUtil.Texto(LResultado.BaseSN),
    'base Simples em 2026');
  AssertEquals('2', IntToStr(Length(LResultado.Avisos)),
    'componentes fora da vigencia e natureza em 2026');
  AssertTrue(Pos('vIS', LResultado.Avisos[0]) > 0,
    'o aviso do componente fora da vigencia deve identificar vIS');
  AssertTrue(Pos('vISSQN', LResultado.Avisos[1]) > 0,
    'o aviso de natureza deve identificar vISSQN');
end;

procedure TestarFixtureBackendRegular000001;
var
  LComponentes: TRFTRIBComponentesBaseCalculo;
  LResultado: TRFTRIBResultadoBaseCalculo;
begin
  { O caso oficial regular-cst000-000001 publica base de calculo 200.00. }
  LComponentes.vProd := D('200');
  LResultado := TRFTRIBBaseCalculo.Calcular(
    LComponentes, 2026, rnBem, RFTRIB_TP_DOC_NFE);
  AssertEquals('200', TRFTRIBDecimalUtil.Texto(LResultado.BaseRG),
    'fixture oficial: base RG 200.00');
  AssertEquals('200', TRFTRIBDecimalUtil.Texto(LResultado.BaseIS),
    'fixture oficial: base IS 200.00');
  AssertEquals('200', TRFTRIBDecimalUtil.Texto(LResultado.BaseSN),
    'fixture oficial: base SN 200.00');
  AssertEquals('0', IntToStr(Length(LResultado.Avisos)),
    'fixture oficial: sem avisos');
end;

procedure TestarAno2027NaturezaEServico;
var
  LComponentes: TRFTRIBComponentesBaseCalculo;
  LResultado: TRFTRIBResultadoBaseCalculo;
begin
  LComponentes.vProd := D('1000');
  LComponentes.vFrete := D('100');
  LComponentes.vIS := D('30');
  LComponentes.vDesc := D('10');
  LComponentes.vII := D('50');
  LComponentes.vICMS := D('20');
  LComponentes.vISSQN := D('25');

  LResultado := TRFTRIBBaseCalculo.Calcular(
    LComponentes, 2027, rnBem, RFTRIB_TP_DOC_NFE);
  AssertEquals('1150', TRFTRIBDecimalUtil.Texto(LResultado.BaseRG),
    'base regular inclui IS e II e subtrai ICMS');
  AssertEquals('1120', TRFTRIBDecimalUtil.Texto(LResultado.BaseIS),
    'base IS exclui IS e subtrai ICMS');
  AssertEquals('1120', TRFTRIBDecimalUtil.Texto(LResultado.BaseSN),
    'base SN inclui IS e nao inclui II');
  AssertEquals('1', IntToStr(Length(LResultado.Avisos)),
    'aviso do componente restrito a servico');
  AssertTrue(Pos('vISSQN', LResultado.Avisos[0]) > 0,
    'aviso segue a ordem do catalogo');

  LResultado := TRFTRIBBaseCalculo.Calcular(
    LComponentes, 2027, rnServico, RFTRIB_TP_DOC_NFE);
  AssertEquals('1095', TRFTRIBDecimalUtil.Texto(LResultado.BaseRG),
    'base regular de servico subtrai ISSQN em vez de ICMS');
  AssertEquals('1065', TRFTRIBDecimalUtil.Texto(LResultado.BaseIS),
    'base IS de servico subtrai ISSQN');
  AssertEquals('1120', TRFTRIBDecimalUtil.Texto(LResultado.BaseSN),
    'base SN nao inclui componentes restritos a RG/IS');
end;

procedure TestarModeloNFCeEVigencia;
var
  LComponentes: TRFTRIBComponentesBaseCalculo;
  LResultado: TRFTRIBResultadoBaseCalculo;
begin
  LComponentes.vProd := D('1000');
  LComponentes.vII := D('150');
  LComponentes.vICMSUFDest := D('20');
  LComponentes.vFCPUFDest := D('5');
  LComponentes.vPIS := D('10');
  LComponentes.vCOFINS := D('25');

  LResultado := TRFTRIBBaseCalculo.Calcular(
    LComponentes, 2026, rnBem, RFTRIB_TP_DOC_NFCE);
  AssertEquals('965', TRFTRIBDecimalUtil.Texto(LResultado.BaseRG),
    'NFC-e exclui II e componentes exclusivos de NF-e');
  AssertEquals('965', TRFTRIBDecimalUtil.Texto(LResultado.BaseIS),
    'base IS de NFC-e subtrai PIS e COFINS');
  AssertEquals('3', IntToStr(Length(LResultado.Avisos)),
    'NFC-e registra avisos dos componentes nao aplicaveis');

  LComponentes := Default(TRFTRIBComponentesBaseCalculo);
  LComponentes.vProd := D('100');
  LComponentes.vIS := D('25');
  LComponentes.vPIS := D('5');
  LResultado := TRFTRIBBaseCalculo.Calcular(
    LComponentes, 2033, rnBem, RFTRIB_TP_DOC_NFE);
  AssertEquals('125', TRFTRIBDecimalUtil.Texto(LResultado.BaseRG),
    'vigencia final de vIS em 2033');
  AssertEquals('125', TRFTRIBDecimalUtil.Texto(LResultado.BaseSN),
    'vigencia final de vIS em 2033 para SN');
  AssertEquals('1', IntToStr(Length(LResultado.Avisos)),
    'PIS fora da vigencia em 2033');
end;

procedure TestarArredondamentoEValoresAusentes;
var
  LComponentes: TRFTRIBComponentesBaseCalculo;
  LResultado: TRFTRIBResultadoBaseCalculo;
begin
  LResultado := TRFTRIBBaseCalculo.Calcular(
    LComponentes, 2026, rnBem, RFTRIB_TP_DOC_NFE);
  AssertEquals('0', TRFTRIBDecimalUtil.Texto(LResultado.BaseRG),
    'componentes nao informados equivalem a zero conforme o Java');
  AssertEquals('0', TRFTRIBDecimalUtil.Texto(LResultado.BaseIS),
    'base IS vazia');
  AssertEquals('0', TRFTRIBDecimalUtil.Texto(LResultado.BaseSN),
    'base SN vazia');

  LComponentes.vProd := D('1.000000005');
  LResultado := TRFTRIBBaseCalculo.Calcular(
    LComponentes, 2026, rnBem, RFTRIB_TP_DOC_NFE);
  AssertEquals('1', TRFTRIBDecimalUtil.Texto(LResultado.BaseRG),
    'arredondamento HALF_EVEN no resultado final');
end;

procedure TestarDocumentoInvalido;
var
  LRejeitado: Boolean;
begin
  LRejeitado := False;
  try
    TRFTRIBBaseCalculo.Calcular(
      Default(TRFTRIBComponentesBaseCalculo), 2026, rnBem, 57);
  except
    on E: ERFTRIBBaseCalculoCampoInvalido do
    begin
      LRejeitado := True;
      AssertEquals(
        RFTRIB_MSG_TP_DOC_INVALIDO, E.Message,
        'mensagem para modelo de documento invalido');
    end;
  end;
  AssertTrue(LRejeitado, 'modelo de documento invalido deve falhar');

  LRejeitado := False;
  try
    TRFTRIBBaseCalculo.Calcular(
      Default(TRFTRIBComponentesBaseCalculo), 2026, rnBem, -1);
  except
    on E: ERFTRIBBaseCalculoCampoInvalido do
      LRejeitado := True;
  end;
  AssertTrue(LRejeitado, 'modelo ausente deve falhar explicitamente');
end;

begin
  try
    TestarCatalogoEBaseRegular2026;
    TestarFixtureBackendRegular000001;
    TestarAno2027NaturezaEServico;
    TestarModeloNFCeEVigencia;
    TestarArredondamentoEValoresAusentes;
    TestarDocumentoInvalido;
    Writeln(
      'PASS: componentes, bases RG/IS/SN, vigencia, natureza, documento, avisos e HALF_EVEN.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
