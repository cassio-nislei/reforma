program TesteRFTRIBSimplesNacional;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.JSON,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBSimplesNacional in '..\src\uRFTRIBSimplesNacional.pas';

function JSONValor(
  AObjeto: TJSONObject;
  const ANome: string): TJSONValue;
begin
  Result := AObjeto.GetValue(ANome);
  if not Assigned(Result) then
    raise Exception.CreateFmt('Campo JSON ausente: %s.', [ANome]);
end;

function JSONTexto(
  AObjeto: TJSONObject;
  const ANome: string): string;
begin
  Result := JSONValor(AObjeto, ANome).Value;
end;

function JSONBooleano(
  AObjeto: TJSONObject;
  const ANome: string): Boolean;
var
  LValor: string;
begin
  LValor := JSONTexto(AObjeto, ANome);
  if SameText(LValor, 'true') then
    Exit(True);
  if SameText(LValor, 'false') then
    Exit(False);
  raise Exception.CreateFmt('Booleano JSON invalido em %s: %s.',
    [ANome, LValor]);
end;

function JSONBooleanoValor(
  AValor: TJSONValue;
  const ANome: string): Boolean;
begin
  if SameText(AValor.Value, 'true') then
    Exit(True);
  if SameText(AValor.Value, 'false') then
    Exit(False);
  raise Exception.CreateFmt('Booleano JSON invalido em %s: %s.',
    [ANome, AValor.Value]);
end;

function JSONInteiro(
  AObjeto: TJSONObject;
  const ANome: string): Integer;
begin
  Result := StrToInt(JSONTexto(AObjeto, ANome));
end;

function DestinoJSON(const AValor: string): TRFTRIBSimplesDestinoValor;
begin
  if SameText(AValor, 'DEVIDO') then
    Exit(sdvDevido);
  if SameText(AValor, 'PENDENTE_SUSPENSO') then
    Exit(sdvPendenteSuspenso);
  if SameText(AValor, 'ZERO') then
    Exit(sdvZero);
  raise Exception.CreateFmt('Destino oficial desconhecido: %s.', [AValor]);
end;

function DecimalJSON(
  AObjeto: TJSONObject;
  const ANome: string): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.DeTextoExato(JSONTexto(AObjeto, ANome));
end;

function EhNuloJSON(AValor: TJSONValue): Boolean;
begin
  Result := (not Assigned(AValor)) or (AValor is TJSONNull);
end;

function CriarInsumoFixture(
  const ACaminho: string): TRFTRIBSimplesInsumo;
var
  LRaiz: TJSONValue;
  LRegime: TJSONObject;
  LTipoReceita: TJSONObject;
  LInsumo: TJSONObject;
  LValor: TJSONValue;
