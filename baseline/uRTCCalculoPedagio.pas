unit uRTCCalculoPedagio;

interface

uses
  uRTCDecimal,
  uRTCContratosPedagio;

type
  TRTCPedagioTrechoCalculo = record
    Numero: Integer;
    Municipio: Int64;
    UF: string;
    BaseCalculo: TRTCDecimal;
    ExtensaoTrecho: TRTCDecimal;
    AliquotaCBS: TRTCDecimal;
    AliquotaIBSEstadual: TRTCDecimal;
    AliquotaIBSMunicipal: TRTCDecimal;
  end;

  TRTCPedagioTrechosCalculo = array of TRTCPedagioTrechoCalculo;

  TCalculoPedagio = class
  public
    class function CalcularTrecho(
      const ATrecho: TRTCPedagioTrechoCalculo;
      const AExtensaoTotal: TRTCDecimal): TRTCPedagioTrechoResultado; static;
    class function Totalizar(
      const ATrechos: TRTCPedagioTrechosResultado): TRTCPedagioTotal; static;
  end;

implementation

function CalcularTributo(
  const ABaseCalculo, AAliquotaPercentual,
  AAliquotaEfetivaPercentual, AAliquotaEfetivaFator: TRTCDecimal
  ): TRTCPedagioTributoResultado;
begin
  Result := Default(TRTCPedagioTributoResultado);
  Result.Aliquota := AAliquotaPercentual;
  Result.AliquotaEfetiva := AAliquotaEfetivaPercentual;
  Result.TributoCalculado := TRTCDecimalUtil.Multiplicar(
    ABaseCalculo,
    AAliquotaEfetivaFator);
end;

class function TCalculoPedagio.CalcularTrecho(
  const ATrecho: TRTCPedagioTrechoCalculo;
  const AExtensaoTotal: TRTCDecimal): TRTCPedagioTrechoResultado;
var
  LFatorCBS: TRTCDecimal;
  LFatorIBSEstadual: TRTCDecimal;
  LFatorIBSMunicipal: TRTCDecimal;
  LFatorEfetivoCBS: TRTCDecimal;
  LFatorEfetivoIBSEstadual: TRTCDecimal;
  LFatorEfetivoIBSMunicipal: TRTCDecimal;
begin
  Result := Default(TRTCPedagioTrechoResultado);
  Result.Numero := ATrecho.Numero;
  Result.Municipio := ATrecho.Municipio;
  Result.UF := ATrecho.UF;
  Result.BaseCalculo := ATrecho.BaseCalculo;
  Result.ExtensaoTrecho := ATrecho.ExtensaoTrecho;

  { O Java calcula aliquota efetiva = aliquota * extensao do trecho /
    extensao total. A base e distribuida entre os trechos e permanece igual
    em todos eles. }
  { Preserva a ordem exata do Java: aliquota percentual -> fator / 100 ->
    multiplicacao pela extensao -> divisao pela extensao total. O tributo
    usa diretamente o fator efetivo; o percentual efetivo e apenas a
    representacao com o ponto deslocado, usada na saida. Cada operacao
    intermediaria usa 8 casas e HALF_EVEN. }
  LFatorCBS := TRTCDecimalUtil.DividirPorCem(ATrecho.AliquotaCBS);
  LFatorIBSEstadual := TRTCDecimalUtil.DividirPorCem(
    ATrecho.AliquotaIBSEstadual);
  LFatorIBSMunicipal := TRTCDecimalUtil.DividirPorCem(
    ATrecho.AliquotaIBSMunicipal);

  LFatorEfetivoCBS := TRTCDecimalUtil.Dividir(
    TRTCDecimalUtil.Multiplicar(LFatorCBS, ATrecho.ExtensaoTrecho),
    AExtensaoTotal);
  LFatorEfetivoIBSEstadual := TRTCDecimalUtil.Dividir(
    TRTCDecimalUtil.Multiplicar(LFatorIBSEstadual, ATrecho.ExtensaoTrecho),
    AExtensaoTotal);
  LFatorEfetivoIBSMunicipal := TRTCDecimalUtil.Dividir(
    TRTCDecimalUtil.Multiplicar(LFatorIBSMunicipal, ATrecho.ExtensaoTrecho),
    AExtensaoTotal);

  Result.CBS := CalcularTributo(ATrecho.BaseCalculo,
    ATrecho.AliquotaCBS,
    TRTCDecimalUtil.MultiplicarPorCem(LFatorEfetivoCBS),
    LFatorEfetivoCBS);
  Result.IBSEstadual := CalcularTributo(ATrecho.BaseCalculo,
    ATrecho.AliquotaIBSEstadual,
    TRTCDecimalUtil.MultiplicarPorCem(LFatorEfetivoIBSEstadual),
    LFatorEfetivoIBSEstadual);
  Result.IBSMunicipal := CalcularTributo(ATrecho.BaseCalculo,
    ATrecho.AliquotaIBSMunicipal,
    TRTCDecimalUtil.MultiplicarPorCem(LFatorEfetivoIBSMunicipal),
    LFatorEfetivoIBSMunicipal);
