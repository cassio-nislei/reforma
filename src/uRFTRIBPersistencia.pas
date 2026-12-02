unit uRFTRIBPersistencia;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  uRFTRIBSaida;

type
  ERFTRIBPersistencia = class(Exception);
  ERFTRIBPersistenciaEntradaInvalida = class(ERFTRIBPersistencia);

  TRFTRIBPersistenciaNFe = class
  public
    { Se ja houver transacao, a excecao deve ser seguida de rollback pelo chamador. }
    class procedure SubstituirDocumento(
      AConnection: TFDConnection;
      const ADocumentoRef: string;
      const ASequenciasItens: array of Integer;
      const ASaida: TRFTRIBSaida); static;
  end;

implementation

uses
  Data.DB,
  FireDAC.Stan.Param,
  uRFTRIBDecimal,
  uRFTRIBIS,
  uRFTRIBRegimeRegular;

class procedure TRFTRIBPersistenciaNFe.SubstituirDocumento(
  AConnection: TFDConnection;
  const ADocumentoRef: string;
  const ASequenciasItens: array of Integer;
  const ASaida: TRFTRIBSaida);
var
  LDocumentoRef: string;
  LSaida: TRFTRIBSaida;
  LQuery: TFDQuery;
  LItem: TRFTRIBRegimeRegularResultado;
  LIS: TRFTRIBISResultado;
  I, J: Integer;
  LIniciouTransacao: Boolean;

  procedure DefinirDecimal(const ANome: string;
    const AValor: TRFTRIBDecimal);
  begin
    LQuery.ParamByName(ANome).DataType := ftString;
    LQuery.ParamByName(ANome).AsString :=
      TRFTRIBDecimalUtil.Texto(AValor);
  end;

  procedure LimparParametro(const ANome: string);
  begin
    LQuery.ParamByName(ANome).DataType := ftString;
    LQuery.ParamByName(ANome).Clear;
  end;

  procedure DefinirTextoOpcional(const ANome, AValor: string);
  begin
    LQuery.ParamByName(ANome).DataType := ftString;
    if Trim(AValor) = '' then
      LQuery.ParamByName(ANome).Clear
    else
      LQuery.ParamByName(ANome).AsString := AValor;
  end;

  procedure DefinirGrupo(const APrefixo: string;
    const ACalculo: TRFTRIBCalculoTributo);
  begin
    LQuery.ParamByName('GRUPO_' + APrefixo).AsInteger :=
      Ord(ACalculo.GrupoPresente);
    if ACalculo.GrupoPresente then
    begin
      DefinirTextoOpcional('CST_' + APrefixo, ACalculo.CST);
      DefinirTextoOpcional(
        'CCLASS_TRIB_' + APrefixo, ACalculo.CClassTrib);
      DefinirDecimal('VBC_' + APrefixo, ACalculo.BaseCalculo);
      DefinirDecimal('P_' + APrefixo, ACalculo.AliquotaPercentual);
      if ACalculo.TemReducao then
      begin
        DefinirDecimal('PREDALIQ_' + APrefixo,
          ACalculo.PercentualReducao);
        DefinirDecimal('PALIQEFET_' + APrefixo,
          ACalculo.AliquotaEfetiva);
      end
      else
      begin
        LimparParametro('PREDALIQ_' + APrefixo);
        LimparParametro('PALIQEFET_' + APrefixo);
      end;
      if ACalculo.TemDiferimento then
      begin
        DefinirDecimal('PDIF_' + APrefixo,
          ACalculo.PercentualDiferimento);
        DefinirDecimal('VDIF_' + APrefixo,
          ACalculo.ValorDiferido);
      end
      else
      begin
        LimparParametro('PDIF_' + APrefixo);
        LimparParametro('VDIF_' + APrefixo);
      end;
      DefinirDecimal('V_' + APrefixo, ACalculo.Valor);
    end
    else
    begin
      LimparParametro('CST_' + APrefixo);
      LimparParametro('CCLASS_TRIB_' + APrefixo);
      LimparParametro('VBC_' + APrefixo);
      LimparParametro('P_' + APrefixo);
      LimparParametro('PREDALIQ_' + APrefixo);
      LimparParametro('PALIQEFET_' + APrefixo);
      LimparParametro('PDIF_' + APrefixo);
      LimparParametro('VDIF_' + APrefixo);
      LimparParametro('V_' + APrefixo);
    end;
  end;

  procedure DefinirIS(const AResultado: TRFTRIBISResultado);
  begin
    LQuery.ParamByName('GRUPO_IS').AsInteger := Ord(AResultado.TemIS);
    if not AResultado.TemIS then
    begin
      LimparParametro('CST_IS');
      LimparParametro('CCLASS_TRIB_IS');
      LimparParametro('VBC_IS');
      LimparParametro('ALIQ_IS_ADVALOREM');
      LimparParametro('ADREM_IS');
      LimparParametro('QTRIB_IS');
      LimparParametro('UTRIB_IS');
      LimparParametro('V_IS');
      Exit;
    end;

    DefinirTextoOpcional('CST_IS', AResultado.CSTIS);
    DefinirTextoOpcional('CCLASS_TRIB_IS', AResultado.CClassTribIS);
    DefinirDecimal('VBC_IS', AResultado.VBCIS);
    DefinirDecimal('ALIQ_IS_ADVALOREM', AResultado.PIS);
    DefinirDecimal('ADREM_IS', AResultado.AdRemIS);
    DefinirDecimal('QTRIB_IS', AResultado.QTrib);
    DefinirTextoOpcional('UTRIB_IS', AResultado.UTrib);
    DefinirDecimal('V_IS', AResultado.VIS);
  end;

