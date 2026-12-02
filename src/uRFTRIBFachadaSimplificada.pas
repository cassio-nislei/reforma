unit uRFTRIBFachadaSimplificada;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  uRFTRIBDecimal,
  uRFTRIBRepositorio,
  uRFTRIBClassificacao,
  uRFTRIBBaseCalculo,
  uRFTRIBRegimeRegular,
  uRFTRIBSimplesNacional,
  uRFTRIBRegime,
  uRFTRIBCompraGovernamental;

type
  ERFTRIBFachadaSimplificada = class(Exception);
  ERFTRIBFachadaEntradaInvalida = class(ERFTRIBFachadaSimplificada);
  ERFTRIBFachadaNCMAmbiguo = class(ERFTRIBFachadaSimplificada);
  ERFTRIBFachadaClassificacaoNaoResolvida = class(ERFTRIBFachadaSimplificada);
  ERFTRIBFachadaRegimeNaoSuportado = class(ERFTRIBFachadaSimplificada);

  { Tipo de documento fiscal }
  TRFTRIBFachadaTipoDocumento = (
    tfdNFe = 55,
    tfdNFCe = 65
  );

  { Regime tributario do emitente }
  TRFTRIBFachadaRegime = (
    trRegular,
    trSimplesNacional
  );

  { Natureza da operacao }
  TRFTRIBFachadaNatureza = (
    fnaBem,
    fnaServico,
    fnaNaoInformada
  );

  { Entrada rica por item para a fachada engine-facing }
  TRFTRIBFachadaItemEntrada = record
    NCM: string;                           { 8 digitos }
    NBS: string;                           { opcional, para servicos/IS }
    CFOP: Integer;                         { codigo CFOP }
    UFDestino: string;                     { UF destino (2 chars) }
    MunicipioDestinoId: Int64;             { IBGE municipio destino }
    Ano: Integer;                          { ano da operacao }
    TipoDocumento: TRFTRIBFachadaTipoDocumento;
    Natureza: TRFTRIBFachadaNatureza;
    Regime: TRFTRIBFachadaRegime;
    { Simples Nacional }
    CRT: Integer;                          { 1, 2, 3 }
    TemTpRegimeIBSCBS: Boolean;
    TpRegimeIBSCBS: Integer;               { 1 ou 2 }
    { Componentes de base de calculo }
    vProd: TRFTRIBDecimal;
    vFrete: TRFTRIBDecimal;
    vSeg: TRFTRIBDecimal;
    vOutro: TRFTRIBDecimal;
    vII: TRFTRIBDecimal;
    vIS: TRFTRIBDecimal;
    vDesc: TRFTRIBDecimal;
    vPIS: TRFTRIBDecimal;
    vCOFINS: TRFTRIBDecimal;
    vICMS: TRFTRIBDecimal;
    vICMSUFDest: TRFTRIBDecimal;
    vFCP: TRFTRIBDecimal;
    vFCPUFDest: TRFTRIBDecimal;
    vICMSMono: TRFTRIBDecimal;
    vISSQN: TRFTRIBDecimal;
    { Compra Governamental }
    TemCompraGov: Boolean;
    { Aliquotas nominais (ja resolvidas pelo chamador, se disponiveis) }
    TemAliquotaCBSNominal: Boolean;
    AliquotaCBSNominal: TRFTRIBDecimal;
    TemAliquotaIBSUFNominal: Boolean;
    AliquotaIBSUFNominal: TRFTRIBDecimal;
    TemAliquotaIBSMunNominal: Boolean;
    AliquotaIBSMunNominal: TRFTRIBDecimal;
    { Reducao/Diferimento (ja resolvidos pelo chamador, se disponiveis) }
    TemReducaoCBS: Boolean;
    ReducaoCBS: TRFTRIBDecimal;
    TemReducaoIBSUF: Boolean;
    ReducaoIBSUF: TRFTRIBDecimal;
    TemReducaoIBSMun: Boolean;
    ReducaoIBSMun: TRFTRIBDecimal;
    TemDiferimentoCBS: Boolean;
    DiferimentoCBSPercentual: TRFTRIBDecimal;
    DiferimentoCBSExpressao: string;
    TemDiferimentoIBSUF: Boolean;
    DiferimentoIBSUFPercentual: TRFTRIBDecimal;
    DiferimentoIBSUFExpressao: string;
    TemDiferimentoIBSMun: Boolean;
    DiferimentoIBSMunPercentual: TRFTRIBDecimal;
    DiferimentoIBSMunExpressao: string;
    { Tributacao regular (monofasia/desoneracao/compra gov) }
    TemTributacaoRegular: Boolean;
    TributacaoRegularCST: string;
    TributacaoRegularCClassTrib: string;
    TemAliquotaCBSRegular: Boolean;
    AliquotaCBSRegular: TRFTRIBDecimal;
    TemAliquotaIBSUFRegular: Boolean;
    AliquotaIBSUFRegular: TRFTRIBDecimal;
    TemAliquotaIBSMunRegular: Boolean;
    AliquotaIBSMunRegular: TRFTRIBDecimal;
  end;

  TRFTRIBFachadaTributoItem = record
    GrupoPresente: Boolean;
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

  TRFTRIBFachadaTributacaoRegular = record
    TemTributacaoRegular: Boolean;
    CBS: TRFTRIBFachadaTributoItem;
    IBSUF: TRFTRIBFachadaTributoItem;
    IBSMun: TRFTRIBFachadaTributoItem;
  end;

  TRFTRIBFachadaItemResultado = record
    NCM: string;
    CST: string;
    CClassTrib: string;
    BaseCalculo: TRFTRIBDecimal;
    CBS: TRFTRIBFachadaTributoItem;
    IBSUF: TRFTRIBFachadaTributoItem;
    IBSMun: TRFTRIBFachadaTributoItem;
    ValorIBS: TRFTRIBDecimal;
    TotalTributos: TRFTRIBDecimal;
    Avisos: array of string;
    TributacaoRegular: TRFTRIBFachadaTributacaoRegular;
    TemCompraGov: Boolean;
    { Simples Nacional }
    EhSimples: Boolean;
    TemVRBSNItem: Boolean;
    VRBSNItem: TRFTRIBDecimal;
    TemTpRBSN: Boolean;
    TpRBSN: Integer;
    TemPIBS: Boolean;
    PIBS: TRFTRIBDecimal;
    TemPCBS: Boolean;
    PCBS: TRFTRIBDecimal;
    TemVIBS: Boolean;
    VIBS: TRFTRIBDecimal;
    TemVCBS: Boolean;
    VCBS: TRFTRIBDecimal;
    TemTotalItem: Boolean;
    TotalItem: TRFTRIBDecimal;
  end;

  TRFTRIBFachadaResultado = record
    Itens: array of TRFTRIBFachadaItemResultado;
    TotalGeral: TRFTRIBDecimal;
    TotalCBS: TRFTRIBDecimal;
    TotalIBSUF: TRFTRIBDecimal;
    TotalIBSMun: TRFTRIBDecimal;
    TotalIBS: TRFTRIBDecimal;
  end;

  TRFTRIBFachadaSimplificada = class
  private
    FRepositorio: TRFTRIBRepositorio;
    FClassificacao: TRFTRIBClassificacaoService;
    FRegimeRegular: TRFTRIBRegimeRegular;
    FSimplesNacional: TRFTRIBSimplesNacional;
    FCompraGov: TRFTRIBCompraGovernamental;
    function ConverterNatureza(ANatureza: TRFTRIBFachadaNatureza): TRFTRIBNatureza;
    function ConverterTipoDocumento(ATipo: TRFTRIBFachadaTipoDocumento): Integer;
    function ResolverClassificacaoPorNCM(
      const ANC: string;
      AData: TDateTime): string;
    function BuscarAliquotasPorClassificacao(
      const ACodigo: string;
      ATributoId: Int64;
      AData: TDateTime): TRFTRIBDecimal;
    function BuscarReducaoPorClassificacao(
      const ACodigo: string;
      ATributoId: Int64;
      AData: TDateTime): TRFTRIBDecimal;
    function BuscarDiferimentoPorClassificacao(
      const ACodigo: string;
      AData: TDateTime): TRFTRIBDiferimento;
    function CalcularItemRegimeRegular(
      const AEntrada: TRFTRIBFachadaItemEntrada;
      AData: TDateTime): TRFTRIBFachadaItemResultado;
    function CalcularItemSimplesNacional(
      const AEntrada: TRFTRIBFachadaItemEntrada;
      AData: TDateTime): TRFTRIBFachadaItemResultado;
    function ValidarEntradaItem(const AEntrada: TRFTRIBFachadaItemEntrada): Boolean;
  public
    constructor Create(ARepositorio: TRFTRIBRepositorio);
    function Calcular(const AItens: array of TRFTRIBFachadaItemEntrada): TRFTRIBFachadaResultado;
  end;

