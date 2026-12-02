unit uRTCContratos;

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCDecimal;

type
  { Estado semantico de um valor opcional. }
  TRTCEstadoValor = (
    evAusente = 0,
    evZero = 1,
    evAplicavel = 2,
    evNaoAplicavel = 3
  );

  { Regime de apuração IBS/CBS, conforme o Java. }
  TRTCRegimeApuracao = (
    raNaoInformado = 0,
    raSimplesIBSCBS = 1,
    raSimplesCBSComIBSRegular = 2,
    raAmbosRegulares = 3
  );

  { Grupo de compra governamental. }
  TRTCCompraGovernamental = record
    Presente: Boolean;
    TipoEnte: Integer;
    TipoOperacao: Integer;
  end;

  TRTCClassificacaoTributaria = record
    Id: Integer;
    SituacaoId: Integer;
    Codigo: string;
    CST: string;
    Descricao: string;
    TipoAliquota: string;
    GrupoReducao: Boolean;
    GrupoIbsCbs: Boolean;
    GrupoMonofasia: Boolean;
    GrupoRedutor: Boolean;
    GrupoDiferimento: Boolean;
    GrupoTransfCredito: Boolean;
    GrupoCredPresZFM: Boolean;
    GrupoAjusteCompetencia: Boolean;
    GrupoMonofasiaPadrao: Boolean;
    GrupoMonofasiaRetencao: Boolean;
    GrupoMonofasiaRetido: Boolean;
    GrupoMonofasiaDiferimento: Boolean;
    PercentualReducaoCBS: TRTCDecimal;
    PercentualReducaoIBSUF: TRTCDecimal;
    PercentualReducaoIBSMun: TRTCDecimal;
  end;

  TRTCTratamentoTributario = record
    Id: Integer;
    Descricao: string;
    ExpressaoAliquota: string;
    ExpressaoAliquotaEfetiva: string;
    ExpressaoBaseCalculo: string;
    ExpressaoTributoCalculado: string;
    ExpressaoTributoDevido: string;
    ExpressaoPercentualDiferimento: string;
    ExpressaoValorDiferimento: string;
    ExigeGrupoDesoneracao: Boolean;
    IncompativelComSuspensao: Boolean;
    PossuiPercentualReducao: Boolean;
    PossuiMonofasia: Boolean;
    ExclusaoBaseCalculo: Boolean;
    Ajuste: Boolean;
    PossuiRedutor: Boolean;
  end;

  TRTCAliquotaApplicavel = record
    Presente: Boolean;
    Estado: TRTCEstadoValor;
    EstadoValorReferencia: TRTCEstadoValor;
    EstadoValorPadrao: TRTCEstadoValor;
    Valor: TRTCDecimal;
    ValorReferencia: TRTCDecimal;
    ValorPadrao: TRTCDecimal;
    FormaAplicacao: string;
  end;

  TRTCAliquotasImpostoSeletivo = record
    Presente: Boolean;
    EstadoAdValorem: TRTCEstadoValor;
    EstadoAdRem: TRTCEstadoValor;
    AdValorem: TRTCDecimal;
    AdRem: TRTCDecimal;
    Unidade: string;
  end;

  TRTCRegraCalculo = record
    Classificacao: TRTCClassificacaoTributaria;
    Tratamento: TRTCTratamentoTributario;
    ReducaoCBS: TRTCDecimal;
    ReducaoIBSUF: TRTCDecimal;
    ReducaoIBSMun: TRTCDecimal;
    AliquotaPadrao: TRTCAliquotaApplicavel;
    AliquotaReferencia: TRTCDecimal;
    AliquotaUniformeSetorial: TRTCDecimal;
    AliquotaFixa: TRTCDecimal;
    RedutorCompraGovernamental: TRTCDecimal;
    AliquotasIS: TRTCAliquotasImpostoSeletivo;
  end;

  { Dados da operação, compartilhados por todos os itens. }
  TRTCContextoOperacao = record
    TpDoc: Integer;
    Regime: TRTCRegimeApuracao;
    CompraGovernamental: TRTCCompraGovernamental;
    DataFatoGerador: TDateTime;
    Municipio: Integer;
    UF: string;
    CFOP: string;
  end;

  { Dados fiscais e de cálculo de um item. }
  TRTCContextoItem = record
    NCM: string;
    NBS: string;
    CST: string;
    CClassTrib: string;
    Quantidade: TRTCDecimal;
    Unidade: string;
    ValorProduto: TRTCDecimal;
    ValorFrete: TRTCDecimal;
    ValorSeguro: TRTCDecimal;
    ValorOutro: TRTCDecimal;
    ValorII: TRTCDecimal;
    ValorDesconto: TRTCDecimal;
    EstadoValorBaseInformada: TRTCEstadoValor;
    EstadoValorImpostoSeletivoInformado: TRTCEstadoValor;
    EstadoBaseImpostoSeletivoInformada: TRTCEstadoValor;
    ValorBaseInformada: TRTCDecimal;
    ValorImpostoSeletivoInformado: TRTCDecimal;
    BaseImpostoSeletivoInformada: TRTCDecimal;
    CSTImpostoSeletivo: string;
    CClassTribImpostoSeletivo: string;
    AliquotaNominalCBSInformada: Boolean;
    AliquotaNominalIBSUFInformada: Boolean;
    AliquotaNominalIBSMunInformada: Boolean;
    AliquotaNominalISAdValoremInformada: Boolean;
    AliquotaNominalISAdRemInformada: Boolean;
    AliquotaNominalCBS: TRTCDecimal;
    AliquotaNominalIBSUF: TRTCDecimal;
    AliquotaNominalIBSMun: TRTCDecimal;
    AliquotaNominalISAdValorem: TRTCDecimal;
    AliquotaNominalISAdRem: TRTCDecimal;
    CSTRegimeRegular: string;
    CClassTribRegimeRegular: string;
  end;

  { Redução de alíquota. }
  TRTCReducaoAliquota = record
    Presente: Boolean;
    Estado: TRTCEstadoValor;
    PercentualReducao: TRTCDecimal;
    AliquotaEfetiva: TRTCDecimal;
  end;

  { Diferimento de tributo. }
  TRTCDiferimento = record
    Presente: Boolean;
    Estado: TRTCEstadoValor;
    PercentualDiferimento: TRTCDecimal;
    ValorDiferimento: TRTCDecimal;
  end;

  { Tributação regular/desoneração. }
  TRTCTributacaoRegular = record
    Presente: Boolean;
    Estado: TRTCEstadoValor;
    CST: string;
    CClassTrib: string;
    BaseCalculo: TRTCDecimal;
    AliquotaEfetiva: TRTCDecimal;
    TributoDevido: TRTCDecimal;
  end;

  { Etapa de monofasia. }
  TRTCEtapaMonofasia = record
    Presente: Boolean;
    Quantidade: TRTCDecimal;
    AliquotaAdRem: TRTCDecimal;
    Valor: TRTCDecimal;
  end;

  { Resultado do cálculo de um tributo CBS/IBS. }
  TRTCResultadoTributo = record
    Presente: Boolean;
    AliquotaNominal: TRTCDecimal;
    AliquotaEfetiva: TRTCDecimal;
    PercentualReducao: TRTCDecimal;
    BaseCalculo: TRTCDecimal;
    TributoCalculado: TRTCDecimal;
    TributoDevido: TRTCDecimal;
    Reducao: TRTCReducaoAliquota;
    Diferimento: TRTCDiferimento;
    TributacaoRegular: TRTCTributacaoRegular;
    Monofasico: TRTCEtapaMonofasia;
    MonofasicoRetencao: TRTCEtapaMonofasia;
    MonofasicoRetido: TRTCEtapaMonofasia;
    MonofasicoDiferimento: TRTCEtapaMonofasia;
  end;

  { Grupo de compra governamental calculado. }
  TRTCResultadoCompraGovernamental = record
    Presente: Boolean;
    Estado: TRTCEstadoValor;
    TipoEnte: Integer;
    TipoOperacao: Integer;
    PercentualRedutor: TRTCDecimal;
    ValorCBS: TRTCDecimal;
    ValorIBSUF: TRTCDecimal;
    ValorIBSMun: TRTCDecimal;
  end;

  { Resultado completo do novo núcleo, independente do ACBr. }
  TRTCResultadoNucleo = record
    Sucesso: Boolean;
    CodigoErro: string;
    MensagemErro: string;
    Avisos: string;
    CST: string;
    CClassTrib: string;
    Regime: TRTCRegimeApuracao;
    TpDoc: Integer;
    TemCBS: Boolean;
    TemIBSUF: Boolean;
    TemIBSMun: Boolean;
    TemMonofasia: Boolean;
    TemCompraGovernamental: Boolean;
    BaseCalculo: TRTCDecimal;
    Quantidade: TRTCDecimal;
    CBS: TRTCResultadoTributo;
    IBSUF: TRTCResultadoTributo;
    IBSMun: TRTCResultadoTributo;
    TemImpostoSeletivo: Boolean;
    CSTImpostoSeletivo: string;
    CClassTribImpostoSeletivo: string;
    BaseImpostoSeletivo: TRTCDecimal;
    QuantidadeImpostoSeletivo: TRTCDecimal;
    UnidadeImpostoSeletivo: string;
    AliquotaAdValoremIS: TRTCDecimal;
    AliquotaAdRemIS: TRTCDecimal;
    ValorImpostoSeletivo: TRTCDecimal;
    CompraGovernamental: TRTCResultadoCompraGovernamental;
    CClassTribCBS: string;
    CSTCBS: string;
    MemoriaCalculo: string;
  end;

  TRTCRegimeApuracaoUtil = class
  public
    class function Descricao(ARegime: TRTCRegimeApuracao): string; static;
  end;

implementation

class function TRTCRegimeApuracaoUtil.Descricao(ARegime: TRTCRegimeApuracao): string;
begin
  case ARegime of
    raSimplesIBSCBS:
      Result := 'IBS e CBS pelo Simples Nacional';
    raSimplesCBSComIBSRegular:
      Result := 'CBS pelo Simples Nacional e IBS pelo regime regular';
    raAmbosRegulares:
      Result := 'IBS e CBS pelo regime regular';
  else
    Result := 'Regime de apuração não informado';
  end;
end;

end.
