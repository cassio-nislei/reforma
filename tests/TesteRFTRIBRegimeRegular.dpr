program TesteRFTRIBRegimeRegular;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBBaseCalculo in '..\src\uRFTRIBBaseCalculo.pas',
  uRFTRIBClassificacao in '..\src\uRFTRIBClassificacao.pas',
  uRFTRIBRegimeRegular in '..\src\uRFTRIBRegimeRegular.pas';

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

function Classificacao(
  const ACodigo, ACST: string;
  const APermiteReducao: Boolean = False): TRFTRIBClassificacao;
begin
  Result := Default(TRFTRIBClassificacao);
  Result.Codigo := ACodigo;
  Result.CST := ACST;
  Result.TipoAliquota := 'PADRAO';
  Result.PermiteIBSCBS := True;
  Result.PermiteReducao := APermiteReducao;
end;

function EntradaFixtureRegular: TRFTRIBRegimeRegularInsumo;
begin
  Result := Default(TRFTRIBRegimeRegularInsumo);
  Result.Componentes.vProd := Decimal('200');
  Result.Ano := 2026;
  Result.Natureza := rnBem;
  Result.TipoDocumento := RFTRIB_TP_DOC_NFE;
  Result.ClassificacaoCBS := Classificacao('000001', '000');
  Result.ClassificacaoIBSUF := Classificacao('000001', '000');
  Result.ClassificacaoIBSMun := Classificacao('000001', '000');
  Result.TemAliquotaCBS := True;
  Result.AliquotaCBS := Decimal('0.90');
  Result.TemAliquotaIBSUF := True;
  Result.AliquotaIBSUF := Decimal('0.10');
  Result.TemAliquotaIBSMun := True;
  Result.AliquotaIBSMun := Decimal('0');
end;

procedure TestarFixtureRegular000001;
var
  LResultado: TRFTRIBRegimeRegularResultado;
begin
  LResultado := TRFTRIBRegimeRegular.CalcularItem(
    EntradaFixtureRegular);

  AssertDecimal('200', 'base', LResultado.BaseCalculo);
  AssertTrue(LResultado.CBS.GrupoPresente, 'grupo CBS deve ser publicado');
  AssertTrue(LResultado.IBSUF.GrupoPresente, 'grupo IBS-UF deve ser publicado');
  AssertTrue(LResultado.IBSMun.GrupoPresente,
    'grupo IBS-Mun deve ser publicado mesmo com aliquota zero');
  AssertDecimal('1.80', 'valor CBS', LResultado.CBS.Valor);
  AssertDecimal('0.20', 'valor IBS-UF', LResultado.IBSUF.Valor);
  AssertDecimal('0', 'valor IBS-Mun', LResultado.IBSMun.Valor);
  AssertDecimal('0.20', 'total IBS', LResultado.ValorIBS);
  AssertDecimal('2', 'total do item', LResultado.TotalTributos);
  AssertTrue(Length(LResultado.Avisos) = 0,
    'fixture oficial nao deve gerar avisos de base');
end;

procedure TestarAliquotaAusente;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LOcorrida: Boolean;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.TemAliquotaCBS := False;
  LOcorrida := False;
  try
    TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  except
    on E: ERFTRIBRegimeRegularInsumoAusente do
      LOcorrida := Pos('CBS', E.Message) > 0;
  end;
  AssertTrue(LOcorrida,
    'aliquota ausente de grupo tributavel deve falhar explicitamente');
end;

procedure TestarClassificacaoSemIBSCBS;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LResultado: TRFTRIBRegimeRegularResultado;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.ClassificacaoIBSMun.PermiteIBSCBS := False;
  LEntrada.TemAliquotaIBSMun := False;
  LResultado := TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  AssertTrue(not LResultado.IBSMun.GrupoPresente,
    'classificacao sem indicador IBS/CBS deve suprimir o grupo');
end;

procedure TestarArredondamentoDoValor;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LResultado: TRFTRIBRegimeRegularResultado;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.Componentes.vProd := Decimal('3');
  LEntrada.AliquotaCBS := Decimal('0.5');
  LResultado := TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  AssertDecimal('0.02', 'round half-even do valor CBS',
    LResultado.CBS.Valor);
end;

procedure TestarAliquotaNegativa;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LOcorrida: Boolean;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.AliquotaCBS := Decimal('-0.01');
  LOcorrida := False;
  try
    TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  except
    on E: ERFTRIBRegimeRegularInsumoInvalido do
      LOcorrida := Pos('CBS', E.Message) > 0;
  end;
  AssertTrue(LOcorrida,
    'aliquota negativa deve falhar explicitamente');