implementation

uses
  FireDAC.Comp.Client,
  FireDAC.Stan.Param;

constructor TRFTRIBFachadaSimplificada.Create(ARepositorio: TRFTRIBRepositorio);
begin
  inherited Create;
  if not Assigned(ARepositorio) then
    raise ERFTRIBFachadaSimplificada.Create(
      'O repositorio de regras nao foi informado.');
  FRepositorio := ARepositorio;
  FClassificacao := TRFTRIBClassificacaoService.Create(FRepositorio);
  FCompraGov := TRFTRIBCompraGovernamental.Create(FRepositorio);
end;

function TRFTRIBFachadaSimplificada.ConverterNatureza(
  ANatureza: TRFTRIBFachadaNatureza): TRFTRIBNatureza;
begin
  case ANatureza of
    fnaBem: Result := rnBem;
    fnaServico: Result := rnServico;
  else
    Result := rnNaoInformada;
  end;
end;

function TRFTRIBFachadaSimplificada.ConverterTipoDocumento(
  ATipo: TRFTRIBFachadaTipoDocumento): Integer;
begin
  case ATipo of
    tfdNFe: Result := RFTRIB_TP_DOC_NFE;
    tfdNFCe: Result := RFTRIB_TP_DOC_NFCE;
  else
    Result := RFTRIB_TP_DOC_NFE;
  end;
