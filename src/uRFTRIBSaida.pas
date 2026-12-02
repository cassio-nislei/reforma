unit uRFTRIBSaida;

interface

uses
  System.SysUtils,
  uRFTRIBDecimal,
  uRFTRIBRegimeRegular,
  uRFTRIBIS;

type
  ERFTRIBSaida = class(Exception);
  ERFTRIBSaidaSemItens = class(ERFTRIBSaida);
  ERFTRIBSaidaInconsistente = class(ERFTRIBSaida);

  TRFTRIBItensSaida = array of TRFTRIBRegimeRegularResultado;
  TRFTRIBResultadosIS = array of TRFTRIBISResultado;

  TRFTRIBSaida = record
    Itens: TRFTRIBItensSaida;
    ItensIS: TRFTRIBResultadosIS;
    GrupoCBS: Boolean;
    GrupoIBSUF: Boolean;
    GrupoIBSMun: Boolean;
    GrupoIS: Boolean;
    TotalBaseCalculo: TRFTRIBDecimal;
    TotalCBS: TRFTRIBDecimal;
    TotalIBSUF: TRFTRIBDecimal;
    TotalIBSMun: TRFTRIBDecimal;
    TotalIBS: TRFTRIBDecimal;
    TotalIS: TRFTRIBDecimal;
    TotalTributos: TRFTRIBDecimal;
  end;

  TRFTRIBSaidaBuilder = class
  private
    class procedure ValidarGrupo(
      const ACalculo: TRFTRIBCalculoTributo;
      const ANome: string); static;
  public
    class function Construir(
      const AItens: array of TRFTRIBRegimeRegularResultado): TRFTRIBSaida;
      static;
    class function ConstruirComIS(
      const AItens: array of TRFTRIBRegimeRegularResultado;
      const AResultadosIS: TRFTRIBResultadosIS): TRFTRIBSaida;
      static;
  end;

implementation

class procedure TRFTRIBSaidaBuilder.ValidarGrupo(
  const ACalculo: TRFTRIBCalculoTributo;
  const ANome: string);
var
  LPercentualRestante: TRFTRIBDecimal;
  LAliquotaEfetivaEsperada: TRFTRIBDecimal;
  LValorBruto: TRFTRIBDecimal;
  LValorEsperado: TRFTRIBDecimal;
