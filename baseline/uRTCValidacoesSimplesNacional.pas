unit uRTCValidacoesSimplesNacional;

interface

uses
{$IF CompilerVersion >= 24}
  System.SysUtils,
  System.DateUtils,
{$ELSE}
  SysUtils,
  DateUtils,
{$ENDIF}
  uRTCDecimal,
  uRTCContratosSimplesNacional;

type
  TValidacoesSimplesNacional = class
  public
    class function ValidarCamposGlobais(
      const AOperacao: TRTCSimplesOperacaoEntrada;
      out AData: TDateTime;
      out ATpDoc: Integer;
      out ACRT: Integer;
      out ATpRegimeIBSCBS: Integer;
      out ATpEnteGov: Integer;
      out ADataValida: Boolean): TRTCSimplesErros; static;
    class function ConverterDecimalObrigatorio(
      const AValor: string;
      ACodigoAusente: string;
      ACodigoInvalido: string;
      const ACampo: string;
      out AConvertido: TRTCDecimal;
      var AErros: TRTCSimplesErros): Boolean; static;
    class function ConverterAliquota(
      const AValor: string;
      AExigida: Boolean;
      ACodigoAusente: string;
      ACodigoInvalido: string;
      const ACampo: string;
      out AConvertido: TRTCDecimal;
      out ATemValor: Boolean;
      var AErros: TRTCSimplesErros): Boolean; static;
  end;

implementation