end;

function TRFTRIBFachadaSimplificada.ResolverClassificacaoPorNCM(
  const ANC: string;
  AData: TDateTime): string;
begin
  { Tenta resolver NCM -> cClassTrib unica.
    Se houver multipla classificacao vigente, falha explicitamente (ERFTRIBFachadaNCMAmbiguo).
    Se nao houver classificacao, falha explicitamente (ERFTRIBFachadaClassificacaoNaoResolvida). }
  try
    Result := FClassificacao.BuscarCodigoPorNCM(ANCM, AData);
  except
    on E: ERFTRIBClassificacaoNaoEncontrada do
      raise ERFTRIBFachadaClassificacaoNaoResolvida.CreateFmt(
        'Nenhuma classificacao vigente para NCM %s em %s.', [ANCM, FormatDateTime('yyyy-mm-dd', AData)]);
    on E: ERFTRIBClassificacao do
      if Pos('Mais de uma classificacao', E.Message) > 0 then
        raise ERFTRIBFachadaNCMAmbiguo.Create(E.Message)
      else
        raise ERFTRIBFachadaClassificacaoNaoResolvida.Create(E.Message);
  end;
end;

function TRFTRIBFachadaSimplificada.BuscarAliquotasPorClassificacao(
  const ACodigo: string;
  ATributoId: Int64;
  AData: TDateTime): TRFTRIBDecimal;
begin
  Result := FClassificacao.BuscarAliquotaAplicavelPercentual(
    ATributoId, '', 0, AData);
end;

function TRFTRIBFachadaSimplificada.BuscarReducaoPorClassificacao(
  const ACodigo: string;
  ATributoId: Int64;
  AData: TDateTime): TRFTRIBDecimal;
begin
  try
    Result := FClassificacao.BuscarPercentualReducao(ACodigo, ATributoId, AData);
  except
    on E: ERFTRIBReducaoNaoEncontrada do
      Result := TRFTRIBDecimalUtil.Zero;
  end;
end;

function TRFTRIBFachadaSimplificada.BuscarDiferimentoPorClassificacao(
  const ACodigo: string;
  AData: TDateTime): TRFTRIBDiferimento;
begin
  Result := FClassificacao.BuscarDiferimento(ACodigo, AData);
end;

function TRFTRIBFachadaSimplificada.ValidarEntradaItem(
  const AEntrada: TRFTRIBFachadaItemEntrada): Boolean;
var
  LNCM: string;
begin
  LNCM := Trim(AEntrada.NCM);
  if Length(LNCM) <> 8 then
    raise ERFTRIBFachadaEntradaInvalida.CreateFmt(
      'NCM deve conter exatamente 8 digitos: %s', [LNCM]);
  if AEntrada.Ano < 2026 then
    raise ERFTRIBFachadaEntradaInvalida.CreateFmt(
      'Ano invalido (minimo 2026): %d', [AEntrada.Ano]);
  if Trim(AEntrada.UFDestino) = '' then
    raise ERFTRIBFachadaEntradaInvalida.Create(
      'UF destino nao informado.');
  if AEntrada.MunicipioDestinoId <= 0 then
    raise ERFTRIBFachadaEntradaInvalida.Create(
      'Municipio destino invalido.');
  if AEntrada.CFOP <= 0 then
    raise ERFTRIBFachadaEntradaInvalida.Create(
      'CFOP nao informado.');
  Result := True;
end;

function TRFTRIBFachadaSimplificada.CalcularItemRegimeRegular(
  const AEntrada: TRFTRIBFachadaItemEntrada;
  AData: TDateTime): TRFTRIBFachadaItemResultado;
var
  LClassificacaoCBS: string;
  LClassificacaoIBSUF: string;
  LClassificacaoIBSMun: string;
  LInsumoReg: TRFTRIBRegimeRegularInsumo;
  LResultadoReg: TRFTRIBRegimeRegularResultado;
  LComponentes: TRFTRIBComponentesBaseCalculo;
  LAliquotaCBS: TRFTRIBDecimal;
  LAliquotaIBSUF: TRFTRIBDecimal;
  LAliquotaIBSMun: TRFTRIBDecimal;
  LReducaoCBS: TRFTRIBDecimal;
  LReducaoIBSUF: TRFTRIBDecimal;
  LReducaoIBSMun: TRFTRIBDecimal;
  LDiferimentoCBS: TRFTRIBDiferimento;
  LDiferimentoIBSUF: TRFTRIBDiferimento;
  LDiferimentoIBSMun: TRFTRIBDiferimento;
  I: Integer;
