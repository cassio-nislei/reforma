unit uRTCCalculoIS;

{
  Núcleo de cálculo do Imposto Seletivo (IS) - paridade com o motor oficial
  Java (SERPRO RTC).

  Referências Java (código-fonte-backend):
    - br.gov.serpro.rtc.domain.service.calculotributo.CalculoImpostoSeletivoService
    - br.gov.serpro.rtc.domain.repository.AliquotaAdValoremProdutoRepository
    - br.gov.serpro.rtc.domain.repository.AliquotaAdRemProdutoRepository
    - br.gov.serpro.rtc.domain.service.ProcessamentoItemService

  Regras implementadas (mesmo resultado do Java):
    1. Incidência: existe alíquota ad valorem (tributo 1) e/ou ad rem para o NCM,
       com casamento por prefixo (o NCM do banco é prefixo do NCM informado),
       janela de vigência e exceções verificadas nos dois sentidos
       (NCM_CD do banco como prefixo do informado e vice-versa);
    2. CSTIS / cClassTribIS: classificação tributária da família do IS
       (TRIBUTO_SITUACAO_TRIBUTARIA.TRST_TBTO_ID = 1), localizada pelo
       cClassTrib do regime regular e, em fallback, pelo NCM (NCM_APLICAVEL);
    3. Cálculo: expressões do tratamento tributário (TRATAMENTO_TRIBUTARIO)
       avaliadas por uRTCAvaliadorExpressao na mesma ordem do Java:
         baseCalculo -> tributoCalculado -> tributoDevido;
    4. pIS recebe a alíquota ad valorem em percentual (ex.: 13.00) e adRemIS
       recebe a alíquota ad rem como está no banco (ex.: 21.30), exatamente
       como o Java (a divisão por 100 ocorre somente na expressão aritmética).

  Observação: a vigência é verificada apenas no vínculo NCM x alíquota
  (AAVP_* / AARP_*), como no repositório Java - a vigência da própria alíquota
  (AADV_* / AARE_*) não participa da consulta.
}

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
  System.Classes,
  System.DateUtils,
  System.Generics.Collections,
{$ELSE}
  SysUtils,
  Classes,
  DateUtils,
  Generics.Collections,
{$ENDIF}
  Data.DB,
  FireDAC.Comp.Client,
  uRTCDecimal,
  uRTCAvaliadorExpressao,
  uRTCValidacoes;

type
  { Dados de entrada das validações do Imposto Seletivo.
    Equivale, quanto ao grupo "impostoSeletivo" do Java (ItemOperacaoInput),
    aos dados que o chamador pode informar: tipo do documento, quantidade do
    item, unidade e quantidade do grupo IS e alíquotas nominais. }
  TParametrosValidacaoIS = record
    TpDoc: Integer;                       { Tipo de documento fiscal (0 = não informado) }
    QuantidadeItem: TRTCDecimal;             { Quantidade do item (qCom) }
    UnidadeItem: string;                  { Unidade comercial do item (uCom) }
    QuantidadeIS: TRTCDecimal;               { Quantidade do grupo IS (qTrib); 0 = não informada }
    UnidadeIS: string;                    { Unidade do grupo IS (uTrib) }
    AliquotaAdValoremInformada: TRTCDecimal; { Alíquota nominal ad valorem informada }
    AliquotaAdRemInformada: TRTCDecimal;     { Alíquota nominal ad rem informada }
    GrupoISInformado: Boolean;            { Grupo impostoSeletivo informado pelo chamador }
  end;

  { Dados de entrada das validações CBS/IBS do orquestrador (equivalente ao
    bloco de validações de ProcessamentoItemService.processarItem para o
    tributo 2 - CBS e IBS). }
  TParametrosValidacaoCbsIbs = record
    CST: string;                           { Situação tributária do item (ex.: '000') }
    CClassTrib: string;                    { Classificação tributária do item (ex.: '000001') }
    NCM: string;                           { NCM do item (guarda da plataforma: só valida o vínculo CST quando NCM ou NBS informado) }
    NBS: string;                           { NBS do item }
    DataStr: string;                       { Data do fato gerador (YYYY-MM-DD) }
    Ano: Integer;                          { Ano do fato gerador }
    AliquotaCbsInformada: Boolean;         { aliquotasNominais.cbs informado }
    AliquotaIbsEstadualInformada: Boolean; { aliquotasNominais.ibsEstadual informado }
    AliquotaIbsMunicipalInformada: Boolean; { aliquotasNominais.ibsMunicipal informado }
    AliquotaISAdValoremInformada: Boolean; { aliquotasNominais.impostoSeletivo.adValorem informado }
    AliquotaISAdRemInformada: Boolean;     { aliquotasNominais.impostoSeletivo.adRem informado }
  end;

  { Dados de entrada das validações de entrada da operação (paridade Java
    ProcessamentoItemService - validações expandidas W3.3-W3.4):
      · UF/Município válidos
      · tpDoc → TipoDfe vigente
      · CST existe para tributo
      · cClassTrib vinculado ao CST
      · NCM/NBS aplicável à classificação (modo PERMISSIVO)
      · Vínculo cClassTrib × TipoDFe }
  TParametrosValidacaoEntrada = record
    CST: string;                           { Situação tributária do item (ex.: '000') }
    CClassTrib: string;                    { Classificação tributária do item (ex.: '000001') }
    NCM: string;                           { NCM do item }
    NBS: string;                           { NBS do item }
    Data: TDateTime;                       { Data do fato gerador }
    UF: string;                            { UF da operação (ex.: 'SP') }
    Municipio: Integer;                    { Código IBGE do município }
    TpDoc: Integer;                        { Tipo de documento fiscal (0 = não informado) }
  end;

  { Avisos não fatais gerados pelas validações em modo permissivo. }
  TAvisosValidacaoEntrada = array of string;

  { Resultado do cálculo do Imposto Seletivo (equivalente ao ImpostoSeletivoDomain do Java). }
  TResultadoIS = record
    TemIS: Boolean;          { Há incidência de IS (ad valorem e/ou ad rem) }
    CSTIS: string;           { Situação tributária do IS (ex.: '000') }
    cClassTribIS: string;    { Classificação tributária do IS (ex.: '000001') }
    vBCIS: TRTCDecimal;         { Base de cálculo do IS }
    pIS: TRTCDecimal;           { Alíquota ad valorem em percentual (ex.: 13.00) }
    adRemIS: TRTCDecimal;       { Alíquota ad rem (ex.: 21.30), sem divisão por 100 }
    uTrib: string;           { Unidade de medida da alíquota ad rem (ex.: 'VN') }
    qTrib: TRTCDecimal;         { Quantidade tributável (ad rem) }
    vIS: TRTCDecimal;           { Valor do IS devido }
    Aviso: string;           { Mensagem de aviso (falhas não fatais na resolução) }
    Validacoes: TValidacoesReforma; { Validações reprovadas (paridade com o Java) }
    TemValidacao: Boolean;   { Há validação reprovada para o item }
    procedure Clear;
  end;

  { Resolvedor do Imposto Seletivo para NF-e / NFC-e. }
  TCalculoIS = class
  public
    { Resolve e calcula o IS do item.
      AConnection       - conexão com o calculadora.db (SQLite via FireDAC)
      ANCM              - NCM do item (com ou sem pontos)
      ACClassTrib       - cClassTrib do regime regular do item (ex.: '000001')
      AData             - data do fato gerador
      ABaseCalculo      - base de cálculo composta do item (vProd+frete+seg+outro+II-desc)
      AQuantidade       - quantidade tributável do item (ad rem)
      AAliquotaAdValoremInformada - alíquota nominal ad valorem informada (%)
      AAliquotaAdRemInformada     - alíquota nominal ad rem informada }
    class function Calcular(
      AConnection: TFDConnection;
      const ANCM: string;
      const ACClassTrib: string;
      const AData: TDateTime;
      const ABaseCalculo: TRTCDecimal;
      const AQuantidade: TRTCDecimal
    ): TResultadoIS; overload; static;
    class function Calcular(
      AConnection: TFDConnection;
      const ANCM: string;
      const ACClassTrib: string;
      const AData: TDateTime;
      const ABaseCalculo: TRTCDecimal;
      const AQuantidade: TRTCDecimal;
      const AAliquotaAdValoremInformada: TRTCDecimal;
      const AAliquotaAdRemInformada: TRTCDecimal
    ): TResultadoIS; overload; static;

    { Valida as regras de negócio do Imposto Seletivo idênticas às do Java:
        · 'IS só NF-e 55/NFC-e 65'  (ImpostoSeletivoNaoAdmitidoTipoDfeException)
        · 'ad rem exige quantidade/unidade' (ErroGenericoValidacaoException)
        · exigência do grupo IS e da alíquota nominal a partir de 2027
      Devolve as validações reprovadas; Result = True quando o item é válido. }
    class function Validar(
      AConnection: TFDConnection;
      const ANCM: string;
      const AData: TDateTime;
      const AParams: TParametrosValidacaoIS;
      out AValidacoes: TValidacoesReforma
    ): Boolean; static;

    { Valida apenas a regra "IS só NF-e 55/NFC-e 65" (equivalente à
      ImpostoSeletivoNaoAdmitidoTipoDfeException do Java). Não acessa o banco.
      ATemIS - há alíquota de IS a exigir (no Java, o modelo de alíquota do
      IS é diferente de null). }
    class function ValidarTipoDocumento(
      ATpDoc: Integer;
      const ANCM, ANBS: string;
      ATemIS: Boolean;
      out AValidacoes: TValidacoesReforma
    ): Boolean; static;

    { Validações CBS/IBS do orquestrador (paridade com ProcessamentoItemService):
        · CST existe para CBS/IBS (SituacaoTributariaNaoEncontradaException);
        · cClassTrib vinculado ao CST (ClassificacaoTributariaNaoVinculadaSituacaoTributariaException);
        · alíquotas nominais por ano (AliquotasNominaisInformadasIndevidamenteException /
          AliquotasNominaisNaoInformadasException).
      Devolve as validações reprovadas; Result = True quando o item é válido. }
    class function ValidarCbsIbs(
      AConnection: TFDConnection;
      const AParams: TParametrosValidacaoCbsIbs;
      out AValidacoes: TValidacoesReforma
    ): Boolean; static;

    { Validações de entrada da operação (paridade Java ProcessamentoItemService):
        · UF válida (existe na tabela UF)
        · Município válido (existe na tabela MUNICIPIO e pertence à UF)
        · tpDoc → TipoDfe vigente (tabela TIPO_DFE_CLASSIFICACAO)
        · CST existe para tributo (CBS/IBS = ID 2)
        · cClassTrib vinculado ao CST
        · NCM/NBS aplicável à classificação (modo PERMISSIVO)
        · Vínculo cClassTrib × TipoDFe (quando tpDoc informado)
      Devolve as validações reprovadas; Result = True quando o item é válido. }
    class function ValidarEntradaOperacao(
      AConnection: TFDConnection;
      const AParams: TParametrosValidacaoEntrada;
      out AValidacoes: TValidacoesReforma
    ): Boolean; overload; static;

    { Sobrecarga que também devolve os avisos das regras permissivas de
      NCM/NBS. A sobrecarga anterior mantém a compatibilidade e descarta
      apenas esses avisos. }
    class function ValidarEntradaOperacao(
      AConnection: TFDConnection;
      const AParams: TParametrosValidacaoEntrada;
      out AValidacoes: TValidacoesReforma;
      out AAvisos: TAvisosValidacaoEntrada
    ): Boolean; overload; static;
  end;

