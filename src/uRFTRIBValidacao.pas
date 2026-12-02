unit uRFTRIBValidacao;

interface

uses
  System.SysUtils,
  uRFTRIBDecimal;

type
  TRFTRIBValidacao = record
    Codigo: string;
    Mensagem: string;
  end;
  TRFTRIBValidacoes = array of TRFTRIBValidacao;

const
  RFTRIB_COD_ERRO_GENERICO = 'ERRO_GENERICO_VALIDACAO';
  RFTRIB_COD_IS_NAO_ADMITIDO = 'IMPOSTO_SELETIVO_NAO_ADMITIDO_TIPO_DFE';
  RFTRIB_COD_IS_NAO_INFORMADO = 'IMPOSTO_SELETIVO_NAO_INFORMADO';
  RFTRIB_COD_ALIQUOTA_IS_NAO_INFORMADA = 'ALIQUOTA_IMPOSTO_SELETIVO_NAO_INFORMADA';
  RFTRIB_MSG_IS_NAO_INFORMADO =
    'Dados do Imposto Seletivo devem ser informados para %s %s e data %s';
  RFTRIB_MSG_ALIQUOTA_IS_NAO_INFORMADA =
    'A alíquota do Imposto Seletivo deve ser informada em aliquotasNominais.impostoSeletivo para %s %s e data %s, pois ainda não foi definida em lei';
  RFTRIB_MSG_QTD_IS_NAO_INFORMADA =
    'A quantidade do Imposto Seletivo deve ser informada para alíquota ad rem';
  RFTRIB_MSG_QTD_IS_MAIOR_ZERO =
    'A quantidade do Imposto Seletivo deve ser maior do que zero para alíquota ad rem';
  RFTRIB_MSG_UNIDADE_IS_NAO_INFORMADA =
    'A unidade de medida do Imposto Seletivo deve ser informada para alíquota ad rem';
  RFTRIB_MSG_UNIDADE_IS_NECESSARIA =
    'A unidade de medida do Imposto Seletivo deve ser informada quando a alíquota ad rem é informada pelo usuário';
  RFTRIB_MSG_QTD_ITEM_MAIOR_ZERO =
    'A quantidade do item deve ser maior do que zero';

procedure RFTRIBAdicionarValidacao(
  var AValidacoes: TRFTRIBValidacoes;
  const ACodigo, AMensagem: string);
function RFTRIBDocumentoAdmiteIS(ATpDoc: Integer): Boolean;

procedure RFTRIBValidarIS(
  const ANCM, AData: string;
  AAno, ATpDoc: Integer;
  AIncidencia, AAliquotaResolvida, AAdRemResolvido: Boolean;
  AAdRemInformado: Boolean;
  const AQuantidadeItem, AQuantidadeIS: TRFTRIBDecimal;
  const AUnidadeIS: string;
  AGrupoInformado: Boolean;
  out AValidacoes: TRFTRIBValidacoes);

implementation

procedure RFTRIBAdicionarValidacao(
  var AValidacoes: TRFTRIBValidacoes;
  const ACodigo, AMensagem: string);
var
  I: Integer;
begin
  I := Length(AValidacoes);
  SetLength(AValidacoes, I + 1);
  AValidacoes[I].Codigo := ACodigo;
  AValidacoes[I].Mensagem := AMensagem;
end;

function RFTRIBDocumentoAdmiteIS(ATpDoc: Integer): Boolean;
begin
  Result := (ATpDoc = 0) or (ATpDoc = 55) or (ATpDoc = 65);
end;

procedure RFTRIBValidarIS(
  const ANCM, AData: string;
  AAno, ATpDoc: Integer;
  AIncidencia, AAliquotaResolvida, AAdRemResolvido: Boolean;
  AAdRemInformado: Boolean;
  const AQuantidadeItem, AQuantidadeIS: TRFTRIBDecimal;
  const AUnidadeIS: string;
  AGrupoInformado: Boolean;
  out AValidacoes: TRFTRIBValidacoes);
begin
  AValidacoes := nil;
  if AIncidencia and not RFTRIBDocumentoAdmiteIS(ATpDoc) then
    RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_IS_NAO_ADMITIDO,
      Format('O tipo de documento fiscal (tpDoc) %d não admite Imposto Seletivo, exigido para NCM de código %s',
        [ATpDoc, ANCM]));

  if (not AAliquotaResolvida) and AIncidencia and (AAno >= 2027) then
  begin
    if AGrupoInformado then
      RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_ALIQUOTA_IS_NAO_INFORMADA,
        Format(RFTRIB_MSG_ALIQUOTA_IS_NAO_INFORMADA, ['NCM', ANCM, AData]))
    else
      RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_IS_NAO_INFORMADO,
        Format(RFTRIB_MSG_IS_NAO_INFORMADO, ['NCM', ANCM, AData]));
  end
  else if AAliquotaResolvida and not AGrupoInformado then
    RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_IS_NAO_INFORMADO,
      Format(RFTRIB_MSG_IS_NAO_INFORMADO, ['NCM', ANCM, AData]));

  if AAdRemInformado and AGrupoInformado and (Trim(AUnidadeIS) = '') then
    RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_ERRO_GENERICO,
      RFTRIB_MSG_UNIDADE_IS_NECESSARIA)
  else if AAdRemResolvido and AGrupoInformado then
  begin
    if AQuantidadeIS = TRFTRIBDecimalUtil.Zero then
      RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_ERRO_GENERICO,
        RFTRIB_MSG_QTD_IS_NAO_INFORMADA)
    else if AQuantidadeIS < TRFTRIBDecimalUtil.Zero then
      RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_ERRO_GENERICO,
        RFTRIB_MSG_QTD_IS_MAIOR_ZERO);
    if Trim(AUnidadeIS) = '' then
      RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_ERRO_GENERICO,
        RFTRIB_MSG_UNIDADE_IS_NAO_INFORMADA);
  end;
  if AIncidencia and (AQuantidadeItem <= TRFTRIBDecimalUtil.Zero) then
    RFTRIBAdicionarValidacao(AValidacoes, RFTRIB_COD_ERRO_GENERICO,
      RFTRIB_MSG_QTD_ITEM_MAIOR_ZERO);
end;

end.
