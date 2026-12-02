unit uRFTRIBBaseCalculo;

interface

uses
  System.SysUtils,
  uRFTRIBDecimal;

const
  RFTRIB_TP_DOC_NFE = 55;
  RFTRIB_TP_DOC_NFCE = 65;

  RFTRIB_MSG_TP_DOC_INVALIDO =
    'Tipo de documento deve ser 55 (NF-e) ou 65 (NFC-e)';
  RFTRIB_MSG_NAO_COMPOE_ANO =
    'Campo %s não compõe as bases para o ano %d (vigência %d–%d) e foi ignorado no cálculo';
  RFTRIB_MSG_NAO_COMPOE_NATUREZA =
    'Campo %s não compõe as bases para a natureza %s (aplicável apenas a %s) e foi ignorado no cálculo';
  RFTRIB_MSG_NAO_COMPOE_MODELO =
    'Campo %s não compõe as bases para o documento modelo %d e foi ignorado no cálculo';

type
  TRFTRIBBase = (rbRG, rbIS, rbSN);
  TRFTRIBBases = set of TRFTRIBBase;
  TRFTRIBTiposDocumento = set of Byte;

  TRFTRIBOperacaoComponente = (rocSoma, rocSubtrai);
  TRFTRIBNatureza = (rnQualquer, rnBem, rnServico, rnNaoInformada);

  TRFTRIBElementoBaseCalculo = record
    Tag: string;
    Operacao: TRFTRIBOperacaoComponente;
    Bases: TRFTRIBBases;
    Natureza: TRFTRIBNatureza;
    AnoInicio: Integer;
    AnoFim: Integer;
    TiposDocumentoValidos: TRFTRIBTiposDocumento;
    function TipoValido(ATipoDocumento: Integer): Boolean;
    function CompoeBase(
      AAno: Integer;
      ANatureza: TRFTRIBNatureza;
      ATipoDocumento: Integer): Boolean;
    function MotivoNaoComposicao(
      AAno: Integer;
      ANatureza: TRFTRIBNatureza;
      ATipoDocumento: Integer): string;
  end;

  TRFTRIBElementosBaseCalculo = array of TRFTRIBElementoBaseCalculo;

  { Campos presentes no contrato simplificado atual; nenhum componente novo. }
  TRFTRIBComponentesBaseCalculo = record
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
    function Valor(
      const AElemento: TRFTRIBElementoBaseCalculo): TRFTRIBDecimal;
  end;

  TRFTRIBAvisosBaseCalculo = array of string;

  TRFTRIBResultadoBaseCalculo = record
    BaseRG: TRFTRIBDecimal;
    BaseIS: TRFTRIBDecimal;
    BaseSN: TRFTRIBDecimal;
    Avisos: TRFTRIBAvisosBaseCalculo;
  end;

  ERFTRIBBaseCalculo = class(Exception);
  ERFTRIBBaseCalculoCampoInvalido = class(ERFTRIBBaseCalculo);

  TRFTRIBBaseCalculo = class
  public
    class function Elementos: TRFTRIBElementosBaseCalculo; static;
    class function Calcular(
      const AComponentes: TRFTRIBComponentesBaseCalculo;
      AAno: Integer;
      ANatureza: TRFTRIBNatureza;
      ATipoDocumento: Integer): TRFTRIBResultadoBaseCalculo; static;
  end;

implementation

function NovoElemento(
  const ATag: string;
  AOperacao: TRFTRIBOperacaoComponente;
  ABases: TRFTRIBBases;
  ANatureza: TRFTRIBNatureza;
  AAnoInicio: Integer;
  AAnoFim: Integer;
  ATiposDocumentoValidos: TRFTRIBTiposDocumento): TRFTRIBElementoBaseCalculo;
begin
  Result.Tag := ATag;
  Result.Operacao := AOperacao;
  Result.Bases := ABases;
  Result.Natureza := ANatureza;
  Result.AnoInicio := AAnoInicio;
  Result.AnoFim := AAnoFim;
  Result.TiposDocumentoValidos := ATiposDocumentoValidos;
end;

procedure AdicionarAviso(
  var AAvisos: TRFTRIBAvisosBaseCalculo;
  const AMensagem: string);
var
  LIndice: Integer;
begin
  LIndice := Length(AAvisos);
  SetLength(AAvisos, LIndice + 1);
  AAvisos[LIndice] := AMensagem;
end;

function NaturezaTexto(ANatureza: TRFTRIBNatureza): string;
begin
  case ANatureza of
    rnBem:
      Result := 'BEM';
    rnServico:
      Result := 'SERVICO';
  else
    Result := 'null';
  end;
end;

function TRFTRIBElementoBaseCalculo.TipoValido(
  ATipoDocumento: Integer): Boolean;
