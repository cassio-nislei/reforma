unit uRFTRIBRegimeRegular;

interface

uses
  System.SysUtils,
  uRFTRIBDecimal,
  uRFTRIBBaseCalculo,
  uRFTRIBClassificacao;

type
  ERFTRIBRegimeRegular = class(Exception);
  ERFTRIBRegimeRegularInsumoAusente = class(ERFTRIBRegimeRegular);
  ERFTRIBRegimeRegularInsumoInvalido = class(ERFTRIBRegimeRegular);

  TRFTRIBCalculoTributo = record
    GrupoPresente: Boolean;
    TemReducao: Boolean;
    TemDiferimento: Boolean;
    CST: string;
    CClassTrib: string;
    BaseCalculo: TRFTRIBDecimal;
    AliquotaPercentual: TRFTRIBDecimal;
    PercentualReducao: TRFTRIBDecimal;
    AliquotaEfetiva: TRFTRIBDecimal;
    PercentualDiferimento: TRFTRIBDecimal;
    ValorDiferido: TRFTRIBDecimal;
    Valor: TRFTRIBDecimal;
  end;

  TRFTRIBRegimeRegularInsumo = record
    Componentes: TRFTRIBComponentesBaseCalculo;
    Ano: Integer;
    Natureza: TRFTRIBNatureza;
    TipoDocumento: Integer;
    ClassificacaoCBS: TRFTRIBClassificacao;
    ClassificacaoIBSUF: TRFTRIBClassificacao;
    ClassificacaoIBSMun: TRFTRIBClassificacao;
    DiferimentoCBS: TRFTRIBDiferimento;
    DiferimentoIBSUF: TRFTRIBDiferimento;
    DiferimentoIBSMun: TRFTRIBDiferimento;
    TemReducaoCBS: Boolean;
    ReducaoCBS: TRFTRIBDecimal;
    TemReducaoIBSUF: Boolean;
    ReducaoIBSUF: TRFTRIBDecimal;
    TemReducaoIBSMun: Boolean;
    ReducaoIBSMun: TRFTRIBDecimal;
    TemAliquotaCBS: Boolean;
    AliquotaCBS: TRFTRIBDecimal;
    TemAliquotaIBSUF: Boolean;
    AliquotaIBSUF: TRFTRIBDecimal;
    TemAliquotaIBSMun: Boolean;
    AliquotaIBSMun: TRFTRIBDecimal;
    { Tributacao regular (monofasia/desoneraçao/compra governamental).
      Bloco paralelo que calcula CBS/IBS/IS sob CST e cClassTrib do
      tratamento regular, sobre a mesma base de calculo, sem reduçao
      nem diferimento. }
    TemTributacaoRegular: Boolean;
    TributacaoRegularCST: string;
    TributacaoRegularCClassTrib: string;
    TributacaoRegularClassificacaoCBS: TRFTRIBClassificacao;
    TributacaoRegularClassificacaoIBSUF: TRFTRIBClassificacao;
    TributacaoRegularClassificacaoIBSMun: TRFTRIBClassificacao;
    TributacaoRegularTemAliquotaCBS: Boolean;
    TributacaoRegularAliquotaCBS: TRFTRIBDecimal;
    TributacaoRegularTemAliquotaIBSUF: Boolean;
    TributacaoRegularAliquotaIBSUF: TRFTRIBDecimal;
    TributacaoRegularTemAliquotaIBSMun: Boolean;
    TributacaoRegularAliquotaIBSMun: TRFTRIBDecimal;
  end;

  TRFTRIBRegimeRegularResultado = record
    BaseCalculo: TRFTRIBDecimal;
    CBS: TRFTRIBCalculoTributo;
    IBSUF: TRFTRIBCalculoTributo;
    IBSMun: TRFTRIBCalculoTributo;
    ValorIBS: TRFTRIBDecimal;
    TotalTributos: TRFTRIBDecimal;
    Avisos: TRFTRIBAvisosBaseCalculo;
    { Tributacao regular (monofasia/desoneraçao/compra governamental).
      Publicado somente quando TemTributacaoRegular = True. }
    TemTributacaoRegular: Boolean;
    TributacaoRegularCBS: TRFTRIBCalculoTributo;
    TributacaoRegularIBSUF: TRFTRIBCalculoTributo;
    TributacaoRegularIBSMun: TRFTRIBCalculoTributo;
  end;

  TRFTRIBRegimeRegular = class
  private
    class function CalcularTributo(
      const AClassificacao: TRFTRIBClassificacao;
      const ATemAliquota: Boolean;
      const AAliquota: TRFTRIBDecimal;
      const ATemReducao: Boolean;
      const APercentualReducao: TRFTRIBDecimal;
      const ADiferimento: TRFTRIBDiferimento;
      const ABase: TRFTRIBDecimal;
      const ANome: string): TRFTRIBCalculoTributo; static;
    class procedure CalcularTributacaoRegular(
      const AInsumo: TRFTRIBRegimeRegularInsumo;
      const ABase: TRFTRIBDecimal;
      var AResultado: TRFTRIBRegimeRegularResultado); static;
  public
    class function CalcularItem(
      const AInsumo: TRFTRIBRegimeRegularInsumo):
      TRFTRIBRegimeRegularResultado; static;
  end;

