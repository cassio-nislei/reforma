program TesteRFTRIBNFSePedagio;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBNFSePedagio in '..\src\uRFTRIBNFSePedagio.pas';

procedure AssertEqual(const ANome, AEsperado, AObtido: string);
begin
  if AEsperado <> AObtido then
    raise Exception.CreateFmt('%s: esperado %s, obtido %s',
      [ANome, AEsperado, AObtido]);
end;

procedure TesteBaseNFSe;
var
  LEntrada: TRFTRIBNFSEntrada;
  LResultado: TRFTRIBNFSResultado;
begin
  LEntrada.AnoFatoGerador := 2026;
  LEntrada.ValorServico := TRFTRIBDecimalUtil.DeTexto('1000');
  LEntrada.DescontoIncondicional := TRFTRIBDecimalUtil.DeTexto('50');
  LEntrada.VCalcReeRepRes := TRFTRIBDecimalUtil.DeTexto('20');
  LEntrada.VCalcDedRedIBSCBS := TRFTRIBDecimalUtil.DeTexto('10');
  LEntrada.PIS := TRFTRIBDecimalUtil.DeTexto('16.50');
  LEntrada.COFINS := TRFTRIBDecimalUtil.DeTexto('76');
  LEntrada.ISS := TRFTRIBDecimalUtil.Zero;
  LResultado := TRFTRIBNFSePedagio.CalcularBaseNFSe(LEntrada);
  AssertEqual('base NFS-e', '827.5',
    TRFTRIBDecimalUtil.Texto(LResultado.BaseCalculo));
end;

procedure TesteVigenciaNFSe;
var
  LEntrada: TRFTRIBNFSEntrada;
  LLevantou: Boolean;
begin
  LEntrada.ValorServico := TRFTRIBDecimalUtil.DeTexto('100');
  LEntrada.PIS := TRFTRIBDecimalUtil.DeTexto('1');
  LEntrada.AnoFatoGerador := 2027;
  LLevantou := False;
  try
    TRFTRIBNFSePedagio.CalcularBaseNFSe(LEntrada);
  except
    on E: Exception do
      LLevantou := Pos('2027', E.Message) > 0;
  end;
  if not LLevantou then
    raise Exception.Create('PIS deveria ser rejeitado a partir de 2027');

  LEntrada := Default(TRFTRIBNFSEntrada);
  LEntrada.ValorServico := TRFTRIBDecimalUtil.DeTexto('100');
  LEntrada.ISS := TRFTRIBDecimalUtil.DeTexto('1');
  LEntrada.AnoFatoGerador := 2033;
  LLevantou := False;
  try
    TRFTRIBNFSePedagio.CalcularBaseNFSe(LEntrada);
  except
    on E: Exception do
      LLevantou := Pos('2033', E.Message) > 0;
  end;
  if not LLevantou then
    raise Exception.Create('ISS deveria ser rejeitado a partir de 2033');
end;

procedure TestePedagio;
var
  LEntrada: TRFTRIBPedagioEntrada;
  LResultado: TRFTRIBPedagioResultado;
begin
  LEntrada.BaseCalculo := TRFTRIBDecimalUtil.DeTexto('100');
  LEntrada.AliquotaCBS := TRFTRIBDecimalUtil.DeTexto('8.40');
  LEntrada.AliquotaIBSUF := TRFTRIBDecimalUtil.DeTexto('4');
  LEntrada.AliquotaIBSMunicipal := TRFTRIBDecimalUtil.Zero;
  SetLength(LEntrada.Trechos, 1);
  LEntrada.Trechos[0].Numero := 1;
  LEntrada.Trechos[0].Extensao := TRFTRIBDecimalUtil.DeTexto('10');
  LResultado := TRFTRIBNFSePedagio.CalcularPedagio(LEntrada);
  AssertEqual('CBS pedagio', '8.4',
    TRFTRIBDecimalUtil.Texto(LResultado.TotalCBS));
  AssertEqual('IBS UF pedagio', '4',
    TRFTRIBDecimalUtil.Texto(LResultado.TotalIBSUF));
end;

begin
  try
    TesteBaseNFSe;
    TesteVigenciaNFSe;
    TestePedagio;
    if TRFTRIBNFSePedagio.StatusNBS <> rsNaoVerificado then
      raise Exception.Create('NBS deveria permanecer nao verificado');
    Writeln('OK: NFS-e base, pedagio e lacuna NBS');
  except
    on E: Exception do
    begin
      Writeln('FALHA: ', E.Message);
      ExitCode := 1;
    end;
  end;
end.