begin
  LRaiz := TJSONObject.ParseJSONValue(TFile.ReadAllText(ACaminho));
  if not (LRaiz is TJSONObject) then
  begin
    LRaiz.Free;
    raise Exception.CreateFmt('Fixture JSON invalido: %s.', [ACaminho]);
  end;
  try
    LRegime := TJSONObject(JSONValor(TJSONObject(LRaiz), 'regime'));
    LTipoReceita := TJSONObject(JSONValor(TJSONObject(LRaiz),
      'tipoReceitaBruta'));
    LInsumo := TJSONObject(JSONValor(TJSONObject(LRaiz), 'insumo'));

    Result := Default(TRFTRIBSimplesInsumo);
    Result.Regime.TemRegime := True;
    { regime() no Teste_SimplesNacionalCalculoService oficial marca
      calculaTributos=true para CRT 1/2/3 destes casos de entrada. }
    Result.Regime.CalculaTributos := True;
    Result.Regime.GeraIBS := JSONBooleano(LRegime, 'geraIbs');
    Result.Regime.DestinoDevido := DestinoJSON(
      JSONTexto(LRegime, 'destinoDevido'));
    Result.Regime.DestinoPendenteSuspenso := DestinoJSON(
      JSONTexto(LRegime, 'destinoPendenteSuspenso'));

    Result.TipoReceita.TemTipoReceita := True;
    Result.TipoReceita.Codigo := JSONInteiro(LTipoReceita, 'codigo');
    Result.TipoReceita.CompoeReceita := JSONBooleano(
      LTipoReceita, 'compoeReceita');
    LValor := LTipoReceita.GetValue('impostoSeletivoCompoeReceita');
    if Assigned(LValor) then
      Result.TipoReceita.ISCompoeReceita :=
        JSONBooleanoValor(LValor, 'impostoSeletivoCompoeReceita')
    else
      { O fixture preserva os argumentos do helper oficial. No commit
        a926d5a76095ac0295a6612a9a54db7ffead2396, preencher() define
        impostoSeletivoCompoeReceita=false para tipoReceita(codigo). }
      Result.TipoReceita.ISCompoeReceita := False;
    Result.TipoReceita.TemFatorReceita := True;
    Result.TipoReceita.FatorReceita := DecimalJSON(
      LTipoReceita, 'fatorReceita');
    Result.TipoReceita.PendenteSuspenso := JSONBooleano(
      LTipoReceita, 'pendenteSuspenso');

    Result.AtividadeResolvida := True;
    Result.AtividadeValida := JSONBooleano(
      LInsumo, 'atividadeSimplesValida');
    Result.TemBaseCalculo := True;
    Result.BaseCalculo := DecimalJSON(LInsumo, 'baseCalculo');
    Result.TemValorIS := True;
    Result.ValorIS := DecimalJSON(LInsumo, 'valorImpostoSeletivo');
    Result.TemPIBS := True;
    Result.PIBS := DecimalJSON(LInsumo, 'pIBSSN');
    Result.TemPCBS := True;
    Result.PCBS := DecimalJSON(LInsumo, 'pCBSSN');

    LValor := JSONValor(LInsumo, 'tipoEnteGovernamental');
    Result.TemTpEnteGov := not EhNuloJSON(LValor);
    if Result.TemTpEnteGov then
      Result.TpEnteGov := StrToInt(LValor.Value);

    LValor := JSONValor(LInsumo, 'fatorTransicao');
    Result.TemFatorCompraGov := not EhNuloJSON(LValor);
    if Result.TemFatorCompraGov then
      Result.FatorCompraGov := TRFTRIBDecimalUtil.DeTextoExato(LValor.Value);
  finally
    LRaiz.Free;
  end;
end;

procedure VerificarDecimal(
  const ACaso, ACampo, AEsperado: string;
  const AAtual: TRFTRIBDecimal);
var
  LEsperado: TRFTRIBDecimal;
begin
  LEsperado := TRFTRIBDecimalUtil.DeTextoExato(AEsperado);
  if not TRFTRIBDecimalUtil.Igual(AAtual, LEsperado) then
    raise Exception.CreateFmt('%s: %s esperado %s, obtido %s.',
      [ACaso, ACampo, AEsperado, TRFTRIBDecimalUtil.Texto(AAtual)]);
end;

procedure Verificar(
  const ACondicao: Boolean;
  const ACaso, ADetalhe: string);
begin
  if not ACondicao then
    raise Exception.CreateFmt('%s: %s.', [ACaso, ADetalhe]);
end;

procedure TestarCRT1(const ADiretorioFixtures: string);
const
  CASO = 'simples-unit-crt1-tprbsn1';
var
  LInsumo: TRFTRIBSimplesInsumo;
  LResultado: TRFTRIBSimplesResultado;
begin
  LInsumo := CriarInsumoFixture(TPath.Combine(ADiretorioFixtures,
    'inputs\simples_unit_crt1_tpRBSN1.json'));
  LResultado := TRFTRIBSimplesNacional.CalcularItem(LInsumo);

  Verificar(LResultado.Estado = seiCalculado, CASO,
    'estado diferente de calculado');
  Verificar(LResultado.Tributos.TemBase and
    LResultado.Tributos.TemPIBS and LResultado.Tributos.TemVIBS and
    LResultado.Tributos.TemVIBSPendSusp and LResultado.Tributos.TemPCBS and
    LResultado.Tributos.TemVCBS and
    LResultado.Tributos.TemVCBSPendSusp, CASO,
    'campo tributario oficial esperado ausente');
  VerificarDecimal(CASO, 'vRBSNitem', '1000.00',
    LResultado.Tributos.VRBSNItem);
  VerificarDecimal(CASO, 'vBC', '1000.00',
    LResultado.Tributos.BaseCalculo);
  VerificarDecimal(CASO, 'pIBSSN', '1.25',
    LResultado.Tributos.PIBS);
  VerificarDecimal(CASO, 'vIBSSN', '12.50',
    LResultado.Tributos.VIBS);
  VerificarDecimal(CASO, 'vIBSPendSusp', '0.00',
    LResultado.Tributos.VIBSPendSusp);
  VerificarDecimal(CASO, 'pCBSSN', '2.75',
    LResultado.Tributos.PCBS);
  VerificarDecimal(CASO, 'vCBSSN', '27.50',
    LResultado.Tributos.VCBS);
  VerificarDecimal(CASO, 'vCBSPendSusp', '0.00',
    LResultado.Tributos.VCBSPendSusp);
  VerificarDecimal(CASO, 'totalItem', '40.00',
    LResultado.Tributos.TotalItem);
