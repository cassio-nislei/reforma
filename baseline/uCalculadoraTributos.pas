unit uCalculadoraTributos;

{
  Componente Delphi para Cálculo de Tributos da Reforma Tributária (CBS, IBS, IS)

  Baseado na arquitetura Java do projeto CalculadoraReformaTributaria

  Estrutura:
  - TCalculadoraTributo (classe base abstrata)
    - TCalculoCbsIbs (CBS + IBS-UF + IBS-MUN)
    - TCalculoImpostoSeletivo (IS)
  - TCalculadoraTributosService (orquestrador principal)

  Autor: Gerado automaticamente
  Data: 2025-01-17
  Versão: 1.0
}

interface

uses
  System.SysUtils,
  System.Classes,
  Data.DB,
{$IF CompilerVersion >= 24}
  System.Generics.Collections,
{$ELSE}
  Generics.Collections,
{$ENDIF}

  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Param,
  FireDAC.Stan.Error,
  FireDAC.Stan.Def,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,

  FireDAC.DatS,
  FireDAC.DApt.Intf,
  FireDAC.DApt,

  FireDAC.Comp.Client,
  FireDAC.Comp.DataSet,
  FireDAC.Comp.UI,

  FireDAC.Phys.Intf,
  FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef,

  FireDAC.UI.Intf,
  FireDAC.VCLUI.Wait,

  uRTCVersaoBase,
  uRTCDecimal,
  uHelperReformaTributaria,
  uRTCCSTResolver,
  uRTCSimplesNacionalAdapter,
  uRTCCalculoIS,
  uRTCValidacoes,
  uRTCAvaliadorExpressao,
  System.DateUtils;


type
  { ==========================================
    Exceptions - equivalentes Java
    ========================================== }

  { Lançada quando tipo de alíquota não é reconhecido }
  ETipoAliquotaDesconhecido = class(Exception)
  private
    FTipoAliquota: string;
    FCClassTrib: string;
    FCST: string;
  public
    constructor Create(const ATipoAliquota, ACClassTrib, ACST: string);
    property TipoAliquota: string read FTipoAliquota;
    property CClassTrib: string read FCClassTrib;
    property CST: string read FCST;
  end;

  { Lançada quando alíquota não é encontrada no banco }
  EAliquotaNaoEncontrada = class(Exception)
  private
    FTributo: string;
    FData: string;
    FCodigoClassificacao: string;
  public
    constructor Create(const ATributo, AData: string; ACodigoClassificacao: string = '');
    property Tributo: string read FTributo;
    property Data: string read FData;
    property CodigoClassificacao: string read FCodigoClassificacao;
  end;

  { Lançada quando implementação está faltando }
  EFaltaImplementacao = class(Exception)
  private
    FCodigoClassificacao: string;
  public
    constructor Create(const ACodigoClassificacao: string);
    property CodigoClassificacao: string read FCodigoClassificacao;
  end;

  { Lançada para erros genéricos de validação }
  EErroGenericoValidacao = class(Exception);

  { ==========================================
    Tipo de Alíquota - equivalente ao enum Java
    ========================================== }
  TTipoAliquota = (
    taPadrao,                    // Padrão
    taUniformeNacional,          // Uniforme Nacional (referência)
    taUniformeSetorial,          // Uniforme Setorial
    taFixa,                      // Fixa
    taSemAliquota,               // Sem alíquota
    taCombinada                  // Alíquotas Combinadas (Ad Valorem e Ad Rem)
  );

  { Helper para converter string do banco para TTipoAliquota }
  TTipoAliquotaHelper = record helper for TTipoAliquota
    class function FromString(const AValue: string): TTipoAliquota; static;
    function ToString: string;
  end;


type
  { ==========================================
    DTOs (Data Transfer Objects)
    ========================================== }

  { Entrada de operação - equivalente a OperacaoInput do Java }
  TOperacaoInput = record
  NCM: string;              // Classificação fiscal (8 caracteres)
  Estado: string;           // UF (2 caracteres)
  Municipio: Integer;       // Código do município
  anoFatoGerador: Integer;  // Ano do Fato Gerador (contexto Java)
  tipoDocumento: string;    // Tipo de documento fiscal (contexto Java)
  regimeTributario: string; // Regime tributário (Ex: 'CBS_IBS_IS', 'SIMPLES', 'MEI')
  cnae: string;             // Classificação Nacional de Atividade Econômica
  faturamento: TRTCDecimal;    // Faturamento acumulado (para regras de Simples/MEI)
  vProd: TRTCDecimal;          // Valor dos produtos/serviços
  vFrete: TRTCDecimal;         // Valor do frete
  vSeg: TRTCDecimal;           // Valor do seguro
  vOutro: TRTCDecimal;         // Outras despesas acessórias
  vII: TRTCDecimal;            // Imposto de importação
  vIS: TRTCDecimal;            // Imposto Seletivo
  vDesc: TRTCDecimal;          // Desconto incondicional
  vPIS: TRTCDecimal;           // PIS (vigente 2026)
  vCOFINS: TRTCDecimal;       // COFINS (vigente 2026)
  vICMS: TRTCDecimal;          // ICMS (vigente 2026-2032)
  vICMSUFDest: TRTCDecimal;    // ICMS UF Destino (vigente 2026-2032)
  vFCP: TRTCDecimal;           // FCP (vigente 2026-2032)
  vFCPUFDest: TRTCDecimal;     // FCP UF Destino (vigente 2026-2032)
  vICMSMono: TRTCDecimal;      // ICMS Monofásico (vigente 2026-2032)
  vISSQN: TRTCDecimal;         // ISSQN (vigente 2026-2032, apenas serviço)
  CST: string;              // Código de Situação Tributária (3 caracteres) - OPCIONAL: se vazio, auto-resolve via NCM+CRT
  CClassTrib: string;       // Classe de tributação - OPCIONAL: se vazio, auto-resolve via NCM+CRT
  Quantidade: TRTCDecimal;     // Quantidade (opcional)
  DataOperacao: TDateTime;  // Data da operação
  PercentualReducao: TRTCDecimal;  // Percentual de redução (CST 011)
  PercentualDiferimento: TRTCDecimal; // Percentual de diferimento (CST 510)
  NBS: string;              // NBS (opcional)
  Tipo: string;             // Tipo (opcional)
  Unidade: string;          // Unidade (opcional)

  { === NOVOS CAMPOS PARA CRT/SIMPLES NACIONAL === }
  CRT: Integer;                    // Código de Regime Tributário: 1=Simples Nacional, 2=Simples Excesso, 3=Regime Normal
  TpSimples: Integer;              // Tipo de Simples: 1=ME, 2=EPP, 3=MEI (obrigatório quando CRT=1 ou 2)
  TipoOperacao: Integer;           // Tipo de operação: 0=VendaComum, 1=Devolucao, 2=RemessaProcessamento, 3=RetencaoTributo, 4=Exportacao, 5=FornecimentoExportacao, 6=RegimeEspecial

  { Alíquotas nominais informadas no item - paridade com Java ItemOperacaoInput.AliquotasNominais }
  AliquotaNominalCBS: TRTCDecimal;        // Alíquota CBS informada (em %, ex: 8.40)
  AliquotaNominalIBSUF: TRTCDecimal;      // Alíquota IBS-UF informada (em %)
  AliquotaNominalIBSMun: TRTCDecimal;     // Alíquota IBS-Mun informada (em %)
  AliquotaNominalISAdValorem: TRTCDecimal; // Alíquota IS Ad Valorem informada (em %)
  AliquotaNominalISAdRem: TRTCDecimal;     // Alíquota IS Ad Rem informada
