unit uIntegracaoNFeReforma;

{
  Unit de Integração de Reforma Tributária em NFe
  
  Responsável por:
  - Calcular CBS, IBS e IS para NFes
  - Preencher as tags de reforma no XML da NFe
  - Gerenciar a estrutura de IBSCBS e itens
}

interface

uses
  System.SysUtils,
  System.Classes,
  System.DateUtils,
  System.Math,
  Data.DB,
  FireDAC.Comp.Client,
  uRTCCalculoIS,
  uRTCValidacoes,
  uRTCDecimal;

type
  { ===== ENUMERAÇÕES ===== }
  
  { Tipo de Operação para seleção de cClassTrib }
  { Os cClassTrib são estruturados em séries:
    - 000x: Venda comum / Fornecimento inicial / Consumo do fabricante
    - 100x: Exportação
    - 200x: Remessas / Transferências / Processamento / Devoluções comuns
    - 300x: Devoluções com documento fiscal do adquirente
    - 400x: Fornecimento com fim específico de exportação
    - 500x: Reserved
    - 510x-520x: Operações sujeitas a diferimento
    - 600x: Regimes especiais (bagagens, remessas internacionais)
  }
  TTipoOperacao = (
    toVendaComum = 0,              { Venda comum ao consumidor final (000x) }
    toDevolucao = 1,               { Devolução de mercadoria (300x) }
    toRemessaProcessamento = 2,    { Remessa para processamento/industrialização (200x/510x com diferimento) }
    toRetencaoTributo = 3,         { Operação com retenção de tributo (200x) }
    toExportacao = 4,              { Exportação (100x) }
    toFornecimentoExportacao = 5,  { Fornecimento com fim de exportação (400x) }
    toRegimeEspecial = 6           { Regimes especiais (600x) }
  );

  { ===== ENUMERAÇÃO DE REGIME TRIBUTÁRIO (CRT) ===== }
  { Conforme Java SERPRO RTC: OpcaoSimplesNacional
    NAO_OPTANTE=1, MEI=2, OPTANTE_ME_EPP=3, OPTANTE_PENDENTE=4 }
  TCodigoRegimeTributario = (
    CRT_NAO_OPTANTE = 1,    { 1 = Não Optante }
    CRT_MEI = 2,            { 2 = Microempreendedor Individual }
    CRT_OPTANTE_ME_EPP = 3, { 3 = Optante ME/EPP }
    CRT_OPTANTE_PENDENTE = 4 { 4 = Optante Pendente }
  );

  { ===== ENUMERAÇÃO DE TIPO DE ENTE GOVERNAMENTAL (Compra Governamental) ===== }
  { Conforme Java: TipoEnteGovernamental
    1 = União, 2 = Estado, 3 = Distrito Federal, 4 = Município,
    5 = Consórcio Público, 6 = Comitê Gestor do IBS }
  TTipoEnteGovernamental = (
    teUniao = 1,                 { 1 = União }
    teEstado = 2,                { 2 = Estado }
    teDistritoFederal = 3,       { 3 = Distrito Federal }
    teMunicipio = 4,             { 4 = Município }
    teConsorcioPublico = 5,      { 5 = Consórcio Público }
    teComiteGestorIBS = 6        { 6 = Comitê Gestor do IBS }
  );

  { Parametros complementares para o fluxo completo de NFe.
    Mantem o DTO simplificado de operacao inalterado e agrupa os dados
    fiscais e as opcoes avancadas aceitas pelo integrador. }
  TNFeOpcoesAvancadas = record
    CFOP: string;
    Quantidade: TRTCDecimal;
    CRT: TCodigoRegimeTributario;
    TpDoc: Integer;
    TipoEnteGov: TTipoEnteGovernamental;
    CompraGov: Boolean;
    EstornoCredito: Boolean;
    AjusteCompetencia: Boolean;

    class function Padrao: TNFeOpcoesAvancadas; static;
  end;

  { ===== ENUMERAÇÃO DE INDICADOR DE AJUSTE DE COMPETÊNCIA (W4.2) ===== }
  { Conforme Java: AjusteCompetenciaDomain
    1 = Crédito (diferimento de crédito para apuração futura)
    2 = Débito (antecipação de débito de competência anterior) }
  TIndicadorAjuste = (
    iaCredito = 1,    { 1 = Crédito - diferir crédito }
    iaDebito = 2      { 2 = Débito - antecipar débito }
  );
  
  { ===== ESTRUTURAS DE SUPORTE (Conforme Java CbsIbsOutput) ===== }
  
  { Estrutura para Reducao de Aliquota (ReducaoAliquota.java) }
  TReducaoAliquota = record
    pRedAliq: TRTCDecimal;               { Percentual de reducao de aliquota (%) }
    pAliqEfet: TRTCDecimal;              { Aliquota efetiva apos reducao (%) }
  end;

  { Estrutura para Diferimento (Diferimento.java) }
  TDiferimento = record
    pDif: TRTCDecimal;                   { Percentual de diferimento (%) }
    vDif: TRTCDecimal;                   { Valor diferido (R$) }
  end;

  { Estrutura para Etapa de Monofasia (GrupoEtapaMonofasiaOutput.java) }
  TGrupoEtapaMonofasia = record
    quantidade: TRTCDecimal;             { Quantidade tributada }
    aliquotaAdRem: TRTCDecimal;          { Aliquota ad rem (%) }
    valor: TRTCDecimal;                  { Valor do tributo (R$) }
    aliquotaAdRemCBS: TRTCDecimal;       { Aliquota ad rem da CBS (%) }
    aliquotaAdRemIBS: TRTCDecimal;       { Aliquota ad rem do IBS (%) }
    valorCBS: TRTCDecimal;               { Valor da CBS (R$) }
    valorIBS: TRTCDecimal;               { Valor do IBS (R$) }
  end;

  { Estrutura para Monofasia Completa (GrupoMonofasiaOutput.java) }
  TGrupoMonofasia = record
    tributoMonofasico: TGrupoEtapaMonofasia;
    tributoSujeitoRetencao: TGrupoEtapaMonofasia;
    tributoRetido: TGrupoEtapaMonofasia;
    tributoDiferido: TGrupoEtapaMonofasia;

    procedure Clear;
  end;

  { Estrutura para Tributacao Regular (TributacaoRegularOutput.java) }
  TTributacaoRegular = record
    cst: String;                      { Codigo da situacao tributaria }
    cClassTrib: String;               { Codigo da classificacao tributaria }
    baseCalculo: TRTCDecimal;            { Base de calculo (R$) }
    aliquotaEfetiva: TRTCDecimal;        { Aliquota efetiva (%) }
    tributoDevido: TRTCDecimal;          { Tributo devido (R$) }

    procedure Clear;
  end;

  { Estrutura de dados CBS/IBS/IS para preenchimento completo em NFe }
  TIBSCBSNFe = record
    { Identificadores e CST }
    CST: String;                      { cst000, cst200, etc }
    cClassTrib: String;               { 000001, etc }

    { Valores base }
    vBC: TRTCDecimal;                    { Valor base de calculo }
    quantidade: TRTCDecimal;             { Quantidade (para calculos ad rem) }

    { CBS - Contribuicao sobre Bens e Servicos }
    AliquotaCBS: TRTCDecimal;
    ValorCBS: TRTCDecimal;
    pRedAliqCBS: TRTCDecimal;            { Percentual de reducao }
    pAliqEfetCBS: TRTCDecimal;           { Aliquota efetiva }
    vDifCBS: TRTCDecimal;                { Diferencial }
    vDevTribCBS: TRTCDecimal;            { Devolucao de tributo }
    pDifCBS: TRTCDecimal;                { Percentual de diferimento CBS (%) }
    vDifCBS_Diferido: TRTCDecimal;       { Valor diferido CBS (R$) }

    { IBS - UF }
    AliquotaIBSUF: TRTCDecimal;
    ValorIBSUF: TRTCDecimal;
    pRedAliqIBSUF: TRTCDecimal;
    pAliqEfetIBSUF: TRTCDecimal;
    vDifIBSUF: TRTCDecimal;
    vDevTribIBSUF: TRTCDecimal;
    pDifIBSUF: TRTCDecimal;              { Percentual de diferimento IBS-UF (%) }
    vDif_DifIBSUF: TRTCDecimal;          { Valor diferido IBS-UF (R$) }

    { IBS - Municipio }
    AliquotaIBSMun: TRTCDecimal;
    ValorIBSMun: TRTCDecimal;
    pRedAliqIBSMun: TRTCDecimal;
    pAliqEfetIBSMun: TRTCDecimal;
    vDifIBSMun: TRTCDecimal;
    vDevTribIBSMun: TRTCDecimal;
    pDifIBSMun: TRTCDecimal;             { Percentual de diferimento IBS-Mun (%) }
    vDif_DifIBSMun: TRTCDecimal;         { Valor diferido IBS-Mun (R$) }

    { IS - Imposto Seletivo }
    ValorIS: TRTCDecimal;
    AliquotaIS: TRTCDecimal;             { Aliquota ad valorem do IS (%) }
    vBCIS: TRTCDecimal;
    AliquotaISAdRem: TRTCDecimal;        { Aliquota ad rem do IS (valor por unidade) }
    qTribIS: TRTCDecimal;                { Quantidade tributavel (ad rem) }
    uTribIS: string;                  { Unidade de medida da aliquota ad rem (ex.: 'VN') }
    CSTIS: string;                    { Situacao tributaria do IS (ex.: '000') }
    cClassTribIS: string;             { Classificacao tributaria do IS (ex.: '000001') }
    TemIS: Boolean;                   { Incidencia de IS no item }
    AvisoIS: string;                  { Aviso do calculo de IS (falha nao fatal) }
    ValidacoesIS: TValidacoesReforma; { Validacoes reprovadas do IS (paridade com o Java) }
    TemValidacaoIS: Boolean;          { Ha validacao reprovada de IS no item }

    { Flags de presença dos grupos do XML (F7): resolvidas por banco
      (SITUACAO_TRIBUTARIA.SITR_IND_*) e por dados do item, nunca por
      heuristica de prefixo de cClassTrib. }
    TemCalculoIBSCBS: Boolean;        { CST exige gIBSCBS (SITR_IND_GIBSCBS) }
    TemMonofasia: Boolean;            { CST é monofasico (SITR_IND_GIBSCBSMONO) }
    TemReducao: Boolean;              { CST permite gRed (SITR_IND_GRED) }
    TemDiferimento: Boolean;          { CST permite gDif (SITR_IND_GDIF) }
    TemTribRegular: Boolean;          { Ha tributacao regular com valor devido }
    TemCompraGov: Boolean;            { Compra governamental (fase futura) }
    TemEstornoCredito: Boolean;     { Estorno de crédito (W4.3) }
    TemAjusteCompetencia: Boolean;  { Ajuste de competência (W4.2) }
    IndicadorAjuste: Integer;       { 1=Crédito, 2=Débito, 0=sem ajuste }
    ValorAjusteCBS: TRTCDecimal;    { Ajuste de competência da CBS (R$) }
    ValorAjusteIBSUF: TRTCDecimal;  { Ajuste de competência do IBS-UF (R$) }
    ValorAjusteIBSMun: TRTCDecimal; { Ajuste de competência do IBS-Mun (R$) }
    ValorAjusteIBS: TRTCDecimal;    { Ajuste total do IBS (R$) }

    { Totalizadores }
    TotalIBS: TRTCDecimal;
    TotalCBS: TRTCDecimal;
    TotalTributos: TRTCDecimal;
    vNFeTot: TRTCDecimal;                { Valor total da NF com todos os impostos }

    { Credito Presumido }
    cCredPres: Integer;               { Codigo do credito presumido (gCredPresOper) }
    vCredPresIBS: TRTCDecimal;
    vCredPresCondSusIBS: TRTCDecimal;    { CondSusIBS }
    vCredPresCBS: TRTCDecimal;
    vCredPresCondSusCBS: TRTCDecimal;    { CondSusCBS }

    { Transferencia de Credito (gTransfCred) }
    TransfCredIBS: TRTCDecimal;          { vIBS do gTransfCred }
    TransfCredCBS: TRTCDecimal;          { vCBS do gTransfCred }

    { Mono (Operacoes Monofasicas) }
    vIBSMono: TRTCDecimal;
    vCBSMono: TRTCDecimal;
    vIBSMonoReten: TRTCDecimal;
    vCBSMonoReten: TRTCDecimal;
    vIBSMonoRet: TRTCDecimal;
    vCBSMonoRet: TRTCDecimal;

    { Estorno de Credito }
    vIBSEstCred: TRTCDecimal;
    vCBSEstCred: TRTCDecimal;
    
    { Estruturas de Suporte (conforme CbsIbsOutput.java) }
    reducaoCBS: TReducaoAliquota;
    reducaoIBSUF: TReducaoAliquota;
    reducaoIBSMun: TReducaoAliquota;
    
    diferimentoCBS: TDiferimento;
    diferimentoIBSUF: TDiferimento;
    diferimentoIBSMun: TDiferimento;
    
    grupoMonofasia: TGrupoMonofasia;
    
    tributacaoRegularCBS: TTributacaoRegular;
    tributacaoRegularIBSUF: TTributacaoRegular;
    tributacaoRegularIBSMun: TTributacaoRegular;
    
    { Memoria de Calculo }
    memoriaCalculo: String;

    { Fator de transicao (origem vs destino) }
    FatorOrigem: Double;
    FatorDestino: Double;
    ValorOrigemAplicado: TRTCDecimal;
    
    { Indicadores }
    indDoacao: Integer;               { 0=não doação, 1=sim }
    NCMIsCestaBasica: Boolean;        { NCM pertence à cesta básica (redução 100%) }
    CRT: Integer;                     { Código de Regime Tributário: 1=Não Optante, 2=MEI, 3=Optante ME/EPP, 4=Optante Pendente }

    procedure Clear;
  end;

  { Integrador de Reforma Tributária para NFe }
  TIntegradorNFeReforma = class(TObject)
  private
    FConnection: TFDConnection;
    procedure ValidarOpcoesAvancadas(const AOpcoes: TNFeOpcoesAvancadas);

    { Data de referência para os filtros de vigência das consultas ao banco.
      Usa a data do fato gerador (AData) quando informada; sem ela, mantém o
      comportamento anterior (a data corrente). }
    function DataVigencia(AData: TDateTime): string;
    { Flag SITR_IND_* da SITUACAO_TRIBUTARIA do CST para o tributo 2
      (CBS/IBS) na data de vigência - regras de presença dos grupos do
      XML da Reforma Tributária (paridade Java F7). }
    function CSTFlagSituacaoTributaria(const ACST, ACampo: string;
      AData: TDateTime): Boolean;
  public
    constructor Create(AConnection: TFDConnection = nil);
    destructor Destroy; override;

      { Metodos de Calculo Privados }
    procedure CalcularValores(
      AValor: TRTCDecimal;
      AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal;
      ACRT: Integer;
      AData: TDateTime;
      AcClassTrib: string;
      AUF: string;
      out AResult: TIBSCBSNFe
    );

    { Metodos de suporte para estruturas complexas (Java CbsIbsOutput) }
    procedure PopularReducaoAliquota(
      AAliquotaNominal, APercentualReducao: TRTCDecimal;
      out AReducao: TReducaoAliquota
    );

    procedure PopularDiferimento(
      AValor: TRTCDecimal;
      AAliquota, APercentualDiferimento: TRTCDecimal;
      out ADiferimento: TDiferimento
    );

    procedure PopularMonofasia(
      ACst: String;
      AValor: TRTCDecimal;
      AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal;
      out AMonofasia: TGrupoMonofasia
    );

    procedure PopularTributacaoRegular(
      ACst, ACClassTrib: String;
      ABaseCalculo, AAliquotaEfetiva, ATributoDevido: TRTCDecimal;
      out ATributacao: TTributacaoRegular
    );

    { Busca percentual de reducao de aliquota no banco por cClassTrib
      AData: data do fato gerador usada no filtro de vigencia (0 = data atual) }
    function ObterPercentualReducaoPorClassTrib(AcClassTrib: string; ATributoId: Integer; AData: TDateTime = 0): TRTCDecimal;

    { Passo 8: Credito Presumido de Operacao (gCredPresOper) }
    procedure CalcularCredPresOper(
      AValor: TRTCDecimal;
      AcClassTrib: string;
      ANCM: string;
      var AResult: TIBSCBSNFe
    );


    { Busca percentual de reducao considerando UF (para casos especificos por estado) }
    function ObterPercentualReducaoPorClassTribEUF(AcClassTrib: string; AUF: string; ATributoId: Integer; AData: TDateTime = 0): TRTCDecimal;

    { Obtem percentual de diferimento conforme cClassTrib (classificacoes 51x tem diferimento) }
    function ObterPercentualDiferimento(AcClassTrib: string; AData: TDateTime = 0): TRTCDecimal;

    { ===== COMPRA GOVERNAMENTAL (W4.1) ===== }
    { Busca o redutor de compra governamental vigente na data do fato gerador }
    function ObterRedutorCompraGov(AData: TDateTime = 0): TRTCDecimal;

    { Busca o percentual de transferência de CBS vigente na data do fato gerador }
    function ObterPercentualTransferenciaCBS(AData: TDateTime = 0): TRTCDecimal;

    { Calcula a tributação de Compra Governamental (rateio União/Estado/Município)
      Conforme Java: TributacaoCompraGovernamentalDomain.getValoresEfetivos()
      tpEnteGov: tipo do ente que realizou a compra (1=União, 2=Estado, 3=DF, 4=Município, 5=Consórcio, 6=Comitê)
      pTransferenciaCBS: percentual de transferência da CBS (ex: 25.00 = 25%)
      AData: data do fato gerador para verificar vigência (2027+) }
    function CalcularCompraGovernamental(
      AValor: TRTCDecimal;
      AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal;
      ARedutor: TRTCDecimal;
      ATipoEnteGov: TTipoEnteGovernamental;
      ATransferenciaCBS: TRTCDecimal;
      AData: TDateTime;
      out AValorEfetCBS, AValorEfetIBSUF, AValorEfetIBSMun: TRTCDecimal;
      out AAliqEfetCBS, AAliqEfetIBSUF, AAliqEfetIBSMun: TRTCDecimal
    ): Boolean;

    { ===== ESTORNO DE CREDITO (W4.3) ===== }
    { Busca a configuração de estorno de crédito vigente na data do fato gerador
      Tabela: ESTORNO_CREDITO_CONFIG (ECCF_VALOR_IBS, ECCF_VALOR_CBS, ECCF_INICIO_VIGENCIA, ECCF_FIM_VIGENCIA) }
    function ObterConfigEstornoCredito(AData: TDateTime = 0): Boolean;

    { Calcula o estorno de crédito conforme Java EstornoCreditoDomain + EstornoCreditoAccumulator
      Acumulador imutável: regras por CST/cClassTrib, base de cálculo, percentuais de estorno
      Retorna True se estorno se aplica, False caso contrário }
    function CalcularEstornoCredito(
      AValor: TRTCDecimal;
      AcClassTrib: string;
      ACST: string;
      AData: TDateTime;
      out AValorIBSEstCred, AValorCBSEstCred: TRTCDecimal
    ): Boolean;

    { ===== AJUSTE DE COMPETÊNCIA (W4.2) ===== }
    { Busca a configuração de ajuste de competência vigente na data do fato gerador
      Tabela: AJUSTE_COMPETENCIA_CONFIG (ACFC_MES_OPERACAO, ACFC_MES_APURACAO, ACFC_PCT_CREDITO_CBS,
      ACFC_PCT_CREDITO_IBSUF, ACFC_PCT_CREDITO_IBSMUN, ACFC_INICIO_VIGENCIA, ACFC_FIM_VIGENCIA) }
    function ObterConfigAjusteCompetencia(AData: TDateTime = 0): Boolean;

    { Calcula o ajuste de competência conforme Java AjusteCompetenciaDomain
      Regra: se mês operação ≠ mês apuração → diferir crédito / ajustar base
      Retorna True se ajuste se aplica, False caso contrário }
    function CalcularAjusteCompetencia(
      AValor: TRTCDecimal;
      AcClassTrib: string;
      ACST: string;
      AData: TDateTime;
      out AValorCBSAjuste, AValorIBSUFAjuste, AValorIBSMunAjuste: TRTCDecimal;
      out AIndicadorAjuste: Integer
    ): Boolean;

    { Buscar CST e cClassTrib automaticamente pelo NCM }
    { Buscar CST e cClassTrib automaticamente pelo NCM }
    { Novo parâmetro opcional ACFOP: se fornecido, usa CFOP em vez de TTipoOperacao }
    { AData: data do fato gerador usada no filtro de vigência da classificação
      (0 = data atual). Sem isso, uma nota de 2027 emitida em 2026 não encontraria
      a classificação vigente. }
    { Mantém retrocompatibilidade - chamadas antigas funcionam normalmente }
    procedure ObterCSTeClassTribPorNCM(
      ANCM: string;
      ATipoOperacao: TTipoOperacao;
      out ACSTeClassTrib: TIBSCBSNFe;
      ACFOP: string = ''; { Novo: Código CFOP opcional }
      AData: TDateTime = 0 { Data do fato gerador (vigência) }
    );

    { Função auxiliar: Obter ORDER BY baseado em CFOP }
    { Mapeia CFOP para série de cClassTrib (ex: 5102 → 51x, 1000 → 000x) }
    function ObterOrderByPorCFOP(ACFOP: string): string;

    { Buscar aliquotas do banco de dados }
    procedure ObterAliquotasDoDb(
      out AAliquotaCBS: TRTCDecimal;
      out AAliquotaIBSUF: TRTCDecimal;
      out AAliquotaIBSMun: TRTCDecimal;
      AData: TDateTime = 0
    );

    { Calcula CBS/IBS/IS e retorna estrutura com todos os dados }
    { ACRT fica no final para preservar a compatibilidade posicional das chamadas
      existentes (o parametro foi deslocado de posicao para nao quebrar quem ja
      chama com 7 argumentos: AValor, AAliquotaCBS, AAliquotaIBSUF,
      AAliquotaIBSMun, AValorIS, AData, AUsarBancoDados) }
    function CalcularNFe(
      AValor: TRTCDecimal;
      AAliquotaCBS: TRTCDecimal ;
      AAliquotaIBSUF: TRTCDecimal ;
      AAliquotaIBSMun: TRTCDecimal ;
      AValorIS: TRTCDecimal ;
      AData: TDateTime = 0;
      AUsarBancoDados: Boolean = True;
      ACRT: TCodigoRegimeTributario = CRT_NAO_OPTANTE
    ): TIBSCBSNFe; overload;
    function CalcularNFe(AValor: TRTCDecimal): TIBSCBSNFe; overload;
    function CalcularNFe(AValor, AAliquotaCBS: TRTCDecimal): TIBSCBSNFe; overload;
    function CalcularNFe(AValor, AAliquotaCBS, AAliquotaIBSUF: TRTCDecimal): TIBSCBSNFe; overload;
    function CalcularNFe(AValor, AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal): TIBSCBSNFe; overload;

    { Fluxo completo com parametros complementares agrupados. Estas rotinas
      delegam ao mesmo nucleo usado pelas assinaturas posicionais existentes. }
    function CalcularNFeCompletoComOpcoes(
      ANCM: string;
      AUF: string;
      ACidade: Integer;
      AValor: TRTCDecimal;
      ATipoOperacao: TTipoOperacao;
      AData: TDateTime;
      const AOpcoes: TNFeOpcoesAvancadas
    ): TIBSCBSNFe; overload;
    function CalcularNFeCompletoComOpcoes(
      ANCM: string;
      AUF: string;
      ACidade: Integer;
      AvProd, AvFrete, AvSeg, AvOutro, AvII, AvDesc: TRTCDecimal;
      ATipoOperacao: TTipoOperacao;
      AData: TDateTime;
      const AOpcoes: TNFeOpcoesAvancadas
    ): TIBSCBSNFe; overload;

    { Calcula NFe buscando tudo do banco: CST, cClassTrib, aliquotas por NCM, UF, Cidade e Data }
    { Chamada unica e automatica - Padrao CTE }
    { AQuantidade: quantidade tributavel do item (usada na aliquota ad rem do IS) }
    { ACRT e AQuantidade ficam no final (posicao 9 e 8) para preservar a
      compatibilidade posicional das chamadas de producao existentes, que passam
      apenas: NCM, UF, Cidade, Valor, TipoOperacao, Data, CFOP }
    { ATpDoc: tipo do documento fiscal (55 = NF-e, 65 = NFC-e). Quando
      informado (> 0), as validacoes do IS que dependem do tipo do documento
      sao aplicadas e a primeira reprovada interrompe o calculo com
      EValidacaoReforma (paridade com o Java). Quando nao informado (0),
      nenhuma validacao desse tipo e aplicada - o Java tambem nao valida
      o tipo do documento nesse caso. }
    { W4.1 - Compra Governamental: novos parâmetros opcionais para compra governamental
      ATipoEnteGov: tipo do ente que realizou a compra (1=União, 2=Estado, 3=DF, 4=Município, 5=Consórcio, 6=Comitê)
      ACompraGov: flag indicando se é compra governamental (quando True, busca redutor e aplica rateio)
      W4.3 - Estorno de Crédito: novos parâmetros opcionais
      AEstornoCredito: flag indicando se há estorno de crédito (quando True, busca config e aplica cálculo)
      W4.2 - Ajuste de Competência: novos parâmetros opcionais
      AAjusteCompetencia: flag indicando se há ajuste de competência (quando True, busca config e aplica cálculo)
    }
    function CalcularNFeCompleto(
      ANCM: string;
      AUF: string;
      ACidade: Integer;
      AValor: TRTCDecimal;
      ATipoOperacao: TTipoOperacao;
      AData: TDateTime;
      ACFOP: string;  { Novo parametro: CFOP opcional para mapeamento }
      AQuantidade: TRTCDecimal ; { Quantidade tributavel do item (usada no ad rem do IS) }
      ACRT: TCodigoRegimeTributario = CRT_NAO_OPTANTE;
      ATpDoc: Integer = 0;
      ATipoEnteGov: TTipoEnteGovernamental = teUniao;
      ACompraGov: Boolean = False;
      AEstornoCredito: Boolean = False;
      AAjusteCompetencia: Boolean = False
    ): TIBSCBSNFe; overload;
    function CalcularNFeCompleto(
      ANCM: string;
      AUF: string;
      ACidade: Integer;
      AValor: TRTCDecimal;
      ATipoOperacao: TTipoOperacao = toVendaComum;
      AData: TDateTime = 0;
      ACFOP: string = ''
    ): TIBSCBSNFe; overload;

    { Passo 9: Overload com base de calculo composta (conforme BaseCalculoUnificadaInput do Java) }
    { vBC = vProd + vFrete + vSeg + vOutro + vII + vIS - vDesc }
    { ATpDoc: ver o comentario do overload anterior. }
    { W4.1 - Compra Governamental: novos parâmetros opcionais
      W4.3 - Estorno de Crédito: novos parâmetros opcionais
      W4.2 - Ajuste de Competência: novos parâmetros opcionais }
    function CalcularNFeCompleto(
      ANCM: string;
      AUF: string;
      ACidade: Integer;
      AvProd, AvFrete, AvSeg, AvOutro, AvII, AvDesc: TRTCDecimal;
      ATipoOperacao: TTipoOperacao;
      AData: TDateTime;
      ACFOP: string;
      AQuantidade: TRTCDecimal ;
      ACRT: TCodigoRegimeTributario = CRT_NAO_OPTANTE;
      ATpDoc: Integer = 0;
      ATipoEnteGov: TTipoEnteGovernamental = teUniao;
      ACompraGov: Boolean = False;
      AEstornoCredito: Boolean = False;
      AAjusteCompetencia: Boolean = False
    ): TIBSCBSNFe; overload;
    function CalcularNFeCompleto(
      ANCM: string;
      AUF: string;
      ACidade: Integer;
      AvProd, AvFrete, AvSeg, AvOutro, AvII, AvDesc: TRTCDecimal;
      ATipoOperacao: TTipoOperacao = toVendaComum;
      AData: TDateTime = 0;
      ACFOP: string = ''
    ): TIBSCBSNFe; overload;

    { Valida as regras de negocio do Imposto Seletivo do item sem interromper
      o fluxo: devolve as validacoes reprovadas (paridade com as validacoes do
      motor Java). Nao lanca excecao - use o metodo acima (com ATpDoc
      informado) quando o comportamento reprovador for desejado.
      ATpDoc: tipo do documento fiscal (55 = NF-e, 65 = NFC-e; 0 = nao informado). }
    function ValidarItemIS(
      ANCM: string;
      AData: TDateTime;
      ATpDoc: Integer;
      AQuantidade: TRTCDecimal;
      AUnidade: string = '';
      AGrupoISInformado: Boolean = True
    ): TValidacoesReforma;

    { Com busca automatica de CST e cClassTrib pelo NCM }
    function CalcularNFeComNCM(
      ANCM: string;
      AValor: TRTCDecimal;
      AAliquotaCBS: TRTCDecimal ;
      AAliquotaIBSUF: TRTCDecimal ;
      AAliquotaIBSMun: TRTCDecimal ;
      AValorIS: TRTCDecimal ;
      AData: TDateTime = 0;
      AUsarBancoDados: Boolean = True;
      ACRT: TCodigoRegimeTributario = CRT_NAO_OPTANTE
    ): TIBSCBSNFe; overload;
    function CalcularNFeComNCM(ANCM: string; AValor: TRTCDecimal): TIBSCBSNFe; overload;
    function CalcularNFeComNCM(ANCM: string; AValor, AAliquotaCBS: TRTCDecimal): TIBSCBSNFe; overload;
    function CalcularNFeComNCM(ANCM: string; AValor, AAliquotaCBS, AAliquotaIBSUF: TRTCDecimal): TIBSCBSNFe; overload;
    function CalcularNFeComNCM(ANCM: string; AValor, AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal): TIBSCBSNFe; overload;

    { Debug - retorna string com os valores calculados }
    function GetDebugInfo(AIBSCBSData: TIBSCBSNFe): string;

    { Retorna TODOS os 70 campos formatados para visualizacao/mapeamento }
    function ObterTodosCamposFormatados(AIBSCBSData: TIBSCBSNFe): string;

    { ===== METODOS ESPECIFICOS POR CST ===== }
    { cst000 - Operacao comum, sem isencao }
    function CalcularCST000(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe;
    function CalcularCST000ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe;

    { cst200 - Operacao com diferencial de aliquota }
    function CalcularCST200(AValor: TRTCDecimal; ADiferencialAliq: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST200(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST200ComNCM(ANCM: string; AValor: TRTCDecimal; ADiferencialAliq: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST200ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;

    { cst220 - Operacao isenta ou nao tributada }
    function CalcularCST220(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe;
    function CalcularCST220ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe;

    { cst510 - Com reducao de base de calculo }
    function CalcularCST510(AValor: TRTCDecimal; APercentualReducao: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST510(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST510ComNCM(ANCM: string; AValor: TRTCDecimal; APercentualReducao: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST510ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;

    { cst550 - Isenta de CBS com aliquota especifica de IBS }
    function CalcularCST550(AValor: TRTCDecimal; AAliquotaIBS: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST550(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST550ComNCM(ANCM: string; AValor: TRTCDecimal; AAliquotaIBS: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST550ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;

    { cst620 - Com credito presumido }
    function CalcularCST620(AValor: TRTCDecimal; APercentualCredito: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST620(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST620ComNCM(ANCM: string; AValor: TRTCDecimal; APercentualCredito: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST620ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;

    { cst800 - Com substituicao tributaria }
    function CalcularCST800(AValor: TRTCDecimal; AAliquotaSubstituicao: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST800(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST800ComNCM(ANCM: string; AValor: TRTCDecimal; AAliquotaSubstituicao: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST800ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;

    { cst810 - Com credito presumido e diferencial }
    function CalcularCST810(AValor, APercentualCredito, ADiferencial: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST810(AValor: TRTCDecimal; APercentualCredito: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST810(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST810ComNCM(ANCM: string; AValor, APercentualCredito, ADiferencial: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST810ComNCM(ANCM: string; AValor, APercentualCredito: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST810ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;

    { cst811 - Com devolucao de tributo }
    function CalcularCST811(AValor: TRTCDecimal; APercentualDevolucao: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST811(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST811ComNCM(ANCM: string; AValor: TRTCDecimal; APercentualDevolucao: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
    function CalcularCST811ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe; overload;
  end;

implementation

{ ============================================================
  TIBSCBSNFe - Métodos
  ============================================================ }

procedure TIBSCBSNFe.Clear;
var
  LZero: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;

  { Identificadores }
  CST := '';
  cClassTrib := '';
  indDoacao := 0;
  CRT := 0;
  
  { Valores base }
  vBC := LZero;
  quantidade := LZero;
  
  { CBS }
  AliquotaCBS := LZero;
  ValorCBS := LZero;
  pRedAliqCBS := LZero;
  pAliqEfetCBS := LZero;
  vDifCBS := LZero;
  vDevTribCBS := LZero;
  pDifCBS := LZero;
  vDifCBS_Diferido := LZero;
  
  { IBS-UF }
  AliquotaIBSUF := LZero;
  ValorIBSUF := LZero;
  pRedAliqIBSUF := LZero;
  pAliqEfetIBSUF := LZero;
  vDifIBSUF := LZero;
  vDevTribIBSUF := LZero;
  pDifIBSUF := LZero;
  vDif_DifIBSUF := LZero;
  
  { IBS-Mun }
  AliquotaIBSMun := LZero;
  ValorIBSMun := LZero;
  pRedAliqIBSMun := LZero;
  pAliqEfetIBSMun := LZero;
  vDifIBSMun := LZero;
  vDevTribIBSMun := LZero;
  pDifIBSMun := LZero;
  vDif_DifIBSMun := LZero;
  
  { IS }
  ValorIS := LZero;
  AliquotaIS := LZero;
  vBCIS := LZero;
  AliquotaISAdRem := LZero;
  qTribIS := LZero;
  uTribIS := '';
  CSTIS := '';
  cClassTribIS := '';
  TemIS := False;
  AvisoIS := '';
  ValidacoesIS := nil;
  TemValidacaoIS := False;

  { Flags de presença dos grupos do XML (F7) }
  TemCalculoIBSCBS := False;
  TemMonofasia := False;
  TemReducao := False;
  TemDiferimento := False;
  TemTribRegular := False;
  TemCompraGov := False;
  TemEstornoCredito := False;
  TemAjusteCompetencia := False;
  IndicadorAjuste := 0;
  ValorAjusteCBS := LZero;
  ValorAjusteIBSUF := LZero;
  ValorAjusteIBSMun := LZero;
  ValorAjusteIBS := LZero;

  { Totalizadores }
  TotalIBS := LZero;
  TotalCBS := LZero;
  TotalTributos := LZero;
  vNFeTot := LZero;
  
  { Crédito Presumido }
  vCredPresIBS := LZero;
  vCredPresCondSusIBS := LZero;
  vCredPresCBS := LZero;
  vCredPresCondSusCBS := LZero;
  
  { Mono }
  vIBSMono := LZero;
  vCBSMono := LZero;
  vIBSMonoReten := LZero;
  vCBSMonoReten := LZero;
  vIBSMonoRet := LZero;
  vCBSMonoRet := LZero;
  
  { Estorno }
  vIBSEstCred := LZero;
  vCBSEstCred := LZero;
  TemEstornoCredito := False;
  TemAjusteCompetencia := False;

  { Estruturas de Suporte }
  reducaoCBS.pRedAliq := LZero;
  reducaoCBS.pAliqEfet := LZero;
  reducaoIBSUF.pRedAliq := LZero;
  reducaoIBSUF.pAliqEfet := LZero;
  reducaoIBSMun.pRedAliq := LZero;
  reducaoIBSMun.pAliqEfet := LZero;
  
  diferimentoCBS.pDif := LZero;
  diferimentoCBS.vDif := LZero;
  diferimentoIBSUF.pDif := LZero;
  diferimentoIBSUF.vDif := LZero;
  diferimentoIBSMun.pDif := LZero;
  diferimentoIBSMun.vDif := LZero;
  
  grupoMonofasia.Clear;
  
  tributacaoRegularCBS.Clear;
  tributacaoRegularIBSUF.Clear;
  tributacaoRegularIBSMun.Clear;
  
  { Memória de Cálculo }
  memoriaCalculo := '';
  
  { Fatores }
  FatorOrigem := 1.0;
  FatorDestino := 0.0;
  ValorOrigemAplicado := LZero;
end;

{ ============================================================
  TGrupoMonofasia - Métodos
  ============================================================ }

procedure TGrupoMonofasia.Clear;
var
  LZero: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;
  tributoMonofasico.quantidade := LZero;
  tributoMonofasico.aliquotaAdRem := LZero;
  tributoMonofasico.valor := LZero;
  tributoMonofasico.aliquotaAdRemCBS := LZero;
  tributoMonofasico.aliquotaAdRemIBS := LZero;
  tributoMonofasico.valorCBS := LZero;
  tributoMonofasico.valorIBS := LZero;
  
  tributoSujeitoRetencao.quantidade := LZero;
  tributoSujeitoRetencao.aliquotaAdRem := LZero;
  tributoSujeitoRetencao.valor := LZero;
  tributoSujeitoRetencao.aliquotaAdRemCBS := LZero;
  tributoSujeitoRetencao.aliquotaAdRemIBS := LZero;
  tributoSujeitoRetencao.valorCBS := LZero;
  tributoSujeitoRetencao.valorIBS := LZero;
  
  tributoRetido.quantidade := LZero;
  tributoRetido.aliquotaAdRem := LZero;
  tributoRetido.valor := LZero;
  tributoRetido.aliquotaAdRemCBS := LZero;
  tributoRetido.aliquotaAdRemIBS := LZero;
  tributoRetido.valorCBS := LZero;
  tributoRetido.valorIBS := LZero;
  
  tributoDiferido.quantidade := LZero;
  tributoDiferido.aliquotaAdRem := LZero;
  tributoDiferido.valor := LZero;
  tributoDiferido.aliquotaAdRemCBS := LZero;
  tributoDiferido.aliquotaAdRemIBS := LZero;
  tributoDiferido.valorCBS := LZero;
  tributoDiferido.valorIBS := LZero;
end;

{ ============================================================
  TTributacaoRegular - Métodos
  ============================================================ }

procedure TTributacaoRegular.Clear;
var
  LZero: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;
  cst := '';
  cClassTrib := '';
  baseCalculo := LZero;
  aliquotaEfetiva := LZero;
  tributoDevido := LZero;
end;

{ ============================================================
  TIntegradorNFeReforma - Implementação
  ============================================================ }

constructor TIntegradorNFeReforma.Create(AConnection: TFDConnection = nil);
begin
  inherited Create;
  FConnection := AConnection;
end;

class function TNFeOpcoesAvancadas.Padrao: TNFeOpcoesAvancadas;
begin
  Result := Default(TNFeOpcoesAvancadas);
  Result.Quantidade := TRTCDecimalUtil.Zero;
  Result.CRT := CRT_NAO_OPTANTE;
  Result.TipoEnteGov := teUniao;
end;

destructor TIntegradorNFeReforma.Destroy;
begin
  inherited Destroy;
end;

{ ===== MÉTODOS PRIVADOS DE SUPORTE (Conforme CbsIbsOutput.java) ===== }

procedure TIntegradorNFeReforma.PopularReducaoAliquota(
  AAliquotaNominal, APercentualReducao: TRTCDecimal;
  out AReducao: TReducaoAliquota
);
var
  LZero: TRTCDecimal;
begin
  { Inicializar estrutura }
  LZero := TRTCDecimalUtil.Zero;
  AReducao.pRedAliq := LZero;
  AReducao.pAliqEfet := LZero;

  { Aliquota Efetiva = Nominal x (1 - %Reducao/100) }
  AReducao.pRedAliq := APercentualReducao;

  if TRTCDecimalUtil.Maior(APercentualReducao, LZero) then
    AReducao.pAliqEfet := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AAliquotaNominal, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, TRTCDecimalUtil.Dividir(APercentualReducao, TRTCDecimalUtil.DeInteiro(100)))), 2)
  else
    AReducao.pAliqEfet := AAliquotaNominal;
end;

procedure TIntegradorNFeReforma.PopularDiferimento(
  AValor: TRTCDecimal;
  AAliquota, APercentualDiferimento: TRTCDecimal;
  out ADiferimento: TDiferimento
);
var
  LTributoBruto, LZero: TRTCDecimal;
begin
  { Inicializar estrutura }
  LZero := TRTCDecimalUtil.Zero;
  ADiferimento.pDif := LZero;
  ADiferimento.vDif := LZero;

  { Valor Diferido = Valor x Aliquota x %Diferimento / 100 }
  ADiferimento.pDif := APercentualDiferimento;

  if TRTCDecimalUtil.Maior(APercentualDiferimento, LZero) then
  begin
    LTributoBruto := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AAliquota, TRTCDecimalUtil.DeInteiro(100))), 2);
    ADiferimento.vDif := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(LTributoBruto, TRTCDecimalUtil.Dividir(APercentualDiferimento, TRTCDecimalUtil.DeInteiro(100))), 2);
  end
  else
    ADiferimento.vDif := LZero;
end;

procedure TIntegradorNFeReforma.PopularMonofasia(
  ACst: String;
  AValor: TRTCDecimal;
  AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal;
  out AMonofasia: TGrupoMonofasia
);
var
  LZero: TRTCDecimal;
begin
  { Inicializar estrutura }
  AMonofasia.Clear;
  LZero := TRTCDecimalUtil.Zero;

  { CST 620, 800, 810, 811 possuem monofasia }
  { Popula as etapas de monofasia conforme o CST }

  { Inicia a etapa monofasica (tributo ja tributado em fase anterior) }
  AMonofasia.tributoMonofasico.quantidade := TRTCDecimalUtil.DeInteiro(1);
  AMonofasia.tributoMonofasico.aliquotaAdRem := AAliquotaCBS;
  AMonofasia.tributoMonofasico.valor := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AAliquotaCBS, TRTCDecimalUtil.DeInteiro(100))), 2);

  { Conforme o CST, popula as demais etapas }
  case StrToIntDef(ACst, 0) of
    620:
    begin
      { CST 620: Apenas tributo monofasico }
      AMonofasia.tributoSujeitoRetencao.valor := LZero;
      AMonofasia.tributoRetido.valor := LZero;
      AMonofasia.tributoDiferido.valor := LZero;
    end;

    800:
    begin
      { CST 800: Substituicao tributaria (tributo retido na etapa anterior) }
      AMonofasia.tributoSujeitoRetencao.quantidade := TRTCDecimalUtil.DeInteiro(1);
      AMonofasia.tributoSujeitoRetencao.aliquotaAdRem := AAliquotaCBS;
      AMonofasia.tributoSujeitoRetencao.valor := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AAliquotaCBS, TRTCDecimalUtil.DeInteiro(100))), 2);

      AMonofasia.tributoRetido.quantidade := TRTCDecimalUtil.DeInteiro(1);
      AMonofasia.tributoRetido.aliquotaAdRem := AAliquotaCBS;
      AMonofasia.tributoRetido.valor := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AAliquotaCBS, TRTCDecimalUtil.DeInteiro(100))), 2);
    end;

    810:
    begin
      { CST 810: Credito + Diferencial (parte diferida) }
      AMonofasia.tributoDiferido.quantidade := TRTCDecimalUtil.DeInteiro(1);
      AMonofasia.tributoDiferido.aliquotaAdRem := AAliquotaCBS;
      AMonofasia.tributoDiferido.valor := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AAliquotaCBS, TRTCDecimalUtil.DeInteiro(100))), TRTCDecimalUtil.DeTexto('0.5')), 2);
    end;

    811:
    begin
      { CST 811: Devolucao (parte devolvida) }
      AMonofasia.tributoRetido.quantidade := TRTCDecimalUtil.DeInteiro(1);
      AMonofasia.tributoRetido.aliquotaAdRem := AAliquotaCBS;
      AMonofasia.tributoRetido.valor := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AAliquotaCBS, TRTCDecimalUtil.DeInteiro(100))), 2);
    end;
  end;

  { Mantém CBS e IBS em campos separados. Os campos legados quantidade,
    aliquotaAdRem e valor permanecem como alias da etapa principal da CBS
    para não quebrar consumidores existentes. }
  AMonofasia.tributoMonofasico.aliquotaAdRemCBS :=
    AMonofasia.tributoMonofasico.aliquotaAdRem;
  AMonofasia.tributoMonofasico.aliquotaAdRemIBS := AAliquotaIBSUF;
  AMonofasia.tributoMonofasico.valorCBS :=
    AMonofasia.tributoMonofasico.valor;
  AMonofasia.tributoMonofasico.valorIBS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AValor,
      TRTCDecimalUtil.Dividir(AAliquotaIBSUF,
        TRTCDecimalUtil.DeInteiro(100))), 2);

  AMonofasia.tributoSujeitoRetencao.aliquotaAdRemCBS :=
    AMonofasia.tributoSujeitoRetencao.aliquotaAdRem;
  AMonofasia.tributoSujeitoRetencao.aliquotaAdRemIBS := AAliquotaIBSUF;
  AMonofasia.tributoSujeitoRetencao.valorCBS :=
    AMonofasia.tributoSujeitoRetencao.valor;
  AMonofasia.tributoSujeitoRetencao.valorIBS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AValor,
      TRTCDecimalUtil.Dividir(AAliquotaIBSUF,
        TRTCDecimalUtil.DeInteiro(100))), 2);

  AMonofasia.tributoRetido.aliquotaAdRemCBS :=
    AMonofasia.tributoRetido.aliquotaAdRem;
  AMonofasia.tributoRetido.aliquotaAdRemIBS := AAliquotaIBSUF;
  AMonofasia.tributoRetido.valorCBS :=
    AMonofasia.tributoRetido.valor;
  AMonofasia.tributoRetido.valorIBS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AValor,
      TRTCDecimalUtil.Dividir(AAliquotaIBSUF,
        TRTCDecimalUtil.DeInteiro(100))), 2);

  AMonofasia.tributoDiferido.aliquotaAdRemCBS :=
    AMonofasia.tributoDiferido.aliquotaAdRem;
  AMonofasia.tributoDiferido.aliquotaAdRemIBS := AAliquotaIBSUF;
  AMonofasia.tributoDiferido.valorCBS :=
    AMonofasia.tributoDiferido.valor;
  AMonofasia.tributoDiferido.valorIBS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AValor,
      TRTCDecimalUtil.Dividir(AAliquotaIBSUF,
        TRTCDecimalUtil.DeInteiro(100))), 2);
