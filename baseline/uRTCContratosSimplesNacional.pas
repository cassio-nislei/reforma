unit uRTCContratosSimplesNacional;

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCDecimal;

const
  VSN_BASE_AUSENTE = 'VSN-001';
  VSN_BASE_INVALIDA = 'VSN-002';
  VSN_IS_INVALIDO = 'VSN-003';
  VSN_ALIQUOTA_CBS_AUSENTE = 'VSN-004';
  VSN_ALIQUOTA_CBS_INVALIDA = 'VSN-005';
  VSN_ALIQUOTA_IBS_AUSENTE = 'VSN-006';
  VSN_ALIQUOTA_IBS_INVALIDA = 'VSN-007';
  VSN_NUMERO_AUSENTE = 'VSN-010';
  VSN_ITENS_VAZIOS = 'VSN-011';
  VSN_DATA_INVALIDA = 'VSN-012';
  VSN_DADO_GLOBAL_AUSENTE = 'VSN-013';
  VSN_TPDOC_AUSENTE = 'VSN-014';
  VSN_TPDOC_NAO_SUPORTADO = 'VSN-015';
  VSN_CRT_INVALIDO = 'VSN-016';
  VSN_TPREGIMEIBSCBS_INVALIDO = 'VSN-017';
  VSN_TPREGIMEIBSCBS_INCOMPATIVEL = 'VSN-018';
  VSN_OPERACAO_FORA_ESCOPO = 'VSN-019';
  VSN_CCLASSTRIB_AUSENTE = 'VSN-020';
  VSN_CCLASSTRIB_DESCONHECIDO = 'VSN-021';
  VSN_CCLASSTRIB_INCOMPATIVEL_TPDOC = 'VSN-022';
  VSN_CATIVSN_INCOMPATIVEL_CCLASSTRIB = 'VSN-023';
  VSN_TPENTEGOV_INVALIDO = 'VSN-024';
  VSN_COMPRA_GOV_SEM_VIGENCIA = 'VSN-025';
  VSN_PARAMETRIZACAO_INDISPONIVEL = 'VSN-026';
  VSN_CCLASSTRIB_NAO_IMPLEMENTADO = 'VSN-027';
  VSN_FALHA_TECNICA = 'VSN-999';