implementation

const
  { TRIBUTO: 1 = Imposto Seletivo, 2 = CBS, 3 = IBS-UF, 4 = IBS-Municipal }
  TRIBUTO_IS = 1;

  { A partir deste ano a incidência do IS passa a ser determinada pela
    existência do registro de alíquota (mesmo com valor ainda não definido
    em lei). Equivale a ANO_LIMITE_SUPERIOR_ALIQUOTAS_NOMINAIS do Java. }
  ANO_LIMITE_SUPERIOR_ALIQUOTAS_NOMINAIS = 2027;

{ ============================================================
  Conversão Currency <-> TRTCDecimal
  ============================================================ }

{ Currency (4 casas) -> TRTCDecimal (fonte unica em uRTCDecimal). }
function CurrencyParaDecimal(AValor: Currency): TRTCDecimal;
begin
  Result := TRTCDecimalUtil.CurrencyParaDecimal(AValor);
end;

{ TRTCDecimal -> Currency (4 casas, arredondamento do proprio TRTCDecimal). }
function DecimalParaCurrency(AValor: TRTCDecimal): Currency;
begin
  Result := TRTCDecimalUtil.DecimalParaCurrency(AValor);
end;

{ ============================================================
  Utilitários de consulta
  ============================================================ }

{ Remove pontos/espacos/não-digitos e completa com zeros a esquerda ate 8 digitos. }
function NormalizarNCM(const ANCM: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(ANCM) do
    if (ANCM[I] >= '0') and (ANCM[I] <= '9') then
      Result := Result + ANCM[I];
  if (Result <> '') and (Length(Result) < 8) then
    Result := StringOfChar('0', 8 - Length(Result)) + Result;
end;

{ Executa uma consulta de valor unico e devolve o campo como TRTCDecimal.
  AEncontrado   - a tabela/vínculo do tributo existe para o NCM e a data;
  AValorDefinido - o valor da alíquota existe (não é nulo). O Java distingue
  os dois casos: um vínculo sem valor significa "alíquota ainda não definida
  em lei" (AliquotaImpostoSeletivoNaoInformadaException). }
function BuscarValorDecimal(
  AConnection: TFDConnection;
  const ASQL: string;
  const ANCM, AData: string;
  out AEncontrado: Boolean;
  out AValorDefinido: Boolean): TRTCDecimal;
var
  LQuery: TFDQuery;
  LValor: Currency;
begin
  Result := TRTCDecimalUtil.Zero;
  AEncontrado := False;
  AValorDefinido := False;
  if AConnection = nil then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text := ASQL;
      LQuery.ParamByName('ncm').AsString := ANCM;
      LQuery.ParamByName('data').AsString := AData;
      LQuery.Open;
      if not LQuery.Eof then
      begin
        AEncontrado := True;
        if not LQuery.Fields[0].IsNull then
        begin
          LValor := LQuery.Fields[0].AsCurrency;
          Result := TRTCDecimalUtil.CurrencyParaDecimal(LValor);
          AValorDefinido := True;
        end;
      end;
    except
      { Erro técnico de banco não significa ausência de incidência. }
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Consulta de alíquota ad rem: valor + unidade de medida. }
procedure BuscarAdRemDecimal(
  AConnection: TFDConnection;
  const ANCM, AData: string;
  out AValor: TRTCDecimal;
  out AUnidade: string;
  out AEncontrado: Boolean;
  out AValorDefinido: Boolean);
var
  LQuery: TFDQuery;
  LValor: Currency;
begin
  AValor := TRTCDecimalUtil.Zero;
  AUnidade := '';
  AEncontrado := False;
  AValorDefinido := False;
  if AConnection = nil then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text :=
        'SELECT a.AARE_VALOR, u.UNMD_SIGLA ' +
        '  FROM ALIQUOTA_AD_REM_PRODUTO p ' +
        '  JOIN ALIQUOTA_AD_REM a ON a.AARE_ID = p.AARP_AARE_ID ' +
        '  LEFT JOIN UNIDADE_MEDIDA u ON u.UNMD_ID = a.AARE_UNMD_ID ' +
        ' WHERE p.AARP_NCM_CD = SUBSTR(:ncm, 1, LENGTH(p.AARP_NCM_CD)) ' +
        '   AND a.AARE_TBTO_ID = ' + IntToStr(TRIBUTO_IS) + ' ' +
        '   AND p.AARP_INICIO_VIGENCIA <= :data ' +
        '   AND (p.AARP_FIM_VIGENCIA IS NULL OR p.AARP_FIM_VIGENCIA >= :data) ' +
        '   AND NOT EXISTS (SELECT 1 FROM EXCECAO_AD_REM_PRODUTO e ' +
        '                    WHERE e.EARP_AARP_ID = p.AARP_ID ' +
        '                      AND e.EARP_NCM_CD = SUBSTR(:ncm, 1, LENGTH(e.EARP_NCM_CD)) ' +
        '                      AND e.EARP_INICIO_VIGENCIA <= :data ' +
        '                      AND (e.EARP_FIM_VIGENCIA IS NULL OR e.EARP_FIM_VIGENCIA >= :data)) ' +
        '   AND NOT EXISTS (SELECT 1 FROM EXCECAO_AD_REM_PRODUTO e ' +
        '                    WHERE e.EARP_AARP_ID = p.AARP_ID ' +
        '                      AND e.EARP_NCM_CD = SUBSTR(p.AARP_NCM_CD, 1, LENGTH(e.EARP_NCM_CD)) ' +
        '                      AND e.EARP_INICIO_VIGENCIA <= :data ' +
        '                      AND (e.EARP_FIM_VIGENCIA IS NULL OR e.EARP_FIM_VIGENCIA >= :data)) ' +
        ' ORDER BY LENGTH(p.AARP_NCM_CD) DESC ' +
        ' LIMIT 1';
      LQuery.ParamByName('ncm').AsString := ANCM;
      LQuery.ParamByName('data').AsString := AData;
      LQuery.Open;
      if not LQuery.Eof then
      begin
        AEncontrado := True;
        if not LQuery.Fields[0].IsNull then
        begin
          LValor := LQuery.Fields[0].AsCurrency;
          AValor := TRTCDecimalUtil.CurrencyParaDecimal(LValor);
          AValorDefinido := True;
        end;
        AUnidade := LQuery.Fields[1].AsString;
      end;
    except
      { Erro técnico de banco não significa ausência de incidência. }
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Classificação tributária do IS por código de cClassTrib. }
function BuscarClassificacaoISPorCodigo(
  AConnection: TFDConnection;
  const ACClassTrib, AData: string;
  out ACSTIS, ACClassTribIS: string;
  out ACLTRId: Integer): Boolean;
var
  LQuery: TFDQuery;
begin
  Result := False;
  ACSTIS := '';
  ACClassTribIS := '';
  ACLTRId := 0;
  if (AConnection = nil) or (Trim(ACClassTrib) = '') then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text :=
        'SELECT s.SITR_CD, c.CLTR_CD, c.CLTR_ID ' +
        '  FROM CLASSIFICACAO_TRIBUTARIA c ' +
        '  JOIN SITUACAO_TRIBUTARIA s ON s.SITR_ID = c.CLTR_SITR_ID ' +
        '  JOIN TRIBUTO_SITUACAO_TRIBUTARIA trst ON trst.TRST_SITR_ID = s.SITR_ID ' +
        ' WHERE c.CLTR_CD = :codigo ' +
        '   AND trst.TRST_TBTO_ID = ' + IntToStr(TRIBUTO_IS) + ' ' +
        '   AND c.CLTR_INICIO_VIGENCIA <= :data ' +
        '   AND (c.CLTR_FIM_VIGENCIA IS NULL OR c.CLTR_FIM_VIGENCIA >= :data) ' +
        '   AND s.SITR_INICIO_VIGENCIA <= :data ' +
        '   AND (s.SITR_FIM_VIGENCIA IS NULL OR s.SITR_FIM_VIGENCIA >= :data) ' +
        '   AND trst.TRST_INICIO_VIGENCIA <= :data ' +
        '   AND (trst.TRST_FIM_VIGENCIA IS NULL OR trst.TRST_FIM_VIGENCIA >= :data) ' +
        ' ORDER BY c.CLTR_INICIO_VIGENCIA DESC ' +
        ' LIMIT 1';
      LQuery.ParamByName('codigo').AsString := ACClassTrib;
      LQuery.ParamByName('data').AsString := AData;
      LQuery.Open;
      if not LQuery.Eof then
      begin
        ACSTIS := LQuery.FieldByName('SITR_CD').AsString;
        ACClassTribIS := LQuery.FieldByName('CLTR_CD').AsString;
        ACLTRId := LQuery.FieldByName('CLTR_ID').AsInteger;
        Result := True;
      end;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Classificação tributária do IS pelo NCM (fallback quando o cClassTrib do item
  não possui classificação na família do Imposto Seletivo). }
function BuscarClassificacaoISPorNCM(
  AConnection: TFDConnection;
  const ANCM, AData, ANCMPrefix: string;
  out ACSTIS, ACClassTribIS: string;
  out ACLTRId: Integer): Boolean;
var
  LQuery: TFDQuery;
  LWhere: string;
