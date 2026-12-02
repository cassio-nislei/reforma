program TesteRFTRIBParidadeItens;

{ Comparador de paridade por item/total/grupos para os cenarios congelados
  de rftrib/tests/fixtures.

  Entrada : rftrib/tests/fixtures/inputs/backend_varios_itens_2027.json
            (raiz-objeto com "itens")
  Oraculo : rftrib/tests/fixtures/outputs/backend_varios_itens_2027.json
            (raiz-objeto com "objetos" e "total")

  O motor exercitado e uRFTRIBRegimeRegular.CalcularItem. O comparador monta a
  entrada do motor com o que o fixture de entrada carrega (base, CST,
  cClassTrib e aliquotas nominais) e com os parametros de vigencia que o
  fixture de entrada nao carrega (percentual de reducao publicado em gRed e
  valor do IS publicado no grupo IS). Esses parametros sao ENTRADA do motor,
  nunca resultado comparado.

  Saida: 0 somente quando houve pelo menos um item comparado e nenhuma
  divergencia. Divergencia ou zero itens comparados produzem codigo != 0.

  Itens nao comparaveis nao sao ignorados em silencio: cada um e listado com
  o motivo, porque a regra aplicavel depende de dado que o fixture nao
  transporta (aliquota de vigencia, grupo de tributacao regular). }

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.JSON,
  System.Generics.Collections,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBBaseCalculo in '..\src\uRFTRIBBaseCalculo.pas',
  uRFTRIBClassificacao in '..\src\uRFTRIBClassificacao.pas',
  uRFTRIBRegimeRegular in '..\src\uRFTRIBRegimeRegular.pas';

const
  ENTRADA_PADRAO = 'fixtures\inputs\backend_varios_itens_2027.json';
  SAIDA_PADRAO = 'fixtures\outputs\backend_varios_itens_2027.json';
  ANO_CENARIO = 2027;

type
  TDivergencia = record
    Item: Integer;
    Campo: string;
    Esperado: string;
    Obtido: string;
  end;
  TDivergencias = array of TDivergencia;

var
  LDivergencias: TDivergencias;
  LQuantidadeDivergencias: Integer;
  LExclusoes: TStringList;
  LQuantidadeExclusoes: Integer;
  LQuantidadeComparados: Integer;

procedure RegistrarDivergencia(AItem: Integer;
  const ACampo, AEsperado, AObtido: string);
begin
  SetLength(LDivergencias, Length(LDivergencias) + 1);
  LDivergencias[High(LDivergencias)].Item := AItem;
  LDivergencias[High(LDivergencias)].Campo := ACampo;
  LDivergencias[High(LDivergencias)].Esperado := AEsperado;
  LDivergencias[High(LDivergencias)].Obtido := AObtido;
  Inc(LQuantidadeDivergencias);
end;

procedure RegistrarExclusao(AItem: Integer; const AMotivo: string);
begin
  LExclusoes.Add(Format('item %d: %s', [AItem, AMotivo]));
  Inc(LQuantidadeExclusoes);
end;

function ObjetoJSON(const AObjeto: TJSONObject;
  const ANome: string): TJSONObject;
var
  LValor: TJSONValue;
begin
  LValor := AObjeto.GetValue(ANome);
  if Assigned(LValor) and (LValor is TJSONObject) then
    Result := LValor as TJSONObject
  else
    Result := nil;
end;

function TextoJSON(const AObjeto: TJSONObject; const ANome: string): string;
var
  LValor: TJSONValue;
begin
  LValor := AObjeto.GetValue(ANome);
  if Assigned(LValor) and not (LValor is TJSONNull) then
    Result := LValor.Value
  else
    Result := '';
end;

function DecimalJSON(const AObjeto: TJSONObject;
  const ANome: string): TRFTRIBDecimal;
var
  LTexto: string;
begin
  LTexto := TextoJSON(AObjeto, ANome);
  if LTexto = '' then
    Result := TRFTRIBDecimalUtil.Zero
  else
    Result := TRFTRIBDecimalUtil.DeTextoExato(LTexto);
