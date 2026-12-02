unit uRTCBasePedagio;

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCDecimal,
  uRTCContratosPedagio,
  uRTCRepositorioPedagio,
  uRTCValidacoesPedagio,
  uRTCCalculoPedagio;

type
  TBasePedagio = class
  private
    FRepositorio: TRTCPedagioRepositorioBase;
    function ValidarMunicipio(
      aCodigo: Int64;
      const aUF: string;
      const aCampo: string;
      out aErros: TRTCPedagioErros): Boolean;
    function ResolverAliquotas(
      const AData: TDateTime;
      const ATrecho: TRTCPedagioTrechoEntrada;
      out aCBS, aIBSEstadual, aIBSMunicipal: TRTCPedagioAliquota;
      out aErros: TRTCPedagioErros): Boolean;
  public
    constructor Create(
      const ARepositorio: TRTCPedagioRepositorioBase);
    function Processar(
      const AOperacao: TRTCPedagioOperacaoEntrada): TRTCPedagioResultado;
  end;

implementation

procedure AdicionarErro(out AErros: TRTCPedagioErros; const ACodigo,
  ACampo, ADetalhe: string);
var
  LIndice: Integer;
begin
  LIndice := Length(AErros);
  SetLength(AErros, LIndice + 1);
  AErros[LIndice].Codigo := ACodigo;
  AErros[LIndice].Campo := ACampo;
  AErros[LIndice].Detalhe := ADetalhe;
end;

constructor TBasePedagio.Create(
  const ARepositorio: TRTCPedagioRepositorioBase);
begin
  FRepositorio := ARepositorio;
end;

function TBasePedagio.ValidarMunicipio(
  aCodigo: Int64;
  const aUF: string;
  const aCampo: string;
  out aErros: TRTCPedagioErros): Boolean;
var
  LMunicipio: TRTCPedagioMunicipio;
begin
  if not FRepositorio.BuscarMunicipio(aCodigo, LMunicipio) then
  begin
    AdicionarErro(aErros, PED_MUNICIPIO_INVALIDO, aCampo,
      Format('Municipio de codigo %d nao encontrado.', [aCodigo]));
    Exit(False);
  end;
  if not SameText(LMunicipio.UF, Trim(aUF)) then
  begin
    AdicionarErro(aErros, PED_UF_DIVERGENTE, aCampo,
      Format('Municipio de codigo %d nao pertence a UF %s.',
      [aCodigo, aUF]));
    Exit(False);
  end;
  Result := True;
end;

function TBasePedagio.ResolverAliquotas(
  const AData: TDateTime;
  const ATrecho: TRTCPedagioTrechoEntrada;
  out aCBS, aIBSEstadual, aIBSMunicipal: TRTCPedagioAliquota;
  out aErros: TRTCPedagioErros): Boolean;
var
  LCodigoUF: Integer;
begin
  if not FRepositorio.BuscarUF(ATrecho.UF, LCodigoUF) then
  begin
    AdicionarErro(aErros, PED_PARAMETRIZACAO_INVALIDA, 'trechos.uf',
      Format('UF de sigla %s nao encontrada.', [ATrecho.UF]));
    Exit(False);
  end;

  if not FRepositorio.BuscarAliquotaPadrao(pttCBS, AData,
    0, False, 0, False, aCBS) then
  begin
    AdicionarErro(aErros, PED_ALIQUOTA_NAO_ENCONTRADA, 'cbs',
      'Nao ha aliquota de CBS vigente para a data do fato gerador.');
    Exit(False);
  end;
  if not FRepositorio.BuscarAliquotaPadrao(pttIBSEstadual, AData,
    LCodigoUF, True, 0, False, aIBSEstadual) then
  begin
    AdicionarErro(aErros, PED_ALIQUOTA_NAO_ENCONTRADA, 'ibsEstadual',
      'Nao ha aliquota de IBS estadual vigente para a UF e data informadas.');
    Exit(False);
  end;
  if not FRepositorio.BuscarAliquotaPadrao(pttIBSMunicipal, AData,
    0, False, ATrecho.Municipio, True, aIBSMunicipal) then
  begin
    AdicionarErro(aErros, PED_ALIQUOTA_NAO_ENCONTRADA, 'ibsMunicipal',
      'Nao ha aliquota de IBS municipal vigente para o municipio e data informadas.');
    Exit(False);
  end;
  Result := True;
end;

function TBasePedagio.Processar(
  const AOperacao: TRTCPedagioOperacaoEntrada): TRTCPedagioResultado;