end;

procedure TestarReducaoFixtureCST011;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LResultado: TRFTRIBRegimeRegularResultado;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.Componentes.vProd := Decimal('200');
  LEntrada.ClassificacaoCBS := Classificacao('011001', '011', True);
  LEntrada.ClassificacaoIBSUF := Classificacao('011001', '011', True);
  LEntrada.ClassificacaoIBSMun := Classificacao('011001', '011', True);
  LEntrada.AliquotaCBS := Decimal('8.40');
  LEntrada.AliquotaIBSUF := Decimal('0.05');
  LEntrada.AliquotaIBSMun := Decimal('0.05');
  LEntrada.TemReducaoCBS := True;
  LEntrada.ReducaoCBS := Decimal('60');
  LEntrada.TemReducaoIBSUF := True;
  LEntrada.ReducaoIBSUF := Decimal('60');
  LEntrada.TemReducaoIBSMun := True;
  LEntrada.ReducaoIBSMun := Decimal('60');

  LResultado := TRFTRIBRegimeRegular.CalcularItem(LEntrada);

  AssertTrue(LResultado.CBS.TemReducao,
    'CST 011 deve publicar o grupo de reducao CBS');
  AssertDecimal('60', 'percentual de reducao CBS',
    LResultado.CBS.PercentualReducao);
  AssertDecimal('3.36', 'aliquota efetiva CBS',
    LResultado.CBS.AliquotaEfetiva);
  AssertDecimal('6.72', 'valor CBS com reducao',
    LResultado.CBS.Valor);
  AssertDecimal('0.02', 'aliquota efetiva IBS-UF',
    LResultado.IBSUF.AliquotaEfetiva);
  AssertDecimal('0.04', 'valor IBS-UF com reducao',
    LResultado.IBSUF.Valor);
  AssertDecimal('0.02', 'aliquota efetiva IBS-Mun',
    LResultado.IBSMun.AliquotaEfetiva);
  AssertDecimal('0.04', 'valor IBS-Mun com reducao',
    LResultado.IBSMun.Valor);
end;

procedure TestarReducaoInvalida;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LRejeitado: Boolean;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.ClassificacaoCBS := Classificacao('011001', '011', True);
  LEntrada.TemReducaoCBS := True;
  LEntrada.ReducaoCBS := Decimal('100.01');
  LRejeitado := False;
  try
    TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  except
    on E: ERFTRIBRegimeRegularInsumoInvalido do
      LRejeitado := Pos('CBS', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'percentual acima de 100 deve falhar explicitamente');

  LEntrada := EntradaFixtureRegular;
  LEntrada.TemReducaoCBS := True;
  LEntrada.ReducaoCBS := Decimal('10');
  LRejeitado := False;
  try
    TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  except
    on E: ERFTRIBRegimeRegularInsumoInvalido do
      LRejeitado := Pos('CBS', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'reducao informada para classificacao sem indicador deve falhar');

  LEntrada := EntradaFixtureRegular;
  LEntrada.ClassificacaoCBS := Classificacao('011001', '011', True);
  LRejeitado := False;
  try
    TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  except
    on E: ERFTRIBRegimeRegularInsumoAusente do
      LRejeitado := Pos('CBS', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'reducao permitida sem percentual resolvido deve falhar');
end;

procedure TestarReducaoTotal;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LResultado: TRFTRIBRegimeRegularResultado;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.ClassificacaoCBS := Classificacao('011001', '011', True);
  LEntrada.TemReducaoCBS := True;
  LEntrada.ReducaoCBS := Decimal('100');
  LResultado := TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  AssertTrue(LResultado.CBS.GrupoPresente,
    'aliquota efetiva zero nao deve suprimir o grupo');
  AssertTrue(LResultado.CBS.TemReducao,
    'reducao total continua presente no resultado');
  AssertDecimal('0', 'aliquota efetiva com reducao total',
    LResultado.CBS.AliquotaEfetiva);
  AssertDecimal('0', 'valor com reducao total',
    LResultado.CBS.Valor);
end;