begin
  Result := Default(TRFTRIBFachadaItemResultado);
  Result.NCM := Trim(AEntrada.NCM);
  Result.EhSimples := False;

  { 1. Resolver NCM -> cClassTrib }
  LClassificacaoCBS := ResolverClassificacaoPorNCM(Result.NCM, AData);
  LClassificacaoIBSUF := LClassificacaoCBS;
  LClassificacaoIBSMun := LClassificacaoCBS;
  Result.CClassTrib := LClassificacaoCBS;

  { 2. Buscar CST da classificacao }
  { Precisa buscar a classificacao completa para obter o CST }
  var LClassif := FClassificacao.BuscarPorCodigo(LClassificacaoCBS, 1, AData); { tributo 1 = CBS }
  Result.CST := LClassif.CST;

  { 3. Componentes de base de calculo }
  LComponentes := Default(TRFTRIBComponentesBaseCalculo);
  LComponentes.vProd := AEntrada.vProd;
  LComponentes.vFrete := AEntrada.vFrete;
  LComponentes.vSeg := AEntrada.vSeg;
  LComponentes.vOutro := AEntrada.vOutro;
  LComponentes.vII := AEntrada.vII;
  LComponentes.vIS := AEntrada.vIS;
  LComponentes.vDesc := AEntrada.vDesc;
  LComponentes.vPIS := AEntrada.vPIS;
  LComponentes.vCOFINS := AEntrada.vCOFINS;
  LComponentes.vICMS := AEntrada.vICMS;
  LComponentes.vICMSUFDest := AEntrada.vICMSUFDest;
  LComponentes.vFCP := AEntrada.vFCP;
  LComponentes.vFCPUFDest := AEntrada.vFCPUFDest;
  LComponentes.vICMSMono := AEntrada.vICMSMono;
  LComponentes.vISSQN := AEntrada.vISSQN;

  { 4. Aliquotas: usa nominal se informado, senao busca por vigencia }
  if AEntrada.TemAliquotaCBSNominal then
    LAliquotaCBS := AEntrada.AliquotaCBSNominal
  else
    LAliquotaCBS := BuscarAliquotasPorClassificacao(LClassificacaoCBS, 1, AData);

  if AEntrada.TemAliquotaIBSUFNominal then
    LAliquotaIBSUF := AEntrada.AliquotaIBSUFNominal
  else
    LAliquotaIBSUF := BuscarAliquotasPorClassificacao(LClassificacaoIBSUF, 2, AData); { tributo 2 = IBS-UF }

  if AEntrada.TemAliquotaIBSMunNominal then
    LAliquotaIBSMun := AEntrada.AliquotaIBSMunNominal
  else
    LAliquotaIBSMun := BuscarAliquotasPorClassificacao(LClassificacaoIBSMun, 3, AData); { tributo 3 = IBS-Mun }

  { 5. Reducao: usa informada se disponivel, senao busca por vigencia }
  if AEntrada.TemReducaoCBS then
    LReducaoCBS := AEntrada.ReducaoCBS
  else
    LReducaoCBS := BuscarReducaoPorClassificacao(LClassificacaoCBS, 1, AData);

  if AEntrada.TemReducaoIBSUF then
    LReducaoIBSUF := AEntrada.ReducaoIBSUF
  else
    LReducaoIBSUF := BuscarReducaoPorClassificacao(LClassificacaoIBSUF, 2, AData);

  if AEntrada.TemReducaoIBSMun then
    LReducaoIBSMun := AEntrada.ReducaoIBSMun
  else
    LReducaoIBSMun := BuscarReducaoPorClassificacao(LClassificacaoIBSMun, 3, AData);

  { 6. Diferimento: usa informado se disponivel, senao busca por vigencia }
  if AEntrada.TemDiferimentoCBS then
  begin
    LDiferimentoCBS.TemDiferimento := True;
    LDiferimentoCBS.Percentual := AEntrada.DiferimentoCBSPercentual;
    LDiferimentoCBS.ExpressaoValor := AEntrada.DiferimentoCBSExpressao;
  end
  else
    LDiferimentoCBS := BuscarDiferimentoPorClassificacao(LClassificacaoCBS, AData);

  if AEntrada.TemDiferimentoIBSUF then
  begin
    LDiferimentoIBSUF.TemDiferimento := True;
    LDiferimentoIBSUF.Percentual := AEntrada.DiferimentoIBSUFPercentual;
    LDiferimentoIBSUF.ExpressaoValor := AEntrada.DiferimentoIBSUFExpressao;
  end
  else
    LDiferimentoIBSUF := BuscarDiferimentoPorClassificacao(LClassificacaoIBSUF, AData);

  if AEntrada.TemDiferimentoIBSMun then
  begin
    LDiferimentoIBSMun.TemDiferimento := True;
    LDiferimentoIBSMun.Percentual := AEntrada.DiferimentoIBSMunPercentual;
    LDiferimentoIBSMun.ExpressaoValor := AEntrada.DiferimentoIBSMunExpressao;
  end
  else
    LDiferimentoIBSMun := BuscarDiferimentoPorClassificacao(LClassificacaoIBSMun, AData);

  { 7. Montar insumo do regime regular }
  LInsumoReg := Default(TRFTRIBRegimeRegularInsumo);
  LInsumoReg.Componentes := LComponentes;
  LInsumoReg.Ano := AEntrada.Ano;
  LInsumoReg.Natureza := ConverterNatureza(AEntrada.Natureza);
  LInsumoReg.TipoDocumento := ConverterTipoDocumento(AEntrada.TipoDocumento);
  LInsumoReg.ClassificacaoCBS := FClassificacao.BuscarPorCodigo(LClassificacaoCBS, 1, AData);
  LInsumoReg.ClassificacaoIBSUF := FClassificacao.BuscarPorCodigo(LClassificacaoIBSUF, 2, AData);
  LInsumoReg.ClassificacaoIBSMun := FClassificacao.BuscarPorCodigo(LClassificacaoIBSMun, 3, AData);
  LInsumoReg.DiferimentoCBS := LDiferimentoCBS;
  LInsumoReg.DiferimentoIBSUF := LDiferimentoIBSUF;
  LInsumoReg.DiferimentoIBSMun := LDiferimentoIBSMun;
  LInsumoReg.TemReducaoCBS := not LReducaoCBS.IsZero;
  LInsumoReg.ReducaoCBS := LReducaoCBS;
  LInsumoReg.TemReducaoIBSUF := not LReducaoIBSUF.IsZero;
  LInsumoReg.ReducaoIBSUF := LReducaoIBSUF;
  LInsumoReg.TemReducaoIBSMun := not LReducaoIBSMun.IsZero;
  LInsumoReg.ReducaoIBSMun := LReducaoIBSMun;
  LInsumoReg.TemAliquotaCBS := True;
  LInsumoReg.AliquotaCBS := LAliquotaCBS;
  LInsumoReg.TemAliquotaIBSUF := True;
  LInsumoReg.AliquotaIBSUF := LAliquotaIBSUF;
  LInsumoReg.TemAliquotaIBSMun := True;
  LInsumoReg.AliquotaIBSMun := LAliquotaIBSMun;

  { 8. Compra Governamental }
  if AEntrada.TemCompraGov then
  begin
    var LCompraGovInsumo: TRFTRIBCompraGovInsumo;
    LCompraGovInsumo := Default(TRFTRIBCompraGovInsumo);
    LCompraGovInsumo.TemCompraGov := True;
    LCompraGovInsumo.BaseCalculo := TRFTRIBDecimalUtil.Zero; { sera calculado pelo regime regular }
    LCompraGovInsumo.DataOperacao := AData;
    LCompraGovInsumo.UF := AEntrada.UFDestino;
    LCompraGovInsumo.MunicipioId := AEntrada.MunicipioDestinoId;
    LCompraGovInsumo.TemRedutor := False; { sera buscado do banco }
    LCompraGovInsumo.TemTransferenciaCBS := False; { sera buscado do banco }
    var LCompraGovResultado := FCompraGov.Calcular(LCompraGovInsumo);
    { O redutor e transferencia serao aplicados no calculo do regime regular
      atraves da base com redutor e aliquotas ajustadas }
    LInsumoReg.TemTributacaoRegular := True;
    LInsumoReg.TributacaoRegularCST := Result.CST;
    LInsumoReg.TributacaoRegularCClassTrib := Result.CClassTrib;
    LInsumoReg.TributacaoRegularClassificacaoCBS := LInsumoReg.ClassificacaoCBS;
    LInsumoReg.TributacaoRegularClassificacaoIBSUF := LInsumoReg.ClassificacaoIBSUF;
    LInsumoReg.TributacaoRegularClassificacaoIBSMun := LInsumoReg.ClassificacaoIBSMun;
    LInsumoReg.TributacaoRegularTemAliquotaCBS := True;
    LInsumoReg.TributacaoRegularAliquotaCBS := LAliquotaCBS;
    LInsumoReg.TributacaoRegularTemAliquotaIBSUF := True;
    LInsumoReg.TributacaoRegularAliquotaIBSUF := LAliquotaIBSUF;
    LInsumoReg.TributacaoRegularTemAliquotaIBSMun := True;
    LInsumoReg.TributacaoRegularAliquotaIBSMun := LAliquotaIBSMun;
    Result.TemCompraGov := True;
  end;

  { 9. Tributacao regular (monofasia/desoneracao/Art. 463) }
  if AEntrada.TemTributacaoRegular then
  begin
    LInsumoReg.TemTributacaoRegular := True;
    LInsumoReg.TributacaoRegularCST := AEntrada.TributacaoRegularCST;
    LInsumoReg.TributacaoRegularCClassTrib := AEntrada.TributacaoRegularCClassTrib;
    LInsumoReg.TributacaoRegularClassificacaoCBS :=
      FClassificacao.BuscarPorCodigo(AEntrada.TributacaoRegularCClassTrib, 1, AData);
    LInsumoReg.TributacaoRegularClassificacaoIBSUF :=
      FClassificacao.BuscarPorCodigo(AEntrada.TributacaoRegularCClassTrib, 2, AData);
    LInsumoReg.TributacaoRegularClassificacaoIBSMun :=
      FClassificacao.BuscarPorCodigo(AEntrada.TributacaoRegularCClassTrib, 3, AData);
    LInsumoReg.TributacaoRegularTemAliquotaCBS := AEntrada.TemAliquotaCBSRegular;
    LInsumoReg.TributacaoRegularAliquotaCBS := AEntrada.AliquotaCBSRegular;
    LInsumoReg.TributacaoRegularTemAliquotaIBSUF := AEntrada.TemAliquotaIBSUFRegular;
    LInsumoReg.TributacaoRegularAliquotaIBSUF := AEntrada.AliquotaIBSUFRegular;
    LInsumoReg.TributacaoRegularTemAliquotaIBSMun := AEntrada.TemAliquotaIBSMunRegular;
    LInsumoReg.TributacaoRegularAliquotaIBSMun := AEntrada.AliquotaIBSMunRegular;
  end;

  { 10. Calcular }
  LResultadoReg := TRFTRIBRegimeRegular.CalcularItem(LInsumoReg);

  { 11. Converter resultado }
  Result.BaseCalculo := LResultadoReg.BaseCalculo;

  Result.CBS.GrupoPresente := LResultadoReg.CBS.GrupoPresente;
  Result.CBS.CST := LResultadoReg.CBS.CST;
  Result.CBS.CClassTrib := LResultadoReg.CBS.CClassTrib;
  Result.CBS.BaseCalculo := LResultadoReg.CBS.BaseCalculo;
  Result.CBS.AliquotaPercentual := LResultadoReg.CBS.AliquotaPercentual;
  Result.CBS.PercentualReducao := LResultadoReg.CBS.PercentualReducao;
  Result.CBS.AliquotaEfetiva := LResultadoReg.CBS.AliquotaEfetiva;
  Result.CBS.PercentualDiferimento := LResultadoReg.CBS.PercentualDiferimento;
  Result.CBS.ValorDiferido := LResultadoReg.CBS.ValorDiferido;
  Result.CBS.Valor := LResultadoReg.CBS.Valor;

  Result.IBSUF.GrupoPresente := LResultadoReg.IBSUF.GrupoPresente;
  Result.IBSUF.CST := LResultadoReg.IBSUF.CST;
  Result.IBSUF.CClassTrib := LResultadoReg.IBSUF.CClassTrib;
  Result.IBSUF.BaseCalculo := LResultadoReg.IBSUF.BaseCalculo;
  Result.IBSUF.AliquotaPercentual := LResultadoReg.IBSUF.AliquotaPercentual;
  Result.IBSUF.PercentualReducao := LResultadoReg.IBSUF.PercentualReducao;
  Result.IBSUF.AliquotaEfetiva := LResultadoReg.IBSUF.AliquotaEfetiva;
  Result.IBSUF.PercentualDiferimento := LResultadoReg.IBSUF.PercentualDiferimento;
  Result.IBSUF.ValorDiferido := LResultadoReg.IBSUF.ValorDiferido;
  Result.IBSUF.Valor := LResultadoReg.IBSUF.Valor;

  Result.IBSMun.GrupoPresente := LResultadoReg.IBSMun.GrupoPresente;
  Result.IBSMun.CST := LResultadoReg.IBSMun.CST;
  Result.IBSMun.CClassTrib := LResultadoReg.IBSMun.CClassTrib;
  Result.IBSMun.BaseCalculo := LResultadoReg.IBSMun.BaseCalculo;
  Result.IBSMun.AliquotaPercentual := LResultadoReg.IBSMun.AliquotaPercentual;
  Result.IBSMun.PercentualReducao := LResultadoReg.IBSMun.PercentualReducao;
  Result.IBSMun.AliquotaEfetiva := LResultadoReg.IBSMun.AliquotaEfetiva;
  Result.IBSMun.PercentualDiferimento := LResultadoReg.IBSMun.PercentualDiferimento;
  Result.IBSMun.ValorDiferido := LResultadoReg.IBSMun.ValorDiferido;
  Result.IBSMun.Valor := LResultadoReg.IBSMun.Valor;

  Result.ValorIBS := LResultadoReg.ValorIBS;
  Result.TotalTributos := LResultadoReg.TotalTributos;

  SetLength(Result.Avisos, Length(LResultadoReg.Avisos));
  for I := 0 to High(LResultadoReg.Avisos) do
    Result.Avisos[I] := LResultadoReg.Avisos[I];

  Result.TributacaoRegular.TemTributacaoRegular := LResultadoReg.TemTributacaoRegular;
  if LResultadoReg.TemTributacaoRegular then
  begin
    Result.TributacaoRegular.CBS.GrupoPresente := LResultadoReg.TributacaoRegularCBS.GrupoPresente;
    Result.TributacaoRegular.CBS.CST := LResultadoReg.TributacaoRegularCBS.CST;
    Result.TributacaoRegular.CBS.CClassTrib := LResultadoReg.TributacaoRegularCBS.CClassTrib;
    Result.TributacaoRegular.CBS.BaseCalculo := LResultadoReg.TributacaoRegularCBS.BaseCalculo;
    Result.TributacaoRegular.CBS.AliquotaPercentual := LResultadoReg.TributacaoRegularCBS.AliquotaPercentual;
    Result.TributacaoRegular.CBS.PercentualReducao := LResultadoReg.TributacaoRegularCBS.PercentualReducao;
    Result.TributacaoRegular.CBS.AliquotaEfetiva := LResultadoReg.TributacaoRegularCBS.AliquotaEfetiva;
    Result.TributacaoRegular.CBS.PercentualDiferimento := LResultadoReg.TributacaoRegularCBS.PercentualDiferimento;
    Result.TributacaoRegular.CBS.ValorDiferido := LResultadoReg.TributacaoRegularCBS.ValorDiferido;
    Result.TributacaoRegular.CBS.Valor := LResultadoReg.TributacaoRegularCBS.Valor;

    Result.TributacaoRegular.IBSUF.GrupoPresente := LResultadoReg.TributacaoRegularIBSUF.GrupoPresente;
    Result.TributacaoRegular.IBSUF.CST := LResultadoReg.TributacaoRegularIBSUF.CST;
    Result.TributacaoRegular.IBSUF.CClassTrib := LResultadoReg.TributacaoRegularIBSUF.CClassTrib;
    Result.TributacaoRegular.IBSUF.BaseCalculo := LResultadoReg.TributacaoRegularIBSUF.BaseCalculo;
    Result.TributacaoRegular.IBSUF.AliquotaPercentual := LResultadoReg.TributacaoRegularIBSUF.AliquotaPercentual;
    Result.TributacaoRegular.IBSUF.PercentualReducao := LResultadoReg.TributacaoRegularIBSUF.PercentualReducao;
    Result.TributacaoRegular.IBSUF.AliquotaEfetiva := LResultadoReg.TributacaoRegularIBSUF.AliquotaEfetiva;
    Result.TributacaoRegular.IBSUF.PercentualDiferimento := LResultadoReg.TributacaoRegularIBSUF.PercentualDiferimento;
    Result.TributacaoRegular.IBSUF.ValorDiferido := LResultadoReg.TributacaoRegularIBSUF.ValorDiferido;
    Result.TributacaoRegular.IBSUF.Valor := LResultadoReg.TributacaoRegularIBSUF.Valor;

    Result.TributacaoRegular.IBSMun.GrupoPresente := LResultadoReg.TributacaoRegularIBSMun.GrupoPresente;
    Result.TributacaoRegular.IBSMun.CST := LResultadoReg.TributacaoRegularIBSMun.CST;
    Result.TributacaoRegular.IBSMun.CClassTrib := LResultadoReg.TributacaoRegularIBSMun.CClassTrib;
    Result.TributacaoRegular.IBSMun.BaseCalculo := LResultadoReg.TributacaoRegularIBSMun.BaseCalculo;
    Result.TributacaoRegular.IBSMun.AliquotaPercentual := LResultadoReg.TributacaoRegularIBSMun.AliquotaPercentual;
    Result.TributacaoRegular.IBSMun.PercentualReducao := LResultadoReg.TributacaoRegularIBSMun.PercentualReducao;
    Result.TributacaoRegular.IBSMun.AliquotaEfetiva := LResultadoReg.TributacaoRegularIBSMun.AliquotaEfetiva;
    Result.TributacaoRegular.IBSMun.PercentualDiferimento := LResultadoReg.TributacaoRegularIBSMun.PercentualDiferimento;
    Result.TributacaoRegular.IBSMun.ValorDiferido := LResultadoReg.TributacaoRegularIBSMun.ValorDiferido;
    Result.TributacaoRegular.IBSMun.Valor := LResultadoReg.TributacaoRegularIBSMun.Valor;
  end;