begin
  Result := False;
  if (ATipoDocumento < 0) or (ATipoDocumento > 255) then
    Exit;
  Result := Byte(ATipoDocumento) in TiposDocumentoValidos;
end;

function TRFTRIBElementoBaseCalculo.CompoeBase(
  AAno: Integer;
  ANatureza: TRFTRIBNatureza;
  ATipoDocumento: Integer): Boolean;
var
  LAnoValido: Boolean;
  LNaturezaValida: Boolean;
begin
  LAnoValido := (AAno >= AnoInicio) and (AAno <= AnoFim);
  LNaturezaValida := (Natureza = rnQualquer) or
    ((ANatureza <> rnNaoInformada) and (ANatureza = Natureza));
  Result := LAnoValido and LNaturezaValida and TipoValido(ATipoDocumento);
end;

function TRFTRIBElementoBaseCalculo.MotivoNaoComposicao(
  AAno: Integer;
  ANatureza: TRFTRIBNatureza;
  ATipoDocumento: Integer): string;
begin
  if (AAno < AnoInicio) or (AAno > AnoFim) then
    Exit(Format(RFTRIB_MSG_NAO_COMPOE_ANO,
      [Tag, AAno, AnoInicio, AnoFim]));

  if not ((Natureza = rnQualquer) or
    ((ANatureza <> rnNaoInformada) and (ANatureza = Natureza))) then
    Exit(Format(RFTRIB_MSG_NAO_COMPOE_NATUREZA,
      [Tag, NaturezaTexto(ANatureza), NaturezaTexto(Natureza)]));

  if not TipoValido(ATipoDocumento) then
    Exit(Format(RFTRIB_MSG_NAO_COMPOE_MODELO, [Tag, ATipoDocumento]));

  Result := '';
end;

function TRFTRIBComponentesBaseCalculo.Valor(
  const AElemento: TRFTRIBElementoBaseCalculo): TRFTRIBDecimal;
begin
  if AElemento.Tag = 'vProd' then
    Exit(vProd);
  if AElemento.Tag = 'vFrete' then
    Exit(vFrete);
  if AElemento.Tag = 'vSeg' then
    Exit(vSeg);
  if AElemento.Tag = 'vOutro' then
    Exit(vOutro);
  if AElemento.Tag = 'vII' then
    Exit(vII);
  if AElemento.Tag = 'vIS' then
    Exit(vIS);
  if AElemento.Tag = 'vDesc' then
    Exit(vDesc);
  if AElemento.Tag = 'vPIS' then
    Exit(vPIS);
  if AElemento.Tag = 'vCOFINS' then
    Exit(vCOFINS);
  if AElemento.Tag = 'vICMS' then
    Exit(vICMS);
  if AElemento.Tag = 'vICMSUFDest' then
    Exit(vICMSUFDest);
  if AElemento.Tag = 'vFCP' then
    Exit(vFCP);
  if AElemento.Tag = 'vFCPUFDest' then
    Exit(vFCPUFDest);
  if AElemento.Tag = 'vICMSMono' then
    Exit(vICMSMono);
  if AElemento.Tag = 'vISSQN' then
    Exit(vISSQN);

  raise ERFTRIBBaseCalculo.CreateFmt(
    'Componente de base desconhecido: %s.', [AElemento.Tag]);
end;

class function TRFTRIBBaseCalculo.Elementos:
  TRFTRIBElementosBaseCalculo;