end;

class function TCalculoPedagio.Totalizar(
  const ATrechos: TRTCPedagioTrechosResultado): TRTCPedagioTotal;
var
  LIndice: Integer;
  LTrecho: TRTCPedagioTrechoResultado;
begin
  Result := Default(TRTCPedagioTotal);
  if Length(ATrechos) = 0 then
    Exit;

  LTrecho := ATrechos[0];
  Result.CBSTotal.BaseCalculo := LTrecho.BaseCalculo;
  Result.IBSEstadualTotal.BaseCalculo := LTrecho.BaseCalculo;
  Result.IBSMunicipalTotal.BaseCalculo := LTrecho.BaseCalculo;
  Result.CBSTotal.ValorApurado := TRTCDecimalUtil.Zero;
  Result.CBSTotal.ValorDevido := TRTCDecimalUtil.Zero;
  Result.CBSTotal.ValorTributo := TRTCDecimalUtil.Zero;
  Result.IBSEstadualTotal.ValorApurado := TRTCDecimalUtil.Zero;
  Result.IBSEstadualTotal.ValorDevido := TRTCDecimalUtil.Zero;
  Result.IBSEstadualTotal.ValorTributo := TRTCDecimalUtil.Zero;
  Result.IBSMunicipalTotal.ValorApurado := TRTCDecimalUtil.Zero;
  Result.IBSMunicipalTotal.ValorDevido := TRTCDecimalUtil.Zero;
  Result.IBSMunicipalTotal.ValorTributo := TRTCDecimalUtil.Zero;

  for LIndice := 0 to High(ATrechos) do
  begin
    LTrecho := ATrechos[LIndice];
    Result.CBSTotal.ValorApurado := TRTCDecimalUtil.Somar(
      Result.CBSTotal.ValorApurado, LTrecho.CBS.TributoCalculado);
    Result.IBSEstadualTotal.ValorApurado := TRTCDecimalUtil.Somar(
      Result.IBSEstadualTotal.ValorApurado,
      LTrecho.IBSEstadual.TributoCalculado);
    Result.IBSMunicipalTotal.ValorApurado := TRTCDecimalUtil.Somar(
      Result.IBSMunicipalTotal.ValorApurado,
      LTrecho.IBSMunicipal.TributoCalculado);
  end;

  Result.CBSTotal.ValorDevido := Result.CBSTotal.ValorApurado;
  Result.CBSTotal.ValorTributo := Result.CBSTotal.ValorApurado;
  Result.IBSEstadualTotal.ValorDevido :=
    Result.IBSEstadualTotal.ValorApurado;
  Result.IBSEstadualTotal.ValorTributo :=
    Result.IBSEstadualTotal.ValorApurado;
  Result.IBSMunicipalTotal.ValorDevido :=
    Result.IBSMunicipalTotal.ValorApurado;
  Result.IBSMunicipalTotal.ValorTributo :=
    Result.IBSMunicipalTotal.ValorApurado;
end;

end.
