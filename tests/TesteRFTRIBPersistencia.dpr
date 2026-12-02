program TesteRFTRIBPersistencia;

{$APPTYPE CONSOLE}

uses
  FireDAC.Comp.Client,
  FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef,
  FireDAC.Stan.Param,
  System.SysUtils,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBBaseCalculo in '..\src\uRFTRIBBaseCalculo.pas',
  uRFTRIBClassificacao in '..\src\uRFTRIBClassificacao.pas',
  uRFTRIBIS in '..\src\uRFTRIBIS.pas',
  uRFTRIBPersistencia in '..\src\uRFTRIBPersistencia.pas',
  uRFTRIBRegimeRegular in '..\src\uRFTRIBRegimeRegular.pas',
  uRFTRIBSaida in '..\src\uRFTRIBSaida.pas';

procedure AssertTrue(ACondicao: Boolean; const ACaso: string);
begin
  if not ACondicao then
    raise Exception.Create(ACaso);
end;

procedure AssertText(const AEsperado, AObtido, ACaso: string);
begin
  if AEsperado <> AObtido then
    raise Exception.CreateFmt(
      '%s: esperado "%s", obtido "%s".', [ACaso, AEsperado, AObtido]);
end;

function Decimal(const AValor: string): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.DeTextoExato(AValor);
end;

procedure CriarTabelaTeste(AConnection: TFDConnection);
begin
  AConnection.ExecSQL(
    'CREATE TABLE RFTRIB_NFE_ITEM (' +
    'DOCUMENTO_REF VARCHAR(64) NOT NULL, ITEM_SEQ INTEGER NOT NULL, ' +
    'CALCULADO_EM TIMESTAMP DEFAULT CURRENT_TIMESTAMP, ' +
    'BASE_CALCULO VARCHAR(40) NOT NULL, ' +
    'GRUPO_CBS INTEGER NOT NULL, CST_CBS VARCHAR(3), ' +
    'CCLASS_TRIB_CBS VARCHAR(10), VBC_CBS VARCHAR(40), ' +
    'P_CBS VARCHAR(40), V_CBS VARCHAR(40), ' +
    'PREDALIQ_CBS VARCHAR(40), PALIQEFET_CBS VARCHAR(40), ' +
    'PDIF_CBS VARCHAR(40), VDIF_CBS VARCHAR(40), ' +
    'GRUPO_IBS_UF INTEGER NOT NULL, CST_IBS_UF VARCHAR(3), ' +
    'CCLASS_TRIB_IBS_UF VARCHAR(10), VBC_IBS_UF VARCHAR(40), ' +
    'P_IBS_UF VARCHAR(40), V_IBS_UF VARCHAR(40), ' +
    'PREDALIQ_IBS_UF VARCHAR(40), PALIQEFET_IBS_UF VARCHAR(40), ' +
    'PDIF_IBS_UF VARCHAR(40), VDIF_IBS_UF VARCHAR(40), ' +
    'GRUPO_IBS_MUN INTEGER NOT NULL, CST_IBS_MUN VARCHAR(3), ' +
    'CCLASS_TRIB_IBS_MUN VARCHAR(10), VBC_IBS_MUN VARCHAR(40), ' +
    'P_IBS_MUN VARCHAR(40), V_IBS_MUN VARCHAR(40), ' +
    'PREDALIQ_IBS_MUN VARCHAR(40), PALIQEFET_IBS_MUN VARCHAR(40), ' +
    'PDIF_IBS_MUN VARCHAR(40), VDIF_IBS_MUN VARCHAR(40), ' +
    'GRUPO_IS INTEGER NOT NULL, CST_IS VARCHAR(3), ' +
    'CCLASS_TRIB_IS VARCHAR(10), VBC_IS VARCHAR(40), ' +
    'ALIQ_IS_ADVALOREM VARCHAR(40), ADREM_IS VARCHAR(40), ' +
    'QTRIB_IS VARCHAR(40), UTRIB_IS VARCHAR(6), V_IS VARCHAR(40), ' +
    'PRIMARY KEY (DOCUMENTO_REF, ITEM_SEQ), ' +
    'CHECK (DOCUMENTO_REF <> ''ERRO'') )');
end;