implementation

uses
  System.Generics.Collections,
  uRFTRIBAvaliadorExpressao;

class function TRFTRIBRegimeRegular.CalcularTributo(
  const AClassificacao: TRFTRIBClassificacao;
  const ATemAliquota: Boolean;
  const AAliquota: TRFTRIBDecimal;
  const ATemReducao: Boolean;
  const APercentualReducao: TRFTRIBDecimal;
  const ADiferimento: TRFTRIBDiferimento;
  const ABase: TRFTRIBDecimal;
  const ANome: string): TRFTRIBCalculoTributo;
var
  LAliquotaFracao, LPercentualRestante: TRFTRIBDecimal;
  LValorBruto: TRFTRIBDecimal;
  LVariaveis: TDictionary<string, TRFTRIBDecimal>;
begin
  Result := Default(TRFTRIBCalculoTributo);
  Result.BaseCalculo := TRFTRIBDecimalUtil.Zero;
  Result.AliquotaPercentual := TRFTRIBDecimalUtil.Zero;
  Result.PercentualReducao := TRFTRIBDecimalUtil.Zero;
  Result.AliquotaEfetiva := TRFTRIBDecimalUtil.Zero;
  Result.PercentualDiferimento := TRFTRIBDecimalUtil.Zero;
  Result.ValorDiferido := TRFTRIBDecimalUtil.Zero;
  Result.Valor := TRFTRIBDecimalUtil.Zero;

  if Trim(AClassificacao.Codigo) = '' then
    raise ERFTRIBRegimeRegularInsumoAusente.CreateFmt(
      'Classificacao tributaria de %s nao foi resolvida.', [ANome]);
  if Trim(AClassificacao.CST) = '' then
    raise ERFTRIBRegimeRegularInsumoAusente.CreateFmt(
      'CST de %s nao foi resolvido.', [ANome]);

  if not AClassificacao.PermiteIBSCBS then
    Exit;

  if ATemReducao and not AClassificacao.PermiteReducao then
    raise ERFTRIBRegimeRegularInsumoInvalido.CreateFmt(
      'A classificacao de %s nao permite reducao de aliquota.', [ANome]);
  if AClassificacao.PermiteReducao and not ATemReducao then
    raise ERFTRIBRegimeRegularInsumoAusente.CreateFmt(
      'Percentual de reducao de %s nao foi resolvido.', [ANome]);

  if not ATemAliquota then
    raise ERFTRIBRegimeRegularInsumoAusente.CreateFmt(
      'Aliquota aplicavel de %s nao foi resolvida.', [ANome]);
  if TRFTRIBDecimalUtil.Menor(AAliquota, TRFTRIBDecimalUtil.Zero) then
    raise ERFTRIBRegimeRegularInsumoInvalido.CreateFmt(
      'Aliquota aplicavel de %s nao pode ser negativa.', [ANome]);

  Result.GrupoPresente := True;
  Result.CST := AClassificacao.CST;
  Result.CClassTrib := AClassificacao.Codigo;
  Result.BaseCalculo := ABase;
  Result.AliquotaPercentual := AAliquota;
  Result.TemReducao := AClassificacao.PermiteReducao;

  if Result.TemReducao then
  begin
    if TRFTRIBDecimalUtil.Menor(
      APercentualReducao, TRFTRIBDecimalUtil.Zero) or
      TRFTRIBDecimalUtil.Maior(
        APercentualReducao, TRFTRIBDecimalUtil.DeInteiro(100)) then
      raise ERFTRIBRegimeRegularInsumoInvalido.CreateFmt(
        'Percentual de reducao de %s deve estar entre 0 e 100.', [ANome]);
    Result.PercentualReducao := APercentualReducao;
    LPercentualRestante := TRFTRIBDecimalUtil.SubtrairExato(
      TRFTRIBDecimalUtil.DeInteiro(100), APercentualReducao);
    Result.AliquotaEfetiva := TRFTRIBDecimalUtil.DividirDecimal128(
      TRFTRIBDecimalUtil.MultiplicarExato(
        AAliquota, LPercentualRestante),
      TRFTRIBDecimalUtil.DeInteiro(100));
  end
  else
    Result.AliquotaEfetiva := AAliquota;

  LAliquotaFracao := TRFTRIBDecimalUtil.DividirDecimal128(
    Result.AliquotaEfetiva, TRFTRIBDecimalUtil.DeTextoExato('100'));
  LValorBruto := TRFTRIBDecimalUtil.Arredondar(
    TRFTRIBDecimalUtil.MultiplicarExato(ABase, LAliquotaFracao), 2);
  Result.Valor := LValorBruto;

  if ADiferimento.TemDiferimento then
  begin
    if TRFTRIBDecimalUtil.Menor(
      ADiferimento.Percentual, TRFTRIBDecimalUtil.Zero) or
      TRFTRIBDecimalUtil.Maior(
        ADiferimento.Percentual, TRFTRIBDecimalUtil.DeInteiro(100)) then
      raise ERFTRIBRegimeRegularInsumoInvalido.CreateFmt(
        'Percentual de diferimento de %s deve estar entre 0 e 100.',
        [ANome]);
    if Trim(ADiferimento.ExpressaoValor) = '' then
      raise ERFTRIBRegimeRegularInsumoAusente.CreateFmt(
        'Expressao do valor diferido de %s nao foi resolvida.', [ANome]);

    LVariaveis := TDictionary<string, TRFTRIBDecimal>.Create;
    try
      LVariaveis.Add('tributoCalculado', LValorBruto);
      Result.ValorDiferido := TRFTRIBDecimalUtil.Arredondar(
        TRFTRIBAvaliadorExpressao.Avaliar(
          ADiferimento.ExpressaoValor, LVariaveis), 2);
    finally
      LVariaveis.Free;
    end;

    if TRFTRIBDecimalUtil.Menor(
      Result.ValorDiferido, TRFTRIBDecimalUtil.Zero) or
      TRFTRIBDecimalUtil.Maior(Result.ValorDiferido, LValorBruto) then
      raise ERFTRIBRegimeRegularInsumoInvalido.CreateFmt(
        'Valor diferido de %s deve estar entre zero e o tributo calculado.',
        [ANome]);
    Result.TemDiferimento := True;
    Result.PercentualDiferimento := ADiferimento.Percentual;
    Result.Valor := TRFTRIBDecimalUtil.Arredondar(
      TRFTRIBDecimalUtil.SubtrairExato(
        LValorBruto, Result.ValorDiferido), 2);
  end
  else if not ADiferimento.Percentual.IsZero or
    (Trim(ADiferimento.ExpressaoValor) <> '') then
    raise ERFTRIBRegimeRegularInsumoInvalido.CreateFmt(
      'Dados de diferimento de %s foram fornecidos sem indicador de diferimento.',
      [ANome]);
