unit uRFTRIBNFSePedagio;

{
  Pequenos contratos RFTrib para os modulos NFS-e/NBS e pedagio.

  O calculo de base da NFS-e e o rateio do pedagio abaixo sao os unicos
  comportamentos implementados porque possuem contrato executavel nos
  repositorios Java oficiais. NBS (lookup de cadastro/vigencia) depende do
  repositorio Java/SQLite e permanece explicitamente nao verificado aqui.
}

interface

uses
  System.SysUtils,
  uRFTRIBDecimal;

type
  TRFTRIBStatus = (rsSuportado, rsNaoSuportado, rsNaoVerificado);

  TRFTRIBNFSEntrada = record
    AnoFatoGerador: Integer;
    ValorServico: TRFTRIBDecimal;
    DescontoIncondicional: TRFTRIBDecimal;
    VCalcReeRepRes: TRFTRIBDecimal;
    VCalcDedRedIBSCBS: TRFTRIBDecimal;
    PIS: TRFTRIBDecimal;
    COFINS: TRFTRIBDecimal;
    ISS: TRFTRIBDecimal;
  end;

  TRFTRIBNFSResultado = record
    Status: TRFTRIBStatus;
    BaseCalculo: TRFTRIBDecimal;
    Mensagem: string;
  end;

  TRFTRIBPedagioTrechoEntrada = record
    Numero: Integer;
    Extensao: TRFTRIBDecimal;
  end;

  TRFTRIBPedagioEntrada = record
    BaseCalculo: TRFTRIBDecimal;
    Trechos: array of TRFTRIBPedagioTrechoEntrada;
    AliquotaCBS: TRFTRIBDecimal;
    AliquotaIBSUF: TRFTRIBDecimal;
    AliquotaIBSMunicipal: TRFTRIBDecimal;
  end;

  TRFTRIBPedagioTributo = record
    Aliquota: TRFTRIBDecimal;
    AliquotaEfetiva: TRFTRIBDecimal;
    TributoCalculado: TRFTRIBDecimal;
  end;

  TRFTRIBPedagioTrechoResultado = record
    Numero: Integer;
    Extensao: TRFTRIBDecimal;
    CBS: TRFTRIBPedagioTributo;
    IBSUF: TRFTRIBPedagioTributo;
    IBSMunicipal: TRFTRIBPedagioTributo;
  end;

  TRFTRIBPedagioResultado = record
    Status: TRFTRIBStatus;
    Trechos: array of TRFTRIBPedagioTrechoResultado;
    TotalCBS: TRFTRIBDecimal;
    TotalIBSUF: TRFTRIBDecimal;
    TotalIBSMunicipal: TRFTRIBDecimal;
    Mensagem: string;
  end;

  TRFTRIBNFSePedagio = class
  public
    class function CalcularBaseNFSe(
      const AEntrada: TRFTRIBNFSEntrada): TRFTRIBNFSResultado; static;
    class function StatusNBS: TRFTRIBStatus; static;
    class function CalcularPedagio(
      const AEntrada: TRFTRIBPedagioEntrada): TRFTRIBPedagioResultado; static;
  end;

implementation

function Erro(const AMensagem: string): Exception;
begin
  Result := Exception.Create(AMensagem);
end;

class function TRFTRIBNFSePedagio.CalcularBaseNFSe(
  const AEntrada: TRFTRIBNFSEntrada): TRFTRIBNFSResultado;
var
  LDeducoes: TRFTRIBDecimal;
begin
  Result := Default(TRFTRIBNFSResultado);
  Result.Status := rsSuportado;
  if AEntrada.AnoFatoGerador < 2026 then
    raise Erro('O ano do fato gerador deve ser 2026 ou superior');
  if (AEntrada.AnoFatoGerador >= 2027) and
     (not AEntrada.PIS.IsZero or not AEntrada.COFINS.IsZero) then
    raise Erro('Os seguintes campos não podem ser informados a partir de 2027: COFINS, PIS');
  if (AEntrada.AnoFatoGerador >= 2033) and not AEntrada.ISS.IsZero then
    raise Erro('Os seguintes campos não podem ser informados a partir de 2033: ISS');

  LDeducoes := TRFTRIBDecimalUtil.Somar(AEntrada.DescontoIncondicional,
    AEntrada.VCalcReeRepRes);
  LDeducoes := TRFTRIBDecimalUtil.Somar(LDeducoes,
    AEntrada.VCalcDedRedIBSCBS);
  LDeducoes := TRFTRIBDecimalUtil.Somar(LDeducoes, AEntrada.PIS);
  LDeducoes := TRFTRIBDecimalUtil.Somar(LDeducoes, AEntrada.COFINS);
  LDeducoes := TRFTRIBDecimalUtil.Somar(LDeducoes, AEntrada.ISS);
  Result.BaseCalculo := TRFTRIBDecimalUtil.Subtrair(
    AEntrada.ValorServico, LDeducoes);
  if TRFTRIBDecimalUtil.Menor(Result.BaseCalculo, TRFTRIBDecimalUtil.Zero) then
    raise Erro('Base de cálculo não pode ser negativa. Valores que não integram a base são maiores que o valor do serviço.');