procedure TestarDiferimentoFixtureCST515;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LResultado: TRFTRIBRegimeRegularResultado;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.ClassificacaoCBS := Classificacao('515001', '515', True);
  LEntrada.ClassificacaoIBSUF := Classificacao('515001', '515', True);
  LEntrada.ClassificacaoIBSMun := Classificacao('515001', '515', True);
  LEntrada.AliquotaCBS := Decimal('8.40');
  LEntrada.AliquotaIBSUF := Decimal('0.05');
  LEntrada.AliquotaIBSMun := Decimal('0.05');
  LEntrada.TemReducaoCBS := True;
  LEntrada.ReducaoCBS := Decimal('60');
  LEntrada.TemReducaoIBSUF := True;
  LEntrada.ReducaoIBSUF := Decimal('60');
  LEntrada.TemReducaoIBSMun := True;
  LEntrada.ReducaoIBSMun := Decimal('60');
  LEntrada.DiferimentoCBS.TemDiferimento := True;
  LEntrada.DiferimentoCBS.Percentual := Decimal('100');
  LEntrada.DiferimentoCBS.ExpressaoValor := 'tributoCalculado*1.00';
  LEntrada.DiferimentoIBSUF := LEntrada.DiferimentoCBS;
  LEntrada.DiferimentoIBSMun := LEntrada.DiferimentoCBS;

  LResultado := TRFTRIBRegimeRegular.CalcularItem(LEntrada);

  AssertTrue(LResultado.CBS.TemDiferimento,
    'fixture CST 515 deve publicar diferimento CBS');
  AssertDecimal('100', 'pDif CBS', LResultado.CBS.PercentualDiferimento);
  AssertDecimal('6.72', 'vDif CBS', LResultado.CBS.ValorDiferido);
  AssertDecimal('0', 'CBS liquida apos diferimento', LResultado.CBS.Valor);
  AssertDecimal('0.04', 'vDif IBS-UF', LResultado.IBSUF.ValorDiferido);
  AssertDecimal('0', 'IBS-UF liquido apos diferimento',
    LResultado.IBSUF.Valor);
  AssertDecimal('0.04', 'vDif IBS-Mun', LResultado.IBSMun.ValorDiferido);
  AssertDecimal('0', 'IBS-Mun liquido apos diferimento',
    LResultado.IBSMun.Valor);
  AssertDecimal('0', 'total do item diferido', LResultado.TotalTributos);
end;

procedure TestarTributacaoRegularArt463;
{ Espelha o item 69 da fixture backend_varios_itens_2027:
  tributacaoRegular com CST=200, cClassTrib=200025, Art. 463
  (operacao fora de Area de Livre Comerçio).
  Base 247.30 (base ja incluiu IS de R$ 47,30 do item): IBS-UF/Mun
  pAliqEfetReg=0.02, vTribReg=0.05; CBS zero. }
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LResultado: TRFTRIBRegimeRegularResultado;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.Componentes.vProd := Decimal('247.30');
  LEntrada.TemTributacaoRegular := True;
  LEntrada.TributacaoRegularCST := '200';
  LEntrada.TributacaoRegularCClassTrib := '200025';
  LEntrada.TributacaoRegularClassificacaoCBS :=
    Classificacao('200025', '200');
  LEntrada.TributacaoRegularClassificacaoIBSUF :=
    Classificacao('200025', '200');
  LEntrada.TributacaoRegularClassificacaoIBSMun :=
    Classificacao('200025', '200');
  LEntrada.TributacaoRegularTemAliquotaCBS := True;
  LEntrada.TributacaoRegularAliquotaCBS := Decimal('0.00');
  LEntrada.TributacaoRegularTemAliquotaIBSUF := True;
  LEntrada.TributacaoRegularAliquotaIBSUF := Decimal('0.02');
  LEntrada.TributacaoRegularTemAliquotaIBSMun := True;
  LEntrada.TributacaoRegularAliquotaIBSMun := Decimal('0.02');

  LResultado := TRFTRIBRegimeRegular.CalcularItem(LEntrada);

  AssertTrue(LResultado.TemTributacaoRegular,
    'tributacao regular deve ser publicada');
  AssertTrue(LResultado.TributacaoRegularCBS.GrupoPresente,
    'grupo CBS regular deve estar presente');
  AssertTrue(LResultado.TributacaoRegularCBS.CST = '200',
    'CST CBS regular deve ser 200');
  AssertDecimal('0.00', 'pAliqEfetReg CBS',
    LResultado.TributacaoRegularCBS.AliquotaEfetiva);
  AssertDecimal('0', 'vTribReg CBS',
    LResultado.TributacaoRegularCBS.Valor);
  AssertTrue(LResultado.TributacaoRegularIBSUF.GrupoPresente,
    'grupo IBS-UF regular deve estar presente');
  AssertTrue(LResultado.TributacaoRegularIBSUF.CST = '200',
    'CST IBS-UF regular deve ser 200');
  AssertDecimal('0.02', 'pAliqEfetReg IBS-UF',
    LResultado.TributacaoRegularIBSUF.AliquotaEfetiva);
  AssertDecimal('0.05', 'vTribReg IBS-UF',
    LResultado.TributacaoRegularIBSUF.Valor);
  AssertTrue(LResultado.TributacaoRegularIBSMun.GrupoPresente,
    'grupo IBS-Mun regular deve estar presente');
  AssertDecimal('0.02', 'pAliqEfetReg IBS-Mun',
    LResultado.TributacaoRegularIBSMun.AliquotaEfetiva);
  AssertDecimal('0.05', 'vTribReg IBS-Mun',
    LResultado.TributacaoRegularIBSMun.Valor);