begin
  SetLength(Result, 15);
  Result[0] := NovoElemento('vProd', rocSoma, [rbRG, rbIS, rbSN],
    rnQualquer, 2026, 2033, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[1] := NovoElemento('vFrete', rocSoma, [rbRG, rbIS, rbSN],
    rnQualquer, 2026, 2033, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[2] := NovoElemento('vSeg', rocSoma, [rbRG, rbIS, rbSN],
    rnQualquer, 2026, 2033, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[3] := NovoElemento('vOutro', rocSoma, [rbRG, rbIS, rbSN],
    rnQualquer, 2026, 2033, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[4] := NovoElemento('vII', rocSoma, [rbRG, rbIS],
    rnBem, 2026, 2033, [RFTRIB_TP_DOC_NFE]);
  Result[5] := NovoElemento('vIS', rocSoma, [rbRG, rbSN],
    rnQualquer, 2027, 2033, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[6] := NovoElemento('vDesc', rocSubtrai, [rbRG, rbIS, rbSN],
    rnQualquer, 2026, 2033, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[7] := NovoElemento('vPIS', rocSubtrai, [rbRG, rbIS],
    rnQualquer, 2026, 2026, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[8] := NovoElemento('vCOFINS', rocSubtrai, [rbRG, rbIS],
    rnQualquer, 2026, 2026, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[9] := NovoElemento('vICMS', rocSubtrai, [rbRG, rbIS],
    rnBem, 2026, 2032, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[10] := NovoElemento('vICMSUFDest', rocSubtrai, [rbRG, rbIS],
    rnBem, 2026, 2032, [RFTRIB_TP_DOC_NFE]);
  Result[11] := NovoElemento('vFCP', rocSubtrai, [rbRG, rbIS],
    rnBem, 2026, 2032, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[12] := NovoElemento('vFCPUFDest', rocSubtrai, [rbRG, rbIS],
    rnBem, 2026, 2032, [RFTRIB_TP_DOC_NFE]);
  Result[13] := NovoElemento('vICMSMono', rocSubtrai, [rbRG, rbIS],
    rnBem, 2026, 2032, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
  Result[14] := NovoElemento('vISSQN', rocSubtrai, [rbRG, rbIS],
    rnServico, 2026, 2032, [RFTRIB_TP_DOC_NFE, RFTRIB_TP_DOC_NFCE]);
end;

class function TRFTRIBBaseCalculo.Calcular(
  const AComponentes: TRFTRIBComponentesBaseCalculo;
  AAno: Integer;
  ANatureza: TRFTRIBNatureza;
  ATipoDocumento: Integer): TRFTRIBResultadoBaseCalculo;
var
  LElementos: TRFTRIBElementosBaseCalculo;
  LElemento: TRFTRIBElementoBaseCalculo;
  LValor: TRFTRIBDecimal;
  LSomarRG: TRFTRIBDecimal;
  LSubtrairRG: TRFTRIBDecimal;
  LSomarIS: TRFTRIBDecimal;
  LSubtrairIS: TRFTRIBDecimal;
  LSomarSN: TRFTRIBDecimal;
  LSubtrairSN: TRFTRIBDecimal;
  LNatureza: TRFTRIBNatureza;
  LIndice: Integer;
begin
  if (ATipoDocumento <> RFTRIB_TP_DOC_NFE) and
    (ATipoDocumento <> RFTRIB_TP_DOC_NFCE) then
    raise ERFTRIBBaseCalculoCampoInvalido.Create(
      RFTRIB_MSG_TP_DOC_INVALIDO);

  LNatureza := ANatureza;
  if LNatureza = rnQualquer then
    LNatureza := rnNaoInformada;

  LSomarRG := TRFTRIBDecimalUtil.Zero;
  LSubtrairRG := TRFTRIBDecimalUtil.Zero;
  LSomarIS := TRFTRIBDecimalUtil.Zero;
  LSubtrairIS := TRFTRIBDecimalUtil.Zero;
  LSomarSN := TRFTRIBDecimalUtil.Zero;
  LSubtrairSN := TRFTRIBDecimalUtil.Zero;
  SetLength(Result.Avisos, 0);

  LElementos := Elementos;
  for LIndice := 0 to High(LElementos) do
  begin
    LElemento := LElementos[LIndice];
    LValor := AComponentes.Valor(LElemento);

    if not LElemento.CompoeBase(AAno, LNatureza, ATipoDocumento) then
    begin
      if not LValor.IsZero then
        AdicionarAviso(Result.Avisos,
          LElemento.MotivoNaoComposicao(AAno, LNatureza, ATipoDocumento));
      Continue;
    end;

    if LValor.IsZero then
      Continue;

    if LElemento.Operacao = rocSoma then
    begin
      if rbRG in LElemento.Bases then
        LSomarRG := TRFTRIBDecimalUtil.SomarExato(LSomarRG, LValor);
      if rbIS in LElemento.Bases then
        LSomarIS := TRFTRIBDecimalUtil.SomarExato(LSomarIS, LValor);
      if rbSN in LElemento.Bases then
        LSomarSN := TRFTRIBDecimalUtil.SomarExato(LSomarSN, LValor);
    end
    else
    begin
      if rbRG in LElemento.Bases then
        LSubtrairRG := TRFTRIBDecimalUtil.SomarExato(LSubtrairRG, LValor);
      if rbIS in LElemento.Bases then
        LSubtrairIS := TRFTRIBDecimalUtil.SomarExato(LSubtrairIS, LValor);
      if rbSN in LElemento.Bases then
        LSubtrairSN := TRFTRIBDecimalUtil.SomarExato(LSubtrairSN, LValor);
    end;
  end;

  Result.BaseRG := TRFTRIBDecimalUtil.Subtrair(LSomarRG, LSubtrairRG);
  Result.BaseIS := TRFTRIBDecimalUtil.Subtrair(LSomarIS, LSubtrairIS);
  Result.BaseSN := TRFTRIBDecimalUtil.Subtrair(LSomarSN, LSubtrairSN);
end;

end.
