program TesteRFTRIBRegime;

{$APPTYPE CONSOLE}

uses
  System.Generics.Collections,
  System.IOUtils,
  System.JSON,
  System.SysUtils,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBRegime in '..\src\uRFTRIBRegime.pas',
  uRFTRIBSimplesNacional in '..\src\uRFTRIBSimplesNacional.pas';

type
  TCasoFixture = record
    Entrada: TRFTRIBRegimeEntrada;
    Insumo: TRFTRIBSimplesInsumo;
  end;

function JSONValor(
  AObjeto: TJSONObject;
  const ANome: string): TJSONValue;
begin
  Result := AObjeto.GetValue(ANome);
  if not Assigned(Result) then
    raise Exception.CreateFmt('Campo JSON ausente: %s.', [ANome]);
end;

function JSONObjeto(
  AObjeto: TJSONObject;
  const ANome: string): TJSONObject;
var
  LValor: TJSONValue;
begin
  LValor := JSONValor(AObjeto, ANome);
  if not (LValor is TJSONObject) then
    raise Exception.CreateFmt('Campo JSON nao e objeto: %s.', [ANome]);
  Result := TJSONObject(LValor);
end;

function JSONBooleano(
  AObjeto: TJSONObject;
  const ANome: string): Boolean;
var
  LValor: string;
begin
  LValor := JSONValor(AObjeto, ANome).Value;
  if SameText(LValor, 'true') then
    Exit(True);
  if SameText(LValor, 'false') then
    Exit(False);
  raise Exception.CreateFmt('Booleano JSON invalido em %s: %s.',
    [ANome, LValor]);
end;

function DestinoJSON(
  const AValor: string): TRFTRIBSimplesDestinoValor;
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
  Result := TRFTRIBDecimalUtil.DeTextoExato(
    JSONValor(AObjeto, ANome).Value);
end;

function EhNuloJSON(AValor: TJSONValue): Boolean;
begin
  Result := (not Assigned(AValor)) or (AValor is TJSONNull);
end;

function CriarCasoFixture(const ACaminho: string): TCasoFixture;
var
  LRaiz: TJSONValue;
  LObjetoRaiz: TJSONObject;
  LRegime: TJSONObject;
  LTipoReceita: TJSONObject;
  LInsumo: TJSONObject;
  LValor: TJSONValue;
  LAtividadeValida: Boolean;
