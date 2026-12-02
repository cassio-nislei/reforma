program TesteRFTRIBCompraGovernamental;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBRepositorio in '..\src\uRFTRIBRepositorio.pas',
  uRFTRIBCompraGovernamental in '..\src\uRFTRIBCompraGovernamental.pas';

procedure AssertTrue(ACondicao: Boolean; const ACaso: string);
begin
  if not ACondicao then
    raise Exception.Create(ACaso);
end;

procedure AssertDecimal(
  const AEsperado, ACaso: string;
  const AAtual: TRFTRIBDecimal);
var
  LEsperado: TRFTRIBDecimal;
begin
  LEsperado := TRFTRIBDecimalUtil.DeTextoExato(AEsperado);
  if not TRFTRIBDecimalUtil.Igual(LEsperado, AAtual) then
    raise Exception.CreateFmt(
      '%s: esperado %s, obtido %s.',
      [ACaso, AEsperado, TRFTRIBDecimalUtil.Texto(AAtual)]);
end;

function Decimal(const AValor: string): TRFTRIBDecimal;
begin
  Result := TRFTRIBDecimalUtil.DeTextoExato(AValor);
end;

function Data(Ano, Mes, Dia: Word): TDateTime;
begin
  Result := EncodeDate(Ano, Mes, Dia);
end;

procedure TestarSemCompraGov;
var
  LRepositorio: TRFTRIBRepositorio;
  LMotor: TRFTRIBCompraGovernamental;
  LEntrada: TRFTRIBCompraGovInsumo;
  LResultado: TRFTRIBCompraGovResultado;
begin
  LRepositorio := TRFTRIBRepositorio.Create;
  try
    LMotor := TRFTRIBCompraGovernamental.Create(LRepositorio);
    LEntrada := Default(TRFTRIBCompraGovInsumo);
    LEntrada.TemCompraGov := False;
    LEntrada.BaseCalculo := Decimal('200.00');
    LEntrada.DataOperacao := Data(2027, 1, 15);
    LEntrada.UF := 'SP';
    LEntrada.MunicipioId := 3550308;

    LResultado := LMotor.Calcular(LEntrada);

    AssertTrue(not LResultado.TemCompraGov, 'deve retornar TemCompraGov = False');
    AssertDecimal('200.00', 'base original sem compra gov', LResultado.BaseOriginal);
    AssertDecimal('200.00', 'base com redutor sem compra gov', LResultado.BaseComRedutor);
    AssertDecimal('0', 'redutor aplicado zero', LResultado.RedutorAplicado);
    AssertDecimal('0', 'total sem compra gov', LResultado.TotalComCompraGov);
  finally
    LRepositorio.Free;
  end;
end;

procedure TestarComRedutorApenas;
var
  LRepositorio: TRFTRIBRepositorio;
  LMotor: TRFTRIBCompraGovernamental;
  LEntrada: TRFTRIBCompraGovInsumo;
  LResultado: TRFTRIBCompraGovResultado;
begin
  LRepositorio := TRFTRIBRepositorio.Create;
  try
    LMotor := TRFTRIBCompraGovernamental.Create(LRepositorio);
    LEntrada := Default(TRFTRIBCompraGovInsumo);
    LEntrada.TemCompraGov := True;
    LEntrada.BaseCalculo := Decimal('200.00');
    LEntrada.DataOperacao := Data(2027, 1, 15);
    LEntrada.UF := 'SP';
    LEntrada.MunicipioId := 3550308;
    LEntrada.TemRedutor := True;
    LEntrada.RedutorPercentual := Decimal('30'); { 30% de reducao }
    LEntrada.TemTransferenciaCBS := True;
    LEntrada.TransferenciaCBSPercentual := Decimal('0');

    LResultado := LMotor.Calcular(LEntrada);

    AssertTrue(LResultado.TemCompraGov, 'deve retornar TemCompraGov = True');
    AssertDecimal('200.00', 'base original', LResultado.BaseOriginal);
    AssertDecimal('140.00', 'base com redutor 30%', LResultado.BaseComRedutor);
    AssertDecimal('30', 'redutor aplicado 30%', LResultado.RedutorAplicado);
  finally
    LRepositorio.Free;
  end;
end;

procedure TestarComTransferenciaCBSApenas;
var
  LRepositorio: TRFTRIBRepositorio;
  LMotor: TRFTRIBCompraGovernamental;
  LEntrada: TRFTRIBCompraGovInsumo;
  LResultado: TRFTRIBCompraGovResultado;
