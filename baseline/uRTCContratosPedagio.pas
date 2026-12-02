unit uRTCContratosPedagio;

interface

uses
  uRTCDecimal;

const
  PED_DATA_INVALIDA = 'PED-001';
  PED_TRECHOS_VAZIOS = 'PED-002';
  PED_NUMERO_INVALIDO = 'PED-003';
  PED_NUMERO_DUPLICADO = 'PED-004';
  PED_MUNICIPIO_INVALIDO = 'PED-005';
  PED_UF_DIVERGENTE = 'PED-006';
  PED_EXTENSAO_INVALIDA = 'PED-007';
  PED_BASE_INVALIDA = 'PED-008';
  PED_CST_INVALIDA = 'PED-009';
  PED_CCLASSTRIB_INVALIDA = 'PED-010';
  PED_ALIQUOTA_NAO_ENCONTRADA = 'PED-011';
  PED_PARAMETRIZACAO_INVALIDA = 'PED-012';

type
  TRTCPedagioTributo = (
    pttCBS,
    pttIBSEstadual,
    pttIBSMunicipal
  );

  TRTCPedagioErro = record
    Codigo: string;
    Campo: string;
    Detalhe: string;
  end;

  TRTCPedagioErros = array of TRTCPedagioErro;

  TRTCPedagioTrechoEntrada = record
    Numero: Integer;
    Municipio: Int64;
    UF: string;
    Extensao: string;
  end;

  TRTCPedagioOperacaoEntrada = record
    DataHoraEmissao: string;
    CodigoMunicipioOrigem: Int64;
    UFMunicipioOrigem: string;
    CST: string;
    CClassTrib: string;
    BaseCalculo: string;
    Trechos: array of TRTCPedagioTrechoEntrada;
  end;

  { Municipio validado no repositorio. }
  TRTCPedagioMunicipio = record
    Codigo: Int64;
    CodigoUF: Integer;
    UF: string;
  end;

  { Aliquota percentual ja aplicavel, como 0,9 para CBS. }
  TRTCPedagioAliquota = record
    ValorReferencia: TRTCDecimal;
    ValorPadrao: TRTCDecimal;
    TemValorPadrao: Boolean;
    FormaAplicacao: string;
    ValorAplicavel: TRTCDecimal;
  end;

  TRTCPedagioTributoResultado = record
    Aliquota: TRTCDecimal;
    AliquotaEfetiva: TRTCDecimal;
    TributoCalculado: TRTCDecimal;
  end;

  TRTCPedagioTrechoResultado = record
    Numero: Integer;
    Municipio: Int64;
    UF: string;
    BaseCalculo: TRTCDecimal;
    ExtensaoTrecho: TRTCDecimal;
    CBS: TRTCPedagioTributoResultado;
    IBSEstadual: TRTCPedagioTributoResultado;
    IBSMunicipal: TRTCPedagioTributoResultado;
  end;

  TRTCPedagioTrechosResultado = array of TRTCPedagioTrechoResultado;

  TRTCPedagioTotalTributo = record
    BaseCalculo: TRTCDecimal;
    ValorApurado: TRTCDecimal;
    ValorDevido: TRTCDecimal;
    ValorTributo: TRTCDecimal;
  end;

  TRTCPedagioTotal = record
    CBSTotal: TRTCPedagioTotalTributo;
    IBSEstadualTotal: TRTCPedagioTotalTributo;
    IBSMunicipalTotal: TRTCPedagioTotalTributo;
  end;

  TRTCPedagioResultado = record
    Sucesso: Boolean;
    AvisoDadosSimulados: string;
    DataHoraEmissao: string;
    MunicipioOrigem: Int64;
    UFMunicipioOrigem: string;
    CST: string;
    CClassTrib: string;
    BaseCalculo: TRTCDecimal;
    ExtensaoTotal: TRTCDecimal;
    Trechos: TRTCPedagioTrechosResultado;
    Total: TRTCPedagioTotal;
    Erros: TRTCPedagioErros;
  end;

implementation

end.