end;

procedure TIntegradorNFeReforma.PopularTributacaoRegular(
  ACst, ACClassTrib: String;
  ABaseCalculo, AAliquotaEfetiva, ATributoDevido: TRTCDecimal;
  out ATributacao: TTributacaoRegular
);
var
  LZero: TRTCDecimal;
begin
  { Inicializar estrutura }
  LZero := TRTCDecimalUtil.Zero;
  ATributacao.cst := '';
  ATributacao.cClassTrib := '';
  ATributacao.baseCalculo := LZero;
  ATributacao.aliquotaEfetiva := LZero;
  ATributacao.tributoDevido := LZero;

  { Atribuir valores }
  ATributacao.cst := ACst;
  ATributacao.cClassTrib := ACClassTrib;
  ATributacao.baseCalculo := ABaseCalculo;
  ATributacao.aliquotaEfetiva := AAliquotaEfetiva;
  ATributacao.tributoDevido := ATributoDevido;
end;

{ ============================================================ }
{ Data de referência dos filtros de vigência: data do fato gerador quando
  informada; data corrente quando não informada (comportamento anterior). }
function TIntegradorNFeReforma.DataVigencia(AData: TDateTime): string;
begin
  if AData = 0 then
    Result := FormatDateTime('YYYY-MM-DD', Now)
  else
    Result := FormatDateTime('YYYY-MM-DD', AData);