end;

  { Saída de CBS/IBS - equivalente a CbsIbsOutput do Java }
  { Retorna todos os 21 campos do Firebird }
  TCbsIbsOutput = record
    // Aliquotas
    AliquotaCBS: TRTCDecimal;           // V_ALIQ_CBS numeric(9,4)
    AliquotaIBSUF: TRTCDecimal;         // V_ALIQ_IBS_UF numeric(9,4)
    AliquotaIBSMun: TRTCDecimal;        // V_ALIQ_IBS_MUN numeric(9,4)

    // Valores de impostos
    ValorCBS: TRTCDecimal;              // V_VALOR_CBS numeric(15,2)
    ValorIBSUF: TRTCDecimal;            // V_VALOR_IBS_UF numeric(15,2)
    ValorIBSMun: TRTCDecimal;           // V_VALOR_IBS_MUN numeric(15,2)

    // Valores de origem/destino
    ValorOrigem: TRTCDecimal;           // V_VALOR_ORIGEM numeric(15,2)
    ValorDestino: TRTCDecimal;          // V_VALOR_DESTINO numeric(15,2)
    TotalTributos: TRTCDecimal;         // V_TOTAL_TRIB numeric(15,2)

    // Fatores de origem/destino
    FatorOrigem: TRTCDecimal;           // V_FATOR_ORIGEM numeric(5,2)
    FatorDestino: TRTCDecimal;          // V_FATOR_DESTINO numeric(5,2)

    // Diferenciais CBS
    VDifCBS: TRTCDecimal;               // V_VDIF_CBS numeric(15,2)
    VDevTribCBS: TRTCDecimal;           // V_VDEVTRIB_CBS numeric(15,2)

    // Diferenciais IBS-UF
    VDifIBSUF: TRTCDecimal;             // V_VDIF_IBSUF numeric(15,2)
    VDevTribIBSUF: TRTCDecimal;         // V_VDEVTRIB_IBSUF numeric(15,2)

    // Diferenciais IBS-MUN
    VDifIBSMun: TRTCDecimal;            // V_VDIF_IBSMUN numeric(15,2)
    VDevTribIBSMun: TRTCDecimal;        // V_VDEVTRIB_IBSMUN numeric(15,2)

    // Créditos Presumidos
    VCredPresIBS: TRTCDecimal;          // V_VCREDPRES_IBS numeric(15,2)
    VCredPresCBS: TRTCDecimal;          // V_VCREDPRES_CBS numeric(15,2)

    // Créditos Presumidos Condicionados com Suspensão
    VCredPresCondSusIBS: TRTCDecimal;   // V_VCREDPRESCONDSUS_IBS numeric(15,2)
    VCredPresCondSusCBS: TRTCDecimal;   // V_VCREDPRESCONDSUS_CBS numeric(15,2)

    // Campos adicionais (não do Firebird, mas úteis)
    BaseCalculo: TRTCDecimal;
    Regime: string;
    TributoDeferido: TRTCDecimal;

    // Campos para rastrear origem das alíquotas
    OrigemCBS: string;              // 'BANCO' ou 'PADRÃO'
    OrigemIBSUF: string;            // 'BANCO' ou 'PADRÃO'
    OrigemIBSMun: string;           // 'BANCO' ou 'PADRÃO'

    { W3.2 - Prevalência de alíquotas nominais informadas sobre busca no banco }
    AliquotaCBSInformadaAplicada: Boolean;     // True se alíquota nominal informada prevaleceu
    AliquotaIBSUFInformadaAplicada: Boolean;   // True se alíquota nominal informada prevaleceu
    AliquotaIBSMunInformadaAplicada: Boolean;  // True se alíquota nominal informada prevaleceu
  end;

  { Saída de IS - equivalente a ImpostoSeletivo do Java }
  TImpostoSeletivoOutput = record
    AliquotaIS: TRTCDecimal;
    AliquotaEfetiva: TRTCDecimal;
    ValorIS: TRTCDecimal;
    BaseIS: TRTCDecimal;
    RegimeIS: string;
    TemIS: Boolean;
    Aviso: string;
    Validacoes: TValidacoesReforma;
    TemValidacao: Boolean;
  end;

  { Saída completa - todos os tributos }
  TTributosCompletos = record
    CBS: TCbsIbsOutput;
    ISS: TImpostoSeletivoOutput;
    TotalTributos: TRTCDecimal;
    RegimeTributacao: string;
    PossuiIS: string;  // 'S' ou 'N'
  end;

  { ==========================================
    Classe Base Abstrata
    ========================================== }

  TCalculadoraTributo = class abstract(TObject)
  protected
    FConexao: TFDConnection;
    FOperacao: TOperacaoInput;
    procedure SetConexao(AConexao: TFDConnection);
  public
    constructor Create;
    destructor Destroy; override;
    procedure SetParametros(AOperacao: TOperacaoInput);
    function GetDataConsulta: TDateTime;
    function BuscaAliquotaSQL(ATributoID: Integer; AData: TDateTime): Double; virtual;
    function BuscaAliquotaPadrao(ANCMCode: string; AEstado: string; AMunicipio: Integer; AData: TDateTime): Double; virtual;
  end;

  { ==========================================
    Classe para Cálculo de CBS e IBS
    ========================================== }

  TCalculoCbsIbs = class(TCalculadoraTributo)
  private
    procedure CalcularAliquotaCBS(out AAliquota: TRTCDecimal; out AInformadaAplicada: Boolean);
    procedure CalcularAliquotaIBSUF(out AAliquota: TRTCDecimal; out AInformadaAplicada: Boolean);
    procedure CalcularAliquotaIBSMun(out AAliquota: TRTCDecimal; out AInformadaAplicada: Boolean);
    procedure CalcularValores(AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal; out AOutput: TCbsIbsOutput);

    { Novos métodos para tipos de alíquota - paridade com Java CalculoCbsIbsService }
    function BuscarTipoAliquotaClassificacao(const ACodigoClassificacao: string;
      const AData: TDateTime): TTipoAliquota;
    function BuscarAliquotaReferencia(const ATributoID: Integer; const AData: TDateTime): TRTCDecimal;
    function BuscarAliquotaPadraoPorTributo(const ATributoID: Integer; const AData: TDateTime): TRTCDecimal;
    function BuscarAliquotaUniformeSetorial(const ANBS: string; const ATributoID: Integer; const AClassificacaoID: string; const AData: TDateTime): TRTCDecimal;
    function BuscarAliquotaFixa(const ATributoID: Integer; const AClassificacaoID: string; const AData: TDateTime): TRTCDecimal;
    function ObterAliquotaNominal(const ATributo: string): TRTCDecimal;
    function ExpressaoUsaAliquota(const AExpressao: string): Boolean;
    function AvaliarExpressaoAliquota(const AExpressao: string;
      const AAliquota: TRTCDecimal): TRTCDecimal;
    function BuscarTratamentoTributario(const ACClassTrib: string;
      const AData: TDateTime): string; { retorna expressaoAliquota }
    function BuscarClassificacaoTributaria(const AIdClassificacao: string): string; { retorna tipoAliquota }
  public
    function Calcular: TCbsIbsOutput;
  end;

  { ==========================================
    Classe para Cálculo de Imposto Seletivo
    ========================================== }

  TCalculoImpostoSeletivo = class(TCalculadoraTributo)
  private
    function CalcularNucleoIS: TResultadoIS;
    procedure VerificarAplicabilidadeIS(out ATemIS: Boolean);
    procedure BuscaAliquotaIS(out AAliquota: TRTCDecimal);
    procedure AplicarReducao(var AAliquota: TRTCDecimal; var AAliquotaEfetiva: TRTCDecimal);
  public
    function Calcular: TImpostoSeletivoOutput;
  end;

  { ==========================================
    Serviço Principal (Orquestrador)
    ========================================== }

  TCalculadoraTributosService = class(TObject)
  private
    FConexao: TFDConnection;
    FCalculadoraCBS: TCalculoCbsIbs;
    FCalculadoraIS: TCalculoImpostoSeletivo;
    FCSTResolver: TCRTCSTResolver;  { Novo: Resolver automático de CST/cClassTrib }
    procedure ConfigurarConexaoSQLite(ACaminhoDBSQLite: string);
    { Novos métodos internos para API simplificada }
    function ResolverCSTeClassTribSeNecessario(var AOperacao: TOperacaoInput): Boolean;
    procedure ValidarOperacaoCBSIBS(const AOperacao: TOperacaoInput);
    function CalcularTributosSimplificadoInterno(const AOperacao: TOperacaoInput): TTributosCompletos;
    function ObterDescricaoTpSimples(ATpSimples: Integer): string;
  public
    constructor Create(ACaminhoDBSQLite: string = '');
    destructor Destroy; override;
    function CalcularTributos(AOperacao: TOperacaoInput): TTributosCompletos;
    { === NOVA API SIMPLIFICADA === }
    { Recebe apenas NCM, Valor, CRT, TpSimples (se Simples), UF, Município, Data }
    function CalcularTributosSimplificado(
      const ANCM: string;
      const AValor: TRTCDecimal;
      const ACRT: Integer;           { 1=Simples Nacional, 2=Simples Excesso, 3=Regime Normal }
      const ATpSimples: Integer;     { 1=ME, 2=EPP, 3=MEI (obrigatório se CRT=1 ou 2) }
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      const ATipoOperacao: Integer;  { 0=VendaComum, 1=Devolucao, etc. }
      const AAliquotaNominalCBS: TRTCDecimal;
      const AAliquotaNominalIBSUF: TRTCDecimal;
      const AAliquotaNominalIBSMun: TRTCDecimal;
      const AAliquotaNominalISAdValorem: TRTCDecimal;
      const AAliquotaNominalISAdRem: TRTCDecimal
    ): TTributosCompletos; overload;

    function CalcularTributosSimplificado(
      const ANCM: string;
      const AValor: TRTCDecimal;
      const ACRT: Integer;
      const ATpSimples: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime
    ): TTributosCompletos; overload;

    function CalcularTributosSimplificado(
      const ANCM: string;
      const AValor: TRTCDecimal;
      const ACRT: Integer;
      const ATpSimples: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      const ATipoOperacao: Integer
    ): TTributosCompletos; overload;

    function CalcularTributosSimplificado(
      const ANCM: string;
      const AValor: TRTCDecimal;
      const ACRT: Integer;
      const ATpSimples: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      const ATipoOperacao: Integer;
      const AAliquotaNominalCBS: TRTCDecimal
    ): TTributosCompletos; overload;

    function CalcularTributosSimplificado(
      const ANCM: string;
      const AValor: TRTCDecimal;
      const ACRT: Integer;
      const ATpSimples: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      const ATipoOperacao: Integer;
      const AAliquotaNominalCBS: TRTCDecimal;
      const AAliquotaNominalIBSUF: TRTCDecimal
    ): TTributosCompletos; overload;

    function CalcularTributosSimplificado(
      const ANCM: string;
      const AValor: TRTCDecimal;
      const ACRT: Integer;
      const ATpSimples: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      const ATipoOperacao: Integer;
      const AAliquotaNominalCBS: TRTCDecimal;
      const AAliquotaNominalIBSUF: TRTCDecimal;
      const AAliquotaNominalIBSMun: TRTCDecimal
    ): TTributosCompletos; overload;

    function CalcularTributosSimplificado(
      const ANCM: string;
      const AValor: TRTCDecimal;
      const ACRT: Integer;
      const ATpSimples: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      const ATipoOperacao: Integer;
      const AAliquotaNominalCBS: TRTCDecimal;
      const AAliquotaNominalIBSUF: TRTCDecimal;
      const AAliquotaNominalIBSMun: TRTCDecimal;
      const AAliquotaNominalISAdValorem: TRTCDecimal
    ): TTributosCompletos; overload;

    function CalcularTributosParaItem(
      ANCM: string;
      AEstado: string;
      AMunicipio: Integer;
      AValor: TRTCDecimal;
      ACST: string;
      ACClassTrib: string;
      AData: TDateTime;
      AFrete: TRTCDecimal;
      ASeguro: TRTCDecimal;
      AOutros: TRTCDecimal;
      ADesconto: TRTCDecimal;
      AII: TRTCDecimal;
      AIS: TRTCDecimal;
      { W3.1 - Alíquotas nominais informadas (prevalência sobre banco) }
      AAliquotaNominalCBS: TRTCDecimal;
      AAliquotaNominalIBSUF: TRTCDecimal;
      AAliquotaNominalIBSMun: TRTCDecimal;
      AAliquotaNominalISAdValorem: TRTCDecimal;
      AAliquotaNominalISAdRem: TRTCDecimal
    ): TTributosCompletos; overload;

    function CalcularTributosParaItem(
      ANCM: string;
      AEstado: string;
      AMunicipio: Integer;
      AValor: TRTCDecimal;
      ACST: string;
      ACClassTrib: string;
      AData: TDateTime = 0
    ): TTributosCompletos; overload;

    function CalcularTributosParaItem(
      ANCM: string;
      AValor: TRTCDecimal;
      ACRT: Integer;
      ATpSimples: Integer;
      AUF: string;
      AMunicipio: Integer;
      AData: TDateTime;
      ATipoOperacao: Integer;
      AFrete: TRTCDecimal;
      ASeguro: TRTCDecimal;
      AOutros: TRTCDecimal;
      ADesconto: TRTCDecimal;
      AII: TRTCDecimal;
      AIS: TRTCDecimal;
      AAliquotaNominalCBS: TRTCDecimal;
      AAliquotaNominalIBSUF: TRTCDecimal;
      AAliquotaNominalIBSMun: TRTCDecimal;
      AAliquotaNominalISAdValorem: TRTCDecimal;
      AAliquotaNominalISAdRem: TRTCDecimal
    ): TTributosCompletos; overload;

    function CalcularTributosParaItem(
      ANCM: string;
      AValor: TRTCDecimal;
      ACRT: Integer;
      ATpSimples: Integer;
      AUF: string;
      AMunicipio: Integer;
      AData: TDateTime
    ): TTributosCompletos; overload;

    { Funções de Debug }
    function GetStatusConexao: Boolean;
    function BuscaAliquotaPadraoDebug(
      AEstado: string;
      AMunicipio: Integer;
      AData: TDateTime;
      out AAliquota: Double;
      out AOrigem: string
    ): Boolean;
    function TestarConexaoBanco(out AStatusMsg: string): Boolean;
  end;

implementation

uses
  System.Math;

{ Converte um Double para texto decimal independente do locale do processo.
  O separador decimal de Str e sempre '.', requisito de TRTCDecimalUtil.DeTexto. }
function DoubleParaTextoDecimal(AValor: Double): string;
begin
  Str(AValor, Result);
  Result := Trim(Result);
end;

{ ============================================================
  Exception Implementations
  ============================================================ }

constructor ETipoAliquotaDesconhecido.Create(const ATipoAliquota, ACClassTrib, ACST: string);
begin
  inherited Create(Format('Tipo de alíquota desconhecido: "%s" (cClassTrib=%s, CST=%s)', [ATipoAliquota, ACClassTrib, ACST]));
  FTipoAliquota := ATipoAliquota;
  FCClassTrib := ACClassTrib;
  FCST := ACST;
end;

constructor EAliquotaNaoEncontrada.Create(const ATributo, AData: string; ACodigoClassificacao: string = '');
var
  LMsg: string;
begin
  LMsg := Format('Alíquota não encontrada para tributo "%s" na data %s', [ATributo, AData]);
  if ACodigoClassificacao <> '' then
    LMsg := LMsg + Format(' (classificação=%s)', [ACodigoClassificacao]);
  inherited Create(LMsg);
  FTributo := ATributo;
  FData := AData;
  FCodigoClassificacao := ACodigoClassificacao;
end;

constructor EFaltaImplementacao.Create(const ACodigoClassificacao: string);
begin
  inherited Create(Format('Falta implementação para classificação tributária: %s', [ACodigoClassificacao]));
  FCodigoClassificacao := ACodigoClassificacao;
end;

{ ============================================================
  TTipoAliquota Helper Implementation
  ============================================================ }

function NormalizarTipoAliquota(const AValue: string): string;
begin
  Result := UpperCase(Trim(AValue));
  Result := StringReplace(Result, 'Á', 'A', [rfReplaceAll]);
  Result := StringReplace(Result, 'À', 'A', [rfReplaceAll]);
  Result := StringReplace(Result, 'Â', 'A', [rfReplaceAll]);
  Result := StringReplace(Result, 'Ã', 'A', [rfReplaceAll]);
  Result := StringReplace(Result, 'Ç', 'C', [rfReplaceAll]);
  Result := StringReplace(Result, 'É', 'E', [rfReplaceAll]);
  Result := StringReplace(Result, 'Ê', 'E', [rfReplaceAll]);
  Result := StringReplace(Result, 'Í', 'I', [rfReplaceAll]);
  Result := StringReplace(Result, 'Ó', 'O', [rfReplaceAll]);
  Result := StringReplace(Result, 'Ô', 'O', [rfReplaceAll]);
  Result := StringReplace(Result, 'Õ', 'O', [rfReplaceAll]);
  Result := StringReplace(Result, 'Ú', 'U', [rfReplaceAll]);
end;

class function TTipoAliquotaHelper.FromString(const AValue: string): TTipoAliquota;
var
  LUpper: string;
begin
  LUpper := NormalizarTipoAliquota(AValue);
  if LUpper = 'PADRAO' then
    Result := taPadrao
  else if (LUpper = 'UNIFORME NACIONAL') or (LUpper = 'UNIFORME NACIONAL (REFERENCIA)') then
    Result := taUniformeNacional
  else if LUpper = 'UNIFORME SETORIAL' then
    Result := taUniformeSetorial
  else if LUpper = 'FIXA' then
    Result := taFixa
  else if LUpper = 'SEM ALIQUOTA' then
    Result := taSemAliquota
  else if (LUpper = 'ALIQUOTAS COMBINADAS') or
          (LUpper = 'ALIQUOTAS COMBINADAS (AD VALOREM E AD REM)') then
    Result := taCombinada
  else
    Result := taPadrao; { default para compatibilidade }
end;

function TTipoAliquotaHelper.ToString: string;
begin
  case Self of
    taPadrao: Result := 'Padrão';
    taUniformeNacional: Result := 'Uniforme nacional (referência)';
    taUniformeSetorial: Result := 'Uniforme setorial';
    taFixa: Result := 'Fixa';
    taSemAliquota: Result := 'Sem alíquota';
    taCombinada: Result := 'Alíquotas Combinadas (Ad Valorem e Ad Rem)';
  else
    Result := 'Padrão';
  end;
end;