function NovaConexaoTeste: TFDConnection;
begin
  Result := TFDConnection.Create(nil);
  try
    Result.LoginPrompt := False;
    Result.Params.DriverID := 'SQLite';
    Result.Params.Database := ':memory:';
    Result.Connected := True;
    CriarTabelaTeste(Result);
  except
    Result.Free;
    raise;
  end;
end;

function Grupo(
  const ACST, ACClassTrib, ABase, AAliquota, AValor: string):
  TRFTRIBCalculoTributo;
begin
  Result := Default(TRFTRIBCalculoTributo);
  Result.GrupoPresente := True;
  Result.CST := ACST;
  Result.CClassTrib := ACClassTrib;
  Result.BaseCalculo := Decimal(ABase);
  Result.AliquotaPercentual := Decimal(AAliquota);
  Result.Valor := Decimal(AValor);
end;

function Classificacao(
  const ACodigo, ACST: string;
  const APermiteReducao: Boolean): TRFTRIBClassificacao;
begin
  Result := Default(TRFTRIBClassificacao);
  Result.Codigo := ACodigo;
  Result.CST := ACST;
  Result.TipoAliquota := 'PADRAO';
  Result.PermiteIBSCBS := True;
  Result.PermiteReducao := APermiteReducao;
end;

function Item(
  const ABase, ACBS, AIBSUF: string;
  const AComMun: Boolean): TRFTRIBRegimeRegularResultado;
begin
  Result := Default(TRFTRIBRegimeRegularResultado);
  Result.BaseCalculo := Decimal(ABase);
  Result.CBS := Grupo('000', '000001', ABase, '0.90', ACBS);
  Result.IBSUF := Grupo('000', '000001', ABase, '0.10', AIBSUF);
  if AComMun then
    Result.IBSMun := Grupo('000', '000001', ABase, '0', '0');
end;

function ISResultado(const AAtivo: Boolean): TRFTRIBISResultado;
begin
  Result := Default(TRFTRIBISResultado);
  Result.TemIS := AAtivo;
  if AAtivo then
  begin
    Result.CSTIS := '012';
    Result.CClassTribIS := '012001';
    Result.VBCIS := Decimal('12.34');
    Result.PIS := Decimal('3.25');
    Result.AdRemIS := Decimal('0');
    Result.QTrib := Decimal('0');
    Result.VIS := Decimal('0.40');
  end;
end;

function SaidaComIS: TRFTRIBSaida;
var
  LItens: TRFTRIBItensSaida;
  LIS: TRFTRIBResultadosIS;
begin
  SetLength(LItens, 2);
  LItens[0] := Item('100.25', '0.90', '0.10', False);
  LItens[1] := Item('50.00', '0.45', '0.05', True);
  SetLength(LIS, 2);
  LIS[0] := ISResultado(True);
  LIS[1] := ISResultado(False);
  Result := TRFTRIBSaidaBuilder.ConstruirComIS(LItens, LIS);
end;

function SaidaUmItem(const ABase: string): TRFTRIBSaida;
var
  LItens: TRFTRIBItensSaida;
begin
  SetLength(LItens, 1);
  LItens[0] := Item(ABase, '0.09', '0.01', False);
  Result := TRFTRIBSaidaBuilder.Construir(LItens);
end;

function SaidaComReducao: TRFTRIBSaida;
var
  LEntrada: TRFTRIBRegimeRegularInsumo;
  LItens: TRFTRIBItensSaida;
begin
  LEntrada := Default(TRFTRIBRegimeRegularInsumo);
  LEntrada.Componentes.vProd := Decimal('200');
  LEntrada.Ano := 2027;
  LEntrada.Natureza := rnBem;
  LEntrada.TipoDocumento := RFTRIB_TP_DOC_NFE;
  LEntrada.ClassificacaoCBS := Classificacao('011001', '011', True);
  LEntrada.ClassificacaoIBSUF := Classificacao('011001', '011', True);
  LEntrada.ClassificacaoIBSMun := Classificacao('011001', '011', True);
  LEntrada.TemAliquotaCBS := True;
  LEntrada.AliquotaCBS := Decimal('8.40');
  LEntrada.TemAliquotaIBSUF := True;
  LEntrada.AliquotaIBSUF := Decimal('0.05');
  LEntrada.TemAliquotaIBSMun := True;
  LEntrada.AliquotaIBSMun := Decimal('0.05');
  LEntrada.TemReducaoCBS := True;
  LEntrada.ReducaoCBS := Decimal('60');
  LEntrada.TemReducaoIBSUF := True;
  LEntrada.ReducaoIBSUF := Decimal('60');
  LEntrada.TemReducaoIBSMun := True;
  LEntrada.ReducaoIBSMun := Decimal('60');
  SetLength(LItens, 1);
  LItens[0] := TRFTRIBRegimeRegular.CalcularItem(LEntrada);
  Result := TRFTRIBSaidaBuilder.Construir(LItens);
