unit uRTCValidacoesNFSe;

{
  Validações estruturais e de combinação da NFS-e.

  Paridade com:
    - NfseValidacaoIndicadorOperacaoInput (Bean Validation);
    - NfseService.formatarCTribNac/validarIndicadorOperacao;
    - IndicadorOperacaoRepository.validarCombinacaoExiste.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
  System.DateUtils,
{$ELSE}
  SysUtils,
  DateUtils,
{$ENDIF}
  Data.DB,
  FireDAC.Comp.Client,
  uRTCContratosNFSe;

const
  COD_NBS_OBRIGATORIO = 'NBS_OBRIGATORIO';
  COD_NBS_FORMATO = 'NBS_FORMATO_INVALIDO';
  COD_CCLASS_TRIB_OBRIGATORIO = 'CCLASSTRIB_OBRIGATORIO';
  COD_CCLASS_TRIB_FORMATO = 'CCLASSTRIB_FORMATO_INVALIDO';
  COD_CIND_OP_OBRIGATORIO = 'CINDOP_OBRIGATORIO';
  COD_CIND_OP_FORMATO = 'CINDOP_FORMATO_INVALIDO';
  COD_CTRIB_NAC_FORMATO = 'CTRIBNAC_FORMATO_INVALIDO';
  COD_CTRIB_NAC_EMISSAO = 'CTRIBNAC_EMISSAO_INVALIDO';
  COD_CST_EMISSAO = 'CST_NFSE_OBRIGATORIA';
  COD_CCLASS_TRIB_EMISSAO = 'CCLASSTRIB_NFSE_OBRIGATORIA';
  COD_COMBINACAO_NAO_ENCONTRADA =
    'COMBINACAO_NBS_CCLASSTRIB_CINDOP_CTRIBNAC_NAO_ENCONTRADA';
  COD_CONEXAO_NAO_INFORMADA = 'CONEXAO_NAO_INFORMADA';

  MSG_NBS_OBRIGATORIO = 'O campo nbs é obrigatório';
  MSG_NBS_FORMATO =
    'O campo nbs deve conter exatamente 9 dígitos numéricos';
  MSG_CCLASS_TRIB_OBRIGATORIO =
    'O campo cClassTrib é obrigatório';
  MSG_CCLASS_TRIB_FORMATO =
    'O campo cClassTrib deve conter exatamente 6 dígitos numéricos';
  MSG_CIND_OP_OBRIGATORIO = 'O campo cIndOp é obrigatório';
  MSG_CIND_OP_FORMATO =
    'O campo cIndOp deve conter exatamente 6 dígitos numéricos';
  MSG_CTRIB_NAC_FORMATO =
    'O campo cTribNac deve conter exatamente 4 ou 6 dígitos numéricos';
  MSG_CTRIB_NAC_EMISSAO =
    'O campo cTribNac deve conter exatamente 6 dígitos numéricos na emissão da NFS-e';
  MSG_CST_EMISSAO =
    'O campo CST deve conter exatamente 3 digitos numericos na emissao da NFS-e';
  MSG_CCLASS_TRIB_EMISSAO =
    'O campo cClassTrib deve conter exatamente 6 digitos numericos na emissao da NFS-e';
  MSG_COMBINACAO_NAO_ENCONTRADA =
    'Não existe combinação vigente para NBS %s, cClassTrib %s, cIndOp %s e cTribNac %s na data %s';
  MSG_CONEXAO_NAO_INFORMADA =
    'Conexão com a base de regras não informada para validar a combinação da NFS-e';

type
  TValidacaoNFSeService = class
  public
    { Valida os campos de entrada, sem consultar o banco. }
    class function ValidarEstrutura(
      const ANota: TNFSe;
      out AValidacoes: TValidacoesNFSe): Boolean; static;

    { Formata cTribNac como no Java: 0101 => 1.01;
      010101 => 1.01.01. Retorna string vazia se o código for inválido. }
    class function FormatarCTribNac(
      const ACTribNac: string): string; static;

    { Consulta CLASSIF_NBS_INDOP_LC e valida a combinação vigente. }
    class function ValidarCombinacao(
      AConnection: TFDConnection;
      const ANota: TNFSe;
      out AValidacoes: TValidacoesNFSe): Boolean; static;

    { Valida estrutura e, se a estrutura estiver válida, a combinação. }
    class function Validar(
      AConnection: TFDConnection;
      const ANota: TNFSe;
      out AValidacoes: TValidacoesNFSe): Boolean; static;

    { Valida os campos obrigatorios no layout de emissão. Diferente da API
      Java, que aceita cTribNac com 4 ou 6 dígitos, o XSD 1.01 exige 6. }
    class function ValidarEmissao(
      const ANota: TNFSe;
      out AValidacoes: TValidacoesNFSe): Boolean; static;
  end;

implementation

procedure AdicionarValidacao(var AValidacoes: TValidacoesNFSe;
  const ACodigo, AMensagem: string);
var
  LIndice: Integer;
begin
  LIndice := Length(AValidacoes);
  SetLength(AValidacoes, LIndice + 1);
  AValidacoes[LIndice].Codigo := ACodigo;
  AValidacoes[LIndice].Mensagem := AMensagem;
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

function SQLCombinacaoIndicadorOperacao(
  const AUsarCTribNac: Boolean): string;
begin
  Result :=
    'SELECT 1 ' +
    '  FROM CLASSIF_NBS_INDOP_LC c ' +
    '  JOIN CLASSIFICACAO_TRIBUTARIA ct ON c.CNIL_CLTR_ID = ct.CLTR_ID ' +
    '  JOIN INDICADOR_OPERACAO_IBS_CBS io ON c.CNIL_IOIC_ID = io.IOIC_ID ' +
    ' WHERE c.CNIL_NBS_CD = :nbs ' +
    '   AND ct.CLTR_CD = :cClassTrib ' +
    '   AND io.IOIC_CD = :cIndOp ';
  if AUsarCTribNac then
    Result := Result +
      '   AND c.CNIL_LSLC_CD = :cTribNac ';
  Result := Result +
    '   AND :data BETWEEN c.CNIL_INICIO_VIGENCIA ' +
    '       AND COALESCE(c.CNIL_FIM_VIGENCIA, :data) ' +
    ' LIMIT 1';
end;

class function TValidacaoNFSeService.ValidarEstrutura(
  const ANota: TNFSe;
  out AValidacoes: TValidacoesNFSe): Boolean;
begin
  AValidacoes := nil;

  if ANota.NBS = '' then
    AdicionarValidacao(AValidacoes, COD_NBS_OBRIGATORIO,
      MSG_NBS_OBRIGATORIO)
  else if (Length(ANota.NBS) <> 9) or
          (not SomenteDigitos(ANota.NBS)) then
    AdicionarValidacao(AValidacoes, COD_NBS_FORMATO,
      MSG_NBS_FORMATO);

  if ANota.CClassTrib = '' then
    AdicionarValidacao(AValidacoes, COD_CCLASS_TRIB_OBRIGATORIO,
      MSG_CCLASS_TRIB_OBRIGATORIO)
  else if (Length(ANota.CClassTrib) <> 6) or
          (not SomenteDigitos(ANota.CClassTrib)) then
    AdicionarValidacao(AValidacoes, COD_CCLASS_TRIB_FORMATO,
      MSG_CCLASS_TRIB_FORMATO);

  if ANota.CIndOp = '' then
    AdicionarValidacao(AValidacoes, COD_CIND_OP_OBRIGATORIO,
      MSG_CIND_OP_OBRIGATORIO)
  else if (Length(ANota.CIndOp) <> 6) or
          (not SomenteDigitos(ANota.CIndOp)) then
    AdicionarValidacao(AValidacoes, COD_CIND_OP_FORMATO,
      MSG_CIND_OP_FORMATO);

  if (ANota.CTribNac <> '') and
     (((Length(ANota.CTribNac) <> 4) and
       (Length(ANota.CTribNac) <> 6)) or
      (not SomenteDigitos(ANota.CTribNac))) then
    AdicionarValidacao(AValidacoes, COD_CTRIB_NAC_FORMATO,
      MSG_CTRIB_NAC_FORMATO);

  Result := Length(AValidacoes) = 0;
end;

class function TValidacaoNFSeService.FormatarCTribNac(
  const ACTribNac: string): string;
var
  LPrimeiroSegmento: string;
begin
  Result := '';
  if ACTribNac = '' then
    Exit;

  if (Length(ACTribNac) <> 4) and (Length(ACTribNac) <> 6) then
    Exit;
  if not SomenteDigitos(ACTribNac) then
    Exit;

  LPrimeiroSegmento := IntToStr(StrToIntDef(Copy(ACTribNac, 1, 2), 0));
  if Length(ACTribNac) = 4 then
    Result := LPrimeiroSegmento + '.' + Copy(ACTribNac, 3, 2)
  else
    Result := LPrimeiroSegmento + '.' + Copy(ACTribNac, 3, 2) +
      '.' + Copy(ACTribNac, 5, 2);
end;

class function TValidacaoNFSeService.ValidarCombinacao(
  AConnection: TFDConnection;
  const ANota: TNFSe;
  out AValidacoes: TValidacoesNFSe): Boolean;
var
  LQuery: TFDQuery;
  LExiste: Boolean;
  LCTribNac: string;
begin
  AValidacoes := nil;
  Result := False;

  if AConnection = nil then
  begin
    AdicionarValidacao(AValidacoes, COD_CONEXAO_NAO_INFORMADA,
      MSG_CONEXAO_NAO_INFORMADA);
    Exit;
  end;

  LCTribNac := FormatarCTribNac(ANota.CTribNac);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text := SQLCombinacaoIndicadorOperacao(LCTribNac <> '');
    LQuery.ParamByName('nbs').AsString := ANota.NBS;
    LQuery.ParamByName('cClassTrib').AsString := ANota.CClassTrib;
    LQuery.ParamByName('cIndOp').AsString := ANota.CIndOp;
    LQuery.ParamByName('data').AsString :=
      FormatDateTime('yyyy-mm-dd', ANota.DataFatoGerador);
    if LCTribNac <> '' then
      LQuery.ParamByName('cTribNac').AsString := LCTribNac;
    LQuery.Open;
    LExiste := not LQuery.Eof;
  finally
    LQuery.Free;
  end;

  if not LExiste then
    AdicionarValidacao(AValidacoes, COD_COMBINACAO_NAO_ENCONTRADA,
      Format(MSG_COMBINACAO_NAO_ENCONTRADA,
        [ANota.NBS, ANota.CClassTrib, ANota.CIndOp, ANota.CTribNac,
         FormatDateTime('yyyy-mm-dd', ANota.DataFatoGerador)]));

  Result := Length(AValidacoes) = 0;
end;

class function TValidacaoNFSeService.Validar(
  AConnection: TFDConnection;
  const ANota: TNFSe;
  out AValidacoes: TValidacoesNFSe): Boolean;
var
  LValidacoesEstrutura: TValidacoesNFSe;
begin
  Result := ValidarEstrutura(ANota, LValidacoesEstrutura);
  if not Result then
  begin
    AValidacoes := LValidacoesEstrutura;
    Exit;
  end;

  Result := ValidarCombinacao(AConnection, ANota, AValidacoes);
end;

class function TValidacaoNFSeService.ValidarEmissao(
  const ANota: TNFSe;
  out AValidacoes: TValidacoesNFSe): Boolean;
begin
  AValidacoes := nil;

  if (Length(ANota.CTribNac) <> 6) or
     (not SomenteDigitos(ANota.CTribNac)) then
    AdicionarValidacao(AValidacoes, COD_CTRIB_NAC_EMISSAO,
      MSG_CTRIB_NAC_EMISSAO);
  if (Length(ANota.CST) <> 3) or
     (not SomenteDigitos(ANota.CST)) then
    AdicionarValidacao(AValidacoes, COD_CST_EMISSAO,
      MSG_CST_EMISSAO);
  if (Length(ANota.CClassTrib) <> 6) or
     (not SomenteDigitos(ANota.CClassTrib)) then
    AdicionarValidacao(AValidacoes, COD_CCLASS_TRIB_EMISSAO,
      MSG_CCLASS_TRIB_EMISSAO);

  Result := Length(AValidacoes) = 0;
end;

end.