procedure AdicionarErro(var AErros: TRTCSimplesErros; const ACodigo,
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

function TextoVazio(const AValor: string): Boolean;
begin
  Result := Trim(AValor) = '';
end;

function TentarInteiro(const AValor: string; out AValorInteiro: Integer): Boolean;
var
  LConvertido: Integer;
begin
  Result := False;
  AValorInteiro := 0;
  if TextoVazio(AValor) then
    Exit;
  if not TryStrToInt(Trim(AValor), LConvertido) then
    Exit;
  AValorInteiro := LConvertido;
  Result := True;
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
  if Length(LTexto) <> 10 then
    Exit;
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

function TentarDecimal(const AValor: string; out AConvertido: TRTCDecimal): Boolean;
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

class function TValidacoesSimplesNacional.ValidarCamposGlobais(
  const AOperacao: TRTCSimplesOperacaoEntrada;
  out AData: TDateTime;
  out ATpDoc: Integer;
  out ACRT: Integer;
  out ATpRegimeIBSCBS: Integer;
  out ATpEnteGov: Integer;
  out ADataValida: Boolean): TRTCSimplesErros;
var
  LTpRegimeInformado: Boolean;
  LValor: Integer;
begin
  SetLength(Result, 0);
  AData := 0;
  ATpDoc := 0;
  ACRT := 0;
  ATpRegimeIBSCBS := 0;
  ATpEnteGov := 0;
  ADataValida := False;

  if TextoVazio(AOperacao.Id) then
    AdicionarErro(Result, VSN_DADO_GLOBAL_AUSENTE, 'id',
      'O identificador da operacao (id) e obrigatorio.');
  if TextoVazio(AOperacao.Versao) then
    AdicionarErro(Result, VSN_DADO_GLOBAL_AUSENTE, 'versao',
      'A versao do payload (versao) e obrigatoria.');

  if not TentarDataISO(AOperacao.Data, AData) then
    AdicionarErro(Result, VSN_DATA_INVALIDA, 'data',
      'A data do fato gerador e obrigatoria e deve estar no formato YYYY-MM-DD.')
  else
    ADataValida := True;

  if TextoVazio(AOperacao.TpDoc) then
    AdicionarErro(Result, VSN_TPDOC_AUSENTE, 'tpDoc',
      'O tipo de documento fiscal (tpDoc) e obrigatorio e nao foi informado.')
  else if not TentarInteiro(AOperacao.TpDoc, ATpDoc) then
    AdicionarErro(Result, VSN_TPDOC_NAO_SUPORTADO, 'tpDoc',
      'Tipo de documento nao suportado pelo calculo do Simples Nacional.');

  if not TentarInteiro(AOperacao.CRT, ACRT) or (ACRT < 1) or (ACRT > 4) then
  begin
    AdicionarErro(Result, VSN_CRT_INVALIDO, 'CRT',
      'O Codigo de Regime Tributario (CRT) e obrigatorio e deve ser 1, 2, 3 ou 4.');
  end;

  LTpRegimeInformado := not TextoVazio(AOperacao.TpRegimeIBSCBS);
  if LTpRegimeInformado then
  begin
    if not TentarInteiro(AOperacao.TpRegimeIBSCBS, LValor) or
      ((LValor <> 1) and (LValor <> 2)) then
    begin
      AdicionarErro(Result, VSN_TPREGIMEIBSCBS_INVALIDO, 'tpRegimeIBSCBS',
        'Tipo de regime de apuracao do IBS/CBS invalido; esperado 1 ou 2.');
    end
    else
      ATpRegimeIBSCBS := LValor;
  end;

  if (ACRT in [1, 2, 3, 4]) and LTpRegimeInformado and
    (ATpRegimeIBSCBS in [1, 2]) then
  begin
    if (ACRT = 4) then
      AdicionarErro(Result, VSN_TPREGIMEIBSCBS_INCOMPATIVEL, 'tpRegimeIBSCBS',
        'CRT=4 (MEI) nao admite tpRegimeIBSCBS algum.')
    else if ((ACRT = 1) or (ACRT = 2)) and (ATpRegimeIBSCBS = 2) then
      AdicionarErro(Result, VSN_TPREGIMEIBSCBS_INCOMPATIVEL, 'tpRegimeIBSCBS',
        Format('CRT=%d nao admite tpRegimeIBSCBS=2.', [ACRT]))
    else if (ACRT = 3) and (ATpRegimeIBSCBS = 1) then
      AdicionarErro(Result, VSN_TPREGIMEIBSCBS_INCOMPATIVEL, 'tpRegimeIBSCBS',
        'CRT=3 nao admite tpRegimeIBSCBS=1.');
  end;

  if ACRT = 4 then
    AdicionarErro(Result, VSN_OPERACAO_FORA_ESCOPO, 'CRT',
      'MEI (CRT=4) esta fora do calculo assistido do Simples Nacional.');
  if ATpRegimeIBSCBS = 1 then
    AdicionarErro(Result, VSN_OPERACAO_FORA_ESCOPO, 'tpRegimeIBSCBS',
      'Optante pelo regime regular do IBS/CBS esta fora do calculo assistido do Simples Nacional.');
  if (ACRT = 3) and not LTpRegimeInformado then
    AdicionarErro(Result, VSN_OPERACAO_FORA_ESCOPO, 'CRT',
      'CRT=3 sem tpRegimeIBSCBS=2 (regime normal puro) nao e Simples Nacional.');

  if not TextoVazio(AOperacao.TpEnteGov) then
  begin
    if not TentarInteiro(AOperacao.TpEnteGov, ATpEnteGov) or
      (ATpEnteGov < 1) or (ATpEnteGov > 4) then
      AdicionarErro(Result, VSN_TPENTEGOV_INVALIDO, 'tpEnteGov',
        'Tipo de ente governamental invalido; esperado 1, 2, 3 ou 4.');
  end;

  if Length(AOperacao.Itens) = 0 then
    AdicionarErro(Result, VSN_ITENS_VAZIOS, 'itens',
      'A lista de itens da operacao e obrigatoria e nao pode estar vazia.');
end;

class function TValidacoesSimplesNacional.ConverterDecimalObrigatorio(
  const AValor: string;
  ACodigoAusente: string;
  ACodigoInvalido: string;
  const ACampo: string;
  out AConvertido: TRTCDecimal;
  var AErros: TRTCSimplesErros): Boolean;
begin
  AConvertido := TRTCDecimalUtil.Zero;
  if TextoVazio(AValor) then
  begin
    AdicionarErro(AErros, ACodigoAusente, ACampo,
      'O campo e obrigatorio e nao foi informado.');
    Exit(False);
  end;
  if not TentarDecimal(AValor, AConvertido) then
  begin
    AdicionarErro(AErros, ACodigoInvalido, ACampo,
      'O valor nao e um numero decimal valido ou e negativo.');
    Exit(False);
  end;
  Result := True;
end;

class function TValidacoesSimplesNacional.ConverterAliquota(
  const AValor: string;
  AExigida: Boolean;
  ACodigoAusente: string;
  ACodigoInvalido: string;
  const ACampo: string;
  out AConvertido: TRTCDecimal;
  out ATemValor: Boolean;
  var AErros: TRTCSimplesErros): Boolean;
begin
  AConvertido := TRTCDecimalUtil.Zero;
  ATemValor := False;
  if TextoVazio(AValor) then
  begin
    if AExigida then
      AdicionarErro(AErros, ACodigoAusente, ACampo,
        'A aliquota e exigida para o calculo do item e nao foi informada.');
    Exit(not AExigida);
  end;
  if not TentarDecimal(AValor, AConvertido) then
  begin
    AdicionarErro(AErros, ACodigoInvalido, ACampo,
      'O valor nao e um numero decimal valido ou e negativo.');
    Exit(False);
  end;
  ATemValor := True;
  Result := True;
end;

end.