{ ============================================================
  TCalculadoraTributo - Classe Base
  ============================================================ }

constructor TCalculadoraTributo.Create;
begin
  inherited Create;
  FConexao := nil;
end;

destructor TCalculadoraTributo.Destroy;
begin
  // Não libera a conexão (gerenciada pelo Service)
  inherited Destroy;
end;

procedure TCalculadoraTributo.SetConexao(AConexao: TFDConnection);
begin
  FConexao := AConexao;
end;

procedure TCalculadoraTributo.SetParametros(AOperacao: TOperacaoInput);
begin
  FOperacao := AOperacao;
end;

{ Contexto fiscal: se o ano do fato gerador foi informado, usa 31/12 desse ano
  como data de consulta das alíquotas; caso contrário, usa a data da operação. }
function TCalculadoraTributo.GetDataConsulta: TDateTime;
begin
  if FOperacao.anoFatoGerador > 0 then
    Result := EncodeDate(FOperacao.anoFatoGerador, 12, 31)
  else if FOperacao.DataOperacao > 0 then
    Result := FOperacao.DataOperacao
  else
    Result := Date;
end;

function TCalculadoraTributo.BuscaAliquotaSQL(ATributoID: Integer; AData: TDateTime): Double;
var
  LQuery: TFDQuery;
  LDataStr: string;
begin
  Result := 0;  { 0 significa não encontrado ou erro, permitindo a alíquota válida 0% }
  if FConexao = nil then
    Exit;

  if not FConexao.Connected then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;

    { Converter data para string no formato SQLite (YYYY-MM-DD) }
    LDataStr := FormatDateTime('yyyy-mm-dd', AData);

    LQuery.SQL.Text :=
      'SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA ' +
      'WHERE ALRE_TBTO_ID = :tributo_id ' +
      'AND ALRE_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= :data_ocorr) ' +
      'ORDER BY ALRE_INICIO_VIGENCIA DESC ' +
      'LIMIT 1';

    LQuery.ParamByName('tributo_id').AsInteger := ATributoID;
    LQuery.ParamByName('data_ocorr').AsDate := AData;  { AsDate: binding nativo de data }  { Usar string ao invés de AsDate }

    try
      LQuery.Open;
      if not LQuery.Eof then
        Result := LQuery.FieldByName('ALRE_VALOR').AsFloat;
      LQuery.Close;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

function TCalculadoraTributo.BuscaAliquotaPadrao(
  ANCMCode: string;
  AEstado: string;
  AMunicipio: Integer;
  AData: TDateTime): Double;
var
  LQuery: TFDQuery;
  LDataStr: string;
begin
  Result := 0;
  if FConexao = nil then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := FConexao;

      { Converter data para string no formato SQLite (YYYY-MM-DD) }
      LDataStr := FormatDateTime('yyyy-mm-dd', AData);

      // Tentativa 1: Nível Municipal - buscar pelo código do município
      if AMunicipio > 0 then
      begin
        LQuery.SQL.Text :=
          'SELECT ALPA_VALOR FROM ALIQUOTA_PADRAO ' +
          'WHERE ALPA_MUNI_CD = :municipio ' +
          'AND ALPA_INICIO_VIGENCIA <= :data_ocorr ' +
          'AND (ALPA_FIM_VIGENCIA IS NULL OR ALPA_FIM_VIGENCIA >= :data_ocorr) ' +
          'ORDER BY ALPA_INICIO_VIGENCIA DESC LIMIT 1';

        LQuery.ParamByName('municipio').AsInteger := AMunicipio;
        LQuery.ParamByName('data_ocorr').AsDate := AData;  { AsDate: binding nativo de data }

        LQuery.Open;
        if not LQuery.Eof then
        begin
          Result := LQuery.FieldByName('ALPA_VALOR').AsFloat;
          LQuery.Close;
          Exit;
        end;
        LQuery.Close;
      end;

      // Tentativa 2: Nível Estado - buscar pelo código UF
      if AEstado <> '' then
      begin
        LQuery.SQL.Text :=
          'SELECT ALPA_VALOR FROM ALIQUOTA_PADRAO AP ' +
          'INNER JOIN UF ON AP.ALPA_UF_CD = UF.UF_CD ' +
          'WHERE UF.UF_SIGLA = :estado ' +
          'AND AP.ALPA_MUNI_CD IS NULL ' +
          'AND AP.ALPA_INICIO_VIGENCIA <= :data_ocorr ' +
          'AND (AP.ALPA_FIM_VIGENCIA IS NULL OR AP.ALPA_FIM_VIGENCIA >= :data_ocorr) ' +
          'ORDER BY AP.ALPA_INICIO_VIGENCIA DESC LIMIT 1';

        LQuery.ParamByName('estado').AsString := AEstado;
        LQuery.ParamByName('data_ocorr').AsDate := AData;  { AsDate: binding nativo de data }

        LQuery.Open;
        if not LQuery.Eof then
        begin
          Result := LQuery.FieldByName('ALPA_VALOR').AsFloat;
          LQuery.Close;
          Exit;
        end;
        LQuery.Close;
      end;

      // Tentativa 3: Nível União - qualquer registro sem município e sem estado
      LQuery.SQL.Text :=
        'SELECT ALPA_VALOR FROM ALIQUOTA_PADRAO ' +
        'WHERE ALPA_MUNI_CD IS NULL AND ALPA_UF_CD IS NULL ' +
        'AND ALPA_INICIO_VIGENCIA <= :data_ocorr ' +
        'AND (ALPA_FIM_VIGENCIA IS NULL OR ALPA_FIM_VIGENCIA >= :data_ocorr) ' +
        'ORDER BY ALPA_INICIO_VIGENCIA DESC LIMIT 1';

      LQuery.ParamByName('data_ocorr').AsDate := AData;  { AsDate: binding nativo de data }

      LQuery.Open;
      if not LQuery.Eof then
        Result := LQuery.FieldByName('ALPA_VALOR').AsFloat;
      LQuery.Close;

    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ ============================================================
  TCalculoCbsIbs - Cálculo de CBS e IBS
  ============================================================ }

{ Calcula alíquota CBS com lógica de tipos (Padrão, Uniforme Nacional, etc.) - paridade Java }
procedure TCalculoCbsIbs.CalcularAliquotaCBS(out AAliquota: TRTCDecimal; out AInformadaAplicada: Boolean);
var
  LTipoAliquota: TTipoAliquota;
  LAliquotaInformada: TRTCDecimal;
  LExpressaoAliquota: string;
  LClassificacaoID: string;
  LExpressaoUsaAdRem: Boolean;
