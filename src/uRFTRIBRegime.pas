unit uRFTRIBRegime;

interface

uses
  System.SysUtils,
  uRFTRIBSimplesNacional;

type
  TRFTRIBRegimeRota = (
    rrrNenhuma,
    rrrCRT1,
    rrrCRT2,
    rrrCRT3TpRegime2
  );

  TRFTRIBRegimeAtividade = (
    rraNaoResolvida,
    rraAusente,
    rraInvalida,
    rraValida
  );

  TRFTRIBRegimeEstado = (
    rreCalculaTributos,
    rreSomenteReceita,
    rreEntradaInsuficiente,
    rreConfiguracaoInvalida,
    rreForaEscopo
  );

  { Contrato interno do roteador. Nao altera a API simplificada do ERP. }
  TRFTRIBRegimeEntrada = record
    CRT: Integer;
    TemTpRegimeIBSCBS: Boolean;
    TpRegimeIBSCBS: Integer;
    Regime: TRFTRIBSimplesRegime;
    TipoReceita: TRFTRIBSimplesTipoReceita;
    Atividade: TRFTRIBRegimeAtividade;
  end;

  TRFTRIBRegimeResultado = record
    Estado: TRFTRIBRegimeEstado;
    Rota: TRFTRIBRegimeRota;
    Regime: TRFTRIBSimplesRegime;
    Motivo: string;
  end;

  TRFTRIBRegime = class
  public
    class function Resolver(
      const AEntrada: TRFTRIBRegimeEntrada): TRFTRIBRegimeResultado; static;
  end;

implementation

function ResultadoComErro(
  AEstado: TRFTRIBRegimeEstado;
  const AMotivo: string): TRFTRIBRegimeResultado;
begin
  Result := Default(TRFTRIBRegimeResultado);
  Result.Estado := AEstado;
  Result.Motivo := AMotivo;
end;

class function TRFTRIBRegime.Resolver(
  const AEntrada: TRFTRIBRegimeEntrada): TRFTRIBRegimeResultado;
begin
  Result := Default(TRFTRIBRegimeResultado);

  if (AEntrada.CRT < 1) or (AEntrada.CRT > 4) then
    Exit(ResultadoComErro(rreConfiguracaoInvalida,
      'CRT deve pertencer ao dominio oficial de 1 a 4.'));

  if AEntrada.TemTpRegimeIBSCBS and
    (AEntrada.TpRegimeIBSCBS <> 1) and
    (AEntrada.TpRegimeIBSCBS <> 2) then
    Exit(ResultadoComErro(rreConfiguracaoInvalida,
      'tpRegimeIBSCBS informado fora do dominio oficial: use 1 ou 2.'));

  { O Java oficial exclui MEI (CRT=4) do calculo assistido. Nao converte CRT=4
    em um regime de somente receita nem presume equivalencia com outro CRT. }
  if AEntrada.CRT = 4 then
  begin
    if AEntrada.TemTpRegimeIBSCBS then
      Exit(ResultadoComErro(rreConfiguracaoInvalida,
        'CRT=4 nao admite tpRegimeIBSCBS no calculo assistido.'));
    Exit(ResultadoComErro(rreForaEscopo,
      'CRT=4 (MEI) esta fora do escopo de calculo comprovado pelo Java oficial.'));
  end;

  if AEntrada.TemTpRegimeIBSCBS and
    (AEntrada.TpRegimeIBSCBS = 1) then
  begin
    if AEntrada.CRT = 3 then
      Exit(ResultadoComErro(rreConfiguracaoInvalida,
        'CRT=3 e tpRegimeIBSCBS=1 formam combinacao incoerente.'));
    Exit(ResultadoComErro(rreForaEscopo,
      'tpRegimeIBSCBS=1 e calculado pelo regime regular, fora deste roteador.'));
  end;

  if (AEntrada.CRT = 1) or (AEntrada.CRT = 2) then
  begin
    if AEntrada.TemTpRegimeIBSCBS then
    begin
      if AEntrada.TpRegimeIBSCBS = 2 then
        Exit(ResultadoComErro(rreConfiguracaoInvalida,
          Format('CRT=%d nao admite tpRegimeIBSCBS=2.', [AEntrada.CRT])));
    end;

    if AEntrada.CRT = 1 then
      Result.Rota := rrrCRT1
    else
      Result.Rota := rrrCRT2;
  end
  else
  begin
    { Para CRT=3, somente a combinacao explicitamente aprovada pelo Java
      (tpRegimeIBSCBS=2) entra no calculo Simples. }
    if not AEntrada.TemTpRegimeIBSCBS then
      Exit(ResultadoComErro(rreEntradaInsuficiente,
        'CRT=3 requer tpRegimeIBSCBS=2 para selecionar uma rota comprovada.'));
    if AEntrada.TpRegimeIBSCBS <> 2 then
      Exit(ResultadoComErro(rreConfiguracaoInvalida,
        'CRT=3 somente admite tpRegimeIBSCBS=2 neste calculo.'));
    Result.Rota := rrrCRT3TpRegime2;
  end;

  { A implementacao Java resolve a linha vigente da matriz no banco. Esta unit
    recebe a linha ja resolvida; nao cria defaults para campos de configuracao. }
  if not AEntrada.Regime.TemRegime then
    Exit(ResultadoComErro(rreEntradaInsuficiente,
      'A configuracao vigente da matriz CRT x tpRegimeIBSCBS nao foi resolvida.'));

  { As tres combinacoes aceitas pelo Java calculam tributos. A ausencia de
    calculo causada por atividade invalida e tratada abaixo, nao como um regime
    SOMENTE_RECEITA presumido na matriz. }
  if not AEntrada.Regime.CalculaTributos then
    Exit(ResultadoComErro(rreConfiguracaoInvalida,
      'A matriz resolvida desabilita o calculo, mas o Java nao comprova um mapeamento de regime SOMENTE_RECEITA.'));

  if not AEntrada.TipoReceita.TemTipoReceita then
    Exit(ResultadoComErro(rreEntradaInsuficiente,
      'O tpRBSN e seu efeito vigente nao foram resolvidos a partir da classificacao.'));
  if AEntrada.TipoReceita.Codigo < 0 then
    Exit(ResultadoComErro(rreConfiguracaoInvalida,
      'O codigo tpRBSN resolvido nao pode ser negativo.'));
  if not AEntrada.TipoReceita.TemFatorReceita then
    Exit(ResultadoComErro(rreEntradaInsuficiente,
      'O fator vigente do tpRBSN nao foi resolvido.'));

  if AEntrada.Atividade = rraNaoResolvida then
    Exit(ResultadoComErro(rreEntradaInsuficiente,
      'A atividade do Simples ainda nao foi avaliada; nao se presume cAtivSN.'));

  Result.Regime := AEntrada.Regime;
  case AEntrada.Atividade of
    rraAusente:
      begin
        Result.Estado := rreSomenteReceita;
        Result.Motivo :=
          'Atividade ausente: o Java oficial retorna NAO_CALCULADO com vRBSNitem e tpRBSN, sem tributos.';
      end;
    rraInvalida:
      begin
        Result.Estado := rreSomenteReceita;
        Result.Motivo :=
          'Atividade invalida ou nao admissivel: o Java oficial retorna NAO_CALCULADO com vRBSNitem e tpRBSN, sem tributos.';
      end;
    rraValida:
      begin
        Result.Estado := rreCalculaTributos;
        Result.Motivo := '';
      end;
  else
    Exit(ResultadoComErro(rreConfiguracaoInvalida,
      'Estado da atividade fora do dominio suportado.'));
  end;
end;

end.