var
  LData: TDateTime;
  LBase: TRTCDecimal;
  LExtensaoTotal: TRTCDecimal;
  LTrechosEntrada: array of TRTCPedagioTrechoEntrada;
  LTrechosCalculo: TRTCPedagioTrechosCalculo;
  LTrechosResultado: TRTCPedagioTrechosResultado;
  LIndice: Integer;
  LIndiceInsercao: Integer;
  LCBS: TRTCPedagioAliquota;
  LIBSEstadual: TRTCPedagioAliquota;
  LIBSMunicipal: TRTCPedagioAliquota;
  LCalculo: TRTCPedagioTrechoCalculo;
  LTrechoTemp: TRTCPedagioTrechoEntrada;
begin
  Result := Default(TRTCPedagioResultado);
  Result.Erros := TValidacoesPedagio.ValidarOperacao(AOperacao,
    LData, LBase, LExtensaoTotal);
  if Length(Result.Erros) > 0 then
  begin
    Result.Sucesso := False;
    Exit;
  end;

  if not ValidarMunicipio(AOperacao.CodigoMunicipioOrigem,
    AOperacao.UFMunicipioOrigem, 'codigoMunicipioOrigem',
    Result.Erros) then
  begin
    Result.Sucesso := False;
    Exit;
  end;

  SetLength(LTrechosEntrada, Length(AOperacao.Trechos));
  for LIndice := 0 to High(AOperacao.Trechos) do
  begin
    LTrechosEntrada[LIndice] := AOperacao.Trechos[LIndice];
    if not ValidarMunicipio(LTrechosEntrada[LIndice].Municipio,
      LTrechosEntrada[LIndice].UF, 'trechos.municipio',
      Result.Erros) then
    begin
      Result.Sucesso := False;
      Exit;
    end;
  end;

  { O Java ordena os trechos pelo numero antes de expor o resultado. A
    validacao de duplicidade ja ocorreu na etapa anterior. Usamos uma
    ordenacao por insercao para manter compatibilidade com compiladores
    Delphi que nao dispoem de TArray.Sort com comparador anonimo. }
  if Length(LTrechosEntrada) > 1 then
  begin
    for LIndice := 1 to High(LTrechosEntrada) do
    begin
      LTrechoTemp := LTrechosEntrada[LIndice];
      LIndiceInsercao := LIndice - 1;
      while (LIndiceInsercao >= 0) and
        (LTrechosEntrada[LIndiceInsercao].Numero > LTrechoTemp.Numero) do
      begin
        LTrechosEntrada[LIndiceInsercao + 1] :=
          LTrechosEntrada[LIndiceInsercao];
        Dec(LIndiceInsercao);
      end;
      LTrechosEntrada[LIndiceInsercao + 1] := LTrechoTemp;
    end;
  end;

  SetLength(LTrechosCalculo, Length(LTrechosEntrada));
  for LIndice := 0 to High(LTrechosEntrada) do
  begin
    if not ResolverAliquotas(LData, LTrechosEntrada[LIndice],
      LCBS, LIBSEstadual, LIBSMunicipal, Result.Erros) then
    begin
      Result.Sucesso := False;
      Exit;
    end;

    LCalculo := Default(TRTCPedagioTrechoCalculo);
    LCalculo.Numero := LTrechosEntrada[LIndice].Numero;
    LCalculo.Municipio := LTrechosEntrada[LIndice].Municipio;
    LCalculo.UF := LTrechosEntrada[LIndice].UF;
    LCalculo.BaseCalculo := LBase;
    LCalculo.ExtensaoTrecho := TRTCDecimalUtil.DeTexto(
      LTrechosEntrada[LIndice].Extensao);
    LCalculo.AliquotaCBS := LCBS.ValorAplicavel;
    LCalculo.AliquotaIBSEstadual := LIBSEstadual.ValorAplicavel;
    LCalculo.AliquotaIBSMunicipal := LIBSMunicipal.ValorAplicavel;
    LTrechosCalculo[LIndice] := LCalculo;
  end;

  SetLength(LTrechosResultado, Length(LTrechosCalculo));
  for LIndice := 0 to High(LTrechosCalculo) do
    LTrechosResultado[LIndice] := TCalculoPedagio.CalcularTrecho(
      LTrechosCalculo[LIndice], LExtensaoTotal);

  Result.Sucesso := True;
  if LData >= EncodeDate(2027, 1, 1) then
    Result.AvisoDadosSimulados := 'CASO_GERAL';
  Result.DataHoraEmissao := AOperacao.DataHoraEmissao;
  Result.MunicipioOrigem := AOperacao.CodigoMunicipioOrigem;
  Result.UFMunicipioOrigem := AOperacao.UFMunicipioOrigem;
  Result.CST := AOperacao.CST;
  Result.CClassTrib := AOperacao.CClassTrib;
  Result.BaseCalculo := LBase;
  Result.ExtensaoTotal := LExtensaoTotal;
  Result.Trechos := LTrechosResultado;
  Result.Total := TCalculoPedagio.Totalizar(LTrechosResultado);
end;

end.
