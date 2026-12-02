unit uRTCBaseNFSe;

{
  Base de cálculo da NFS-e.

  Paridade com NfseService.calcularBaseCalculo:
    base = vServ - (desconto + reembolso + dedução/redução + PIS + COFINS + ISS)

  Regras de vigência:
    - CBS/IBS: somente a partir de 2026;
    - PIS/COFINS: não podem ser informados a partir de 2027;
    - ISS: não pode ser informado a partir de 2033.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
  System.DateUtils,
{$ELSE}
  SysUtils,
  DateUtils,
{$ENDIF}
  uRTCContratosNFSe,
  uRTCDecimal;

const
  COD_ERRO_BASE_NFSE = 'ERRO_BASE_NFSE';
  MSG_ANO_FATO_GENERADOR_NFSE =
    'O ano do fato gerador deve ser 2026 ou superior';
  MSG_VALOR_SERVICO_NFSE =
    'Valor do serviço deve ser maior que zero';
  MSG_VALOR_NEGATIVO_NFSE =
    'Valores da NFS-e devem ser informados maiores ou iguais a zero';
  MSG_VALORES_EXTINCAO_NFSE =
    'Os seguintes campos não podem ser informados a partir de %d: %s';
  MSG_BASE_NEGATIVA_NFSE =
    'Base de cálculo não pode ser negativa. Valores que não integram a base são maiores que o valor do serviço.';

type
  TCalculoBaseNFSe = class
  public
    class function Calcular(
      const ANota: TNFSe): TResultadoBaseNFSe; static;
  end;

implementation

function ValorEhNegativo(const AValor: TRTCDecimal): Boolean;
begin
  Result := (Length(AValor.Valor) > 0) and (AValor.Valor[1] = '-');
end;

procedure ValidarValorPositivo(const AValor: TRTCDecimal;
  const AMensagem: string);
begin
  if ValorEhNegativo(AValor) or AValor.IsZero then
    raise ENFSeCampoInvalido.Create(COD_ERRO_BASE_NFSE, AMensagem);
end;

procedure ValidarValorNaoNegativo(const AValor: TRTCDecimal);
begin
  if ValorEhNegativo(AValor) then
    raise ENFSeCampoInvalido.Create(COD_ERRO_BASE_NFSE,
      MSG_VALOR_NEGATIVO_NFSE);
end;

procedure ValidarValoresExtintos(const ANota: TNFSe);
var
  LCampos: string;
begin
  LCampos := '';

  if (YearOf(ANota.DataFatoGerador) >= ANO_EXTINCAO_PIS_COFINS_NFSE) then
  begin
    if not ANota.COFINS.IsZero then
      LCampos := 'COFINS';
    if not ANota.PIS.IsZero then
    begin
      if LCampos <> '' then
        LCampos := LCampos + ', ';
      LCampos := LCampos + 'PIS';
    end;
    if LCampos <> '' then
      raise ENFSeCampoInvalido.Create(COD_ERRO_BASE_NFSE,
        Format(MSG_VALORES_EXTINCAO_NFSE,
          [ANO_EXTINCAO_PIS_COFINS_NFSE, LCampos]));
  end;

  if (YearOf(ANota.DataFatoGerador) >= ANO_EXTINCAO_ISS_NFSE) and
     (not ANota.ISS.IsZero) then
    raise ENFSeCampoInvalido.Create(COD_ERRO_BASE_NFSE,
      Format(MSG_VALORES_EXTINCAO_NFSE,
        [ANO_EXTINCAO_ISS_NFSE, 'ISS']));
end;

class function TCalculoBaseNFSe.Calcular(
  const ANota: TNFSe): TResultadoBaseNFSe;
var
  LBase: TRTCDecimal;
  LDeductions: TRTCDecimal;
begin
  if YearOf(ANota.DataFatoGerador) < ANO_INICIO_CBS_IBS_NFSE then
    raise ENFSeCampoInvalido.Create(COD_ERRO_BASE_NFSE,
      MSG_ANO_FATO_GENERADOR_NFSE);

  ValidarValorPositivo(ANota.ValorServico, MSG_VALOR_SERVICO_NFSE);
  ValidarValorNaoNegativo(ANota.DescontoIncondicional);
  ValidarValorNaoNegativo(ANota.VCalcReeRepRes);
  ValidarValorNaoNegativo(ANota.VCalcDedRedIBSCBS);
  ValidarValorNaoNegativo(ANota.ISS);
  ValidarValorNaoNegativo(ANota.PIS);
  ValidarValorNaoNegativo(ANota.COFINS);
  ValidarValoresExtintos(ANota);

  LDeductions := TRTCDecimalUtil.Zero;
  LDeductions := TRTCDecimalUtil.Somar(LDeductions,
    ANota.DescontoIncondicional);
  LDeductions := TRTCDecimalUtil.Somar(LDeductions,
    ANota.VCalcReeRepRes);
  LDeductions := TRTCDecimalUtil.Somar(LDeductions,
    ANota.VCalcDedRedIBSCBS);
  LDeductions := TRTCDecimalUtil.Somar(LDeductions, ANota.PIS);
  LDeductions := TRTCDecimalUtil.Somar(LDeductions, ANota.COFINS);
  LDeductions := TRTCDecimalUtil.Somar(LDeductions, ANota.ISS);

  LBase := TRTCDecimalUtil.Subtrair(ANota.ValorServico, LDeductions);

  if ValorEhNegativo(LBase) then
    raise ENFSeCampoInvalido.Create(COD_ERRO_BASE_NFSE,
      MSG_BASE_NEGATIVA_NFSE);

  Result.BaseCalculo := LBase;
end;

end.