begin
  LAliquotaInformada := ObterAliquotaNominal('CBS');
  LClassificacaoID := FOperacao.CClassTrib;
  AInformadaAplicada := False;

  { Buscar tipo de alíquota da classificação tributária }
  if LClassificacaoID <> '' then
    LTipoAliquota := BuscarTipoAliquotaClassificacao(LClassificacaoID,
      GetDataConsulta)
  else
    LTipoAliquota := taPadrao;

  { Buscar expressão do tratamento tributário }
  LExpressaoAliquota := BuscarTratamentoTributario(LClassificacaoID, GetDataConsulta);
  LExpressaoUsaAdRem := Pos('ALIQUOTAADREMPRINCIPAL',
    UpperCase(LExpressaoAliquota)) > 0;

  case LTipoAliquota of
    taPadrao:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaPadraoPorTributo(2, GetDataConsulta);
        if AAliquota = TRTCDecimalUtil.Zero then
          raise EAliquotaNaoEncontrada.Create('CBS', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
      end;
    end;

    taUniformeNacional:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaReferencia(2, GetDataConsulta);
        if AAliquota = TRTCDecimalUtil.Zero then
          raise EAliquotaNaoEncontrada.Create('CBS (Uniforme Nacional)', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
      end;
    end;

    taUniformeSetorial:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        if LExpressaoUsaAdRem then
          AAliquota := TRTCDecimalUtil.Zero
        else
        begin
          AAliquota := BuscarAliquotaUniformeSetorial(FOperacao.NBS, 2, LClassificacaoID, GetDataConsulta);
          if AAliquota = TRTCDecimalUtil.Zero then
            raise EAliquotaNaoEncontrada.Create('CBS (Uniforme Setorial)', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
        end;
      end;
    end;

    taFixa:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaFixa(2, LClassificacaoID, GetDataConsulta);
        { BuscarAliquotaFixa já lança exceção se não encontrar }
      end;
    end;

    taSemAliquota:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := TRTCDecimalUtil.Zero;
      end;
    end;

    taCombinada:
    begin
      { TODO: Implementar alíquotas combinadas Ad Valorem + Ad Rem }
      AAliquota := TRTCDecimalUtil.Zero;
      raise EFaltaImplementacao.Create('Alíquotas Combinadas (Ad Valorem e Ad Rem) para CBS');
    end;
  else
    raise ETipoAliquotaDesconhecido.Create(LTipoAliquota.ToString, LClassificacaoID, FOperacao.CST);
  end;

  { Traitments with an explicit zero aliquota (suspension, exclusion, etc.)
    must not be overwritten by the nominal rate. Other expressions continue
    to use the resolved rate; their differentiated groups are calculated in
    the integration layer. }
  if LExpressaoAliquota = '0' then
  begin
    AAliquota := TRTCDecimalUtil.Zero;
    AInformadaAplicada := False;
  end;
  { Se alíquota informada prevalece sobre expressão fixa }
  if (LAliquotaInformada > TRTCDecimalUtil.Zero) and not ExpressaoUsaAliquota(LExpressaoAliquota) then
  begin
    { Alíquota já definida acima }
    AInformadaAplicada := True;
  end
  else if LExpressaoAliquota <> '' then
  begin
    AAliquota := AvaliarExpressaoAliquota(LExpressaoAliquota, AAliquota);
  end;
end;

{ Calcula alíquota IBS-UF com lógica de tipos - paridade Java }
procedure TCalculoCbsIbs.CalcularAliquotaIBSUF(out AAliquota: TRTCDecimal; out AInformadaAplicada: Boolean);
var
  LTipoAliquota: TTipoAliquota;
  LAliquotaInformada: TRTCDecimal;
  LExpressaoAliquota: string;
  LClassificacaoID: string;
  LExpressaoUsaAdRem: Boolean;
begin
  LAliquotaInformada := ObterAliquotaNominal('IBS_ESTADUAL');
  LClassificacaoID := FOperacao.CClassTrib;
  AInformadaAplicada := False;

  if LClassificacaoID <> '' then
    LTipoAliquota := BuscarTipoAliquotaClassificacao(LClassificacaoID,
      GetDataConsulta)
  else
    LTipoAliquota := taPadrao;

  LExpressaoAliquota := BuscarTratamentoTributario(LClassificacaoID, GetDataConsulta);
  LExpressaoUsaAdRem := Pos('ALIQUOTAADREMPRINCIPAL',
    UpperCase(LExpressaoAliquota)) > 0;

  case LTipoAliquota of
    taPadrao:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaPadraoPorTributo(3, GetDataConsulta);
        if AAliquota = TRTCDecimalUtil.Zero then
          raise EAliquotaNaoEncontrada.Create('IBS-UF', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
      end;
    end;

    taUniformeNacional:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaReferencia(3, GetDataConsulta);
        if AAliquota = TRTCDecimalUtil.Zero then
          raise EAliquotaNaoEncontrada.Create('IBS-UF (Uniforme Nacional)', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
      end;
    end;

    taUniformeSetorial:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        if LExpressaoUsaAdRem then
          AAliquota := TRTCDecimalUtil.Zero
        else
        begin
          AAliquota := BuscarAliquotaUniformeSetorial(FOperacao.NBS, 3, LClassificacaoID, GetDataConsulta);
          if AAliquota = TRTCDecimalUtil.Zero then
            raise EAliquotaNaoEncontrada.Create('IBS-UF (Uniforme Setorial)', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
        end;
      end;
    end;

    taFixa:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaFixa(3, LClassificacaoID, GetDataConsulta);
      end;
    end;

    taSemAliquota:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := TRTCDecimalUtil.Zero;
      end;
    end;

    taCombinada:
    begin
      AAliquota := TRTCDecimalUtil.Zero;
      raise EFaltaImplementacao.Create('Alíquotas Combinadas (Ad Valorem e Ad Rem) para IBS-UF');
    end;
  else
    raise ETipoAliquotaDesconhecido.Create(LTipoAliquota.ToString, LClassificacaoID, FOperacao.CST);
  end;

  if LExpressaoAliquota = '0' then
  begin
    AAliquota := TRTCDecimalUtil.Zero;
    AInformadaAplicada := False;
  end;
  { Se alíquota informada prevalece sobre expressão fixa }
  if (LAliquotaInformada > TRTCDecimalUtil.Zero) and not ExpressaoUsaAliquota(LExpressaoAliquota) then
  begin
    { Alíquota já definida acima }
    AInformadaAplicada := True;
  end
  else if LExpressaoAliquota <> '' then
  begin
    AAliquota := AvaliarExpressaoAliquota(LExpressaoAliquota, AAliquota);
  end;
end;

{ Calcula alíquota IBS-MUN com lógica de tipos - paridade Java }
procedure TCalculoCbsIbs.CalcularAliquotaIBSMun(out AAliquota: TRTCDecimal; out AInformadaAplicada: Boolean);
var
  LTipoAliquota: TTipoAliquota;
  LAliquotaInformada: TRTCDecimal;
  LExpressaoAliquota: string;
  LClassificacaoID: string;
  LExpressaoUsaAdRem: Boolean;
begin
  LAliquotaInformada := ObterAliquotaNominal('IBS_MUNICIPAL');
  LClassificacaoID := FOperacao.CClassTrib;
  AInformadaAplicada := False;

  if LClassificacaoID <> '' then
    LTipoAliquota := BuscarTipoAliquotaClassificacao(LClassificacaoID,
      GetDataConsulta)
  else
    LTipoAliquota := taPadrao;

  LExpressaoAliquota := BuscarTratamentoTributario(LClassificacaoID, GetDataConsulta);
  LExpressaoUsaAdRem := Pos('ALIQUOTAADREMPRINCIPAL',
    UpperCase(LExpressaoAliquota)) > 0;

  case LTipoAliquota of
    taPadrao:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaPadraoPorTributo(4, GetDataConsulta);
        if AAliquota = TRTCDecimalUtil.Zero then
          raise EAliquotaNaoEncontrada.Create('IBS-MUN', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
      end;
    end;

    taUniformeNacional:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaReferencia(4, GetDataConsulta);
        if AAliquota = TRTCDecimalUtil.Zero then
          raise EAliquotaNaoEncontrada.Create('IBS-MUN (Uniforme Nacional)', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
      end;
    end;

    taUniformeSetorial:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        if LExpressaoUsaAdRem then
          AAliquota := TRTCDecimalUtil.Zero
        else
        begin
          AAliquota := BuscarAliquotaUniformeSetorial(FOperacao.NBS, 4, LClassificacaoID, GetDataConsulta);
          if AAliquota = TRTCDecimalUtil.Zero then
            raise EAliquotaNaoEncontrada.Create('IBS-MUN (Uniforme Setorial)', FormatDateTime('yyyy-mm-dd', GetDataConsulta), LClassificacaoID);
        end;
      end;
    end;

    taFixa:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := BuscarAliquotaFixa(4, LClassificacaoID, GetDataConsulta);
      end;
    end;

    taSemAliquota:
    begin
      if (LAliquotaInformada > TRTCDecimalUtil.Zero) then
      begin
        AAliquota := LAliquotaInformada;
        AInformadaAplicada := True;
      end
      else
      begin
        AAliquota := TRTCDecimalUtil.Zero;
      end;
    end;

    taCombinada:
    begin
      AAliquota := TRTCDecimalUtil.Zero;
      raise EFaltaImplementacao.Create('Alíquotas Combinadas (Ad Valorem e Ad Rem) para IBS-MUN');
    end;
  else
    raise ETipoAliquotaDesconhecido.Create(LTipoAliquota.ToString, LClassificacaoID, FOperacao.CST);
  end;

  if LExpressaoAliquota = '0' then
  begin
    AAliquota := TRTCDecimalUtil.Zero;
    AInformadaAplicada := False;
  end;
  { Se alíquota informada prevalece sobre expressão fixa }
  if (LAliquotaInformada > TRTCDecimalUtil.Zero) and not ExpressaoUsaAliquota(LExpressaoAliquota) then
  begin
    { Alíquota já definida acima }
    AInformadaAplicada := True;
  end
  else if LExpressaoAliquota <> '' then
  begin
    AAliquota := AvaliarExpressaoAliquota(LExpressaoAliquota, AAliquota);
  end;
end;

procedure TCalculoCbsIbs.CalcularValores(
  AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal;
  out AOutput: TCbsIbsOutput);
var
  LBaseCalculo: TRTCDecimal;
  LAliquotaCBSDiv100, LAliquotaIBSUFDiv100, LAliquotaIBSMunDiv100: TRTCDecimal;
  LCem: TRTCDecimal;
begin
  LCem := TRTCDecimalUtil.DeInteiro(100);

  with AOutput do
  begin
    // Aliquotas
    AliquotaCBS := AAliquotaCBS;
    AliquotaIBSUF := AAliquotaIBSUF;
    AliquotaIBSMun := AAliquotaIBSMun;

    // Base de cálculo (Soma dos componentes da operação)
    LBaseCalculo := TRTCDecimalUtil.Somar(FOperacao.vProd, FOperacao.vFrete);
    LBaseCalculo := TRTCDecimalUtil.Somar(LBaseCalculo, FOperacao.vSeg);
    LBaseCalculo := TRTCDecimalUtil.Somar(LBaseCalculo, FOperacao.vOutro);
    // Ajustes (Desconto e Impostos Inclusos na Base)
    LBaseCalculo := TRTCDecimalUtil.Subtrair(LBaseCalculo, FOperacao.vDesc);
    LBaseCalculo := TRTCDecimalUtil.Somar(LBaseCalculo, FOperacao.vII);
    LBaseCalculo := TRTCDecimalUtil.Somar(LBaseCalculo, FOperacao.vIS);
    if LBaseCalculo < TRTCDecimalUtil.Zero then
      LBaseCalculo := TRTCDecimalUtil.Zero;

    BaseCalculo := LBaseCalculo;

    // Cálculo dos impostos: BaseCalculo * (aliquota / 100), arredondado para 2 casas
    LAliquotaCBSDiv100 := TRTCDecimalUtil.Dividir(AAliquotaCBS, LCem);
    LAliquotaIBSUFDiv100 := TRTCDecimalUtil.Dividir(AAliquotaIBSUF, LCem);
    LAliquotaIBSMunDiv100 := TRTCDecimalUtil.Dividir(AAliquotaIBSMun, LCem);

    ValorCBS := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(LBaseCalculo, LAliquotaCBSDiv100), 2);
    ValorIBSUF := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(LBaseCalculo, LAliquotaIBSUFDiv100), 2);
    ValorIBSMun := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(LBaseCalculo, LAliquotaIBSMunDiv100), 2);

    // Valores de origem/destino
    ValorOrigem := LBaseCalculo;
    ValorDestino := LBaseCalculo;
    TotalTributos := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Somar(
        TRTCDecimalUtil.Somar(ValorCBS, ValorIBSUF),
        ValorIBSMun), 2);

    // Fatores (padrão 1.00)
    FatorOrigem := TRTCDecimalUtil.DeTexto('1.00');
    FatorDestino := TRTCDecimalUtil.DeTexto('1.00');

    // Diferenciais e devidos (inicializar com 0)
    VDifCBS := TRTCDecimalUtil.Zero;
    VDevTribCBS := TRTCDecimalUtil.Zero;
    VDifIBSUF := TRTCDecimalUtil.Zero;
    VDevTribIBSUF := TRTCDecimalUtil.Zero;
    VDifIBSMun := TRTCDecimalUtil.Zero;
    VDevTribIBSMun := TRTCDecimalUtil.Zero;

    // Créditos presumidos (inicializar com 0)
    VCredPresIBS := TRTCDecimalUtil.Zero;
    VCredPresCBS := TRTCDecimalUtil.Zero;
    VCredPresCondSusIBS := TRTCDecimalUtil.Zero;
    VCredPresCondSusCBS := TRTCDecimalUtil.Zero;

    // Regime (simplificado)
    Regime := 'Tributação Normal';

    // Valores padrão (podem ser alterados para CST 510)
    TributoDeferido := TRTCDecimalUtil.Zero;
  end;
end;

function TCalculoCbsIbs.Calcular: TCbsIbsOutput;
var
  LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun: TRTCDecimal;
  LInformadaCBS, LInformadaIBSUF, LInformadaIBSMun: Boolean;
  LValorSQL: Double;
begin
  CalcularAliquotaCBS(LAliquotaCBS, LInformadaCBS);
  CalcularAliquotaIBSUF(LAliquotaIBSUF, LInformadaIBSUF);
  CalcularAliquotaIBSMun(LAliquotaIBSMun, LInformadaIBSMun);

  CalcularValores(LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun, Result);

  { Determinar origem das alíquotas }
  // CBS
  LValorSQL := BuscaAliquotaSQL(2, GetDataConsulta);
  if LInformadaCBS then
    Result.OrigemCBS := 'INFORMADA'
  else if LValorSQL >= 0 then
    Result.OrigemCBS := 'BANCO'
  else
    Result.OrigemCBS := 'PADRÃO';

  // IBS-UF
  LValorSQL := BuscaAliquotaSQL(3, GetDataConsulta);
  if LInformadaIBSUF then
    Result.OrigemIBSUF := 'INFORMADA'
  else if LValorSQL >= 0 then
    Result.OrigemIBSUF := 'BANCO'
  else
    Result.OrigemIBSUF := 'PADRÃO';

  // IBS-MUN
  LValorSQL := BuscaAliquotaSQL(4, GetDataConsulta);
  if LInformadaIBSMun then
    Result.OrigemIBSMun := 'INFORMADA'
  else if LValorSQL >= 0 then
    Result.OrigemIBSMun := 'BANCO'
  else
    Result.OrigemIBSMun := 'PADRÃO';

  { Setar flags de alíquota informada aplicada }
  Result.AliquotaCBSInformadaAplicada := LInformadaCBS;
  Result.AliquotaIBSUFInformadaAplicada := LInformadaIBSUF;
  Result.AliquotaIBSMunInformadaAplicada := LInformadaIBSMun;
end;

{ ============================================================
  Novos métodos TCalculoCbsIbs - paridade com Java CalculoCbsIbsService
  ============================================================ }

{ Busca o tipo de alíquota da CLASSIFICACAO_TRIBUTARIA vigente na data. }
function TCalculoCbsIbs.BuscarTipoAliquotaClassificacao(
  const ACodigoClassificacao: string;
  const AData: TDateTime): TTipoAliquota;
var
  LQuery: TFDQuery;
  LTipoAliquotaStr: string;
  LDataConsulta: TDateTime;
begin
  Result := taPadrao; { default }

  if (FConexao = nil) or not FConexao.Connected or (ACodigoClassificacao = '') then
    Exit;

  LDataConsulta := AData;
  if LDataConsulta = 0 then
    LDataConsulta := Date;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text :=
      'SELECT CLTR_TIPO_ALIQUOTA FROM CLASSIFICACAO_TRIBUTARIA ' +
      'WHERE CLTR_CD = :codigo ' +
      'AND CLTR_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (CLTR_FIM_VIGENCIA IS NULL OR CLTR_FIM_VIGENCIA >= :data_ocorr) ' +
      'ORDER BY CLTR_INICIO_VIGENCIA DESC LIMIT 1';
    LQuery.ParamByName('codigo').AsString := ACodigoClassificacao;
    LQuery.ParamByName('data_ocorr').AsDate := LDataConsulta;

    try
      LQuery.Open;
      if not LQuery.Eof then
      begin
        LTipoAliquotaStr := LQuery.FieldByName('CLTR_TIPO_ALIQUOTA').AsString;
        Result := TTipoAliquota.FromString(LTipoAliquotaStr);
      end;
      LQuery.Close;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Busca alíquota de referência (ALIQUOTA_REFERENCIA) - equivalente a buscarAliquotaReferencia Java }
function TCalculoCbsIbs.BuscarAliquotaReferencia(const ATributoID: Integer; const AData: TDateTime): TRTCDecimal;
var
  LValorDouble: Double;
begin
  LValorDouble := BuscaAliquotaSQL(ATributoID, AData);
  if (LValorDouble >= 0) and (LValorDouble <= 100) then
    Result := TRTCDecimalUtil.DeTexto(DoubleParaTextoDecimal(LValorDouble))
  else
    Result := TRTCDecimalUtil.Zero;
end;

{ Compõe a alíquota de referência com a alíquota própria vigente, conforme a
  forma de aplicação. CBS usa somente a referência; IBS-UF considera a UF;
  IBS-Mun considera o município. }
function TCalculoCbsIbs.BuscarAliquotaPadraoPorTributo(const ATributoID: Integer; const AData: TDateTime): TRTCDecimal;
var
  LQuery: TFDQuery;
  LDataConsulta: TDateTime;
  LValorReferencia: Double;
  LValorPadrao: Double;
  LFormaAplicacao: string;
  LValorAplicavel: Double;
  LUsarUF: Boolean;
  LUsarMunicipio: Boolean;
begin
  Result := TRTCDecimalUtil.Zero;

  if (FConexao = nil) or not FConexao.Connected then
    Exit;

  LDataConsulta := AData;
  if LDataConsulta = 0 then
    LDataConsulta := Date;

  LUsarUF := ATributoID = 3;
  LUsarMunicipio := ATributoID = 4;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text :=
      'SELECT ALRE.ALRE_VALOR, ALPA.ALPA_VALOR, ALPA.ALPA_FORMA_APLICACAO ' +
      'FROM ALIQUOTA_REFERENCIA ALRE ' +
      'LEFT JOIN ALIQUOTA_PADRAO ALPA ON ALPA.ALPA_ALRE_ID = ALRE.ALRE_ID ' +
      'AND ALPA.ALPA_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (ALPA.ALPA_FIM_VIGENCIA IS NULL OR ALPA.ALPA_FIM_VIGENCIA >= :data_ocorr) ' +
      'AND ( ' +
      '  (:usar_uf = 0 AND :usar_municipio = 0 ' +
      '   AND ALPA.ALPA_UF_CD IS NULL AND ALPA.ALPA_MUNI_CD IS NULL) OR ' +
      '  (:usar_uf = 1 AND ALPA.ALPA_UF_CD = ' +
      '   (SELECT UF.UF_CD FROM UF WHERE UPPER(UF.UF_SIGLA) = UPPER(:uf)) ' +
      '   AND ALPA.ALPA_MUNI_CD IS NULL) OR ' +
      '  (:usar_municipio = 1 AND ALPA.ALPA_MUNI_CD = :municipio ' +
      '   AND ALPA.ALPA_UF_CD IS NULL) ' +
      ') ' +
      'WHERE ALRE.ALRE_TBTO_ID = :tributo_id ' +
      'AND ALRE.ALRE_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (ALRE.ALRE_FIM_VIGENCIA IS NULL OR ALRE.ALRE_FIM_VIGENCIA >= :data_ocorr) ' +
      'ORDER BY ALRE.ALRE_INICIO_VIGENCIA DESC, ALPA.ALPA_INICIO_VIGENCIA DESC LIMIT 1';

    LQuery.ParamByName('tributo_id').AsInteger := ATributoID;
    LQuery.ParamByName('data_ocorr').AsDate := LDataConsulta;
    LQuery.ParamByName('usar_uf').AsInteger := Ord(LUsarUF);
    LQuery.ParamByName('usar_municipio').AsInteger := Ord(LUsarMunicipio);
    if LUsarUF then
      LQuery.ParamByName('uf').AsString := FOperacao.Estado
    else
      LQuery.ParamByName('uf').Clear;
    if LUsarMunicipio and (FOperacao.Municipio > 0) then
      LQuery.ParamByName('municipio').AsInteger := FOperacao.Municipio
    else
      LQuery.ParamByName('municipio').Clear;

    try
      LQuery.Open;
      if LQuery.Eof then
        Exit;

      LValorReferencia := LQuery.FieldByName('ALRE_VALOR').AsFloat;
      if (LValorReferencia < 0) or (LValorReferencia > 100) then
        raise EAliquotaNaoEncontrada.Create('Referencia',
          FormatDateTime('yyyy-mm-dd', LDataConsulta), FOperacao.CClassTrib);

      if LQuery.FieldByName('ALPA_VALOR').IsNull then
      begin
        LValorAplicavel := LValorReferencia;
      end
      else
      begin
        LValorPadrao := LQuery.FieldByName('ALPA_VALOR').AsFloat;
        if (LValorPadrao < 0) or (LValorPadrao > 100) then
          raise EAliquotaNaoEncontrada.Create('Padrao',
            FormatDateTime('yyyy-mm-dd', LDataConsulta), FOperacao.CClassTrib);

        LFormaAplicacao := UpperCase(Trim(
          LQuery.FieldByName('ALPA_FORMA_APLICACAO').AsString));
        if LFormaAplicacao = 'SUBSTITUICAO' then
          LValorAplicavel := LValorPadrao
        else if LFormaAplicacao = 'ACRESCIMO' then
          LValorAplicavel := LValorReferencia + LValorPadrao
        else if LFormaAplicacao = 'DECRESCIMO' then
          LValorAplicavel := LValorReferencia - LValorPadrao
        else
          raise Exception.CreateFmt(
            'Forma de aplicacao de aliquota padrao nao reconhecida: %s',
            [LFormaAplicacao]);

        if (LValorAplicavel < 0) or (LValorAplicavel > 100) then
          raise EAliquotaNaoEncontrada.Create('Aplicavel',
            FormatDateTime('yyyy-mm-dd', LDataConsulta), FOperacao.CClassTrib);
      end;

      Result := TRTCDecimalUtil.DeTexto(
        DoubleParaTextoDecimal(LValorAplicavel));
      LQuery.Close;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Busca alíquota uniforme setorial - paridade com buscarAliquotaUniformeSetorial Java }
function TCalculoCbsIbs.BuscarAliquotaUniformeSetorial(const ANBS: string; const ATributoID: Integer; const AClassificacaoID: string; const AData: TDateTime): TRTCDecimal;
var
  LQuery: TFDQuery;
  LValor: Double;
begin
  Result := TRTCDecimalUtil.Zero;

  if (FConexao = nil) or not FConexao.Connected then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;

    { Tentativa 1: por NBS }
    if ANBS <> '' then
    begin
      LQuery.SQL.Text :=
        'SELECT ALAD_VALOR FROM ALIQUOTA_AD_VALOREM_SERVICO ' +
        'WHERE ALAD_NBS_CD = :nbs ' +
        'AND ALAD_TBTO_ID = :tributo_id ' +
        'AND ALAD_CLTR_ID = :classificacao_id ' +
        'AND ALAD_INICIO_VIGENCIA <= :data_ocorr ' +
        'AND (ALAD_FIM_VIGENCIA IS NULL OR ALAD_FIM_VIGENCIA >= :data_ocorr) ' +
        'ORDER BY ALAD_INICIO_VIGENCIA DESC LIMIT 1';

      LQuery.ParamByName('nbs').AsString := ANBS;
      LQuery.ParamByName('tributo_id').AsInteger := ATributoID;
      LQuery.ParamByName('classificacao_id').AsString := AClassificacaoID;
      LQuery.ParamByName('data_ocorr').AsDate := AData;

      try
        LQuery.Open;
        if not LQuery.Eof then
        begin
          LValor := LQuery.FieldByName('ALAD_VALOR').AsFloat;
          if (LValor >= 0) and (LValor <= 100) then
          begin
            Result := TRTCDecimalUtil.DeTexto(DoubleParaTextoDecimal(LValor));
            LQuery.Close;
            Exit;
          end;
        end;
        LQuery.Close;
      except
        raise;
      end;
    end;

    { Tentativa 2: por classificação tributária apenas }
    LQuery.SQL.Text :=
      'SELECT ALAD_VALOR FROM ALIQUOTA_AD_VALOREM_SERVICO ' +
      'WHERE ALAD_TBTO_ID = :tributo_id ' +
      'AND ALAD_CLTR_ID = :classificacao_id ' +
      'AND ALAD_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (ALAD_FIM_VIGENCIA IS NULL OR ALAD_FIM_VIGENCIA >= :data_ocorr) ' +
      'ORDER BY ALAD_INICIO_VIGENCIA DESC LIMIT 1';

    LQuery.ParamByName('tributo_id').AsInteger := ATributoID;
    LQuery.ParamByName('classificacao_id').AsString := AClassificacaoID;
    LQuery.ParamByName('data_ocorr').AsDate := AData;

    try
      LQuery.Open;
      if not LQuery.Eof then
      begin
        LValor := LQuery.FieldByName('ALAD_VALOR').AsFloat;
        if (LValor >= 0) and (LValor <= 100) then
          Result := TRTCDecimalUtil.DeTexto(DoubleParaTextoDecimal(LValor));
      end;
      LQuery.Close;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Busca alíquota fixa - paridade com buscarAliquotaFixa Java }
function TCalculoCbsIbs.BuscarAliquotaFixa(const ATributoID: Integer; const AClassificacaoID: string; const AData: TDateTime): TRTCDecimal;
var
  LQuery: TFDQuery;
  LValor: Double;
begin
  Result := TRTCDecimalUtil.Zero;

  if (FConexao = nil) or not FConexao.Connected then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;

    LQuery.SQL.Text :=
      'SELECT ALAD_VALOR FROM ALIQUOTA_AD_VALOREM_SERVICO ' +
      'WHERE ALAD_TBTO_ID = :tributo_id ' +
      'AND ALAD_CLTR_ID = :classificacao_id ' +
      'AND ALAD_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (ALAD_FIM_VIGENCIA IS NULL OR ALAD_FIM_VIGENCIA >= :data_ocorr) ' +
      'ORDER BY ALAD_INICIO_VIGENCIA DESC LIMIT 1';

    LQuery.ParamByName('tributo_id').AsInteger := ATributoID;
    LQuery.ParamByName('classificacao_id').AsString := AClassificacaoID;
    LQuery.ParamByName('data_ocorr').AsDate := AData;

    try
      LQuery.Open;
      if not LQuery.Eof then
      begin
        LValor := LQuery.FieldByName('ALAD_VALOR').AsFloat;
        if (LValor >= 0) and (LValor <= 100) then
          Result := TRTCDecimalUtil.DeTexto(DoubleParaTextoDecimal(LValor))
        else
          raise EAliquotaNaoEncontrada.Create('Fixa', FormatDateTime('yyyy-mm-dd', AData), AClassificacaoID);
      end
      else
        raise EAliquotaNaoEncontrada.Create('Fixa', FormatDateTime('yyyy-mm-dd', AData), AClassificacaoID);
      LQuery.Close;
    except
      on E: EAliquotaNaoEncontrada do
        raise;
      on E: Exception do
        raise EAliquotaNaoEncontrada.Create('Fixa', FormatDateTime('yyyy-mm-dd', AData), AClassificacaoID);
    end;
  finally
    LQuery.Free;
  end;
end;

{ Obtém alíquota nominal informada no item - paridade com obterAliquotaNominal Java }
function TCalculoCbsIbs.ObterAliquotaNominal(const ATributo: string): TRTCDecimal;
begin
  if ATributo = 'CBS' then
    Result := FOperacao.AliquotaNominalCBS
  else if ATributo = 'IBS_ESTADUAL' then
    Result := FOperacao.AliquotaNominalIBSUF
  else if ATributo = 'IBS_MUNICIPAL' then
    Result := FOperacao.AliquotaNominalIBSMun
  else
    Result := TRTCDecimalUtil.Zero;
end;

{ Verifica se expressão usa a variável 'aliquota' - paridade com expressaoUsaAliquota Java }
function TCalculoCbsIbs.ExpressaoUsaAliquota(const AExpressao: string): Boolean;
var
  LExpressao: string;
  LPosicao: Integer;
  LInicio: Integer;
  LChar: Char;
begin
  Result := False;
  LExpressao := LowerCase(Trim(AExpressao));
  LPosicao := Pos('aliquota', LExpressao);
  while LPosicao > 0 do
  begin
    LInicio := LPosicao - 1;
    Result := True;
    if LInicio > 0 then
    begin
      LChar := LExpressao[LInicio];
      if ((LChar >= 'a') and (LChar <= 'z')) or
         ((LChar >= '0') and (LChar <= '9')) or (LChar = '_') then
        Result := False;
    end;

    if Result then
    begin
      LInicio := LPosicao + Length('aliquota');
      if LInicio <= Length(LExpressao) then
      begin
        LChar := LExpressao[LInicio];
        if ((LChar >= 'a') and (LChar <= 'z')) or
           ((LChar >= '0') and (LChar <= '9')) or (LChar = '_') then
          Result := False;
      end;
    end;

    if Result then
      Exit;

    LPosicao := Pos('aliquota', LExpressao, LPosicao + Length('aliquota'));
  end;
end;

{ Avalia a expressão de alíquota do tratamento tributário. O motor Delphi
  trabalha com alíquotas em percentual, enquanto as constantes Java de
  monofasia são frações; por isso as constantes são convertidas para a mesma
  unidade usada por CalcularValores. }
function TCalculoCbsIbs.AvaliarExpressaoAliquota(
  const AExpressao: string;
  const AAliquota: TRTCDecimal): TRTCDecimal;
var
  LVariaveis: TDictionary<string, TRTCDecimal>;
  LZero: TRTCDecimal;
  LCem: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);
  LVariaveis := TDictionary<string, TRTCDecimal>.Create;
  try
    LVariaveis.Add('aliquota', AAliquota);
    LVariaveis.Add('quantidade', FOperacao.Quantidade);
    LVariaveis.Add('percentualReducao',
      TRTCDecimalUtil.Dividir(FOperacao.PercentualReducao, LCem));
    LVariaveis.Add('aliquotaPadraoOuReferencia', AAliquota);
    LVariaveis.Add('aliquotaReferencia', AAliquota);
    LVariaveis.Add('aliquotaAdValorem', LZero);
    LVariaveis.Add('aliquotaAdRem', LZero);
    LVariaveis.Add('ajuste', LZero);
    LVariaveis.Add('redutor', LZero);
    LVariaveis.Add('pRedutorCompraGov', LZero);
    LVariaveis.Add('aliquotaAdRemPrincipal',
      TRTCDecimalUtil.DeTexto('79.25'));
    LVariaveis.Add('aliquotaAdRemSecundaria',
      TRTCDecimalUtil.DeTexto('19.22'));
    LVariaveis.Add('variacaoPontoPercentual',
      TRTCDecimalUtil.DeInteiro(5));
    LVariaveis.Add('pBio', TRTCDecimalUtil.Dividir(
      TRTCDecimalUtil.DeInteiro(30), LCem));
    LVariaveis.Add('percentualDiferimento',
      TRTCDecimalUtil.Dividir(FOperacao.PercentualDiferimento, LCem));
    Result := TRTCAvaliadorExpressao.Avaliar(AExpressao, LVariaveis);
  finally
    LVariaveis.Free;
  end;