end;

function TRFTRIBFachadaSimplificada.CalcularItemSimplesNacional(
  const AEntrada: TRFTRIBFachadaItemEntrada;
  AData: TDateTime): TRFTRIBFachadaItemResultado;
var
  LRegimeEntrada: TRFTRIBRegimeEntrada;
  LRegimeResultado: TRFTRIBRegimeResultado;
  LInsumoSN: TRFTRIBSimplesInsumo;
  LResultadoSN: TRFTRIBSimplesResultado;
  LComponentes: TRFTRIBComponentesBaseCalculo;
  LBaseResultado: TRFTRIBResultadoBaseCalculo;
begin
  Result := Default(TRFTRIBFachadaItemResultado);
  Result.NCM := Trim(AEntrada.NCM);
  Result.EhSimples := True;

  { Roteamento Simples Nacional via uRFTRIBRegime }
  LRegimeEntrada := Default(TRFTRIBRegimeEntrada);
  LRegimeEntrada.CRT := AEntrada.CRT;
  LRegimeEntrada.TemTpRegimeIBSCBS := AEntrada.TemTpRegimeIBSCBS;
  LRegimeEntrada.TpRegimeIBSCBS := AEntrada.TpRegimeIBSCBS;

  { A matriz de regime e tpRBSN devem vir resolvidas de fora (parametros do chamador).
    A fachada nao tem acesso ao banco para resolver a matriz completa.
    Regra: se o chamador nao fornecer Regime e TipoReceita resolvidos, falha explicitamente. }
  raise ERFTRIBFachadaRegimeNaoSuportado.Create(
    'Rota Simples Nacional requer Regime e tpRBSN resolvidos pelo chamador. ' +
    'A fachada nao resolve a matriz CRT x tpRegimeIBSCBS nem tpRBSN por vigencia. ' +
    'Use o regime regular ou forneca os parametros resolvidos explicitamente.');