begin
  LRaiz := TJSONObject.ParseJSONValue(TFile.ReadAllText(ACaminho));
  if not (LRaiz is TJSONObject) then
  begin
    LRaiz.Free;
    raise Exception.CreateFmt('Fixture JSON invalido: %s.', [ACaminho]);
  end;
  try
    LObjetoRaiz := TJSONObject(LRaiz);
    LRegime := JSONObjeto(LObjetoRaiz, 'regime');
    LTipoReceita := JSONObjeto(LObjetoRaiz, 'tipoReceitaBruta');
    LInsumo := JSONObjeto(LObjetoRaiz, 'insumo');

    Result := Default(TCasoFixture);
    Result.Entrada.CRT := StrToInt(JSONValor(LRegime, 'crt').Value);
    LValor := JSONValor(LRegime, 'tpRegimeIBSCBS');
    Result.Entrada.TemTpRegimeIBSCBS := not EhNuloJSON(LValor);
    if Result.Entrada.TemTpRegimeIBSCBS then
      Result.Entrada.TpRegimeIBSCBS := StrToInt(LValor.Value);

    { Valores de comportamento de regime e tipo de receita sao lidos dos
      fixtures congelados, nao inferidos a partir do CRT ou do tpRBSN. }
    Result.Entrada.Regime.TemRegime := True;
    Result.Entrada.Regime.CalculaTributos := True;
    Result.Entrada.Regime.GeraIBS := JSONBooleano(LRegime, 'geraIbs');
    Result.Entrada.Regime.DestinoDevido := DestinoJSON(
      JSONValor(LRegime, 'destinoDevido').Value);
    Result.Entrada.Regime.DestinoPendenteSuspenso := DestinoJSON(
      JSONValor(LRegime, 'destinoPendenteSuspenso').Value);

    Result.Entrada.TipoReceita.TemTipoReceita := True;
    Result.Entrada.TipoReceita.Codigo := StrToInt(
      JSONValor(LTipoReceita, 'codigo').Value);
    Result.Entrada.TipoReceita.TemFatorReceita := True;
    Result.Entrada.TipoReceita.FatorReceita := DecimalJSON(
      LTipoReceita, 'fatorReceita');
    Result.Entrada.TipoReceita.CompoeReceita := JSONBooleano(
      LTipoReceita, 'compoeReceita');
    Result.Entrada.TipoReceita.PendenteSuspenso := JSONBooleano(
      LTipoReceita, 'pendenteSuspenso');
    LValor := LTipoReceita.GetValue('impostoSeletivoCompoeReceita');
    if Assigned(LValor) then
      Result.Entrada.TipoReceita.ISCompoeReceita :=
        SameText(LValor.Value, 'true');

    LAtividadeValida := JSONBooleano(LInsumo, 'atividadeSimplesValida');
    Result.Entrada.Atividade := rraValida;
    if not LAtividadeValida then
      Result.Entrada.Atividade := rraInvalida;

    Result.Insumo.Regime := Result.Entrada.Regime;
    Result.Insumo.TipoReceita := Result.Entrada.TipoReceita;
    Result.Insumo.AtividadeResolvida := True;
    Result.Insumo.AtividadeValida := LAtividadeValida;
    Result.Insumo.TemBaseCalculo := True;
    Result.Insumo.BaseCalculo := DecimalJSON(LInsumo, 'baseCalculo');
    Result.Insumo.TemValorIS := True;
    Result.Insumo.ValorIS := DecimalJSON(LInsumo, 'valorImpostoSeletivo');
    Result.Insumo.TemPIBS := True;
    Result.Insumo.PIBS := DecimalJSON(LInsumo, 'pIBSSN');
    Result.Insumo.TemPCBS := True;
    Result.Insumo.PCBS := DecimalJSON(LInsumo, 'pCBSSN');

    LValor := JSONValor(LInsumo, 'tipoEnteGovernamental');
    Result.Insumo.TemTpEnteGov := not EhNuloJSON(LValor);
    if Result.Insumo.TemTpEnteGov then
      Result.Insumo.TpEnteGov := StrToInt(LValor.Value);

    LValor := JSONValor(LInsumo, 'fatorTransicao');
    Result.Insumo.TemFatorCompraGov := not EhNuloJSON(LValor);
    if Result.Insumo.TemFatorCompraGov then
      Result.Insumo.FatorCompraGov :=
        TRFTRIBDecimalUtil.DeTextoExato(LValor.Value);
  finally
    LRaiz.Free;
  end;
end;

procedure Verificar(
  ACondicao: Boolean;
  const ACaso, ADetalhe: string);
begin
  if not ACondicao then
    raise Exception.CreateFmt('%s: %s.', [ACaso, ADetalhe]);
end;

procedure VerificarEstado(
  AEsperado: TRFTRIBRegimeEstado;
  const ACaso: string;
  const AEntrada: TRFTRIBRegimeEntrada);
var
  LResultado: TRFTRIBRegimeResultado;
begin
  LResultado := TRFTRIBRegime.Resolver(AEntrada);
  if LResultado.Estado <> AEsperado then
    raise Exception.CreateFmt(
      '%s: estado esperado %d, obtido %d (%s).',
      [ACaso, Ord(AEsperado), Ord(LResultado.Estado), LResultado.Motivo]);
end;

function ResolverAtividadeSimulada(
  const ACaminho, ACNAE: string;
  out ACodigoAtividade, AMotivo: string): TRFTRIBRegimeAtividade;
var
  LRaiz: TJSONValue;
  LObjeto: TJSONObject;
  LMapeamentos: TJSONArray;
  LItem: TJSONValue;
  LMapeamento: TJSONObject;
  LValor: TJSONValue;
  I: Integer;
  LStatus: string;