end;

{ Busca tratamento tributário da classificação - retorna expressão de alíquota }
function TCalculoCbsIbs.BuscarTratamentoTributario(const ACClassTrib: string;
  const AData: TDateTime): string;
var
  LQuery: TFDQuery;
begin
  Result := '';

  if (FConexao = nil) or not FConexao.Connected or
     (Trim(ACClassTrib) = '') then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text :=
      'SELECT TRTR.TRTR_EXPRESSAO_ALIQUOTA ' +
      'FROM CLASSIFICACAO_TRIBUTARIA CLTR ' +
      'INNER JOIN TRATAMENTO_CLASSIFICACAO TRCL ON TRCL.TRCL_CLTR_ID = CLTR.CLTR_ID ' +
      'INNER JOIN TRATAMENTO_TRIBUTARIO TRTR ON TRTR.TRTR_ID = TRCL.TRCL_TRTR_ID ' +
      'WHERE CLTR.CLTR_CD = :classificacao ' +
      'AND CLTR.CLTR_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (CLTR.CLTR_FIM_VIGENCIA IS NULL OR CLTR.CLTR_FIM_VIGENCIA >= :data_ocorr) ' +
      'AND TRCL.TRCL_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (TRCL.TRCL_FIM_VIGENCIA IS NULL OR TRCL.TRCL_FIM_VIGENCIA >= :data_ocorr) ' +
      'AND TRTR.TRTR_INICIO_VIGENCIA <= :data_ocorr ' +
      'AND (TRTR.TRTR_FIM_VIGENCIA IS NULL OR TRTR.TRTR_FIM_VIGENCIA >= :data_ocorr) ' +
      'ORDER BY TRCL.TRCL_INICIO_VIGENCIA DESC LIMIT 1';
    LQuery.ParamByName('classificacao').AsString := ACClassTrib;
    LQuery.ParamByName('data_ocorr').AsDate := AData;

    try
      LQuery.Open;
      if not LQuery.Eof then
        Result := LQuery.FieldByName('TRTR_EXPRESSAO_ALIQUOTA').AsString;
      LQuery.Close;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Busca classificação tributária - retorna tipo de alíquota }