end;

function TRFTRIBFachadaSimplificada.Calcular(
  const AItens: array of TRFTRIBFachadaItemEntrada): TRFTRIBFachadaResultado;
var
  LData: TDateTime;
  LItemResultado: TRFTRIBFachadaItemResultado;
  I: Integer;
  LTotalGeral: TRFTRIBDecimal;
  LTotalCBS: TRFTRIBDecimal;
  LTotalIBSUF: TRFTRIBDecimal;
  LTotalIBSMun: TRFTRIBDecimal;
begin
  Result := Default(TRFTRIBFachadaResultado);
  SetLength(Result.Itens, Length(AItens));

  LTotalGeral := TRFTRIBDecimalUtil.Zero;
  LTotalCBS := TRFTRIBDecimalUtil.Zero;
  LTotalIBSUF := TRFTRIBDecimalUtil.Zero;
  LTotalIBSMun := TRFTRIBDecimalUtil.Zero;

  for I := 0 to High(AItens) do
  begin
    ValidarEntradaItem(AItens[I]);

    { Usar a data da operacao do primeiro item como referencia, ou a data do proprio item }
    LData := EncodeDate(AItens[I].Ano, 1, 1);
    if AItens[I].Ano > 2026 then
      LData := EncodeDate(AItens[I].Ano, 1, 1);

    if AItens[I].Regime = trRegular then
      LItemResultado := CalcularItemRegimeRegular(AItens[I], LData)
    else
      LItemResultado := CalcularItemSimplesNacional(AItens[I], LData);

    Result.Itens[I] := LItemResultado;

    LTotalGeral := TRFTRIBDecimalUtil.SomarExato(LTotalGeral, LItemResultado.TotalTributos);
    if LItemResultado.CBS.GrupoPresente then
      LTotalCBS := TRFTRIBDecimalUtil.SomarExato(LTotalCBS, LItemResultado.CBS.Valor);
    if LItemResultado.IBSUF.GrupoPresente then
      LTotalIBSUF := TRFTRIBDecimalUtil.SomarExato(LTotalIBSUF, LItemResultado.IBSUF.Valor);
    if LItemResultado.IBSMun.GrupoPresente then
      LTotalIBSMun := TRFTRIBDecimalUtil.SomarExato(LTotalIBSMun, LItemResultado.IBSMun.Valor);
  end;

  Result.TotalGeral := LTotalGeral;
  Result.TotalCBS := LTotalCBS;
  Result.TotalIBSUF := LTotalIBSUF;
  Result.TotalIBSMun := LTotalIBSMun;
  Result.TotalIBS := TRFTRIBDecimalUtil.SomarExato(LTotalIBSUF, LTotalIBSMun);
end;

end.