end;

procedure TestarCRT2CompraUniao(const ADiretorioFixtures: string);
const
  CASO = 'simples-unit-crt2-compra-uniao';
var
  LInsumo: TRFTRIBSimplesInsumo;
  LResultado: TRFTRIBSimplesResultado;
begin
  LInsumo := CriarInsumoFixture(TPath.Combine(ADiretorioFixtures,
    'inputs\simples_unit_crt2_compra_uniao.json'));
  LResultado := TRFTRIBSimplesNacional.CalcularItem(LInsumo);

  Verificar(LResultado.Estado = seiCalculado, CASO,
    'estado diferente de calculado');
  Verificar(LResultado.Tributos.TemBase and
    LResultado.Tributos.TemPCBS and LResultado.Tributos.TemVCBS and
    LResultado.Tributos.TemVCBSPendSusp, CASO,
    'campo CBS/base esperado ausente');
  Verificar(not LResultado.Tributos.TemPIBS and
    not LResultado.Tributos.TemVIBS and
    not LResultado.Tributos.TemVIBSPendSusp, CASO,
    'campos IBS deveriam ser suprimidos para CRT 2');
  VerificarDecimal(CASO, 'pCBSSN', '4.00',
    LResultado.Tributos.PCBS);
  VerificarDecimal(CASO, 'vCBSSN', '40.00',
    LResultado.Tributos.VCBS);
  VerificarDecimal(CASO, 'totalItem', '40.00',
    LResultado.Tributos.TotalItem);
end;

procedure TestarCRT3PendenteSuspenso(const ADiretorioFixtures: string);
const
  CASO = 'simples-unit-crt3-tpregime2-tprbsn1';
var
  LInsumo: TRFTRIBSimplesInsumo;
  LResultado: TRFTRIBSimplesResultado;
begin
  LInsumo := CriarInsumoFixture(TPath.Combine(ADiretorioFixtures,
    'inputs\simples_unit_crt3_tpRegime2.json'));
  LResultado := TRFTRIBSimplesNacional.CalcularItem(LInsumo);

  Verificar(LResultado.Estado = seiCalculado, CASO,
    'estado diferente de calculado');
  Verificar(LResultado.Tributos.TemVIBS and
    LResultado.Tributos.TemVIBSPendSusp and
    LResultado.Tributos.TemVCBS and
    LResultado.Tributos.TemVCBSPendSusp, CASO,
    'campo devido ou pendente/suspenso esperado ausente');
  VerificarDecimal(CASO, 'vIBSSN', '0.00',
    LResultado.Tributos.VIBS);
  VerificarDecimal(CASO, 'vIBSPendSusp', '12.50',
    LResultado.Tributos.VIBSPendSusp);
  VerificarDecimal(CASO, 'vCBSSN', '0.00',
    LResultado.Tributos.VCBS);
  VerificarDecimal(CASO, 'vCBSPendSusp', '27.50',
    LResultado.Tributos.VCBSPendSusp);
  VerificarDecimal(CASO, 'totalItem', '0.00',
    LResultado.Tributos.TotalItem);
end;

var
  LDiretorioFixtures: string;

begin
  try
    if ParamCount <> 1 then
      raise Exception.Create(
        'Uso: TesteRFTRIBSimplesNacional <diretorio rftrib\tests\fixtures>.');

    LDiretorioFixtures := ExpandFileName(ParamStr(1));
    if not TDirectory.Exists(LDiretorioFixtures) then
      raise Exception.CreateFmt('Diretorio de fixtures nao encontrado: %s',
        [LDiretorioFixtures]);

    TestarCRT1(LDiretorioFixtures);
    TestarCRT2CompraUniao(LDiretorioFixtures);
    TestarCRT3PendenteSuspenso(LDiretorioFixtures);

    Writeln('PASS: 3 fixtures oficiais do Simples; CRT 1, 2 e 3.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
