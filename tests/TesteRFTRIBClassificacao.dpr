program TesteRFTRIBClassificacao;

{$APPTYPE CONSOLE}

uses
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  System.IOUtils,
  System.SysUtils,
  uRFTRIBClassificacao in '..\src\uRFTRIBClassificacao.pas',
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBRepositorio in '..\src\uRFTRIBRepositorio.pas';

type
  TMunicipiosTeste = array[0..3] of Int64;

procedure AssertEquals(
  const AEsperado, AObtido, ACaso: string);
begin
  if AEsperado <> AObtido then
    raise Exception.CreateFmt(
      '%s: esperado "%s", obtido "%s"', [ACaso, AEsperado, AObtido]);
end;

procedure AssertTrue(ACondicao: Boolean; const ACaso: string);
begin
  if not ACondicao then
    raise Exception.Create(ACaso);
end;

procedure TestarClassificacao(
  AService: TRFTRIBClassificacaoService);
var
  LClassificacao: TRFTRIBClassificacao;
begin
  LClassificacao := AService.BuscarPorCodigo(
    '000001', 2, EncodeDate(2026, 1, 1));
  AssertEquals('000001', LClassificacao.Codigo, 'codigo cClassTrib');
  AssertEquals('000', LClassificacao.CST, 'codigo CST');
  AssertTrue(LClassificacao.ID > 0, 'id da classificacao');
  AssertTrue(LClassificacao.TipoAliquota <> '', 'tipo de aliquota');
  AssertTrue(LClassificacao.PermiteIBSCBS, 'indicador IBS/CBS');
  AssertTrue(not LClassificacao.PermiteReducao, 'indicador de reducao');
end;

procedure TestarResolucaoNCM(
  AService: TRFTRIBClassificacaoService);
var
  LRejeitada: Boolean;
begin
  AssertEquals(
    '000001',
    AService.BuscarCodigoPorNCM(
      '01012100', EncodeDate(2027, 1, 1)),
    'classificacao resolvida por NCM');

  LRejeitada := False;
  try
    AService.BuscarCodigoPorNCM(
      '01069000', EncodeDate(2027, 1, 1));
  except
    on E: ERFTRIBClassificacao do
      LRejeitada := True;
  end;
  AssertTrue(
    LRejeitada,
    'NCM com classificacoes ambiguas deve exigir cClassTrib explicito');

  LRejeitada := False;
  try
    AService.BuscarCodigoPorNCM(
      '99999999', EncodeDate(2027, 1, 1));
  except
    on E: ERFTRIBClassificacaoNaoEncontrada do
      LRejeitada := True;
  end;
  AssertTrue(
    LRejeitada,
    'NCM sem classificacao vigente deveria gerar erro');
end;

procedure TestarReducao(
  AService: TRFTRIBClassificacaoService);
var
  LTributoId: Integer;
  LRejeitada: Boolean;
begin
  for LTributoId := 2 to 4 do
    AssertEquals(
      '60',
      TRFTRIBDecimalUtil.Texto(
        AService.BuscarPercentualReducao(
          '011001', LTributoId, EncodeDate(2027, 1, 1))),
      'reducao por classificacao e tributo');

  LRejeitada := False;
  try
    AService.BuscarPercentualReducao(
      '000001', 2, EncodeDate(2027, 1, 1));
  except
    on E: ERFTRIBClassificacao do
      LRejeitada := True;
  end;
  AssertTrue(
    LRejeitada,
    'classificacao sem permissao de reducao deveria gerar erro');
end;

procedure TestarReducaoAusente(
  AService: TRFTRIBClassificacaoService);
var
  LRejeitada: Boolean;
begin
  LRejeitada := False;
  try
    AService.BuscarPercentualReducao(
      '011001', 2, EncodeDate(2027, 1, 1));
  except
    on E: ERFTRIBReducaoNaoEncontrada do
      LRejeitada := True;
  end;
  AssertTrue(
    LRejeitada,
    'classificacao redutivel sem percentual vigente deveria gerar erro');