begin
  Result := False;
  ACSTIS := '';
  ACClassTribIS := '';
  ACLTRId := 0;
  if AConnection = nil then
    Exit;

  if ANCMPrefix <> '' then
    LWhere := ' WHERE NCM_APLICAVEL.NCMA_NCM_CD = ''' + ANCMPrefix + ''''
  else
    LWhere := ' WHERE NCM_APLICAVEL.NCMA_NCM_CD = SUBSTR(:ncm, 1, LENGTH(NCM_APLICAVEL.NCMA_NCM_CD))';

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text :=
        'SELECT SITUACAO_TRIBUTARIA.SITR_CD, CLASSIFICACAO_TRIBUTARIA.CLTR_CD, CLASSIFICACAO_TRIBUTARIA.CLTR_ID ' +
        '  FROM NCM_APLICAVEL ' +
        '  JOIN CLASSIFICACAO_TRIBUTARIA ON NCM_APLICAVEL.NCMA_CLTR_ID = CLASSIFICACAO_TRIBUTARIA.CLTR_ID ' +
        '  JOIN SITUACAO_TRIBUTARIA ON CLASSIFICACAO_TRIBUTARIA.CLTR_SITR_ID = SITUACAO_TRIBUTARIA.SITR_ID ' +
        '  JOIN TRIBUTO_SITUACAO_TRIBUTARIA ON SITUACAO_TRIBUTARIA.SITR_ID = TRIBUTO_SITUACAO_TRIBUTARIA.TRST_SITR_ID ' +
        LWhere +
        '   AND TRIBUTO_SITUACAO_TRIBUTARIA.TRST_TBTO_ID = ' + IntToStr(TRIBUTO_IS) + ' ' +
        '   AND NCM_APLICAVEL.NCMA_INICIO_VIGENCIA <= :data ' +
        '   AND (NCM_APLICAVEL.NCMA_FIM_VIGENCIA IS NULL OR NCM_APLICAVEL.NCMA_FIM_VIGENCIA >= :data) ' +
        '   AND CLASSIFICACAO_TRIBUTARIA.CLTR_INICIO_VIGENCIA <= :data ' +
        '   AND (CLASSIFICACAO_TRIBUTARIA.CLTR_FIM_VIGENCIA IS NULL OR CLASSIFICACAO_TRIBUTARIA.CLTR_FIM_VIGENCIA >= :data) ' +
        '   AND SITUACAO_TRIBUTARIA.SITR_INICIO_VIGENCIA <= :data ' +
        '   AND (SITUACAO_TRIBUTARIA.SITR_FIM_VIGENCIA IS NULL OR SITUACAO_TRIBUTARIA.SITR_FIM_VIGENCIA >= :data) ' +
        ' ORDER BY LENGTH(NCM_APLICAVEL.NCMA_NCM_CD) DESC, CLASSIFICACAO_TRIBUTARIA.CLTR_CD ASC ' +
        ' LIMIT 1';
      LQuery.ParamByName('ncm').AsString := ANCM;
      LQuery.ParamByName('data').AsString := AData;
      LQuery.Open;
      if not LQuery.Eof then
      begin
        ACSTIS := LQuery.Fields[0].AsString;
        ACClassTribIS := LQuery.Fields[1].AsString;
        ACLTRId := LQuery.Fields[2].AsInteger;
        Result := True;
      end;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Expressões do tratamento tributário aplicável à classificação do IS. }
function BuscarTratamento(
  AConnection: TFDConnection;
  ACLTRId: Integer;
  const AData: string;
  out AExprBase, AExprCalculado, AExprDevido: string): Boolean;
var
  LQuery: TFDQuery;
begin
  Result := False;
  AExprBase := '';
  AExprCalculado := '';
  AExprDevido := '';
  if (AConnection = nil) or (ACLTRId <= 0) then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text :=
        'SELECT TRATAMENTO_TRIBUTARIO.TRTR_EXPRESSAO_BASE_CALCULO, ' +
        '       TRATAMENTO_TRIBUTARIO.TRTR_EXPRESSAO_TRIBUTO_CALCULADO, ' +
        '       TRATAMENTO_TRIBUTARIO.TRTR_EXPRESSAO_TRIBUTO_DEVIDO ' +
        '  FROM TRATAMENTO_CLASSIFICACAO ' +
        '  JOIN TRATAMENTO_TRIBUTARIO ON TRATAMENTO_CLASSIFICACAO.TRCL_TRTR_ID = TRATAMENTO_TRIBUTARIO.TRTR_ID ' +
        ' WHERE TRATAMENTO_CLASSIFICACAO.TRCL_CLTR_ID = ' + IntToStr(ACLTRId) + ' ' +
        '   AND TRATAMENTO_CLASSIFICACAO.TRCL_INICIO_VIGENCIA <= :data ' +
        '   AND (TRATAMENTO_CLASSIFICACAO.TRCL_FIM_VIGENCIA IS NULL OR TRATAMENTO_CLASSIFICACAO.TRCL_FIM_VIGENCIA >= :data) ' +
        ' ORDER BY TRATAMENTO_CLASSIFICACAO.TRCL_INICIO_VIGENCIA DESC ' +
        ' LIMIT 1';
      LQuery.ParamByName('data').AsString := AData;
      LQuery.Open;
      if not LQuery.Eof then
      begin
        AExprBase := LQuery.Fields[0].AsString;
        AExprCalculado := LQuery.Fields[1].AsString;
        AExprDevido := LQuery.Fields[2].AsString;
        Result := True;
      end;
    except
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Verifica se o NCM existe na tabela NCM (equivalente ao EXISTS do Java). }
function NCMExiste(AConnection: TFDConnection; const ANCM, AData: string): Boolean;
var
  LQuery: TFDQuery;
begin
  Result := True;
  if AConnection = nil then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text :=
        'SELECT 1 FROM NCM ' +
        ' WHERE NCM_CD = :ncm ' +
        '   AND NCM_INICIO_VIGENCIA <= :data ' +
        '   AND (NCM_FIM_VIGENCIA IS NULL OR NCM_FIM_VIGENCIA >= :data) ' +
        ' LIMIT 1';
      LQuery.ParamByName('ncm').AsString := ANCM;
      LQuery.ParamByName('data').AsString := AData;
      LQuery.Open;
      Result := not LQuery.Eof;
    except
      { Tabela NCM ausente: nao bloqueia o calculo }
      Result := True;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Dicionário de variáveis das expressões (equivalente ao enum VariavelExpressao
  do Java). As variáveis não calculadas no fluxo do IS entram como ZERO, do mesmo
  modo que o Java converte nulo em ZERO. }
function CriarVariaveis(
  const AQuantidade, ABaseCalculoInformada,
  AAliquotaAdValorem, AAliquotaAdRem: TRTCDecimal): TDictionary<string, TRTCDecimal>;
var
  LZero: TRTCDecimal;
begin
  Result := TDictionary<string, TRTCDecimal>.Create;
  LZero := TRTCDecimalUtil.Zero;

  Result.Add('quantidade', AQuantidade);
  Result.Add('baseCalculoInformada', ABaseCalculoInformada);
  Result.Add('aliquotaAdValorem', AAliquotaAdValorem);
  Result.Add('aliquotaAdRem', AAliquotaAdRem);
  Result.Add('baseCalculo', LZero);
  Result.Add('tributoCalculado', LZero);
  Result.Add('aliquota', LZero);
  Result.Add('aliquotaEfetiva', LZero);
  Result.Add('impostoSeletivoInformado', LZero);
  Result.Add('impostoSeletivoCalculado', LZero);
  Result.Add('percentualReducao', LZero);
  Result.Add('aliquotaPadraoOuReferencia', LZero);
  Result.Add('aliquotaReferencia', LZero);
  Result.Add('ajuste', LZero);
  Result.Add('redutor', LZero);
  Result.Add('pRedutorCompraGov', LZero);
  Result.Add('aliquotaAdRemPrincipal', LZero);
  Result.Add('aliquotaAdRemSecundaria', LZero);
  Result.Add('variacaoPontoPercentual', LZero);
  Result.Add('pBio', LZero);
  Result.Add('percentualDiferimento', LZero);
end;

function AvaliarExpressao(
  const AExpressao: string;
  AVariaveis: TDictionary<string, TRTCDecimal>): TRTCDecimal;
begin
  if Trim(AExpressao) = '' then
    Exit(TRTCDecimalUtil.Zero);
  Result := TRTCAvaliadorExpressao.Avaliar(AExpressao, AVariaveis);
end;

{ ============================================================
  TResultadoIS
  ============================================================ }

procedure TResultadoIS.Clear;
begin
  TemIS := False;
  CSTIS := '';
  cClassTribIS := '';
  vBCIS := TRTCDecimalUtil.Zero;
  pIS := TRTCDecimalUtil.Zero;
  adRemIS := TRTCDecimalUtil.Zero;
  uTrib := '';
  qTrib := TRTCDecimalUtil.Zero;
  vIS := TRTCDecimalUtil.Zero;
  Aviso := '';
  Validacoes := nil;
  TemValidacao := False;
end;

{ ============================================================
  Validações do Imposto Seletivo (paridade com o Java)
  ============================================================ }

{ SQL da alíquota ad valorem do IS (tributo 1) por NCM: casamento por prefixo
  mais longo, com as exceções verificadas nos dois sentidos. É a mesma
  consulta usada pelo cálculo e pela validação. }
function SQLAliquotaAdValoremIS: string;
begin
  Result :=
    'SELECT a.AADV_VALOR ' +
    '  FROM ALIQUOTA_AD_VALOREM_PRODUTO p ' +
    '  JOIN ALIQUOTA_AD_VALOREM a ON a.AADV_ID = p.AAVP_AADV_ID ' +
    ' WHERE p.AAVP_NCM_CD = SUBSTR(:ncm, 1, LENGTH(p.AAVP_NCM_CD)) ' +
    '   AND a.AADV_TBTO_ID = ' + IntToStr(TRIBUTO_IS) + ' ' +
    '   AND p.AAVP_INICIO_VIGENCIA <= :data ' +
    '   AND (p.AAVP_FIM_VIGENCIA IS NULL OR p.AAVP_FIM_VIGENCIA >= :data) ' +
    '   AND NOT EXISTS (SELECT 1 FROM EXCECAO_AD_VALOREM_PRODUTO e ' +
    '                    WHERE e.EAVP_AAVP_ID = p.AAVP_ID ' +
    '                      AND e.EAVP_NCM_CD = SUBSTR(:ncm, 1, LENGTH(e.EAVP_NCM_CD)) ' +
    '                      AND e.EAVP_INICIO_VIGENCIA <= :data ' +
    '                      AND (e.EAVP_FIM_VIGENCIA IS NULL OR e.EAVP_FIM_VIGENCIA >= :data)) ' +
    '   AND NOT EXISTS (SELECT 1 FROM EXCECAO_AD_VALOREM_PRODUTO e ' +
    '                    WHERE e.EAVP_AAVP_ID = p.AAVP_ID ' +
    '                      AND e.EAVP_NCM_CD = SUBSTR(p.AAVP_NCM_CD, 1, LENGTH(e.EAVP_NCM_CD)) ' +
    '                      AND e.EAVP_INICIO_VIGENCIA <= :data ' +
    '                      AND (e.EAVP_FIM_VIGENCIA IS NULL OR e.EAVP_FIM_VIGENCIA >= :data)) ' +
    ' ORDER BY LENGTH(p.AAVP_NCM_CD) DESC ' +
    ' LIMIT 1';
end;

{ Regras do grupo IS ligadas à alíquota ad rem - equivalente ao método
  validarQuantidadeEUnidade do Java (ProcessamentoItemService):
    · a alíquota ad rem exige quantidade do IS (> 0) e unidade de medida;
    · a quantidade do item deve ser maior do que zero.
  Observações:
    · no Java o método só é chamado quando existe alíquota de IS resolvida
      (o modelo de alíquota do IS é diferente de null);
    · no motor Delphi a quantidade do grupo IS é a própria quantidade do item
      (qTrib = qCom). Assim, quando a quantidade é zero, o erro "deve ser
      informada" é o equivalente do "null" do Java; quando é negativa,
      prevalece a mensagem "deve ser maior do que zero". }
procedure ValidarQuantidadeEUnidade(
  const AParams: TParametrosValidacaoIS;
  AAliquotaResolvida: Boolean;
  AAdRemResolvido: Boolean;
  const AUnidadeResolvida: string;
  var AValidacoes: TValidacoesReforma);
var
  LUnidade: string;
begin
  { No Java o método só é chamado quando existe alíquota de IS resolvida. }
  if not AAliquotaResolvida then
    Exit;

  LUnidade := AParams.UnidadeIS;
  if LUnidade = '' then
    LUnidade := AUnidadeResolvida;

  if AAdRemResolvido and AParams.GrupoISInformado then
  begin
    if TRTCDecimalUtil.Igual(AParams.QuantidadeIS, TRTCDecimalUtil.Zero) then
      AdicionarValidacao(AValidacoes, COD_ERRO_GENERICO_VALIDACAO,
        MSG_QUANTIDADE_IS_NAO_INFORMADA_AD_REM)
    else if TRTCDecimalUtil.Menor(AParams.QuantidadeIS, TRTCDecimalUtil.Zero) then
      AdicionarValidacao(AValidacoes, COD_ERRO_GENERICO_VALIDACAO,
        MSG_QUANTIDADE_IS_MAIOR_ZERO_AD_REM);

    if LUnidade = '' then
      AdicionarValidacao(AValidacoes, COD_ERRO_GENERICO_VALIDACAO,
        MSG_UNIDADE_IS_NAO_INFORMADA_AD_REM);
  end;

  if TRTCDecimalUtil.MenorOuIgual(AParams.QuantidadeItem, TRTCDecimalUtil.Zero) then
    AdicionarValidacao(AValidacoes, COD_ERRO_GENERICO_VALIDACAO,
      MSG_QUANTIDADE_ITEM_MAIOR_ZERO);
end;

{ Exigência do grupo IS e da alíquota nominal - equivalente ao bloco
  "a partir de 2027" do Java (ProcessamentoItemService):
    · existe incidência de IS (vínculo de alíquota) e nenhuma alíquota foi
      resolvida: a partir de 2027 o grupo IS é obrigatório;
    · grupo informado, porém sem alíquota resolvível: a alíquota nominal
      precisa ser informada pelo usuário;
    · existe alíquota resolvida, mas o grupo IS não foi informado: o grupo
      é obrigatório (regra vale para qualquer ano). }
procedure ValidarExigenciaGrupoIS(
  const ANCM, ADataStr: string;
  AAno: Integer;
  AIncidencia: Boolean;
  AAliquotaResolvida: Boolean;
  const AParams: TParametrosValidacaoIS;
  var AValidacoes: TValidacoesReforma);
begin
  if (not AAliquotaResolvida) and AIncidencia and
     (AAno >= ANO_LIMITE_SUPERIOR_ALIQUOTAS_NOMINAIS) then
  begin
    if AParams.GrupoISInformado then
      AdicionarValidacao(AValidacoes,
        COD_ALIQUOTA_IMPOSTO_SELETIVO_NAO_INFORMADA,
        Format(MSG_ALIQUOTA_IS_NAO_INFORMADA, ['NCM', ANCM, ADataStr]))
    else
      AdicionarValidacao(AValidacoes, COD_IMPOSTO_SELETIVO_NAO_INFORMADO,
        Format(MSG_IS_NAO_INFORMADO, ['NCM', ANCM, ADataStr]));
  end
  else if AAliquotaResolvida and (not AParams.GrupoISInformado) then
    AdicionarValidacao(AValidacoes, COD_IMPOSTO_SELETIVO_NAO_INFORMADO,
      Format(MSG_IS_NAO_INFORMADO, ['NCM', ANCM, ADataStr]));
end;

{ ============================================================
  TCalculoIS
  ============================================================ }

class function TCalculoIS.Calcular(
  AConnection: TFDConnection;
  const ANCM: string;
  const ACClassTrib: string;
  const AData: TDateTime;
  const ABaseCalculo: TRTCDecimal;
  const AQuantidade: TRTCDecimal;
  const AAliquotaAdValoremInformada: TRTCDecimal;
  const AAliquotaAdRemInformada: TRTCDecimal
): TResultadoIS;
var
  LNCM, LDataStr: string;
  LUnidade: string;
  LAdValoremValor, LAdRemValor: TRTCDecimal;
  LTemAdValorem, LTemAdRem: Boolean;
  LAdValoremDefinido, LAdRemDefinido: Boolean;
  LAliquotaResolvida, LAdRemResolvido: Boolean;
  LDataReferencia: TDateTime;
  LParams: TParametrosValidacaoIS;
  LCSTIS, LCClassTribIS: string;
  LCLTRId: Integer;
  LExprBase, LExprCalculado, LExprDevido: string;
  LVariaveis: TDictionary<string, TRTCDecimal>;
  LBase, LTributoCalculado, LTributoDevido: TRTCDecimal;
begin
  Result.Clear;

  LNCM := NormalizarNCM(ANCM);
  if (AConnection = nil) or (LNCM = '') then
    Exit;

  if AData = 0 then
  begin
    LDataReferencia := Date;
    LDataStr := FormatDateTime('YYYY-MM-DD', LDataReferencia);
  end
  else
  begin
    LDataReferencia := AData;
    LDataStr := FormatDateTime('YYYY-MM-DD', LDataReferencia);
  end;

  try
    { O Java exige que o NCM exista e esteja vigente; caso contrário não há IS. }
    if not NCMExiste(AConnection, LNCM, LDataStr) then
      Exit;

    { ===== 1. Incidência: alíquota ad valorem (tributo IS) ===== }
    LAdValoremValor := BuscarValorDecimal(AConnection, SQLAliquotaAdValoremIS,
      LNCM, LDataStr, LTemAdValorem, LAdValoremDefinido);

    { ===== 2. Incidência: alíquota ad rem (tributo IS) ===== }
    BuscarAdRemDecimal(AConnection, LNCM, LDataStr, LAdRemValor, LUnidade, LTemAdRem,
      LAdRemDefinido);

    { Alíquotas nominais informadas pelo chamador têm precedência sobre
      a resolução do banco. Uma alíquota nominal positiva também confirma a
      incidência, mesmo quando o vínculo correspondente ainda não exista na
      base local. }
    if AAliquotaAdValoremInformada > TRTCDecimalUtil.Zero then
    begin
      LAdValoremValor := AAliquotaAdValoremInformada;
      LTemAdValorem := True;
      LAdValoremDefinido := True;
    end;
    if AAliquotaAdRemInformada > TRTCDecimalUtil.Zero then
    begin
      LAdRemValor := AAliquotaAdRemInformada;
      LTemAdRem := True;
      LAdRemDefinido := True;
    end;

    Result.TemIS := LTemAdValorem or LTemAdRem;
    if not Result.TemIS then
      Exit;

    { ===== 2.1 Validações do IS (paridade com o Java) =====
      Não exigem consulta adicional: os dados (ad rem, unidade e quantidade)
      já foram resolvidos acima. As validações são devolvidas no resultado
      (nunca lançadas aqui) para não interromper o fluxo da nota.
      O tipo do documento fiscal (tpDoc) não é conhecido nesta camada; a
      regra "IS só NF-e 55/NFC-e 65" é avaliada pelo integrador, que
      conhece o tpDoc. }
    LParams.TpDoc := 0;
    LParams.QuantidadeItem := AQuantidade;
    LParams.UnidadeItem := '';
    LParams.QuantidadeIS := AQuantidade;
    LParams.UnidadeIS := '';
    LParams.AliquotaAdValoremInformada := AAliquotaAdValoremInformada;
    LParams.AliquotaAdRemInformada := AAliquotaAdRemInformada;
    LParams.GrupoISInformado := True;

    LAliquotaResolvida := LAdValoremDefinido or LAdRemDefinido;
    LAdRemResolvido := LAdRemDefinido;

    ValidarQuantidadeEUnidade(LParams, LAliquotaResolvida, LAdRemResolvido,
      LUnidade, Result.Validacoes);
    ValidarExigenciaGrupoIS(LNCM, LDataStr, YearOf(LDataReferencia),
      LTemAdValorem or LTemAdRem, LAliquotaResolvida, LParams,
      Result.Validacoes);
    Result.TemValidacao := Length(Result.Validacoes) > 0;

    Result.pIS := LAdValoremValor;
    Result.adRemIS := LAdRemValor;
    Result.qTrib := AQuantidade;
    Result.uTrib := LUnidade;

    { ===== 3. Classificação tributária do IS (CSTIS / cClassTribIS) ===== }
    if not BuscarClassificacaoISPorCodigo(AConnection, ACClassTrib, LDataStr,
      LCSTIS, LCClassTribIS, LCLTRId) then
    begin
      { Fallback: localiza a classificação do IS pelo NCM (exato e, depois, prefixo). }
      if not BuscarClassificacaoISPorNCM(AConnection, LNCM, LDataStr, LNCM,
        LCSTIS, LCClassTribIS, LCLTRId) then
        BuscarClassificacaoISPorNCM(AConnection, LNCM, LDataStr, Copy(LNCM, 1, 4),
          LCSTIS, LCClassTribIS, LCLTRId);
    end;

    Result.CSTIS := LCSTIS;
    Result.cClassTribIS := LCClassTribIS;

    { ===== 4. Cálculo pelas expressões do tratamento tributário ===== }
    if BuscarTratamento(AConnection, LCLTRId, LDataStr,
      LExprBase, LExprCalculado, LExprDevido) then
    begin
      LVariaveis := CriarVariaveis(
        AQuantidade,
        ABaseCalculo,
        TRTCDecimalUtil.DividirPorCem(LAdValoremValor),
        LAdRemValor);
      try
        { Ordem idêntica à do Java: baseCalculo -> tributoCalculado -> tributoDevido }
        LBase := AvaliarExpressao(LExprBase, LVariaveis);
        LVariaveis.AddOrSetValue('baseCalculo', LBase);

        LTributoCalculado := AvaliarExpressao(LExprCalculado, LVariaveis);
        LVariaveis.AddOrSetValue('tributoCalculado', LTributoCalculado);

        if Trim(LExprDevido) <> '' then
          LTributoDevido := AvaliarExpressao(LExprDevido, LVariaveis)
        else
          LTributoDevido := LTributoCalculado;

        Result.vBCIS := LBase;
        Result.vIS := LTributoDevido;
      finally
        LVariaveis.Free;
      end;
    end
    else
    begin
      { Sem tratamento cadastrado: mantém a base informada e IS zerado. }
      Result.vBCIS := ABaseCalculo;
      Result.vIS := TRTCDecimalUtil.Zero;
      Result.Aviso := 'Sem tratamento tributário do IS para a classificação ' +
        LCClassTribIS + ' na data ' + LDataStr;
    end;
  except
    { Falhas técnicas de banco ou expressões não podem ser transformadas em
      "IS não aplicável". Propagar a exceção permite que a integração trate
      o erro explicitamente e evita zerar tributos indevidamente. }
    raise;
  end;
end;

class function TCalculoIS.Calcular(
  AConnection: TFDConnection;
  const ANCM: string;
  const ACClassTrib: string;
  const AData: TDateTime;
  const ABaseCalculo: TRTCDecimal;
  const AQuantidade: TRTCDecimal
): TResultadoIS;
begin
  Result := Calcular(AConnection, ANCM, ACClassTrib, AData, ABaseCalculo,
    AQuantidade, TRTCDecimalUtil.Zero, TRTCDecimalUtil.Zero);
end;

{ ============================================================
  Validações do Imposto Seletivo
  ============================================================ }

{ Regra "IS só NF-e 55/NFC-e 65".
  Equivale à ImpostoSeletivoNaoAdmitidoTipoDfeException do Java: a validação
  só ocorre quando o tipo do documento fiscal é informado, não é NFE/NFCE
  e existe alíquota de IS a exigir (alíquota do IS resolvida - no Java,
  o modelo de alíquota do IS é diferente de null). }
class function TCalculoIS.ValidarTipoDocumento(
  ATpDoc: Integer;
  const ANCM, ANBS: string;
  ATemIS: Boolean;
  out AValidacoes: TValidacoesReforma
): Boolean;
var
  LTipoDescricao: string;
begin
  AValidacoes := nil;
  Result := True;

  { tpDoc não informado: o Java não valida o tipo de documento. }
  if ATpDoc = 0 then
    Exit;

  { Sem IS a exigir: nada a reprovar (o grupo informado sem exigência é
    simplesmente ignorado pelo Java). }
  if not ATemIS then
    Exit;

  if IsDocumentoAdmiteIS(ATpDoc) then
    Exit;

  if ANBS <> '' then
  begin
    LTipoDescricao := 'NBS';
    AdicionarValidacao(AValidacoes,
      COD_IMPOSTO_SELETIVO_NAO_ADMITIDO_TIPO_DFE,
      Format(MSG_IS_NAO_ADMITIDO_TIPO_DFE, [ATpDoc, LTipoDescricao, ANBS]));
  end
  else
  begin
    LTipoDescricao := 'NCM';
    AdicionarValidacao(AValidacoes,
      COD_IMPOSTO_SELETIVO_NAO_ADMITIDO_TIPO_DFE,
      Format(MSG_IS_NAO_ADMITIDO_TIPO_DFE, [ATpDoc, LTipoDescricao, ANCM]));
  end;

  Result := Length(AValidacoes) = 0;
end;

{ Validações completas do IS, com paridade com o Java.
    · V1 - o tipo de documento fiscal admite IS (só NFE 55/NFCE 65);
    · V2 - ad rem exige quantidade (> 0) e unidade de medida;
    · V3 - unidade de medida exigida quando a alíquota ad rem é informada
          pelo usuário;
    · V4 - a partir de 2027 o grupo IS e a alíquota nominal são obrigatórios
          quando existe incidência de IS.
  A ordem reproduz a do Java (ProcessamentoItemService):
    V3 (dentro da análise da alíquota nominal) -> V1 (tipo do documento)
    -> V4 (exigência do grupo IS) -> V2 (quantidade e unidade). }
class function TCalculoIS.Validar(
  AConnection: TFDConnection;
  const ANCM: string;
  const AData: TDateTime;
  const AParams: TParametrosValidacaoIS;
  out AValidacoes: TValidacoesReforma
): Boolean;
var
  LNCM, LDataStr: string;
  LUnidade: string;
  LAdValoremValor, LAdRemValor: TRTCDecimal;
  LTemAdValorem, LTemAdRem: Boolean;
  LAdValoremDefinido, LAdRemDefinido: Boolean;
  LIncidencia, LAliquotaResolvida, LAdRemResolvido: Boolean;
  LAno: Integer;
begin
  AValidacoes := nil;
  Result := True;

  LNCM := NormalizarNCM(ANCM);
  if (AConnection = nil) or (LNCM = '') then
    Exit;

  if AData = 0 then
  begin
    LDataStr := FormatDateTime('YYYY-MM-DD', Date);
    LAno := YearOf(Date);
  end
  else
  begin
    LDataStr := FormatDateTime('YYYY-MM-DD', AData);
    LAno := YearOf(AData);
  end;

  { O Java exige que o NCM exista e esteja vigente; caso contrário não há IS. }
  if not NCMExiste(AConnection, LNCM, LDataStr) then
    Exit;

  { ---- Resolução das alíquotas (incidência) ---- }
  LAdValoremValor := BuscarValorDecimal(AConnection, SQLAliquotaAdValoremIS,
    LNCM, LDataStr, LTemAdValorem, LAdValoremDefinido);
  BuscarAdRemDecimal(AConnection, LNCM, LDataStr, LAdRemValor, LUnidade, LTemAdRem,
    LAdRemDefinido);

  LIncidencia := LTemAdValorem or LTemAdRem;

  { No Java, o modelo de alíquota do IS existe quando há valor resolvido
    (banco) ou quando o usuário informou alíquota nominal. }
  LAliquotaResolvida := LAdValoremDefinido or LAdRemDefinido or
    (TRTCDecimalUtil.Maior(AParams.AliquotaAdValoremInformada, TRTCDecimalUtil.Zero)) or
    (TRTCDecimalUtil.Maior(AParams.AliquotaAdRemInformada, TRTCDecimalUtil.Zero));
  LAdRemResolvido := LAdRemDefinido or TRTCDecimalUtil.Maior(AParams.AliquotaAdRemInformada, TRTCDecimalUtil.Zero);

  { ---- V3: unidade de medida quando a alíquota ad rem é informada pelo
    usuário (análise da alíquota nominal do grupo IS). ---- }
  if AParams.GrupoISInformado and TRTCDecimalUtil.Maior(AParams.AliquotaAdRemInformada, TRTCDecimalUtil.Zero) and
     (AParams.UnidadeIS = '') then
    AdicionarValidacao(AValidacoes, COD_ERRO_GENERICO_VALIDACAO,
      MSG_UNIDADE_IS_NECESSARIA_QUANDO_AD_REM_INFORMADO);

  { ---- V1: tipo de documento fiscal x Imposto Seletivo ---- }
  ValidarTipoDocumento(AParams.TpDoc, LNCM, '', LAliquotaResolvida,
    AValidacoes);

  { ---- V4: grupo IS e alíquota nominal obrigatórios ---- }
  ValidarExigenciaGrupoIS(LNCM, LDataStr, LAno, LIncidencia,
    LAliquotaResolvida, AParams, AValidacoes);

  { ---- V2: ad rem exige quantidade e unidade de medida ---- }
  ValidarQuantidadeEUnidade(AParams, LAliquotaResolvida, LAdRemResolvido,
    LUnidade, AValidacoes);

  Result := Length(AValidacoes) = 0;
end;

{ ============================================================
  Validações CBS/IBS do orquestrador (ProcessamentoItemService)
  ============================================================ }

{ Equivalente nativo de SituacaoTributariaRepository.existeCst (JPQL):
    existência do CST para o tributo na vigência do vínculo e da própria
    situação tributária. }
function SQLExisteCstPorTributo: string;
begin
  Result :=
    'SELECT 1 ' +
    '  FROM SITUACAO_TRIBUTARIA s ' +
    '  JOIN TRIBUTO_SITUACAO_TRIBUTARIA tst ON tst.TRST_SITR_ID = s.SITR_ID ' +
    ' WHERE COALESCE(s.SITR_CD, '''') = COALESCE(:cst, '''') ' +
    '   AND tst.TRST_TBTO_ID = :idTributo ' +
    '   AND :data BETWEEN tst.TRST_INICIO_VIGENCIA AND COALESCE(tst.TRST_FIM_VIGENCIA, :data) ' +
    '   AND :data BETWEEN s.SITR_INICIO_VIGENCIA AND COALESCE(s.SITR_FIM_VIGENCIA, :data) ' +
    ' LIMIT 1';
end;

{ Equivalente de ClassificacaoTributariaRepository.buscarClassificacaoTributaria
  (consulta nativa) filtrada pelo tributo 2 (CBS e IBS): devolve o CST ao qual
  a classificação está vinculada na vigência. }
function SQLBuscarClassificacaoCbsIbs: string;
begin
  Result :=
    'SELECT ct.CLTR_ID as id, ct.CLTR_CD as codigo, ct.CLTR_NOMENCLATURA as nomenclatura, st.SITR_CD as cst ' +
    '  FROM CLASSIFICACAO_TRIBUTARIA ct ' +
    '  JOIN SITUACAO_TRIBUTARIA st ON ct.CLTR_SITR_ID = st.SITR_ID ' +
    '  JOIN TRIBUTO_SITUACAO_TRIBUTARIA tst ON tst.TRST_SITR_ID = st.SITR_ID ' +
    '  JOIN TRIBUTO tb ON tst.TRST_TBTO_ID = tb.TBTO_ID ' +
    ' WHERE ct.CLTR_CD = :codigo ' +
    '   AND tb.TBTO_ID = :idTributo ' +
    '   AND :data BETWEEN ct.CLTR_INICIO_VIGENCIA AND COALESCE(ct.CLTR_FIM_VIGENCIA, :data) ' +
    '   AND :data BETWEEN st.SITR_INICIO_VIGENCIA AND COALESCE(st.SITR_FIM_VIGENCIA, :data) ' +
    '   AND :data BETWEEN tst.TRST_INICIO_VIGENCIA AND COALESCE(tst.TRST_FIM_VIGENCIA, :data) ' +
    '   AND :data BETWEEN tb.TBTO_INICIO_VIGENCIA AND COALESCE(tb.TBTO_FIM_VIGENCIA, :data)';
end;

{ Equivalente de SituacaoTributariaRepository.consultarSituacaoTributariaPorCodigo
  (consulta nativa): devolve a situação tributária vigente do CST para o
  tributo, incluindo a flag de exigência do grupo IBS/CBS. }
function SQLConsultarSituacaoTributariaCbsIbs: string;
begin
  Result :=
    'SELECT s.* ' +
    '  FROM SITUACAO_TRIBUTARIA s ' +
    '  JOIN TRIBUTO_SITUACAO_TRIBUTARIA tst ON tst.TRST_SITR_ID = s.SITR_ID ' +
    '  JOIN TRIBUTO t ON t.TBTO_ID = tst.TRST_TBTO_ID ' +
    ' WHERE COALESCE(s.SITR_CD, '''') = COALESCE(:cst, '''') ' +
    '   AND COALESCE(t.TBTO_ID, 0) = COALESCE(:idTributo, 0) ' +
    '   AND COALESCE(:data, '''') BETWEEN COALESCE(tst.TRST_INICIO_VIGENCIA, '''') AND COALESCE(tst.TRST_FIM_VIGENCIA, :data) ' +
    '   AND COALESCE(:data, '''') BETWEEN COALESCE(s.SITR_INICIO_VIGENCIA, '''') AND COALESCE(s.SITR_FIM_VIGENCIA, :data) ' +
    '   AND COALESCE(:data, '''') BETWEEN COALESCE(t.TBTO_INICIO_VIGENCIA, '''') AND COALESCE(t.TBTO_FIM_VIGENCIA, :data) ' +
    ' LIMIT 1';
end;

{ Validações CBS/IBS do orquestrador, na ordem de ProcessamentoItemService:
    · CST existe para CBS e IBS (tributo 2) na data
      (SituacaoTributariaNaoEncontradaException);
    · alíquotas nominais por ano do fato gerador
      (AliquotasNominaisInformadasIndevidamenteException até 2026;
       AliquotasNominaisNaoInformadasException a partir de 2027 quando o CST
       exige o grupo IBS/CBS);
    · cClassTrib vinculado ao CST
      (ClassificacaoTributariaNaoEncontradaException /
       ClassificacaoTributariaNaoVinculadaSituacaoTributariaException), só
      avaliado quando NCM ou NBS informado (guarda "sob demanda da plataforma").
  Devolve as validações reprovadas; Result = True quando o item é válido. }
class function TCalculoIS.ValidarCbsIbs(
  AConnection: TFDConnection;
  const AParams: TParametrosValidacaoCbsIbs;
  out AValidacoes: TValidacoesReforma
): Boolean;
var
  LQuery: TFDQuery;
  LExisteCst, LExigeGrupo: Boolean;
  LCSTVinculado: string;
begin
  AValidacoes := nil;
  Result := True;

  if AConnection = nil then
    Exit;

  { ---- CST x tributo: o CST deve existir para CBS e IBS na data ---- }
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text := SQLExisteCstPorTributo;
    LQuery.ParamByName('cst').AsString := AParams.CST;
    LQuery.ParamByName('idTributo').AsInteger := 2; { TributoEnum.CBS/IBS = 2 }
    LQuery.ParamByName('data').AsString := AParams.DataStr;
    LQuery.Open;
    LExisteCst := not LQuery.Eof;
  finally
    LQuery.Free;
  end;

  if not LExisteCst then
    AdicionarValidacao(AValidacoes, COD_SITUACAO_TRIBUTARIA_NAO_ENCONTRADA,
      Format(MSG_SITUACAO_TRIBUTARIA_NAO_ENCONTRADA,
        [AParams.CST, AParams.DataStr, 'CBS e IBS']));

  { ---- Alíquotas nominais por ano do fato gerador ---- }
  if AParams.Ano < ANO_LIMITE_SUPERIOR_ALIQUOTAS_NOMINAIS then
  begin
    { Até 2026 a calculadora resolve as alíquotas vigentes: informar nominais
      é proibido (informouAliquotasNominais do Java). }
    if AParams.AliquotaCbsInformada or AParams.AliquotaIbsEstadualInformada or
       AParams.AliquotaIbsMunicipalInformada or AParams.AliquotaISAdValoremInformada or
       AParams.AliquotaISAdRemInformada then
      AdicionarValidacao(AValidacoes, COD_ALIQUOTAS_NOMINAIS_INFORMADAS_INDEVIDAMENTE,
        MSG_ALIQUOTAS_NOMINAIS_INFORMADAS_INDEVIDAMENTE);
  end
  else
  begin
    { A partir de 2027 o grupo é obrigatório quando o CST exige o grupo
      IBS/CBS (SITR_IND_GIBSCBS). }
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text := SQLConsultarSituacaoTributariaCbsIbs;
      LQuery.ParamByName('cst').AsString := AParams.CST;
      LQuery.ParamByName('idTributo').AsInteger := 2; { TributoEnum.CBS.getCodigo() }
      LQuery.ParamByName('data').AsString := AParams.DataStr;
      LQuery.Open;
      LExigeGrupo := (not LQuery.Eof) and
        (LQuery.FieldByName('SITR_IND_GIBSCBS').AsInteger = 1);
    finally
      LQuery.Free;
    end;

    if LExigeGrupo and
       ((not AParams.AliquotaCbsInformada) or (not AParams.AliquotaIbsEstadualInformada) or
        (not AParams.AliquotaIbsMunicipalInformada)) then
      AdicionarValidacao(AValidacoes, COD_ALIQUOTAS_NOMINAIS_NAO_INFORMADAS,
        MSG_ALIQUOTAS_NOMINAIS_NAO_INFORMADAS);
  end;

  { ---- cClassTrib vinculado ao CST (só com NCM ou NBS informado) ---- }
  if (Trim(AParams.NCM) <> '') or (Trim(AParams.NBS) <> '') then
  begin
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text := SQLBuscarClassificacaoCbsIbs;
      LQuery.ParamByName('codigo').AsString := AParams.CClassTrib;
      LQuery.ParamByName('idTributo').AsInteger := 2;
      LQuery.ParamByName('data').AsString := AParams.DataStr;
      LQuery.Open;
      if LQuery.Eof then
        AdicionarValidacao(AValidacoes, COD_CLASSIFICACAO_TRIBUTARIA_NAO_ENCONTRADA,
          Format(MSG_CLASSIFICACAO_TRIBUTARIA_NAO_ENCONTRADA,
            [AParams.CClassTrib, AParams.DataStr, 'CBS e IBS']))
      else
      begin
        LCSTVinculado := LQuery.FieldByName('cst').AsString;
        if LCSTVinculado <> AParams.CST then
          AdicionarValidacao(AValidacoes, COD_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA,
            Format(MSG_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA,
              [AParams.CClassTrib, AParams.CST, 'CBS e IBS']));
      end;
    finally
      LQuery.Free;
    end;
  end;

  Result := Length(AValidacoes) = 0;
end;

{ ============================================================
  Nova validação: ValidarEntradaOperacao
  Validações de entrada expandidas para paridade com Java:
    · UF válida (existe na tabela UF)
    · Município válido (existe na tabela MUNICIPIO e pertence à UF)
    · tpDoc → TipoDfe vigente (tabela TIPO_DFE_CLASSIFICACAO)
    · CST existe para tributo (CBS/IBS = ID 2)
    · cClassTrib vinculado ao CST
    · NCM/NBS aplicável à classificação (modo PERMISSIVO)
    · Vínculo cClassTrib × TipoDFe (quando tpDoc informado)
  ============================================================ }

{ Verifica se a UF existe na tabela UF }
function UFExiste(AConnection: TFDConnection; const AUF: string): Boolean;
var
  LQuery: TFDQuery;
  LUFNormalizado: string;
begin
  Result := False;
  if (AConnection = nil) or (not AConnection.Connected) or (Trim(AUF) = '') then
    Exit;

  LUFNormalizado := UpperCase(Trim(AUF));

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT 1 FROM UF ' +
      ' WHERE UPPER(UF_SIGLA) = UPPER(:sigla) ' +
      ' LIMIT 1';
    LQuery.ParamByName('sigla').AsString := LUFNormalizado;
    LQuery.Open;
    Result := not LQuery.Eof;
  finally
    LQuery.Free;
  end;
end;

{ Verifica se o município existe na tabela MUNICIPIO e pertence à UF.
  Result:
    0 - município válido e vinculado à UF;
    1 - município inexistente;
    2 - município existente, mas vinculado a outra UF. }
function ValidarMunicipio(
  AConnection: TFDConnection;
  const ACodigoMunicipio: Integer;
  const AUF: string): Integer;
var
  LQuery: TFDQuery;
  LExiste: Boolean;
  LUFNormalizado: string;
begin
  Result := 1;
  if (AConnection = nil) or (not AConnection.Connected) or (ACodigoMunicipio <= 0) then
    Exit;

  LUFNormalizado := UpperCase(Trim(AUF));

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT COUNT(*) FROM MUNICIPIO m ' +
      ' WHERE m.MUNI_CD = :codigo';
    LQuery.ParamByName('codigo').AsInteger := ACodigoMunicipio;
    LQuery.Open;
    LExiste := LQuery.Fields[0].AsInteger > 0;
  finally
    LQuery.Free;
  end;

  if not LExiste then
    Exit(1);

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT COUNT(*) FROM MUNICIPIO m ' +
      ' JOIN UF u ON u.UF_CD = m.MUNI_UF_CD ' +
      ' WHERE m.MUNI_CD = :codigo ' +
      '   AND UPPER(u.UF_SIGLA) = UPPER(:uf)';
    LQuery.ParamByName('codigo').AsInteger := ACodigoMunicipio;
    LQuery.ParamByName('uf').AsString := LUFNormalizado;
    LQuery.Open;
    Result := 0;
    if LQuery.Fields[0].AsInteger = 0 then
      Result := 2;
  finally
    LQuery.Free;
  end;
end;

{ Resolve o tipo de documento fiscal vigente e devolve seu identificador. }
function BuscarTipoDfeVigente(
  AConnection: TFDConnection;
  ATpDoc: Integer;
  const AData: string;
  out ATipoDfeId: Integer): Boolean;
var
  LQuery: TFDQuery;
begin
  ATipoDfeId := 0;
  Result := False;
  if (AConnection = nil) or (not AConnection.Connected) or (ATpDoc <= 0) then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT TPDF_ID FROM TIPO_DFE ' +
      ' WHERE TPDF_TIPO = :tpDoc ' +
      '   AND :data BETWEEN TPDF_INICIO_VIGENCIA ' +
      '                  AND COALESCE(TPDF_FIM_VIGENCIA, :data) ' +
      ' ORDER BY TPDF_INICIO_VIGENCIA DESC ' +
      ' LIMIT 1';
    LQuery.ParamByName('tpDoc').AsInteger := ATpDoc;
    LQuery.ParamByName('data').AsString := AData;
    LQuery.Open;
    if not LQuery.Eof then
    begin
      ATipoDfeId := LQuery.Fields[0].AsInteger;
      Result := True;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Busca o identificador e o CST da classificação tributária vigente para
  CBS/IBS. A classificação pode ter mais de uma versão com o mesmo código;
  a vigência determina qual versão deve participar dos vínculos. }
function BuscarClassificacaoCbsIbsVigente(
  AConnection: TFDConnection;
  const ACClassTrib, AData: string;
  out ACLTRId: Integer;
  out ACST: string): Boolean;
var
  LQuery: TFDQuery;
begin
  ACLTRId := 0;
  ACST := '';
  Result := False;
  if (AConnection = nil) or (Trim(ACClassTrib) = '') then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT ct.CLTR_ID, st.SITR_CD ' +
      '  FROM CLASSIFICACAO_TRIBUTARIA ct ' +
      '  JOIN SITUACAO_TRIBUTARIA st ON st.SITR_ID = ct.CLTR_SITR_ID ' +
      '  JOIN TRIBUTO_SITUACAO_TRIBUTARIA tst ON tst.TRST_SITR_ID = st.SITR_ID ' +
      ' WHERE ct.CLTR_CD = :codigo ' +
      '   AND tst.TRST_TBTO_ID = 2 ' +
      '   AND :data BETWEEN ct.CLTR_INICIO_VIGENCIA ' +
      '                  AND COALESCE(ct.CLTR_FIM_VIGENCIA, :data) ' +
      '   AND :data BETWEEN st.SITR_INICIO_VIGENCIA ' +
      '                  AND COALESCE(st.SITR_FIM_VIGENCIA, :data) ' +
      '   AND :data BETWEEN tst.TRST_INICIO_VIGENCIA ' +
      '                  AND COALESCE(tst.TRST_FIM_VIGENCIA, :data) ' +
      ' ORDER BY ct.CLTR_INICIO_VIGENCIA DESC ' +
      ' LIMIT 1';
    LQuery.ParamByName('codigo').AsString := ACClassTrib;
    LQuery.ParamByName('data').AsString := AData;
    LQuery.Open;
    if not LQuery.Eof then
    begin
      ACLTRId := LQuery.Fields[0].AsInteger;
      ACST := LQuery.Fields[1].AsString;
      Result := True;
    end;
  finally
    LQuery.Free;
  end;
end;

{ Executa uma consulta lógica e devolve True quando o resultado for 1. }
function ConsultaBooleana(
  AConnection: TFDConnection;
  const ASQL: string;
  const AParametricValue: string;
  const AParamName: string;
  const AData: string): Boolean;
var
  LQuery: TFDQuery;
begin
  Result := False;
  if AConnection = nil then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text := ASQL;
    if AParamName <> '' then
      LQuery.ParamByName(AParamName).AsString := AParametricValue;
    LQuery.ParamByName('data').AsString := AData;
    LQuery.Open;
    Result := (not LQuery.Eof) and (LQuery.Fields[0].AsInteger > 0);
  finally
    LQuery.Free;
  end;
end;

{ Avalia a aplicabilidade de NCM/NBS conforme a tabela-verdade do Java.
  Uma classificação sem anexo aceita qualquer código. Com anexo, o código
  é rejeitado quando não existe vínculo vigente que o cubra ou quando ele é
  coberto somente por uma exceção, sem outro vínculo livre de exceções. }
function NomenclaturaNaoAplicavel(
  AConnection: TFDConnection;
  ACLTRId: Integer;
  const ANCM, ANBS, AData: string): Boolean;
var
  LPossuiAnexo: Boolean;
  LAplicavel: Boolean;
  LTemExcecao: Boolean;
  LTemSemExcecao: Boolean;
begin
  Result := False;
  if (AConnection = nil) or (ACLTRId <= 0) then
    Exit;

  if ANCM <> '' then
  begin
    LPossuiAnexo := ConsultaBooleana(AConnection,
      'SELECT EXISTS(SELECT 1 FROM NCM_APLICAVEL na ' +
      ' WHERE na.NCMA_CLTR_ID = :cltr ' +
      '   AND :data BETWEEN na.NCMA_INICIO_VIGENCIA ' +
      '                  AND COALESCE(na.NCMA_FIM_VIGENCIA, :data))',
      IntToStr(ACLTRId), 'cltr', AData);
    if not LPossuiAnexo then
      Exit;

    LAplicavel := ConsultaBooleana(AConnection,
      'SELECT EXISTS(SELECT 1 FROM NCM_APLICAVEL na ' +
      ' WHERE na.NCMA_CLTR_ID = :cltr ' +
      '   AND na.NCMA_NCM_CD = SUBSTR(:ncm, 1, LENGTH(na.NCMA_NCM_CD)) ' +
      '   AND :data BETWEEN na.NCMA_INICIO_VIGENCIA ' +
      '                  AND COALESCE(na.NCMA_FIM_VIGENCIA, :data))',
      ANCM, 'ncm', AData);

    LTemExcecao := ConsultaBooleana(AConnection,
      'SELECT EXISTS(SELECT 1 FROM EXCECAO_NCM_APLICAVEL e ' +
      ' JOIN NCM_APLICAVEL na ON na.NCMA_ID = e.ENCM_NCMA_ID ' +
      ' WHERE na.NCMA_CLTR_ID = :cltr ' +
      '   AND na.NCMA_NCM_CD = SUBSTR(:ncm, 1, LENGTH(na.NCMA_NCM_CD)) ' +
      '   AND e.ENCM_NCM_CD = SUBSTR(:ncm, 1, LENGTH(e.ENCM_NCM_CD)) ' +
      '   AND :data BETWEEN na.NCMA_INICIO_VIGENCIA ' +
      '                  AND COALESCE(na.NCMA_FIM_VIGENCIA, :data) ' +
      '   AND :data BETWEEN e.ENCM_INICIO_VIGENCIA ' +
      '                  AND COALESCE(e.ENCM_FIM_VIGENCIA, :data))',
      ANCM, 'ncm', AData);

    LTemSemExcecao := ConsultaBooleana(AConnection,
      'SELECT EXISTS(SELECT 1 FROM NCM_APLICAVEL na ' +
      ' LEFT JOIN EXCECAO_NCM_APLICAVEL e ' +
      '   ON e.ENCM_NCMA_ID = na.NCMA_ID ' +
      '  AND :data BETWEEN e.ENCM_INICIO_VIGENCIA ' +
      '                 AND COALESCE(e.ENCM_FIM_VIGENCIA, :data) ' +
      ' WHERE na.NCMA_CLTR_ID = :cltr ' +
      '   AND na.NCMA_NCM_CD = SUBSTR(:ncm, 1, LENGTH(na.NCMA_NCM_CD)) ' +
      '   AND :data BETWEEN na.NCMA_INICIO_VIGENCIA ' +
      '                  AND COALESCE(na.NCMA_FIM_VIGENCIA, :data) ' +
      '   AND e.ENCM_ID IS NULL)',
      ANCM, 'ncm', AData);

    Result := (not LAplicavel) or (LTemExcecao and (not LTemSemExcecao));
    Exit;
  end;

  if ANBS <> '' then
  begin
    LPossuiAnexo := ConsultaBooleana(AConnection,
      'SELECT EXISTS(SELECT 1 FROM NBS_APLICAVEL na ' +
      ' WHERE na.NBSA_CLTR_ID = :cltr ' +
      '   AND :data BETWEEN na.NBSA_INICIO_VIGENCIA ' +
      '                  AND COALESCE(na.NBSA_FIM_VIGENCIA, :data))',
      IntToStr(ACLTRId), 'cltr', AData);
    if not LPossuiAnexo then
      Exit;

    LAplicavel := ConsultaBooleana(AConnection,
      'SELECT EXISTS(SELECT 1 FROM NBS_APLICAVEL na ' +
      ' WHERE na.NBSA_CLTR_ID = :cltr ' +
      '   AND na.NBSA_NBS_CD = SUBSTR(:nbs, 1, LENGTH(na.NBSA_NBS_CD)) ' +
      '   AND :data BETWEEN na.NBSA_INICIO_VIGENCIA ' +
      '                  AND COALESCE(na.NBSA_FIM_VIGENCIA, :data))',
      ANBS, 'nbs', AData);

    LTemExcecao := ConsultaBooleana(AConnection,
      'SELECT EXISTS(SELECT 1 FROM EXCECAO_NBS_APLICAVEL e ' +
      ' JOIN NBS_APLICAVEL na ON na.NBSA_ID = e.ENBS_NBSA_ID ' +
      ' WHERE na.NBSA_CLTR_ID = :cltr ' +
      '   AND na.NBSA_NBS_CD = SUBSTR(:nbs, 1, LENGTH(na.NBSA_NBS_CD)) ' +
      '   AND e.ENBS_NBS_CD = SUBSTR(:nbs, 1, LENGTH(e.ENBS_NBS_CD)) ' +
      '   AND :data BETWEEN na.NBSA_INICIO_VIGENCIA ' +
      '                  AND COALESCE(na.NBSA_FIM_VIGENCIA, :data) ' +
      '   AND :data BETWEEN e.ENBS_INICIO_VIGENCIA ' +
      '                  AND COALESCE(e.ENBS_FIM_VIGENCIA, :data))',
      ANBS, 'nbs', AData);

    LTemSemExcecao := ConsultaBooleana(AConnection,
      'SELECT EXISTS(SELECT 1 FROM NBS_APLICAVEL na ' +
      ' LEFT JOIN EXCECAO_NBS_APLICAVEL e ' +
      '   ON e.ENBS_NBSA_ID = na.NBSA_ID ' +
      '  AND :data BETWEEN e.ENBS_INICIO_VIGENCIA ' +
      '                 AND COALESCE(e.ENBS_FIM_VIGENCIA, :data) ' +
      ' WHERE na.NBSA_CLTR_ID = :cltr ' +
      '   AND na.NBSA_NBS_CD = SUBSTR(:nbs, 1, LENGTH(na.NBSA_NBS_CD)) ' +
      '   AND :data BETWEEN na.NBSA_INICIO_VIGENCIA ' +
      '                  AND COALESCE(na.NBSA_FIM_VIGENCIA, :data) ' +
      '   AND e.ENBS_ID IS NULL)',
      ANBS, 'nbs', AData);

    Result := (not LAplicavel) or (LTemExcecao and (not LTemSemExcecao));
  end;
end;

{ Adiciona um aviso não fatal às validações permissivas. }
procedure AdicionarAvisoEntrada(
  var AAvisos: TAvisosValidacaoEntrada;
  const AMensagem: string);
var
  LIndice: Integer;
begin
  LIndice := Length(AAvisos);
  SetLength(AAvisos, LIndice + 1);
  AAvisos[LIndice] := AMensagem;
end;

{ Compatibilidade com a regra interna anterior: município não encontrado ou
  pertencente a outra UF. }
function MunicipioExiste(
  AConnection: TFDConnection;
  const ACodigoMunicipio: Integer;
  const AUF: string): Boolean;
begin
  Result := ValidarMunicipio(AConnection, ACodigoMunicipio, AUF) = 0;
end;

{ Validações de entrada da operação (paridade Java ProcessamentoItemService).
  Sobrecarga principal: devolve também os avisos das regras permissivas
  (NCM/NBS não aplicável). }
class function TCalculoIS.ValidarEntradaOperacao(
  AConnection: TFDConnection;
  const AParams: TParametrosValidacaoEntrada;
  out AValidacoes: TValidacoesReforma;
  out AAvisos: TAvisosValidacaoEntrada
): Boolean;
var
  LQuery: TFDQuery;
  LDataStr: string;
  LTipoDfeId: Integer;
  LCLTRId: Integer;
  LCST: string;
begin
  AValidacoes := nil;
  AAvisos := nil;
  Result := True;

  if (AConnection = nil) or (not AConnection.Connected) then
    Exit;

  LDataStr := FormatDateTime('YYYY-MM-DD', AParams.Data);

  { ---- 1. UF válida (tabela UF) ---- }
  if not UFExiste(AConnection, AParams.UF) then
    AdicionarValidacao(AValidacoes, COD_UF_INVALIDA,
      Format(MSG_UF_INVALIDA, [AParams.UF]));

  { ---- 2. Município válido e pertencente à UF (status 0/1/2) ---- }
  if AParams.Municipio > 0 then
  begin
    case ValidarMunicipio(AConnection, AParams.Municipio, AParams.UF) of
      1: AdicionarValidacao(AValidacoes, COD_MUNICIPIO_INVALIDO,
        Format(MSG_MUNICIPIO_INVALIDO, [AParams.Municipio, AParams.UF]));
      2: AdicionarValidacao(AValidacoes, COD_MUNICIPIO_INVALIDO,
        Format('Município %d existe, mas não pertence à UF %s.', [AParams.Municipio, AParams.UF]));
    end;
  end;

  { ---- 3. tpDoc → TipoDfe vigente (tabela TIPO_DFE) ---- }
  if (AParams.TpDoc > 0) and (not BuscarTipoDfeVigente(AConnection, AParams.TpDoc, LDataStr, LTipoDfeId)) then
    AdicionarValidacao(AValidacoes, COD_TIPO_DFE_NAO_ENCONTRADO,
      Format(MSG_TIPO_DFE_NAO_ENCONTRADO, [AParams.TpDoc]));

  { ---- 4. CST existe para tributo CBS/IBS (ID 2) ---- }
  if Trim(AParams.CST) <> '' then
  begin
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text := SQLExisteCstPorTributo;
      LQuery.ParamByName('cst').AsString := AParams.CST;
      LQuery.ParamByName('idTributo').AsInteger := 2;
      LQuery.ParamByName('data').AsString := LDataStr;
      LQuery.Open;
      if LQuery.Eof then
        AdicionarValidacao(AValidacoes, COD_SITUACAO_TRIBUTARIA_NAO_ENCONTRADA,
          Format(MSG_SITUACAO_TRIBUTARIA_NAO_ENCONTRADA, [AParams.CST, LDataStr, 'CBS e IBS']));
    finally
      LQuery.Free;
    end;
  end;

  { ---- 5. cClassTrib vinculado ao CST ---- }
  if (Trim(AParams.CClassTrib) <> '') and (Trim(AParams.CST) <> '') then
  begin
    if not BuscarClassificacaoCbsIbsVigente(AConnection, AParams.CClassTrib, LDataStr, LCLTRId, LCST) then
      AdicionarValidacao(AValidacoes, COD_CLASSIFICACAO_TRIBUTARIA_NAO_ENCONTRADA,
        Format(MSG_CLASSIFICACAO_TRIBUTARIA_NAO_ENCONTRADA, [AParams.CClassTrib, LDataStr, 'CBS e IBS']))
    else if LCST <> AParams.CST then
      AdicionarValidacao(AValidacoes, COD_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA,
        Format(MSG_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA, [AParams.CClassTrib, AParams.CST, 'CBS e IBS']));
  end;

  { ---- 6. NCM/NBS aplicável à classificação (modo PERMISSIVO → aviso, não erro) ---- }
  if (Trim(AParams.NCM) <> '') and (Trim(AParams.CClassTrib) <> '') then
  begin
    if BuscarClassificacaoCbsIbsVigente(AConnection, AParams.CClassTrib, LDataStr, LCLTRId, LCST) then
      if NomenclaturaNaoAplicavel(AConnection, LCLTRId, AParams.NCM, '', LDataStr) then
        AdicionarAvisoEntrada(AAvisos,
          Format(MSG_NCM_NAO_APLICAVEL_CLASSIFICACAO, [AParams.NCM, AParams.CClassTrib]));
  end;

  if (Trim(AParams.NBS) <> '') and (Trim(AParams.CClassTrib) <> '') then
  begin
    if BuscarClassificacaoCbsIbsVigente(AConnection, AParams.CClassTrib, LDataStr, LCLTRId, LCST) then
      if NomenclaturaNaoAplicavel(AConnection, LCLTRId, '', AParams.NBS, LDataStr) then
        AdicionarAvisoEntrada(AAvisos,
          Format(MSG_NBS_NAO_APLICAVEL_CLASSIFICACAO, [AParams.NBS, AParams.CClassTrib]));
  end;

  { ---- 7. Vínculo cClassTrib × TipoDFe (quando tpDoc informado) ---- }
  if (AParams.TpDoc > 0) and (Trim(AParams.CClassTrib) <> '') then
  begin
    if BuscarTipoDfeVigente(AConnection, AParams.TpDoc, LDataStr, LTipoDfeId) and
       BuscarClassificacaoCbsIbsVigente(AConnection, AParams.CClassTrib, LDataStr, LCLTRId, LCST) then
    begin
      LQuery := TFDQuery.Create(nil);
      try
        LQuery.Connection := AConnection;
        LQuery.SQL.Text :=
          'SELECT COUNT(*) FROM TIPO_DFE_CLASSIFICACAO tdcl ' +
          ' WHERE tdcl.TDCL_TPDF_ID = :tpDfeId ' +
          '   AND tdcl.TDCL_CLTR_ID = :cltrId ' +
          '   AND :data BETWEEN tdcl.TDCL_INICIO_VIGENCIA ' +
          '                  AND COALESCE(tdcl.TDCL_FIM_VIGENCIA, :data)';
        LQuery.ParamByName('tpDfeId').AsInteger := LTipoDfeId;
        LQuery.ParamByName('cltrId').AsInteger := LCLTRId;
        LQuery.ParamByName('data').AsString := LDataStr;
        LQuery.Open;
        if LQuery.Fields[0].AsInteger = 0 then
          AdicionarValidacao(AValidacoes, COD_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA_TIPO_DFE,
            Format(MSG_CLASSIFICACAO_TRIBUTARIA_NAO_VINCULADA_TIPO_DFE, [AParams.CClassTrib, AParams.TpDoc]));
      finally
        LQuery.Free;
      end;
    end;
  end;

  Result := Length(AValidacoes) = 0;
end;

{ Sobrecarga de compatibilidade: chama a nova e descarta apenas os avisos. }
class function TCalculoIS.ValidarEntradaOperacao(
  AConnection: TFDConnection;
  const AParams: TParametrosValidacaoEntrada;
  out AValidacoes: TValidacoesReforma
): Boolean;
var
  LAvisos: TAvisosValidacaoEntrada;
begin
  Result := ValidarEntradaOperacao(AConnection, AParams, AValidacoes, LAvisos);
end;

end.