begin
  if not Assigned(AConnection) then
    raise ERFTRIBPersistencia.Create(
      'A conexao FireDAC de persistencia nao esta disponivel.');
  if not AConnection.Connected then
    raise ERFTRIBPersistencia.Create(
      'A conexao FireDAC de persistencia nao esta disponivel.');

  LDocumentoRef := Trim(ADocumentoRef);
  if LDocumentoRef = '' then
    raise ERFTRIBPersistenciaEntradaInvalida.Create(
      'A referencia do documento nao pode ficar vazia.');
  if Length(LDocumentoRef) > 64 then
    raise ERFTRIBPersistenciaEntradaInvalida.Create(
      'A referencia do documento excede 64 caracteres.');

  LSaida := TRFTRIBSaidaBuilder.ConstruirComIS(
    ASaida.Itens, ASaida.ItensIS);
  if Length(ASequenciasItens) <> Length(LSaida.Itens) then
    raise ERFTRIBPersistenciaEntradaInvalida.Create(
      'A quantidade de sequencias deve corresponder a quantidade de itens.');
  for I := Low(ASequenciasItens) to High(ASequenciasItens) do
    for J := I + 1 to High(ASequenciasItens) do
      if ASequenciasItens[I] = ASequenciasItens[J] then
        raise ERFTRIBPersistenciaEntradaInvalida.CreateFmt(
          'A sequencia de item %d esta duplicada.', [ASequenciasItens[I]]);

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := AConnection;
    LIniciouTransacao := not AConnection.InTransaction;
    if LIniciouTransacao then
      AConnection.StartTransaction;
    try
      LQuery.SQL.Text :=
        'DELETE FROM RFTRIB_NFE_ITEM ' +
        'WHERE DOCUMENTO_REF = :DOCUMENTO_REF';
      LQuery.ParamByName('DOCUMENTO_REF').AsString := LDocumentoRef;
      LQuery.ExecSQL;

      LQuery.SQL.Text :=
        'INSERT INTO RFTRIB_NFE_ITEM (' +
        'DOCUMENTO_REF, ITEM_SEQ, BASE_CALCULO, ' +
        'GRUPO_CBS, CST_CBS, CCLASS_TRIB_CBS, VBC_CBS, P_CBS, V_CBS, ' +
        'PREDALIQ_CBS, PALIQEFET_CBS, PDIF_CBS, VDIF_CBS, ' +
        'GRUPO_IBS_UF, CST_IBS_UF, CCLASS_TRIB_IBS_UF, ' +
        'VBC_IBS_UF, P_IBS_UF, V_IBS_UF, ' +
        'PREDALIQ_IBS_UF, PALIQEFET_IBS_UF, PDIF_IBS_UF, VDIF_IBS_UF, ' +
        'GRUPO_IBS_MUN, CST_IBS_MUN, CCLASS_TRIB_IBS_MUN, ' +
        'VBC_IBS_MUN, P_IBS_MUN, V_IBS_MUN, ' +
        'PREDALIQ_IBS_MUN, PALIQEFET_IBS_MUN, PDIF_IBS_MUN, VDIF_IBS_MUN, ' +
        'GRUPO_IS, CST_IS, CCLASS_TRIB_IS, VBC_IS, ' +
        'ALIQ_IS_ADVALOREM, ADREM_IS, QTRIB_IS, UTRIB_IS, V_IS) ' +
        'VALUES (' +
        ':DOCUMENTO_REF, :ITEM_SEQ, :BASE_CALCULO, ' +
        ':GRUPO_CBS, :CST_CBS, :CCLASS_TRIB_CBS, :VBC_CBS, :P_CBS, :V_CBS, ' +
        ':PREDALIQ_CBS, :PALIQEFET_CBS, :PDIF_CBS, :VDIF_CBS, ' +
        ':GRUPO_IBS_UF, :CST_IBS_UF, :CCLASS_TRIB_IBS_UF, ' +
        ':VBC_IBS_UF, :P_IBS_UF, :V_IBS_UF, ' +
        ':PREDALIQ_IBS_UF, :PALIQEFET_IBS_UF, :PDIF_IBS_UF, :VDIF_IBS_UF, ' +
        ':GRUPO_IBS_MUN, :CST_IBS_MUN, :CCLASS_TRIB_IBS_MUN, ' +
        ':VBC_IBS_MUN, :P_IBS_MUN, :V_IBS_MUN, ' +
        ':PREDALIQ_IBS_MUN, :PALIQEFET_IBS_MUN, :PDIF_IBS_MUN, :VDIF_IBS_MUN, ' +
        ':GRUPO_IS, :CST_IS, :CCLASS_TRIB_IS, :VBC_IS, ' +
        ':ALIQ_IS_ADVALOREM, :ADREM_IS, :QTRIB_IS, :UTRIB_IS, :V_IS)';

      for I := Low(LSaida.Itens) to High(LSaida.Itens) do
      begin
        LItem := LSaida.Itens[I];
        LQuery.ParamByName('DOCUMENTO_REF').AsString := LDocumentoRef;
        LQuery.ParamByName('ITEM_SEQ').AsInteger := ASequenciasItens[I];
        DefinirDecimal('BASE_CALCULO', LItem.BaseCalculo);
        DefinirGrupo('CBS', LItem.CBS);
        DefinirGrupo('IBS_UF', LItem.IBSUF);
        DefinirGrupo('IBS_MUN', LItem.IBSMun);

        if Length(LSaida.ItensIS) > 0 then
          LIS := LSaida.ItensIS[I]
        else
          LIS := Default(TRFTRIBISResultado);
        DefinirIS(LIS);
        LQuery.ExecSQL;
      end;

      if LIniciouTransacao then
        AConnection.Commit;
    except
      if LIniciouTransacao and AConnection.InTransaction then
        AConnection.Rollback;
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

end.