begin
  ACodigoAtividade := '';
  AMotivo := '';
  LRaiz := TJSONObject.ParseJSONValue(TFile.ReadAllText(ACaminho));
  if not (LRaiz is TJSONObject) then
  begin
    LRaiz.Free;
    raise Exception.CreateFmt('Fixture simulado invalido: %s.', [ACaminho]);
  end;
  try
    LObjeto := TJSONObject(LRaiz);
    if not JSONBooleano(LObjeto, 'simulationOnly') then
      raise Exception.Create(
        'Fixture de atividade deve estar marcado somente para simulacao.');
    LValor := JSONValor(LObjeto, 'mappings');
    if not (LValor is TJSONArray) then
      raise Exception.Create('mappings deve ser um array JSON.');
    LMapeamentos := TJSONArray(LValor);

    for I := 0 to LMapeamentos.Count - 1 do
    begin
      LItem := LMapeamentos.Items[I];
      if not (LItem is TJSONObject) then
        raise Exception.CreateFmt('mappings[%d] deve ser objeto JSON.', [I]);
      LMapeamento := TJSONObject(LItem);
      if not SameText(JSONValor(LMapeamento, 'cnae').Value, ACNAE) then
        Continue;

      LStatus := JSONValor(LMapeamento, 'activityStatus').Value;
      LValor := LMapeamento.GetValue('cAtivSN');
      if SameText(LStatus, 'VALIDA') then
      begin
        if (not Assigned(LValor)) or (LValor is TJSONNull) or
          (Trim(LValor.Value) = '') or
          (Pos('SIMULADO-', UpperCase(LValor.Value)) <> 1) then
          raise Exception.Create(
            'Atividade valida do fixture deve ter codigo SIMULADO explicito.');
        ACodigoAtividade := LValor.Value;
        Exit(rraValida);
      end;

      if SameText(LStatus, 'AUSENTE') then
      begin
        if Assigned(LValor) and not (LValor is TJSONNull) then
          raise Exception.Create(
            'Atividade ausente do fixture nao deve ter cAtivSN.');
        AMotivo := JSONValor(LMapeamento, 'reason').Value;
        if Trim(AMotivo) = '' then
          raise Exception.Create(
            'Atividade ausente do fixture requer motivo explicito.');
        Exit(rraAusente);
      end;

      raise Exception.CreateFmt(
        'activityStatus simulado desconhecido: %s.', [LStatus]);
    end;

    raise Exception.CreateFmt(
      'CNAE nao encontrado no fixture simulado: %s.', [ACNAE]);
  finally
    LRaiz.Free;
  end;
end;

procedure TestarAtividadeSimulada(const ADiretorioFixtures: string);
const
  CASO_BASE = 'inputs\simples_unit_crt1_tpRBSN1.json';
  FIXTURE_ATIVIDADE = 'simulated_cnae_activity.json';
var
  LCaso: TCasoFixture;
  LAtividade: TRFTRIBRegimeAtividade;
  LRoteamento: TRFTRIBRegimeResultado;
  LCalculo: TRFTRIBSimplesResultado;
  LCodigoAtividade: string;
  LMotivo: string;
  LNaoEncontrado: Boolean;
begin
  LCaso := CriarCasoFixture(TPath.Combine(ADiretorioFixtures, CASO_BASE));
  LAtividade := ResolverAtividadeSimulada(
    TPath.Combine(ADiretorioFixtures, FIXTURE_ATIVIDADE),
    'SIMULADO-CNAE-VALIDO-001', LCodigoAtividade, LMotivo);
  Verificar((LAtividade = rraValida) and
    (LCodigoAtividade = 'SIMULADO-CATIVSN-001'), FIXTURE_ATIVIDADE,
    'o vinculo sintetico valido deve ser reconhecido somente no teste');

  LCaso.Entrada.Atividade := LAtividade;
  LCaso.Insumo.AtividadeResolvida := True;
  LCaso.Insumo.AtividadeValida := True;
  LRoteamento := TRFTRIBRegime.Resolver(LCaso.Entrada);
  Verificar(LRoteamento.Estado = rreCalculaTributos, FIXTURE_ATIVIDADE,
    'atividade sintetica valida deve selecionar a rota de calculo');
  LCalculo := TRFTRIBSimplesNacional.CalcularItem(LCaso.Insumo);
  Verificar(LCalculo.Estado = seiCalculado, FIXTURE_ATIVIDADE,
    'atividade sintetica valida deve permitir executar o motor de teste');

  LAtividade := ResolverAtividadeSimulada(
    TPath.Combine(ADiretorioFixtures, FIXTURE_ATIVIDADE),
    'SIMULADO-CNAE-SEM-ATIVIDADE-002', LCodigoAtividade, LMotivo);
  Verificar((LAtividade = rraAusente) and (LCodigoAtividade = '') and
    (LMotivo <> ''), FIXTURE_ATIVIDADE,
    'atividade sintetica ausente deve manter motivo e nao inventar codigo');
  LCaso.Entrada.Atividade := LAtividade;
  LRoteamento := TRFTRIBRegime.Resolver(LCaso.Entrada);
  Verificar(LRoteamento.Estado = rreSomenteReceita, FIXTURE_ATIVIDADE,
    'atividade sintetica ausente deve preservar somente receita');
  LCaso.Insumo.AtividadeValida := False;
  LCaso.Insumo.MotivoNaoCalculo := LRoteamento.Motivo;
  LCalculo := TRFTRIBSimplesNacional.CalcularItem(LCaso.Insumo);
  Verificar(LCalculo.Estado = seiNaoCalculado, FIXTURE_ATIVIDADE,
    'atividade sintetica ausente nao deve gerar tributos');

  LNaoEncontrado := False;
  try
    ResolverAtividadeSimulada(
      TPath.Combine(ADiretorioFixtures, FIXTURE_ATIVIDADE),
      'SIMULADO-CNAE-NAO-CADASTRADO', LCodigoAtividade, LMotivo);
  except
    on E: Exception do
      LNaoEncontrado := Pos(
        'CNAE nao encontrado', E.Message) > 0;
  end;
  Verificar(LNaoEncontrado, FIXTURE_ATIVIDADE,
    'CNAE sem linha sintetica deve falhar sem fallback');