end;

procedure TestarTributacaoRegularBase200;
{ Espelha o item 70: base 200.00, pAliqEfetReg=0.02, vTribReg=0.04. }
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LResultado: TRFTRIBRegimeRegularResultado;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.Componentes.vProd := Decimal('200.00');
  LEntrada.TemTributacaoRegular := True;
  LEntrada.TributacaoRegularCST := '200';
  LEntrada.TributacaoRegularCClassTrib := '200025';
  LEntrada.TributacaoRegularClassificacaoCBS :=
    Classificacao('200025', '200');
  LEntrada.TributacaoRegularClassificacaoIBSUF :=
    Classificacao('200025', '200');
  LEntrada.TributacaoRegularClassificacaoIBSMun :=
    Classificacao('200025', '200');
  LEntrada.TributacaoRegularTemAliquotaCBS := True;
  LEntrada.TributacaoRegularAliquotaCBS := Decimal('0.00');
  LEntrada.TributacaoRegularTemAliquotaIBSUF := True;
  LEntrada.TributacaoRegularAliquotaIBSUF := Decimal('0.02');
  LEntrada.TributacaoRegularTemAliquotaIBSMun := True;
  LEntrada.TributacaoRegularAliquotaIBSMun := Decimal('0.02');

  LResultado := TRFTRIBRegimeRegular.CalcularItem(LEntrada);

  AssertTrue(LResultado.TemTributacaoRegular,
    'tributacao regular deve ser publicada');
  AssertDecimal('0.00', 'pAliqEfetReg CBS',
    LResultado.TributacaoRegularCBS.AliquotaEfetiva);
  AssertDecimal('0', 'vTribReg CBS',
    LResultado.TributacaoRegularCBS.Valor);
  AssertDecimal('0.02', 'pAliqEfetReg IBS-UF',
    LResultado.TributacaoRegularIBSUF.AliquotaEfetiva);
  AssertDecimal('0.04', 'vTribReg IBS-UF',
    LResultado.TributacaoRegularIBSUF.Valor);
  AssertDecimal('0.02', 'pAliqEfetReg IBS-Mun',
    LResultado.TributacaoRegularIBSMun.AliquotaEfetiva);
  AssertDecimal('0.04', 'vTribReg IBS-Mun',
    LResultado.TributacaoRegularIBSMun.Valor);
end;

procedure TestarTributacaoRegularSemCST;
{ Tributacao regular sem CST deve falhar explicitamente. }
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LRejeitado: Boolean;
begin
  LEntrada := EntradaFixtureRegular;
  LEntrada.TemTributacaoRegular := True;
  LEntrada.TributacaoRegularCClassTrib := '200025';
  LRejeitado := False;
  try
    TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  except
    on E: ERFTRIBRegimeRegularInsumoAusente do
      LRejeitado := Pos('CST', E.Message) > 0;
  end;
  AssertTrue(LRejeitado,
    'tributacao regular sem CST deve falhar explicitamente');
end;

begin
  try
    TestarFixtureRegular000001;
    TestarAliquotaAusente;
    TestarClassificacaoSemIBSCBS;
    TestarArredondamentoDoValor;
    TestarAliquotaNegativa;
    TestarReducaoFixtureCST011;
    TestarReducaoInvalida;
    TestarReducaoTotal;
    TestarDiferimentoFixtureCST515;
    TestarTributacaoRegularArt463;
    TestarTributacaoRegularBase200;
    TestarTributacaoRegularSemCST;
    Writeln('PASS: pipeline regular CBS/IBS, reducao e diferimento CST 515, ' +
      'tributacao regular Art. 463.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