end;

function TextoDecimal(const AValor: TRFTRIBDecimal): string;
begin
  Result := TRFTRIBDecimalUtil.Texto(AValor);
end;

procedure CompararDecimal(AItem: Integer; const ACampo: string;
  const AEsperado, AObtido: TRFTRIBDecimal);
begin
  if not TRFTRIBDecimalUtil.Igual(AEsperado, AObtido) then
    RegistrarDivergencia(AItem, ACampo, TextoDecimal(AEsperado),
      TextoDecimal(AObtido));
end;

procedure CompararTexto(AItem: Integer; const ACampo, AEsperado,
  AObtido: string);
begin
  if AEsperado <> AObtido then
    RegistrarDivergencia(AItem, ACampo, AEsperado, AObtido);
end;

function Classificacao(const ACodigo, ACST: string;
  APermiteReducao: Boolean): TRFTRIBClassificacao;
begin
  Result := Default(TRFTRIBClassificacao);
  Result.Codigo := ACodigo;
  Result.CST := ACST;
  Result.TipoAliquota := 'PADRAO';
  Result.PermiteIBSCBS := True;
  Result.PermiteReducao := APermiteReducao;
end;

{ Aliquota efetiva esperada: nominal reduzida pelo percentual publicado em
  gRed. Usa a mesma aritmetica do motor (multiplicacao exata e divisao
  DECIMAL128), para que o pre-teste descarte apenas o que o fixture nao
  consegue reproduzir. }
function AliquotaEfetivaEsperada(const ANominal, AReducao: TRFTRIBDecimal):
  TRFTRIBDecimal;
begin
  if AReducao.IsZero then
    Exit(ANominal);
  Result := TRFTRIBDecimalUtil.DividirDecimal128(
    TRFTRIBDecimalUtil.MultiplicarExato(ANominal,
      TRFTRIBDecimalUtil.SubtrairExato(TRFTRIBDecimalUtil.DeInteiro(100),
        AReducao)),
    TRFTRIBDecimalUtil.DeInteiro(100));
end;

{ Percentual de reducao publicado no grupo do oraculo (gRed). }
function ReducaoPublicada(const AGrupo: TJSONObject): TRFTRIBDecimal;
var
  LRed: TJSONObject;
begin
  LRed := ObjetoJSON(AGrupo, 'gRed');
  if LRed = nil then
    Result := TRFTRIBDecimalUtil.Zero
  else
    Result := DecimalJSON(LRed, 'pRedAliq');
end;

{ Aliquota efetiva publicada: quando existe gRed, a efetiva vem de
  gRed.pAliqEfet; sem gRed a efetiva e a propria nominal do grupo. }
function AliquotaEfetivaPublicada(const AGrupo: TJSONObject;
  const ANominal: string): TRFTRIBDecimal;
var
  LRed: TJSONObject;
begin
  LRed := ObjetoJSON(AGrupo, 'gRed');
  if LRed = nil then
    Result := DecimalJSON(AGrupo, ANominal)
  else
    Result := DecimalJSON(LRed, 'pAliqEfet');
end;

var
  LEntrada: TJSONObject;
  LSaida: TJSONObject;
  LItens: TJSONArray;
  LObjetos: TJSONArray;
  LObjetosPorNumero: TDictionary<Integer, TJSONObject>;
  LEntradaItens: TJSONArray;
  LItem: TJSONObject;
  LObjeto: TJSONObject;
  LTribCalc: TJSONObject;
  LIBSCBS: TJSONObject;
  LGIBSCBS: TJSONObject;
  LGRed: TJSONObject;
  LAliquotas: TJSONObject;
  LGrupo: TJSONObject;
  LIS: TJSONObject;
  LInsumo: TRFTRIBRegimeRegularInsumo;
  LResultado: TRFTRIBRegimeRegularResultado;
  LNominalCBS, LNominalIBSUF, LNominalIBSMun: TRFTRIBDecimal;
  LRedCBS, LRedIBSUF, LRedIBSMun: TRFTRIBDecimal;
  LValorIS: TRFTRIBDecimal;
  LTotalBaseMotor, LTotalBaseOraculo: TRFTRIBDecimal;
  LTotalCBSMotor, LTotalCBSOraculo: TRFTRIBDecimal;
  LTotalIBSUFMotor, LTotalIBSUFOraculo: TRFTRIBDecimal;
  LTotalIBSMunMotor, LTotalIBSMunOraculo: TRFTRIBDecimal;
  LTotalIBSMotor, LTotalIBSOraculo: TRFTRIBDecimal;
  LNumero, I, J: Integer;
  LMotivo: string;
  LCaminhoEntrada, LCaminhoSaida: string;
  LTotalDocumento: TJSONObject;
  LTotalIBSCBSTot: TJSONObject;
