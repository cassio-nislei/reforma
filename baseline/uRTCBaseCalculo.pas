unit uRTCBaseCalculo;

{
  Base de cálculo unificada (RG / IS / SN) - paridade com o motor oficial
  Java (SERPRO RTC).

  Referências Java (código-fonte-backend):
    - br.gov.serpro.rtc.api.model.input.basecalculo.enumeration.ElementoBaseCalculo
    - br.gov.serpro.rtc.api.model.input.basecalculo.enumeration.BaseCalculoBase
    - br.gov.serpro.rtc.api.model.input.basecalculo.enumeration.BaseCalculoNatureza
    - br.gov.serpro.rtc.api.model.input.basecalculo.enumeration.BaseCalculoOperacao
    - br.gov.serpro.rtc.api.model.input.basecalculo.ComponentesBaseCalculoInput
    - br.gov.serpro.rtc.api.model.output.basecalculo.BaseCalculoUnificadaOutput
    - br.gov.serpro.rtc.domain.service.basecalculo.BaseCalculoUnificadaService

  Regras implementadas (mesmo resultado do Java):
    1. Catálogo de 15 componentes (vProd, vFrete, vSeg, vOutro, vII, vIS,
       vDesc, vPIS, vCOFINS, vICMS, vICMSUFDest, vFCP, vFCPUFDest, vICMSMono,
       vISSQN) com operação (SOMA/SUBTRAI), bases aplicáveis (RG/IS/SN),
       natureza (BEM/SERVIÇO), vigência (ano início/fim) e modelos de
       documento válidos (55 = NF-e, 65 = NFC-e);
    2. Um componente compõe a base quando vigência + natureza + modelo
       atendem; caso contrário o valor é ignorado e um aviso é gerado
       (o aviso só é emitido quando o valor é diferente de zero);
    3. Base de cada uma das três bases: soma dos componentes SOMA menos a
       soma dos componentes SUBTRAI, com arredondamento interno em 8 casas
       decimais e modo HALF_EVEN (identico ao ArredondamentoUtils do Java);
    4. Documento fiscal diferente de 55/65 (ou não informado) é campo
       inválido, com a mesma mensagem do Java (CampoInvalidoException).

  Observação: esta unit não altera a forma de uso do notafiscal_menu; a
  integração do cálculo no fluxo da nota é feita na fase F8, exclusivamente
  por acréscimo de dados de entrada.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCDecimal;

const
  { Modelo do documento fiscal aceito pela base unificada (NF-e). }
  TP_DOC_BASE_NFE = 55;
  { Modelo do documento fiscal aceito pela base unificada (NFC-e). }
  TP_DOC_BASE_NFCE = 65;

  { Mensagem de campo invalido - copia literal do Java (CampoInvalidoException). }
  MSG_TP_DOC_INVALIDO =
    'Tipo de documento deve ser 55 (NF-e) ou 65 (NFC-e)';

  { Avisos de composicao - copia literal das mensagens do Java. }
  MSG_NAO_COMPOE_ANO =
    'Campo %s não compõe as bases para o ano %d (vigência %d–%d) e foi ignorado no cálculo';
  MSG_NAO_COMPOE_NATUREZA =
    'Campo %s não compõe as bases para a natureza %s (aplicável apenas a %s) e foi ignorado no cálculo';
  MSG_NAO_COMPOE_MODELO =
    'Campo %s não compõe as bases para o documento modelo %d e foi ignorado no cálculo';

type
  { Bases de calculo - paridade com BaseCalculoBase (RG, IS, SN). }
  TBaseCalculoBase = (bcRG, bcIS, bcSN);

  { Operacao do componente - paridade com BaseCalculoOperacao. }
  TBaseCalculoOperacao = (boSoma, boSubtrai);

  { Natureza da operacao.
    bnQualquer equivale ao null do Java no catalogo de elementos (vale para
    bem e servico); bnNaoInformada equivale ao null do Java no parametro da
    operacao (natureza nao informada). }
  TBaseCalculoNatureza = (bnQualquer, bnBEM, bnServico, bnNaoInformada);

  TElementoBaseCalculo = record
    Tag: string;
    Operacao: TBaseCalculoOperacao;
    Bases: set of TBaseCalculoBase;
    Natureza: TBaseCalculoNatureza;
    AnoInicio: Integer;
    AnoFim: Integer;
    TiposDocumentoValidos: set of Byte;
    function TipoValido(ATpDoc: Integer): Boolean;
    function CompoeBase(AAno: Integer; ANatureza: TBaseCalculoNatureza;
      ATpDoc: Integer): Boolean;
    function MotivoNaoComposicao(AAno: Integer; ANatureza: TBaseCalculoNatureza;
      ATpDoc: Integer): string;
  end;

  TElementosBaseCalculo = array of TElementoBaseCalculo;

  { Componentes da base de calculo - paridade com ComponentesBaseCalculoInput.
    Um componente nao informado equivale a zero, exatamente como no Java
    (campo ausente = null = zero no calculo). }
  TComponentesBaseCalculo = record
    vProd: TRTCDecimal;
    vFrete: TRTCDecimal;
    vSeg: TRTCDecimal;
    vOutro: TRTCDecimal;
    vII: TRTCDecimal;
    vIS: TRTCDecimal;
    vDesc: TRTCDecimal;
    vPIS: TRTCDecimal;
    vCOFINS: TRTCDecimal;
    vICMS: TRTCDecimal;
    vICMSUFDest: TRTCDecimal;
    vFCP: TRTCDecimal;
    vFCPUFDest: TRTCDecimal;
    vICMSMono: TRTCDecimal;
    vISSQN: TRTCDecimal;
    function Valor(const AElemento: TElementoBaseCalculo): TRTCDecimal;
  end;

  TResultadoBaseCalculo = record
    BaseRG: TRTCDecimal;
    BaseIS: TRTCDecimal;
    BaseSN: TRTCDecimal;
    Avisos: array of string;
  end;

  EBaseCalculoCampoInvalido = class(Exception);

  TCalculoBaseCalculo = class
  public
    { Catalogo dos 15 componentes, na mesma ordem do enum Java. }
    class function Elementos: TElementosBaseCalculo; static;
    { Calculo unificado das bases RG, IS e SN. }
    class function Calcular(const AComponentes: TComponentesBaseCalculo;
      AAno: Integer; ANatureza: TBaseCalculoNatureza;
      ATpDoc: Integer): TResultadoBaseCalculo; static;
  end;

implementation

{ Cria um elemento do catalogo. }
function NovoElemento(const ATag: string; AOperacao: TBaseCalculoOperacao;
  ABases: set of TBaseCalculoBase; ANatureza: TBaseCalculoNatureza;
  AAnoInicio, AAnoFim: Integer;
  ATiposDocumentoValidos: set of Byte): TElementoBaseCalculo;
begin
  Result.Tag := ATag;
  Result.Operacao := AOperacao;
  Result.Bases := ABases;
  Result.Natureza := ANatureza;
  Result.AnoInicio := AAnoInicio;
  Result.AnoFim := AAnoFim;
  Result.TiposDocumentoValidos := ATiposDocumentoValidos;
end;

{ Nome da natureza no formato do Java (nome do enum ou null). }
function NaturezaTexto(const ANatureza: TBaseCalculoNatureza): string;
begin
  case ANatureza of
    bnBEM:
      Result := 'BEM';
    bnServico:
      Result := 'SERVICO';
  else
    Result := 'null';
  end;
end;

{ Acrescenta um aviso a lista de avisos. }
procedure AdicionarAviso(var AAvisos: array of string; const AMensagem: string);
var
  LIndice: Integer;
begin
  LIndice := Length(AAvisos);
  SetLength(AAvisos, LIndice + 1);
  AAvisos[LIndice] := AMensagem;
end;

function TElementoBaseCalculo.TipoValido(ATpDoc: Integer): Boolean;
begin
  Result := (ATpDoc >= 0) and (ATpDoc <= 255) and
    (Byte(ATpDoc) in TiposDocumentoValidos);
end;

function TElementoBaseCalculo.CompoeBase(AAno: Integer;
  ANatureza: TBaseCalculoNatureza; ATpDoc: Integer): Boolean;
var
  LAnoValido: Boolean;
  LNaturezaValida: Boolean;
  LModeloValido: Boolean;
begin
  LAnoValido := (AAno >= AnoInicio) and (AAno <= AnoFim);
  LNaturezaValida := (Natureza = bnQualquer) or
    ((ANatureza <> bnNaoInformada) and (ANatureza = Natureza));
  LModeloValido := TipoValido(ATpDoc);
  Result := LAnoValido and LNaturezaValida and LModeloValido;
end;

function TElementoBaseCalculo.MotivoNaoComposicao(AAno: Integer;
  ANatureza: TBaseCalculoNatureza; ATpDoc: Integer): string;
begin
  if (AAno < AnoInicio) or (AAno > AnoFim) then
    Exit(Format(MSG_NAO_COMPOE_ANO,
      [Tag, AAno, AnoInicio, AnoFim]));

  if not ((Natureza = bnQualquer) or
    ((ANatureza <> bnNaoInformada) and (ANatureza = Natureza))) then
    Exit(Format(MSG_NAO_COMPOE_NATUREZA,
      [Tag, NaturezaTexto(ANatureza), NaturezaTexto(Natureza)]));

  if not TipoValido(ATpDoc) then
    Exit(Format(MSG_NAO_COMPOE_MODELO, [Tag, ATpDoc]));

  Result := '';
end;

function TComponentesBaseCalculo.Valor(
  const AElemento: TElementoBaseCalculo): TRTCDecimal;
begin
  case AElemento.Tag of
    'vProd':
      Result := vProd;
    'vFrete':
      Result := vFrete;
    'vSeg':
      Result := vSeg;
    'vOutro':
      Result := vOutro;
    'vII':
      Result := vII;
    'vIS':
      Result := vIS;
    'vDesc':
      Result := vDesc;
    'vPIS':
      Result := vPIS;
    'vCOFINS':
      Result := vCOFINS;
    'vICMS':
      Result := vICMS;
    'vICMSUFDest':
      Result := vICMSUFDest;
    'vFCP':
      Result := vFCP;
    'vFCPUFDest':
      Result := vFCPUFDest;
    'vICMSMono':
      Result := vICMSMono;
    'vISSQN':
      Result := vISSQN;
  else
    Result := TRTCDecimalUtil.Zero;
  end;
end;

class function TCalculoBaseCalculo.Elementos: TElementosBaseCalculo;
begin
  SetLength(Result, 15);
  Result[0] := NovoElemento('vProd', boSoma, [bcRG, bcIS, bcSN],
    bnQualquer, 2026, 2033, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[1] := NovoElemento('vFrete', boSoma, [bcRG, bcIS, bcSN],
    bnQualquer, 2026, 2033, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[2] := NovoElemento('vSeg', boSoma, [bcRG, bcIS, bcSN],
    bnQualquer, 2026, 2033, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[3] := NovoElemento('vOutro', boSoma, [bcRG, bcIS, bcSN],
    bnQualquer, 2026, 2033, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[4] := NovoElemento('vII', boSoma, [bcRG, bcIS],
    bnBEM, 2026, 2033, [TP_DOC_BASE_NFE]);
  Result[5] := NovoElemento('vIS', boSoma, [bcRG, bcSN],
    bnQualquer, 2027, 2033, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[6] := NovoElemento('vDesc', boSubtrai, [bcRG, bcIS, bcSN],
    bnQualquer, 2026, 2033, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[7] := NovoElemento('vPIS', boSubtrai, [bcRG, bcIS],
    bnQualquer, 2026, 2026, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[8] := NovoElemento('vCOFINS', boSubtrai, [bcRG, bcIS],
    bnQualquer, 2026, 2026, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[9] := NovoElemento('vICMS', boSubtrai, [bcRG, bcIS],
    bnBEM, 2026, 2032, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[10] := NovoElemento('vICMSUFDest', boSubtrai, [bcRG, bcIS],
    bnBEM, 2026, 2032, [TP_DOC_BASE_NFE]);
  Result[11] := NovoElemento('vFCP', boSubtrai, [bcRG, bcIS],
    bnBEM, 2026, 2032, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[12] := NovoElemento('vFCPUFDest', boSubtrai, [bcRG, bcIS],
    bnBEM, 2026, 2032, [TP_DOC_BASE_NFE]);
  Result[13] := NovoElemento('vICMSMono', boSubtrai, [bcRG, bcIS],
    bnBEM, 2026, 2032, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
  Result[14] := NovoElemento('vISSQN', boSubtrai, [bcRG, bcIS],
    bnServico, 2026, 2032, [TP_DOC_BASE_NFE, TP_DOC_BASE_NFCE]);
end;

class function TCalculoBaseCalculo.Calcular(const AComponentes: TComponentesBaseCalculo;
  AAno: Integer; ANatureza: TBaseCalculoNatureza;
  ATpDoc: Integer): TResultadoBaseCalculo;
var
  LElementos: TElementosBaseCalculo;
  LElemento: TElementoBaseCalculo;
  LValor: TRTCDecimal;
  LRGSoma: TRTCDecimal;
  LRGSubtrai: TRTCDecimal;
  LISSoma: TRTCDecimal;
  LISSubtrai: TRTCDecimal;
  LSNSoma: TRTCDecimal;
  LSNSubtrai: TRTCDecimal;
  LNatureza: TBaseCalculoNatureza;
  LAvisos: array of string;
  LIndice: Integer;
begin
  if (ATpDoc <> TP_DOC_BASE_NFE) and (ATpDoc <> TP_DOC_BASE_NFCE) then
    raise EBaseCalculoCampoInvalido.Create(MSG_TP_DOC_INVALIDO);

  LNatureza := ANatureza;
  if LNatureza = bnQualquer then
    LNatureza := bnNaoInformada;

  LRGSoma := TRTCDecimalUtil.Zero;
  LRGSubtrai := TRTCDecimalUtil.Zero;
  LISSoma := TRTCDecimalUtil.Zero;
  LISSubtrai := TRTCDecimalUtil.Zero;
  LSNSoma := TRTCDecimalUtil.Zero;
  LSNSubtrai := TRTCDecimalUtil.Zero;
  SetLength(LAvisos, 0);

  LElementos := Elementos;
  for LIndice := 0 to High(LElementos) do
  begin
    LElemento := LElementos[LIndice];
    LValor := AComponentes.Valor(LElemento);

    if not LElemento.CompoeBase(AAno, LNatureza, ATpDoc) then
    begin
      if not LValor.IsZero then
        AdicionarAviso(LAvisos,
          LElemento.MotivoNaoComposicao(AAno, LNatureza, ATpDoc));
    end
    else if not LValor.IsZero then
    begin
      if LElemento.Operacao = boSoma then
      begin
        if bcRG in LElemento.Bases then
          LRGSoma := TRTCDecimalUtil.Somar(LRGSoma, LValor);
        if bcIS in LElemento.Bases then
          LISSoma := TRTCDecimalUtil.Somar(LISSoma, LValor);
        if bcSN in LElemento.Bases then
          LSNSoma := TRTCDecimalUtil.Somar(LSNSoma, LValor);
      end
      else
      begin
        if bcRG in LElemento.Bases then
          LRGSubtrai := TRTCDecimalUtil.Somar(LRGSubtrai, LValor);
        if bcIS in LElemento.Bases then
          LISSubtrai := TRTCDecimalUtil.Somar(LISSubtrai, LValor);
        if bcSN in LElemento.Bases then
          LSNSubtrai := TRTCDecimalUtil.Somar(LSNSubtrai, LValor);
      end;
    end;
  end;

  Result.BaseRG := TRTCDecimalUtil.Subtrair(LRGSoma, LRGSubtrai);
  Result.BaseIS := TRTCDecimalUtil.Subtrair(LISSoma, LISSubtrai);
  Result.BaseSN := TRTCDecimalUtil.Subtrair(LSNSoma, LSNSubtrai);
  Result.Avisos := LAvisos;
end;

end.
