unit uRTCCSTResolver;

{
  Unit para Resolução Automática de CST e cClassTrib
  ======================================================

  Baseado na lógica original de ObterCSTeClassTribPorNCM (E:\Reforma\uIntegracaoNFeReforma.pas)
  e nas regras de TReformaHelper (E:\Reforma\uHelperReformaTributaria.pas).

  Responsabilidade: Dado NCM + CRT + TipoOperacao + UF + Município + Data,
  retornar CST, cClassTrib resolvidos com flags de regras tributárias.

  Autor: Implementação Reforma Tributária
  Data: 2026-11-21
}

interface

uses
  System.SysUtils,
  System.DateUtils,
  System.Classes,
  Data.DB,
  FireDAC.Comp.Client,
  uRTCDecimal,
  uHelperReformaTributaria;

const
  { Constantes para CRT }
  CCRT_SIMPLES_NACIONAL     = 1;  { Simples Nacional }
  CCRT_SIMPLES_EXCESSO      = 2;  { Simples Nacional - Excesso Sublimite }
  CCRT_REGIME_NORMAL        = 3;  { Regime Normal (CBS/IBS/IS) }

  { Constantes para TpSimples }
  CTPSIMPLES_ME             = 1;  { Microempresa }
  CTPSIMPLES_EPP            = 2;  { Empresa de Pequeno Porte }
  CTPSIMPLES_MEI            = 3;  { MEI }

  { Constantes para TipoOperacao (compatível com TTipoOperacao original) }
  CTOP_VENDA_COMUM           = 0;  { toVendaComum }
  CTOP_DEVOLUCAO             = 1;  { toDevolucao }
  CTOP_REMESSA_PROCESSAMENTO = 2;  { toRemessaProcessamento }
  CTOP_RETENCAO_TRIBUTO      = 3;  { toRetencaoTributo }
  CTOP_EXPORTACAO            = 4;  { toExportacao }
  CTOP_FORNECIMENTO_EXPORT   = 5;  { toFornecimentoExportacao }
  CTOP_REGIME_ESPECIAL       = 6;  { toRegimeEspecial }

type
  { Estrutura de resultado da resolução }
  TCSTClassTribResolvido = record
    CST: string;                    // CST resolvido (3 chars)
    CClassTrib: string;             // cClassTrib resolvido (6 chars)
    TipoAliquota: string;           // Tipo de alíquota: 'Padrão', 'Uniforme Nacional', etc.
    PermiteIBSCBS: Boolean;         // Pode calcular IBS/CBS
    PermiteReducao: Boolean;        // Permite redução de alíquota
    ReducaoObrigatoria: Boolean;    // Redução obrigatória
    PermiteTribRegular: Boolean;    // Permite tributação regular
    FallbackAplicado: Boolean;      // Se foi aplicado fallback 20xxxx -> 00xxxx
    GrupoCClassTrib: Integer;       // 0=Normal, 1=AliqZero, 2=Isencao, 3=Imunidade, 20=TratEsp, etc.
    OrigemResolucao: string;        // 'NCM_8D', 'NCM_4D', 'SIMPLES_DEFAULT', 'FALLBACK'
    Mensagem: string;               // Mensagem informativa/erro
  end;

  { Classe principal de resolução }
  TCRTCSTResolver = class
  private
    FConexao: TFDConnection;

    { Métodos privados para regime normal (CRT=3) }
    function ResolverRegimeNormal(
      const ANCM: string;
      const ATipoOperacao: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      out AResultado: TCSTClassTribResolvido
    ): Boolean;

    { Métodos privados para Simples Nacional (CRT=1,2) }
    function ResolverSimplesNacional(
      const ANCM: string;
      const ACRT: Integer;
      const ATpSimples: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      out AResultado: TCSTClassTribResolvido
    ): Boolean;

    { Busca alíquotas no banco usando CST/cClassTrib resolvidos }
    function BuscarAliquotasPorCSTClassTrib(
      const ACST: string;
      const ACClassTrib: string;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      out AAliquotaCBS: TRTCDecimal;
      out AAliquotaIBSUF: TRTCDecimal;
      out AAliquotaIBSMun: TRTCDecimal
    ): Boolean;

    { Aplica fallback 20xxxx -> 00xxxx usando TReformaHelper }
    procedure AplicarFallbackSeNecessario(
      const ANCM: string;
      const AUF: string;
      const AData: TDateTime;
      var AResultado: TCSTClassTribResolvido
    );

    { Normaliza NCM para 8 dígitos }
    function NormalizarNCM(const ANCM: string): string;

    { Obtém primeiro dígito do CFOP/TipoOperação para ordenação }
    function GetOrderByPorTipoOperacao(const ATipoOperacao: Integer): string;

    { Preenche flags usando TReformaHelper }
    procedure PreencherFlagsHelper(
      var AResultado: TCSTClassTribResolvido;
      const AData: TDateTime = 0;
      const AUF: string = '');

  public
    constructor Create(AConexao: TFDConnection);

    { Método principal de resolução }
    function ResolverCSTeClassTrib(
      const ANCM: string;
      const ACRT: Integer;
      const ATpSimples: Integer;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      const ATipoOperacao: Integer = CTOP_VENDA_COMUM
    ): TCSTClassTribResolvido;

    { Busca alíquotas públicas }
    function BuscarAliquotas(
      const ACST: string;
      const ACClassTrib: string;
      const AUF: string;
      const AMunicipio: Integer;
      const AData: TDateTime;
      out AAliquotaCBS: TRTCDecimal;
      out AAliquotaIBSUF: TRTCDecimal;
      out AAliquotaIBSMun: TRTCDecimal
    ): Boolean;
  end;

