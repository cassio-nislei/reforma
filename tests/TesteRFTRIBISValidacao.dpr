program TesteRFTRIBISValidacao;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uRFTRIBDecimal in '..\src\uRFTRIBDecimal.pas',
  uRFTRIBRepositorio in '..\src\uRFTRIBRepositorio.pas',
  uRFTRIBValidacao in '..\src\uRFTRIBValidacao.pas',
  uRFTRIBIS in '..\src\uRFTRIBIS.pas';

procedure AssertTrue(AValue: Boolean; const AMessage: string);
begin
  if not AValue then
    raise Exception.Create(AMessage);
end;

procedure TestarValidacaoAdRem;
var
  P: TRFTRIBValidacoes;
  Q: TRFTRIBDecimal;
begin
  Q := TRFTRIBDecimalUtil.DeTextoExato('1');
  RFTRIBValidarIS('12345678', '2027-01-01', 2027, 55, True, True, True, True,
    Q, Q, '', True, P);
  AssertTrue(Length(P) = 1, 'quantidade/unidade ad rem invalidas');
  AssertTrue(Pos('unidade', LowerCase(P[0].Mensagem)) > 0,
    'mensagem da unidade ad rem ausente');

  RFTRIBValidarIS('12345678', '2027-01-01', 2027, 57, True, True, False, False,
    Q, Q, 'UN', False, P);
  AssertTrue(Length(P) = 2, 'tpDoc e grupo IS deveriam ser rejeitados');
end;

procedure TestarValidacaoAdValoremValido;
var
  P: TRFTRIBValidacoes;
  Q: TRFTRIBDecimal;
begin
  Q := TRFTRIBDecimalUtil.DeTextoExato('1');
  { tpDoc 55 admite IS, aliquota resolvida, grupo informado, sem ad rem }
  RFTRIBValidarIS('12345678', '2027-01-01', 2027, 55, True, True, False,
    False, Q, Q, 'VN', True, P);
  AssertTrue(Length(P) = 0, 'ad valorem valido nao deve gerar validacoes');
end;

procedure TestarValidacaoAdRemValido;
var
  P: TRFTRIBValidacoes;
  Q: TRFTRIBDecimal;
begin
  Q := TRFTRIBDecimalUtil.DeTextoExato('1');
  { tpDoc 55 admite IS, aliquota resolvida, ad rem resolvido, quantidade e unidade informadas }
  RFTRIBValidarIS('12345678', '2027-01-01', 2027, 55, True, True, True,
    True, Q, Q, 'VN', True, P);
  AssertTrue(Length(P) = 0, 'ad rem valido nao deve gerar validacoes');
end;

procedure TestarValidacaoTpDocNaoAdmiteIS;
var
  P: TRFTRIBValidacoes;
  Q: TRFTRIBDecimal;
begin
  Q := TRFTRIBDecimalUtil.DeTextoExato('1');
  { tpDoc 1 nao admite IS }
  RFTRIBValidarIS('12345678', '2027-01-01', 2027, 1, True, True, False,
    False, Q, Q, '', True, P);
  AssertTrue(Length(P) > 0, 'tpDoc nao admite IS deve gerar validacao');
  AssertTrue(Pos('admite', LowerCase(P[0].Mensagem)) > 0,
    'mensagem deve informar tpDoc nao admite IS');
end;

procedure TestarValidacaoAliquotaNaoResolvidaApos2027;
var
  P: TRFTRIBValidacoes;
  Q: TRFTRIBDecimal;
begin
  Q := TRFTRIBDecimalUtil.DeTextoExato('1');
  { ano >= 2027, aliquota nao resolvida, grupo informado }
  RFTRIBValidarIS('12345678', '2027-01-01', 2027, 55, True, False, False,
    False, Q, Q, '', True, P);
  AssertTrue(Length(P) > 0, 'aliquota nao resolvida apos 2027 deve gerar validacao');
end;

procedure TestarValidacaoGrupoISInformadoSemAliquota;
var
  P: TRFTRIBValidacoes;
  Q: TRFTRIBDecimal;
begin
  Q := TRFTRIBDecimalUtil.DeTextoExato('1');
  { aliquota resolvida mas grupo IS nao informado }
  RFTRIBValidarIS('12345678', '2027-01-01', 2027, 55, True, True, False,
    False, Q, Q, '', False, P);
  AssertTrue(Length(P) > 0, 'grupo IS nao informado com aliquota deve gerar validacao');
end;

procedure TestarAplicabilidade(const ACaminho: string);
var
  Repo: TRFTRIBRepositorio;
  Service: TRFTRIBISService;
  P: TRFTRIBISParametros;
  R: TRFTRIBISResultado;
begin
  Repo := TRFTRIBRepositorio.Create(ACaminho);
  try
    Service := TRFTRIBISService.Create(Repo);
    try
      P.NCM := '01012100';
      P.CClassTrib := '';
      P.Data := EncodeDate(2026, 6, 15);
      P.BaseCalculo := TRFTRIBDecimalUtil.DeTextoExato('100');
      P.Quantidade := TRFTRIBDecimalUtil.DeTextoExato('1');
      P.GrupoISInformado := False;
      P.TpDoc := 55;
      R := Service.Calcular(P);
      AssertTrue(not R.TemIS, 'NCM sem vinculo nao deveria gerar IS');

      P.NCM := '';
      try
        Service.Calcular(P);
        AssertTrue(False, 'NCM ausente deveria gerar erro explicito');
      except
        on E: ERFTRIBISEntradaInvalida do ;
      end;
    finally
      Service.Free;
    end;
  finally
    Repo.Free;
  end;
end;

begin
  try
    if ParamCount <> 1 then
      raise Exception.Create('Informe o caminho da copia de teste da base oficial.');
    TestarValidacaoAdRem;
    TestarValidacaoAdValoremValido;
    TestarValidacaoAdRemValido;
    TestarValidacaoTpDocNaoAdmiteIS;
    TestarValidacaoAliquotaNaoResolvidaApos2027;
    TestarValidacaoGrupoISInformadoSemAliquota;
    TestarAplicabilidade(ParamStr(1));
    Writeln('PASS: validacao IS, aplicabilidade e entradas invalidas.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