begin
  LDivergencias := nil;
  LQuantidadeDivergencias := 0;
  LQuantidadeExclusoes := 0;
  LQuantidadeComparados := 0;
  LExclusoes := TStringList.Create;
  LObjetosPorNumero := TDictionary<Integer, TJSONObject>.Create;
  try
    if ParamCount = 2 then
    begin
      LCaminhoEntrada := ParamStr(1);
      LCaminhoSaida := ParamStr(2);
    end
    else
    begin
      LCaminhoEntrada := ENTRADA_PADRAO;
      LCaminhoSaida := SAIDA_PADRAO;
    end;

    LEntrada := TJSONObject.ParseJSONValue(
      TFile.ReadAllText(LCaminhoEntrada)) as TJSONObject;
    if not Assigned(LEntrada) then
      raise Exception.Create('Entrada invalida: a raiz deve ser um objeto JSON.');
    LSaida := TJSONObject.ParseJSONValue(
      TFile.ReadAllText(LCaminhoSaida)) as TJSONObject;
    if not Assigned(LSaida) then
      raise Exception.Create('Saida invalida: a raiz deve ser um objeto JSON.');

    try
      LEntradaItens := LEntrada.GetValue('itens') as TJSONArray;
      if not Assigned(LEntradaItens) then
        raise Exception.Create('Entrada sem o array "itens".');
      LObjetos := LSaida.GetValue('objetos') as TJSONArray;
      if not Assigned(LObjetos) then
        raise Exception.Create('Oraculo sem o array "objetos".');

      for I := 0 to LObjetos.Count - 1 do
      begin
        LObjeto := LObjetos.Items[I] as TJSONObject;
        LObjetosPorNumero.Add(StrToInt(TextoJSON(LObjeto, 'nObj')), LObjeto);
      end;

      if LEntradaItens.Count <> LObjetos.Count then
        raise Exception.CreateFmt(
          'Quantidade divergente: entrada com %d item(ns), oraculo com %d.',
          [LEntradaItens.Count, LObjetos.Count]);

      for I := 0 to LEntradaItens.Count - 1 do
      begin
        LItem := LEntradaItens.Items[I] as TJSONObject;
        LNumero := StrToInt(TextoJSON(LItem, 'numero'));

        if not LObjetosPorNumero.TryGetValue(LNumero, LObjeto) then
        begin
          RegistrarDivergencia(LNumero, 'objeto_oraculo', 'presente',
            'ausente');
          Continue;
        end;

        LTribCalc := ObjetoJSON(LObjeto, 'tribCalc');
        LIBSCBS := ObjetoJSON(LTribCalc, 'IBSCBS');
        if LIBSCBS = nil then
        begin
          RegistrarExclusao(LNumero, 'sem grupo IBSCBS no oraculo');
          Continue;
        end;
        LGIBSCBS := ObjetoJSON(LIBSCBS, 'gIBSCBS');
        if LGIBSCBS = nil then
        begin
          RegistrarExclusao(LNumero, 'sem grupo gIBSCBS no oraculo');
          Continue;
        end;

        { CST e cClassTrib precisam bater entre entrada e oraculo. }
        if TextoJSON(LIBSCBS, 'CST') <> TextoJSON(LItem, 'cst') then
        begin
          RegistrarExclusao(LNumero,
            'CST do oraculo difere do CST da entrada');
          Continue;
        end;
        if TextoJSON(LIBSCBS, 'cClassTrib') <> TextoJSON(LItem, 'cClassTrib') then
        begin
          RegistrarExclusao(LNumero,
            'cClassTrib do oraculo difere do cClassTrib da entrada');
          Continue;
        end;

        { Tributacao regular depende de aliquota de vigencia que o fixture
          de entrada nao transporta. }
        if (ObjetoJSON(LItem, 'tributacaoRegular') <> nil) or
          (ObjetoJSON(LGIBSCBS, 'gTribRegular') <> nil) then
        begin
          RegistrarExclusao(LNumero,
            'tributacao regular exige aliquota de vigencia ausente no fixture');
          Continue;
        end;

        LAliquotas := ObjetoJSON(LItem, 'aliquotasNominais');
        if LAliquotas = nil then
        begin
          RegistrarExclusao(LNumero, 'item sem aliquotasNominais');
          Continue;
        end;
        LNominalCBS := DecimalJSON(LAliquotas, 'cbs');
        LNominalIBSUF := DecimalJSON(LAliquotas, 'ibsEstadual');
        LNominalIBSMun := DecimalJSON(LAliquotas, 'ibsMunicipal');

        LGRed := ObjetoJSON(LGIBSCBS, 'gCBS');
        LRedCBS := ReducaoPublicada(LGRed);
        LGRed := ObjetoJSON(LGIBSCBS, 'gIBSUF');
        LRedIBSUF := ReducaoPublicada(LGRed);
        LGRed := ObjetoJSON(LGIBSCBS, 'gIBSMun');
        LRedIBSMun := ReducaoPublicada(LGRed);

        { Pre-teste de reprodutibilidade: a aliquota nominal e a reducao
          publicadas precisam explicar a aliquota efetiva do oraculo. Se nao
          explicam, o item depende de dado que o fixture nao transporta e
          nao e comparavel. }
        LMotivo := '';
        LGrupo := ObjetoJSON(LGIBSCBS, 'gCBS');
        if LGrupo = nil then
          LMotivo := 'oraculo sem grupo gCBS'
        else if not TRFTRIBDecimalUtil.Igual(
          DecimalJSON(LGrupo, 'pCBS'), LNominalCBS) then
          LMotivo := 'aliquota nominal de CBS do oraculo difere da nominal do fixture'
        else if not TRFTRIBDecimalUtil.Igual(
          AliquotaEfetivaEsperada(LNominalCBS, LRedCBS),
          AliquotaEfetivaPublicada(LGrupo, 'pCBS')) then
          LMotivo := 'aliquota efetiva de CBS nao reproduzivel pela reducao publicada';
        if LMotivo = '' then
        begin
          LGrupo := ObjetoJSON(LGIBSCBS, 'gIBSUF');
          if LGrupo = nil then
            LMotivo := 'oraculo sem grupo gIBSUF'
          else if not TRFTRIBDecimalUtil.Igual(
            DecimalJSON(LGrupo, 'pIBSUF'), LNominalIBSUF) then
            LMotivo := 'aliquota nominal de IBS-UF do oraculo difere da nominal do fixture'
          else if not TRFTRIBDecimalUtil.Igual(
            AliquotaEfetivaEsperada(LNominalIBSUF, LRedIBSUF),
            AliquotaEfetivaPublicada(LGrupo, 'pIBSUF')) then
            LMotivo := 'aliquota efetiva de IBS-UF nao reproduzivel pela reducao publicada';
        end;
        if LMotivo = '' then
        begin
          LGrupo := ObjetoJSON(LGIBSCBS, 'gIBSMun');
          if LGrupo = nil then
            LMotivo := 'oraculo sem grupo gIBSMun'
          else if not TRFTRIBDecimalUtil.Igual(
            DecimalJSON(LGrupo, 'pIBSMun'), LNominalIBSMun) then
            LMotivo := 'aliquota nominal de IBS-Mun do oraculo difere da nominal do fixture'
          else if not TRFTRIBDecimalUtil.Igual(
            AliquotaEfetivaEsperada(LNominalIBSMun, LRedIBSMun),
            AliquotaEfetivaPublicada(LGrupo, 'pIBSMun')) then
            LMotivo := 'aliquota efetiva de IBS-Mun nao reproduzivel pela reducao publicada';
        end;
        if LMotivo <> '' then
        begin
          RegistrarExclusao(LNumero, LMotivo);
          Continue;
        end;

        { Monta a entrada do motor. O IS entra como componente vIS porque a
          base de CBS/IBS de 2027 o incorpora (uRFTRIBBaseCalculo). }
        LIS := ObjetoJSON(LTribCalc, 'IS');
        if LIS = nil then
          LValorIS := TRFTRIBDecimalUtil.Zero
        else
          LValorIS := DecimalJSON(LIS, 'vIS');

        LInsumo := Default(TRFTRIBRegimeRegularInsumo);
        LInsumo.Componentes.vProd := DecimalJSON(LItem, 'baseCalculo');
        LInsumo.Componentes.vIS := LValorIS;
        LInsumo.Ano := ANO_CENARIO;
        LInsumo.Natureza := rnBem;
        LInsumo.TipoDocumento := RFTRIB_TP_DOC_NFE;
        LInsumo.ClassificacaoCBS := Classificacao(
          TextoJSON(LItem, 'cClassTrib'), TextoJSON(LItem, 'cst'),
          not LRedCBS.IsZero);
        LInsumo.ClassificacaoIBSUF := Classificacao(
          TextoJSON(LItem, 'cClassTrib'), TextoJSON(LItem, 'cst'),
          not LRedIBSUF.IsZero);
        LInsumo.ClassificacaoIBSMun := Classificacao(
          TextoJSON(LItem, 'cClassTrib'), TextoJSON(LItem, 'cst'),
          not LRedIBSMun.IsZero);
        LInsumo.TemAliquotaCBS := True;
        LInsumo.AliquotaCBS := LNominalCBS;
        LInsumo.TemAliquotaIBSUF := True;
        LInsumo.AliquotaIBSUF := LNominalIBSUF;
        LInsumo.TemAliquotaIBSMun := True;
        LInsumo.AliquotaIBSMun := LNominalIBSMun;
        LInsumo.TemReducaoCBS := not LRedCBS.IsZero;
        LInsumo.ReducaoCBS := LRedCBS;
        LInsumo.TemReducaoIBSUF := not LRedIBSUF.IsZero;
        LInsumo.ReducaoIBSUF := LRedIBSUF;
        LInsumo.TemReducaoIBSMun := not LRedIBSMun.IsZero;
        LInsumo.ReducaoIBSMun := LRedIBSMun;

        try
          LResultado := TRFTRIBRegimeRegular.CalcularItem(LInsumo);
        except
          on E: Exception do
          begin
            RegistrarDivergencia(LNumero, 'erro_calculo', 'sem erro',
              E.ClassName + ': ' + E.Message);
            Continue;
          end;
        end;

        Inc(LQuantidadeComparados);

        { Base de calculo. }
        CompararDecimal(LNumero, 'baseCalculo',
          DecimalJSON(LGIBSCBS, 'vBC'), LResultado.BaseCalculo);

        { CBS. }
        LGrupo := ObjetoJSON(LGIBSCBS, 'gCBS');
        CompararTexto(LNumero, 'grupo_cbs_presente', 'True',
          BoolToStr(LResultado.CBS.GrupoPresente, True));
        CompararDecimal(LNumero, 'cbs_aliquota_nominal',
          DecimalJSON(LGrupo, 'pCBS'), LResultado.CBS.AliquotaPercentual);
        CompararDecimal(LNumero, 'cbs_aliquota_efetiva',
          AliquotaEfetivaPublicada(LGrupo, 'pCBS'), LResultado.CBS.AliquotaEfetiva);
        CompararDecimal(LNumero, 'cbs_valor',
          DecimalJSON(LGrupo, 'vCBS'), LResultado.CBS.Valor);

        { IBS-UF. }
        LGrupo := ObjetoJSON(LGIBSCBS, 'gIBSUF');
        CompararTexto(LNumero, 'grupo_ibsuf_presente', 'True',
          BoolToStr(LResultado.IBSUF.GrupoPresente, True));
        CompararDecimal(LNumero, 'ibsuf_aliquota_nominal',
          DecimalJSON(LGrupo, 'pIBSUF'), LResultado.IBSUF.AliquotaPercentual);
        CompararDecimal(LNumero, 'ibsuf_aliquota_efetiva',
          AliquotaEfetivaPublicada(LGrupo, 'pIBSUF'),
          LResultado.IBSUF.AliquotaEfetiva);
        CompararDecimal(LNumero, 'ibsuf_valor',
          DecimalJSON(LGrupo, 'vIBSUF'), LResultado.IBSUF.Valor);

        { IBS-Municipal. }
        LGrupo := ObjetoJSON(LGIBSCBS, 'gIBSMun');
        CompararTexto(LNumero, 'grupo_ibsmun_presente', 'True',
          BoolToStr(LResultado.IBSMun.GrupoPresente, True));
        CompararDecimal(LNumero, 'ibsmun_aliquota_nominal',
          DecimalJSON(LGrupo, 'pIBSMun'), LResultado.IBSMun.AliquotaPercentual);
        CompararDecimal(LNumero, 'ibsmun_aliquota_efetiva',
          AliquotaEfetivaPublicada(LGrupo, 'pIBSMun'),
          LResultado.IBSMun.AliquotaEfetiva);
        CompararDecimal(LNumero, 'ibsmun_valor',
          DecimalJSON(LGrupo, 'vIBSMun'), LResultado.IBSMun.Valor);

        { Total de IBS do item. }
        CompararDecimal(LNumero, 'ibs_total',
          DecimalJSON(LGIBSCBS, 'vIBS'), LResultado.ValorIBS);

        { Totais do subconjunto comparado. }
        LTotalBaseMotor := TRFTRIBDecimalUtil.SomarExato(LTotalBaseMotor,
          LResultado.BaseCalculo);
        LTotalBaseOraculo := TRFTRIBDecimalUtil.SomarExato(LTotalBaseOraculo,
          DecimalJSON(LGIBSCBS, 'vBC'));
        LTotalCBSMotor := TRFTRIBDecimalUtil.SomarExato(LTotalCBSMotor,
          LResultado.CBS.Valor);
        LTotalCBSOraculo := TRFTRIBDecimalUtil.SomarExato(LTotalCBSOraculo,
          DecimalJSON(ObjetoJSON(LGIBSCBS, 'gCBS'), 'vCBS'));
        LTotalIBSUFMotor := TRFTRIBDecimalUtil.SomarExato(LTotalIBSUFMotor,
          LResultado.IBSUF.Valor);
        LTotalIBSUFOraculo := TRFTRIBDecimalUtil.SomarExato(LTotalIBSUFOraculo,
          DecimalJSON(ObjetoJSON(LGIBSCBS, 'gIBSUF'), 'vIBSUF'));
        LTotalIBSMunMotor := TRFTRIBDecimalUtil.SomarExato(LTotalIBSMunMotor,
          LResultado.IBSMun.Valor);
        LTotalIBSMunOraculo := TRFTRIBDecimalUtil.SomarExato(LTotalIBSMunOraculo,
          DecimalJSON(ObjetoJSON(LGIBSCBS, 'gIBSMun'), 'vIBSMun'));
        LTotalIBSMotor := TRFTRIBDecimalUtil.SomarExato(LTotalIBSMotor,
          LResultado.ValorIBS);
        LTotalIBSOraculo := TRFTRIBDecimalUtil.SomarExato(LTotalIBSOraculo,
          DecimalJSON(LGIBSCBS, 'vIBS'));
      end;

      { Totais do subconjunto comparado. }
      CompararDecimal(0, 'total_base', LTotalBaseOraculo, LTotalBaseMotor);
      CompararDecimal(0, 'total_cbs', LTotalCBSOraculo, LTotalCBSMotor);
      CompararDecimal(0, 'total_ibsuf', LTotalIBSUFOraculo, LTotalIBSUFMotor);
      CompararDecimal(0, 'total_ibsmun', LTotalIBSMunOraculo,
        LTotalIBSMunMotor);
      CompararDecimal(0, 'total_ibs', LTotalIBSOraculo, LTotalIBSMotor);

      Writeln('itens no fixture: ', LEntradaItens.Count);
      Writeln('itens comparados: ', LQuantidadeComparados);
      Writeln('itens nao comparaveis: ', LQuantidadeExclusoes);
      Writeln('divergencias: ', LQuantidadeDivergencias);

      if LQuantidadeExclusoes > 0 then
      begin
        Writeln;
        Writeln('itens nao comparaveis (motivo):');
        for I := 0 to LExclusoes.Count - 1 do
          Writeln('  ', LExclusoes[I]);
      end;

      { Totais do documento no oraculo: referencia. Cobrem todos os itens,
        inclusive os nao comparaveis, portanto nao sao comparados acima. }
      LTotalDocumento := ObjetoJSON(LSaida, 'total');
      LTotalIBSCBSTot := ObjetoJSON(
        ObjetoJSON(LTotalDocumento, 'tribCalc'), 'IBSCBSTot');
      if LTotalIBSCBSTot <> nil then
      begin
        Writeln;
        Writeln('totais do documento no oraculo (referencia, todos os itens):');
        Writeln('  vBCIBSCBS: ',
          TextoJSON(LTotalIBSCBSTot, 'vBCIBSCBS'));
        Writeln('  vCBS: ', TextoJSON(
          ObjetoJSON(LTotalIBSCBSTot, 'gCBS'), 'vCBS'));
        Writeln('  vIBSUF: ', TextoJSON(
          ObjetoJSON(ObjetoJSON(LTotalIBSCBSTot, 'gIBS'), 'gIBSUF'),
          'vIBSUF'));
        Writeln('  vIBSMun: ', TextoJSON(
          ObjetoJSON(ObjetoJSON(LTotalIBSCBSTot, 'gIBS'), 'gIBSMun'),
          'vIBSMun'));
      end;

      if LQuantidadeDivergencias > 0 then
      begin
        Writeln(ErrOutput);
        Writeln(ErrOutput, 'DIVERGENCIAS (', LQuantidadeDivergencias, '):');
        for J := 0 to High(LDivergencias) do
          Writeln(ErrOutput, Format('  item %d | %s | esperado %s | obtido %s',
            [LDivergencias[J].Item, LDivergencias[J].Campo,
             LDivergencias[J].Esperado, LDivergencias[J].Obtido]));
      end;

      if LQuantidadeComparados = 0 then
      begin
        Writeln(ErrOutput);
        Writeln(ErrOutput, 'FALHA: nenhum item comparado. A execucao sem ');
        Writeln(ErrOutput, 'casos nao pode ser considerada sucesso.');
        Halt(2);
      end;

      if LQuantidadeDivergencias > 0 then
      begin
        Writeln(ErrOutput);
        Writeln(ErrOutput, 'FALHA: ', LQuantidadeDivergencias,
          ' divergencia(s) em ', LQuantidadeComparados, ' item(ns) comparado(s).');
        Halt(1);
      end;

      Writeln;
      Writeln('PASS: ', LQuantidadeComparados,
        ' item(ns) comparado(s) sem divergencia por item, grupo e total.');
    finally
      LEntrada.Free;
      LSaida.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(3);
    end;
  end;
  LObjetosPorNumero.Free;
  LExclusoes.Free;
end.