begin
  LRepositorio := TRFTRIBRepositorio.Create;
  try
    LMotor := TRFTRIBCompraGovernamental.Create(LRepositorio);
    LEntrada := Default(TRFTRIBCompraGovInsumo);
    LEntrada.TemCompraGov := True;
    LEntrada.BaseCalculo := Decimal('200.00');
    LEntrada.DataOperacao := Data(2027, 1, 15);
    LEntrada.UF := 'SP';
    LEntrada.MunicipioId := 3550308;
    LEntrada.TemRedutor := True;
    LEntrada.RedutorPercentual := Decimal('0');
    LEntrada.TemTransferenciaCBS := True;
    LEntrada.TransferenciaCBSPercentual := Decimal('50'); { 50% de transferencia }

    LResultado := LMotor.Calcular(LEntrada);

    AssertTrue(LResultado.TemCompraGov, 'deve retornar TemCompraGov = True');
    AssertDecimal('200.00', 'base original', LResultado.BaseOriginal);
    AssertDecimal('200.00', 'base sem redutor', LResultado.BaseComRedutor);
    AssertDecimal('0', 'redutor zero', LResultado.RedutorAplicado);
  finally
    LRepositorio.Free;
  end;
end;

procedure TestarRedutorInvalidoAcima100;
var
  LRepositorio: TRFTRIBRepositorio;
  LMotor: TRFTRIBCompraGovernamental;
  LEntrada: TRFTRIBCompraGovInsumo;
  LErro: Boolean;
begin
  LRepositorio := TRFTRIBRepositorio.Create;
  try
    LMotor := TRFTRIBCompraGovernamental.Create(LRepositorio);
    LEntrada := Default(TRFTRIBCompraGovInsumo);
    LEntrada.TemCompraGov := True;
    LEntrada.BaseCalculo := Decimal('200.00');
    LEntrada.DataOperacao := Data(2027, 1, 15);
    LEntrada.UF := 'SP';
    LEntrada.MunicipioId := 3550308;
    LEntrada.TemRedutor := True;
    LEntrada.RedutorPercentual := Decimal('101');
    LEntrada.TemTransferenciaCBS := True;
    LEntrada.TransferenciaCBSPercentual := Decimal('0');

    LErro := False;
    try
      LMotor.Calcular(LEntrada);
    except
      on E: ERFTRIBCompraGovValorInvalido do
        LErro := True;
    end;
    AssertTrue(LErro, 'redutor acima de 100 deve falhar explicitamente');
  finally
    LRepositorio.Free;
  end;
end;

procedure TestarTransferenciaInvalidaAcima100;
var
  LRepositorio: TRFTRIBRepositorio;
  LMotor: TRFTRIBCompraGovernamental;
  LEntrada: TRFTRIBCompraGovInsumo;
  LErro: Boolean;
begin
  LRepositorio := TRFTRIBRepositorio.Create;
  try
    LMotor := TRFTRIBCompraGovernamental.Create(LRepositorio);
    LEntrada := Default(TRFTRIBCompraGovInsumo);
    LEntrada.TemCompraGov := True;
    LEntrada.BaseCalculo := Decimal('200.00');
    LEntrada.DataOperacao := Data(2027, 1, 15);
    LEntrada.UF := 'SP';
    LEntrada.MunicipioId := 3550308;
    LEntrada.TemRedutor := True;
    LEntrada.RedutorPercentual := Decimal('0');
    LEntrada.TemTransferenciaCBS := True;
    LEntrada.TransferenciaCBSPercentual := Decimal('101');

    LErro := False;
    try
      LMotor.Calcular(LEntrada);
    except
      on E: ERFTRIBCompraGovValorInvalido do
        LErro := True;
    end;
    AssertTrue(LErro, 'transferencia acima de 100 deve falhar explicitamente');
  finally
    LRepositorio.Free;
  end;
end;

procedure TestarDataInvalida;
var
  LRepositorio: TRFTRIBRepositorio;
  LMotor: TRFTRIBCompraGovernamental;
  LEntrada: TRFTRIBCompraGovInsumo;
  LErro: Boolean;
begin
  LRepositorio := TRFTRIBRepositorio.Create;
  try
    LMotor := TRFTRIBCompraGovernamental.Create(LRepositorio);
    LEntrada := Default(TRFTRIBCompraGovInsumo);
    LEntrada.TemCompraGov := True;
    LEntrada.BaseCalculo := Decimal('200.00');
    LEntrada.DataOperacao := 0; { data invalida }
    LEntrada.UF := 'SP';
    LEntrada.MunicipioId := 3550308;

    LErro := False;
    try
      LMotor.Calcular(LEntrada);
    except
      on E: ERFTRIBCompraGovernamental do
        LErro := True;
    end;
    AssertTrue(LErro, 'data invalida deve falhar explicitamente');
  finally
    LRepositorio.Free;
  end;
end;

begin
  try
    TestarSemCompraGov;
    TestarComRedutorApenas;
    TestarComTransferenciaCBSApenas;
    TestarRedutorInvalidoAcima100;
    TestarTransferenciaInvalidaAcima100;
    TestarDataInvalida;
    Writeln('PASS: compra governamental - redutor, transferencia CBS, validacoes.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.