end;

procedure TestarDiferimento(
  AService: TRFTRIBClassificacaoService);
var
  LDiferimento: TRFTRIBDiferimento;
  LRejeitada: Boolean;
begin
  LDiferimento := AService.BuscarDiferimento(
    '515001', EncodeDate(2027, 1, 1));
  AssertTrue(LDiferimento.TemDiferimento,
    'classificacao 515001 deve resolver diferimento vigente');
  AssertEquals('100', TRFTRIBDecimalUtil.Texto(LDiferimento.Percentual),
    'percentual de diferimento da classificacao');
  AssertEquals('tributoCalculado*1.00', LDiferimento.ExpressaoValor,
    'expressao vigente do valor diferido');

  LDiferimento := AService.BuscarDiferimento(
    '000001', EncodeDate(2027, 1, 1));
  AssertTrue(not LDiferimento.TemDiferimento,
    'classificacao sem diferimento nao deve inventar grupo');

  LRejeitada := False;
  try
    AService.BuscarDiferimento(
      '999999', EncodeDate(2027, 1, 1));
  except
    on E: ERFTRIBClassificacaoNaoEncontrada do
      LRejeitada := True;
  end;
  AssertTrue(LRejeitada,
    'classificacao inexistente deve falhar ao resolver diferimento');
end;

procedure TestarAliquotas(
  AService: TRFTRIBClassificacaoService);
begin
  AssertEquals(
    '0.9',
    TRFTRIBDecimalUtil.Texto(
      AService.BuscarAliquotaReferenciaPercentual(
        2, EncodeDate(2026, 6, 15))),
    'aliquota de referencia CBS');
  AssertEquals(
    '0.1',
    TRFTRIBDecimalUtil.Texto(
      AService.BuscarAliquotaReferenciaPercentual(
        3, EncodeDate(2026, 6, 15))),
    'aliquota de referencia IBS UF');
  AssertEquals(
    '0',
    TRFTRIBDecimalUtil.Texto(
      AService.BuscarAliquotaReferenciaPercentual(
        4, EncodeDate(2026, 6, 15))),
    'aliquota de referencia IBS municipio');
  AssertEquals(
    '0.9',
    TRFTRIBDecimalUtil.Texto(
      AService.BuscarAliquotaAplicavelPercentual(
        2, 'RS', 4314902, EncodeDate(2026, 6, 15))),
    'aliquota padrao sem registro local');
end;

procedure TestarErrosExplicitos(
  AService: TRFTRIBClassificacaoService);
var
  LRejeitada: Boolean;
begin
  LRejeitada := False;
  try
    AService.BuscarPorCodigo('999999', 2, EncodeDate(2026, 6, 15));
  except
    on E: ERFTRIBClassificacaoNaoEncontrada do
      LRejeitada := True;
  end;
  AssertTrue(LRejeitada, 'classificacao inexistente deveria gerar erro');

  LRejeitada := False;
  try
    AService.BuscarPorCodigo('000001', 2, EncodeDate(2025, 12, 31));
  except
    on E: ERFTRIBClassificacaoNaoEncontrada do
      LRejeitada := True;
  end;
  AssertTrue(
    LRejeitada,
    'classificacao fora de vigencia deveria gerar erro');

  LRejeitada := False;
  try
    AService.BuscarAliquotaReferenciaPercentual(
      99, EncodeDate(2026, 6, 15));
  except
    on E: ERFTRIBAliquotaNaoEncontrada do
      LRejeitada := True;
  end;
  AssertTrue(LRejeitada, 'aliquota inexistente deveria gerar erro');

  LRejeitada := False;
  try
    AService.BuscarAliquotaReferenciaPercentual(
      2, EncodeDate(2025, 12, 31));
  except
    on E: ERFTRIBAliquotaNaoEncontrada do
      LRejeitada := True;
  end;
  AssertTrue(
    LRejeitada,
    'aliquota fora de vigencia deveria gerar erro');

  LRejeitada := False;
  try
    AService.BuscarAliquotaAplicavelPercentual(
      2, 'XX', 0, EncodeDate(2026, 6, 15));
  except
    on E: ERFTRIBClassificacao do
      LRejeitada := True;
  end;
  AssertTrue(LRejeitada, 'UF inexistente deveria gerar erro');
