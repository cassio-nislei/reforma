unit uRTCIntegracaoNFSe;

{
  Adaptador independente do ERP para o layout nacional da NFS-e.

  O leiaute NFS-e possui grupos próprios. Este adapter nao reutiliza as
  arvores ACBr de NF-e/NFC-e e nao altera os arquivos da F7.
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
  uRTCBaseNFSe,
  uRTCContratos,
  uRTCDecimal;

type
  TRTCNFSeImposto = record
    Presente: Boolean;
    CST: string;
    CClassTrib: string;
    AliquotaNominal: TRTCDecimal;
    AliquotaEfetiva: TRTCDecimal;
    PercentualReducao: TRTCDecimal;
    BaseCalculo: TRTCDecimal;
    TributoCalculado: TRTCDecimal;
    TributoDevido: TRTCDecimal;
    TemDiferimento: Boolean;
    ValorDiferimento: TRTCDecimal;
    PercentualDiferimento: TRTCDecimal;
    TemTribRegular: Boolean;
    CSTRegular: string;
    CClassTribRegular: string;
    AliquotaEfetivaRegular: TRTCDecimal;
    TributoRegular: TRTCDecimal;
  end;

  TRTCNFSeValores = record
    VServPrest: TRTCDecimal;
    VDescCondIncond: TRTCDecimal;
    VDedRed: TRTCDecimal;
    VBaseCalculo: TRTCDecimal;
  end;

  TRTCNFSeValoresIBSCBS = record
    VBC: TRTCDecimal;
    VCalcReeRepRes: TRTCDecimal;
    PIBSUF: TRTCDecimal;
    PRedAliqUF: TRTCDecimal;
    PAliqEfetUF: TRTCDecimal;
    PIBSMun: TRTCDecimal;
    PRedAliqMun: TRTCDecimal;
    PAliqEfetMun: TRTCDecimal;
    PCBS: TRTCDecimal;
    PRedAliqCBS: TRTCDecimal;
    PAliqEfetCBS: TRTCDecimal;
    PRedutor: TRTCDecimal;
  end;

  TRTCNFSeTotais = record
    ValorLiquido: TRTCDecimal;
    VTotNF: TRTCDecimal;
    VIBSTot: TRTCDecimal;
    VIBSUF: TRTCDecimal;
    VIBSMun: TRTCDecimal;
    VCBS: TRTCDecimal;
  end;

  { Totalizadores da tributacao regular used no grupo gTribRegular. }
  TRTCNFSeTotaisRegular = record
    Tem: Boolean;
    PAliqEfeRegIBSUF: TRTCDecimal;
    VTribRegIBSUF: TRTCDecimal;
    PAliqEfeRegIBSMun: TRTCDecimal;
    VTribRegIBSMun: TRTCDecimal;
    PAliqEfeRegCBS: TRTCDecimal;
    VTribRegCBS: TRTCDecimal;
  end;

  { Credito presumido totalizado no grupo totCIBS. }
  TRTCNFSeCreditoPresumido = record
    TemIBS: Boolean;
    PCredPresIBS: TRTCDecimal;
    VCredPresIBS: TRTCDecimal;
    TemCBS: Boolean;
    PCredPresCBS: TRTCDecimal;
    VCredPresCBS: TRTCDecimal;
  end;

  { Composicao do IBS e da CBS em compra governamental. }
  TRTCNFSeCompraGovernamental = record
    Tem: Boolean;
    PIBSUF: TRTCDecimal;
    VIBSUF: TRTCDecimal;
    PIBSMun: TRTCDecimal;
    VIBSMun: TRTCDecimal;
    PCBS: TRTCDecimal;
    VCBS: TRTCDecimal;
  end;

  { Projection dos valores de monofasia. O XSD NFS-e 1.01 nao possui
    grupo serializavel especifico; os valores sao mantidos no layout. }
  TRTCNFSeMonofasia = record
    Tem: Boolean;
    VIBSMono: TRTCDecimal;
    VCBSMono: TRTCDecimal;
    VIBSMonoReten: TRTCDecimal;
    VCBSMonoReten: TRTCDecimal;
    VIBSMonoRet: TRTCDecimal;
    VCBSMonoRet: TRTCDecimal;
  end;

  { Regime do prestador no grupo DPS/infDPS/prest/regTrib. }
  TRTCNFSeRegimeTrib = record
    Tem: Boolean;
    OpSimpNac: string;
    RegApTribSN: string;
    RegEspTrib: string;
  end;

  { Projecao dos grupos da NFS-e nacional. }
  TRTCNFSeLayout = record
    Ano: Integer;
    CTribNac: string;
    CTribMun: string;
    XDescServ: string;
    CNBS: string;

    FinNFSe: string;
    IndFinal: string;
    CIndOp: string;
    TpOper: string;
    TpEnteGov: string;
    IndDest: string;
    CodLocalidadeIncid: string;
    XLocalidadeIncid: string;
    CST: string;
    CClassTrib: string;
    CCredPres: string;

    TemTribRegular: Boolean;
    CSTRegular: string;
    CClassTribRegular: string;
    TotaisRegular: TRTCNFSeTotaisRegular;
    CreditoPresumido: TRTCNFSeCreditoPresumido;
    CompraGovernamental: TRTCNFSeCompraGovernamental;
    Monofasia: TRTCNFSeMonofasia;
    RegimeApuracaoIBSCBS: TRTCRegimeApuracao;
    RegimeTrib: TRTCNFSeRegimeTrib;
    CBS: TRTCNFSeImposto;
    IBSUF: TRTCNFSeImposto;
    IBSMun: TRTCNFSeImposto;

    TemDiferimento: Boolean;
    TemDifUF: Boolean;
    TemDifMun: Boolean;
    TemDifCBS: Boolean;
    PDifUF: TRTCDecimal;
    PDifMun: TRTCDecimal;
    PDifCBS: TRTCDecimal;
    VDifUF: TRTCDecimal;
    VDifMun: TRTCDecimal;
    VDifCBS: TRTCDecimal;

    Valores: TRTCNFSeValores;
    ValoresIBSCBS: TRTCNFSeValoresIBSCBS;
    Totais: TRTCNFSeTotais;
  end;

  { Entrada minima para o mapping. Os indicadores de ambiente que nao
    pertencem ao nucleo tributario sao fornecidos pelo ERP. }
  TEntradaMapeamentoNFSe = record
    Nota: TNFSe;
    CTribMun: string;
    XDescServ: string;
    FinNFSe: string;
    IndFinal: string;
    TpOper: string;
    TpEnteGov: string;
    IndDest: string;
    CodLocalidadeIncid: string;
    XLocalidadeIncid: string;
    PercentualRedutor: TRTCDecimal;
    ValorLiquido: TRTCDecimal;
    CCredPres: string;
    CBS: TRTCNFSeImposto;
    IBSUF: TRTCNFSeImposto;
    IBSMun: TRTCNFSeImposto;
    TotaisRegular: TRTCNFSeTotaisRegular;
    CreditoPresumido: TRTCNFSeCreditoPresumido;
    CompraGovernamental: TRTCNFSeCompraGovernamental;
    RegimeTrib: TRTCNFSeRegimeTrib;
  end;

  { Contexto externo ao calculo, fornecido pelo ERP. }
  TContextoMapeamentoNFSe = record
    CTribMun: string;
    XDescServ: string;
    FinNFSe: string;
    IndFinal: string;
    TpOper: string;
    TpEnteGov: string;
    IndDest: string;
    CodLocalidadeIncid: string;
    XLocalidadeIncid: string;
    PercentualRedutor: TRTCDecimal;
    ValorLiquido: TRTCDecimal;
    CCredPres: string;
    CreditoPresumido: TRTCNFSeCreditoPresumido;
    CompraGovernamental: TRTCNFSeCompraGovernamental;
    RegimeTrib: TRTCNFSeRegimeTrib;
  end;

  TIntegradorNFSe = class
  public
    { Mapeia a base, os grupos e os totalizadores da NFS-e. }
    class function Mapear(
      const AEntrada: TEntradaMapeamentoNFSe): TRTCNFSeLayout; static;

    { Mapeia diretamente o resultado do nucleo RTC para a NFS-e. }
    class function MapearResultado(
      const ANota: TNFSe;
      const AResultado: TRTCResultadoNucleo;
      const AContexto: TContextoMapeamentoNFSe): TRTCNFSeLayout; static;
  end;

implementation

class function TIntegradorNFSe.Mapear(
  const AEntrada: TEntradaMapeamentoNFSe): TRTCNFSeLayout;
var
  LBase: TRTCDecimal;
  LVTotNF: TRTCDecimal;
  LVIBS: TRTCDecimal;
begin
  Result := Default(TRTCNFSeLayout);

  if AEntrada.Nota.CIndOp = '' then
    raise Exception.Create(
      'O indicador de operacao e obrigatorio para o mapping da NFS-e');

  LBase := TCalculoBaseNFSe.Calcular(AEntrada.Nota).BaseCalculo;

  Result.Ano := YearOf(AEntrada.Nota.DataFatoGerador);
  Result.CTribNac := AEntrada.Nota.CTribNac;
  Result.CTribMun := AEntrada.CTribMun;
  Result.XDescServ := AEntrada.XDescServ;
  Result.CNBS := AEntrada.Nota.NBS;
  Result.FinNFSe := AEntrada.FinNFSe;
  Result.IndFinal := AEntrada.IndFinal;
  Result.CIndOp := AEntrada.Nota.CIndOp;
  Result.TpOper := AEntrada.TpOper;
  Result.TpEnteGov := AEntrada.TpEnteGov;
  Result.IndDest := AEntrada.IndDest;
  Result.CodLocalidadeIncid := AEntrada.CodLocalidadeIncid;
  Result.XLocalidadeIncid := AEntrada.XLocalidadeIncid;
  Result.CST := AEntrada.Nota.CST;
  Result.CClassTrib := AEntrada.Nota.CClassTrib;
  Result.CCredPres := AEntrada.CCredPres;
  Result.CreditoPresumido := AEntrada.CreditoPresumido;
  Result.CompraGovernamental := AEntrada.CompraGovernamental;
  Result.RegimeTrib := AEntrada.RegimeTrib;

  Result.Valores.VServPrest := AEntrada.Nota.ValorServico;
  Result.Valores.VDescCondIncond := AEntrada.Nota.DescontoIncondicional;
  Result.Valores.VDedRed := AEntrada.Nota.VCalcDedRedIBSCBS;
  Result.Valores.VBaseCalculo := LBase;

  Result.ValoresIBSCBS.VBC := LBase;
  Result.ValoresIBSCBS.VCalcReeRepRes := AEntrada.Nota.VCalcReeRepRes;
  Result.ValoresIBSCBS.PRedutor := AEntrada.PercentualRedutor;

  if AEntrada.CBS.Presente then
  begin
    Result.CBS := AEntrada.CBS;
    Result.ValoresIBSCBS.PCBS := AEntrada.CBS.AliquotaNominal;
    Result.ValoresIBSCBS.PRedAliqCBS := AEntrada.CBS.PercentualReducao;
    Result.ValoresIBSCBS.PAliqEfetCBS := AEntrada.CBS.AliquotaEfetiva;
  end;
  if AEntrada.IBSUF.Presente then
  begin
    Result.IBSUF := AEntrada.IBSUF;
    Result.ValoresIBSCBS.PIBSUF := AEntrada.IBSUF.AliquotaNominal;
    Result.ValoresIBSCBS.PRedAliqUF := AEntrada.IBSUF.PercentualReducao;
    Result.ValoresIBSCBS.PAliqEfetUF := AEntrada.IBSUF.AliquotaEfetiva;
  end;
  if AEntrada.IBSMun.Presente then
  begin
    Result.IBSMun := AEntrada.IBSMun;
    Result.ValoresIBSCBS.PIBSMun := AEntrada.IBSMun.AliquotaNominal;
    Result.ValoresIBSCBS.PRedAliqMun := AEntrada.IBSMun.PercentualReducao;
    Result.ValoresIBSCBS.PAliqEfetMun := AEntrada.IBSMun.AliquotaEfetiva;
  end;

  if (AEntrada.CBS.Presente and AEntrada.CBS.TemDiferimento) or
     (AEntrada.IBSUF.Presente and AEntrada.IBSUF.TemDiferimento) or
     (AEntrada.IBSMun.Presente and AEntrada.IBSMun.TemDiferimento) then
    Result.TemDiferimento := True;
  Result.PDifUF := AEntrada.IBSUF.PercentualDiferimento;
  Result.PDifMun := AEntrada.IBSMun.PercentualDiferimento;
  Result.PDifCBS := AEntrada.CBS.PercentualDiferimento;
  Result.TemDifUF := AEntrada.IBSUF.TemDiferimento;
  Result.TemDifMun := AEntrada.IBSMun.TemDiferimento;
  Result.TemDifCBS := AEntrada.CBS.TemDiferimento;
  Result.VDifUF := AEntrada.IBSUF.ValorDiferimento;
  Result.VDifMun := AEntrada.IBSMun.ValorDiferimento;
  Result.VDifCBS := AEntrada.CBS.ValorDiferimento;

  if AEntrada.CBS.TemTribRegular then
  begin
    Result.TemTribRegular := True;
    Result.CSTRegular := AEntrada.CBS.CSTRegular;
    Result.CClassTribRegular := AEntrada.CBS.CClassTribRegular;
  end
  else if AEntrada.IBSUF.TemTribRegular then
  begin
    Result.TemTribRegular := True;
    Result.CSTRegular := AEntrada.IBSUF.CSTRegular;
    Result.CClassTribRegular := AEntrada.IBSUF.CClassTribRegular;
  end
  else if AEntrada.IBSMun.TemTribRegular then
  begin
    Result.TemTribRegular := True;
    Result.CSTRegular := AEntrada.IBSMun.CSTRegular;
    Result.CClassTribRegular := AEntrada.IBSMun.CClassTribRegular;
  end;

  Result.TotaisRegular := AEntrada.TotaisRegular;
  if not Result.TotaisRegular.Tem then
    Result.TotaisRegular.Tem := Result.TemTribRegular;

  Result.Totais.VIBSUF := AEntrada.IBSUF.TributoDevido;
  Result.Totais.VIBSMun := AEntrada.IBSMun.TributoDevido;
  Result.Totais.VCBS := AEntrada.CBS.TributoDevido;
  Result.Totais.ValorLiquido := AEntrada.ValorLiquido;
  LVIBS := TRTCDecimalUtil.Somar(Result.Totais.VIBSUF,
    Result.Totais.VIBSMun);
  Result.Totais.VIBSTot := LVIBS;

  { No layout nacional, 2026 usa o valor liquido; a partir de 2027,
    IBS e CBS por fora entram no total da nota. }
  if YearOf(AEntrada.Nota.DataFatoGerador) < 2027 then
    LVTotNF := AEntrada.ValorLiquido
  else
    LVTotNF := TRTCDecimalUtil.Somar(AEntrada.ValorLiquido,
      TRTCDecimalUtil.Somar(LVIBS, Result.Totais.VCBS));
  Result.Totais.VTotNF := LVTotNF;
end;

class function TIntegradorNFSe.MapearResultado(
  const ANota: TNFSe;
  const AResultado: TRTCResultadoNucleo;
  const AContexto: TContextoMapeamentoNFSe): TRTCNFSeLayout;
var
  LEntrada: TEntradaMapeamentoNFSe;
begin
  LEntrada := Default(TEntradaMapeamentoNFSe);
  LEntrada.Nota := ANota;
  LEntrada.CTribMun := AContexto.CTribMun;
  LEntrada.XDescServ := AContexto.XDescServ;
  LEntrada.FinNFSe := AContexto.FinNFSe;
  LEntrada.IndFinal := AContexto.IndFinal;
  LEntrada.TpOper := AContexto.TpOper;
  LEntrada.TpEnteGov := AContexto.TpEnteGov;
  LEntrada.IndDest := AContexto.IndDest;
  LEntrada.CodLocalidadeIncid := AContexto.CodLocalidadeIncid;
  LEntrada.XLocalidadeIncid := AContexto.XLocalidadeIncid;
  LEntrada.PercentualRedutor := AContexto.PercentualRedutor;
  LEntrada.ValorLiquido := AContexto.ValorLiquido;
  LEntrada.CCredPres := AContexto.CCredPres;
  LEntrada.CreditoPresumido := AContexto.CreditoPresumido;
  LEntrada.CompraGovernamental := AContexto.CompraGovernamental;
  LEntrada.RegimeTrib := AContexto.RegimeTrib;

  LEntrada.CBS.Presente := AResultado.CBS.Presente;
  LEntrada.CBS.CST := AResultado.CST;
  LEntrada.CBS.CClassTrib := AResultado.CClassTrib;
  LEntrada.CBS.AliquotaNominal := AResultado.CBS.AliquotaNominal;
  LEntrada.CBS.AliquotaEfetiva := AResultado.CBS.AliquotaEfetiva;
  LEntrada.CBS.PercentualReducao := AResultado.CBS.PercentualReducao;
  LEntrada.CBS.BaseCalculo := AResultado.CBS.BaseCalculo;
  LEntrada.CBS.TributoCalculado := AResultado.CBS.TributoCalculado;
  LEntrada.CBS.TributoDevido := AResultado.CBS.TributoDevido;
  LEntrada.CBS.TemDiferimento := AResultado.CBS.Diferimento.Presente;
  LEntrada.CBS.ValorDiferimento := AResultado.CBS.Diferimento.ValorDiferimento;
  LEntrada.CBS.PercentualDiferimento :=
    AResultado.CBS.Diferimento.PercentualDiferimento;
  LEntrada.CBS.TemTribRegular :=
    AResultado.CBS.TributacaoRegular.Presente;
  LEntrada.CBS.CSTRegular := AResultado.CBS.TributacaoRegular.CST;
  LEntrada.CBS.CClassTribRegular :=
    AResultado.CBS.TributacaoRegular.CClassTrib;
  LEntrada.CBS.AliquotaEfetivaRegular :=
    AResultado.CBS.TributacaoRegular.AliquotaEfetiva;
  LEntrada.CBS.TributoRegular :=
    AResultado.CBS.TributacaoRegular.TributoDevido;

  LEntrada.IBSUF.Presente := AResultado.IBSUF.Presente;
  LEntrada.IBSUF.CST := AResultado.CST;
  LEntrada.IBSUF.CClassTrib := AResultado.CClassTrib;
  LEntrada.IBSUF.AliquotaNominal := AResultado.IBSUF.AliquotaNominal;
  LEntrada.IBSUF.AliquotaEfetiva := AResultado.IBSUF.AliquotaEfetiva;
  LEntrada.IBSUF.PercentualReducao := AResultado.IBSUF.PercentualReducao;
  LEntrada.IBSUF.BaseCalculo := AResultado.IBSUF.BaseCalculo;
  LEntrada.IBSUF.TributoCalculado := AResultado.IBSUF.TributoCalculado;
  LEntrada.IBSUF.TributoDevido := AResultado.IBSUF.TributoDevido;
  LEntrada.IBSUF.TemDiferimento := AResultado.IBSUF.Diferimento.Presente;
  LEntrada.IBSUF.ValorDiferimento :=
    AResultado.IBSUF.Diferimento.ValorDiferimento;
  LEntrada.IBSUF.PercentualDiferimento :=
    AResultado.IBSUF.Diferimento.PercentualDiferimento;
  LEntrada.IBSUF.TemTribRegular :=
    AResultado.IBSUF.TributacaoRegular.Presente;
  LEntrada.IBSUF.CSTRegular := AResultado.IBSUF.TributacaoRegular.CST;
  LEntrada.IBSUF.CClassTribRegular :=
    AResultado.IBSUF.TributacaoRegular.CClassTrib;
  LEntrada.IBSUF.AliquotaEfetivaRegular :=
    AResultado.IBSUF.TributacaoRegular.AliquotaEfetiva;
  LEntrada.IBSUF.TributoRegular :=
    AResultado.IBSUF.TributacaoRegular.TributoDevido;

  LEntrada.IBSMun.Presente := AResultado.IBSMun.Presente;
  LEntrada.IBSMun.CST := AResultado.CST;
  LEntrada.IBSMun.CClassTrib := AResultado.CClassTrib;
  LEntrada.IBSMun.AliquotaNominal := AResultado.IBSMun.AliquotaNominal;
  LEntrada.IBSMun.AliquotaEfetiva := AResultado.IBSMun.AliquotaEfetiva;
  LEntrada.IBSMun.PercentualReducao := AResultado.IBSMun.PercentualReducao;
  LEntrada.IBSMun.BaseCalculo := AResultado.IBSMun.BaseCalculo;
  LEntrada.IBSMun.TributoCalculado := AResultado.IBSMun.TributoCalculado;
  LEntrada.IBSMun.TributoDevido := AResultado.IBSMun.TributoDevido;
  LEntrada.IBSMun.TemDiferimento := AResultado.IBSMun.Diferimento.Presente;
  LEntrada.IBSMun.ValorDiferimento :=
    AResultado.IBSMun.Diferimento.ValorDiferimento;
  LEntrada.IBSMun.PercentualDiferimento :=
    AResultado.IBSMun.Diferimento.PercentualDiferimento;
  LEntrada.IBSMun.TemTribRegular :=
    AResultado.IBSMun.TributacaoRegular.Presente;
  LEntrada.IBSMun.CSTRegular := AResultado.IBSMun.TributacaoRegular.CST;
  LEntrada.IBSMun.CClassTribRegular :=
    AResultado.IBSMun.TributacaoRegular.CClassTrib;
  LEntrada.IBSMun.AliquotaEfetivaRegular :=
    AResultado.IBSMun.TributacaoRegular.AliquotaEfetiva;
  LEntrada.IBSMun.TributoRegular :=
    AResultado.IBSMun.TributacaoRegular.TributoDevido;

  LEntrada.TotaisRegular.Tem :=
    AResultado.CBS.TributacaoRegular.Presente or
    AResultado.IBSUF.TributacaoRegular.Presente or
    AResultado.IBSMun.TributacaoRegular.Presente;
  LEntrada.TotaisRegular.PAliqEfeRegIBSUF :=
    AResultado.IBSUF.TributacaoRegular.AliquotaEfetiva;
  LEntrada.TotaisRegular.VTribRegIBSUF :=
    AResultado.IBSUF.TributacaoRegular.TributoDevido;
  LEntrada.TotaisRegular.PAliqEfeRegIBSMun :=
    AResultado.IBSMun.TributacaoRegular.AliquotaEfetiva;
  LEntrada.TotaisRegular.VTribRegIBSMun :=
    AResultado.IBSMun.TributacaoRegular.TributoDevido;
  LEntrada.TotaisRegular.PAliqEfeRegCBS :=
    AResultado.CBS.TributacaoRegular.AliquotaEfetiva;
  LEntrada.TotaisRegular.VTribRegCBS :=
    AResultado.CBS.TributacaoRegular.TributoDevido;

  LEntrada.CompraGovernamental.Tem :=
    AResultado.CompraGovernamental.Presente or
    AContexto.CompraGovernamental.Tem;
  if AResultado.CompraGovernamental.Presente then
  begin
    LEntrada.CompraGovernamental.VIBSUF :=
      AResultado.CompraGovernamental.ValorIBSUF;
    LEntrada.CompraGovernamental.VIBSMun :=
      AResultado.CompraGovernamental.ValorIBSMun;
    LEntrada.CompraGovernamental.VCBS :=
      AResultado.CompraGovernamental.ValorCBS;
  end;

  Result := Mapear(LEntrada);
  Result.RegimeApuracaoIBSCBS := AResultado.Regime;
  Result.Monofasia.Tem := AResultado.TemMonofasia;
  Result.Monofasia.VIBSMono :=
    AResultado.IBSUF.Monofasico.Valor;
  Result.Monofasia.VCBSMono :=
    AResultado.CBS.Monofasico.Valor;
  Result.Monofasia.VIBSMonoReten :=
    AResultado.IBSUF.MonofasicoRetencao.Valor;
  Result.Monofasia.VCBSMonoReten :=
    AResultado.CBS.MonofasicoRetencao.Valor;
  Result.Monofasia.VIBSMonoRet :=
    AResultado.IBSUF.MonofasicoRetido.Valor;
  Result.Monofasia.VCBSMonoRet :=
    AResultado.CBS.MonofasicoRetido.Valor;
  if Result.Monofasia.Tem then
    Result.CST := '04';
end;

end.
