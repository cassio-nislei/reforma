unit uRTCCalculoSimplesNacional;

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCDecimal,
  uRTCContratosSimplesNacional;

type
  TRTCSimplesCalculoResultado = record
    Estado: TRTCSimplesEstadoItem;
    Tributos: TRTCSimplesTributos;
  end;

  TCalculoSimplesNacional = class
  public
    class function CalcularItem(
      const AInsumo: TRTCSimplesInsumoCalculo): TRTCSimplesCalculoResultado; static;
    class function Totalizar(
      const AObjetos: TRTCSimplesObjetos): TRTCSimplesTotal; static;
  end;

implementation

function SomarValores(const A, B: TRTCDecimal): TRTCDecimal;
begin
  Result := TRTCDecimalUtil.Somar(A, B);
end;

function ValorTributo(const ARBSN, AFatorReceita,
  AAliquota: TRTCDecimal): TRTCDecimal;
var
  LBase: TRTCDecimal;
begin
  if AFatorReceita.IsZero then
    Exit(TRTCDecimalUtil.Zero);
  LBase := SomarValores(ARBSN, TRTCDecimalUtil.Zero);
  LBase := TRTCDecimalUtil.Multiplicar(LBase, AFatorReceita);
  Result := TRTCDecimalUtil.Multiplicar(LBase,
    TRTCDecimalUtil.DividirPorCem(AAliquota));
end;

procedure RepartirValor(
  ADestino: TRTCSimplesDestinoValor;
  const AValor: TRTCDecimal;
  out ADevido: TRTCDecimal;
  out APendenteSuspenso: TRTCDecimal);
begin
  ADevido := TRTCDecimalUtil.Zero;
  APendenteSuspenso := TRTCDecimalUtil.Zero;
  case ADestino of
    sdvDevido:
      ADevido := AValor;
    sdvPendenteSuspenso:
      APendenteSuspenso := AValor;
    sdvZero:
      ;
  end;
end;

class function TCalculoSimplesNacional.CalcularItem(
  const AInsumo: TRTCSimplesInsumoCalculo): TRTCSimplesCalculoResultado;
var
  LVRBSNItem: TRTCDecimal;
  LPIBS: TRTCDecimal;
  LPCBS: TRTCDecimal;
  LVIBS: TRTCDecimal;
  LVCBS: TRTCDecimal;
  LTotal: TRTCDecimal;
  LVIBSDevido: TRTCDecimal;
  LVIBSPendente: TRTCDecimal;
  LVCBSDevido: TRTCDecimal;
  LVCBSPendente: TRTCDecimal;
  LDestinoIBS: TRTCSimplesDestinoValor;
  LDestinoCBS: TRTCSimplesDestinoValor;
  LTemAliquotaCBS: Boolean;