end;

function NovoCaminhoTemporario: string;
var
  LGUID: TGUID;
begin
  if CreateGUID(LGUID) <> 0 then
    raise Exception.Create('Nao foi possivel gerar o nome do banco temporario.');
  Result := TPath.Combine(
    TPath.GetTempPath,
    'rftrib-t006-' + Copy(GUIDToString(LGUID), 2, 36) + '.db');
end;

procedure PrepararBancoSintetico(
  const ABaseOficial, ABancoTemporario: string;
  out AMunicipios: TMunicipiosTeste);
var
  LConexao: TFDConnection;
  LQuery: TFDQuery;
  LIndice: Integer;
  LProximoID: Int64;
  LFormas: array[0..3] of string;
  LValores: array[0..3] of Double;
begin
  TFile.Copy(ABaseOficial, ABancoTemporario);
  LConexao := TFDConnection.Create(nil);
  try
    LConexao.LoginPrompt := False;
    LConexao.Params.DriverID := 'SQLite';
    LConexao.Params.Database := ABancoTemporario;
    LConexao.Params.Values['OpenMode'] := 'ReadWrite';
    LConexao.Connected := True;

    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := LConexao;
      LQuery.SQL.Text :=
        'SELECT MUNI_CD FROM MUNICIPIO ' +
        'WHERE MUNI_UF_CD = 43 ORDER BY MUNI_CD LIMIT 4';
      LQuery.Open;
      LIndice := 0;
      while not LQuery.Eof do
      begin
        AMunicipios[LIndice] :=
          LQuery.FieldByName('MUNI_CD').AsLargeInt;
        Inc(LIndice);
        LQuery.Next;
      end;
      LQuery.Close;
      if LIndice <> Length(AMunicipios) then
        raise Exception.Create(
          'A base de teste nao possui municipios suficientes para os casos sinteticos.');

      LQuery.SQL.Text :=
        'SELECT COALESCE(MAX(ALPA_ID), 0) + 1 AS PROXIMO_ID ' +
        'FROM ALIQUOTA_PADRAO';
      LQuery.Open;
      LProximoID := LQuery.FieldByName('PROXIMO_ID').AsLargeInt;
      LQuery.Close;

      LFormas[0] := 'ACRESCIMO';
      LFormas[1] := 'DECRESCIMO';
      LFormas[2] := 'SUBSTITUICAO';
      LFormas[3] := 'DECRESCIMO';
      LValores[0] := 0.25;
      LValores[1] := 0.25;
      LValores[2] := 1.25;
      LValores[3] := 1.0;

      LQuery.SQL.Text :=
        'INSERT INTO ALIQUOTA_PADRAO ' +
        '(ALPA_ID, ALPA_VALOR, ALPA_MUNI_CD, ALPA_UF_CD, ALPA_ALRE_ID, ' +
        'ALPA_FORMA_APLICACAO, ALPA_INICIO_VIGENCIA, ALPA_FIM_VIGENCIA) ' +
        'VALUES (:id, :valor, :municipio, 43, 1, :forma, ' +
        '''2026-01-01'', NULL)';
      for LIndice := 0 to High(AMunicipios) do
      begin
        LQuery.ParamByName('id').AsLargeInt := LProximoID + LIndice;
        LQuery.ParamByName('valor').AsFloat := LValores[LIndice];
        LQuery.ParamByName('municipio').AsLargeInt := AMunicipios[LIndice];
        LQuery.ParamByName('forma').AsString := LFormas[LIndice];
        LQuery.ExecSQL;
      end;

      LQuery.SQL.Text :=
        'DELETE FROM PERCENTUAL_REDUCAO ' +
        'WHERE PERE_CLTR_ID = (SELECT CLTR_ID ' +
        'FROM CLASSIFICACAO_TRIBUTARIA WHERE CLTR_CD = :codigo) ' +
        'AND PERE_TBTO_ID = 2';
      LQuery.ParamByName('codigo').AsString := '011001';
      LQuery.ExecSQL;
      if LQuery.RowsAffected <> 1 then
        raise Exception.Create(
          'A reducao do tributo CBS nao foi removida do banco sintetico.');
    finally
      LQuery.Free;
    end;
  finally
    LConexao.Free;
  end;
end;

procedure TestarComposicaoAliquotasSinteticas(
  AService: TRFTRIBClassificacaoService;
  const AMunicipios: TMunicipiosTeste);
var
  LRejeitada: Boolean;
begin
  AssertEquals(
    '1.15',
    TRFTRIBDecimalUtil.Texto(
      AService.BuscarAliquotaAplicavelPercentual(
        2, 'RS', AMunicipios[0], EncodeDate(2026, 6, 15))),
    'forma ACRESCIMO');
  AssertEquals(
    '0.65',
    TRFTRIBDecimalUtil.Texto(
      AService.BuscarAliquotaAplicavelPercentual(
        2, 'RS', AMunicipios[1], EncodeDate(2026, 6, 15))),
    'forma DECRESCIMO');
  AssertEquals(
    '1.25',
    TRFTRIBDecimalUtil.Texto(
      AService.BuscarAliquotaAplicavelPercentual(
        2, 'RS', AMunicipios[2], EncodeDate(2026, 6, 15))),
    'forma SUBSTITUICAO');

  LRejeitada := False;
  try
    AService.BuscarAliquotaAplicavelPercentual(
      2, 'RS', AMunicipios[3], EncodeDate(2026, 6, 15));
  except
    on E: ERFTRIBClassificacao do
      LRejeitada := True;
  end;
  AssertTrue(
    LRejeitada,
    'aliquota aplicavel negativa deveria gerar erro');
end;

var
  LRepositorio: TRFTRIBRepositorio;
  LService: TRFTRIBClassificacaoService;
  LMunicipios: TMunicipiosTeste;
  LBancoTemporario: string;

begin
  try
    if ParamCount <> 1 then
      raise Exception.Create(
        'Informe o caminho da copia de teste da base oficial v0074.');

    LRepositorio := TRFTRIBRepositorio.Create(ParamStr(1));
    try
      LService := TRFTRIBClassificacaoService.Create(LRepositorio);
      try
        TestarClassificacao(LService);
        TestarResolucaoNCM(LService);
        TestarReducao(LService);
        TestarDiferimento(LService);
        TestarAliquotas(LService);
        TestarErrosExplicitos(LService);
      finally
        LService.Free;
      end;
    finally
      LRepositorio.Free;
    end;

    LBancoTemporario := NovoCaminhoTemporario;
    try
      PrepararBancoSintetico(ParamStr(1), LBancoTemporario, LMunicipios);
      LRepositorio := TRFTRIBRepositorio.Create(LBancoTemporario);
      try
        LService := TRFTRIBClassificacaoService.Create(LRepositorio);
        try
          TestarReducaoAusente(LService);
          TestarComposicaoAliquotasSinteticas(LService, LMunicipios);
        finally
          LService.Free;
        end;
      finally
        LRepositorio.Free;
      end;
    finally
      if FileExists(LBancoTemporario) then
        DeleteFile(LBancoTemporario);
    end;

    Writeln(
      'PASS: classificacao, reducao, vigencias e formas de aliquota verificadas.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
