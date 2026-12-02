unit uRFTRIBSimplesNacional;

interface

uses
  System.SysUtils,
  uRFTRIBDecimal;

type
  ERFTRIBSimplesEntradaInsuficiente = class(Exception);
  ERFTRIBSimplesConfiguracaoInvalida = class(Exception);

  TRFTRIBSimplesDestinoValor = (
    sdvDevido,
    sdvPendenteSuspenso,
    sdvZero
  );

  TRFTRIBSimplesEstadoItem = (
    seiCalculado,
    seiNaoCalculado
  );

  { Parametros da matriz CRT x tpRegimeIBSCBS, resolvidos fora do calculo puro. }
  TRFTRIBSimplesRegime = record
    TemRegime: Boolean;
    CalculaTributos: Boolean;
    GeraIBS: Boolean;
    DestinoDevido: TRFTRIBSimplesDestinoValor;
    DestinoPendenteSuspenso: TRFTRIBSimplesDestinoValor;
  end;

  { Efeito vigente do tpRBSN; os valores devem vir da parametrizacao oficial. }
  TRFTRIBSimplesTipoReceita = record
    TemTipoReceita: Boolean;
    Codigo: Integer;
    Descricao: string;
    CompoeReceita: Boolean;
    ISCompoeReceita: Boolean;
    TemFatorReceita: Boolean;
    FatorReceita: TRFTRIBDecimal;
    PendenteSuspenso: Boolean;
  end;

  { Insumos ja resolvidos e validados, seguindo o servico puro Java oficial. }
  TRFTRIBSimplesInsumo = record
    Regime: TRFTRIBSimplesRegime;
    TipoReceita: TRFTRIBSimplesTipoReceita;
    AtividadeResolvida: Boolean;
    AtividadeValida: Boolean;
    MotivoNaoCalculo: string;
    TemBaseCalculo: Boolean;
    BaseCalculo: TRFTRIBDecimal;
    TemValorIS: Boolean;
    ValorIS: TRFTRIBDecimal;
    TemPIBS: Boolean;
    PIBS: TRFTRIBDecimal;
    TemPCBS: Boolean;
    PCBS: TRFTRIBDecimal;
    TemTpEnteGov: Boolean;
    TpEnteGov: Integer;
    TemFatorCompraGov: Boolean;
    FatorCompraGov: TRFTRIBDecimal;
    TemCasasAliquota: Boolean;
    CasasAliquota: Integer;
  end;

  TRFTRIBSimplesTributos = record
    TemVRBSNItem: Boolean;
    VRBSNItem: TRFTRIBDecimal;
    TemTpRBSN: Boolean;
    TpRBSN: Integer;
    TpRBSNDescricao: string;
    TemBase: Boolean;
    BaseCalculo: TRFTRIBDecimal;
    TemPIBS: Boolean;
    PIBS: TRFTRIBDecimal;
    TemVIBS: Boolean;
    VIBS: TRFTRIBDecimal;
    TemVIBSPendSusp: Boolean;
    VIBSPendSusp: TRFTRIBDecimal;
    TemPCBS: Boolean;
    PCBS: TRFTRIBDecimal;
    TemVCBS: Boolean;
    VCBS: TRFTRIBDecimal;
    TemVCBSPendSusp: Boolean;
    VCBSPendSusp: TRFTRIBDecimal;
    TemIS: Boolean;
    ValorIS: TRFTRIBDecimal;
    TemTotalItem: Boolean;
    TotalItem: TRFTRIBDecimal;
  end;

  TRFTRIBSimplesResultado = record
    Estado: TRFTRIBSimplesEstadoItem;
    MotivoNaoCalculo: string;
    Tributos: TRFTRIBSimplesTributos;
  end;

  TRFTRIBSimplesNacional = class
  public
    class function CalcularItem(
      const AInsumo: TRFTRIBSimplesInsumo): TRFTRIBSimplesResultado; static;
  end;