type
  TRTCSimplesEstadoItem = (
    seiCalculado,
    seiNaoCalculado,
    seiNaoImplementado,
    seiInconsistenciaEntrada,
    seiFalhaTecnica
  );

  TRTCSimplesDestinoValor = (
    sdvDevido,
    sdvPendenteSuspenso,
    sdvZero
  );

  TRTCSimplesRegimeCalculo = (
    srcCrt1,
    srcCrt2,
    srcCrt3TpRegime2
  );

  TRTCSimplesErro = record
    Codigo: string;
    Campo: string;
    Detalhe: string;
  end;

  TRTCSimplesErros = array of TRTCSimplesErro;

  TRTCSimplesItemEntrada = record
    Numero: Integer;
    NumeroInformado: Boolean;
    CAtivSN: string;
    CClassTrib: string;
    BaseCalculo: string;
    ValorImpostoSeletivo: string;
    PIBSSN: string;
    PCBSSN: string;
  end;

  TRTCSimplesOperacaoEntrada = record
    Id: string;
    Versao: string;
    Data: string;
    TpDoc: string;
    CRT: string;
    TpRegimeIBSCBS: string;
    TpEnteGov: string;
    Itens: array of TRTCSimplesItemEntrada;
  end;

  { Efeito do tpRBSN, parametrizado por vigencia. }
  TRTCSimplesTipoReceita = record
    Codigo: Integer;
    Descricao: string;
    CompoeReceita: Boolean;
    ISCompoeReceita: Boolean;
    FatorReceita: TRTCDecimal;
    PendenteSuspenso: Boolean;
    ExigeAliquota: Boolean;
    VedadoNaoTributavel: Boolean;
  end;

  { Matriz CRT x tpRegimeIBSCBS, parametrizada por vigencia. }
  TRTCSimplesRegime = record
    CRT: Integer;
    TpRegimeIBSCBS: Integer;
    Descricao: string;
    GeraIBS: Boolean;
    DestinoDevido: TRTCSimplesDestinoValor;
    DestinoPendenteSuspenso: TRTCSimplesDestinoValor;
  end;

  TRTCSimplesAtividade = record
    Id: Integer;
    CAtivSN: string;
    NaoTributavel: Boolean;
  end;

  { Contexto global ja validado e resolvido. }
  TRTCSimplesContexto = record
    Data: TDateTime;
    TpDoc: Integer;
    Regime: TRTCSimplesRegime;
    TpEnteGov: Integer;
    FatorCompraGov: TRTCDecimal;
    TemFatorCompraGov: Boolean;
  end;

  { Insumo puro do calculo de um item. }
  TRTCSimplesInsumoCalculo = record
    Regime: TRTCSimplesRegime;
    TipoReceita: TRTCSimplesTipoReceita;
    AtividadeValida: Boolean;
    BaseCalculo: TRTCDecimal;
    ValorImpostoSeletivo: TRTCDecimal;
    TemPIBS: Boolean;
    PIBS: TRTCDecimal;
    TemPCBS: Boolean;
    PCBS: TRTCDecimal;
    TpEnteGov: Integer;
    TemFatorCompraGov: Boolean;
    FatorCompraGov: TRTCDecimal;
  end;

  TRTCSimplesImpostoSeletivo = record
    Valor: TRTCDecimal;
  end;

  { Tributos de um item. Os flags preservam a supressao de tags do Java. }
  TRTCSimplesTributos = record
    TemRBSNItem: Boolean;
    VRBSNItem: TRTCDecimal;
    TpRBSN: Integer;
    TpRBSNDescricao: string;
    TemBase: Boolean;
    BaseCalculo: TRTCDecimal;
    { Indica a presenca do campo pIBSSN na saida. }
    TemPIBS: Boolean;
    PIBS: TRTCDecimal;
    { Os valores vIBS sempre existem quando o regime gera IBS, mesmo sem pIBSSN. }
    TemVIBS: Boolean;
    VIBS: TRTCDecimal;
    TemVIBSPendSusp: Boolean;
    VIBSPendSusp: TRTCDecimal;
    { Indica a presenca do campo pCBSSN na saida. }
    TemPCBS: Boolean;
    PCBS: TRTCDecimal;
    { O valor vCBS sempre existe para um item calculado. }
    TemVCBS: Boolean;
    VCBS: TRTCDecimal;
    TemVCBSPendSusp: Boolean;
    VCBSPendSusp: TRTCDecimal;
    TemIS: Boolean;
    ImpostoSeletivo: TRTCSimplesImpostoSeletivo;
    TemTotalItem: Boolean;
    TotalItem: TRTCDecimal;
  end;

  TRTCSimplesObjeto = record
    Numero: Integer;
    Estado: TRTCSimplesEstadoItem;
    TemTributos: Boolean;
    Tributos: TRTCSimplesTributos;
    Erros: TRTCSimplesErros;
  end;

  TRTCSimplesObjetos = array of TRTCSimplesObjeto;

  TRTCSimplesTotal = record
    TemRBSNTotal: Boolean;
    VRBSNTotal: TRTCDecimal;
    TemBase: Boolean;
    BaseCalculo: TRTCDecimal;
    TemVIBS: Boolean;
    VIBS: TRTCDecimal;
    TemVIBSPendSusp: Boolean;
    VIBSPendSusp: TRTCDecimal;
    TemVCBS: Boolean;
    VCBS: TRTCDecimal;
    TemVCBSPendSusp: Boolean;
    VCBSPendSusp: TRTCDecimal;
    TemTotalIS: Boolean;
    TotalIS: TRTCDecimal;
    TemTotalTributos: Boolean;
    TotalTributos: TRTCDecimal;
  end;

  TRTCSimplesResultado = record
    Sucesso: Boolean;
    ErrosGlobais: TRTCSimplesErros;
    Objetos: TRTCSimplesObjetos;
    TemTotal: Boolean;
    Total: TRTCSimplesTotal;
  end;

  TRTCSimplesOperacaoResposta = record
    Data: string;
    TpDoc: string;
    CRT: string;
    TpRegimeIBSCBS: string;
    TpEnteGov: string;
  end;

  TRTCSimplesObservabilidade = record
    Operacao: TRTCSimplesOperacaoResposta;
    Objetos: TRTCSimplesObjetos;
    TemTotal: Boolean;
    Total: TRTCSimplesTotal;
  end;

implementation

end.