begin
  Result := Default(TRTCSimplesCalculoResultado);
  Result.Estado := seiCalculado;

  if AInsumo.TipoReceita.CompoeReceita then
  begin
    if AInsumo.TipoReceita.ISCompoeReceita then
      LVRBSNItem := SomarValores(AInsumo.BaseCalculo,
        AInsumo.ValorImpostoSeletivo)
    else
      LVRBSNItem := AInsumo.BaseCalculo;
  end
  else
    LVRBSNItem := TRTCDecimalUtil.Zero;

  Result.Tributos.TemRBSNItem := True;
  Result.Tributos.VRBSNItem := LVRBSNItem;
  Result.Tributos.TpRBSN := AInsumo.TipoReceita.Codigo;
  Result.Tributos.TpRBSNDescricao := AInsumo.TipoReceita.Descricao;

  { cAtivSN ausente, desconhecido ou inadmissivel: o item nao e calculado. }
  if not AInsumo.AtividadeValida then
  begin
    Result.Estado := seiNaoCalculado;
    Exit;
  end;

  LPIBS := TRTCDecimalUtil.Zero;
  LPCBS := TRTCDecimalUtil.Zero;
  if AInsumo.TemPIBS then
    LPIBS := AInsumo.PIBS;
  if AInsumo.TemPCBS then
    LPCBS := AInsumo.PCBS;

  { aplicarDeslocamentoCbsIbs: compra governamental desloca CBS -> IBS. O
    redutor pRedutor nao participa do evento oficial do Simples Nacional.
    Sem nenhuma aliquota informada, o Java preserva a ausencia dos campos e
    nao executa o deslocamento. }
  LTemAliquotaCBS := AInsumo.TemPCBS;
  if (not LTemAliquotaCBS) and AInsumo.TemPIBS then
    LTemAliquotaCBS := True;

  if AInsumo.TemPIBS or AInsumo.TemPCBS then
  begin
    if AInsumo.TpEnteGov = 1 then
    begin
      LPCBS := SomarValores(LPCBS, LPIBS);
      LPIBS := TRTCDecimalUtil.Zero;
    end
    else if AInsumo.TpEnteGov >= 2 then
    begin
      if not AInsumo.TemFatorCompraGov then
        raise Exception.Create(
          'Fator de transicao de compra governamental nao resolvido.');
      LPIBS := SomarValores(LPIBS,
        TRTCDecimalUtil.Multiplicar(AInsumo.FatorCompraGov, LPCBS));
      LPCBS := TRTCDecimalUtil.Multiplicar(
        TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.DeTexto('1'),
          AInsumo.FatorCompraGov), LPCBS);
    end;
  end;

  Result.Tributos.TemBase := True;
  Result.Tributos.BaseCalculo := TRTCDecimalUtil.Multiplicar(LVRBSNItem,
    AInsumo.TipoReceita.FatorReceita);

  LVIBS := ValorTributo(LVRBSNItem, AInsumo.TipoReceita.FatorReceita, LPIBS);
  LVCBS := ValorTributo(LVRBSNItem, AInsumo.TipoReceita.FatorReceita, LPCBS);

  if AInsumo.TipoReceita.PendenteSuspenso then
  begin
    LDestinoIBS := AInsumo.Regime.DestinoPendenteSuspenso;
    LDestinoCBS := AInsumo.Regime.DestinoPendenteSuspenso;
  end
  else
  begin
    LDestinoIBS := AInsumo.Regime.DestinoDevido;
    LDestinoCBS := AInsumo.Regime.DestinoDevido;
  end;

  RepartirValor(LDestinoIBS, LVIBS, LVIBSDevido, LVIBSPendente);
  RepartirValor(LDestinoCBS, LVCBS, LVCBSDevido, LVCBSPendente);

  { pIBSSN e pCBSSN preservam a presenca da entrada. O deslocamento pode
    materializar pCBSSN quando somente pIBSSN foi informada; sem nenhuma
    aliquota, ambos permanecem ausentes. Ja vIBS/vCBS sao valores calculados e
    existem sempre no item CALCULADO (zero quando a aliquota foi dispensada). }
  if AInsumo.Regime.GeraIBS then
  begin
    if AInsumo.TpEnteGov > 0 then
      Result.Tributos.TemPIBS := LTemAliquotaCBS
    else
      Result.Tributos.TemPIBS := AInsumo.TemPIBS;
    if Result.Tributos.TemPIBS then
      Result.Tributos.PIBS := LPIBS;
    Result.Tributos.TemVIBS := True;
    Result.Tributos.VIBS := LVIBSDevido;
    Result.Tributos.TemVIBSPendSusp := True;
    Result.Tributos.VIBSPendSusp := LVIBSPendente;
  end;

  Result.Tributos.TemPCBS := LTemAliquotaCBS;
  if LTemAliquotaCBS then
    Result.Tributos.PCBS := LPCBS;
  Result.Tributos.TemVCBS := True;
  Result.Tributos.VCBS := LVCBSDevido;
  Result.Tributos.TemVCBSPendSusp := True;
  Result.Tributos.VCBSPendSusp := LVCBSPendente;

  Result.Tributos.TemIS := True;
  Result.Tributos.ImpostoSeletivo.Valor :=
    AInsumo.ValorImpostoSeletivo;

  LTotal := TRTCDecimalUtil.Zero;
  if AInsumo.Regime.GeraIBS then
    LTotal := SomarValores(LTotal, LVIBSDevido);
  LTotal := SomarValores(LTotal, LVCBSDevido);
  LTotal := SomarValores(LTotal, AInsumo.ValorImpostoSeletivo);
  Result.Tributos.TemTotalItem := True;
  Result.Tributos.TotalItem := LTotal;