implementation

{ ============================================================
  Constructor
  ============================================================ }

constructor TCRTCSTResolver.Create(AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

{ ============================================================
  Método Principal
  ============================================================ }

function TCRTCSTResolver.ResolverCSTeClassTrib(
  const ANCM: string;
  const ACRT: Integer;
  const ATpSimples: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  const ATipoOperacao: Integer
): TCSTClassTribResolvido;
var
  LSucesso: Boolean;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.CST := '';
  Result.CClassTrib := '';
  Result.OrigemResolucao := 'ERRO';
  Result.Mensagem := '';

  { Validações básicas }
  if (FConexao = nil) or (not FConexao.Connected) then
  begin
    Result.Mensagem := 'Conexão com banco não disponível';
    Exit;
  end;

  if Trim(ANCM) = '' then
  begin
    Result.Mensagem := 'NCM não informado';
    Exit;
  end;

  if AUF = '' then
  begin
    Result.Mensagem := 'UF não informada';
    Exit;
  end;

  { Roteamento por CRT }
  case ACRT of
    CCRT_SIMPLES_NACIONAL, CCRT_SIMPLES_EXCESSO:
      begin
        if (ATpSimples < CTPSIMPLES_ME) or (ATpSimples > CTPSIMPLES_MEI) then
        begin
          Result.Mensagem := 'TpSimples inválido para Simples Nacional (1=ME, 2=EPP, 3=MEI)';
          Exit;
        end;
        LSucesso := ResolverSimplesNacional(ANCM, ACRT, ATpSimples, AUF, AMunicipio, AData, Result);
      end;
    CCRT_REGIME_NORMAL:
      begin
        LSucesso := ResolverRegimeNormal(ANCM, ATipoOperacao, AUF, AMunicipio, AData, Result);
      end;
    else
      begin
        Result.Mensagem := Format('CRT inválido: %d (esperado 1, 2 ou 3)', [ACRT]);
        Exit;
      end;
  end;

  if not LSucesso then
  begin
    if Result.Mensagem = '' then
      Result.Mensagem := 'Falha na resolução de CST/cClassTrib';
  end;

  { Preencher flags usando TReformaHelper }
  if Result.CClassTrib <> '' then
    PreencherFlagsHelper(Result, AData, AUF);
end;

{ ============================================================
  Resolução para Regime Normal (CRT=3) - Baseado no Original
  ============================================================ }

function TCRTCSTResolver.ResolverRegimeNormal(
  const ANCM: string;
  const ATipoOperacao: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  out AResultado: TCSTClassTribResolvido
): Boolean;
var
  LQuery: TFDQuery;
  LNCMSemPontos: string;
  LNCMPrimeiros4: string;
  LDataStr: string;
  LOrderBy: string;
  LEncontrado: Boolean;
begin
  Result := False;
  AResultado.OrigemResolucao := 'ERRO';
  AResultado.Mensagem := '';
  LEncontrado := False;

  LNCMSemPontos := NormalizarNCM(ANCM);
  LNCMPrimeiros4 := Copy(LNCMSemPontos, 1, 4);
  LDataStr := FormatDateTime('YYYY-MM-DD', AData);
  LOrderBy := GetOrderByPorTipoOperacao(ATipoOperacao);

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;

    { TENTATIVA 1: NCM Completo (8 dígitos) }
    try
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT CLASSIFICACAO_TRIBUTARIA.CLTR_CD,');
      LQuery.SQL.Add('       SITUACAO_TRIBUTARIA.SITR_CD,');
      LQuery.SQL.Add('       CLASSIFICACAO_TRIBUTARIA.CLTR_TIPO_ALIQUOTA');
      LQuery.SQL.Add('FROM NCM_APLICAVEL');
      LQuery.SQL.Add('JOIN CLASSIFICACAO_TRIBUTARIA ON');
      LQuery.SQL.Add('     NCM_APLICAVEL.NCMA_CLTR_ID = CLASSIFICACAO_TRIBUTARIA.CLTR_ID');
      LQuery.SQL.Add('JOIN SITUACAO_TRIBUTARIA ON');
      LQuery.SQL.Add('     CLASSIFICACAO_TRIBUTARIA.CLTR_SITR_ID = SITUACAO_TRIBUTARIA.SITR_ID');
      LQuery.SQL.Add('WHERE NCM_APLICAVEL.NCMA_NCM_CD = :ncm');
      LQuery.SQL.Add('  AND NCM_APLICAVEL.NCMA_INICIO_VIGENCIA <= :data');
      LQuery.SQL.Add('  AND (NCM_APLICAVEL.NCMA_FIM_VIGENCIA IS NULL OR NCM_APLICAVEL.NCMA_FIM_VIGENCIA >= :data)');
      LQuery.SQL.Add(LOrderBy);
      LQuery.SQL.Add('LIMIT 1');

      LQuery.ParamByName('ncm').AsString := LNCMSemPontos;
      LQuery.ParamByName('data').AsString := LDataStr;
      LQuery.Open;

      if not LQuery.Eof then
      begin
        AResultado.CClassTrib := LQuery.FieldByName('CLTR_CD').AsString;
        AResultado.CST := LQuery.FieldByName('SITR_CD').AsString;
        AResultado.TipoAliquota := LQuery.FieldByName('CLTR_TIPO_ALIQUOTA').AsString;
        AResultado.OrigemResolucao := 'NCM_8D';
        LEncontrado := True;
      end;
      LQuery.Close;
    except
      on E: Exception do
      begin
        LQuery.Close;
        AResultado.Mensagem := 'Erro na busca NCM 8 dígitos: ' + E.Message;
      end;
    end;

    { TENTATIVA 2: Primeiros 4 dígitos (fallback) }
    if not LEncontrado then
    begin
      try
        LQuery.SQL.Clear;
        LQuery.SQL.Add('SELECT CLASSIFICACAO_TRIBUTARIA.CLTR_CD,');
        LQuery.SQL.Add('       SITUACAO_TRIBUTARIA.SITR_CD,');
        LQuery.SQL.Add('       CLASSIFICACAO_TRIBUTARIA.CLTR_TIPO_ALIQUOTA');
        LQuery.SQL.Add('FROM NCM_APLICAVEL');
        LQuery.SQL.Add('JOIN CLASSIFICACAO_TRIBUTARIA ON');
        LQuery.SQL.Add('     NCM_APLICAVEL.NCMA_CLTR_ID = CLASSIFICACAO_TRIBUTARIA.CLTR_ID');
        LQuery.SQL.Add('JOIN SITUACAO_TRIBUTARIA ON');
        LQuery.SQL.Add('     CLASSIFICACAO_TRIBUTARIA.CLTR_SITR_ID = SITUACAO_TRIBUTARIA.SITR_ID');
        LQuery.SQL.Add('WHERE NCM_APLICAVEL.NCMA_NCM_CD = :ncm4');
        LQuery.SQL.Add('  AND NCM_APLICAVEL.NCMA_INICIO_VIGENCIA <= :data');
        LQuery.SQL.Add('  AND (NCM_APLICAVEL.NCMA_FIM_VIGENCIA IS NULL OR NCM_APLICAVEL.NCMA_FIM_VIGENCIA >= :data)');
        LQuery.SQL.Add(LOrderBy);
        LQuery.SQL.Add('LIMIT 1');

        LQuery.ParamByName('ncm4').AsString := LNCMPrimeiros4;
        LQuery.ParamByName('data').AsString := LDataStr;
        LQuery.Open;

        if not LQuery.Eof then
        begin
          AResultado.CClassTrib := LQuery.FieldByName('CLTR_CD').AsString;
          AResultado.CST := LQuery.FieldByName('SITR_CD').AsString;
          AResultado.TipoAliquota := LQuery.FieldByName('CLTR_TIPO_ALIQUOTA').AsString;
          AResultado.OrigemResolucao := 'NCM_4D';
          LEncontrado := True;
        end;
        LQuery.Close;
      except
        on E: Exception do
        begin
          LQuery.Close;
          AResultado.Mensagem := 'Erro na busca NCM 4 dígitos: ' + E.Message;
        end;
      end;
    end;

    { Se encontrou, aplica fallback se necessário }
    if LEncontrado then
    begin
      AplicarFallbackSeNecessario(ANCM, AUF, AData, AResultado);
      Result := True;
    end
    else
    begin
      AResultado.Mensagem := 'Nenhuma classificação tributária encontrada para o NCM informado';
    end;

  finally
    LQuery.Free;
  end;
end;

{ ============================================================
  Resolução para Simples Nacional (CRT=1,2)
  ============================================================ }

function TCRTCSTResolver.ResolverSimplesNacional(
  const ANCM: string;
  const ACRT: Integer;
  const ATpSimples: Integer;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  out AResultado: TCSTClassTribResolvido
): Boolean;
var
  LQuery: TFDQuery;
  LNCMSemPontos: string;
  LDataStr: string;
  LEncontrado: Boolean;
begin
  Result := False;
  AResultado.OrigemResolucao := 'ERRO';
  AResultado.Mensagem := '';
  LEncontrado := False;

  LNCMSemPontos := NormalizarNCM(ANCM);
  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;

    { Tenta buscar na tabela específica de Simples Nacional (se existir) }
    try
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT SNCS_CST, SNCS_CLTR_CD');
      LQuery.SQL.Add('FROM SIMPLES_NACIONAL_CST');
      LQuery.SQL.Add('WHERE SNCS_NCM_CD = :ncm');
      LQuery.SQL.Add('  AND SNCS_CRT = :crt');
      LQuery.SQL.Add('  AND SNCS_TP_SIMPLES = :tpsimples');
      LQuery.SQL.Add('  AND SNCS_INICIO_VIGENCIA <= :data');
      LQuery.SQL.Add('  AND (SNCS_FIM_VIGENCIA IS NULL OR SNCS_FIM_VIGENCIA >= :data)');
      LQuery.SQL.Add('ORDER BY SNCS_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');

      LQuery.ParamByName('ncm').AsString := LNCMSemPontos;
      LQuery.ParamByName('crt').AsInteger := ACRT;
      LQuery.ParamByName('tpsimples').AsInteger := ATpSimples;
      LQuery.ParamByName('data').AsString := LDataStr;
      LQuery.Open;

      if not LQuery.Eof then
      begin
        AResultado.CST := LQuery.FieldByName('SNCS_CST').AsString;
        AResultado.CClassTrib := LQuery.FieldByName('SNCS_CLTR_CD').AsString;
        AResultado.TipoAliquota := 'Sem alíquota';  // Simples não tem alíquota CBS/IBS
        AResultado.OrigemResolucao := 'SIMPLES_TABLE';
        LEncontrado := True;
      end;
      LQuery.Close;
    except
      { Tabela não existe ou erro - cai para lógica padrão }
      LQuery.Close;
    end;

    { LÓGICA PADRÃO SIMPLES NACIONAL (fallback se tabela não existe) }
    if not LEncontrado then
    begin
      AResultado.OrigemResolucao := 'SIMPLES_DEFAULT';

      case ATpSimples of
        CTPSIMPLES_MEI:
          begin
            { MEI: Isenção total CBS/IBS, CST 102 }
            AResultado.CST := '102';
            AResultado.CClassTrib := '010002';  // Série 01xxxx = Alíquota Zero
            AResultado.TipoAliquota := 'Sem alíquota';
          end;
        CTPSIMPLES_ME, CTPSIMPLES_EPP:
          begin
            { ME/EPP: Verifica se NCM tem IS (a partir de 2027) }
            if TReformaHelper.NCMTemImpostoSeletivo(ANCM) and (YearOf(AData) >= 2027) then
            begin
              { Tem IS: CST 101 (Isenção CBS/IBS com IS) }
              AResultado.CST := '101';
              AResultado.CClassTrib := '010001';
            end
            else
            begin
              { Sem IS: CST 102 (Isenção total CBS/IBS) }
              AResultado.CST := '102';
              AResultado.CClassTrib := '010002';
            end;
            AResultado.TipoAliquota := 'Sem alíquota';
          end;
      end;
      LEncontrado := True;
    end;

    if LEncontrado then
    begin
      { Para Simples, não aplica fallback 20xxxx -> 00xxxx }
      AResultado.FallbackAplicado := False;
      Result := True;
    end
    else
    begin
      AResultado.Mensagem := 'Falha ao resolver CST/cClassTrib para Simples Nacional';
    end;

  finally
    LQuery.Free;
  end;
end;

{ ============================================================
  Fallback 20xxxx -> 00xxxx usando TReformaHelper
  ============================================================ }

procedure TCRTCSTResolver.AplicarFallbackSeNecessario(
  const ANCM: string;
  const AUF: string;
  const AData: TDateTime;
  var AResultado: TCSTClassTribResolvido
);
var
  LResultadoHelper: TResultadoReforma;
begin
  { Usa TReformaHelper para verificar se deve aplicar fallback }
  LResultadoHelper := TReformaHelper.ResolverTributacao(ANCM, AResultado.CClassTrib, AUF, AData);

  if LResultadoHelper.FallbackAplicado then
  begin
    AResultado.CClassTrib := LResultadoHelper.cClassTrib;
    AResultado.CST := LResultadoHelper.CST;
    AResultado.FallbackAplicado := True;
    AResultado.OrigemResolucao := AResultado.OrigemResolucao + '_FALLBACK';
    AResultado.Mensagem := 'Fallback aplicado: ' + AResultado.CClassTrib + ' -> ' + LResultadoHelper.cClassTrib;
  end;
end;

{ ============================================================
  Busca Alíquotas por CST/cClassTrib
  ============================================================ }

function TCRTCSTResolver.BuscarAliquotasPorCSTClassTrib(
  const ACST: string;
  const ACClassTrib: string;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  out AAliquotaCBS: TRTCDecimal;
  out AAliquotaIBSUF: TRTCDecimal;
  out AAliquotaIBSMun: TRTCDecimal
): Boolean;
var
  LQuery: TFDQuery;
  LDataStr: string;
  LNCMSemPontos: string;
  LNCMPrimeiros4: string;
begin
  Result := False;
  AAliquotaCBS := TRTCDecimalUtil.Zero;
  AAliquotaIBSUF := TRTCDecimalUtil.Zero;
  AAliquotaIBSMun := TRTCDecimalUtil.Zero;

  if (FConexao = nil) or (not FConexao.Connected) then
    Exit;

  LDataStr := FormatDateTime('YYYY-MM-DD', AData);

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;

    { Busca CBS (TBTO_ID = 2) }
    try
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
      LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 2');  { CBS }
      LQuery.SQL.Add('  AND ALRE_SITR_CD = :cst');
      LQuery.SQL.Add('  AND ALRE_CLTR_CD = :cclasstrib');
      LQuery.SQL.Add('  AND ALRE_UF_SIGLA = :uf');
      if AMunicipio > 0 then
        LQuery.SQL.Add('  AND (ALRE_MUNI_CD = :municipio OR ALRE_MUNI_CD IS NULL)')
      else
        LQuery.SQL.Add('  AND ALRE_MUNI_CD IS NULL');
      LQuery.SQL.Add('  AND ALRE_INICIO_VIGENCIA <= :data');
      LQuery.SQL.Add('  AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= :data)');
      LQuery.SQL.Add('ORDER BY ALRE_MUNI_CD DESC, ALRE_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');

      LQuery.ParamByName('cst').AsString := ACST;
      LQuery.ParamByName('cclasstrib').AsString := ACClassTrib;
      LQuery.ParamByName('uf').AsString := AUF;
      if AMunicipio > 0 then
        LQuery.ParamByName('municipio').AsInteger := AMunicipio;
      LQuery.ParamByName('data').AsString := LDataStr;
      LQuery.Open;

      if not LQuery.Eof then
        AAliquotaCBS := TRTCDecimalUtil.DeTexto(LQuery.FieldByName('ALRE_VALOR').AsString);
      LQuery.Close;
    except
      LQuery.Close;
    end;

    { Busca IBS-UF (TBTO_ID = 3) }
    try
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
      LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 3');  { IBS-UF }
      LQuery.SQL.Add('  AND ALRE_SITR_CD = :cst');
      LQuery.SQL.Add('  AND ALRE_CLTR_CD = :cclasstrib');
      LQuery.SQL.Add('  AND ALRE_UF_SIGLA = :uf');
      if AMunicipio > 0 then
        LQuery.SQL.Add('  AND (ALRE_MUNI_CD = :municipio OR ALRE_MUNI_CD IS NULL)')
      else
        LQuery.SQL.Add('  AND ALRE_MUNI_CD IS NULL');
      LQuery.SQL.Add('  AND ALRE_INICIO_VIGENCIA <= :data');
      LQuery.SQL.Add('  AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= :data)');
      LQuery.SQL.Add('ORDER BY ALRE_MUNI_CD DESC, ALRE_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');

      LQuery.ParamByName('cst').AsString := ACST;
      LQuery.ParamByName('cclasstrib').AsString := ACClassTrib;
      LQuery.ParamByName('uf').AsString := AUF;
      if AMunicipio > 0 then
        LQuery.ParamByName('municipio').AsInteger := AMunicipio;
      LQuery.ParamByName('data').AsString := LDataStr;
      LQuery.Open;

      if not LQuery.Eof then
        AAliquotaIBSUF := TRTCDecimalUtil.DeTexto(LQuery.FieldByName('ALRE_VALOR').AsString);
      LQuery.Close;
    except
      LQuery.Close;
    end;

    { Busca IBS-Mun (TBTO_ID = 4) }
    try
      LQuery.SQL.Clear;
      LQuery.SQL.Add('SELECT ALRE_VALOR FROM ALIQUOTA_REFERENCIA');
      LQuery.SQL.Add('WHERE ALRE_TBTO_ID = 4');  { IBS-Mun }
      LQuery.SQL.Add('  AND ALRE_SITR_CD = :cst');
      LQuery.SQL.Add('  AND ALRE_CLTR_CD = :cclasstrib');
      LQuery.SQL.Add('  AND ALRE_UF_SIGLA = :uf');
      if AMunicipio > 0 then
        LQuery.SQL.Add('  AND (ALRE_MUNI_CD = :municipio OR ALRE_MUNI_CD IS NULL)')
      else
        LQuery.SQL.Add('  AND ALRE_MUNI_CD IS NULL');
      LQuery.SQL.Add('  AND ALRE_INICIO_VIGENCIA <= :data');
      LQuery.SQL.Add('  AND (ALRE_FIM_VIGENCIA IS NULL OR ALRE_FIM_VIGENCIA >= :data)');
      LQuery.SQL.Add('ORDER BY ALRE_MUNI_CD DESC, ALRE_INICIO_VIGENCIA DESC');
      LQuery.SQL.Add('LIMIT 1');

      LQuery.ParamByName('cst').AsString := ACST;
      LQuery.ParamByName('cclasstrib').AsString := ACClassTrib;
      LQuery.ParamByName('uf').AsString := AUF;
      if AMunicipio > 0 then
        LQuery.ParamByName('municipio').AsInteger := AMunicipio;
      LQuery.ParamByName('data').AsString := LDataStr;
      LQuery.Open;

      if not LQuery.Eof then
        AAliquotaIBSMun := TRTCDecimalUtil.DeTexto(LQuery.FieldByName('ALRE_VALOR').AsString);
      LQuery.Close;
    except
      LQuery.Close;
    end;

    { Se pelo menos uma alíquota foi encontrada, considera sucesso }
    Result := (not TRTCDecimalUtil.Igual(AAliquotaCBS, TRTCDecimalUtil.Zero)) or
              (not TRTCDecimalUtil.Igual(AAliquotaIBSUF, TRTCDecimalUtil.Zero)) or
              (not TRTCDecimalUtil.Igual(AAliquotaIBSMun, TRTCDecimalUtil.Zero));

  finally
    LQuery.Free;
  end;
end;

function TCRTCSTResolver.BuscarAliquotas(
  const ACST: string;
  const ACClassTrib: string;
  const AUF: string;
  const AMunicipio: Integer;
  const AData: TDateTime;
  out AAliquotaCBS: TRTCDecimal;
  out AAliquotaIBSUF: TRTCDecimal;
  out AAliquotaIBSMun: TRTCDecimal
): Boolean;
begin
  Result := BuscarAliquotasPorCSTClassTrib(ACST, ACClassTrib, AUF, AMunicipio, AData,
    AAliquotaCBS, AAliquotaIBSUF, AAliquotaIBSMun);
end;

{ ============================================================
  Helpers
  ============================================================ }

function TCRTCSTResolver.NormalizarNCM(const ANCM: string): string;
var
  LNCM: string;
begin
  LNCM := StringReplace(ANCM, '.', '', [rfReplaceAll]);
  LNCM := StringReplace(LNCM, ',', '', [rfReplaceAll]);

  if Length(LNCM) < 8 then
    LNCM := StringOfChar('0', 8 - Length(LNCM)) + LNCM;

  Result := LNCM;
end;

function TCRTCSTResolver.GetOrderByPorTipoOperacao(const ATipoOperacao: Integer): string;
begin
  { Replica a lógica de ObterOrderByPorCFOP do original }
  case ATipoOperacao of
    CTOP_VENDA_COMUM:
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''000%'' THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    CTOP_DEVOLUCAO:
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''300%'' THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    CTOP_REMESSA_PROCESSAMENTO:
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''51%'' THEN 0 WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''200%'' THEN 1 ELSE 2 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD DESC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    CTOP_RETENCAO_TRIBUTO:
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''200%'' THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD DESC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    CTOP_EXPORTACAO:
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''100%'' THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    CTOP_FORNECIMENTO_EXPORT:
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''400%'' THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    CTOP_REGIME_ESPECIAL:
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''600%'' THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
    else
      Result := 'ORDER BY CASE WHEN CLASSIFICACAO_TRIBUTARIA.CLTR_CD LIKE ''000%'' THEN 0 ELSE 1 END, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC, NCM_APLICAVEL.NCMA_INICIO_VIGENCIA DESC';
  end;
end;

procedure TCRTCSTResolver.PreencherFlagsHelper(
  var AResultado: TCSTClassTribResolvido;
  const AData: TDateTime;
  const AUF: string);
var
  LGrupo: TCClassTribGrupo;
  LData: TDateTime;
begin
  if AResultado.CClassTrib = '' then Exit;

  LData := AData;
  if LData = 0 then
    LData := Date;

  { Usa TReformaHelper para determinar grupo }
  LGrupo := TReformaHelper.GetGrupoCClassTrib(AResultado.CClassTrib);

  case LGrupo of
    ctNormal: AResultado.GrupoCClassTrib := 0;
    ctAliquotaZero: AResultado.GrupoCClassTrib := 1;
    ctIsencao: AResultado.GrupoCClassTrib := 2;
    ctImunidade: AResultado.GrupoCClassTrib := 3;
    ctTratamentoEspecifico: AResultado.GrupoCClassTrib := 20;
    ctTratamentoEspecificoComReducao: AResultado.GrupoCClassTrib := 22;
    ctMonofasico: AResultado.GrupoCClassTrib := 62;
    ctTransfCredito: AResultado.GrupoCClassTrib := 80;
    ctCredPresZFM: AResultado.GrupoCClassTrib := 81;
    else AResultado.GrupoCClassTrib := -1;
  end;

  { Preenche flags usando TReformaHelper }
  AResultado.PermiteIBSCBS := TReformaHelper.PodeCalcularIBSCBS(AResultado.CClassTrib);
  AResultado.PermiteReducao := TReformaHelper.PodeReducao(AResultado.CClassTrib, AUF, LData);
  AResultado.ReducaoObrigatoria := TReformaHelper.ReducaoObrigatoria(AResultado.CClassTrib, AUF, LData);
  AResultado.PermiteTribRegular := TReformaHelper.PodeTribRegular(AResultado.CClassTrib);
end;

end.
