unit uRTCSerializacaoNFSe;

{
  Serializacao do grupo IBSCBS da NFS-e nacional.

  O fragmento segue a ordem e os tipos do XSD 1.01:
    cLocalidadeIncid, xLocalidadeIncid, pRedutor, valores, totCIBS.
  A integracao com o XML completo da NFS-e permanece responsibility do ERP.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  Classes,
  uRTCIntegracaoNFSe,
  uRTCDecimal;

type
  ENFSeSerializacao = class(Exception)
  public
    Codigo: string;
    constructor Create(ACodigo, AMensagem: string);
  end;

  TSerializadorNFSe = class
  public
    { Serializa o grupo <IBSCBS> accepted pelo grupo.xsd da referencia. }
    class function SerializarGrupoIBSCBS(
      const ALayout: TRTCNFSeLayout): string; static;

    { Serializa o grupo <IBSCBS> declarado na DPS. }
    class function SerializarGrupoDPSIBSCBS(
      const ALayout: TRTCNFSeLayout): string; static;

    { Serializa o grupo regTrib da DPS. }
    class function SerializarRegimeTrib(
      const ARegime: TRTCNFSeRegimeTrib): string; static;
  end;

implementation

constructor ENFSeSerializacao.Create(ACodigo, AMensagem: string);
begin
  inherited Create(AMensagem);
  Codigo := ACodigo;
end;

function EscaparXML(const AValor: string): string;
var
  LIndice: Integer;
  LChar: Char;
begin
  Result := '';
  for LIndice := 1 to Length(AValor) do
  begin
    LChar := AValor[LIndice];
    case LChar of
      '&': Result := Result + '&' + 'amp;';
      '<': Result := Result + '&' + 'lt;';
      '>': Result := Result + '&' + 'gt;';
      '"': Result := Result + '&' + 'quot;';
      '''': Result := Result + '&apos;';
    else
      Result := Result + LChar;
    end;
  end;
end;

function Elemento(const ANome, AValor: string): string;
begin
  Result := '<' + ANome + '>' + EscaparXML(AValor) + '</' + ANome + '>';
end;

function DecimalMonetario(const AValor: TRTCDecimal): string;
begin
  Result := TRTCDecimalUtil.FormatarMoeda(
    TRTCDecimalUtil.Arredondar(AValor, 2));
end;

function DecimalAliquota(const AValor: TRTCDecimal): string;
begin
  Result := TRTCDecimalUtil.FormatarMoeda(
    TRTCDecimalUtil.Arredondar(AValor, 2));
end;

function SomenteDigitos(const AValor: string): Boolean;
var
  LIndice: Integer;
begin
  Result := AValor <> '';
  for LIndice := 1 to Length(AValor) do
    if not (AValor[LIndice] in ['0'..'9']) then
      Exit(False);
end;

procedure ValidarGrupoDPS(const ALayout: TRTCNFSeLayout);
begin
  if ALayout.FinNFSe <> '0' then
    raise ENFSeSerializacao.Create('NFSE_FIN_NFSE_INVALIDO',
      'finNFSe deve ser 0 no grupo IBSCBS da DPS');
  if (ALayout.IndDest <> '0') and (ALayout.IndDest <> '1') then
    raise ENFSeSerializacao.Create('NFSE_IND_DEST_INVALIDO',
      'indDest deve ser 0 ou 1 no grupo IBSCBS da DPS');
  if (Length(ALayout.CIndOp) <> 6) or
     (not SomenteDigitos(ALayout.CIndOp)) then
    raise ENFSeSerializacao.Create('NFSE_CINDOP_INVALIDO',
      'cIndOp deve conter exatamente 6 digitos no grupo IBSCBS da DPS');
  if (Length(ALayout.CST) <> 3) or
     (not SomenteDigitos(ALayout.CST)) then
    raise ENFSeSerializacao.Create('NFSE_CST_INVALIDO',
      'CST deve conter exatamente 3 digitos no grupo IBSCBS da DPS');
  if (Length(ALayout.CClassTrib) <> 6) or
     (not SomenteDigitos(ALayout.CClassTrib)) then
    raise ENFSeSerializacao.Create('NFSE_CCLASSTRIB_INVALIDO',
      'cClassTrib deve conter exatamente 6 digitos no grupo IBSCBS da DPS');
  if (ALayout.CCredPres <> '') and
     ((Length(ALayout.CCredPres) <> 2) or
      (not SomenteDigitos(ALayout.CCredPres))) then
    raise ENFSeSerializacao.Create('NFSE_CCREDPRES_INVALIDO',
      'cCredPres deve conter exatamente 2 digitos no grupo IBSCBS da DPS');
  if ALayout.TemTribRegular then
  begin
    if (Length(ALayout.CSTRegular) <> 3) or
       (not SomenteDigitos(ALayout.CSTRegular)) then
      raise ENFSeSerializacao.Create('NFSE_CST_REG_INVALIDO',
        'CSTReg deve conter exatamente 3 digitos');
    if (Length(ALayout.CClassTribRegular) <> 6) or
       (not SomenteDigitos(ALayout.CClassTribRegular)) then
      raise ENFSeSerializacao.Create('NFSE_CCLASSTRIB_REG_INVALIDO',
        'cClassTribReg deve conter exatamente 6 digitos');
  end;
end;

class function TSerializadorNFSe.SerializarGrupoIBSCBS(
  const ALayout: TRTCNFSeLayout): string;
var
  LXML: TStringList;
  LVIBSUF: string;
  LVIBSMun: string;
  LVIBS: string;
  LVCBS: string;
  LVTotNF: string;
  LValorLiquido: string;
begin
  if ALayout.CodLocalidadeIncid = '' then
    raise ENFSeSerializacao.Create('NFSE_LOCALIDADE_OBRIGATORIA',
      'Codigo do municipio de incidencia e obrigatorio para serializar a NFS-e');
  if ALayout.XLocalidadeIncid = '' then
    raise ENFSeSerializacao.Create('NFSE_LOCALIDADE_OBRIGATORIA',
      'Nome do municipio de incidencia e obrigatorio para serializar a NFS-e');
  if not ALayout.CBS.Presente then
    raise ENFSeSerializacao.Create('NFSE_CBS_OBRIGATORIO',
      'CBS e obrigatoria no grupo IBSCBS da NFS-e');
  if not ALayout.IBSUF.Presente then
    raise ENFSeSerializacao.Create('NFSE_IBSUF_OBRIGATORIO',
      'IBS estadual e obrigatorio no grupo IBSCBS da NFS-e');
  if not ALayout.IBSMun.Presente then
    raise ENFSeSerializacao.Create('NFSE_IBSMUN_OBRIGATORIO',
      'IBS municipal e obrigatorio no grupo IBSCBS da NFS-e');

  LVIBSUF := DecimalMonetario(ALayout.Totais.VIBSUF);
  LVIBSMun := DecimalMonetario(ALayout.Totais.VIBSMun);
  LVIBS := DecimalMonetario(TRTCDecimalUtil.Somar(
    TRTCDecimalUtil.DeTexto(LVIBSUF),
    TRTCDecimalUtil.DeTexto(LVIBSMun)));
  LVCBS := DecimalMonetario(ALayout.Totais.VCBS);
  LValorLiquido := DecimalMonetario(ALayout.Totais.ValorLiquido);

  if ALayout.Ano < 2027 then
    LVTotNF := LValorLiquido
  else
    LVTotNF := DecimalMonetario(TRTCDecimalUtil.Somar(
      TRTCDecimalUtil.DeTexto(LValorLiquido),
      TRTCDecimalUtil.Somar(
        TRTCDecimalUtil.DeTexto(LVIBS),
        TRTCDecimalUtil.DeTexto(LVCBS))));

  LXML := TStringList.Create;
  try
    LXML.Add('<?xml version="1.0" encoding="UTF-8"?>');
    LXML.Add('<IBSCBS xmlns="http://www.sped.fazenda.gov.br/nfse">');
    LXML.Add('  ' + Elemento('cLocalidadeIncid',
      ALayout.CodLocalidadeIncid));
    LXML.Add('  ' + Elemento('xLocalidadeIncid',
      ALayout.XLocalidadeIncid));
    if not ALayout.ValoresIBSCBS.PRedutor.IsZero then
      LXML.Add('  ' + Elemento('pRedutor',
        DecimalAliquota(ALayout.ValoresIBSCBS.PRedutor)));
    LXML.Add('  <valores>');
    LXML.Add('    ' + Elemento('vBC',
      DecimalMonetario(ALayout.ValoresIBSCBS.VBC)));
    if not ALayout.ValoresIBSCBS.VCalcReeRepRes.IsZero then
      LXML.Add('    ' + Elemento('vCalcReeRepRes',
        DecimalMonetario(ALayout.ValoresIBSCBS.VCalcReeRepRes)));
    LXML.Add('    <uf>');
    LXML.Add('      ' + Elemento('pIBSUF',
      DecimalAliquota(ALayout.ValoresIBSCBS.PIBSUF)));
    if not ALayout.ValoresIBSCBS.PRedAliqUF.IsZero then
      LXML.Add('      ' + Elemento('pRedAliqUF',
        DecimalAliquota(ALayout.ValoresIBSCBS.PRedAliqUF)));
    LXML.Add('      ' + Elemento('pAliqEfetUF',
      DecimalAliquota(ALayout.ValoresIBSCBS.PAliqEfetUF)));
    LXML.Add('    </uf>');
    LXML.Add('    <mun>');
    LXML.Add('      ' + Elemento('pIBSMun',
      DecimalAliquota(ALayout.ValoresIBSCBS.PIBSMun)));
    if not ALayout.ValoresIBSCBS.PRedAliqMun.IsZero then
      LXML.Add('      ' + Elemento('pRedAliqMun',
        DecimalAliquota(ALayout.ValoresIBSCBS.PRedAliqMun)));
    LXML.Add('      ' + Elemento('pAliqEfetMun',
      DecimalAliquota(ALayout.ValoresIBSCBS.PAliqEfetMun)));
    LXML.Add('    </mun>');
    LXML.Add('    <fed>');
    LXML.Add('      ' + Elemento('pCBS',
      DecimalAliquota(ALayout.ValoresIBSCBS.PCBS)));
    if not ALayout.ValoresIBSCBS.PRedAliqCBS.IsZero then
      LXML.Add('      ' + Elemento('pRedAliqCBS',
        DecimalAliquota(ALayout.ValoresIBSCBS.PRedAliqCBS)));
    LXML.Add('      ' + Elemento('pAliqEfetCBS',
      DecimalAliquota(ALayout.ValoresIBSCBS.PAliqEfetCBS)));
    LXML.Add('    </fed>');
    LXML.Add('  </valores>');
    LXML.Add('  <totCIBS>');
    LXML.Add('    ' + Elemento('vTotNF', LVTotNF));
    LXML.Add('    <gIBS>');
    LXML.Add('      ' + Elemento('vIBSTot', LVIBS));
    if ALayout.CreditoPresumido.TemIBS then
    begin
      LXML.Add('      <gIBSCredPres>');
      LXML.Add('        ' + Elemento('pCredPresIBS',
        DecimalAliquota(ALayout.CreditoPresumido.PCredPresIBS)));
      LXML.Add('        ' + Elemento('vCredPresIBS',
        DecimalMonetario(ALayout.CreditoPresumido.VCredPresIBS)));
      LXML.Add('      </gIBSCredPres>');
    end;
    LXML.Add('      <gIBSUFTot>');
    if ALayout.TemDifUF then
      LXML.Add('        ' + Elemento('vDifUF',
        DecimalMonetario(ALayout.VDifUF)));
    LXML.Add('        ' + Elemento('vIBSUF', LVIBSUF));
    LXML.Add('      </gIBSUFTot>');
    LXML.Add('      <gIBSMunTot>');
    if ALayout.TemDifMun then
      LXML.Add('        ' + Elemento('vDifMun',
        DecimalMonetario(ALayout.VDifMun)));
    LXML.Add('        ' + Elemento('vIBSMun', LVIBSMun));
    LXML.Add('      </gIBSMunTot>');
    LXML.Add('    </gIBS>');
    LXML.Add('    <gCBS>');
    if ALayout.CreditoPresumido.TemCBS then
    begin
      LXML.Add('      <gCBSCredPres>');
      LXML.Add('        ' + Elemento('pCredPresCBS',
        DecimalAliquota(ALayout.CreditoPresumido.PCredPresCBS)));
      LXML.Add('        ' + Elemento('vCredPresCBS',
        DecimalMonetario(ALayout.CreditoPresumido.VCredPresCBS)));
      LXML.Add('      </gCBSCredPres>');
    end;
    if ALayout.TemDifCBS then
      LXML.Add('      ' + Elemento('vDifCBS',
        DecimalMonetario(ALayout.VDifCBS)));
    LXML.Add('      ' + Elemento('vCBS', LVCBS));
    LXML.Add('    </gCBS>');
    if ALayout.TotaisRegular.Tem then
    begin
      LXML.Add('    <gTribRegular>');
      LXML.Add('      ' + Elemento('pAliqEfeRegIBSUF',
        DecimalAliquota(ALayout.TotaisRegular.PAliqEfeRegIBSUF)));
      LXML.Add('      ' + Elemento('vTribRegIBSUF',
        DecimalMonetario(ALayout.TotaisRegular.VTribRegIBSUF)));
      LXML.Add('      ' + Elemento('pAliqEfeRegIBSMun',
        DecimalAliquota(ALayout.TotaisRegular.PAliqEfeRegIBSMun)));
      LXML.Add('      ' + Elemento('vTribRegIBSMun',
        DecimalMonetario(ALayout.TotaisRegular.VTribRegIBSMun)));
      LXML.Add('      ' + Elemento('pAliqEfeRegCBS',
        DecimalAliquota(ALayout.TotaisRegular.PAliqEfeRegCBS)));
      LXML.Add('      ' + Elemento('vTribRegCBS',
        DecimalMonetario(ALayout.TotaisRegular.VTribRegCBS)));
      LXML.Add('    </gTribRegular>');
    end;
    if ALayout.CompraGovernamental.Tem then
    begin
      LXML.Add('    <gTribCompraGov>');
      LXML.Add('      ' + Elemento('pIBSUF',
        DecimalAliquota(ALayout.CompraGovernamental.PIBSUF)));
      LXML.Add('      ' + Elemento('vIBSUF',
        DecimalMonetario(ALayout.CompraGovernamental.VIBSUF)));
      LXML.Add('      ' + Elemento('pIBSMun',
        DecimalAliquota(ALayout.CompraGovernamental.PIBSMun)));
      LXML.Add('      ' + Elemento('vIBSMun',
        DecimalMonetario(ALayout.CompraGovernamental.VIBSMun)));
      LXML.Add('      ' + Elemento('pCBS',
        DecimalAliquota(ALayout.CompraGovernamental.PCBS)));
      LXML.Add('      ' + Elemento('vCBS',
        DecimalMonetario(ALayout.CompraGovernamental.VCBS)));
      LXML.Add('    </gTribCompraGov>');
    end;
    LXML.Add('  </totCIBS>');
    LXML.Add('</IBSCBS>');
    Result := LXML.Text;
  finally
    LXML.Free;
  end;
end;

class function TSerializadorNFSe.SerializarGrupoDPSIBSCBS(
  const ALayout: TRTCNFSeLayout): string;
var
  LXML: TStringList;
begin
  ValidarGrupoDPS(ALayout);

  LXML := TStringList.Create;
  try
    LXML.Add('<?xml version="1.0" encoding="UTF-8"?>');
    LXML.Add('<IBSCBS xmlns="http://www.sped.fazenda.gov.br/nfse">');
    LXML.Add('  ' + Elemento('finNFSe', ALayout.FinNFSe));
    if ALayout.IndFinal <> '' then
      LXML.Add('  ' + Elemento('indFinal', ALayout.IndFinal));
    LXML.Add('  ' + Elemento('cIndOp', ALayout.CIndOp));
    if ALayout.TpOper <> '' then
      LXML.Add('  ' + Elemento('tpOper', ALayout.TpOper));
    if ALayout.TpEnteGov <> '' then
      LXML.Add('  ' + Elemento('tpEnteGov', ALayout.TpEnteGov));
    LXML.Add('  ' + Elemento('indDest', ALayout.IndDest));
    LXML.Add('  <valores>');
    LXML.Add('    <trib>');
    LXML.Add('      <gIBSCBS>');
    LXML.Add('        ' + Elemento('CST', ALayout.CST));
    LXML.Add('        ' + Elemento('cClassTrib', ALayout.CClassTrib));
    if ALayout.CCredPres <> '' then
      LXML.Add('        ' + Elemento('cCredPres', ALayout.CCredPres));
    if ALayout.TemTribRegular then
    begin
      LXML.Add('        <gTribRegular>');
      LXML.Add('          ' + Elemento('CSTReg', ALayout.CSTRegular));
      LXML.Add('          ' + Elemento('cClassTribReg',
        ALayout.CClassTribRegular));
      LXML.Add('        </gTribRegular>');
    end;
    if ALayout.TemDiferimento then
    begin
      LXML.Add('        <gDif>');
      LXML.Add('          ' + Elemento('pDifUF',
        DecimalAliquota(ALayout.PDifUF)));
      LXML.Add('          ' + Elemento('pDifMun',
        DecimalAliquota(ALayout.PDifMun)));
      LXML.Add('          ' + Elemento('pDifCBS',
        DecimalAliquota(ALayout.PDifCBS)));
      LXML.Add('        </gDif>');
    end;
    LXML.Add('      </gIBSCBS>');
    LXML.Add('    </trib>');
    LXML.Add('  </valores>');
    LXML.Add('</IBSCBS>');
    Result := LXML.Text;
  finally
    LXML.Free;
  end;
end;

class function TSerializadorNFSe.SerializarRegimeTrib(
  const ARegime: TRTCNFSeRegimeTrib): string;
begin
  if not ARegime.Tem then
    Exit('');
  if (ARegime.OpSimpNac <> '1') and
     (ARegime.OpSimpNac <> '2') and
     (ARegime.OpSimpNac <> '3') then
    raise ENFSeSerializacao.Create('NFSE_OP_SIMPL_NAC_INVALIDO',
      'opSimpNac deve ser 1, 2 ou 3');
  if (ARegime.RegApTribSN <> '') and
     (ARegime.RegApTribSN <> '1') and
     (ARegime.RegApTribSN <> '2') and
     (ARegime.RegApTribSN <> '3') then
    raise ENFSeSerializacao.Create('NFSE_REG_AP_TRIB_SN_INVALIDO',
      'regApTribSN deve ser 1, 2 ou 3');
  if (ARegime.RegEspTrib <> '') and
     (ARegime.RegEspTrib <> '0') and
     (ARegime.RegEspTrib <> '1') and
     (ARegime.RegEspTrib <> '2') and
     (ARegime.RegEspTrib <> '3') and
     (ARegime.RegEspTrib <> '4') and
     (ARegime.RegEspTrib <> '5') and
     (ARegime.RegEspTrib <> '6') and
     (ARegime.RegEspTrib <> '9') then
    raise ENFSeSerializacao.Create('NFSE_REG_ESP_TRIB_INVALIDO',
      'regEspTrib nao e um valor aceito pelo XSD');

  Result := '<regTrib>' + sLineBreak +
    '  ' + Elemento('opSimpNac', ARegime.OpSimpNac) + sLineBreak;
  if ARegime.RegApTribSN <> '' then
    Result := Result + '  ' + Elemento('regApTribSN',
      ARegime.RegApTribSN) + sLineBreak;
  Result := Result + '  ' + Elemento('regEspTrib',
    ARegime.RegEspTrib) + sLineBreak + '</regTrib>';
end;

end.
