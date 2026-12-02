unit uRTCSerializacaoNFSeDocumento;

{
  Montagem do XML final da NFS-e nacional.

  O grupo IBSCBS e gerado pela F9. Os demais fragmentos de infNFSe e a DPS
  sao fornecidos pelo ERP. A assinatura XMLDSig e inserida sem parse,
  reserializacao ou alteracao do conteudo assinado.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCContratosNFSeDocumento,
  uRTCSerializacaoNFSe;

type
  TMontadorDocumentoNFSe = class
  public
    { Produz o elemento infNFSe que deve ser entregue ao assinador. }
    class function MontarInfNFSeParaAssinatura(
      const ADocumento: TRTCNFSeDocumento): string; static;

    { Produz o NFSe final com a assinatura externa preservada. }
    class function MontarDocumentoNFSe(
      const ADocumento: TRTCNFSeDocumento): string; static;
  end;

implementation

function SemDeclaracaoXML(const AXML: string): string;
var
  LPosicao: Integer;
begin
  Result := AXML;
  LPosicao := Pos('?>', Result);
  if (LPosicao > 0) and (Pos('<', Result) < LPosicao) then
    Result := Trim(Copy(Result, LPosicao + 2, MaxInt));
end;

function ValidarFragmento(const ANome, AFragmento: string;
  const ARotulo: string): Boolean;
begin
  Result := AFragmento <> '';
  if not Result then
    raise ENFSeDocumento.Create('NFSE_FRAGMENTO_' + ARotulo + '_OBRIGATORIO',
      'Fragmento ' + ANome + ' e obrigatorio para montar a NFS-e');
end;

procedure ValidarAssinatura(const AAssinatura: string);
begin
  if AAssinatura = '' then
    raise ENFSeDocumento.Create('NFSE_ASSINATURA_OBRIGATORIA',
      'A assinatura externa e obrigatoria para gerar o XML final da NFS-e');
  if (Pos('<Signature', AAssinatura) = 0) or
     (Pos('</Signature>', AAssinatura) = 0) then
    raise ENFSeDocumento.Create('NFSE_ASSINATURA_INVALIDA',
      'O fragmento de assinatura deve conter <Signature>...</Signature>');
end;

class function TMontadorDocumentoNFSe.MontarInfNFSeParaAssinatura(
  const ADocumento: TRTCNFSeDocumento): string;
var
  LGrupoIBSCBS: string;
begin
  if ADocumento.Versao = '' then
    raise ENFSeDocumento.Create('NFSE_VERSAO_OBRIGATORIA',
      'A versao da NFS-e e obrigatoria');
  if ADocumento.IdNFSe = '' then
    raise ENFSeDocumento.Create('NFSE_ID_OBRIGATORIO',
      'O identificador da NFS-e e obrigatorio');
  if not ValidarFragmento('cabecalho de infNFSe',
    ADocumento.Fragmentos.CabecalhoInfNFSe, 'CABECALHO') then
    Exit;
  if not ValidarFragmento('emitente',
    ADocumento.Fragmentos.Emitente, 'EMITENTE') then
    Exit;
  if not ValidarFragmento('valores da NFS-e',
    ADocumento.Fragmentos.ValoresNFSe, 'VALORES') then
    Exit;
  if not ValidarFragmento('DPS',
    ADocumento.Fragmentos.DPS, 'DPS') then
    Exit;
  if Pos('<DPS', ADocumento.Fragmentos.DPS) = 0 then
    raise ENFSeDocumento.Create('NFSE_DPS_INVALIDA',
      'O fragmento da DPS deve conter o elemento <DPS>');

  LGrupoIBSCBS := SemDeclaracaoXML(
    TSerializadorNFSe.SerializarGrupoIBSCBS(ADocumento.Layout));

  Result := '<infNFSe xmlns="http://www.sped.fazenda.gov.br/nfse" Id="' +
    ADocumento.IdNFSe + '">' + sLineBreak +
    ADocumento.Fragmentos.CabecalhoInfNFSe + sLineBreak +
    ADocumento.Fragmentos.Emitente + sLineBreak +
    ADocumento.Fragmentos.ValoresNFSe + sLineBreak +
    LGrupoIBSCBS + sLineBreak +
    ADocumento.Fragmentos.DPS + sLineBreak +
    '</infNFSe>';
end;

class function TMontadorDocumentoNFSe.MontarDocumentoNFSe(
  const ADocumento: TRTCNFSeDocumento): string;
var
  LInfNFSe: string;
begin
  ValidarAssinatura(ADocumento.Signature);
  LInfNFSe := MontarInfNFSeParaAssinatura(ADocumento);
    Result := '<?xml version="1.0" encoding="UTF-8"?>' + sLineBreak +
    '<NFSe xmlns="http://www.sped.fazenda.gov.br/nfse" versao="' +
      ADocumento.Versao + '">' + sLineBreak +
      LInfNFSe + sLineBreak +
      ADocumento.Signature + sLineBreak +
    '</NFSe>';
end;

end.