begin
  if ACalculo.GrupoPresente then
  begin
    if (Trim(ACalculo.CST) = '') or (Trim(ACalculo.CClassTrib) = '') then
      raise ERFTRIBSaidaInconsistente.CreateFmt(
        'O grupo %s nao possui CST e cClassTrib resolvidos.', [ANome]);
    if ACalculo.TemReducao then
    begin
      if TRFTRIBDecimalUtil.Menor(
        ACalculo.PercentualReducao, TRFTRIBDecimalUtil.Zero) or
        TRFTRIBDecimalUtil.Maior(
          ACalculo.PercentualReducao, TRFTRIBDecimalUtil.DeInteiro(100)) then
        raise ERFTRIBSaidaInconsistente.CreateFmt(
          'O grupo %s possui percentual de reducao fora do intervalo 0 a 100.',
          [ANome]);
      LPercentualRestante := TRFTRIBDecimalUtil.SubtrairExato(
        TRFTRIBDecimalUtil.DeInteiro(100), ACalculo.PercentualReducao);
      LAliquotaEfetivaEsperada := TRFTRIBDecimalUtil.DividirDecimal128(
        TRFTRIBDecimalUtil.MultiplicarExato(
          ACalculo.AliquotaPercentual, LPercentualRestante),
        TRFTRIBDecimalUtil.DeInteiro(100));
      if not TRFTRIBDecimalUtil.Igual(
        ACalculo.AliquotaEfetiva, LAliquotaEfetivaEsperada) then
        raise ERFTRIBSaidaInconsistente.CreateFmt(
          'O grupo %s possui aliquota efetiva inconsistente com a reducao.',
          [ANome]);
    end
    else if not ACalculo.PercentualReducao.IsZero then
      raise ERFTRIBSaidaInconsistente.CreateFmt(
        'O grupo %s nao declara reducao, mas possui percentual de reducao.',
        [ANome]);
    if ACalculo.TemDiferimento then
    begin
      if TRFTRIBDecimalUtil.Menor(
        ACalculo.PercentualDiferimento, TRFTRIBDecimalUtil.Zero) or
        TRFTRIBDecimalUtil.Maior(
          ACalculo.PercentualDiferimento,
          TRFTRIBDecimalUtil.DeInteiro(100)) then
        raise ERFTRIBSaidaInconsistente.CreateFmt(
          'O grupo %s possui percentual de diferimento fora do intervalo 0 a 100.',
          [ANome]);
      LValorBruto := TRFTRIBDecimalUtil.Arredondar(
        TRFTRIBDecimalUtil.DividirDecimal128(
          TRFTRIBDecimalUtil.MultiplicarExato(
            ACalculo.BaseCalculo, ACalculo.AliquotaEfetiva),
          TRFTRIBDecimalUtil.DeInteiro(100)), 2);
      if TRFTRIBDecimalUtil.Menor(
        ACalculo.ValorDiferido, TRFTRIBDecimalUtil.Zero) or
        TRFTRIBDecimalUtil.Maior(ACalculo.ValorDiferido, LValorBruto) then
        raise ERFTRIBSaidaInconsistente.CreateFmt(
          'O grupo %s possui valor diferido fora do intervalo do tributo calculado.',
          [ANome]);
      LValorEsperado := TRFTRIBDecimalUtil.Arredondar(
        TRFTRIBDecimalUtil.SubtrairExato(
          LValorBruto, ACalculo.ValorDiferido), 2);
      if not TRFTRIBDecimalUtil.Igual(ACalculo.Valor, LValorEsperado) then
        raise ERFTRIBSaidaInconsistente.CreateFmt(
          'O grupo %s possui valor liquido inconsistente com o diferimento.',
          [ANome]);
    end
    else if not ACalculo.PercentualDiferimento.IsZero or
      not ACalculo.ValorDiferido.IsZero then
      raise ERFTRIBSaidaInconsistente.CreateFmt(
        'O grupo %s nao declara diferimento, mas possui dados de diferimento.',
        [ANome]);
    Exit;
  end;

  if ACalculo.TemReducao or
    ACalculo.TemDiferimento or
    not ACalculo.PercentualReducao.IsZero or
    not ACalculo.AliquotaEfetiva.IsZero or
    not ACalculo.PercentualDiferimento.IsZero or
    not ACalculo.ValorDiferido.IsZero or
    not ACalculo.BaseCalculo.IsZero or
    not ACalculo.AliquotaPercentual.IsZero or
    not ACalculo.Valor.IsZero or
    (Trim(ACalculo.CST) <> '') or
    (Trim(ACalculo.CClassTrib) <> '') then
    raise ERFTRIBSaidaInconsistente.CreateFmt(
      'O grupo %s esta marcado como ausente, mas contem dados.', [ANome]);
end;

class function TRFTRIBSaidaBuilder.Construir(
  const AItens: array of TRFTRIBRegimeRegularResultado): TRFTRIBSaida;
var
  LResultadosIS: TRFTRIBResultadosIS;
begin
  Result := ConstruirComIS(AItens, LResultadosIS);
end;

class function TRFTRIBSaidaBuilder.ConstruirComIS(
  const AItens: array of TRFTRIBRegimeRegularResultado;
  const AResultadosIS: TRFTRIBResultadosIS): TRFTRIBSaida;
var
  I: Integer;
  LItem: TRFTRIBRegimeRegularResultado;
  LIS: TRFTRIBISResultado;
