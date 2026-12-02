unit uRTCValidacoesPedagio;

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
{$ELSE}
  SysUtils,
{$ENDIF}
  uRTCDecimal,
  uRTCContratosPedagio;

type
  TValidacoesPedagio = class
  public
    class function ValidarOperacao(
      const AOperacao: TRTCPedagioOperacaoEntrada;
      out AData: TDateTime;
      out ABase: TRTCDecimal;
      out AExtensaoTotal: TRTCDecimal): TRTCPedagioErros; static;
    class function ConverterDecimalNaoNegativo(
      const AValor: string;
      ACodigo: string;
      const ACampo: string;
      out AConvertido: TRTCDecimal;
      out AErros: TRTCPedagioErros): Boolean; static;
  end;

implementation

procedure AdicionarErro(var AErros: TRTCPedagioErros; const ACodigo,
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

procedure AdicionarErros(var AErros: TRTCPedagioErros;
  const AErrosAdicionais: TRTCPedagioErros);
var
  LIndice: Integer;
begin
  for LIndice := 0 to High(AErrosAdicionais) do
    AdicionarErro(AErros, AErrosAdicionais[LIndice].Codigo,
      AErrosAdicionais[LIndice].Campo,
      AErrosAdicionais[LIndice].Detalhe);
end;

function TextoVazio(const AValor: string): Boolean;
begin
  Result := Trim(AValor) = '';
end;

function TentarDataISO(const AValor: string; out AData: TDateTime): Boolean;
var
  LAno: Integer;
  LMes: Integer;
  LDia: Integer;
  LTexto: string;
begin
  Result := False;
  AData := 0;
  LTexto := Trim(AValor);
  { A API Java recebe OffsetDateTime; a data do fato gerador e a parte
    local ISO-8601. Aceitamos a data isolada e timestamps com sufixo de
    deslocamento, como 2026-06-03T03:00:00-03:00. }
  if Length(LTexto) < 10 then
    Exit;
  LTexto := Copy(LTexto, 1, 10);
  if (LTexto[5] <> '-') or (LTexto[8] <> '-') then
    Exit;
  if not TryStrToInt(Copy(LTexto, 1, 4), LAno) then
    Exit;
  if not TryStrToInt(Copy(LTexto, 6, 2), LMes) then
    Exit;
  if not TryStrToInt(Copy(LTexto, 9, 2), LDia) then
    Exit;
  if (LAno < 1) or (LAno > 9999) or (LMes < 1) or (LMes > 12) then
    Exit;
  try
    AData := EncodeDate(LAno, LMes, LDia);
  except
    Exit;
  end;
  Result := True;
end;

function TentarDecimalNaoNegativo(const AValor: string;
  out AConvertido: TRTCDecimal): Boolean;
var
  LTexto: string;
begin
  Result := False;
  AConvertido := TRTCDecimalUtil.Zero;
  LTexto := Trim(AValor);
  if LTexto = '' then
    Exit;
  try
    AConvertido := TRTCDecimalUtil.DeTexto(LTexto);
  except
    Exit;
  end;
  if Copy(TRTCDecimalUtil.Texto(AConvertido), 1, 1) = '-' then
    Exit;
  Result := True;
end;

class function TValidacoesPedagio.ValidarOperacao(
  const AOperacao: TRTCPedagioOperacaoEntrada;
  out AData: TDateTime;
  out ABase: TRTCDecimal;
  out AExtensaoTotal: TRTCDecimal): TRTCPedagioErros;
var
  LIndice: Integer;
  LNumero: Integer;
  LExtensao: TRTCDecimal;
  LExtensaoTotal: TRTCDecimal;
  LEncontrado: Boolean;
  LIndiceAnterior: Integer;
  LErrosDecimal: TRTCPedagioErros;
begin
  SetLength(Result, 0);
  AData := 0;
  ABase := TRTCDecimalUtil.Zero;
  AExtensaoTotal := TRTCDecimalUtil.Zero;

  if not TentarDataISO(AOperacao.DataHoraEmissao, AData) then
    AdicionarErro(Result, PED_DATA_INVALIDA, 'dataHoraEmissao',
      'A data do fato gerador e obrigatoria e deve estar no formato ISO-8601.');

  if Length(Trim(AOperacao.CST)) <> 3 then
    AdicionarErro(Result, PED_CST_INVALIDA, 'cst',
      'O codigo de situacao tributaria deve conter exatamente 3 caracteres.');
  if Length(Trim(AOperacao.CClassTrib)) <> 6 then
    AdicionarErro(Result, PED_CCLASSTRIB_INVALIDA, 'cClassTrib',
      'A classificacao tributaria deve conter exatamente 6 caracteres.');
  if Length(Trim(AOperacao.UFMunicipioOrigem)) <> 2 then
    AdicionarErro(Result, PED_PARAMETRIZACAO_INVALIDA,
      'ufMunicipioOrigem',
      'A sigla da UF de origem deve conter exatamente 2 letras.');

  if not ConverterDecimalNaoNegativo(AOperacao.BaseCalculo,
    PED_BASE_INVALIDA, 'baseCalculo', ABase, LErrosDecimal) then
  begin
    AdicionarErros(Result, LErrosDecimal);
    ABase := TRTCDecimalUtil.Zero;
  end;

  if Length(AOperacao.Trechos) = 0 then
  begin
    AdicionarErro(Result, PED_TRECHOS_VAZIOS, 'trechos',
      'A lista de trechos e obrigatoria e nao pode estar vazia.');
    Exit;
  end;

  LExtensaoTotal := TRTCDecimalUtil.Zero;
  for LIndice := 0 to High(AOperacao.Trechos) do
  begin
    LNumero := AOperacao.Trechos[LIndice].Numero;
    if LNumero < 1 then
      AdicionarErro(Result, PED_NUMERO_INVALIDO, 'trechos.numero',
        'O numero do trecho deve ser maior que zero.');

    LEncontrado := False;
    for LIndiceAnterior := 0 to LIndice - 1 do
      if AOperacao.Trechos[LIndiceAnterior].Numero = LNumero then
      begin
        LEncontrado := True;
        Break;
      end;
    if LEncontrado then
      AdicionarErro(Result, PED_NUMERO_DUPLICADO, 'trechos.numero',
        Format('Numero de trecho duplicado: %d', [LNumero]));

    if AOperacao.Trechos[LIndice].Municipio <= 0 then
      AdicionarErro(Result, PED_MUNICIPIO_INVALIDO, 'trechos.municipio',
        'O codigo do municipio deve ser maior que zero.');
    if Length(Trim(AOperacao.Trechos[LIndice].UF)) <> 2 then
      AdicionarErro(Result, PED_PARAMETRIZACAO_INVALIDA, 'trechos.uf',
        'A sigla da UF deve conter exatamente 2 letras.');

    if not ConverterDecimalNaoNegativo(
      AOperacao.Trechos[LIndice].Extensao, PED_EXTENSAO_INVALIDA,
      'trechos.extensao', LExtensao, LErrosDecimal) then
    begin
      AdicionarErros(Result, LErrosDecimal);
      LExtensao := TRTCDecimalUtil.Zero;
    end;
    LExtensaoTotal := TRTCDecimalUtil.Somar(LExtensaoTotal, LExtensao);
  end;
  AExtensaoTotal := LExtensaoTotal;
  if AExtensaoTotal.IsZero then
    AdicionarErro(Result, PED_EXTENSAO_INVALIDA, 'trechos.extensao',
      'A extensao total dos trechos deve ser maior que zero.');
end;

class function TValidacoesPedagio.ConverterDecimalNaoNegativo(
  const AValor: string;
  ACodigo: string;
  const ACampo: string;
  out AConvertido: TRTCDecimal;
  out AErros: TRTCPedagioErros): Boolean;
begin
  AConvertido := TRTCDecimalUtil.Zero;
  if TextoVazio(AValor) then
  begin
    AdicionarErro(AErros, ACodigo, ACampo,
      'O valor e obrigatorio e nao foi informado.');
    Exit(False);
  end;
  if not TentarDecimalNaoNegativo(AValor, AConvertido) then
  begin
    AdicionarErro(AErros, ACodigo, ACampo,
      'O valor nao e um numero decimal valido ou e negativo.');
    Exit(False);
  end;
  Result := True;
end;

end.