end;

function SaidaComDiferimento: TRFTRIBSaida;
var
  LBase: TRFTRIBSaida;
  LItens: TRFTRIBItensSaida;
begin
  LBase := SaidaComReducao;
  LItens := LBase.Itens;
  LItens[0].CBS.TemDiferimento := True;
  LItens[0].CBS.PercentualDiferimento := Decimal('100');
  LItens[0].CBS.ValorDiferido := Decimal('6.72');
  LItens[0].CBS.Valor := Decimal('0');
  LItens[0].IBSUF.TemDiferimento := True;
  LItens[0].IBSUF.PercentualDiferimento := Decimal('100');
  LItens[0].IBSUF.ValorDiferido := Decimal('0.04');
  LItens[0].IBSUF.Valor := Decimal('0');
  LItens[0].IBSMun.TemDiferimento := True;
  LItens[0].IBSMun.PercentualDiferimento := Decimal('100');
  LItens[0].IBSMun.ValorDiferido := Decimal('0.04');
  LItens[0].IBSMun.Valor := Decimal('0');
  Result := TRFTRIBSaidaBuilder.Construir(LItens);
end;

function Contagem(
  AConnection: TFDConnection;
  const ADocumentoRef: string): Integer;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT COUNT(*) AS TOTAL FROM RFTRIB_NFE_ITEM ' +
      'WHERE DOCUMENTO_REF = :DOCUMENTO_REF';
    LQuery.ParamByName('DOCUMENTO_REF').AsString := ADocumentoRef;
    LQuery.Open;
    Result := LQuery.FieldByName('TOTAL').AsInteger;
  finally
    LQuery.Free;
  end;
end;

procedure TestarGravacaoDeGruposEValores(AConnection: TFDConnection);
var
  LSaida: TRFTRIBSaida;
  LQuery: TFDQuery;
begin
  LSaida := SaidaComIS;
  TRFTRIBPersistenciaNFe.SubstituirDocumento(
    AConnection, 'NF-001', [1, 2], LSaida);
  AssertTrue(Contagem(AConnection, 'NF-001') = 2,
    'a persistencia deve gravar uma linha por item');

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT * FROM RFTRIB_NFE_ITEM ' +
      'WHERE DOCUMENTO_REF = :DOCUMENTO_REF AND ITEM_SEQ = :ITEM_SEQ';
    LQuery.ParamByName('DOCUMENTO_REF').AsString := 'NF-001';
    LQuery.ParamByName('ITEM_SEQ').AsInteger := 1;
    LQuery.Open;
    AssertTrue(not LQuery.Eof, 'o primeiro item deve ser encontrado');
    AssertText('100.25', LQuery.FieldByName('BASE_CALCULO').AsString,
      'base persistida sem conversao binaria');
    AssertTrue(LQuery.FieldByName('GRUPO_CBS').AsInteger = 1,
      'CBS presente');
    AssertText('0.9', LQuery.FieldByName('P_CBS').AsString,
      'aliquota CBS');
    AssertTrue(LQuery.FieldByName('GRUPO_IS').AsInteger = 1,
      'IS presente');
    AssertText('0.4', LQuery.FieldByName('V_IS').AsString,
      'valor IS');
    AssertTrue(LQuery.FieldByName('GRUPO_IBS_MUN').AsInteger = 0,
      'IBS-Mun ausente no primeiro item');
    AssertTrue(LQuery.FieldByName('V_IBS_MUN').IsNull,
      'dados de IBS-Mun ausente devem ser gravados como NULL');
    AssertTrue(LQuery.FieldByName('PREDALIQ_CBS').IsNull,
      'reducao ausente deve ser gravada como NULL');
    AssertTrue(LQuery.FieldByName('PDIF_CBS').IsNull and
      LQuery.FieldByName('VDIF_CBS').IsNull,
      'diferimento ausente deve ser gravado como NULL');
  finally
    LQuery.Free;
  end;

  TRFTRIBPersistenciaNFe.SubstituirDocumento(
    AConnection, 'NF-002', [4], SaidaUmItem('30.00'));
  AssertTrue(Contagem(AConnection, 'NF-002') = 1,
    'documentos distintos devem permanecer isolados');
