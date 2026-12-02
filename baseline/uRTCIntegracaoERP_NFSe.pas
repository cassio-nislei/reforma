unit uRTCIntegracaoERP_NFSe;

{
  Adapter isolado para integracao da NFS-e ao ERP.

  Esta unit nao altera o menu, ACBr ou os fluxos de NF-e. Quando a F7
  liberar os arquivos compartilhados, o menu pode apenas Translateder os
  dados do ERP para este contrato e chamar o montador.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCContratosNFSeDocumento,
  uRTCIntegracaoNFSe,
  uRTCSerializacaoNFSeDocumento;

type
  { Dados que o ERP deve fornecer para o adapter. }
  TRTCNFSeDadosERP = record
    Versao: string;
    IdNFSe: string;
    Fragmentos: TRTCNFSeFragmentosERP;
    Layout: TRTCNFSeLayout;
    Signature: string;
  end;

  TIntegradorERP_NFSe = class
  public
    { Converte o contrato do ERP para o contexto de montagem da F9. }
    class function PrepararDocumento(
      const AEntrada: TRTCNFSeDadosERP): TRTCNFSeDocumento; static;

    { Monta o elemento infNFSe para assinatura externa. }
    class function MontarInfNFSeParaAssinatura(
      const AEntrada: TRTCNFSeDadosERP): string; static;

    { Monta o documento final assinado. }
    class function MontarDocumentoFinal(
      const AEntrada: TRTCNFSeDadosERP): string; static;
  end;

implementation

class function TIntegradorERP_NFSe.PrepararDocumento(
  const AEntrada: TRTCNFSeDadosERP): TRTCNFSeDocumento;
begin
  Result := Default(TRTCNFSeDocumento);
  Result.Versao := AEntrada.Versao;
  Result.IdNFSe := AEntrada.IdNFSe;
  Result.Fragmentos := AEntrada.Fragmentos;
  Result.Layout := AEntrada.Layout;
  Result.Signature := AEntrada.Signature;
end;

class function TIntegradorERP_NFSe.MontarInfNFSeParaAssinatura(
  const AEntrada: TRTCNFSeDadosERP): string;
begin
  Result := TMontadorDocumentoNFSe.MontarInfNFSeParaAssinatura(
    PrepararDocumento(AEntrada));
end;

class function TIntegradorERP_NFSe.MontarDocumentoFinal(
  const AEntrada: TRTCNFSeDadosERP): string;
begin
  Result := TMontadorDocumentoNFSe.MontarDocumentoNFSe(
    PrepararDocumento(AEntrada));
end;

end.