implementation

function Decimal(const AValor: string): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.DeTextoExato(AValor);
end;

function SomarExato(
  const A, B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.SomarExato(A, B);
end;

function MultiplicarExato(
  const A, B: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.MultiplicarExato(A, B);
end;

function ArredondarValorFiscal(
  const AValor: TRFTRIBDecimal): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.Arredondar(AValor, 2);
end;

function CalcularValorTributo(
  const AReceita: TRFTRIBDecimal;
  const AFatorReceita: TRFTRIBDecimal;
  const AAliquota: TRFTRIBDecimal): TRFTRIBDecimal;
var
  LBaseTributavel: TRFTRIBDecimal;
  LAliquotaFracao: TRFTRIBDecimal;
begin
  LBaseTributavel := MultiplicarExato(AReceita, AFatorReceita);
  LAliquotaFracao := TRFTRIBDecimalUtil.DividirDecimal128(
    AAliquota, Decimal('100'));
  Result := MultiplicarExato(LBaseTributavel, LAliquotaFracao);
  Result := ArredondarValorFiscal(Result);
end;

procedure RepartirValor(
  ADestino: TRFTRIBSimplesDestinoValor;
  const AValor: TRFTRIBDecimal;
  out ADevido: TRFTRIBDecimal;
  out APendenteSuspenso: TRFTRIBDecimal);
begin
  ADevido := TRFTRIBDecimalUtil.Zero;
  APendenteSuspenso := TRFTRIBDecimalUtil.Zero;
  case ADestino of
    sdvDevido:
      ADevido := AValor;
    sdvPendenteSuspenso:
      APendenteSuspenso := AValor;
    sdvZero:
      ;
  end;
end;

function DestinoPara(
  const AInsumo: TRFTRIBSimplesInsumo): TRFTRIBSimplesDestinoValor;
begin
  if AInsumo.TipoReceita.PendenteSuspenso then
    Result := AInsumo.Regime.DestinoPendenteSuspenso
  else
    Result := AInsumo.Regime.DestinoDevido;
end;

procedure ValidarInsumo(const AInsumo: TRFTRIBSimplesInsumo);
begin
  if not AInsumo.Regime.TemRegime then
    raise ERFTRIBSimplesEntradaInsuficiente.Create(
      'Configuracao vigente de regime Simples nao foi resolvida.');
  if not AInsumo.TipoReceita.TemTipoReceita then
    raise ERFTRIBSimplesEntradaInsuficiente.Create(
      'Configuracao vigente de tpRBSN nao foi resolvida.');
  if not AInsumo.TipoReceita.TemFatorReceita then
    raise ERFTRIBSimplesEntradaInsuficiente.Create(
      'Fator de receita do tpRBSN nao foi informado.');
  if not AInsumo.TemBaseCalculo then
    raise ERFTRIBSimplesEntradaInsuficiente.Create(
      'Base de calculo do item nao foi informada.');
  if AInsumo.TemCasasAliquota and (AInsumo.CasasAliquota < 0) then
    raise ERFTRIBSimplesConfiguracaoInvalida.Create(
      'A quantidade de casas decimais da aliquota nao pode ser negativa.');
  if not AInsumo.Regime.CalculaTributos then
    Exit;
  if not AInsumo.AtividadeResolvida then
    raise ERFTRIBSimplesEntradaInsuficiente.Create(
      'A atividade do Simples nao foi resolvida; nao e possivel decidir se o item calcula.');
  if not AInsumo.AtividadeValida and
    (Trim(AInsumo.MotivoNaoCalculo) = '') then
    raise ERFTRIBSimplesEntradaInsuficiente.Create(
      'Atividade invalida sem motivo de nao calculo resolvido.');
  if AInsumo.TemTpEnteGov and
    ((AInsumo.TpEnteGov < 1) or (AInsumo.TpEnteGov > 4)) then
    raise ERFTRIBSimplesConfiguracaoInvalida.CreateFmt(
      'Tipo de ente governamental fora do dominio oficial: %d.',
      [AInsumo.TpEnteGov]);
  if AInsumo.TemTpEnteGov and (AInsumo.TpEnteGov > 1) and
    (AInsumo.TemPIBS or AInsumo.TemPCBS) and
    not AInsumo.TemFatorCompraGov then
    raise ERFTRIBSimplesEntradaInsuficiente.Create(
      'Fator vigente de transicao para compra governamental nao foi resolvido.');
end;

procedure TransformarAliquotas(
  const AInsumo: TRFTRIBSimplesInsumo;
  out ATemPIBS: Boolean;
  out APIBS: TRFTRIBDecimal;
  out ATemPCBS: Boolean;
  out APCBS: TRFTRIBDecimal);
var
  LPIBS: TRFTRIBDecimal;
  LPCBS: TRFTRIBDecimal;
  LFatorComplementar: TRFTRIBDecimal;
begin
  ATemPIBS := AInsumo.TemPIBS;
  APIBS := AInsumo.PIBS;
  ATemPCBS := AInsumo.TemPCBS;
  APCBS := AInsumo.PCBS;

  if not AInsumo.TemTpEnteGov or
    not (AInsumo.TemPIBS or AInsumo.TemPCBS) then
    Exit;

  LPIBS := TRFTRIBDecimalUtil.Zero;
  LPCBS := TRFTRIBDecimalUtil.Zero;
  if AInsumo.TemPIBS then
    LPIBS := AInsumo.PIBS;
  if AInsumo.TemPCBS then
    LPCBS := AInsumo.PCBS;

  if AInsumo.TpEnteGov = 1 then
  begin
    APIBS := TRFTRIBDecimalUtil.Zero;
    APCBS := SomarExato(LPCBS, LPIBS);
  end
  else
  begin
    APIBS := SomarExato(LPIBS,
      MultiplicarExato(AInsumo.FatorCompraGov, LPCBS));
    LFatorComplementar := TRFTRIBDecimalUtil.SubtrairExato(
      TRFTRIBDecimalUtil.Um, AInsumo.FatorCompraGov);
    APCBS := MultiplicarExato(LFatorComplementar, LPCBS);
  end;

  { O Java materializa ambas as aliquotas quando alguma foi informada
    e ocorre deslocamento; um campo ausente entra como zero na transformacao. }
  ATemPIBS := True;
  ATemPCBS := True;
end;

class function TRFTRIBSimplesNacional.CalcularItem(
  const AInsumo: TRFTRIBSimplesInsumo): TRFTRIBSimplesResultado;
var
  LReceita: TRFTRIBDecimal;
  LPIBS: TRFTRIBDecimal;
  LPCBS: TRFTRIBDecimal;
  LVIBS: TRFTRIBDecimal;
  LVCBS: TRFTRIBDecimal;
  LVIBSDevido: TRFTRIBDecimal;
  LVIBSPendente: TRFTRIBDecimal;
  LVCBSDevido: TRFTRIBDecimal;
  LVCBSPendente: TRFTRIBDecimal;
  LTotal: TRFTRIBDecimal;
  LTemPIBS: Boolean;
  LTemPCBS: Boolean;
  LDestino: TRFTRIBSimplesDestinoValor;
begin
  ValidarInsumo(AInsumo);
  Result := Default(TRFTRIBSimplesResultado);
  Result.Estado := seiCalculado;

  LReceita := TRFTRIBDecimalUtil.Zero;
  if AInsumo.TipoReceita.CompoeReceita then
  begin
    LReceita := AInsumo.BaseCalculo;
    if AInsumo.TipoReceita.ISCompoeReceita and AInsumo.TemValorIS then
      LReceita := SomarExato(LReceita, AInsumo.ValorIS);
    LReceita := ArredondarValorFiscal(LReceita);
  end;
  Result.Tributos.TemVRBSNItem := True;
  Result.Tributos.VRBSNItem := LReceita;
  Result.Tributos.TemTpRBSN := True;
  Result.Tributos.TpRBSN := AInsumo.TipoReceita.Codigo;
  Result.Tributos.TpRBSNDescricao := AInsumo.TipoReceita.Descricao;

  { O servico oficial da main prioriza SOMENTE_RECEITA e atividade nao
    calculavel; esses casos publicam receita/tpRBSN, sem grupos de tributos. }
  if not AInsumo.Regime.CalculaTributos then
  begin
    Result.Estado := seiNaoCalculado;
    Result.MotivoNaoCalculo := 'REGIME_SOMENTE_RECEITA';
    Exit;
  end;
  if not AInsumo.AtividadeValida then
  begin
    Result.Estado := seiNaoCalculado;
    Result.MotivoNaoCalculo := AInsumo.MotivoNaoCalculo;
    Exit;
  end;

  TransformarAliquotas(AInsumo, LTemPIBS, LPIBS, LTemPCBS, LPCBS);
  if AInsumo.TemCasasAliquota then
  begin
    if LTemPIBS then
      LPIBS := TRFTRIBDecimalUtil.Arredondar(LPIBS,
        AInsumo.CasasAliquota);
    if LTemPCBS then
      LPCBS := TRFTRIBDecimalUtil.Arredondar(LPCBS,
        AInsumo.CasasAliquota);
  end;

  Result.Tributos.TemBase := True;
  Result.Tributos.BaseCalculo := ArredondarValorFiscal(
    MultiplicarExato(LReceita, AInsumo.TipoReceita.FatorReceita));

  LVIBS := TRFTRIBDecimalUtil.Zero;
  if LTemPIBS then
    LVIBS := CalcularValorTributo(LReceita,
      AInsumo.TipoReceita.FatorReceita, LPIBS);
  LVCBS := TRFTRIBDecimalUtil.Zero;
  if LTemPCBS then
    LVCBS := CalcularValorTributo(LReceita,
      AInsumo.TipoReceita.FatorReceita, LPCBS);

  LDestino := DestinoPara(AInsumo);
  RepartirValor(LDestino, LVIBS, LVIBSDevido, LVIBSPendente);
  RepartirValor(LDestino, LVCBS, LVCBSDevido, LVCBSPendente);

  if AInsumo.Regime.GeraIBS then
  begin
    Result.Tributos.TemPIBS := LTemPIBS;
    if LTemPIBS then
      Result.Tributos.PIBS := LPIBS;
    Result.Tributos.TemVIBS := True;
    Result.Tributos.VIBS := LVIBSDevido;
    Result.Tributos.TemVIBSPendSusp := True;
    Result.Tributos.VIBSPendSusp := LVIBSPendente;
  end;

  Result.Tributos.TemPCBS := LTemPCBS;
  if LTemPCBS then
    Result.Tributos.PCBS := LPCBS;
  Result.Tributos.TemVCBS := True;
  Result.Tributos.VCBS := LVCBSDevido;
  Result.Tributos.TemVCBSPendSusp := True;
  Result.Tributos.VCBSPendSusp := LVCBSPendente;
  Result.Tributos.TemIS := AInsumo.TemValorIS;
  if AInsumo.TemValorIS then
    Result.Tributos.ValorIS := AInsumo.ValorIS;

  LTotal := TRFTRIBDecimalUtil.Zero;
  if AInsumo.Regime.GeraIBS then
    LTotal := SomarExato(LTotal, LVIBSDevido);
  LTotal := SomarExato(LTotal, LVCBSDevido);
  if AInsumo.TemValorIS then
    LTotal := SomarExato(LTotal, AInsumo.ValorIS);
  Result.Tributos.TemTotalItem := True;
  Result.Tributos.TotalItem := LTotal;
end;

end.