end;

class procedure TRFTRIBRegimeRegular.CalcularTributacaoRegular(
  const AInsumo: TRFTRIBRegimeRegularInsumo;
  const ABase: TRFTRIBDecimal;
  var AResultado: TRFTRIBRegimeRegularResultado);
begin
  AResultado.TemTributacaoRegular := False;
  AResultado.TributacaoRegularCBS := Default(TRFTRIBCalculoTributo);
  AResultado.TributacaoRegularIBSUF := Default(TRFTRIBCalculoTributo);
  AResultado.TributacaoRegularIBSMun := Default(TRFTRIBCalculoTributo);

  if not AInsumo.TemTributacaoRegular then
    Exit;

  if Trim(AInsumo.TributacaoRegularCST) = '' then
    raise ERFTRIBRegimeRegularInsumoAusente.Create(
      'CST da tributacao regular nao foi informado.');
  if Trim(AInsumo.TributacaoRegularCClassTrib) = '' then
    raise ERFTRIBRegimeRegularInsumoAusente.Create(
      'cClassTrib da tributacao regular nao foi informado.');

  AResultado.TemTributacaoRegular := True;

  AResultado.TributacaoRegularCBS := CalcularTributo(
    AInsumo.TributacaoRegularClassificacaoCBS,
    AInsumo.TributacaoRegularTemAliquotaCBS,
    AInsumo.TributacaoRegularAliquotaCBS,
    False, TRFTRIBDecimalUtil.Zero,
    Default(TRFTRIBDiferimento),
    ABase, 'CBS-Regular');
  AResultado.TributacaoRegularIBSUF := CalcularTributo(
    AInsumo.TributacaoRegularClassificacaoIBSUF,
    AInsumo.TributacaoRegularTemAliquotaIBSUF,
    AInsumo.TributacaoRegularAliquotaIBSUF,
    False, TRFTRIBDecimalUtil.Zero,
    Default(TRFTRIBDiferimento),
    ABase, 'IBS-UF-Regular');
  AResultado.TributacaoRegularIBSMun := CalcularTributo(
    AInsumo.TributacaoRegularClassificacaoIBSMun,
    AInsumo.TributacaoRegularTemAliquotaIBSMun,
    AInsumo.TributacaoRegularAliquotaIBSMun,
    False, TRFTRIBDecimalUtil.Zero,
    Default(TRFTRIBDiferimento),
    ABase, 'IBS-Mun-Regular');