end;

procedure TestarPersistenciaReducao(AConnection: TFDConnection);
var
  LQuery: TFDQuery;
begin
  TRFTRIBPersistenciaNFe.SubstituirDocumento(
    AConnection, 'NF-RED', [13], SaidaComReducao);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT PREDALIQ_CBS, PALIQEFET_CBS, ' +
      'PREDALIQ_IBS_UF, PALIQEFET_IBS_UF, ' +
      'PREDALIQ_IBS_MUN, PALIQEFET_IBS_MUN ' +
      'FROM RFTRIB_NFE_ITEM ' +
      'WHERE DOCUMENTO_REF = :DOCUMENTO_REF AND ITEM_SEQ = :ITEM_SEQ';
    LQuery.ParamByName('DOCUMENTO_REF').AsString := 'NF-RED';
    LQuery.ParamByName('ITEM_SEQ').AsInteger := 13;
    LQuery.Open;
    AssertTrue(not LQuery.Eof, 'item reduzido deve ser persistido');
    AssertText('60', LQuery.FieldByName('PREDALIQ_CBS').AsString,
      'pRedAliq CBS');
    AssertText('3.36', LQuery.FieldByName('PALIQEFET_CBS').AsString,
      'pAliqEfet CBS');
    AssertText('60', LQuery.FieldByName('PREDALIQ_IBS_UF').AsString,
      'pRedAliq IBS-UF');
    AssertText('0.02', LQuery.FieldByName('PALIQEFET_IBS_UF').AsString,
      'pAliqEfet IBS-UF');
    AssertText('60', LQuery.FieldByName('PREDALIQ_IBS_MUN').AsString,
      'pRedAliq IBS-Mun');
    AssertText('0.02', LQuery.FieldByName('PALIQEFET_IBS_MUN').AsString,
      'pAliqEfet IBS-Mun');
  finally
    LQuery.Free;
  end;
end;

procedure TestarPersistenciaDiferimento(AConnection: TFDConnection);
var
  LQuery: TFDQuery;
begin
  TRFTRIBPersistenciaNFe.SubstituirDocumento(
    AConnection, 'NF-DIF', [13], SaidaComDiferimento);
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT PDIF_CBS, VDIF_CBS, PDIF_IBS_UF, VDIF_IBS_UF, ' +
      'PDIF_IBS_MUN, VDIF_IBS_MUN ' +
      'FROM RFTRIB_NFE_ITEM ' +
      'WHERE DOCUMENTO_REF = :DOCUMENTO_REF AND ITEM_SEQ = :ITEM_SEQ';
    LQuery.ParamByName('DOCUMENTO_REF').AsString := 'NF-DIF';
    LQuery.ParamByName('ITEM_SEQ').AsInteger := 13;
    LQuery.Open;
    AssertTrue(not LQuery.Eof, 'item diferido deve ser persistido');
    AssertText('100', LQuery.FieldByName('PDIF_CBS').AsString, 'pDif CBS');
    AssertText('6.72', LQuery.FieldByName('VDIF_CBS').AsString, 'vDif CBS');
    AssertText('100', LQuery.FieldByName('PDIF_IBS_UF').AsString,
      'pDif IBS-UF');
    AssertText('0.04', LQuery.FieldByName('VDIF_IBS_UF').AsString,
      'vDif IBS-UF');
    AssertText('100', LQuery.FieldByName('PDIF_IBS_MUN').AsString,
      'pDif IBS-Mun');
    AssertText('0.04', LQuery.FieldByName('VDIF_IBS_MUN').AsString,
      'vDif IBS-Mun');
  finally
    LQuery.Free;
  end;