end;

procedure TestarRotasCRT(const ADiretorioFixtures: string);
const
  CASOS: array[0..2] of string = (
    'simples_unit_crt1_tpRBSN1.json',
    'simples_unit_crt2_compra_uniao.json',
    'simples_unit_crt3_tpRegime2.json'
  );
  ROTAS: array[0..2] of TRFTRIBRegimeRota = (
    rrrCRT1,
    rrrCRT2,
    rrrCRT3TpRegime2
  );
var
  I: Integer;
  LCaso: TCasoFixture;
  LResultado: TRFTRIBRegimeResultado;
begin
  for I := Low(CASOS) to High(CASOS) do
  begin
    LCaso := CriarCasoFixture(TPath.Combine(
      ADiretorioFixtures, 'inputs\' + CASOS[I]));
    LResultado := TRFTRIBRegime.Resolver(LCaso.Entrada);
    Verificar(LResultado.Estado = rreCalculaTributos, CASOS[I],
      'combinacao oficial deveria selecionar o calculo de tributos');
    Verificar(LResultado.Rota = ROTAS[I], CASOS[I],
      'rota CRT/tpRegimeIBSCBS divergente');
    Verificar(LResultado.Regime.TemRegime and
      LResultado.Regime.CalculaTributos, CASOS[I],
      'configuracao oficial do regime deveria continuar calculavel');
  end;
end;

procedure TestarCombinacoesForaDoMapa;
var
  LEntrada: TRFTRIBRegimeEntrada;
begin
  LEntrada := Default(TRFTRIBRegimeEntrada);
  LEntrada.CRT := 1;
  LEntrada.TemTpRegimeIBSCBS := True;
  LEntrada.TpRegimeIBSCBS := 2;
  VerificarEstado(rreConfiguracaoInvalida, 'CRT 1 com tpRegime 2', LEntrada);

  LEntrada.CRT := 2;
  VerificarEstado(rreConfiguracaoInvalida, 'CRT 2 com tpRegime 2', LEntrada);

  LEntrada := Default(TRFTRIBRegimeEntrada);
  LEntrada.CRT := 3;
  VerificarEstado(rreEntradaInsuficiente, 'CRT 3 sem tpRegime',
    LEntrada);

  LEntrada.TemTpRegimeIBSCBS := True;
  LEntrada.TpRegimeIBSCBS := 1;
  VerificarEstado(rreConfiguracaoInvalida, 'CRT 3 com tpRegime 1',
    LEntrada);

  LEntrada := Default(TRFTRIBRegimeEntrada);
  LEntrada.CRT := 4;
  VerificarEstado(rreForaEscopo, 'MEI sem regime adicional', LEntrada);
  LEntrada.TemTpRegimeIBSCBS := True;
  LEntrada.TpRegimeIBSCBS := 2;
  VerificarEstado(rreConfiguracaoInvalida, 'MEI com tpRegime informado',
    LEntrada);

  LEntrada := Default(TRFTRIBRegimeEntrada);
  LEntrada.CRT := 2;
  LEntrada.TemTpRegimeIBSCBS := True;
  LEntrada.TpRegimeIBSCBS := 1;
  VerificarEstado(rreForaEscopo, 'CRT 2 com regime regular', LEntrada);

  LEntrada := Default(TRFTRIBRegimeEntrada);
  LEntrada.CRT := 5;
  VerificarEstado(rreConfiguracaoInvalida, 'CRT desconhecido', LEntrada);

  LEntrada.CRT := 1;
  LEntrada.TemTpRegimeIBSCBS := True;
  LEntrada.TpRegimeIBSCBS := 3;
  VerificarEstado(rreConfiguracaoInvalida, 'tpRegime desconhecido',
    LEntrada);
end;

procedure TestarConfiguracaoInsuficienteOuInvalida(
  const ADiretorioFixtures: string);
var
  LCaso: TCasoFixture;
  LEntrada: TRFTRIBRegimeEntrada;
begin
  LCaso := CriarCasoFixture(TPath.Combine(ADiretorioFixtures,
    'inputs\simples_unit_crt1_tpRBSN1.json'));
  LEntrada := LCaso.Entrada;

  LEntrada.Regime.TemRegime := False;
  VerificarEstado(rreEntradaInsuficiente, 'matriz de regime ausente',
    LEntrada);

  LEntrada := LCaso.Entrada;
  LEntrada.TipoReceita.TemTipoReceita := False;
  VerificarEstado(rreEntradaInsuficiente, 'mapeamento tpRBSN ausente',
    LEntrada);

  LEntrada := LCaso.Entrada;
  LEntrada.TipoReceita.TemFatorReceita := False;
  VerificarEstado(rreEntradaInsuficiente, 'efeito tpRBSN ausente',
    LEntrada);

  LEntrada := LCaso.Entrada;
  LEntrada.Atividade := rraNaoResolvida;
  VerificarEstado(rreEntradaInsuficiente, 'atividade nao resolvida',
    LEntrada);

  LEntrada := LCaso.Entrada;
  LEntrada.Regime.CalculaTributos := False;
  VerificarEstado(rreConfiguracaoInvalida,
    'matriz nao calculavel sem mapeamento oficial', LEntrada);
end;

procedure TestarSomenteReceita(const ADiretorioFixtures: string);
const
  CASO = 'atividade ausente: SOMENTE_RECEITA';
var
  LCaso: TCasoFixture;
  LResultadoRoteamento: TRFTRIBRegimeResultado;
  LResultadoCalculo: TRFTRIBSimplesResultado;
begin
  { O fixture oficial fornece o CRT, o regime, o tpRBSN e seu fator. A ausencia
    de atividade e representada como estado, sem fabricar um codigo cAtivSN. }
  LCaso := CriarCasoFixture(TPath.Combine(ADiretorioFixtures,
    'inputs\simples_unit_crt1_tpRBSN1.json'));
  LCaso.Entrada.Atividade := rraAusente;
  LResultadoRoteamento := TRFTRIBRegime.Resolver(LCaso.Entrada);

  Verificar(LResultadoRoteamento.Estado = rreSomenteReceita, CASO,
    'atividade ausente deve seguir o comportamento NAO_CALCULADO do Java');
  Verificar(LResultadoRoteamento.Regime.CalculaTributos, CASO,
    'somente receita nao deve ser inventado como regime da matriz');

  LCaso.Insumo.AtividadeValida := False;
  LCaso.Insumo.MotivoNaoCalculo := LResultadoRoteamento.Motivo;
  LResultadoCalculo := TRFTRIBSimplesNacional.CalcularItem(LCaso.Insumo);
  Verificar(LResultadoCalculo.Estado = seiNaoCalculado, CASO,
    'motor deveria retornar item nao calculado');
  Verificar(LResultadoCalculo.Tributos.TemVRBSNItem and
    LResultadoCalculo.Tributos.TemTpRBSN, CASO,
    'somente receita deve preservar vRBSNitem e tpRBSN resolvidos');
  Verificar(not LResultadoCalculo.Tributos.TemBase and
    not LResultadoCalculo.Tributos.TemPIBS and
    not LResultadoCalculo.Tributos.TemVIBS and
    not LResultadoCalculo.Tributos.TemPCBS and
    not LResultadoCalculo.Tributos.TemVCBS and
    not LResultadoCalculo.Tributos.TemTotalItem, CASO,
    'somente receita nao deve publicar base, IBS, CBS ou total calculado');
end;

var
  LDiretorioFixtures: string;

begin
  try
    if ParamCount <> 1 then
      raise Exception.Create(
        'Uso: TesteRFTRIBRegime <diretorio rftrib\tests\fixtures>.');

    LDiretorioFixtures := ExpandFileName(ParamStr(1));
    if not TDirectory.Exists(LDiretorioFixtures) then
      raise Exception.CreateFmt('Diretorio de fixtures nao encontrado: %s',
        [LDiretorioFixtures]);

    TestarRotasCRT(LDiretorioFixtures);
    TestarCombinacoesForaDoMapa;
    TestarConfiguracaoInsuficienteOuInvalida(LDiretorioFixtures);
    TestarSomenteReceita(LDiretorioFixtures);
    TestarAtividadeSimulada(LDiretorioFixtures);

    Writeln('PASS: roteamento, SOMENTE_RECEITA, lacunas explicitas e atividade simulada somente em teste.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