function TCalculoCbsIbs.BuscarClassificacaoTributaria(const AIdClassificacao: string): string;
var
  LQuery: TFDQuery;
begin
  Result := 'Padrão'; { default }

  if (FConexao = nil) or not FConexao.Connected or (AIdClassificacao = '') then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text :=
      'SELECT CLTR_TIPO_ALIQUOTA FROM CLASSIFICACAO_TRIBUTARIA ' +
      'WHERE CLTR_CD = :codigo';
    LQuery.ParamByName('codigo').AsString := AIdClassificacao;

    try
      LQuery.Open;
      if not LQuery.Eof then
        Result := LQuery.FieldByName('CLTR_TIPO_ALIQUOTA').AsString;
      LQuery.Close;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ ============================================================
  TCalculoImpostoSeletivo - Cálculo de IS
  ============================================================ }

{ O cálculo do IS passou a ser feito pelo núcleo compartilhado uRTCCalculoIS.pas
  (paridade com o motor oficial Java). A implementação anterior consultava a
  tabela IMPOSTO_SELETIVO_FIS, que não existe mais na base V0066: a consulta
  falhava e o "except" devolvia "IS não aplicável" silenciosamente, zerando o
  imposto de todos os itens tributados pelo IS. }
function TCalculoImpostoSeletivo.CalcularNucleoIS: TResultadoIS;
var
  LBase: TRTCDecimal;
begin
  { Base de cálculo informada do item (o vIS entra na base de CBS/IBS a partir
    de 2027, e não na base do próprio IS). }
  LBase := TRTCDecimalUtil.Somar(FOperacao.vProd, FOperacao.vFrete);
  LBase := TRTCDecimalUtil.Somar(LBase, FOperacao.vSeg);
  LBase := TRTCDecimalUtil.Somar(LBase, FOperacao.vOutro);
  LBase := TRTCDecimalUtil.Somar(LBase, FOperacao.vII);
  LBase := TRTCDecimalUtil.Subtrair(LBase, FOperacao.vDesc);
  Result := TCalculoIS.Calcular(FConexao, FOperacao.NCM, FOperacao.CClassTrib,
    FOperacao.DataOperacao, LBase, FOperacao.Quantidade,
    FOperacao.AliquotaNominalISAdValorem,
    FOperacao.AliquotaNominalISAdRem);
end;

procedure TCalculoImpostoSeletivo.VerificarAplicabilidadeIS(out ATemIS: Boolean);
var
  LResultado: TResultadoIS;
begin
  LResultado := CalcularNucleoIS;
  ATemIS := LResultado.TemIS;
end;

procedure TCalculoImpostoSeletivo.BuscaAliquotaIS(out AAliquota: TRTCDecimal);
var
  LResultado: TResultadoIS;
begin
  LResultado := CalcularNucleoIS;
  AAliquota := LResultado.pIS;
end;

procedure TCalculoImpostoSeletivo.AplicarReducao(
  var AAliquota: TRTCDecimal;
  var AAliquotaEfetiva: TRTCDecimal);
var
  LCem: TRTCDecimal;
begin
  AAliquotaEfetiva := AAliquota;

  // Se CST 011, aplicar redução
  if FOperacao.CST = '011' then
  begin
    if TRTCDecimalUtil.Maior(FOperacao.PercentualReducao, TRTCDecimalUtil.Zero) then
    begin
      LCem := TRTCDecimalUtil.DeInteiro(100);
      AAliquotaEfetiva := TRTCDecimalUtil.Multiplicar(AAliquota,
        TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.DeTexto('1.0'),
        TRTCDecimalUtil.Dividir(FOperacao.PercentualReducao, LCem)));
    end;
  end;
end;

function TCalculoImpostoSeletivo.Calcular: TImpostoSeletivoOutput;
var
  LResultado: TResultadoIS;
begin
  LResultado := CalcularNucleoIS;
  with Result do
  begin
    TemIS := LResultado.TemIS;
    BaseIS := LResultado.vBCIS;
    AliquotaIS := LResultado.pIS;
    AliquotaEfetiva := LResultado.pIS;
    ValorIS := LResultado.vIS;
    Aviso := LResultado.Aviso;
    Validacoes := LResultado.Validacoes;
    TemValidacao := LResultado.TemValidacao;

    if LResultado.TemIS then
      RegimeIS := 'IS: Tributação Normal'
    else
      RegimeIS := 'IS: Não Aplicável';
  end;
end;

{ ============================================================
  TCalculadoraTributosService - Serviço Principal
  ============================================================ }

constructor TCalculadoraTributosService.Create(ACaminhoDBSQLite: string = '');
begin
  inherited Create;

  FConexao := TFDConnection.Create(nil);
  ConfigurarConexaoSQLite(ACaminhoDBSQLite);

  FCalculadoraCBS := TCalculoCbsIbs.Create;
  FCalculadoraCBS.SetConexao(FConexao);

  FCalculadoraIS := TCalculoImpostoSeletivo.Create;
  FCalculadoraIS.SetConexao(FConexao);

  { Novo: Instancia o resolver automático de CST/cClassTrib }
  FCSTResolver := TCRTCSTResolver.Create(FConexao);
end;

destructor TCalculadoraTributosService.Destroy;
begin
  FCalculadoraCBS.Free;
  FCalculadoraIS.Free;
  FCSTResolver.Free;  { Novo: libera o resolver }
  FConexao.Free;
  inherited Destroy;
end;

procedure TCalculadoraTributosService.ConfigurarConexaoSQLite(ACaminhoDBSQLite: string);
var
  LVersao: string;
  LMensagem: string;
begin
  if ACaminhoDBSQLite = '' then
    ACaminhoDBSQLite := ExtractFilePath(ParamStr(0)) + 'calculadora.db';

  if not FileExists(ACaminhoDBSQLite) then
    raise EVersaoBaseInvalida.Create(
      'Base de regras: arquivo nao encontrado: ' + ACaminhoDBSQLite);

  try
    with FConexao do
    begin
      // Desconectar se já estiver conectado
      if Connected then
        Connected := False;

      // Limpar parâmetros antigos
      Params.Clear;

      // Configurar driver e banco
      DriverName := 'SQLite';
      Params.Add('Database=' + ACaminhoDBSQLite);

      // Tentar conectar
      LoginPrompt := False;
      Connected := True;
    end;
  except
    on E: Exception do
    begin
      try
        FConexao.Connected := False;
      except
        // A desconexão é apenas limpeza; o erro original será propagado.
      end;
      raise;
    end;
  end;

  if not ValidarVersaoBase(FConexao, LVersao, LMensagem) then
  begin
    FConexao.Connected := False;
    raise EVersaoBaseInvalida.Create(LMensagem);
  end;
end;

function TCalculadoraTributosService.CalcularTributos(AOperacao: TOperacaoInput): TTributosCompletos;
var
  LResultadoCBS: TCbsIbsOutput;
  LResultadoIS: TImpostoSeletivoOutput;
begin
  Result := Default(TTributosCompletos);
  Result.RegimeTributacao := 'Regime tributario nao informado';
  Result.PossuiIS := 'N';

  if AOperacao.regimeTributario = 'CBS_IBS_IS' then
  begin
    ValidarOperacaoCBSIBS(AOperacao);

    // Configurar operação nas calculadoras
    FCalculadoraCBS.SetParametros(AOperacao);
    FCalculadoraIS.SetParametros(AOperacao);

    // Calcular CBS/IBS
    LResultadoCBS := FCalculadoraCBS.Calcular;

    // Calcular IS
    LResultadoIS := FCalculadoraIS.Calcular;

    // Montar resultado completo
    with Result do
    begin
      CBS := LResultadoCBS;
      ISS := LResultadoIS;

      // Total = CBS + IBS-UF + IBS-MUN + IS
      TotalTributos := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Somar(
          TRTCDecimalUtil.Somar(
            TRTCDecimalUtil.Somar(LResultadoCBS.ValorCBS, LResultadoCBS.ValorIBSUF),
            LResultadoCBS.ValorIBSMun),
          LResultadoIS.ValorIS), 2);

      // Flag POSSUI_IS
      if LResultadoIS.TemIS then
        PossuiIS := 'S'
      else
        PossuiIS := 'N';

      // Regime completo
      RegimeTributacao := LResultadoCBS.Regime;
      if LResultadoIS.TemIS then
        RegimeTributacao := RegimeTributacao + ' | ' + LResultadoIS.RegimeIS;
    end;
  end
  else if AOperacao.regimeTributario = 'SIMPLES' then
  begin
    // *** LOGICA DE SIMPLES NACIONAL ***
    // LResultadoCBS := TCbsIbsOutput.Create; // Usar DTOs de saída (ou criar um novo)
    // LResultadoIS := TImpostoSeletivoOutput.Create;
    // Montar o resultado com os valores de Simples Nacional.
    // ATENCAO: A lógica e as alíquotas dependem das regras fornecidas.
    Result := Default(TTributosCompletos);
    Result.RegimeTributacao := 'Simples Nacional';
    Result.PossuiIS := 'N';
  end
  else if AOperacao.regimeTributario = 'MEI' then
  begin
    // *** LOGICA DE MEI ***
    // Montar o resultado com as regras do MEI (geralmente alíquota única fixa).
    Result := Default(TTributosCompletos);
    Result.RegimeTributacao := 'MEI';
    Result.PossuiIS := 'N';
  end;
end;

{ Executa as validações de entrada e CBS/IBS antes do cálculo. A primeira
  reprovação é convertida em EValidacaoReforma, preservando o código e a
  mensagem da regra fiscal. }
procedure TCalculadoraTributosService.ValidarOperacaoCBSIBS(
  const AOperacao: TOperacaoInput);
var
  LParametrosEntrada: TParametrosValidacaoEntrada;
  LParametrosCbsIbs: TParametrosValidacaoCbsIbs;
  LValidacoes: TValidacoesReforma;
  LTpDoc: Integer;
  LData: TDateTime;