end;

class function TCalculoSimplesNacional.Totalizar(
  const AObjetos: TRTCSimplesObjetos): TRTCSimplesTotal;
var
  LIndice: Integer;
  LObjeto: TRTCSimplesObjeto;
begin
  Result := Default(TRTCSimplesTotal);

  for LIndice := 0 to High(AObjetos) do
  begin
    LObjeto := AObjetos[LIndice];
    if not LObjeto.TemTributos then
      Continue;

    { Itens CALCULADO e NAO_CALCULADO possuem tribCalc. O item
      NAO_CALCULADO so possui vRBSNitem; por isso a soma da RBSN ocorre
      antes do filtro dos demais campos. Itens com erro nao possuem
      tribCalc e ficam fora de todos os totais. }
    if LObjeto.Tributos.TemRBSNItem then
    begin
      Result.VRBSNTotal := SomarValores(Result.VRBSNTotal,
        LObjeto.Tributos.VRBSNItem);
      Result.TemRBSNTotal := True;
    end;
    if (LObjeto.Estado <> seiCalculado) then
      Continue;
    if LObjeto.Tributos.TemBase then
    begin
      Result.BaseCalculo := SomarValores(Result.BaseCalculo,
        LObjeto.Tributos.BaseCalculo);
      Result.TemBase := True;
    end;
    if LObjeto.Tributos.TemVIBS then
    begin
      Result.VIBS := SomarValores(Result.VIBS, LObjeto.Tributos.VIBS);
      Result.TemVIBS := True;
    end;
    if LObjeto.Tributos.TemVIBSPendSusp then
    begin
      Result.VIBSPendSusp := SomarValores(Result.VIBSPendSusp,
        LObjeto.Tributos.VIBSPendSusp);
      Result.TemVIBSPendSusp := True;
    end;
    if LObjeto.Tributos.TemVCBS then
    begin
      Result.VCBS := SomarValores(Result.VCBS, LObjeto.Tributos.VCBS);
      Result.TemVCBS := True;
    end;
    if LObjeto.Tributos.TemVCBSPendSusp then
    begin
      Result.VCBSPendSusp := SomarValores(Result.VCBSPendSusp,
        LObjeto.Tributos.VCBSPendSusp);
      Result.TemVCBSPendSusp := True;
    end;
    if LObjeto.Tributos.TemIS then
    begin
      Result.TotalIS := SomarValores(Result.TotalIS,
        LObjeto.Tributos.ImpostoSeletivo.Valor);
      Result.TemTotalIS := True;
    end;
  end;

  if Result.TemVIBS or Result.TemVCBS or Result.TemTotalIS then
  begin
    Result.TotalTributos := TRTCDecimalUtil.Zero;
    if Result.TemVIBS then
      Result.TotalTributos := SomarValores(Result.TotalTributos, Result.VIBS);
    if Result.TemVCBS then
      Result.TotalTributos := SomarValores(Result.TotalTributos, Result.VCBS);
    if Result.TemTotalIS then
      Result.TotalTributos := SomarValores(Result.TotalTributos, Result.TotalIS);
    Result.TemTotalTributos := True;
  end;
end;

end.