end;

{ ============================================================
  Flag SITR_IND_* da SITUACAO_TRIBUTARIA do CST (tributo 2 = CBS/IBS)
  na data de vigencia. Mesmo padrao de consulta de
  SQLConsultarSituacaoTributariaCbsIbs (uRTCCalculoIS).
  ============================================================ }
function TIntegradorNFeReforma.CSTFlagSituacaoTributaria(const ACST, ACampo: string;
  AData: TDateTime): Boolean;
var
  LQuery: TFDQuery;
  LData: string;
begin
  Result := False;

  if (FConnection = nil) or (not FConnection.Connected) then
    Exit;

  if Trim(ACST) = '' then
    Exit;

  try
    LData := DataVigencia(AData);

    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT s.' + ACampo);
      LQuery.SQL.Add('FROM SITUACAO_TRIBUTARIA s');
      LQuery.SQL.Add('JOIN TRIBUTO_SITUACAO_TRIBUTARIA tst ON tst.TRST_SITR_ID = s.SITR_ID');
      LQuery.SQL.Add('JOIN TRIBUTO t ON t.TBTO_ID = tst.TRST_TBTO_ID');
      LQuery.SQL.Add('WHERE COALESCE(s.SITR_CD, '''') = COALESCE(:cst, '''')');
      LQuery.SQL.Add('AND COALESCE(t.TBTO_ID, 0) = 2');
      LQuery.SQL.Add('AND COALESCE(:data, '''') BETWEEN COALESCE(tst.TRST_INICIO_VIGENCIA, '''') AND COALESCE(tst.TRST_FIM_VIGENCIA, :data)');
      LQuery.SQL.Add('AND COALESCE(:data, '''') BETWEEN COALESCE(s.SITR_INICIO_VIGENCIA, '''') AND COALESCE(s.SITR_FIM_VIGENCIA, :data)');
      LQuery.SQL.Add('AND COALESCE(:data, '''') BETWEEN COALESCE(t.TBTO_INICIO_VIGENCIA, '''') AND COALESCE(t.TBTO_FIM_VIGENCIA, :data)');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.ParamByName('cst').AsString := ACST;
      LQuery.ParamByName('data').AsString := LData;
      LQuery.Open;

      if not LQuery.Eof then
        Result := (LQuery.Fields[0].AsInteger = 1);

      LQuery.Close;
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
      Result := False;
  end;
end;