begin
  LValidacoes := nil;
  LTpDoc := StrToIntDef(Trim(AOperacao.tipoDocumento), 0);
  LData := AOperacao.DataOperacao;
  if LData = 0 then
    LData := Date;

  LParametrosEntrada.CST := AOperacao.CST;
  LParametrosEntrada.CClassTrib := AOperacao.CClassTrib;
  LParametrosEntrada.NCM := AOperacao.NCM;
  LParametrosEntrada.NBS := AOperacao.NBS;
  LParametrosEntrada.Data := LData;
  LParametrosEntrada.UF := AOperacao.Estado;
  LParametrosEntrada.Municipio := AOperacao.Municipio;
  LParametrosEntrada.TpDoc := LTpDoc;

  if (not TCalculoIS.ValidarEntradaOperacao(FConexao,
    LParametrosEntrada, LValidacoes)) and
    (Length(LValidacoes) > 0) then
    raise EValidacaoReforma.Create(
      LValidacoes[0].Codigo, LValidacoes[0].Mensagem);

  LValidacoes := nil;
  LParametrosCbsIbs.CST := AOperacao.CST;
  LParametrosCbsIbs.CClassTrib := AOperacao.CClassTrib;
  LParametrosCbsIbs.NCM := AOperacao.NCM;
  LParametrosCbsIbs.NBS := AOperacao.NBS;
  LParametrosCbsIbs.DataStr := FormatDateTime('yyyy-mm-dd',
    LData);
  LParametrosCbsIbs.Ano := YearOf(LData);
  LParametrosCbsIbs.AliquotaCbsInformada :=
    AOperacao.AliquotaNominalCBS > TRTCDecimalUtil.Zero;
  LParametrosCbsIbs.AliquotaIbsEstadualInformada :=
    AOperacao.AliquotaNominalIBSUF > TRTCDecimalUtil.Zero;
  LParametrosCbsIbs.AliquotaIbsMunicipalInformada :=
    AOperacao.AliquotaNominalIBSMun > TRTCDecimalUtil.Zero;
  LParametrosCbsIbs.AliquotaISAdValoremInformada :=
    AOperacao.AliquotaNominalISAdValorem > TRTCDecimalUtil.Zero;
  LParametrosCbsIbs.AliquotaISAdRemInformada :=
    AOperacao.AliquotaNominalISAdRem > TRTCDecimalUtil.Zero;

  if (not TCalculoIS.ValidarCbsIbs(FConexao,
    LParametrosCbsIbs, LValidacoes)) and
    (Length(LValidacoes) > 0) then
    raise EValidacaoReforma.Create(
      LValidacoes[0].Codigo, LValidacoes[0].Mensagem);
end;

{ ============================================================
  NOVOS MÉTODOS INTERNOS PARA API SIMPLIFICADA
  ============================================================ }

{ Resolve CST e cClassTrib automaticamente se estiverem vazios
  Retorna False se houver erro de validação }
function TCalculadoraTributosService.ResolverCSTeClassTribSeNecessario(var AOperacao: TOperacaoInput): Boolean;
var
  LResultado: TCSTClassTribResolvido;
begin
  Result := True;

  { Se CST e cClassTrib já estão preenchidos, não precisa resolver }
  if (Trim(AOperacao.CST) <> '') and (Trim(AOperacao.CClassTrib) <> '') then
    Exit;

  { Validações mínimas para auto-resolução }
  if Trim(AOperacao.NCM) = '' then
  begin
    Result := False;
    Exit;
  end;

  if AOperacao.Estado = '' then
  begin
    Result := False;
    Exit;
  end;

  if AOperacao.CRT = 0 then
  begin
    Result := False;
    Exit;
  end;

  { Para Simples Nacional, TpSimples é obrigatório }
  if (AOperacao.CRT = 1) or (AOperacao.CRT = 2) then
  begin
    if (AOperacao.TpSimples < 1) or (AOperacao.TpSimples > 3) then
    begin
      Result := False;
      Exit;
    end;
  end;

  { Chama o resolver automático }
  LResultado := FCSTResolver.ResolverCSTeClassTrib(
    AOperacao.NCM,
    AOperacao.CRT,
    AOperacao.TpSimples,
    AOperacao.Estado,
    AOperacao.Municipio,
    AOperacao.DataOperacao,
    AOperacao.TipoOperacao
  );

  if LResultado.CST = '' then
  begin
    Result := False;
    Exit;
  end;

  { Preenche na operação se estavam vazios }
  if Trim(AOperacao.CST) = '' then
    AOperacao.CST := LResultado.CST;

  if Trim(AOperacao.CClassTrib) = '' then
    AOperacao.CClassTrib := LResultado.CClassTrib;

  { Armazena informações de resolução para debug/retorno }
  AOperacao.regimeTributario := 'CBS_IBS_IS';  { Força regime normal para cálculo }
end;

{ Cálculo interno que usa a API simplificada }
function TCalculadoraTributosService.CalcularTributosSimplificadoInterno(const AOperacao: TOperacaoInput): TTributosCompletos;
var
  LOperacao: TOperacaoInput;
  LSimplesInput: TSimplesNacionalInput;
  LSimplesOutput: TSimplesNacionalOutput;
  LResultadoCBS: TCbsIbsOutput;
  LResultadoIS: TImpostoSeletivoOutput;
begin
  Result := Default(TTributosCompletos);
  Result.RegimeTributacao := 'Regime tributario nao informado';
  Result.PossuiIS := 'N';

  LOperacao := AOperacao;

  { Auto-resolve CST/cClassTrib se necessário }
  if not ResolverCSTeClassTribSeNecessario(LOperacao) then
  begin
    Result.RegimeTributacao := 'ERRO: Falha na auto-resolução de CST/cClassTrib';
    Exit;
  end;

  { Roteamento por CRT }
  case LOperacao.CRT of
    1, 2: { Simples Nacional / Simples Excesso Sublimite }
    begin
      { Usa o Adapter do Simples Nacional }
      LSimplesInput := Default(TSimplesNacionalInput);
      LSimplesInput.NCM := LOperacao.NCM;
      LSimplesInput.ValorOperacao := LOperacao.vProd;
      LSimplesInput.CRT := LOperacao.CRT;
      LSimplesInput.TpSimples := LOperacao.TpSimples;
      LSimplesInput.UF := LOperacao.Estado;
      LSimplesInput.Municipio := LOperacao.Municipio;
      LSimplesInput.DataOperacao := LOperacao.DataOperacao;
      LSimplesInput.TipoOperacao := LOperacao.TipoOperacao;
      LSimplesInput.AliquotaISInformada := LOperacao.AliquotaNominalISAdValorem;

      LSimplesOutput := TRTCSimplesNacionalAdapter.Calcular(LSimplesInput);

      if not LSimplesOutput.Sucesso then
      begin
        Result.RegimeTributacao := 'ERRO Simples: ' + LSimplesOutput.Mensagem;
        Exit;
      end;

      { Montar resultado no formato TTributosCompletos }
      Result.CBS := Default(TCbsIbsOutput);
      Result.CBS.ValorCBS := TRTCDecimalUtil.Zero;
      Result.CBS.ValorIBSUF := TRTCDecimalUtil.Zero;
      Result.CBS.ValorIBSMun := TRTCDecimalUtil.Zero;
      Result.CBS.AliquotaCBS := TRTCDecimalUtil.Zero;
      Result.CBS.AliquotaIBSUF := TRTCDecimalUtil.Zero;
      Result.CBS.AliquotaIBSMun := TRTCDecimalUtil.Zero;
      Result.CBS.BaseCalculo := LOperacao.vProd;
      Result.CBS.Regime := Format('Simples Nacional (%s)', [ObterDescricaoTpSimples(LOperacao.TpSimples)]);

      Result.ISS := Default(TImpostoSeletivoOutput);
      Result.ISS.ValorIS := LSimplesOutput.ValorIS;
      Result.ISS.AliquotaIS := LSimplesOutput.AliquotaIS;
      Result.ISS.AliquotaEfetiva := LSimplesOutput.AliquotaIS;
      Result.ISS.BaseIS := LOperacao.vProd;
      Result.ISS.TemIS := LSimplesOutput.ISDevido;

      Result.TotalTributos := TRTCDecimalUtil.Arredondar(LSimplesOutput.ValorIS, 2);
      Result.PossuiIS := 'N';
      if LSimplesOutput.ISDevido then
        Result.PossuiIS := 'S';
      Result.RegimeTributacao := Result.CBS.Regime;
      if LSimplesOutput.ISDevido then
        Result.RegimeTributacao := Result.RegimeTributacao + ' | IS';
    end;

    3: { Regime Normal (CBS/IBS/IS) }
    begin
      ValidarOperacaoCBSIBS(LOperacao);

      { Configurar operação nas calculadoras }
      FCalculadoraCBS.SetParametros(LOperacao);
      FCalculadoraIS.SetParametros(LOperacao);

      { Calcular CBS/IBS }
      LResultadoCBS := FCalculadoraCBS.Calcular;

      { Calcular IS }
      LResultadoIS := FCalculadoraIS.Calcular;

      { Montar resultado completo }
      with Result do
      begin
        CBS := LResultadoCBS;
        ISS := LResultadoIS;

        { Total = CBS + IBS-UF + IBS-MUN + IS }
        TotalTributos := TRTCDecimalUtil.Arredondar(
          TRTCDecimalUtil.Somar(
            TRTCDecimalUtil.Somar(
              TRTCDecimalUtil.Somar(LResultadoCBS.ValorCBS, LResultadoCBS.ValorIBSUF),
              LResultadoCBS.ValorIBSMun),
            LResultadoIS.ValorIS), 2);

        { Flag POSSUI_IS }
        if LResultadoIS.TemIS then
          PossuiIS := 'S'
        else
          PossuiIS := 'N';

        { Regime completo }
        RegimeTributacao := LResultadoCBS.Regime;
        if LResultadoIS.TemIS then
          RegimeTributacao := RegimeTributacao + ' | ' + LResultadoIS.RegimeIS;
      end;
    end;
    else
    begin
      Result.RegimeTributacao := Format('CRT inválido: %d', [LOperacao.CRT]);
    end;
  end;
end;

{ ============================================================
  API PÚBLICA SIMPLIFICADA
  ============================================================ }

{ Nova API: Recebe apenas os parâmetros essenciais e auto-resolve o resto }
function TCalculadoraTributosService.CalcularTributosSimplificado(
  const ANCM: string;
  const AValor: TRTCDecimal;
  const ACRT: Integer;
  const ATpSimples: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime): TTributosCompletos;