end;

class function TRFTRIBRegimeRegular.CalcularItem(
  const AInsumo: TRFTRIBRegimeRegularInsumo):
  TRFTRIBRegimeRegularResultado;
var
  LBase: TRFTRIBResultadoBaseCalculo;
begin
  Result := Default(TRFTRIBRegimeRegularResultado);
  Result.BaseCalculo := TRFTRIBDecimalUtil.Zero;
  Result.ValorIBS := TRFTRIBDecimalUtil.Zero;
  Result.TotalTributos := TRFTRIBDecimalUtil.Zero;

  LBase := TRFTRIBBaseCalculo.Calcular(
    AInsumo.Componentes,
    AInsumo.Ano,
    AInsumo.Natureza,
    AInsumo.TipoDocumento);

  if TRFTRIBDecimalUtil.Menor(LBase.BaseRG, TRFTRIBDecimalUtil.Zero) then
    raise ERFTRIBRegimeRegularInsumoInvalido.Create(
      'Base de calculo de CBS/IBS nao pode ser negativa.');

  Result.BaseCalculo := LBase.BaseRG;
  Result.Avisos := LBase.Avisos;
  Result.CBS := Default(TRFTRIBCalculoTributo);
  if AInsumo.TemAliquotaCBS then
    Result.CBS := CalcularTributo(
      AInsumo.ClassificacaoCBS,
      AInsumo.TemAliquotaCBS,
      AInsumo.AliquotaCBS,
      AInsumo.TemReducaoCBS,
      AInsumo.ReducaoCBS,
      AInsumo.DiferimentoCBS,
      Result.BaseCalculo,
      'CBS');
  Result.IBSUF := Default(TRFTRIBCalculoTributo);
  if AInsumo.TemAliquotaIBSUF then
    Result.IBSUF := CalcularTributo(
      AInsumo.ClassificacaoIBSUF,
      AInsumo.TemAliquotaIBSUF,
      AInsumo.AliquotaIBSUF,
      AInsumo.TemReducaoIBSUF,
      AInsumo.ReducaoIBSUF,
      AInsumo.DiferimentoIBSUF,
      Result.BaseCalculo,
      'IBS-UF');
  Result.IBSMun := Default(TRFTRIBCalculoTributo);
  if AInsumo.TemAliquotaIBSMun then
    Result.IBSMun := CalcularTributo(
      AInsumo.ClassificacaoIBSMun,
      AInsumo.TemAliquotaIBSMun,
      AInsumo.AliquotaIBSMun,
      AInsumo.TemReducaoIBSMun,
      AInsumo.ReducaoIBSMun,
      AInsumo.DiferimentoIBSMun,
      Result.BaseCalculo,
      'IBS-Mun');

  Result.ValorIBS := TRFTRIBDecimalUtil.SomarExato(
    Result.IBSUF.Valor, Result.IBSMun.Valor);
  Result.TotalTributos := TRFTRIBDecimalUtil.SomarExato(
    Result.CBS.Valor, Result.ValorIBS);

  CalcularTributacaoRegular(AInsumo, Result.BaseCalculo, Result);
end;

end.
