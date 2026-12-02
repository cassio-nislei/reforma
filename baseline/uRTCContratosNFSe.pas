unit uRTCContratosNFSe;

{
  Contratos da NFS-e para a fase F9.

  As regras e mensagens seguem a referência Java:
    - br.gov.serpro.rtc.api.model.input.nfse.NfseBaseCalculoInput
    - br.gov.serpro.rtc.api.model.input.nfse.NfseValidacaoIndicadorOperacaoInput
    - br.gov.serpro.rtc.domain.service.nfse.NfseService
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
  TP_DOC_NFSE = 91;
  ANO_INICIO_CBS_IBS_NFSE = 2026;
  ANO_EXTINCAO_PIS_COFINS_NFSE = 2027;
  ANO_EXTINCAO_ISS_NFSE = 2033;

type
  { Dados fiscais e monetários necessários ao cálculo da NFS-e. }
  TNFSe = record
    NBS: string;
    CClassTrib: string;
    CIndOp: string;
    CTribNac: string;
    CST: string;
    DataFatoGerador: TDateTime;
    ValorServico: TRTCDecimal;
    DescontoIncondicional: TRTCDecimal;
    VCalcReeRepRes: TRTCDecimal;
    VCalcDedRedIBSCBS: TRTCDecimal;
    ISS: TRTCDecimal;
    PIS: TRTCDecimal;
    COFINS: TRTCDecimal;
  end;

  { Uma validação reprovada da NFS-e. }
  TValidacaoNFSe = record
    Codigo: string;
    Mensagem: string;
  end;

  TValidacoesNFSe = array of TValidacaoNFSe;

  TResultadoBaseNFSe = record
    BaseCalculo: TRTCDecimal;
  end;

  TResultadoIndicadorOperacaoNFSe = record
    CTribNac: string;
    CIndOp: string;
    CClassTrib: string;
    NBS: string;
    DataFatoGerador: TDateTime;
    Valido: Boolean;
  end;

  { Exceção de regra de negócio equivalente a CampoInvalidoException. }
  ENFSeCampoInvalido = class(Exception)
  public
    Codigo: string;
    constructor Create(ACodigo, AMensagem: string);
  end;

implementation

constructor ENFSeCampoInvalido.Create(ACodigo, AMensagem: string);
begin
  inherited Create(AMensagem);
  Codigo := ACodigo;
end;

end.
