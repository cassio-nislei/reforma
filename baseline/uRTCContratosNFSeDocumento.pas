unit uRTCContratosNFSeDocumento;

{
  Contratos de montagem do documento final NFS-e.

  O ERP fornece os fragmentos que ainda dependem de dados cadastrais ou de
  processo. A F9 monta infNFSe/DPS, insere o grupo IBSCBS calculado e
  preserva o fragmento XMLDSig produzido pelo assinador externo.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCIntegracaoNFSe;

type
  { Fragmentos XML fornecidos pelo ERP para compor infNFSe e DPS.
    Os fragmentos nao devem conter declaracao XML. }
  TRTCNFSeFragmentosERP = record
    { Elementos de xLocEmi ate nDFSe, na ordem do XSD. }
    CabecalhoInfNFSe: string;
    { Grupo emit, incluindo CNPJ/CPF, nome e endereco. }
    Emitente: string;
    { Grupo valores da NFS-e. }
    ValoresNFSe: string;
    { DPS completa, incluindo infDPS e eventual Signature da DPS. }
    DPS: string;
  end;

  { Contexto completo para montagem do documento final. }
  TRTCNFSeDocumento = record
    Versao: string;
    IdNFSe: string;
    Fragmentos: TRTCNFSeFragmentosERP;
    Layout: TRTCNFSeLayout;
    { Fragmento <Signature>...</Signature> produzido externamente.
      Seu conteudo e inserido no documento sem reserializacao. }
    Signature: string;
  end;

  ENFSeDocumento = class(Exception)
  public
    Codigo: string;
    constructor Create(ACodigo, AMensagem: string);
  end;

implementation

constructor ENFSeDocumento.Create(ACodigo, AMensagem: string);
begin
  inherited Create(AMensagem);
  Codigo := ACodigo;
end;

end.