begin
  if Length(AItens) = 0 then
    raise ERFTRIBSaidaSemItens.Create(
      'Nao e possivel montar a saida fiscal sem itens calculados.');
  if (Length(AResultadosIS) > 0) and
    (Length(AResultadosIS) <> Length(AItens)) then
    raise ERFTRIBSaidaInconsistente.Create(
      'A quantidade de resultados IS deve corresponder a quantidade de itens.');

  Result := Default(TRFTRIBSaida);
  Result.TotalBaseCalculo := TRFTRIBDecimalUtil.Zero;
  Result.TotalCBS := TRFTRIBDecimalUtil.Zero;
  Result.TotalIBSUF := TRFTRIBDecimalUtil.Zero;
  Result.TotalIBSMun := TRFTRIBDecimalUtil.Zero;
  Result.TotalIBS := TRFTRIBDecimalUtil.Zero;
  Result.TotalIS := TRFTRIBDecimalUtil.Zero;
  Result.TotalTributos := TRFTRIBDecimalUtil.Zero;
  SetLength(Result.Itens, Length(AItens));
  if Length(AResultadosIS) > 0 then
    SetLength(Result.ItensIS, Length(AResultadosIS));

  for I := Low(AItens) to High(AItens) do
  begin
    LItem := AItens[I];
    ValidarGrupo(LItem.CBS, 'CBS');
    ValidarGrupo(LItem.IBSUF, 'IBS-UF');
    ValidarGrupo(LItem.IBSMun, 'IBS-Mun');

    Result.Itens[I] := LItem;
    if Length(AResultadosIS) > 0 then
    begin
      LIS := AResultadosIS[I];
      if LIS.TemIS then
      begin
        if (Trim(LIS.CSTIS) = '') or (Trim(LIS.CClassTribIS) = '') then
          raise ERFTRIBSaidaInconsistente.Create(
            'O grupo IS nao possui CST e cClassTrib resolvidos.');
        Result.GrupoIS := True;
        Result.TotalIS := TRFTRIBDecimalUtil.SomarExato(
          Result.TotalIS, LIS.VIS);
      end
      else if not LIS.VBCIS.IsZero or
        not LIS.PIS.IsZero or
        not LIS.AdRemIS.IsZero or
        not LIS.QTrib.IsZero or
        not LIS.VIS.IsZero or
        (Trim(LIS.CSTIS) <> '') or
        (Trim(LIS.CClassTribIS) <> '') or
        (Trim(LIS.UTrib) <> '') then
        raise ERFTRIBSaidaInconsistente.Create(
          'O grupo IS esta marcado como ausente, mas contem dados.');
      Result.ItensIS[I] := LIS;
    end;
    Result.TotalBaseCalculo := TRFTRIBDecimalUtil.SomarExato(
      Result.TotalBaseCalculo, LItem.BaseCalculo);

    if LItem.CBS.GrupoPresente then
    begin
      Result.GrupoCBS := True;
      Result.TotalCBS := TRFTRIBDecimalUtil.SomarExato(
        Result.TotalCBS, LItem.CBS.Valor);
    end;
    if LItem.IBSUF.GrupoPresente then
    begin
      Result.GrupoIBSUF := True;
      Result.TotalIBSUF := TRFTRIBDecimalUtil.SomarExato(
        Result.TotalIBSUF, LItem.IBSUF.Valor);
    end;
    if LItem.IBSMun.GrupoPresente then
    begin
      Result.GrupoIBSMun := True;
      Result.TotalIBSMun := TRFTRIBDecimalUtil.SomarExato(
        Result.TotalIBSMun, LItem.IBSMun.Valor);
    end;

    Result.TotalIBS := TRFTRIBDecimalUtil.SomarExato(
      Result.TotalIBSUF, Result.TotalIBSMun);
    Result.TotalTributos := TRFTRIBDecimalUtil.SomarExato(
      Result.TotalCBS, Result.TotalIBS);
    Result.TotalTributos := TRFTRIBDecimalUtil.SomarExato(
      Result.TotalTributos, Result.TotalIS);
  end;
end;

end.
