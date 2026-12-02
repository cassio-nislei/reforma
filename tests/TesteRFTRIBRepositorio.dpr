program TesteRFTRIBRepositorio;

{$APPTYPE CONSOLE}

uses
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  System.SysUtils,
  uRFTRIBRepositorio in '..\src\uRFTRIBRepositorio.pas';

var
  LRepositorio: TRFTRIBRepositorio;
  LConsulta: TFDQuery;
  LVersao: string;
  LAtualizacaoNegada: Boolean;

begin
  try
    if ParamCount < 1 then
      raise Exception.Create(
        'Informe o caminho de uma copia de teste do calculadora.db.');

    LRepositorio := TRFTRIBRepositorio.Create(ParamStr(1));
    try
      LVersao := LRepositorio.LerVersaoBase;

      LConsulta := LRepositorio.NovaConsulta(
        'SELECT VRBD_VERSAO_BASE_DADO FROM VERSAO_BASE_DADO ' +
        'WHERE VRBD_VERSAO_BASE_DADO = :versao');
      try
        LConsulta.ParamByName('versao').AsString := LVersao;
        LConsulta.Open;
        if LConsulta.Eof then
          raise Exception.Create('A consulta parametrizada nao encontrou a versao.');
      finally
        LConsulta.Free;
      end;

      LConsulta := LRepositorio.NovaConsulta(
        'UPDATE VERSAO_BASE_DADO SET VRBD_DESCRICAO = :descricao ' +
        'WHERE VRBD_ID = -1');
      try
        LConsulta.ParamByName('descricao').AsString := 'teste';
        LAtualizacaoNegada := False;
        try
          LConsulta.ExecSQL;
        except
          on E: Exception do
          begin
            LAtualizacaoNegada :=
              (Pos('readonly', LowerCase(E.Message)) > 0) or
              (Pos('read-only', LowerCase(E.Message)) > 0);
            if not LAtualizacaoNegada then
              raise;
          end;
        end;

        if not LAtualizacaoNegada then
          raise Exception.Create(
            'A conexao somente leitura aceitou uma atualizacao.');
      finally
        LConsulta.Free;
      end;
    finally
      LRepositorio.Free;
    end;

    Writeln('PASS: versao da base lida, parametro aplicado e escrita negada.');
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