{ ============================================================ }
{ Busca o percentual de reducao de aliquota no banco conforme o cClassTrib }
function TIntegradorNFeReforma.ObterPercentualReducaoPorClassTrib(AcClassTrib: string; ATributoId: Integer; AData: TDateTime = 0): TRTCDecimal;
var
  LQuery: TFDQuery;
  LCltrId: Integer;
  LDataAtual: string;
  LcClassTribNormalizado: string;
  LZero: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;
  Result := LZero; { Padrao: sem reducao }

  { NORMALIZANDO: Trim para remover espacos }
  LcClassTribNormalizado := Trim(AcClassTrib);

  { A reducao e definida pelo banco (PERCENTUAL_REDUCAO por classificacao e
    tributo). Nao existe regra por prefixo de cClassTrib: o proprio banco
    registra a reducao vigente (paridade com o motor Java oficial). }
  if (FConnection = nil) or (not FConnection.Connected) then
  begin
    Result := LZero; { sem conexao, retorna sem reducao }
  end
  else
  begin
    try
      LDataAtual := DataVigencia(AData);

      { 1º Passo: Encontrar o ID da Classificacao Tributaria pelo cClassTrib }
      LQuery := TFDQuery.Create(nil);
      try
        LQuery.Connection := FConnection;
        LQuery.SQL.Clear;
        LQuery.SQL.Add('SELECT CLTR_ID FROM CLASSIFICACAO_TRIBUTARIA');
        LQuery.SQL.Add('WHERE CLTR_CD = :cClassTrib');
        LQuery.SQL.Add('LIMIT 1');
        LQuery.ParamByName('cClassTrib').AsString := LcClassTribNormalizado;
        LQuery.Open;

        if not LQuery.Eof then
        begin
          LCltrId := LQuery.FieldByName('CLTR_ID').AsInteger;
          LQuery.Close;

          { 2º Passo: Buscar o percentual de reducao }
          LQuery.SQL.Clear;
          LQuery.SQL.Add('SELECT PERE_VALOR FROM PERCENTUAL_REDUCAO');
          LQuery.SQL.Add('WHERE PERE_CLTR_ID = ' + IntToStr(LCltrId));
          LQuery.SQL.Add('AND PERE_TBTO_ID = ' + IntToStr(ATributoId));
          LQuery.SQL.Add('AND PERE_INICIO_VIGENCIA <= ''' + LDataAtual + '''');
          LQuery.SQL.Add('AND (PERE_FIM_VIGENCIA IS NULL OR PERE_FIM_VIGENCIA >= ''' + LDataAtual + ''')');
          LQuery.SQL.Add('ORDER BY PERE_INICIO_VIGENCIA DESC');
          LQuery.SQL.Add('LIMIT 1');
          LQuery.Open;

          if not LQuery.Eof then
            Result := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('PERE_VALOR').AsCurrency), 4);

          LQuery.Close;
        end
        else
        begin
          LQuery.Close;
          Result := LZero; { cClassTrib nao encontrado }
        end;
      finally
        LQuery.Free;
      end;
    except
      on E: Exception do
      begin
        { Erro na consulta - retorna sem reducao }
        Result := LZero;
      end;
    end;
  end;
end;

{ ============================================================ }

function TIntegradorNFeReforma.ObterPercentualReducaoPorClassTribEUF(AcClassTrib: string; AUF: string; ATributoId: Integer; AData: TDateTime = 0): TRTCDecimal;
var
  LQuery: TFDQuery;
  LCltrId: Integer;
  LDataAtual: string;
  LUFNormalizado: string;
  LcClassTribNormalizado: string;
  LZero: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;
  Result := LZero; { Padrao: sem reducao }

  { NORMALIZANDO PARAMETROS: Maiusculas, sem espacos }
  LUFNormalizado := UpperCase(Trim(AUF));
  LcClassTribNormalizado := Trim(AcClassTrib);

  { A reducao e definida pelo banco (PERCENTUAL_REDUCAO por classificacao e
    tributo). Nao existe regra por prefixo de cClassTrib: o proprio banco
    registra a reducao vigente (paridade com o motor Java oficial). }
  if (FConnection = nil) or (not FConnection.Connected) then
  begin
    Result := LZero; { sem conexao, retorna sem reducao }
  end
  else
  begin
    try
      LDataAtual := DataVigencia(AData);

      { 1º Passo: Encontrar o ID da Classificacao Tributaria pelo cClassTrib }
      LQuery := TFDQuery.Create(nil);
      try
        LQuery.Connection := FConnection;
        LQuery.SQL.Clear;
        LQuery.SQL.Add('SELECT CLTR_ID FROM CLASSIFICACAO_TRIBUTARIA');
        LQuery.SQL.Add('WHERE CLTR_CD = :cClassTrib');
        LQuery.SQL.Add('LIMIT 1');
        LQuery.ParamByName('cClassTrib').AsString := LcClassTribNormalizado;
        LQuery.Open;

        if not LQuery.Eof then
        begin
          LCltrId := LQuery.FieldByName('CLTR_ID').AsInteger;
          LQuery.Close;

          { 2º Passo: Buscar o percentual de reducao }
          LQuery.SQL.Clear;
          LQuery.SQL.Add('SELECT PERE_VALOR FROM PERCENTUAL_REDUCAO');
          LQuery.SQL.Add('WHERE PERE_CLTR_ID = ' + IntToStr(LCltrId));
          LQuery.SQL.Add('AND PERE_TBTO_ID = ' + IntToStr(ATributoId));
          LQuery.SQL.Add('AND PERE_INICIO_VIGENCIA <= ''' + LDataAtual + '''');
          LQuery.SQL.Add('AND (PERE_FIM_VIGENCIA IS NULL OR PERE_FIM_VIGENCIA >= ''' + LDataAtual + ''')');
          LQuery.SQL.Add('ORDER BY PERE_INICIO_VIGENCIA DESC');
          LQuery.SQL.Add('LIMIT 1');
          LQuery.Open;

          if not LQuery.Eof then
            Result := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('PERE_VALOR').AsCurrency), 4);

          LQuery.Close;
        end
        else
        begin
          LQuery.Close;
          { Regra legada (bases ate V0.0.7): 200003 no ACRE tinha 100% de
            reducao em CBS. Mantida so como fallback; nas bases novas o
            proprio PERCENTUAL_REDUCAO ja registra o valor correto. }
          if (LcClassTribNormalizado = '200003') and (LUFNormalizado = 'AC')
             and (ATributoId = 2) then
            Result := TRTCDecimalUtil.DeInteiro(100)
          else
            Result := LZero; { cClassTrib nao encontrado }
        end;
      finally
        LQuery.Free;
      end;
    except
      on E: Exception do
      begin
        { Erro na consulta - retorna sem reducao }
        Result := LZero;
      end;
    end;
  end;
end;

{ ============================================================ }
{ Obtem o percentual de diferimento conforme o cClassTrib }
{ Busca na tabela TRATAMENTO_TRIBUTARIO atraves de TRATAMENTO_CLASSIFICACAO }
function TIntegradorNFeReforma.ObterPercentualDiferimento(AcClassTrib: string; AData: TDateTime = 0): TRTCDecimal;
var
  LQuery: TFDQuery;
  LCltrId: Integer;
  LDataAtual: string;
  LPercentual: string;
  LZero: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;
  Result := LZero; { Padrao: sem diferimento }

  { EXCECAO: Serie 510x e 520x (Diferimento) - 100% de diferimento }
  if (Copy(AcClassTrib, 1, 2) = '51') or (Copy(AcClassTrib, 1, 2) = '52') then
  begin
    Result := TRTCDecimalUtil.DeInteiro(100);
    Exit;
  end;

  { Se não houver conexão, retorna sem diferimento }
  if (FConnection = nil) or (not FConnection.Connected) then
    Exit;

  try
    LDataAtual := DataVigencia(AData);

    { 1º Passo: Encontrar o ID da Classificação Tributária }
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT CLTR_ID FROM CLASSIFICACAO_TRIBUTARIA');
      LQuery.SQL.Add('WHERE CLTR_CD = :cClassTrib');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.ParamByName('cClassTrib').AsString := Trim(AcClassTrib);
      LQuery.Open;

      if LQuery.Eof then
      begin
        LQuery.Close;
        { query liberada no finally }
        Exit; { cClassTrib não encontrado }
      end;

      LCltrId := LQuery.FieldByName('CLTR_ID').AsInteger;
      LQuery.Close;

      { 2º Passo: Buscar o percentual de diferimento atraves do tratamento tributario }
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT tt.TRTR_EXPRESSAO_PERCENTUAL_DIFERIMENTO');
      LQuery.SQL.Add('FROM TRATAMENTO_CLASSIFICACAO tc');
      LQuery.SQL.Add('JOIN TRATAMENTO_TRIBUTARIO tt ON tc.TRCL_TRTR_ID = tt.TRTR_ID');
      LQuery.SQL.Add('WHERE tc.TRCL_CLTR_ID = ' + IntToStr(LCltrId));
      LQuery.SQL.Add('AND tc.TRCL_INICIO_VIGENCIA <= ''' + LDataAtual + '''');
      LQuery.SQL.Add('AND (tc.TRCL_FIM_VIGENCIA IS NULL OR tc.TRCL_FIM_VIGENCIA >= ''' + LDataAtual + ''')');
      LQuery.SQL.Add('AND tt.TRTR_EXPRESSAO_PERCENTUAL_DIFERIMENTO IS NOT NULL');
      LQuery.SQL.Add('ORDER BY tc.TRCL_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if not LQuery.Eof then
      begin
        LPercentual := LQuery.FieldByName('TRTR_EXPRESSAO_PERCENTUAL_DIFERIMENTO').AsString;
        { Converter a expressao para TRTCDecimal (esperado algo como "1.00" ou "0.60") }
        if LPercentual <> '' then
        begin
          try
            Result := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Multiplicar(TRTCDecimalUtil.DeCurrency(StrToFloat(LPercentual)), TRTCDecimalUtil.DeInteiro(100)), 4); { Converter para percentual (1.00 -> 100%) }
          except
            Result := LZero;
          end;
        end;
      end;

      LQuery.Close;
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
    begin
      { Erro na consulta - retorna sem diferimento }
      Result := LZero;
    end;
  end;
end;

{ ============================================================ }
{ COMPRA GOVERNAMENTAL (W4.1) - Implementação equivalente ao Java
  RedutorCompraGovernamentalService + TributacaoCompraGovernamentalDomain }

{ ============================================================ }
{ Busca o redutor de compra governamental vigente na data do fato gerador
  Tabela: REDUTOR_COMPRA_GOVERNAMENTAL (RCGO_VALOR, RCGO_INICIO_VIGENCIA, RCGO_FIM_VIGENCIA) }
function TIntegradorNFeReforma.ObterRedutorCompraGov(AData: TDateTime = 0): TRTCDecimal;
var
  LQuery: TFDQuery;
  LDataStr: string;
  LZero: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;
  Result := LZero;

  if (FConnection = nil) or (not FConnection.Connected) then
    Exit;

  if AData = 0 then
    AData := Now;
  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT RCGO_VALOR FROM REDUTOR_COMPRA_GOVERNAMENTAL');
      LQuery.SQL.Add('WHERE RCGO_INICIO_VIGENCIA <= ''' + LDataStr + '''');
      LQuery.SQL.Add('  AND (RCGO_FIM_VIGENCIA IS NULL OR RCGO_FIM_VIGENCIA >= ''' + LDataStr + ''')');
      LQuery.SQL.Add('ORDER BY RCGO_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if not LQuery.Eof then
        Result := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('RCGO_VALOR').AsCurrency)
      else
        Result := LZero; { Sem redutor cadastrado }
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
      Result := LZero;
  end;
end;

{ ============================================================ }
{ Busca o percentual de transferência de CBS vigente na data do fato gerador
  Tabela: TRANSFERENCIA_CBS_ENTE_GOV (TCEG_VALOR, TCEG_INICIO_VIGENCIA, TCEG_FIM_VIGENCIA) }
function TIntegradorNFeReforma.ObterPercentualTransferenciaCBS(AData: TDateTime = 0): TRTCDecimal;
var
  LQuery: TFDQuery;
  LDataStr: string;
  LZero: TRTCDecimal;
begin
  LZero := TRTCDecimalUtil.Zero;
  Result := LZero;

  if (FConnection = nil) or (not FConnection.Connected) then
    Exit;

  if AData = 0 then
    AData := Now;
  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT TCEG_VALOR FROM TRANSFERENCIA_CBS_ENTE_GOV');
      LQuery.SQL.Add('WHERE TCEG_INICIO_VIGENCIA <= ''' + LDataStr + '''');
      LQuery.SQL.Add('  AND (TCEG_FIM_VIGENCIA IS NULL OR TCEG_FIM_VIGENCIA >= ''' + LDataStr + ''')');
      LQuery.SQL.Add('ORDER BY TCEG_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if not LQuery.Eof then
        Result := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('TCEG_VALOR').AsCurrency)
      else
        Result := LZero; { Sem percentual cadastrado }
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
      Result := LZero;
  end;
end;

{ ============================================================ }
{ Busca a configuração de estorno de crédito vigente na data do fato gerador
  Tabela: ESTORNO_CREDITO_CONFIG (ECCF_VALOR_IBS, ECCF_VALOR_CBS, ECCF_PCT_IBS, ECCF_PCT_CBS,
  ECCF_CST, ECCF_CLTR, ECCF_INICIO_VIGENCIA, ECCF_FIM_VIGENCIA) }
function TIntegradorNFeReforma.ObterConfigEstornoCredito(AData: TDateTime = 0): Boolean;
var
  LQuery: TFDQuery;
  LDataStr: string;
begin
  Result := False;

  if (FConnection = nil) or (not FConnection.Connected) then
    Exit;

  if AData = 0 then
    AData := Now;
  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ECCF_PCT_IBS, ECCF_PCT_CBS FROM ESTORNO_CREDITO_CONFIG');
      LQuery.SQL.Add('WHERE ECCF_INICIO_VIGENCIA <= ''' + LDataStr + '''');
      LQuery.SQL.Add('  AND (ECCF_FIM_VIGENCIA IS NULL OR ECCF_FIM_VIGENCIA >= ''' + LDataStr + ''')');
      LQuery.SQL.Add('ORDER BY ECCF_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if not LQuery.Eof then
        Result := True
      else
        Result := False; { Sem configuração cadastrada }
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
      Result := False;
  end;
end;

{ ============================================================ }
{ Calcula o estorno de crédito conforme Java EstornoCreditoDomain + EstornoCreditoAccumulator
  Acumulador imutável: regras por CST/cClassTrib, base de cálculo, percentuais de estorno
  Retorna True se estorno se aplica, False caso contrário }
function TIntegradorNFeReforma.CalcularEstornoCredito(
  AValor: TRTCDecimal;
  AcClassTrib: string;
  ACST: string;
  AData: TDateTime;
  out AValorIBSEstCred, AValorCBSEstCred: TRTCDecimal
): Boolean;
var
  LQuery: TFDQuery;
  LDataStr: string;
  LZero: TRTCDecimal;
  LPctIBS, LPctCBS: TRTCDecimal;
  LCem: TRTCDecimal;
  LBaseCalculo: TRTCDecimal;
begin
  Result := False;
  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);
  AValorIBSEstCred := LZero;
  AValorCBSEstCred := LZero;

  { Buscar configuração de estorno vigente }
  if AData = 0 then
    AData := Now;
  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  if (FConnection = nil) or (not FConnection.Connected) then
    Exit;

  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ECCF_PCT_IBS, ECCF_PCT_CBS FROM ESTORNO_CREDITO_CONFIG');
      LQuery.SQL.Add('WHERE ECCF_INICIO_VIGENCIA <= ''' + LDataStr + '''');
      LQuery.SQL.Add('  AND (ECCF_FIM_VIGENCIA IS NULL OR ECCF_FIM_VIGENCIA >= ''' + LDataStr + ''')');
      LQuery.SQL.Add('  AND (ECCF_CST = ''' + ACST + ''' OR ECCF_CST IS NULL)');
      LQuery.SQL.Add('  AND (ECCF_CLTR = ''' + AcClassTrib + ''' OR ECCF_CLTR IS NULL)');
      LQuery.SQL.Add('ORDER BY ECCF_INICIO_VIGENCIA DESC, ECCF_CST DESC, ECCF_CLTR DESC');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if LQuery.Eof then
        Exit; { Sem configuração para este CST/cClassTrib }

      LPctIBS := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ECCF_PCT_IBS').AsCurrency);
      LPctCBS := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ECCF_PCT_CBS').AsCurrency);
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
      Exit;
  end;

  { Validar percentuais }
  if (TRTCDecimalUtil.MenorOuIgual(LPctIBS, LZero)) and (TRTCDecimalUtil.MenorOuIgual(LPctCBS, LZero)) then
    Exit; { Sem percentuais válidos }

  { Base de cálculo do estorno = valor da operação (conforme Java EstornoCreditoAccumulator) }
  LBaseCalculo := AValor;

  { Calcular valores de estorno (acumulador imutável - cálculo direto sem side effects) }
  if TRTCDecimalUtil.Maior(LPctIBS, LZero) then
  begin
    AValorIBSEstCred := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(LBaseCalculo, TRTCDecimalUtil.Dividir(LPctIBS, LCem)), 2);
  end;

  if TRTCDecimalUtil.Maior(LPctCBS, LZero) then
  begin
    AValorCBSEstCred := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(LBaseCalculo, TRTCDecimalUtil.Dividir(LPctCBS, LCem)), 2);
  end;

  Result := True;
end;

{ ============================================================ }
{ AJUSTE DE COMPETÊNCIA (W4.2) - Implementação equivalente ao Java AjusteCompetenciaDomain }

{ ============================================================ }
{ Busca a configuração de ajuste de competência vigente na data do fato gerador
  Tabela: AJUSTE_COMPETENCIA_CONFIG (ACFC_MES_OPERACAO, ACFC_MES_APURACAO, ACFC_PCT_CREDITO_CBS,
  ACFC_PCT_CREDITO_IBSUF, ACFC_PCT_CREDITO_IBSMUN, ACFC_INICIO_VIGENCIA, ACFC_FIM_VIGENCIA) }
function TIntegradorNFeReforma.ObterConfigAjusteCompetencia(AData: TDateTime = 0): Boolean;
var
  LQuery: TFDQuery;
  LDataStr: string;
begin
  Result := False;

  if (FConnection = nil) or (not FConnection.Connected) then
    Exit;

  if AData = 0 then
    AData := Now;
  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ACFC_MES_OPERACAO, ACFC_MES_APURACAO, ACFC_PCT_CREDITO_CBS,');
      LQuery.SQL.Add('       ACFC_PCT_CREDITO_IBSUF, ACFC_PCT_CREDITO_IBSMUN');
      LQuery.SQL.Add('FROM AJUSTE_COMPETENCIA_CONFIG');
      LQuery.SQL.Add('WHERE ACFC_INICIO_VIGENCIA <= ''' + LDataStr + '''');
      LQuery.SQL.Add('  AND (ACFC_FIM_VIGENCIA IS NULL OR ACFC_FIM_VIGENCIA >= ''' + LDataStr + ''')');
      LQuery.SQL.Add('ORDER BY ACFC_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if not LQuery.Eof then
        Result := True
      else
        Result := False; { Sem configuração cadastrada }
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
      Result := False;
  end;
end;

{ ============================================================ }
{ Calcula o ajuste de competência conforme Java AjusteCompetenciaDomain
  Regra: se mês operação ≠ mês apuração → diferir crédito / ajustar base
  Retorna True se ajuste se aplica, False caso contrário }
function TIntegradorNFeReforma.CalcularAjusteCompetencia(
  AValor: TRTCDecimal;
  AcClassTrib: string;
  ACST: string;
  AData: TDateTime;
  out AValorCBSAjuste, AValorIBSUFAjuste, AValorIBSMunAjuste: TRTCDecimal;
  out AIndicadorAjuste: Integer
): Boolean;
var
  LQuery: TFDQuery;
  LDataStr: string;
  LZero: TRTCDecimal;
  LCem: TRTCDecimal;
  LPctCBS, LPctIBSUF, LPctIBSMun: TRTCDecimal;
  LBaseCalculo: TRTCDecimal;
  LMesOperacao, LMesApuracao: Integer;
  LIndicadorAjuste: TIndicadorAjuste;
begin
  Result := False;
  AIndicadorAjuste := 0;
  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);
  AValorCBSAjuste := LZero;
  AValorIBSUFAjuste := LZero;
  AValorIBSMunAjuste := LZero;

  { Buscar configuração de ajuste vigente }
  if AData = 0 then
    AData := Now;
  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  if (FConnection = nil) or (not FConnection.Connected) then
    Exit;

  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ACFC_MES_OPERACAO, ACFC_MES_APURACAO,');
      LQuery.SQL.Add('       ACFC_PCT_CREDITO_CBS, ACFC_PCT_CREDITO_IBSUF, ACFC_PCT_CREDITO_IBSMUN');
      LQuery.SQL.Add('FROM AJUSTE_COMPETENCIA_CONFIG');
      LQuery.SQL.Add('WHERE ACFC_INICIO_VIGENCIA <= ''' + LDataStr + '''');
      LQuery.SQL.Add('  AND (ACFC_FIM_VIGENCIA IS NULL OR ACFC_FIM_VIGENCIA >= ''' + LDataStr + ''')');
      LQuery.SQL.Add('ORDER BY ACFC_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if LQuery.Eof then
        Exit; { Sem configuração para esta data }

      LMesOperacao := LQuery.FieldByName('ACFC_MES_OPERACAO').AsInteger;
      LMesApuracao := LQuery.FieldByName('ACFC_MES_APURACAO').AsInteger;
      LPctCBS := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ACFC_PCT_CREDITO_CBS').AsCurrency);
      LPctIBSUF := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ACFC_PCT_CREDITO_IBSUF').AsCurrency);
      LPctIBSMun := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ACFC_PCT_CREDITO_IBSMUN').AsCurrency);
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
      Exit;
  end;

  { Validar se há ajuste (mês operação diferente de mês apuração)
    Conforme Java AjusteCompetenciaDomain: se mês op != mês ap → aplica ajuste }
  if LMesOperacao = LMesApuracao then
    Exit; { Sem ajuste necessário }

  { Determinar indicador de ajuste: 1=Crédito (mês op < mês ap = diferir), 2=Débito (mês op > mês ap = antecipar) }
  if LMesOperacao < LMesApuracao then
  begin
    LIndicadorAjuste := iaCredito;
    AIndicadorAjuste := Ord(LIndicadorAjuste);
  end
  else
  begin
    LIndicadorAjuste := iaDebito;
    AIndicadorAjuste := Ord(LIndicadorAjuste);
  end;

  { Validar percentuais }
  if (TRTCDecimalUtil.MenorOuIgual(LPctCBS, LZero)) and
     (TRTCDecimalUtil.MenorOuIgual(LPctIBSUF, LZero)) and
     (TRTCDecimalUtil.MenorOuIgual(LPctIBSMun, LZero)) then
    Exit; { Sem percentuais válidos }

  { Base de cálculo do ajuste = valor da operação }
  LBaseCalculo := AValor;

  { Calcular valores de ajuste conforme indicador }
  case LIndicadorAjuste of
    iaCredito: { Crédito: diferir crédito para apuração futura }
    begin
      if TRTCDecimalUtil.Maior(LPctCBS, LZero) then
        AValorCBSAjuste := TRTCDecimalUtil.Arredondar(
          TRTCDecimalUtil.Multiplicar(LBaseCalculo, TRTCDecimalUtil.Dividir(LPctCBS, LCem)), 2);
      if TRTCDecimalUtil.Maior(LPctIBSUF, LZero) then
        AValorIBSUFAjuste := TRTCDecimalUtil.Arredondar(
          TRTCDecimalUtil.Multiplicar(LBaseCalculo, TRTCDecimalUtil.Dividir(LPctIBSUF, LCem)), 2);
      if TRTCDecimalUtil.Maior(LPctIBSMun, LZero) then
        AValorIBSMunAjuste := TRTCDecimalUtil.Arredondar(
          TRTCDecimalUtil.Multiplicar(LBaseCalculo, TRTCDecimalUtil.Dividir(LPctIBSMun, LCem)), 2);
    end;
    iaDebito: { Débito: antecipar débito de competência anterior }
    begin
      { Para débito, os valores são negativos (redução de crédito / aumento de débito) }
      if TRTCDecimalUtil.Maior(LPctCBS, LZero) then
        AValorCBSAjuste := TRTCDecimalUtil.Negativo(
          TRTCDecimalUtil.Arredondar(
            TRTCDecimalUtil.Multiplicar(LBaseCalculo, TRTCDecimalUtil.Dividir(LPctCBS, LCem)), 2));
      if TRTCDecimalUtil.Maior(LPctIBSUF, LZero) then
        AValorIBSUFAjuste := TRTCDecimalUtil.Negativo(
          TRTCDecimalUtil.Arredondar(
            TRTCDecimalUtil.Multiplicar(LBaseCalculo, TRTCDecimalUtil.Dividir(LPctIBSUF, LCem)), 2));
      if TRTCDecimalUtil.Maior(LPctIBSMun, LZero) then
        AValorIBSMunAjuste := TRTCDecimalUtil.Negativo(
          TRTCDecimalUtil.Arredondar(
            TRTCDecimalUtil.Multiplicar(LBaseCalculo, TRTCDecimalUtil.Dividir(LPctIBSMun, LCem)), 2));
    end;
  end;

  Result := True;
end;

{ ============================================================ }
{ Calcula a tributação de Compra Governamental (rateio União/Estado/Município)
  Conforme Java: TributacaoCompraGovernamentalDomain.getValoresEfetivos()
  Retorna True se a compra governamental se aplica, False caso contrário }
function TIntegradorNFeReforma.CalcularCompraGovernamental(
  AValor: TRTCDecimal;
  AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal;
  ARedutor: TRTCDecimal;
  ATipoEnteGov: TTipoEnteGovernamental;
  ATransferenciaCBS: TRTCDecimal;
  AData: TDateTime;
  out AValorEfetCBS, AValorEfetIBSUF, AValorEfetIBSMun: TRTCDecimal;
  out AAliqEfetCBS, AAliqEfetIBSUF, AAliqEfetIBSMun: TRTCDecimal
): Boolean;
var
  LCem: TRTCDecimal;
  LZero: TRTCDecimal;
  LAno: Integer;
  LRedutorDecimal: TRTCDecimal;
  LTransferenciaDecimal: TRTCDecimal;
  LValorBase: TRTCDecimal;
  LAliqCBSCalc, LAliqIBSUFCalc, LAliqIBSMunCalc: TRTCDecimal;
  LValorCBS, LValorIBSUF, LValorIBSMun: TRTCDecimal;
  LPAliqCBSFinal, LPAliqIBSUFFinal, LPAliqIBSMunFinal: TRTCDecimal;
  LValorCBSFinal, LValorIBSUFFinal, LValorIBSMunFinal: TRTCDecimal;
  LPAliqCBSTransferir, LValorCBSTransferir: TRTCDecimal;
begin
  Result := False;
  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);

  { Inicializar outputs }
  AValorEfetCBS := LZero;
  AValorEfetIBSUF := LZero;
  AValorEfetIBSMun := LZero;
  AAliqEfetCBS := LZero;
  AAliqEfetIBSUF := LZero;
  AAliqEfetIBSMun := LZero;

  { Validar redutor }
  if TRTCDecimalUtil.MenorOuIgual(ARedutor, LZero) then
    Exit; { Sem redutor, não é compra governamental }

  LAno := YearOf(AData);

  { ANTES DE 2027: Cada ente fica com seus próprios valores (sem rateio)
    Conforme Java: if (dataFatoGerador.isBefore(LocalDate.of(2027, 1, 1))) return this; }
  if LAno < 2027 then
  begin
    { Calcular valores com redutor aplicado }
    LRedutorDecimal := TRTCDecimalUtil.Dividir(ARedutor, LCem); { ex: 0.25 para 25% }
    LValorBase := TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, LRedutorDecimal));

    { Aliquotas efetivas com redutor }
    LAliqCBSCalc := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AAliquotaCBS, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, LRedutorDecimal)), 4);
    LAliqIBSUFCalc := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AAliquotaIBSUF, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, LRedutorDecimal)), 4);
    LAliqIBSMunCalc := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AAliquotaIBSMun, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, LRedutorDecimal)), 4);

    { Valores de tributo }
    LValorCBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(LValorBase, TRTCDecimalUtil.Dividir(LAliqCBSCalc, LCem)), 2);
    LValorIBSUF := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(LValorBase, TRTCDecimalUtil.Dividir(LAliqIBSUFCalc, LCem)), 2);
    LValorIBSMun := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(LValorBase, TRTCDecimalUtil.Dividir(LAliqIBSMunCalc, LCem)), 2);

    AAliqEfetCBS := LAliqCBSCalc;
    AAliqEfetIBSUF := LAliqIBSUFCalc;
    AAliqEfetIBSMun := LAliqIBSMunCalc;
    AValorEfetCBS := LValorCBS;
    AValorEfetIBSUF := LValorIBSUF;
    AValorEfetIBSMun := LValorIBSMun;
    Result := True;
    Exit;
  end;

  { A PARTIR DE 2027: Rateio conforme tipo de ente governamental }
  { Aplicar redutor na base de cálculo }
  LRedutorDecimal := TRTCDecimalUtil.Dividir(ARedutor, LCem);
  LValorBase := TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, LRedutorDecimal));

  { Aliquotas base (já com redutor) }
  LAliqCBSCalc := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AAliquotaCBS, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, LRedutorDecimal)), 4);
  LAliqIBSUFCalc := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AAliquotaIBSUF, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, LRedutorDecimal)), 4);
  LAliqIBSMunCalc := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AAliquotaIBSMun, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, LRedutorDecimal)), 4);

  { Valores de tributo base }
  LValorCBS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(LValorBase, TRTCDecimalUtil.Dividir(LAliqCBSCalc, LCem)), 2);
  LValorIBSUF := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(LValorBase, TRTCDecimalUtil.Dividir(LAliqIBSUFCalc, LCem)), 2);
  LValorIBSMun := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(LValorBase, TRTCDecimalUtil.Dividir(LAliqIBSMunCalc, LCem)), 2);

  { Percentual de transferência da CBS }
  LTransferenciaDecimal := TRTCDecimalUtil.Dividir(ATransferenciaCBS, LCem); { ex: 0.25 para 25% }

  { Determinar rateio conforme tipo de ente (equivalente a tipoEnteEquivalente() do Java) }
  case ATipoEnteGov of
    teUniao: { União (1) - fica com tudo }
    begin
      LPAliqCBSFinal := TRTCDecimalUtil.Somar(LAliqCBSCalc, TRTCDecimalUtil.Somar(LAliqIBSUFCalc, LAliqIBSMunCalc));
      LValorCBSFinal := TRTCDecimalUtil.Somar(LValorCBS, TRTCDecimalUtil.Somar(LValorIBSUF, LValorIBSMun));
      LPAliqIBSUFFinal := LZero;
      LValorIBSUFFinal := LZero;
      LPAliqIBSMunFinal := LZero;
      LValorIBSMunFinal := LZero;
    end;

    teEstado,      { Estado (2) }
    teDistritoFederal: { Distrito Federal (3) -> equivalente a Estado }
    begin
      { Estado fica com IBS-UF + IBS-Mun + parte transferida da CBS }
      LPAliqCBSTransferir := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Multiplicar(LAliqCBSCalc, LTransferenciaDecimal), 4);
      LValorCBSTransferir := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Multiplicar(LValorCBS, LTransferenciaDecimal), 2);

      LPAliqCBSFinal := TRTCDecimalUtil.Subtrair(LAliqCBSCalc, LPAliqCBSTransferir);
      LValorCBSFinal := TRTCDecimalUtil.Subtrair(LValorCBS, LValorCBSTransferir);

      LPAliqIBSUFFinal := TRTCDecimalUtil.Somar(LAliqIBSUFCalc, TRTCDecimalUtil.Somar(LAliqIBSMunCalc, LPAliqCBSTransferir));
      LValorIBSUFFinal := TRTCDecimalUtil.Somar(LValorIBSUF, TRTCDecimalUtil.Somar(LValorIBSMun, LValorCBSTransferir));

      LPAliqIBSMunFinal := LZero;
      LValorIBSMunFinal := LZero;
    end;

    teMunicipio,           { Município (4) }
    teConsorcioPublico,    { Consórcio Público (5) -> equivalente a Município }
    teComiteGestorIBS:     { Comitê Gestor do IBS (6) -> equivalente a Município }
    begin
      { Município fica com IBS-UF + IBS-Mun + parte transferida da CBS }
      LPAliqCBSTransferir := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Multiplicar(LAliqCBSCalc, LTransferenciaDecimal), 4);
      LValorCBSTransferir := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Multiplicar(LValorCBS, LTransferenciaDecimal), 2);

      LPAliqCBSFinal := TRTCDecimalUtil.Subtrair(LAliqCBSCalc, LPAliqCBSTransferir);
      LValorCBSFinal := TRTCDecimalUtil.Subtrair(LValorCBS, LValorCBSTransferir);

      LPAliqIBSUFFinal := LZero;
      LValorIBSUFFinal := LZero;

      LPAliqIBSMunFinal := TRTCDecimalUtil.Somar(LAliqIBSUFCalc, TRTCDecimalUtil.Somar(LAliqIBSMunCalc, LPAliqCBSTransferir));
      LValorIBSMunFinal := TRTCDecimalUtil.Somar(LValorIBSUF, TRTCDecimalUtil.Somar(LValorIBSMun, LValorCBSTransferir));
    end;

  else
    { Tipo desconhecido - sem rateio }
    LPAliqCBSFinal := LAliqCBSCalc;
    LValorCBSFinal := LValorCBS;
    LPAliqIBSUFFinal := LAliqIBSUFCalc;
    LValorIBSUFFinal := LValorIBSUF;
    LPAliqIBSMunFinal := LAliqIBSMunCalc;
    LValorIBSMunFinal := LValorIBSMun;
  end;

  AAliqEfetCBS := LPAliqCBSFinal;
  AAliqEfetIBSUF := LPAliqIBSUFFinal;
  AAliqEfetIBSMun := LPAliqIBSMunFinal;
  AValorEfetCBS := LValorCBSFinal;
  AValorEfetIBSUF := LValorIBSUFFinal;
  AValorEfetIBSMun := LValorIBSMunFinal;

  Result := True;
end;

{ ============================================================ }

procedure TIntegradorNFeReforma.ObterAliquotasDoDb(
  out AAliquotaCBS: TRTCDecimal;
  out AAliquotaIBSUF: TRTCDecimal;
  out AAliquotaIBSMun: TRTCDecimal;
  AData: TDateTime = 0
);
var
  LQuery: TFDQuery;
  LDataAtual: string;
  LZero: TRTCDecimal;
begin
  { Defaults de referencia 2025-2026 conforme ALIQUOTA_REFERENCIA
    (V0.0.7 e V0066): CBS 0,90 | IBS-UF 0,10 | IBS-Municipal 0,00 }
  LZero := TRTCDecimalUtil.Zero;
  AAliquotaCBS := TRTCDecimalUtil.DeCurrency(0.90);
  AAliquotaIBSUF := TRTCDecimalUtil.DeCurrency(0.10);
  AAliquotaIBSMun := LZero;

  { Se nao houver conexao, retorna valores padrao }
  if FConnection = nil then
    Exit;

  try
    LDataAtual := DataVigencia(AData);

    { Buscar CBS }
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
      LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 2');  { CBS = ID 2 }
      LQuery.SQL.Add('AND ALRE_INICIO_VIGENCIA <= ''' + LDataAtual + '''');
      LQuery.SQL.Add('AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= ''' + LDataAtual + ''')');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if not LQuery.Eof then
        AAliquotaCBS := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ALRE_VALOR').AsCurrency);
    finally
      LQuery.Free;
    end;

    { Buscar IBS-UF }
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
      LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 3');  { IBSUF = ID 3 }
      LQuery.SQL.Add('AND ALRE_INICIO_VIGENCIA <= ''' + LDataAtual + '''');
      LQuery.SQL.Add('AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= ''' + LDataAtual + ''')');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if not LQuery.Eof then
        AAliquotaIBSUF := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ALRE_VALOR').AsCurrency);
    finally
      LQuery.Free;
    end;

    { Buscar IBS-Municipio }
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
      LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 4');  { IBSMun = ID 4 }
      LQuery.SQL.Add('AND ALRE_INICIO_VIGENCIA <= ''' + LDataAtual + '''');
      LQuery.SQL.Add('AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= ''' + LDataAtual + ''')');
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;

      if not LQuery.Eof then
        AAliquotaIBSMun := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ALRE_VALOR').AsCurrency);
    finally
      LQuery.Free;
    end;
  except
    { Em caso de erro, mantem valores padrao }
  end;
end;

procedure TIntegradorNFeReforma.CalcularValores(
  AValor: TRTCDecimal;
  AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal;
  ACRT: Integer;
  AData: TDateTime;
  AcClassTrib: string;
  AUF: string;
  out AResult: TIBSCBSNFe
);
var
  LAno: Integer;
  LFatorOrigem, LFatorDestino: Double;
  LUFNormalizado: string;
  LZero: TRTCDecimal;
  LCem: TRTCDecimal;
begin
  AResult.Clear;
  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);

  { Validacao }
  if TRTCDecimalUtil.MenorOuIgual(AValor, LZero) then
    raise Exception.Create('Valor deve ser maior que zero');

  { ===== GESTAO DE REGIME TRIBUTARIO (CRT) ===== }
  { Conforme Java: OpcaoSimplesNacional (NAO_OPTANTE=1, MEI=2, OPTANTE_ME_EPP=3, OPTANTE_PENDENTE=4)
    e RegimeApuracaoIbsCbsSN (IBS_CBS_PELO_SN=1, CBS_PELO_SN_IBS_REGULAR=2, AMBAS_REGULARES=3)
    Regras principais:
    - CRT = 2 (MEI): IBS e CBS zerados (nao se aplica)
    - CRT = 1, 3, 4 (Nao Optante, Optante ME/EPP, Optante Pendente): calculo normal
    - CRT = 0 (padrao): calculo normal }
  case ACRT of
    2: begin { MEI - Microempreendedor Individual }
         { IBS e CBS nao se aplicam para MEI - emitir aviso ou zeroar }
         AResult.AliquotaIBSUF := LZero;
         AResult.ValorIBSUF := LZero;
         AResult.pRedAliqIBSUF := LZero;
         AResult.pAliqEfetIBSUF := LZero;
         AResult.vDifIBSUF := LZero;
         AResult.vDevTribIBSUF := LZero;
         AResult.pDifIBSUF := LZero;
         AResult.vDif_DifIBSUF := LZero;

         AResult.AliquotaIBSMun := LZero;
         AResult.ValorIBSMun := LZero;
         AResult.pRedAliqIBSMun := LZero;
         AResult.pAliqEfetIBSMun := LZero;
         AResult.vDifIBSMun := LZero;
         AResult.vDevTribIBSMun := LZero;
         AResult.pDifIBSMun := LZero;
         AResult.vDif_DifIBSMun := LZero;

         AResult.AliquotaCBS := LZero;
         AResult.ValorCBS := LZero;
         AResult.pRedAliqCBS := LZero;
         AResult.pAliqEfetCBS := LZero;
         AResult.vDifCBS := LZero;
         AResult.vDevTribCBS := LZero;
         AResult.pDifCBS := LZero;
         AResult.vDifCBS_Diferido := LZero;

         AResult.memoriaCalculo := 'Operacao MEI - IBS e CBS nao se aplicam (regime simplificado)';
         Exit;
       end;
    1, 3, 4: begin { Calculo normal - Nao Optante, Optante ME/EPP, Optante Pendente }
                 { Nenhum ajuste especial - prosseguir com calculo normal }
               end;
  else
    begin { CRT desconhecido ou invalido - tratar como Normal }
       AResult.memoriaCalculo := 'Operacao: CRT desconhecido (' + IntToStr(ACRT) + '), tratando como regime normal';
    end;
  end;

  { NORMALIZANDO UF: Maiusculas e sem espacos }
  LUFNormalizado := UpperCase(Trim(AUF));

  { Data padrao }
  if AData = 0 then
    AData := Now;

  LAno := YearOf(AData);

  { ===== IDENTIFICADORES ===== }
  AResult.CST := 'cst000';  { CST padrao - sera sobrescrito com o valor correto }
  AResult.cClassTrib := AcClassTrib; { Classe de classificacao tributaria }
  AResult.indDoacao := 0;   { Nao e doacao }

  { ===== BASE DE CALCULO ===== }
  AResult.vBC := AValor;
  AResult.vBCIS := AValor;

  { ===== CBS - Contribuicao sobre Faturamento ===== }
  AResult.AliquotaCBS := AAliquotaCBS;
  if LUFNormalizado <> '' then
    AResult.pRedAliqCBS := ObterPercentualReducaoPorClassTribEUF(AcClassTrib, LUFNormalizado, 2, AData)
  else
    AResult.pRedAliqCBS := ObterPercentualReducaoPorClassTrib(AcClassTrib, 2, AData);
  AResult.pAliqEfetCBS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AAliquotaCBS, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, TRTCDecimalUtil.Dividir(AResult.pRedAliqCBS, LCem))), 4);
  AResult.ValorCBS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AResult.pAliqEfetCBS, LCem)), 2);
  AResult.vDifCBS := LZero;         { Sem diferencial }
  AResult.vDevTribCBS := LZero;     { Sem devolucao de tributo }

  { Diferimento CBS }
  AResult.pDifCBS := ObterPercentualDiferimento(AcClassTrib, AData);
  if TRTCDecimalUtil.Maior(AResult.pDifCBS, LZero) then
    AResult.vDifCBS_Diferido := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AResult.ValorCBS, TRTCDecimalUtil.Dividir(AResult.pDifCBS, LCem)), 2)
  else
    AResult.vDifCBS_Diferido := LZero;

  { ===== IBS-UF - Por Estado ===== }
  AResult.AliquotaIBSUF := AAliquotaIBSUF;
  if LUFNormalizado <> '' then
    AResult.pRedAliqIBSUF := ObterPercentualReducaoPorClassTribEUF(AcClassTrib, LUFNormalizado, 3, AData)
  else
    AResult.pRedAliqIBSUF := ObterPercentualReducaoPorClassTrib(AcClassTrib, 3, AData);
  AResult.pAliqEfetIBSUF := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AAliquotaIBSUF, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, TRTCDecimalUtil.Dividir(AResult.pRedAliqIBSUF, LCem))), 4);
  AResult.ValorIBSUF := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AResult.pAliqEfetIBSUF, LCem)), 2);
  AResult.vDifIBSUF := LZero;           { Sem diferencial }
  AResult.vDevTribIBSUF := LZero;       { Sem devolucao }

  { Diferimento IBS-UF }
  AResult.pDifIBSUF := ObterPercentualDiferimento(AcClassTrib, AData);
  if TRTCDecimalUtil.Maior(AResult.pDifIBSUF, LZero) then
    AResult.vDif_DifIBSUF := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AResult.ValorIBSUF, TRTCDecimalUtil.Dividir(AResult.pDifIBSUF, LCem)), 2)
  else
    AResult.vDif_DifIBSUF := LZero;

  { ===== IBS-Municipio ===== }
  AResult.AliquotaIBSMun := AAliquotaIBSMun;
  if LUFNormalizado <> '' then
    AResult.pRedAliqIBSMun := ObterPercentualReducaoPorClassTribEUF(AcClassTrib, LUFNormalizado, 4, AData)
  else
    AResult.pRedAliqIBSMun := ObterPercentualReducaoPorClassTrib(AcClassTrib, 4, AData);

  { IBS-Municipal: aliquota e vigencia vem da ALIQUOTA_REFERENCIA
    (0,00% em 2026, 0,05% em 2027/2028, ...). Nao ha regra fixa por ano. }
  AResult.pAliqEfetIBSMun := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AAliquotaIBSMun, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, TRTCDecimalUtil.Dividir(AResult.pRedAliqIBSMun, LCem))), 4);
  AResult.ValorIBSMun := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AResult.pAliqEfetIBSMun, LCem)), 2);

  AResult.vDifIBSMun := LZero;          { Sem diferencial }
  AResult.vDevTribIBSMun := LZero;      { Sem devolucao }

  { Diferimento IBS-Mun }
  AResult.pDifIBSMun := ObterPercentualDiferimento(AcClassTrib, AData);
  if TRTCDecimalUtil.Maior(AResult.pDifIBSMun, LZero) then
    AResult.vDif_DifIBSMun := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AResult.ValorIBSMun, TRTCDecimalUtil.Dividir(AResult.pDifIBSMun, LCem)), 2)
  else
    AResult.vDif_DifIBSMun := LZero;

  { ===== IMPOSTO SELETIVO ===== }
  AResult.AliquotaIS := LZero;     { Sem IS por padrao }
  AResult.ValorIS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AResult.AliquotaIS, LCem)), 2); { Sera preenchido se necessario }

  { ===== TOTALIZADORES ===== }
  AResult.TotalIBS := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Somar(AResult.ValorIBSUF, AResult.ValorIBSMun), 2);
  AResult.TotalCBS := AResult.ValorCBS;
  AResult.TotalTributos := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(AResult.ValorCBS, AResult.TotalIBS), AResult.ValorIS), 2);
  AResult.vNFeTot := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Somar(AValor, AResult.TotalTributos), 2);

  { ===== CREDITO PRESUMIDO ===== }
  AResult.vCredPresIBS := LZero;           { Sem credito presumido por padrao }
  AResult.vCredPresCondSusIBS := LZero;    { Sem credito presumido condicionado }
  AResult.vCredPresCBS := LZero;           { Sem credito presumido CBS }
  AResult.vCredPresCondSusCBS := LZero;    { Sem credito presumido CBS condicionado }

  { ===== MONOFASE ===== }
  AResult.vIBSMono := LZero;        { Sem venda monofasica padrao }
  AResult.vCBSMono := LZero;
  AResult.vIBSMonoReten := LZero;   { Sem retencao monofasica }
  AResult.vCBSMonoReten := LZero;
  AResult.vIBSMonoRet := LZero;     { Sem substituicao monofasica }
  AResult.vCBSMonoRet := LZero;

  { ===== ESTORNO DE CREDITO ===== }
  AResult.vIBSEstCred := LZero;     { Sem estorno de credito }
  AResult.vCBSEstCred := LZero;

  { ===== ESTRUTURAS DE SUPORTE (Conforme CbsIbsOutput.java) ===== }

  { Populando Reducoes de Aliquota }
  PopularReducaoAliquota(AAliquotaCBS, AResult.pRedAliqCBS, AResult.reducaoCBS);
  PopularReducaoAliquota(AAliquotaIBSUF, AResult.pRedAliqIBSUF, AResult.reducaoIBSUF);
  PopularReducaoAliquota(AAliquotaIBSMun, AResult.pRedAliqIBSMun, AResult.reducaoIBSMun);

  { Populando Diferimentos }
  PopularDiferimento(AValor, AAliquotaCBS, LZero, AResult.diferimentoCBS);
  PopularDiferimento(AValor, AAliquotaIBSUF, LZero, AResult.diferimentoIBSUF);
  PopularDiferimento(AValor, AAliquotaIBSMun, LZero, AResult.diferimentoIBSMun);

  { Populando Monofasia }
  PopularMonofasia(AResult.CST, AValor, AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun, AResult.grupoMonofasia);

  { Populando Tributacao Regular para cada tributo }
  PopularTributacaoRegular(AResult.CST, AResult.cClassTrib, AResult.vBC, AResult.pAliqEfetCBS, AResult.ValorCBS, AResult.tributacaoRegularCBS);
  PopularTributacaoRegular(AResult.CST, AResult.cClassTrib, AResult.vBC, AResult.pAliqEfetIBSUF, AResult.ValorIBSUF, AResult.tributacaoRegularIBSUF);
  PopularTributacaoRegular(AResult.CST, AResult.cClassTrib, AResult.vBC, AResult.pAliqEfetIBSMun, AResult.ValorIBSMun, AResult.tributacaoRegularIBSMun);

  { Memoria de Calculo padrao }
  AResult.memoriaCalculo := 'Operacao padrao - Tributacao integral (CST 000)';

  { ===== FATORES DE TRANSICAO (origem vs destino) ===== }
  case LAno of
    2026: begin LFatorOrigem := 1.0000; LFatorDestino := 0.0000; end;
    2027: begin LFatorOrigem := 0.8333; LFatorDestino := 0.1667; end;
    2028: begin LFatorOrigem := 0.6667; LFatorDestino := 0.3333; end;
    2029: begin LFatorOrigem := 0.5000; LFatorDestino := 0.5000; end;
    2030: begin LFatorOrigem := 0.3333; LFatorDestino := 0.6667; end;
    2031: begin LFatorOrigem := 0.1667; LFatorDestino := 0.8333; end;
    2032: begin LFatorOrigem := 0.0833; LFatorDestino := 0.9167; end;
    2033: begin LFatorOrigem := 0.0000; LFatorDestino := 1.0000; end;
  else
    begin LFatorOrigem := 0.0000; LFatorDestino := 1.0000; end;
  end;

  AResult.FatorOrigem := LFatorOrigem;
  AResult.FatorDestino := LFatorDestino;
  AResult.ValorOrigemAplicado := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Multiplicar(AResult.TotalTributos, TRTCDecimalUtil.DeCurrency(LFatorOrigem)), 2);
end;

function TIntegradorNFeReforma.CalcularNFe(
  AValor: TRTCDecimal;
  AAliquotaCBS: TRTCDecimal ;
  AAliquotaIBSUF: TRTCDecimal ;
  AAliquotaIBSMun: TRTCDecimal ;
  AValorIS: TRTCDecimal ;
  AData: TDateTime = 0;
  AUsarBancoDados: Boolean = True;
  ACRT: TCodigoRegimeTributario = CRT_NAO_OPTANTE
): TIBSCBSNFe;
var
  LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun: TRTCDecimal;
  LZero: TRTCDecimal;
begin
  { Inicializar com valores padrao 2025-2026 }
  { Defaults de referencia 2025-2026 conforme ALIQUOTA_REFERENCIA
    (V0.0.7 e V0066): CBS 0,90 | IBS-UF 0,10 | IBS-Municipal 0,00 }
  LZero := TRTCDecimalUtil.Zero;
  LAliquotaCBS := TRTCDecimalUtil.DeCurrency(0.90);
  LAliquotaIBSUF := TRTCDecimalUtil.DeCurrency(0.10);
  LAliquotaIBSMun := LZero;

  { Se solicitado, buscar do banco }
  if AUsarBancoDados then
  begin
    ObterAliquotasDoDb(LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun, AData);
  end
  else
  begin
    { Usar valores fornecidos ou padroes }
    if TRTCDecimalUtil.Maior(AAliquotaCBS, LZero) then LAliquotaCBS := AAliquotaCBS;
    if TRTCDecimalUtil.Maior(AAliquotaIBSUF, LZero) then LAliquotaIBSUF := AAliquotaIBSUF;
    if TRTCDecimalUtil.Maior(AAliquotaIBSMun, LZero) then LAliquotaIBSMun := AAliquotaIBSMun;
  end;

  CalcularValores(AValor, LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun, Ord(ACRT), AData, '', '', Result);
  Result.ValorIS := AValorIS;
end;

function TIntegradorNFeReforma.ObterOrderByPorCFOP(ACFOP: string): string;
begin
  { Default }
  Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "000%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
  
  if Length(ACFOP) < 1 then
    Exit;
  
  case ACFOP[1] of
    '1': { Operações interestaduais }
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "100%" THEN 0 WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "000%" THEN 1 ELSE 2 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    '2': { Operações interestaduais com ST }
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "200%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD DESC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    '3': { Devoluções/Retornos }
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "300%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    '5': { Operações internas }
    begin
      if Copy(ACFOP, 1, 4) = '5102' then
        Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "51%" THEN 0 WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "200%" THEN 1 ELSE 2 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD DESC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC'
      else if Copy(ACFOP, 1, 4) = '5200' then
        Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "51%" THEN 0 WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "200%" THEN 1 ELSE 2 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD DESC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC'
      else if Copy(ACFOP, 1, 4) = '5300' then
        Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "300%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC'
      else
        Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "000%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    end;
    
    '6': { Operações ST }
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "200%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD DESC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    '7': { Devoluções interestaduais }
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "300%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    '9': { Operações não fiscalizadas }
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "000%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
  end;
end;

procedure TIntegradorNFeReforma.ObterCSTeClassTribPorNCM(
  ANCM: string;
  ATipoOperacao: TTipoOperacao;
  out ACSTeClassTrib: TIBSCBSNFe;
  ACFOP: string = '';
  AData: TDateTime = 0
);
var
  LQuery: TFDQuery;
  LNCMSemPontos: string;
  LNCMPrimeiros4: string;
  LDataAtual: string;
  LOrderBy: string;
begin
  { Inicializar }
  ACSTeClassTrib.Clear;
  ACSTeClassTrib.CST := '';
  ACSTeClassTrib.cClassTrib := '';

  { Se não houver conexão, retorna vazio }
  if FConnection = nil then
    Exit;

  LNCMSemPontos := StringReplace(ANCM, '.', '', [rfReplaceAll]);
  
  { Padronizar NCM para 8 dígitos se necessário }
  if Length(LNCMSemPontos) < 8 then
    LNCMSemPontos := LNCMSemPontos +
      StringOfChar('0', 8 - Length(LNCMSemPontos));
  
  LNCMPrimeiros4 := Copy(LNCMSemPontos, 1, 4);
  { Vigência pela data do fato gerador (AData). Sem ela, mantém a data atual. }
  LDataAtual := DataVigencia(AData);
  
  { Definir ordenação: usar CFOP se fornecido, senão usar tipo de operação }
  if ACFOP <> '' then
  begin
    { NOVO: Usar mapeamento CFOP }
    LOrderBy := ObterOrderByPorCFOP(ACFOP);
  end
  else
  begin
    { ORIGINAL: Usar tipo de operação }
    case ATipoOperacao of
    toVendaComum:
      { Priorizar 000x (venda comum) }
      LOrderBy := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "000%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    toDevolucao:
      { Priorizar 300x (devolução com documento do adquirente) }
      LOrderBy := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "300%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    toRemessaProcessamento:
      { Priorizar 51x (diferimento) depois 200x (remessas) }
      LOrderBy := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "51%" THEN 0 WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "200%" THEN 1 ELSE 2 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD DESC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    toRetencaoTributo:
      { Priorizar 200x (remessas com retenção) }
      LOrderBy := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "200%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD DESC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    toExportacao:
      { Priorizar 100x (exportação) }
      LOrderBy := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "100%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    toFornecimentoExportacao:
      { Priorizar 400x (fornecimento para exportação) }
      LOrderBy := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "400%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    
    toRegimeEspecial:
      { Priorizar 600x (regimes especiais) }
      LOrderBy := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "600%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    else
      { Default: Venda comum (000x) }
      LOrderBy := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE "000%" THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    end; { fim case ATipoOperacao }
  end; { fim if ACFOP <> '' }
  
 LQuery := TFDQuery.Create(nil);
 try
  LQuery.Connection := FConnection;
    
    { TENTATIVA 1: NCM Completo (8 dígitos) }
    try
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT CLASSIFICACAO_TRIBUTARIA.CLTR_CD,');
      LQuery.SQL.Add('       SITUACAO_TRIBUTARIA.SITR_CD');
      LQuery.SQL.Add('FROM NCM_APLICAVEL');
      LQuery.SQL.Add('JOIN CLASSIFICACAO_TRIBUTARIA ON');
      LQuery.SQL.Add('     NCM_APLICAVEL.NCMA_CLTR_ID = CLASSIFICACAO_TRIBUTARIA.CLTR_ID');
      LQuery.SQL.Add('JOIN SITUACAO_TRIBUTARIA ON');
      LQuery.SQL.Add('     CLASSIFICACAO_TRIBUTARIA.CLTR_SITR_ID = SITUACAO_TRIBUTARIA.SITR_ID');
      LQuery.SQL.Add('WHERE NCM_APLICAVEL.NCMA_NCM_CD = ''' + LNCMSemPontos + '''');
      LQuery.SQL.Add('  AND NCM_APLICAVEL.NCMA_INICIO_VIGENCIA <= ''' + LDataAtual + '''');
      LQuery.SQL.Add('  AND (NCM_APLICAVEL.NCMA_FIM_VIGENCIA IS NULL OR NCM_APLICAVEL.NCMA_FIM_VIGENCIA >= ''' + LDataAtual + ''')');
      LQuery.SQL.Add(LOrderBy);
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;
      
      if not LQuery.Eof then
      begin
        ACSTeClassTrib.cClassTrib := LQuery.FieldByName('CLTR_CD').AsString;
        ACSTeClassTrib.CST := LQuery.FieldByName('SITR_CD').AsString;
        LQuery.Close;
        Exit;
      end;
      
      LQuery.Close;
    except
      on E: Exception do
        LQuery.Close;
    end;
    
    { TENTATIVA 2: Primeiros 4 dígitos (fallback) }
    try
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT CLASSIFICACAO_TRIBUTARIA.CLTR_CD,');
      LQuery.SQL.Add('       SITUACAO_TRIBUTARIA.SITR_CD');
      LQuery.SQL.Add('FROM NCM_APLICAVEL');
      LQuery.SQL.Add('JOIN CLASSIFICACAO_TRIBUTARIA ON');
      LQuery.SQL.Add('     NCM_APLICAVEL.NCMA_CLTR_ID = CLASSIFICACAO_TRIBUTARIA.CLTR_ID');
      LQuery.SQL.Add('JOIN SITUACAO_TRIBUTARIA ON');
      LQuery.SQL.Add('     CLASSIFICACAO_TRIBUTARIA.CLTR_SITR_ID = SITUACAO_TRIBUTARIA.SITR_ID');
      LQuery.SQL.Add('WHERE NCM_APLICAVEL.NCMA_NCM_CD = ''' + LNCMPrimeiros4 + '''');
      LQuery.SQL.Add('  AND NCM_APLICAVEL.NCMA_INICIO_VIGENCIA <= ''' + LDataAtual + '''');
      LQuery.SQL.Add('  AND (NCM_APLICAVEL.NCMA_FIM_VIGENCIA IS NULL OR NCM_APLICAVEL.NCMA_FIM_VIGENCIA >= ''' + LDataAtual + ''')');
      LQuery.SQL.Add(LOrderBy);
      LQuery.SQL.Add('LIMIT 1');
      LQuery.Open;
      
      if not LQuery.Eof then
      begin
        ACSTeClassTrib.cClassTrib := LQuery.FieldByName('CLTR_CD').AsString;
        ACSTeClassTrib.CST := LQuery.FieldByName('SITR_CD').AsString;
      end;
      
      LQuery.Close;
    except
      on E: Exception do
        LQuery.Close;
    end;
  finally
    LQuery.Free;
  end;
end;

function TIntegradorNFeReforma.CalcularNFeComNCM(
  ANCM: string;
  AValor: TRTCDecimal;
  AAliquotaCBS: TRTCDecimal ;
  AAliquotaIBSUF: TRTCDecimal ;
  AAliquotaIBSMun: TRTCDecimal ;
  AValorIS: TRTCDecimal ;
  AData: TDateTime = 0;
  AUsarBancoDados: Boolean = True;
  ACRT: TCodigoRegimeTributario = CRT_NAO_OPTANTE
): TIBSCBSNFe;
var
  LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun: TRTCDecimal;
  LCSTeClassTrib: TIBSCBSNFe;
  LZero: TRTCDecimal;
begin
  { Buscar CST e cClassTrib automaticamente pelo NCM }
  ObterCSTeClassTribPorNCM(ANCM, toVendaComum, LCSTeClassTrib, '', AData);

  { Inicializar com valores padrao 2025-2026 }
  { Defaults de referencia 2025-2026 conforme ALIQUOTA_REFERENCIA
    (V0.0.7 e V0066): CBS 0,90 | IBS-UF 0,10 | IBS-Municipal 0,00 }
  LZero := TRTCDecimalUtil.Zero;
  LAliquotaCBS := TRTCDecimalUtil.DeCurrency(0.90);
  LAliquotaIBSUF := TRTCDecimalUtil.DeCurrency(0.10);
  LAliquotaIBSMun := LZero;

  { Se solicitado, buscar do banco }
  if AUsarBancoDados then
  begin
    ObterAliquotasDoDb(LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun, AData);
  end
  else
  begin
    { Usar valores fornecidos ou padroes }
    if TRTCDecimalUtil.Maior(AAliquotaCBS, LZero) then LAliquotaCBS := AAliquotaCBS;
    if TRTCDecimalUtil.Maior(AAliquotaIBSUF, LZero) then LAliquotaIBSUF := AAliquotaIBSUF;
    if TRTCDecimalUtil.Maior(AAliquotaIBSMun, LZero) then LAliquotaIBSMun := AAliquotaIBSMun;
  end;

  { Calcular valores }
  CalcularValores(AValor, LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun, Ord(ACRT), AData, LCSTeClassTrib.cClassTrib, '', Result);

  { Preencher CST e cClassTrib automaticamente }
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;

  { Preencher IS se fornecido }
  Result.ValorIS := AValorIS;
end;

function TIntegradorNFeReforma.CalcularNFeCompleto(
  ANCM: string;
  AUF: string;
  ACidade: Integer;
  AValor: TRTCDecimal;
  ATipoOperacao: TTipoOperacao;
  AData: TDateTime;
  ACFOP: string;
  AQuantidade: TRTCDecimal ;
  ACRT: TCodigoRegimeTributario = CRT_NAO_OPTANTE;
  ATpDoc: Integer = 0;
  ATipoEnteGov: TTipoEnteGovernamental = teUniao;
  ACompraGov: Boolean = False;
  AEstornoCredito: Boolean = False;
  AAjusteCompetencia: Boolean = False
): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
  LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun: TRTCDecimal;
  LQuery: TFDQuery;
  LDataAtual, LDataStr: string;
  LResultadoIS: TResultadoIS;
  LValidacoes: TValidacoesReforma;
  LParams: TParametrosValidacaoIS;
  LZero: TRTCDecimal;
  LCem: TRTCDecimal;
  { W4.1 - Compra Governamental }
  LRedutorCompraGov: TRTCDecimal;
  LTransferenciaCBS: TRTCDecimal;
  LValorEfetCBS, LValorEfetIBSUF, LValorEfetIBSMun: TRTCDecimal;
  LAliqEfetCBS, LAliqEfetIBSUF, LAliqEfetIBSMun: TRTCDecimal;
  LIsCompraGov: Boolean;
  { W4.3 - Estorno de Crédito }
  LValorIBSEstCred, LValorCBSEstCred: TRTCDecimal;
  LIsEstornoCredito: Boolean;
  { W4.2 - Ajuste de Competência }
  LValorCBSAjuste, LValorIBSUFAjuste, LValorIBSMunAjuste: TRTCDecimal;
  LIndicadorAjuste: Integer;
  LIsAjusteCompetencia: Boolean;
begin
  Result.Clear;
  LZero := TRTCDecimalUtil.Zero;

  { Validar entrada }
  if TRTCDecimalUtil.MenorOuIgual(AValor, LZero) then
    Exit;

  { Data padrao }
  if AData = 0 then
    AData := Now;

  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  { ===== PASSO 1: Buscar CST e cClassTrib pelo NCM ===== }
  { Novo: Passar CFOP para mapeamento automatico }
  ObterCSTeClassTribPorNCM(ANCM, ATipoOperacao, LCSTeClassTrib, ACFOP, AData);

  { ===== PASSO 2: Buscar aliquotas do banco baseado em CST, cClassTrib, UF, Cidade e Data ===== }
  { Defaults de referencia 2025-2026 conforme ALIQUOTA_REFERENCIA
    (V0.0.7 e V0066): CBS 0,90 | IBS-UF 0,10 | IBS-Municipal 0,00 }
  LAliquotaCBS := TRTCDecimalUtil.DeCurrency(0.90);
  LAliquotaIBSUF := TRTCDecimalUtil.DeCurrency(0.10);
  LAliquotaIBSMun := LZero;

  if FConnection <> nil then
  begin
    try
      { Buscar aliquota CBS pela combinacao CST + cClassTrib + UF + Municipio + Data }
      LQuery := TFDQuery.Create(nil);
      try
        LQuery.Connection := FConnection;
        LQuery.SQL.Clear;
        LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
        LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 2'); { CBS = ID 2 }
        LQuery.SQL.Add('  AND ALRE_SITR_CD = :pCST');
        LQuery.SQL.Add('  AND ALRE_CLTR_CD = :pClassTrib');
        LQuery.SQL.Add('  AND ALRE_UF_SIGLA = :pUF');
        if ACidade > 0 then
          LQuery.SQL.Add('  AND (ALRE_MUNI_CD = ' + IntToStr(ACidade) + ' OR ALRE_MUNI_CD IS NULL)');
        LQuery.SQL.Add('  AND ALRE_INICIO_VIGENCIA <= ''' + LDataStr + '''');
        LQuery.SQL.Add('  AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= ''' + LDataStr + ''')');
        LQuery.SQL.Add('ORDER BY ALRE_MUNI_CD DESC, ALRE_INICIO_VIGENCIA DESC');
        LQuery.SQL.Add('LIMIT 1');
        LQuery.ParamByName('pCST').AsString := LCSTeClassTrib.CST;
        LQuery.ParamByName('pClassTrib').AsString := LCSTeClassTrib.cClassTrib;
        LQuery.ParamByName('pUF').AsString := AUF;
        LQuery.Open;

        if not LQuery.Eof then
          LAliquotaCBS := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ALRE_VALOR').AsCurrency);
      finally
        LQuery.Free;
      end;

      { Buscar aliquota IBS-UF }
      LQuery := TFDQuery.Create(nil);
      try
        LQuery.Connection := FConnection;
        LQuery.SQL.Clear;
        LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
        LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 3'); { IBS-UF = ID 3 }
        LQuery.SQL.Add('  AND ALRE_SITR_CD = :pCST');
        LQuery.SQL.Add('  AND ALRE_CLTR_CD = :pClassTrib');
        LQuery.SQL.Add('  AND ALRE_UF_SIGLA = :pUF');
        if ACidade > 0 then
          LQuery.SQL.Add('  AND (ALRE_MUNI_CD = ' + IntToStr(ACidade) + ' OR ALRE_MUNI_CD IS NULL)');
        LQuery.SQL.Add('  AND ALRE_INICIO_VIGENCIA <= ''' + LDataStr + '''');
        LQuery.SQL.Add('  AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= ''' + LDataStr + ''')');
        LQuery.SQL.Add('ORDER BY ALRE_MUNI_CD DESC, ALRE_INICIO_VIGENCIA DESC');
        LQuery.SQL.Add('LIMIT 1');
        LQuery.ParamByName('pCST').AsString := LCSTeClassTrib.CST;
        LQuery.ParamByName('pClassTrib').AsString := LCSTeClassTrib.cClassTrib;
        LQuery.ParamByName('pUF').AsString := AUF;
        LQuery.Open;

        if not LQuery.Eof then
          LAliquotaIBSUF := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ALRE_VALOR').AsCurrency);
      finally
        LQuery.Free;
      end;

      { Buscar aliquota IBS-Municipio }
      LQuery := TFDQuery.Create(nil);
      try
        LQuery.Connection := FConnection;
        LQuery.SQL.Clear;
        LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
        LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 4'); { IBS-Mun = ID 4 }
        LQuery.SQL.Add('  AND ALRE_SITR_CD = :pCST');
        LQuery.SQL.Add('  AND ALRE_CLTR_CD = :pClassTrib');
        LQuery.SQL.Add('  AND ALRE_UF_SIGLA = :pUF');
        if ACidade > 0 then
          LQuery.SQL.Add('  AND (ALRE_MUNI_CD = ' + IntToStr(ACidade) + ' OR ALRE_MUNI_CD IS NULL)');
        LQuery.SQL.Add('  AND ALRE_INICIO_VIGENCIA <= ''' + LDataStr + '''');
        LQuery.SQL.Add('  AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= ''' + LDataStr + ''')');
        LQuery.SQL.Add('ORDER BY ALRE_MUNI_CD DESC, ALRE_INICIO_VIGENCIA DESC');
        LQuery.SQL.Add('LIMIT 1');
        LQuery.ParamByName('pCST').AsString := LCSTeClassTrib.CST;
        LQuery.ParamByName('pClassTrib').AsString := LCSTeClassTrib.cClassTrib;
        LQuery.ParamByName('pUF').AsString := AUF;
        LQuery.Open;

        if not LQuery.Eof then
          LAliquotaIBSMun := TRTCDecimalUtil.DeCurrency(LQuery.FieldByName('ALRE_VALOR').AsCurrency);
      finally
        LQuery.Free;
      end;
    except
      { Em caso de erro, mantem valores padrao }
    end;
  end;

  { ===== PASSO 3: Calcular valores com as aliquotas obtidas (CBS/IBS) ===== }
  { O calculo do IS (PASSO 4) e feito DEPOIS de CalcularValores porque esse
    metodo reinicializa os campos de IS (vBCIS / AliquotaIS / ValorIS) durante
    o calculo de CBS/IBS. }
  CalcularValores(AValor, LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun, Ord(ACRT), AData, LCSTeClassTrib.cClassTrib, AUF, Result);

  { ===== PASSO 4: Imposto Seletivo (IS) - nucleo compativel com o Java ===== }
  { A base e a quantidade do item sao informadas pelo chamador (notafiscal_menu).
    O nucleo uRTCCalculoIS resolve CSTIS/cClassTribIS, as aliquotas ad valorem e
    ad rem e avalia as expressoes de TRATAMENTO_TRIBUTARIO. }
  LResultadoIS := TCalculoIS.Calcular(FConnection, ANCM, LCSTeClassTrib.cClassTrib,
    AData, AValor, AQuantidade);

  Result.TemIS := LResultadoIS.TemIS;
  Result.AvisoIS := LResultadoIS.Aviso;

  { As validacoes do IS (paridade com o Java) sao devolvidas como dados
    nomeados no resultado; nunca interrompem o fluxo da nota por si so. }
  Result.ValidacoesIS := LResultadoIS.Validacoes;
  Result.TemValidacaoIS := LResultadoIS.TemValidacao;

  if LResultadoIS.TemIS then
  begin
    Result.CSTIS := LResultadoIS.CSTIS;
    Result.cClassTribIS := LResultadoIS.cClassTribIS;
    Result.vBCIS := LResultadoIS.vBCIS;
    Result.AliquotaIS := LResultadoIS.pIS;
    Result.AliquotaISAdRem := LResultadoIS.adRemIS;
    Result.uTribIS := LResultadoIS.uTrib;
    Result.qTribIS := LResultadoIS.qTrib;
    Result.ValorIS := LResultadoIS.vIS;
  end
  else
  begin
    Result.CSTIS := '';
    Result.cClassTribIS := '';
    Result.AliquotaIS := LZero;
    Result.AliquotaISAdRem := LZero;
    Result.uTribIS := '';
    Result.qTribIS := LZero;
    Result.ValorIS := LZero;
  end;

  { ===== PASSO 4.1: Validacoes do IS que dependem do tipo do documento =====
    Regras "IS so NF-e 55/NFC-e 65" (ImpostoSeletivoNaoAdmitidoTipoDfeException
    do Java) e "ad rem exige quantidade/unidade" (ErroGenericoValidacaoException).
    So sao aplicadas quando o tpDoc e informado; nesse caso a primeira
    validacao reprovada interrompe o calculo, como no Java. Sem tpDoc, a
    validacao e ignorada - o Java tambem nao valida o tipo do documento. }
  if ATpDoc > 0 then
  begin
    LParams.TpDoc := ATpDoc;
    LParams.QuantidadeItem := AQuantidade;
    LParams.UnidadeItem := '';
    LParams.QuantidadeIS := AQuantidade;
    LParams.UnidadeIS := LResultadoIS.uTrib;
    LParams.AliquotaAdValoremInformada := LZero;
    LParams.AliquotaAdRemInformada := LZero;
    LParams.GrupoISInformado := True;

    TCalculoIS.Validar(FConnection, ANCM, AData, LParams, LValidacoes);
    if Length(LValidacoes) > 0 then
      raise EValidacaoReforma.Create(LValidacoes[0].Codigo,
        LValidacoes[0].Mensagem);
  end;

  { ===== PASSO 5: Recalcular total de tributos incluindo IS ===== }
  Result.TotalTributos := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(Result.ValorCBS, Result.TotalIBS), Result.ValorIS), 2);
  Result.vNFeTot := TRTCDecimalUtil.Arredondar(
    TRTCDecimalUtil.Somar(AValor, Result.TotalTributos), 2);

  { ===== PASSO 5.5 (Passo 8/9): Credito Presumido de Operacao (gCredPresOper) ===== }
  { Regra rCredPresExige: consulta TRATAMENTO_TRIBUTARIO e desconta dos totalizadores }
  CalcularCredPresOper(AValor, Result.cClassTrib, ANCM, Result);

  { ===== PASSO 6: Compra Governamental (W4.1) ===== }
  { Se ACompraGov = True, buscar redutor e percentual de transferência,
    calcular rateio União/Estado/Município conforme Java TributacaoCompraGovernamentalDomain.getValoresEfetivos() }
  if ACompraGov then
  begin
    LRedutorCompraGov := ObterRedutorCompraGov(AData);
    LTransferenciaCBS := ObterPercentualTransferenciaCBS(AData);

    LIsCompraGov := CalcularCompraGovernamental(
      AValor, LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun,
      LRedutorCompraGov, ATipoEnteGov, LTransferenciaCBS, AData,
      LValorEfetCBS, LValorEfetIBSUF, LValorEfetIBSMun,
      LAliqEfetCBS, LAliqEfetIBSUF, LAliqEfetIBSMun);

    if LIsCompraGov then
    begin
      { Aplicar valores efetivos da compra governamental }
      Result.ValorCBS := LValorEfetCBS;
      Result.ValorIBSUF := LValorEfetIBSUF;
      Result.ValorIBSMun := LValorEfetIBSMun;
      Result.pAliqEfetCBS := LAliqEfetCBS;
      Result.pAliqEfetIBSUF := LAliqEfetIBSUF;
      Result.pAliqEfetIBSMun := LAliqEfetIBSMun;

      { Recalcular totalizadores }
      Result.TotalIBS := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Somar(Result.ValorIBSUF, Result.ValorIBSMun), 2);
      Result.TotalCBS := Result.ValorCBS;
      Result.TotalTributos := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(Result.ValorCBS, Result.TotalIBS), Result.ValorIS), 2);
      Result.vNFeTot := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Somar(AValor, Result.TotalTributos), 2);

      { Marcar flag de compra governamental }
      Result.TemCompraGov := True;
    end
    else
    begin
      Result.TemCompraGov := False;
    end;
  end
  else
  begin
    { F7: sem entrada de compra governamental - o grupo sempre omitido
      (o Java tambem nao o emite sem temCompraGovernamental). }
    Result.TemCompraGov := False;
  end;

  { ===== PASSO 6.1: Estorno de Crédito (W4.3) ===== }
  { Se AEstornoCredito = True, buscar configuração e calcular estorno
    conforme Java EstornoCreditoDomain + EstornoCreditoAccumulator (acumulador imutável) }
  if AEstornoCredito then
  begin
    LIsEstornoCredito := CalcularEstornoCredito(
      AValor, LCSTeClassTrib.cClassTrib, LCSTeClassTrib.CST, AData,
      LValorIBSEstCred, LValorCBSEstCred);

    if LIsEstornoCredito then
    begin
      Result.vIBSEstCred := LValorIBSEstCred;
      Result.vCBSEstCred := LValorCBSEstCred;
      Result.TemEstornoCredito := True;
    end
    else
    begin
      Result.vIBSEstCred := LZero;
      Result.vCBSEstCred := LZero;
      Result.TemEstornoCredito := False;
    end;
  end
  else
  begin
    Result.vIBSEstCred := LZero;
    Result.vCBSEstCred := LZero;
    Result.TemEstornoCredito := False;
  end;

  { ===== PASSO 6.2: Ajuste de Competência (W4.2) ===== }
  { Se AAjusteCompetencia = True, buscar configuração e calcular ajuste
    conforme Java AjusteCompetenciaDomain
    Regra: se mês operação ≠ mês apuração → diferir crédito / ajustar base }
  if AAjusteCompetencia then
  begin
    LIsAjusteCompetencia := CalcularAjusteCompetencia(
      AValor, LCSTeClassTrib.cClassTrib, LCSTeClassTrib.CST, AData,
      LValorCBSAjuste, LValorIBSUFAjuste, LValorIBSMunAjuste,
      LIndicadorAjuste);

    if LIsAjusteCompetencia then
    begin
      { Preserva o ajuste separadamente dos tributos calculados. A
        persistência usa estes campos nas colunas *_AJUSTE e não os valores
        normais de IBS/CBS. }
      Result.ValorAjusteCBS := LValorCBSAjuste;
      Result.ValorAjusteIBSUF := LValorIBSUFAjuste;
      Result.ValorAjusteIBSMun := LValorIBSMunAjuste;
      Result.ValorAjusteIBS := TRTCDecimalUtil.Somar(
        LValorIBSUFAjuste, LValorIBSMunAjuste);
      Result.IndicadorAjuste := LIndicadorAjuste;

      { Aplicar valores de ajuste - somar aos valores calculados }
      Result.ValorCBS := TRTCDecimalUtil.Somar(Result.ValorCBS, LValorCBSAjuste);
      Result.ValorIBSUF := TRTCDecimalUtil.Somar(Result.ValorIBSUF, LValorIBSUFAjuste);
      Result.ValorIBSMun := TRTCDecimalUtil.Somar(Result.ValorIBSMun, LValorIBSMunAjuste);

      { Recalcular aliquotas efetivas se base > 0 }
      if TRTCDecimalUtil.Maior(Result.vBC, LZero) then
      begin
        Result.pAliqEfetCBS := TRTCDecimalUtil.Arredondar(
          TRTCDecimalUtil.Multiplicar(
            TRTCDecimalUtil.Dividir(Result.ValorCBS, Result.vBC), LCem), 4);
        Result.pAliqEfetIBSUF := TRTCDecimalUtil.Arredondar(
          TRTCDecimalUtil.Multiplicar(
            TRTCDecimalUtil.Dividir(Result.ValorIBSUF, Result.vBC), LCem), 4);
        Result.pAliqEfetIBSMun := TRTCDecimalUtil.Arredondar(
          TRTCDecimalUtil.Multiplicar(
            TRTCDecimalUtil.Dividir(Result.ValorIBSMun, Result.vBC), LCem), 4);
      end;

      { Recalcular totalizadores }
      Result.TotalIBS := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Somar(Result.ValorIBSUF, Result.ValorIBSMun), 2);
      Result.TotalCBS := Result.ValorCBS;
      Result.TotalTributos := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(Result.ValorCBS, Result.TotalIBS), Result.ValorIS), 2);
      Result.vNFeTot := TRTCDecimalUtil.Arredondar(
        TRTCDecimalUtil.Somar(AValor, Result.TotalTributos), 2);

      { Marcar flag de ajuste de competência }
      Result.TemAjusteCompetencia := True;
    end
    else
    begin
      Result.ValorAjusteCBS := LZero;
      Result.ValorAjusteIBSUF := LZero;
      Result.ValorAjusteIBSMun := LZero;
      Result.ValorAjusteIBS := LZero;
      Result.IndicadorAjuste := 0;
      Result.TemAjusteCompetencia := False;
    end;
  end
  else
  begin
    Result.ValorAjusteCBS := LZero;
    Result.ValorAjusteIBSUF := LZero;
    Result.ValorAjusteIBSMun := LZero;
    Result.ValorAjusteIBS := LZero;
    Result.IndicadorAjuste := 0;
    Result.TemAjusteCompetencia := False;
  end;

  { ===== PASSO 6.5: Flags de presenca dos grupos (paridade Java F7) =====
    As flags saem da SITUACAO_TRIBUTARIA do CST (SITR_IND_*), nao de
    heuristicas de prefixo de cClassTrib (defeitos D13/D15/D16/D18/D20). }
  Result.TemCalculoIBSCBS :=
    CSTFlagSituacaoTributaria(Result.CST, 'SITR_IND_GIBSCBS', AData);
  Result.TemMonofasia :=
    CSTFlagSituacaoTributaria(Result.CST, 'SITR_IND_GIBSCBSMONO', AData);
  Result.TemReducao :=
    CSTFlagSituacaoTributaria(Result.CST, 'SITR_IND_GRED', AData);
  Result.TemDiferimento :=
    CSTFlagSituacaoTributaria(Result.CST, 'SITR_IND_GDIF', AData);
  Result.TemTribRegular :=
    TRTCDecimalUtil.Diferente(Result.tributacaoRegularCBS.tributoDevido, LZero) or
    TRTCDecimalUtil.Diferente(Result.tributacaoRegularIBSUF.tributoDevido, LZero) or
    TRTCDecimalUtil.Diferente(Result.tributacaoRegularIBSMun.tributoDevido, LZero);

  { ===== PASSO 7: Preencher CST e cClassTrib ===== }
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

{ ===== Passo 9: Overload com base de calculo composta ===== }
function TIntegradorNFeReforma.CalcularNFeCompleto(
  ANCM: string;
  AUF: string;
  ACidade: Integer;
  AvProd, AvFrete, AvSeg, AvOutro, AvII, AvDesc: TRTCDecimal;
  ATipoOperacao: TTipoOperacao;
  AData: TDateTime;
  ACFOP: string;
  AQuantidade: TRTCDecimal ;
  ACRT: TCodigoRegimeTributario = CRT_NAO_OPTANTE;
  ATpDoc: Integer = 0;
  ATipoEnteGov: TTipoEnteGovernamental = teUniao;
  ACompraGov: Boolean = False;
  AEstornoCredito: Boolean = False;
  AAjusteCompetencia: Boolean = False
): TIBSCBSNFe;
var
  LBaseComposta: TRTCDecimal;
  LZero: TRTCDecimal;
begin
  { Composicao da base de calculo conforme ElementoBaseCalculo do Java (§3.1) }
  { SOMA: vProd, vFrete, vSeg, vOutro, vII | SUBTRAI: vDesc }
  LZero := TRTCDecimalUtil.Zero;
  LBaseComposta := TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(
    TRTCDecimalUtil.Somar(AvProd, AvFrete), AvSeg), AvOutro), AvII), TRTCDecimalUtil.Negativo(AvDesc));

  if TRTCDecimalUtil.Menor(LBaseComposta, LZero) then
    LBaseComposta := LZero;

  { Delega para o fluxo completo existente com a base composta }
  Result := CalcularNFeCompleto(ANCM, AUF, ACidade, LBaseComposta, ATipoOperacao,
    AData, ACFOP, AQuantidade, ACRT, ATpDoc, ATipoEnteGov, ACompraGov, AEstornoCredito, AAjusteCompetencia);
end;

{ ===========================================================================
  Validações do Imposto Seletivo (sem interromper o fluxo)
  =========================================================================== }

function TIntegradorNFeReforma.ValidarItemIS(
  ANCM: string;
  AData: TDateTime;
  ATpDoc: Integer;
  AQuantidade: TRTCDecimal;
  AUnidade: string = '';
  AGrupoISInformado: Boolean = True
): TValidacoesReforma;
var
  LParams: TParametrosValidacaoIS;
  LValidacoes: TValidacoesReforma;
  LZero: TRTCDecimal;
begin
  Result := nil;
  LZero := TRTCDecimalUtil.Zero;

  LParams.TpDoc := ATpDoc;
  LParams.QuantidadeItem := AQuantidade;
  LParams.UnidadeItem := '';
  LParams.QuantidadeIS := AQuantidade;
  LParams.UnidadeIS := AUnidade;
  LParams.AliquotaAdValoremInformada := LZero;
  LParams.AliquotaAdRemInformada := LZero;
  LParams.GrupoISInformado := AGrupoISInformado;

  TCalculoIS.Validar(FConnection, ANCM, AData, LParams, LValidacoes);
  Result := LValidacoes;
end;

function TIntegradorNFeReforma.GetDebugInfo(AIBSCBSData: TIBSCBSNFe): string;
var
  LSB: TStringBuilder;
begin
  LSB := TStringBuilder.Create;
  try
    LSB.AppendLine('╔═══════════════════════════════════════════╗');
    LSB.AppendLine('║      DEBUG - Valores de Reforma NFe       ║');
    LSB.AppendLine('╚═══════════════════════════════════════════╝');
    LSB.AppendLine('');

    LSB.AppendLine('[BASE DE CÁLCULO]');
    LSB.AppendFormat('  Valor Base: R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vBC)]);
    LSB.AppendLine('');

    LSB.AppendLine('[CBS - Contribuição sobre Faturamento]');
    LSB.AppendFormat('  Alíquota:  %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.AliquotaCBS)]);
    LSB.AppendFormat('  Valor:     R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorCBS)]);
    LSB.AppendLine('');

    LSB.AppendLine('[IBS-UF - Por Estado]');
    LSB.AppendFormat('  Alíquota:  %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.AliquotaIBSUF)]);
    LSB.AppendFormat('  Valor:     R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorIBSUF)]);
    LSB.AppendLine('');

    LSB.AppendLine('[IBS-Município]');
    LSB.AppendFormat('  Alíquota:  %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.AliquotaIBSMun)]);
    LSB.AppendFormat('  Valor:     R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorIBSMun)]);
    LSB.AppendLine('');

    LSB.AppendLine('[Imposto Seletivo]');
    LSB.AppendFormat('  Valor:     R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorIS)]);
    LSB.AppendLine('');

    LSB.AppendLine('[TOTALIZADORES]');
    LSB.AppendFormat('  Total IBS:       R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.TotalIBS)]);
    LSB.AppendFormat('  Total CBS:       R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.TotalCBS)]);
    LSB.AppendFormat('  Total Tributos:  R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.TotalTributos)]);
    LSB.AppendLine('');

    LSB.AppendLine('[Crédito Presumido]');
    LSB.AppendFormat('  Crédito IBS:              R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCredPresIBS)]);
    LSB.AppendFormat('  Crédito IBS Cond. Susp.: R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCredPresCondSusIBS)]);
    LSB.AppendFormat('  Crédito CBS:             R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCredPresCBS)]);
    LSB.AppendFormat('  Crédito CBS Cond. Susp.: R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCredPresCondSusCBS)]);
    LSB.AppendLine('');

    LSB.AppendLine('[Fatores de Transição]');
    LSB.AppendFormat('  Origem:  %.4f (%.2f%%)' + #13#10, [AIBSCBSData.FatorOrigem, AIBSCBSData.FatorOrigem * 100]);
    LSB.AppendFormat('  Destino: %.4f (%.2f%%)' + #13#10, [AIBSCBSData.FatorDestino, AIBSCBSData.FatorDestino * 100]);
    LSB.AppendFormat('  Valor Origem Aplicado: R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorOrigemAplicado)]);

    Result := LSB.ToString;
  finally
    LSB.Free;
  end;
end;

function TIntegradorNFeReforma.ObterTodosCamposFormatados(AIBSCBSData: TIBSCBSNFe): string;
var
  LSB: TStringBuilder;
begin
  LSB := TStringBuilder.Create;
  try
    LSB.AppendLine('╔═════════════════════════════════════════════════════════════════╗');
    LSB.AppendLine('║          TODOS OS 70 CAMPOS - NFe Reforma Tributária           ║');
    LSB.AppendLine('╚═════════════════════════════════════════════════════════════════╝');
    LSB.AppendLine('');

    { 1. IDENTIFICADORES (3 campos) }
    LSB.AppendLine('1. IDENTIFICADORES');
    LSB.AppendFormat('   CST:                    "%s"' + #13#10, [AIBSCBSData.CST]);
    LSB.AppendFormat('   cClassTrib:             "%s"' + #13#10, [AIBSCBSData.cClassTrib]);
    LSB.AppendFormat('   indDoacao:              %d' + #13#10, [AIBSCBSData.indDoacao]);
    LSB.AppendLine('');

    { 2. BASE DE CÁLCULO (1 campo) }
    LSB.AppendLine('2. BASE DE CÁLCULO');
    LSB.AppendFormat('   vBC:                    R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vBC)]);
    LSB.AppendFormat('   vBCIS:                  R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vBCIS)]);
    LSB.AppendLine('');

    { 3. CBS - CONTRIBUIÇÃO SOBRE BENS E SERVIÇOS (6 campos) }
    LSB.AppendLine('3. CBS - CONTRIBUIÇÃO SOBRE BENS E SERVIÇOS');
    LSB.AppendFormat('   AliquotaCBS:            %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.AliquotaCBS)]);
    LSB.AppendFormat('   ValorCBS:               R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorCBS)]);
    LSB.AppendFormat('   pRedAliqCBS:            %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.pRedAliqCBS)]);
    LSB.AppendFormat('   pAliqEfetCBS:           %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.pAliqEfetCBS)]);
    LSB.AppendFormat('   vDifCBS:                R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vDifCBS)]);
    LSB.AppendFormat('   vDevTribCBS:            R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vDevTribCBS)]);
    LSB.AppendLine('');

    { 4. IBS-UF - IMPOSTO SOBRE BENS E SERVIÇOS (Estado) (6 campos) }
    LSB.AppendLine('4. IBS-UF - IMPOSTO SOBRE BENS E SERVIÇOS (Estado)');
    LSB.AppendFormat('   AliquotaIBSUF:          %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.AliquotaIBSUF)]);
    LSB.AppendFormat('   ValorIBSUF:             R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorIBSUF)]);
    LSB.AppendFormat('   pRedAliqIBSUF:          %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.pRedAliqIBSUF)]);
    LSB.AppendFormat('   pAliqEfetIBSUF:         %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.pAliqEfetIBSUF)]);
    LSB.AppendFormat('   vDifIBSUF:              R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vDifIBSUF)]);
    LSB.AppendFormat('   vDevTribIBSUF:          R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vDevTribIBSUF)]);
    LSB.AppendLine('');

    { 5. IBS-MUNICÍPIO (6 campos) }
    LSB.AppendLine('5. IBS-MUNICÍPIO');
    LSB.AppendFormat('   AliquotaIBSMun:         %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.AliquotaIBSMun)]);
    LSB.AppendFormat('   ValorIBSMun:            R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorIBSMun)]);
    LSB.AppendFormat('   pRedAliqIBSMun:         %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.pRedAliqIBSMun)]);
    LSB.AppendFormat('   pAliqEfetIBSMun:        %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.pAliqEfetIBSMun)]);
    LSB.AppendFormat('   vDifIBSMun:             R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vDifIBSMun)]);
    LSB.AppendFormat('   vDevTribIBSMun:         R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vDevTribIBSMun)]);
    LSB.AppendLine('');

    { 6. IMPOSTO SELETIVO (3 campos) }
    LSB.AppendLine('6. IMPOSTO SELETIVO');
    LSB.AppendFormat('   AliquotaIS:             %.2f%%' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.AliquotaIS)]);
    LSB.AppendFormat('   ValorIS:                R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorIS)]);
    LSB.AppendLine('');

    { 7. TOTALIZADORES (4 campos) }
    LSB.AppendLine('7. TOTALIZADORES');
    LSB.AppendFormat('   TotalIBS:               R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.TotalIBS)]);
    LSB.AppendFormat('   TotalCBS:               R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.TotalCBS)]);
    LSB.AppendFormat('   TotalTributos:          R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.TotalTributos)]);
    LSB.AppendFormat('   vNFeTot:                R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vNFeTot)]);
    LSB.AppendLine('');

    { 8. CRÉDITO PRESUMIDO (4 campos) }
    LSB.AppendLine('8. CRÉDITO PRESUMIDO');
    LSB.AppendFormat('   vCredPresIBS:           R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCredPresIBS)]);
    LSB.AppendFormat('   vCredPresCondSusIBS:    R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCredPresCondSusIBS)]);
    LSB.AppendFormat('   vCredPresCBS:           R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCredPresCBS)]);
    LSB.AppendFormat('   vCredPresCondSusCBS:    R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCredPresCondSusCBS)]);
    LSB.AppendLine('');

    { 9. OPERAÇÕES MONOFÁSICAS (6 campos) }
    LSB.AppendLine('9. OPERAÇÕES MONOFÁSICAS');
    LSB.AppendFormat('   vIBSMono:               R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vIBSMono)]);
    LSB.AppendFormat('   vCBSMono:               R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCBSMono)]);
    LSB.AppendFormat('   vIBSMonoReten:          R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vIBSMonoReten)]);
    LSB.AppendFormat('   vCBSMonoReten:          R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCBSMonoReten)]);
    LSB.AppendFormat('   vIBSMonoRet:            R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vIBSMonoRet)]);
    LSB.AppendFormat('   vCBSMonoRet:            R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCBSMonoRet)]);
    LSB.AppendLine('');

    { 10. ESTORNO DE CRÉDITO (2 campos) }
    LSB.AppendLine('10. ESTORNO DE CRÉDITO');
    LSB.AppendFormat('   vIBSEstCred:            R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vIBSEstCred)]);
    LSB.AppendFormat('   vCBSEstCred:            R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.vCBSEstCred)]);
    LSB.AppendLine('');

    { 11. FATORES DE TRANSIÇÃO (3 campos) }
    LSB.AppendLine('11. FATORES DE TRANSIÇÃO (Origem vs Destino)');
    LSB.AppendFormat('   FatorOrigem:            %.4f (%.2f%%)' + #13#10, [AIBSCBSData.FatorOrigem, AIBSCBSData.FatorOrigem * 100]);
    LSB.AppendFormat('   FatorDestino:           %.4f (%.2f%%)' + #13#10, [AIBSCBSData.FatorDestino, AIBSCBSData.FatorDestino * 100]);
    LSB.AppendFormat('   ValorOrigemAplicado:    R$ %.2f' + #13#10, [TRTCDecimalUtil.DecimalParaCurrency(AIBSCBSData.ValorOrigemAplicado)]);
    LSB.AppendLine('');

    { RESUMO }
    LSB.AppendLine('═══════════════════════════════════════════════════════════════');
    LSB.AppendLine('TOTAL: 70 CAMPOS RETORNADOS');
    LSB.AppendLine('  3 Identificadores + 2 Base + 6 CBS + 6 IBS-UF + 6 IBS-Mun');
    LSB.AppendLine('  + 3 IS + 4 Totalizadores + 4 Créditos + 6 Monofase');
    LSB.AppendLine('  + 2 Estorno + 3 Transição + 2 Adicionais');
    LSB.AppendLine('═══════════════════════════════════════════════════════════════');

    Result := LSB.ToString;
  finally
    LSB.Free;
  end;
end;

{ ===== IMPLEMENTACOES DOS METODOS ESPECIFICOS POR CST ===== }

function TIntegradorNFeReforma.CalcularCST000(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe;
var
  LZero: TRTCDecimal;
begin
  { CST 000 - Operacao comum, sem isencao, sem diferencial }
  { Calculo padrao com todas as aliquotas normais }
  LZero := TRTCDecimalUtil.Zero;
  Result := CalcularNFe(AValor, LZero, LZero, LZero, LZero, AData, True);
  Result.CST := 'cst000';
end;

function TIntegradorNFeReforma.CalcularCST200(AValor: TRTCDecimal; ADiferencialAliq: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LAliquotaEfetivaCBS, LAliquotaEfetivaNFUF, LAliquotaEfetivaMun: TRTCDecimal;
  LCem: TRTCDecimal;
  LZero: TRTCDecimal;
begin
  { CST 200 - Operacao com diferencial de aliquota }
  { O diferencial E ADICIONADO a aliquota padrao }
  { Aliquota Efetiva = Aliquota Nominal + Diferencial }

  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);
  Result := CalcularNFe(AValor, LZero, LZero, LZero, LZero, AData, True);
  Result.CST := 'cst200';

  { Valida e aplica diferencial }
  if TRTCDecimalUtil.Diferente(ADiferencialAliq, LZero) then
  begin
    { Calcula aliquotas efetivas com diferencial adicionado }
    { Correcao (Passo 5): O diferencial deve ser aplicado sobre a aliquota efetiva (ja reduzida),
      preservando a pRedAliq calculada em CalcularValores, e nao sobre a aliquota nominal. }
    LAliquotaEfetivaCBS := TRTCDecimalUtil.Somar(Result.pAliqEfetCBS, ADiferencialAliq);
    LAliquotaEfetivaNFUF := TRTCDecimalUtil.Somar(Result.pAliqEfetIBSUF, ADiferencialAliq);
    LAliquotaEfetivaMun := TRTCDecimalUtil.Somar(Result.pAliqEfetIBSMun, ADiferencialAliq);

    { Recalcula os valores com as aliquotas efetivas }
    Result.ValorCBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(LAliquotaEfetivaCBS, LCem)), 2);
    Result.ValorIBSUF := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(LAliquotaEfetivaNFUF, LCem)), 2);
    Result.ValorIBSMun := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(LAliquotaEfetivaMun, LCem)), 2);

    { Marca o diferencial em cada tributo }
    Result.vDifCBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(ADiferencialAliq, LCem)), 2);
    Result.vDifIBSUF := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(ADiferencialAliq, LCem)), 2);
    Result.vDifIBSMun := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(ADiferencialAliq, LCem)), 2);

    { Atualiza aliquotas efetivas }
    Result.pAliqEfetCBS := LAliquotaEfetivaCBS;
    Result.pAliqEfetIBSUF := LAliquotaEfetivaNFUF;
    Result.pAliqEfetIBSMun := LAliquotaEfetivaMun;

    { Recalcula totalizadores }
    Result.TotalCBS := Result.ValorCBS;
    Result.TotalIBS := TRTCDecimalUtil.Somar(Result.ValorIBSUF, Result.ValorIBSMun);
    Result.TotalTributos := TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(Result.TotalCBS, Result.TotalIBS), Result.ValorIS);
    Result.vNFeTot := TRTCDecimalUtil.Somar(AValor, Result.TotalTributos);

    { Memoria de calculo }
    Result.memoriaCalculo := 'CST 200: Aliquota Nominal + Diferencial | ' +
      'CBS: ' + FloatToStr(TRTCDecimalUtil.ParaDouble(Result.AliquotaCBS)) + '% + ' + FloatToStr(TRTCDecimalUtil.ParaDouble(ADiferencialAliq)) + '% = ' + FloatToStr(TRTCDecimalUtil.ParaDouble(LAliquotaEfetivaCBS)) + '%';
  end;
end;

function TIntegradorNFeReforma.CalcularCST220(AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe;
var
  LZero: TRTCDecimal;
begin
  { CST 220 - Operacao isenta ou nao tributada }
  { Nao ha tributos para este CST }
  LZero := TRTCDecimalUtil.Zero;
  Result.Clear;

  Result.CST := 'cst220';
  Result.vBC := AValor;
  Result.vBCIS := LZero;

  { Todos os valores tributarios sao zero }
  Result.ValorCBS := LZero;
  Result.ValorIBSUF := LZero;
  Result.ValorIBSMun := LZero;
  Result.ValorIS := LZero;
  Result.TotalCBS := LZero;
  Result.TotalIBS := LZero;
  Result.TotalTributos := LZero;
  Result.vNFeTot := AValor;
end;

function TIntegradorNFeReforma.CalcularCST510(AValor: TRTCDecimal; APercentualReducao: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  vBaseReduzida: TRTCDecimal;
  LZero, LCem: TRTCDecimal;
begin
  { CST 510 - Com reducao de base de calculo }
  { Aplica reducao percentual a base de calculo }
  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);
  if TRTCDecimalUtil.Menor(APercentualReducao, LZero) then
    APercentualReducao := LZero;
  if TRTCDecimalUtil.Maior(APercentualReducao, LCem) then
    APercentualReducao := LCem;

  vBaseReduzida := TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Subtrair(TRTCDecimalUtil.Um, TRTCDecimalUtil.Dividir(APercentualReducao, LCem)));
  Result := CalcularNFe(vBaseReduzida, LZero, LZero, LZero, LZero, AData, True);
  Result.CST := 'cst510';

  { Marca a reducao aplicada }
  Result.pRedAliqCBS := APercentualReducao;
  Result.pRedAliqIBSUF := APercentualReducao;
  Result.pRedAliqIBSMun := APercentualReducao;
end;

function TIntegradorNFeReforma.CalcularCST550(AValor: TRTCDecimal; AAliquotaIBS: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LZero, LCem: TRTCDecimal;
begin
  { CST 550 - CBS isenta com aliquota especifica de IBS }
  { CBS zerado, IBS com aliquota especial }
  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);
  Result := CalcularNFe(AValor, LZero, LZero, LZero, LZero, AData, True);
  Result.CST := 'cst550';

  { Zera CBS }
  Result.ValorCBS := LZero;
  Result.pRedAliqCBS := LCem; { reducao de 100% }

  { Se aliquota especifica fornecida, aplica ao IBS }
  if TRTCDecimalUtil.Maior(AAliquotaIBS, LZero) then
  begin
    Result.AliquotaIBSUF := AAliquotaIBS;
    Result.ValorIBSUF := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AAliquotaIBS, LCem)), 2);
  end;
end;

function TIntegradorNFeReforma.CalcularCST620(AValor: TRTCDecimal; APercentualCredito: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun: TRTCDecimal;
  LZero, LCem: TRTCDecimal;
begin
  { CST 620 - Monofasico com credito presumido }
  { Operacao sujeita ao regime monofasico com credito presumido }

  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);

  { Validacao do percentual de credito }
  if TRTCDecimalUtil.Menor(APercentualCredito, LZero) then
    APercentualCredito := LZero;
  if TRTCDecimalUtil.Maior(APercentualCredito, LCem) then
    APercentualCredito := LCem;

  Result := CalcularNFe(AValor, LZero, LZero, LZero, LZero, AData, True);
  Result.CST := 'cst620';

  { Obtem aliquotas para monofasia }
  LAliquotaCBS := Result.AliquotaCBS;
  LAliquotaIBSUF := Result.AliquotaIBSUF;
  LAliquotaIBSMun := Result.AliquotaIBSMun;
  
  { Popula estrutura de monofasia }
  PopularMonofasia('620', AValor, LAliquotaCBS, LAliquotaIBSUF, LAliquotaIBSMun, Result.grupoMonofasia);
  
  { Aplica credito presumido (percentual do tributo devido) }
  if TRTCDecimalUtil.Maior(APercentualCredito, LZero) then
  begin
    Result.vCredPresIBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(Result.ValorIBSUF, TRTCDecimalUtil.Dividir(APercentualCredito, LCem)), 2);
    Result.vCredPresCBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(Result.ValorCBS, TRTCDecimalUtil.Dividir(APercentualCredito, LCem)), 2);

    { Reduz os totais pelo credito }
    Result.TotalIBS := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Subtrair(Result.TotalIBS, Result.vCredPresIBS), 2);
    Result.TotalCBS := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Subtrair(Result.TotalCBS, Result.vCredPresCBS), 2);
    Result.TotalTributos := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(Result.TotalCBS, Result.TotalIBS), Result.ValorIS), 2);
    Result.vNFeTot := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Somar(AValor, Result.TotalTributos), 2);
  end;

  { Memoria de calculo }
  Result.memoriaCalculo := 'CST 620: Monofasico com Credito Presumido | ' +
    'Credito: ' + FloatToStr(TRTCDecimalUtil.ParaDouble(APercentualCredito)) + '% | ' +
    'Tributo Monofasico: ' + FloatToStr(TRTCDecimalUtil.ParaDouble(Result.grupoMonofasia.tributoMonofasico.valor));
end;

function TIntegradorNFeReforma.CalcularCST800(AValor: TRTCDecimal; AAliquotaSubstituicao: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LZero, LCem: TRTCDecimal;
begin
  { CST 800 - Com substituicao tributaria }
  { Aliquota de substituicao aplicada ao inves das normais }

  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);

  { Validacao: aliquota de substituicao deve estar entre 0 e 100 }
  if TRTCDecimalUtil.Menor(AAliquotaSubstituicao, LZero) then
    AAliquotaSubstituicao := LZero;
  if TRTCDecimalUtil.Maior(AAliquotaSubstituicao, LCem) then
    AAliquotaSubstituicao := LCem;

  Result.Clear;

  Result.CST := 'cst800';
  Result.vBC := AValor;

  if TRTCDecimalUtil.Maior(AAliquotaSubstituicao, LZero) then
  begin
    { Aplica aliquota de substituicao (padrao para CBS) }
    { Pode ser estendido para suportar diferentes tributos }
    Result.AliquotaCBS := AAliquotaSubstituicao;
    Result.ValorCBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AValor, TRTCDecimalUtil.Dividir(AAliquotaSubstituicao, LCem)), 2);
    Result.TotalCBS := Result.ValorCBS;
    Result.TotalTributos := Result.ValorCBS;
    Result.pAliqEfetCBS := AAliquotaSubstituicao;
  end;

  Result.vNFeTot := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Somar(AValor, Result.TotalTributos), 2);
  Result.memoriaCalculo := 'CST 800: Substituicao Tributaria | Aliquota: ' + FloatToStr(TRTCDecimalUtil.ParaDouble(AAliquotaSubstituicao)) + '%';
end;

function TIntegradorNFeReforma.CalcularCST810(AValor: TRTCDecimal; APercentualCredito: TRTCDecimal ; ADiferencial: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LZero, LCem: TRTCDecimal;
begin
  { CST 810 - Com credito presumido e diferencial }
  { Combina CST 620 (credito) com CST 200 (diferencial) }
  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);
  Result := CalcularNFe(AValor, ADiferencial, LZero, LZero, LZero, AData, True);
  Result.CST := 'cst810';

  { Aplica credito presumido (como em CST 620) }
  if TRTCDecimalUtil.Maior(APercentualCredito, LZero) then
  begin
    Result.vCredPresIBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(Result.ValorIBSUF, TRTCDecimalUtil.Dividir(APercentualCredito, LCem)), 2);
    Result.vCredPresCBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(Result.ValorCBS, TRTCDecimalUtil.Dividir(APercentualCredito, LCem)), 2);

    { Reduz os totais pelo crédito }
    Result.TotalIBS := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Subtrair(Result.TotalIBS, Result.vCredPresIBS), 2);
    Result.TotalCBS := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Subtrair(Result.TotalCBS, Result.vCredPresCBS), 2);
    Result.TotalTributos := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(Result.TotalCBS, Result.TotalIBS), Result.ValorIS), 2);
    Result.vNFeTot := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Somar(AValor, Result.TotalTributos), 2);
  end;
end;

function TIntegradorNFeReforma.CalcularCST811(AValor: TRTCDecimal; APercentualDevolucao: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LZero, LCem: TRTCDecimal;
begin
  { CST 811 - Com devolucao de tributo }
  { Calculo normal com devolucao parcial de tributos }

  LZero := TRTCDecimalUtil.Zero;
  LCem := TRTCDecimalUtil.DeInteiro(100);

  { Validacao: percentual de devolucao deve estar entre 0 e 100 }
  if TRTCDecimalUtil.Menor(APercentualDevolucao, LZero) then
    APercentualDevolucao := LZero;
  if TRTCDecimalUtil.Maior(APercentualDevolucao, LCem) then
    APercentualDevolucao := LCem;

  Result := CalcularNFe(AValor, LZero, LZero, LZero, LZero, AData, True);
  Result.CST := 'cst811';

  { Aplica devolucao de tributos }
  if TRTCDecimalUtil.Maior(APercentualDevolucao, LZero) then
  begin
    Result.vDevTribCBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(Result.ValorCBS, TRTCDecimalUtil.Dividir(APercentualDevolucao, LCem)), 2);
    Result.vDevTribIBSUF := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(Result.ValorIBSUF, TRTCDecimalUtil.Dividir(APercentualDevolucao, LCem)), 2);
    Result.vDevTribIBSMun := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(Result.ValorIBSMun, TRTCDecimalUtil.Dividir(APercentualDevolucao, LCem)), 2);

    { Reduz os totais pela devolucao }
    Result.TotalCBS := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Subtrair(Result.TotalCBS, Result.vDevTribCBS), 2);
    Result.TotalIBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Subtrair(Result.TotalIBS, TRTCDecimalUtil.Somar(Result.vDevTribIBSUF, Result.vDevTribIBSMun)), 2);
    Result.TotalTributos := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(Result.TotalCBS, Result.TotalIBS), Result.ValorIS), 2);
    Result.vNFeTot := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Somar(AValor, Result.TotalTributos), 2);
  end;

  { Memoria de calculo }
  Result.memoriaCalculo := 'CST 811: Devolucao de Tributo | ' +
    'Devolucao: ' + FloatToStr(TRTCDecimalUtil.ParaDouble(APercentualDevolucao)) + '% | ' +
    'Tributo Devolvido CBS: ' + FloatToStr(TRTCDecimalUtil.ParaDouble(Result.vDevTribCBS));
end;

{ ===== VERSOES COM NCM ===== }

function TIntegradorNFeReforma.CalcularCST000ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST000(AValor, AData);
  ObterCSTeClassTribPorNCM(ANCM, toVendaComum, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

function TIntegradorNFeReforma.CalcularCST200ComNCM(ANCM: string; AValor: TRTCDecimal; ADiferencialAliq: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST200(AValor, ADiferencialAliq, AData);
  ObterCSTeClassTribPorNCM(ANCM, toVendaComum, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

function TIntegradorNFeReforma.CalcularCST220ComNCM(ANCM: string; AValor: TRTCDecimal; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST220(AValor, AData);
  ObterCSTeClassTribPorNCM(ANCM, toVendaComum, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

function TIntegradorNFeReforma.CalcularCST510ComNCM(ANCM: string; AValor: TRTCDecimal; APercentualReducao: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST510(AValor, APercentualReducao, AData);
  ObterCSTeClassTribPorNCM(ANCM, toRemessaProcessamento, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

function TIntegradorNFeReforma.CalcularCST550ComNCM(ANCM: string; AValor: TRTCDecimal; AAliquotaIBS: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST550(AValor, AAliquotaIBS, AData);
  ObterCSTeClassTribPorNCM(ANCM, toVendaComum, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

function TIntegradorNFeReforma.CalcularCST620ComNCM(ANCM: string; AValor: TRTCDecimal; APercentualCredito: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST620(AValor, APercentualCredito, AData);
  ObterCSTeClassTribPorNCM(ANCM, toVendaComum, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

function TIntegradorNFeReforma.CalcularCST800ComNCM(ANCM: string; AValor: TRTCDecimal; AAliquotaSubstituicao: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST800(AValor, AAliquotaSubstituicao, AData);
  ObterCSTeClassTribPorNCM(ANCM, toVendaComum, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

function TIntegradorNFeReforma.CalcularCST810ComNCM(ANCM: string; AValor: TRTCDecimal; APercentualCredito: TRTCDecimal ; ADiferencial: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST810(AValor, APercentualCredito, ADiferencial, AData);
  ObterCSTeClassTribPorNCM(ANCM, toVendaComum, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

function TIntegradorNFeReforma.CalcularCST811ComNCM(ANCM: string; AValor: TRTCDecimal; APercentualDevolucao: TRTCDecimal ; AData: TDateTime = 0): TIBSCBSNFe;
var
  LCSTeClassTrib: TIBSCBSNFe;
begin
  Result := CalcularCST811(AValor, APercentualDevolucao, AData);
  ObterCSTeClassTribPorNCM(ANCM, toDevolucao, LCSTeClassTrib, '', AData);
  Result.CST := LCSTeClassTrib.CST;
  Result.cClassTrib := LCSTeClassTrib.cClassTrib;
end;

procedure TIntegradorNFeReforma.CalcularCredPresOper(
  AValor: TRTCDecimal;
  AcClassTrib: string;
  ANCM: string;
  var AResult: TIBSCBSNFe
);
var
  LQuery: TFDQuery;
  LExigeDesoneracao, LIncompativelSuspensao: Boolean;
  LPercentualCredito: TRTCDecimal;
  LCem: TRTCDecimal;
begin
  { Passo 8: Credito Presumido de Operacao (gCredPresOper) }
  { Regra rCredPresExige: exige o grupo de desoneracao habilitado em TRATAMENTO_TRIBUTARIO
    e bloqueia o uso quando a SITUACAO_TRIBUTARIA for incompativel com Suspensao. }

  AResult.cCredPres := 0;
  AResult.vCredPresIBS := TRTCDecimalUtil.Zero;
  AResult.vCredPresCBS := TRTCDecimalUtil.Zero;
  AResult.vCredPresCondSusIBS := TRTCDecimalUtil.Zero;
  AResult.vCredPresCondSusCBS := TRTCDecimalUtil.Zero;

  if FConnection = nil then
    Exit;
  if not FConnection.Connected then
    Exit;

  LExigeDesoneracao := False;
  LIncompativelSuspensao := False;
  LPercentualCredito := TRTCDecimalUtil.Zero;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConnection;

    { Verifica flags em TRATAMENTO_TRIBUTARIO via TRATAMENTO_CLASSIFICACAO }
    LQuery.SQL.Text :=
      'SELECT ' +
      '  COALESCE(MAX(CASE WHEN TT.TRTR_EXPRESSAO_PERCENTUAL_DIFERIMENTO IS NOT NULL THEN 1 ELSE 0 END), 0) AS EXIGE_DESONERACAO ' +
      'FROM TRATAMENTO_CLASSIFICACAO TC ' +
      'JOIN TRATAMENTO_TRIBUTARIO TT ON TC.TRCL_TRTR_ID = TT.TRTR_ID ' +
      'WHERE TC.TRCL_CLTR_ID IN (SELECT CLTR_ID FROM CLASSIFICACAO_TRIBUTARIA WHERE CLTR_CD = :ccltrib)';
    LQuery.ParamByName('ccltrib').AsString := AcClassTrib;
    try
      LQuery.Open;
      LExigeDesoneracao := (LQuery.FieldByName('EXIGE_DESONERACAO').AsInteger > 0);
      LQuery.Close;
    except
      LExigeDesoneracao := False;
      LQuery.Close;
    end;

    { Se a classificacao exige desoneracao, habilita o credito presumido }
    if not LExigeDesoneracao then
      Exit;

    { Percentual do credito presumido: padrao de 10% sobre a base (parametro de negocio).
      Em producao, este percentual deve vir da tabela ALIQUOTA_PADRAO por UF/NCM. }
    LPercentualCredito := TRTCDecimalUtil.DeInteiro(10);
    LCem := TRTCDecimalUtil.DeInteiro(100);

    { Calcula o credito presumido sobre a base de calculo }
    AResult.cCredPres := 1; { codigo 1 = credito presumido de operacao }
    AResult.vCredPresIBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(
        TRTCDecimalUtil.Somar(AResult.ValorIBSUF, AResult.ValorIBSMun),
        TRTCDecimalUtil.Dividir(LPercentualCredito, LCem)
      ), 2);
    AResult.vCredPresCBS := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Multiplicar(AResult.ValorCBS, TRTCDecimalUtil.Dividir(LPercentualCredito, LCem)), 2);

    { Desconta dos totalizadores, conforme regra do SERPRO RTC }
    AResult.TotalIBS := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Subtrair(AResult.TotalIBS, AResult.vCredPresIBS), 2);
    AResult.TotalCBS := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Subtrair(AResult.TotalCBS, AResult.vCredPresCBS), 2);
    AResult.TotalTributos := TRTCDecimalUtil.Arredondar(
      TRTCDecimalUtil.Somar(TRTCDecimalUtil.Somar(AResult.TotalCBS, AResult.TotalIBS), AResult.ValorIS), 2);
    AResult.vNFeTot := TRTCDecimalUtil.Arredondar(TRTCDecimalUtil.Somar(AValor, AResult.TotalTributos), 2);
  finally
    LQuery.Free;
  end;
end;

function TIntegradorNFeReforma.CalcularNFe(AValor: TRTCDecimal): TIBSCBSNFe;
begin
  Result := CalcularNFe(AValor, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TIntegradorNFeReforma.CalcularNFe(
  AValor, AAliquotaCBS: TRTCDecimal): TIBSCBSNFe;
begin
  Result := CalcularNFe(AValor, AAliquotaCBS, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TIntegradorNFeReforma.CalcularNFe(
  AValor, AAliquotaCBS, AAliquotaIBSUF: TRTCDecimal): TIBSCBSNFe;
begin
  Result := CalcularNFe(AValor, AAliquotaCBS, AAliquotaIBSUF,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TIntegradorNFeReforma.CalcularNFe(
  AValor, AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal): TIBSCBSNFe;
begin
  Result := CalcularNFe(AValor, AAliquotaCBS, AAliquotaIBSUF,
    AAliquotaIBSMun, TRTCDecimalUtil.Zero);
end;

function TIntegradorNFeReforma.CalcularNFeCompleto(
  ANCM, AUF: string;
  ACidade: Integer;
  AValor: TRTCDecimal;
  ATipoOperacao: TTipoOperacao;
  AData: TDateTime;
  ACFOP: string): TIBSCBSNFe;
begin
  Result := CalcularNFeCompleto(ANCM, AUF, ACidade, AValor, ATipoOperacao,
    AData, ACFOP, TRTCDecimalUtil.Zero, CRT_NAO_OPTANTE, 0, teUniao,
    False, False, False);
end;

function TIntegradorNFeReforma.CalcularNFeCompleto(
  ANCM, AUF: string;
  ACidade: Integer;
  AvProd, AvFrete, AvSeg, AvOutro, AvII, AvDesc: TRTCDecimal;
  ATipoOperacao: TTipoOperacao;
  AData: TDateTime;
  ACFOP: string): TIBSCBSNFe;
begin
  Result := CalcularNFeCompleto(ANCM, AUF, ACidade, AvProd, AvFrete, AvSeg,
    AvOutro, AvII, AvDesc, ATipoOperacao, AData, ACFOP, TRTCDecimalUtil.Zero,
    CRT_NAO_OPTANTE, 0, teUniao, False, False, False);
end;

function TIntegradorNFeReforma.CalcularNFeCompletoComOpcoes(
  ANCM: string;
  AUF: string;
  ACidade: Integer;
  AValor: TRTCDecimal;
  ATipoOperacao: TTipoOperacao;
  AData: TDateTime;
  const AOpcoes: TNFeOpcoesAvancadas): TIBSCBSNFe;
begin
  ValidarOpcoesAvancadas(AOpcoes);
  Result := CalcularNFeCompleto(
    ANCM, AUF, ACidade, AValor, ATipoOperacao, AData,
    AOpcoes.CFOP, AOpcoes.Quantidade, AOpcoes.CRT, AOpcoes.TpDoc,
    AOpcoes.TipoEnteGov, AOpcoes.CompraGov, AOpcoes.EstornoCredito,
    AOpcoes.AjusteCompetencia);
end;

function TIntegradorNFeReforma.CalcularNFeCompletoComOpcoes(
  ANCM: string;
  AUF: string;
  ACidade: Integer;
  AvProd, AvFrete, AvSeg, AvOutro, AvII, AvDesc: TRTCDecimal;
  ATipoOperacao: TTipoOperacao;
  AData: TDateTime;
  const AOpcoes: TNFeOpcoesAvancadas): TIBSCBSNFe;
begin
  ValidarOpcoesAvancadas(AOpcoes);
  Result := CalcularNFeCompleto(
    ANCM, AUF, ACidade, AvProd, AvFrete, AvSeg, AvOutro, AvII, AvDesc,
    ATipoOperacao, AData, AOpcoes.CFOP, AOpcoes.Quantidade, AOpcoes.CRT,
    AOpcoes.TpDoc, AOpcoes.TipoEnteGov, AOpcoes.CompraGov,
    AOpcoes.EstornoCredito, AOpcoes.AjusteCompetencia);
end;

procedure TIntegradorNFeReforma.ValidarOpcoesAvancadas(
  const AOpcoes: TNFeOpcoesAvancadas);
begin
  if (Ord(AOpcoes.CRT) < Ord(CRT_NAO_OPTANTE)) or
     (Ord(AOpcoes.CRT) > Ord(CRT_OPTANTE_PENDENTE)) then
    raise EArgumentException.Create(
      'CRT invalido nas opcoes avancadas; use TNFeOpcoesAvancadas.Padrao ou informe um CRT valido.');

  if AOpcoes.CompraGov and
     ((Ord(AOpcoes.TipoEnteGov) < Ord(teUniao)) or
      (Ord(AOpcoes.TipoEnteGov) > Ord(teComiteGestorIBS))) then
    raise EArgumentException.Create(
      'TipoEnteGov invalido para compra governamental.');
end;

function TIntegradorNFeReforma.CalcularNFeComNCM(
  ANCM: string;
  AValor: TRTCDecimal): TIBSCBSNFe;
begin
  Result := CalcularNFeComNCM(ANCM, AValor, TRTCDecimalUtil.Zero,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TIntegradorNFeReforma.CalcularNFeComNCM(
  ANCM: string;
  AValor, AAliquotaCBS: TRTCDecimal): TIBSCBSNFe;
begin
  Result := CalcularNFeComNCM(ANCM, AValor, AAliquotaCBS,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TIntegradorNFeReforma.CalcularNFeComNCM(
  ANCM: string;
  AValor, AAliquotaCBS, AAliquotaIBSUF: TRTCDecimal): TIBSCBSNFe;
begin
  Result := CalcularNFeComNCM(ANCM, AValor, AAliquotaCBS, AAliquotaIBSUF,
    TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

function TIntegradorNFeReforma.CalcularNFeComNCM(
  ANCM: string;
  AValor, AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun: TRTCDecimal): TIBSCBSNFe;
begin
  Result := CalcularNFeComNCM(ANCM, AValor, AAliquotaCBS, AAliquotaIBSUF,
    AAliquotaIBSMun, TRTCDecimalUtil.Zero);
end;

function TIntegradorNFeReforma.CalcularCST200(
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST200(AValor, TRTCDecimalUtil.DeTexto('0.2'), AData);
end;

function TIntegradorNFeReforma.CalcularCST200ComNCM(
  ANCM: string;
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST200ComNCM(ANCM, AValor, TRTCDecimalUtil.DeTexto('0.2'), AData);
end;

function TIntegradorNFeReforma.CalcularCST510(
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST510(AValor, TRTCDecimalUtil.DeInteiro(30), AData);
end;

function TIntegradorNFeReforma.CalcularCST510ComNCM(
  ANCM: string;
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST510ComNCM(ANCM, AValor, TRTCDecimalUtil.DeInteiro(30), AData);
end;

function TIntegradorNFeReforma.CalcularCST550(
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST550(AValor, TRTCDecimalUtil.Zero, AData);
end;

function TIntegradorNFeReforma.CalcularCST550ComNCM(
  ANCM: string;
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST550ComNCM(ANCM, AValor, TRTCDecimalUtil.Zero, AData);
end;

function TIntegradorNFeReforma.CalcularCST620(
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST620(AValor, TRTCDecimalUtil.DeInteiro(5), AData);
end;

function TIntegradorNFeReforma.CalcularCST620ComNCM(
  ANCM: string;
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST620ComNCM(ANCM, AValor, TRTCDecimalUtil.DeInteiro(5), AData);
end;

function TIntegradorNFeReforma.CalcularCST800(
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST800(AValor, TRTCDecimalUtil.Zero, AData);
end;

function TIntegradorNFeReforma.CalcularCST800ComNCM(
  ANCM: string;
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST800ComNCM(ANCM, AValor, TRTCDecimalUtil.Zero, AData);
end;

function TIntegradorNFeReforma.CalcularCST810(
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST810(AValor, TRTCDecimalUtil.DeInteiro(5),
    TRTCDecimalUtil.Zero, AData);
end;

function TIntegradorNFeReforma.CalcularCST810(
  AValor, APercentualCredito: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST810(AValor, APercentualCredito, TRTCDecimalUtil.Zero, AData);
end;

function TIntegradorNFeReforma.CalcularCST810ComNCM(
  ANCM: string;
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST810ComNCM(ANCM, AValor, TRTCDecimalUtil.DeInteiro(5),
    TRTCDecimalUtil.Zero, AData);
end;

function TIntegradorNFeReforma.CalcularCST810ComNCM(
  ANCM: string;
  AValor, APercentualCredito: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST810ComNCM(ANCM, AValor, APercentualCredito,
    TRTCDecimalUtil.Zero, AData);
end;

function TIntegradorNFeReforma.CalcularCST811(
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST811(AValor, TRTCDecimalUtil.DeInteiro(10), AData);
end;

function TIntegradorNFeReforma.CalcularCST811ComNCM(
  ANCM: string;
  AValor: TRTCDecimal;
  AData: TDateTime): TIBSCBSNFe;
begin
  Result := CalcularCST811ComNCM(ANCM, AValor, TRTCDecimalUtil.DeInteiro(10), AData);
end;

end.
