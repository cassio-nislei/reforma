unit uRTCValidacoes;

{
  Contratos de validação da Reforma Tributária - paridade com as validações
  do motor oficial Java (SERPRO RTC).

  Referências Java (código-fonte-backend):
    - br.gov.serpro.rtc.domain.service.ProcessamentoItemService
        · validarQuantidadeEUnidade        (ad rem exige quantidade e unidade)
        · análise do IS x tpDoc             (ImpostoSeletivoNaoAdmitidoTipoDfeException)
        · exigência do grupo IS              (ImpostoSeletivoNaoInformadoException)
    - br.gov.serpro.rtc.domain.model.enumeration.SiglasDFeEnum
        · IMPOSTO_SELETIVO_APLICAVEL = [ NFE, NFCE ]
    - br.gov.serpro.rtc.domain.service.exception.*
        · ErroGenericoValidacaoException
        · ImpostoSeletivoNaoAdmitidoTipoDfeException
        · ImpostoSeletivoNaoInformadoException
        · AliquotaImpostoSeletivoNaoInformadaException

  Observação: as mensagens abaixo são cópia literal das mensagens do Java.
  O texto da exceção do Java é sempre o da regra reprovada; aqui o mesmo texto
  é devolvido como "Mensagem" da validação, e o "Codigo" identifica a regra
  (nome da exceção Java) para que o chamador possa tratá-la separadamente.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils;
{$ELSE}
  SysUtils;
{$ENDIF}

type
  { Uma validação reprovada (equivalente a uma exceção de validação do Java). }
  TValidacaoReforma = record
    Codigo: string;      { Identificador da regra (nome da exceção Java) }
    Mensagem: string;    { Mensagem idêntica à do Java }
  end;

  { Lista de validações reprovadas. }
  TValidacoesReforma = array of TValidacaoReforma;

  { Exceção de validação da Reforma Tributária.
    Equivale às exceções ValidacaoException do Java: carrega o código da
    regra (Mensagem) para permitir o tratamento individual de cada uma. }
  EValidacaoReforma = class(Exception)
  public
    Codigo: string;
    constructor Create(ACodigo, AMensagem: string);
  end;

const
  { Códigos das validações (equivalentes às classes de exceção do Java). }
  COD_ERRO_GENERICO_VALIDACAO = 'ERRO_GENERICO_VALIDACAO';
  COD_IMPOSTO_SELETIVO_NAO_ADMITIDO_TIPO_DFE = 'IMPOSTO_SELETIVO_NAO_ADMITIDO_TIPO_DFE';
  COD_IMPOSTO_SELETIVO_NAO_INFORMADO = 'IMPOSTO_SELETIVO_NAO_INFORMADO';
  COD_ALIQUOTA_IMPOSTO_SELETIVO_NAO_INFORMADA = 'ALIQUOTA_IMPOSTO_SELETIVO_NAO_INFORMADA';
  COD_SITUACAO_TRIBUTARIA_NAO_ENCONTRADA = 'SITUACAO_TRIBUTARIA_NAO_ENCONTRADA';
  COD_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA = 'CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA_SITUACAO_TRIBUTARIA';
  COD_CLASSIFICACAO_TRIBUTARIA_NAO_ENCONTRADA = 'CLASSIFICACAO_TRIBUTARIA_NAO_ENCONTRADA';
  COD_TRIBUTACAO_REGULAR_NAO_INFORMADA = 'TRIBUTACAO_REGULAR_NAO_INFORMADA';
  COD_INCOMPATIBILIDADE_SUSPENSAO = 'INCOMPATIBILIDADE_SUSPENSAO';
  COD_ALIQUOTAS_NOMINAIS_INFORMADAS_INDEVIDAMENTE = 'ALIQUOTAS_NOMINAIS_INFORMADAS_INDEVIDAMENTE';
  COD_ALIQUOTAS_NOMINAIS_NAO_INFORMADAS = 'ALIQUOTAS_NOMINAIS_NAO_INFORMADAS';
  { Novos códigos para validações de entrada expandidas (W3.3-W3.4) }
  COD_UF_INVALIDA = 'UF_INVALIDA';
  COD_MUNICIPIO_INVALIDO = 'MUNICIPIO_INVALIDO';
  COD_NCM_NAO_APLICAVEL_CLASSIFICACAO = 'NCM_NAO_APLICAVEL_CLASSIFICACAO';
  COD_NBS_NAO_APLICAVEL_CLASSIFICACAO = 'NBS_NAO_APLICAVEL_CLASSIFICACAO';
  COD_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA_TIPO_DFE = 'CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA_TIPO_DFE';
  COD_TIPO_DFE_NAO_ENCONTRADO = 'TIPO_DFE_NAO_ENCONTRADO';

  { Textos das mensagens (idênticos ao Java). }
  MSG_IS_NAO_ADMITIDO_TIPO_DFE =
    'O tipo de documento fiscal (tpDoc) %d não admite Imposto Seletivo, exigido para %s de código %s';
  MSG_IS_NAO_INFORMADO =
    'Dados do Imposto Seletivo devem ser informados para %s %s e data %s';
  MSG_ALIQUOTA_IS_NAO_INFORMADA =
    'A alíquota do Imposto Seletivo deve ser informada em aliquotasNominais.impostoSeletivo para %s %s e data %s, pois ainda não foi definida em lei';
  MSG_UNIDADE_IS_NECESSARIA_QUANDO_AD_REM_INFORMADO =
    'A unidade de medida do Imposto Seletivo deve ser informada quando a alíquota ad rem é informada pelo usuário';
  MSG_QUANTIDADE_IS_NAO_INFORMADA_AD_REM =
    'A quantidade do Imposto Seletivo deve ser informada para alíquota ad rem';
  MSG_QUANTIDADE_IS_MAIOR_ZERO_AD_REM =
    'A quantidade do Imposto Seletivo deve ser maior do que zero para alíquota ad rem';
  MSG_UNIDADE_IS_NAO_INFORMADA_AD_REM =
    'A unidade de medida do Imposto Seletivo deve ser informada para alíquota ad rem';
  MSG_QUANTIDADE_ITEM_MAIOR_ZERO =
    'A quantidade do item deve ser maior do que zero';

  MSG_SITUACAO_TRIBUTARIA_NAO_ENCONTRADA =
    'Situação tributária (CST) não encontrada para código %s e data %s (%s)';
  MSG_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA =
    'Classificação tributária (cClassTrib) de código %s não está vinculada à situação tributária (CST) de código %s (%s)';
  MSG_CLASSIFICACAO_TRIBUTARIA_NAO_ENCONTRADA =
    'Classificação tributária não encontrada para código %s e data %s (%s)';
  MSG_TRIBUTACAO_REGULAR_NAO_INFORMADA =
    'Dados da tributação regular devem ser informados para cClassTrib %s e CST %s';
  MSG_INCOMPATIBILIDADE_SUSPENSAO =
    'Classificação tributária (cClassTrib) %s e situação tributária (CST) %s incompatíveis com suspensão';
  MSG_ALIQUOTAS_NOMINAIS_INFORMADAS_INDEVIDAMENTE =
    'As alíquotas nominais não podem ser informadas para operações com fato gerador anterior a 01/01/2027, pois a calculadora resolve as alíquotas vigentes';
  MSG_ALIQUOTAS_NOMINAIS_NAO_INFORMADAS =
    'As alíquotas nominais (os três campos cbs, ibsEstadual e ibsMunicipal) devem ser informadas para operações com fato gerador a partir de 01/01/2027';
  { Novas mensagens para validações de entrada expandidas (W3.3-W3.4) }
  MSG_UF_INVALIDA =
    'UF %s não encontrada na base de dados';
  MSG_MUNICIPIO_INVALIDO =
    'Município %d não encontrado para a UF %s';
  MSG_NCM_NAO_APLICAVEL_CLASSIFICACAO =
    'NCM %s não é aplicável à classificação tributária %s';
  MSG_NBS_NAO_APLICAVEL_CLASSIFICACAO =
    'NBS %s não é aplicável à classificação tributária %s';
  MSG_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA_TIPO_DFE =
    'Classificação tributária %s não está vinculada ao tipo de documento fiscal %d';
  MSG_TIPO_DFE_NAO_ENCONTRADO =
    'Tipo de documento fiscal %d não encontrado na base de dados para a data informada';

  { tpDoc dos documentos fiscais que admitem Imposto Seletivo.
    SiglasDFeEnum.IMPOSTO_SELETIVO_APLICAVEL = [ NFE, NFCE ] e, na tabela
    TIPO_DFE do calculadora.db, NFE = 55 e NFC-e = 65. }
  TP_DOC_NFE = 55;
  TP_DOC_NFCE = 65;

{ Indica se o tipo de documento fiscal informado admite Imposto Seletivo.
  Quando tpDoc não é informado (0), não há restrição - o Java também não
  valida o tipo de documento nesse caso. }
function IsDocumentoAdmiteIS(ATpDoc: Integer): Boolean;

{ Adiciona uma validação à lista (uso das unidades de cálculo). }
procedure AdicionarValidacao(
  var AValidacoes: TValidacoesReforma;
  const ACodigo, AMensagem: string);

implementation

function IsDocumentoAdmiteIS(ATpDoc: Integer): Boolean;
begin
  Result := (ATpDoc = TP_DOC_NFE) or (ATpDoc = TP_DOC_NFCE);
end;

procedure AdicionarValidacao(
  var AValidacoes: TValidacoesReforma;
  const ACodigo, AMensagem: string);
var
  LIndice: Integer;
begin
  LIndice := Length(AValidacoes);
  SetLength(AValidacoes, LIndice + 1);
  AValidacoes[LIndice].Codigo := ACodigo;
  AValidacoes[LIndice].Mensagem := AMensagem;
end;

constructor EValidacaoReforma.Create(ACodigo, AMensagem: string);
begin
  inherited Create(AMensagem);
  Codigo := ACodigo;
end;

end.