begin
  Result := CalcularTributosSimplificado(ANCM, AValor, ACRT, ATpSimples,
    AUF, AMunicipio, AData, 0, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TCalculadoraTributosService.CalcularTributosSimplificado(
  const ANCM: string;
  const AValor: TRTCDecimal;
  const ACRT: Integer;
  const ATpSimples: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  const ATipoOperacao: Integer): TTributosCompletos;
begin
  Result := CalcularTributosSimplificado(ANCM, AValor, ACRT, ATpSimples,
    AUF, AMunicipio, AData, ATipoOperacao, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero);
end;

function TCalculadoraTributosService.CalcularTributosSimplificado(
  const ANCM: string;
  const AValor: TRTCDecimal;
  const ACRT: Integer;
  const ATpSimples: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  const ATipoOperacao: Integer;
  const AAliquotaNominalCBS: TRTCDecimal): TTributosCompletos;
begin
  Result := CalcularTributosSimplificado(ANCM, AValor, ACRT, ATpSimples,
    AUF, AMunicipio, AData, ATipoOperacao, AAliquotaNominalCBS,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero);
end;

function TCalculadoraTributosService.CalcularTributosSimplificado(
  const ANCM: string;
  const AValor: TRTCDecimal;
  const ACRT: Integer;
  const ATpSimples: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  const ATipoOperacao: Integer;
  const AAliquotaNominalCBS: TRTCDecimal;
  const AAliquotaNominalIBSUF: TRTCDecimal): TTributosCompletos;
begin
  Result := CalcularTributosSimplificado(ANCM, AValor, ACRT, ATpSimples,
    AUF, AMunicipio, AData, ATipoOperacao, AAliquotaNominalCBS,
    AAliquotaNominalIBSUF, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero);
end;

function TCalculadoraTributosService.CalcularTributosSimplificado(
  const ANCM: string;
  const AValor: TRTCDecimal;
  const ACRT: Integer;
  const ATpSimples: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  const ATipoOperacao: Integer;
  const AAliquotaNominalCBS: TRTCDecimal;
  const AAliquotaNominalIBSUF: TRTCDecimal;
  const AAliquotaNominalIBSMun: TRTCDecimal): TTributosCompletos;
begin
  Result := CalcularTributosSimplificado(ANCM, AValor, ACRT, ATpSimples,
    AUF, AMunicipio, AData, ATipoOperacao, AAliquotaNominalCBS,
    AAliquotaNominalIBSUF, AAliquotaNominalIBSMun, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero);
end;

function TCalculadoraTributosService.CalcularTributosSimplificado(
  const ANCM: string;
  const AValor: TRTCDecimal;
  const ACRT: Integer;
  const ATpSimples: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  const ATipoOperacao: Integer;
  const AAliquotaNominalCBS: TRTCDecimal;
  const AAliquotaNominalIBSUF: TRTCDecimal;
  const AAliquotaNominalIBSMun: TRTCDecimal;
  const AAliquotaNominalISAdValorem: TRTCDecimal): TTributosCompletos;
begin
  Result := CalcularTributosSimplificado(ANCM, AValor, ACRT, ATpSimples,
    AUF, AMunicipio, AData, ATipoOperacao, AAliquotaNominalCBS,
    AAliquotaNominalIBSUF, AAliquotaNominalIBSMun,
    AAliquotaNominalISAdValorem, TRTCDecimalUtil.Zero);
end;

function TCalculadoraTributosService.CalcularTributosSimplificado(
  const ANCM: string;
  const AValor: TRTCDecimal;
  const ACRT: Integer;           { 1=Simples Nacional, 2=Simples Excesso, 3=Regime Normal }
  const ATpSimples: Integer;     { 1=ME, 2=EPP, 3=MEI (obrigatório se CRT=1 ou 2) }
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  const ATipoOperacao: Integer;  { 0=VendaComum, 1=Devolucao, etc. }
  const AAliquotaNominalCBS: TRTCDecimal;
  const AAliquotaNominalIBSUF: TRTCDecimal;
  const AAliquotaNominalIBSMun: TRTCDecimal;
  const AAliquotaNominalISAdValorem: TRTCDecimal;
  const AAliquotaNominalISAdRem: TRTCDecimal): TTributosCompletos;
var
  LOperacao: TOperacaoInput;
begin
  LOperacao := Default(TOperacaoInput);

  with LOperacao do
  begin
    NCM := ANCM;
    vProd := AValor;
    CRT := ACRT;
    TpSimples := ATpSimples;
    Estado := AUF;
    Municipio := AMunicipio;
    DataOperacao := AData;
    TipoOperacao := ATipoOperacao;

    { Alíquotas nominais informadas (prevalência sobre banco) }
    AliquotaNominalCBS := AAliquotaNominalCBS;
    AliquotaNominalIBSUF := AAliquotaNominalIBSUF;
    AliquotaNominalIBSMun := AAliquotaNominalIBSMun;
    AliquotaNominalISAdValorem := AAliquotaNominalISAdValorem;
    AliquotaNominalISAdRem := AAliquotaNominalISAdRem;
  end;

  Result := CalcularTributosSimplificadoInterno(LOperacao);
end;

function TCalculadoraTributosService.CalcularTributosParaItem(
  ANCM: string;
  AEstado: string;
  AMunicipio: Integer;
  AValor: TRTCDecimal;
  ACST: string;
  ACClassTrib: string;
  AData: TDateTime): TTributosCompletos;
begin
  Result := CalcularTributosParaItem(ANCM, AEstado, AMunicipio, AValor,
    ACST, ACClassTrib, AData, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TCalculadoraTributosService.CalcularTributosParaItem(
  ANCM: string;
  AEstado: string;
  AMunicipio: Integer;
  AValor: TRTCDecimal;
  ACST: string;
  ACClassTrib: string;
  AData: TDateTime;
  AFrete: TRTCDecimal;
  ASeguro: TRTCDecimal;
  AOutros: TRTCDecimal;
  ADesconto: TRTCDecimal;
  AII: TRTCDecimal;
  AIS: TRTCDecimal;
  { W3.1 - Alíquotas nominais informadas (prevalência sobre banco) }
  AAliquotaNominalCBS: TRTCDecimal;
  AAliquotaNominalIBSUF: TRTCDecimal;
  AAliquotaNominalIBSMun: TRTCDecimal;
  AAliquotaNominalISAdValorem: TRTCDecimal;
  AAliquotaNominalISAdRem: TRTCDecimal): TTributosCompletos;
var
  LOperacao: TOperacaoInput;
begin
  if AData = 0 then
    AData := Now;

  LOperacao := Default(TOperacaoInput);  { zera todos os componentes não informados }

  with LOperacao do
  begin
    NCM := ANCM;
    Estado := AEstado;
    Municipio := AMunicipio;
    vProd := AValor;
    vFrete := AFrete;
    vSeg := ASeguro;
    vOutro := AOutros;
    vDesc := ADesconto;
    vII := AII;
    vIS := AIS;
    CST := ACST;
    CClassTrib := ACClassTrib;
    regimeTributario := 'CBS_IBS_IS';
    DataOperacao := AData;
    PercentualReducao := TRTCDecimalUtil.Zero;
    PercentualDiferimento := TRTCDecimalUtil.Zero;
    { W3.1 - Alíquotas nominais informadas }
    AliquotaNominalCBS := AAliquotaNominalCBS;
    AliquotaNominalIBSUF := AAliquotaNominalIBSUF;
    AliquotaNominalIBSMun := AAliquotaNominalIBSMun;
    AliquotaNominalISAdValorem := AAliquotaNominalISAdValorem;
    AliquotaNominalISAdRem := AAliquotaNominalISAdRem;
  end;

  Result := CalcularTributos(LOperacao);
end;

{ === SOBRECARGA NOVA: CalcularTributosParaItem com CRT/SIMPLES === }
{ Permite chamada simplificada apenas com NCM, Valor, CRT, TpSimples (se Simples), UF, Município, Data }
function TCalculadoraTributosService.CalcularTributosParaItem(
  ANCM: string;
  AValor: TRTCDecimal;
  ACRT: Integer;
  ATpSimples: Integer;
  AUF: string;
  AMunicipio: Integer;
  AData: TDateTime): TTributosCompletos;
begin
  Result := CalcularTributosParaItem(ANCM, AValor, ACRT, ATpSimples, AUF,
    AMunicipio, AData, 0, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TCalculadoraTributosService.CalcularTributosParaItem(
  ANCM: string;
  AValor: TRTCDecimal;
  ACRT: Integer;           { 1=Simples Nacional, 2=Simples Excesso, 3=Regime Normal }
  ATpSimples: Integer;     { 1=ME, 2=EPP, 3=MEI (obrigatório se CRT=1 ou 2) }
  AUF: string;
  AMunicipio: Integer;
  AData: TDateTime;
  ATipoOperacao: Integer;
  AFrete: TRTCDecimal;
  ASeguro: TRTCDecimal;
  AOutros: TRTCDecimal;
  ADesconto: TRTCDecimal;
  AII: TRTCDecimal;
  AIS: TRTCDecimal;
  { W3.1 - Alíquotas nominais informadas (prevalência sobre banco) }
  AAliquotaNominalCBS: TRTCDecimal;
  AAliquotaNominalIBSUF: TRTCDecimal;
  AAliquotaNominalIBSMun: TRTCDecimal;
  AAliquotaNominalISAdValorem: TRTCDecimal;
  AAliquotaNominalISAdRem: TRTCDecimal): TTributosCompletos;
var
  LOperacao: TOperacaoInput;
begin
  if AData = 0 then
    AData := Now;

  LOperacao := Default(TOperacaoInput);

  with LOperacao do
  begin
    NCM := ANCM;
    vProd := AValor;
    vFrete := AFrete;
    vSeg := ASeguro;
    vOutro := AOutros;
    vDesc := ADesconto;
    vII := AII;
    vIS := AIS;
    Estado := AUF;
    Municipio := AMunicipio;
    DataOperacao := AData;
    TipoOperacao := ATipoOperacao;
    CRT := ACRT;
    TpSimples := ATpSimples;
    { W3.1 - Alíquotas nominais informadas }
    AliquotaNominalCBS := AAliquotaNominalCBS;
    AliquotaNominalIBSUF := AAliquotaNominalIBSUF;
    AliquotaNominalIBSMun := AAliquotaNominalIBSMun;
    AliquotaNominalISAdValorem := AAliquotaNominalISAdValorem;
    AliquotaNominalISAdRem := AAliquotaNominalISAdRem;
  end;

  Result := CalcularTributosSimplificadoInterno(LOperacao);
end;

function TCalculadoraTributosService.GetStatusConexao: Boolean;
begin
  Result := (FConexao <> nil) and FConexao.Connected;
end;

function TCalculadoraTributosService.BuscaAliquotaPadraoDebug(
  AEstado: string;
  AMunicipio: Integer;
  AData: TDateTime;
  out AAliquota: Double;
  out AOrigem: string
): Boolean;
var
  LQuery: TFDQuery;
  LDataStr: string;
begin
  Result := False;
  AAliquota := 0;
  AOrigem := 'NENHUMA';

  if (FConexao = nil) or not FConexao.Connected then
  begin
    AOrigem := 'CONEXÃO FALHOU';
    Exit;
  end;

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := FConexao;

      { Converter data para string no formato SQLite (YYYY-MM-DD) }
      LDataStr := FormatDateTime('yyyy-mm-dd', AData);

      // Tentativa 1: Nível Municipal
      if AMunicipio > 0 then
      begin
        LQuery.SQL.Text :=
          'SELECT ALPA_VALOR FROM ALIQUOTA_PADRAO ' +
          'WHERE ALPA_MUNI_CD = :municipio ' +
          'AND ALPA_INICIO_VIGENCIA <= :data_ocorr ' +
          'AND (ALPA_FIM_VIGENCIA IS NULL OR ALPA_FIM_VIGENCIA >= :data_ocorr) ' +
          'ORDER BY ALPA_INICIO_VIGENCIA DESC LIMIT 1';

        LQuery.ParamByName('municipio').AsInteger := AMunicipio;
        LQuery.ParamByName('data_ocorr').AsDate := AData;  { AsDate: binding nativo de data }

        LQuery.Open;
        if not LQuery.Eof then
        begin
          AAliquota := LQuery.FieldByName('ALPA_VALOR').AsFloat;
          AOrigem := Format('BANCO (MUNICIPAL: %d)', [AMunicipio]);
          Result := True;
          LQuery.Close;
          Exit;
        end;
        LQuery.Close;
      end;

      // Tentativa 2: Nível Estado
      if AEstado <> '' then
      begin
        LQuery.SQL.Text :=
          'SELECT ALPA_VALOR FROM ALIQUOTA_PADRAO AP ' +
          'INNER JOIN UF ON AP.ALPA_UF_CD = UF.UF_CD ' +
          'WHERE UF.UF_SIGLA = :estado ' +
          'AND AP.ALPA_MUNI_CD IS NULL ' +
          'AND AP.ALPA_INICIO_VIGENCIA <= :data_ocorr ' +
          'AND (AP.ALPA_FIM_VIGENCIA IS NULL OR AP.ALPA_FIM_VIGENCIA >= :data_ocorr) ' +
          'ORDER BY AP.ALPA_INICIO_VIGENCIA DESC LIMIT 1';

        LQuery.ParamByName('estado').AsString := AEstado;
        LQuery.ParamByName('data_ocorr').AsDate := AData;  { AsDate: binding nativo de data }

        LQuery.Open;
        if not LQuery.Eof then
        begin
          AAliquota := LQuery.FieldByName('ALPA_VALOR').AsFloat;
          AOrigem := Format('BANCO (ESTADO: %s)', [AEstado]);
          Result := True;
          LQuery.Close;
          Exit;
        end;
        LQuery.Close;
      end;

      // Tentativa 3: Nível União
      LQuery.SQL.Text :=
        'SELECT ALPA_VALOR FROM ALIQUOTA_PADRAO ' +
        'WHERE ALPA_MUNI_CD IS NULL AND ALPA_UF_CD IS NULL ' +
        'AND ALPA_INICIO_VIGENCIA <= :data_ocorr ' +
        'AND (ALPA_FIM_VIGENCIA IS NULL OR ALPA_FIM_VIGENCIA >= :data_ocorr) ' +
        'ORDER BY ALPA_INICIO_VIGENCIA DESC LIMIT 1';

      LQuery.ParamByName('data_ocorr').AsDate := AData;  { AsDate: binding nativo de data }

      LQuery.Open;
      if not LQuery.Eof then
      begin
        AAliquota := LQuery.FieldByName('ALPA_VALOR').AsFloat;
        AOrigem := 'BANCO (UNIÃO)';
        Result := True;
      end
      else
      begin
        AOrigem := 'NÃO ENCONTRADO NO BANCO';
      end;
      LQuery.Close;

    except
      on E: Exception do
      begin
        AOrigem := 'ERRO: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    LQuery.Free;
  end;
end;

function TCalculadoraTributosService.TestarConexaoBanco(out AStatusMsg: string): Boolean;
var
  LQuery: TFDQuery;
  LAliquota: Double;
begin
  Result := False;
  AStatusMsg := '';

  // Verificar se FConexao existe
  if FConexao = nil then
  begin
    AStatusMsg := 'ERRO: FConexao é NULL';
    Exit;
  end;

  // Verificar se está conectado
  if not FConexao.Connected then
  begin
    AStatusMsg := 'ERRO: Conexão não está ativa (Connected = False)';
    Exit;
  end;

  // Tentar executar uma query simples
  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := FConexao;
      LQuery.SQL.Text := 'SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA WHERE ALRE_TBTO_ID = 2 LIMIT 1';
      LQuery.Open;

      if not LQuery.Eof then
      begin
        LAliquota := LQuery.FieldByName('ALRE_VALOR').AsFloat;
        AStatusMsg := Format('✓ SUCESSO: Banco conectado. Valor teste = %.2f', [LAliquota]);
        Result := True;
      end
      else
      begin
        AStatusMsg := 'AVISO: Conexão OK mas nenhum registro encontrado na tabela';
        Result := True;
      end;
      LQuery.Close;
    except
      on E: Exception do
      begin
        AStatusMsg := 'ERRO ao executar query: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    LQuery.Free;
  end;
end;

function TCalculadoraTributosService.ObterDescricaoTpSimples(ATpSimples: Integer): string;
begin
  case ATpSimples of
    1: Result := 'ME';
    2: Result := 'EPP';
    3: Result := 'MEI';
    else Result := 'Desconhecido';
  end;
end;

end.