end;

class function TRFTRIBNFSePedagio.StatusNBS: TRFTRIBStatus;
begin
  Result := rsNaoVerificado;
end;

function CalcularTributo(const ABase, ANominal, AExtensao,
  AExtensaoTotal: TRFTRIBDecimal): TRFTRIBPedagioTributo;
var
  LFatorEfetivo: TRFTRIBDecimal;
begin
  Result.Aliquota := ANominal;
  LFatorEfetivo := TRFTRIBDecimalUtil.Dividir(
    TRFTRIBDecimalUtil.Multiplicar(
      TRFTRIBDecimalUtil.DividirPorCem(ANominal), AExtensao),
    AExtensaoTotal);
  Result.AliquotaEfetiva := TRFTRIBDecimalUtil.MultiplicarPorCem(
    LFatorEfetivo);
  Result.TributoCalculado := TRFTRIBDecimalUtil.Multiplicar(
    ABase, LFatorEfetivo);
end;

class function TRFTRIBNFSePedagio.CalcularPedagio(
  const AEntrada: TRFTRIBPedagioEntrada): TRFTRIBPedagioResultado;
var
  LTotalExtensao: TRFTRIBDecimal;
  I, J: Integer;
  LTemp: TRFTRIBPedagioTrechoResultado;
begin
  Result := Default(TRFTRIBPedagioResultado);
  Result.Status := rsSuportado;
  LTotalExtensao := TRFTRIBDecimalUtil.Zero;
  for I := 0 to High(AEntrada.Trechos) do
  begin
    if AEntrada.Trechos[I].Numero < 1 then
      raise Erro('O número do trecho deve ser maior que zero');
    if TRFTRIBDecimalUtil.Menor(AEntrada.Trechos[I].Extensao,
      TRFTRIBDecimalUtil.Zero) then
      raise Erro('A extensão do trecho não pode ser negativa');
    for J := 0 to I - 1 do
      if AEntrada.Trechos[J].Numero = AEntrada.Trechos[I].Numero then
        raise Erro(Format('Número de trecho duplicado: %d',
          [AEntrada.Trechos[I].Numero]));
    LTotalExtensao := TRFTRIBDecimalUtil.Somar(LTotalExtensao,
      AEntrada.Trechos[I].Extensao);
  end;
  if LTotalExtensao.IsZero then
    raise Erro('A extensão total dos trechos deve ser maior que zero');

  SetLength(Result.Trechos, Length(AEntrada.Trechos));
  for I := 0 to High(AEntrada.Trechos) do
  begin
    Result.Trechos[I].Numero := AEntrada.Trechos[I].Numero;
    Result.Trechos[I].Extensao := AEntrada.Trechos[I].Extensao;
    Result.Trechos[I].CBS := CalcularTributo(AEntrada.BaseCalculo,
      AEntrada.AliquotaCBS, AEntrada.Trechos[I].Extensao, LTotalExtensao);
    Result.Trechos[I].IBSUF := CalcularTributo(AEntrada.BaseCalculo,
      AEntrada.AliquotaIBSUF, AEntrada.Trechos[I].Extensao, LTotalExtensao);
    Result.Trechos[I].IBSMunicipal := CalcularTributo(AEntrada.BaseCalculo,
      AEntrada.AliquotaIBSMunicipal, AEntrada.Trechos[I].Extensao,
      LTotalExtensao);
    Result.TotalCBS := TRFTRIBDecimalUtil.Somar(Result.TotalCBS,
      Result.Trechos[I].CBS.TributoCalculado);
    Result.TotalIBSUF := TRFTRIBDecimalUtil.Somar(Result.TotalIBSUF,
      Result.Trechos[I].IBSUF.TributoCalculado);
    Result.TotalIBSMunicipal := TRFTRIBDecimalUtil.Somar(
      Result.TotalIBSMunicipal,
      Result.Trechos[I].IBSMunicipal.TributoCalculado);
  end;
  { O contrato Java ordena por numero. Aplicar a mesma ordenacao estavel. }
  for I := 1 to High(Result.Trechos) do
  begin
    J := I;
    while (J > 0) and (Result.Trechos[J - 1].Numero >
      Result.Trechos[J].Numero) do
    begin
      LTemp := Result.Trechos[J - 1];
      Result.Trechos[J - 1] := Result.Trechos[J];
      Result.Trechos[J] := LTemp;
      Dec(J);
    end;
  end;
end;

end.