end;

procedure TestarSubstituicaoETransacaoExterna(
  AConnection: TFDConnection);
var
  LQuery: TFDQuery;
  LSaida: TRFTRIBSaida;
begin
  TRFTRIBPersistenciaNFe.SubstituirDocumento(
    AConnection, 'NF-001', [9], SaidaUmItem('17.25'));
  AssertTrue(Contagem(AConnection, 'NF-001') = 1,
    'substituir documento deve remover linhas antigas');
  AssertTrue(Contagem(AConnection, 'NF-002') = 1,
    'substituir documento nao deve afetar outras notas');

  AConnection.StartTransaction;
  try
    LSaida := SaidaUmItem('99.99');
    TRFTRIBPersistenciaNFe.SubstituirDocumento(
      AConnection, 'NF-001', [10], LSaida);
    AssertTrue(Contagem(AConnection, 'NF-001') = 1,
      'a substituicao deve ocorrer na transacao externa');
    AConnection.Rollback;
  except
    if AConnection.InTransaction then
      AConnection.Rollback;
    raise;
  end;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT ITEM_SEQ, BASE_CALCULO FROM RFTRIB_NFE_ITEM ' +
      'WHERE DOCUMENTO_REF = :DOCUMENTO_REF';
    LQuery.ParamByName('DOCUMENTO_REF').AsString := 'NF-001';
    LQuery.Open;
    AssertTrue(LQuery.FieldByName('ITEM_SEQ').AsInteger = 9,
      'rollback externo deve preservar a sequencia anterior');
    AssertText('17.25', LQuery.FieldByName('BASE_CALCULO').AsString,
      'rollback externo deve restaurar a base anterior');
  finally
    LQuery.Free;
  end;
end;

procedure TestarValidacaoAntesDeApagar(AConnection: TFDConnection);
var
  LRejeitado: Boolean;
  LSaida: TRFTRIBSaida;
  LQuery: TFDQuery;
begin
  LSaida := SaidaComIS;
  LRejeitado := False;
  try
    TRFTRIBPersistenciaNFe.SubstituirDocumento(
      AConnection, 'NF-001', [1], LSaida);
  except
    on E: ERFTRIBPersistenciaEntradaInvalida do
      LRejeitado := Pos('quantidade de sequencias', E.Message) > 0;
  end;
  AssertTrue(LRejeitado, 'quantidade inconsistente deve falhar antes do DELETE');
  AssertTrue(Contagem(AConnection, 'NF-001') = 1,
    'falha de validacao deve preservar os itens existentes');

  LRejeitado := False;
  try
    TRFTRIBPersistenciaNFe.SubstituirDocumento(
      AConnection, 'ERRO', [1], SaidaUmItem('10'));
  except
    on E: Exception do
      LRejeitado := True;
  end;
  AssertTrue(LRejeitado, 'erro de banco deve ser propagado');
  AssertTrue(Contagem(AConnection, 'ERRO') = 0,
    'erro de insercao deve reverter a transacao criada pela persistencia');

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LQuery.SQL.Text :=
      'SELECT COUNT(*) AS TOTAL FROM RFTRIB_NFE_ITEM ' +
      'WHERE DOCUMENTO_REF = :DOCUMENTO_REF';
    LQuery.ParamByName('DOCUMENTO_REF').AsString := 'NF-001';
    LQuery.Open;
    AssertTrue(LQuery.FieldByName('TOTAL').AsInteger = 1,
      'falha de outro documento nao pode alterar dados existentes');
  finally
    LQuery.Free;
  end;
end;

var
  LConnection: TFDConnection;
begin
  try
    LConnection := NovaConexaoTeste;
    try
      TestarGravacaoDeGruposEValores(LConnection);
      TestarPersistenciaReducao(LConnection);
      TestarPersistenciaDiferimento(LConnection);
      TestarSubstituicaoETransacaoExterna(LConnection);
      TestarValidacaoAntesDeApagar(LConnection);
    finally
      LConnection.Free;
    end;
    Writeln('PASS: persistencia transacional CBS/IBS/IS por item.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
