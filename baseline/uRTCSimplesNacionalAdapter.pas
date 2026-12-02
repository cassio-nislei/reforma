unit uRTCSimplesNacionalAdapter;

{
  Adapter para Cálculos do Simples Nacional
  ==========================================

  Wrapper que encapsula a lógica de cálculo do Simples Nacional
  (uRTCBaseSimplesNacional.pas + uRTCContratosSimplesNacional.pas)
  expondo uma interface simplificada para a Calculadora Tributos.

  Responsabilidade: Calcular valores de IS (Imposto Seletivo) para
  empresas no Simples Nacional (CRT=1 ou 2), já que CBS e IBS são
  zerados para esses regimes (exceto IS a partir de 2027).

  Autor: Implementação Reforma Tributária
  Data: 2026-11-21
}

interface

uses
  System.SysUtils,
  System.DateUtils,
  System.Generics.Collections,
  uRTCDecimal,
  uHelperReformaTributaria;

const
  { Constantes para TpSimples }
  CTPSIMPLES_ME   = 1;  { Microempresa }
  CTPSIMPLES_EPP  = 2;  { Empresa de Pequeno Porte }
  CTPSIMPLES_MEI  = 3;  { MEI }

type
  { Estrutura de entrada para cálculo Simples }
  TSimplesNacionalInput = record
    NCM: string;
    ValorOperacao: TRTCDecimal;
    CRT: Integer;              { 1=Simples Nacional, 2=Simples Excesso }
    TpSimples: Integer;        { 1=ME, 2=EPP, 3=MEI }
    UF: string;
    Municipio: Integer;
    DataOperacao: TDateTime;
    TipoOperacao: Integer;     { 0=Venda, 1=Devolucao, etc. }
    AliquotaISInformada: TRTCDecimal;  { Opcional: alíquota IS informada manualmente }
  end;

  { Estrutura de saída para cálculo Simples }
  TSimplesNacionalOutput = record
    { CBS e IBS sempre zero no Simples Nacional }
    ValorCBS: TRTCDecimal;
    ValorIBSUF: TRTCDecimal;
    ValorIBSMun: TRTCDecimal;
    AliquotaCBS: TRTCDecimal;
    AliquotaIBSUF: TRTCDecimal;
    AliquotaIBSMun: TRTCDecimal;

    { IS - Imposto Seletivo }
    ValorIS: TRTCDecimal;
    AliquotaIS: TRTCDecimal;
    ISDevido: Boolean;
    CodigoIS: string;

    { Créditos (Simples não gera créditos de CBS/IBS) }
    CreditoCBS: TRTCDecimal;
    CreditoIBS: TRTCDecimal;

    { Metadados }
    CRT: Integer;
    TpSimples: Integer;
    CST: string;              { CST aplicado: 101, 102, 201, 202, 500, 900 }
    CClassTrib: string;       { cClassTrib aplicado: 010001, 010002, 200001, etc. }
    TipoAliquota: string;     { 'Sem alíquota' para CBS/IBS }
    Mensagem: string;         { Mensagem informativa/erro }
    Sucesso: Boolean;
  end;

  { Classe principal do Adapter }
  TRTCSimplesNacionalAdapter = class
  private
    class function ObterAnexoPorNCM(const ANCM: string): Integer; static;
    class function ObterAliquotaEfetiva(const AAnexo: Integer; const AFaturamentoAnual: TRTCDecimal): TRTCDecimal; static;
    class function ObterAliquotaIS(const ANCM: string; const AData: TDateTime): TRTCDecimal; static;
    class function DeterminarCSTSimples(const ACRT, ATpSimples: Integer; const ANCM: string; const AData: TDateTime): string; static;
    class function DeterminarCClassTribSimples(const ACRT, ATpSimples: Integer; const ANCM: string; const AData: TDateTime): string; static;
  public
    { Método principal: calcula tributos para Simples Nacional }
    class function Calcular(const AInput: TSimplesNacionalInput): TSimplesNacionalOutput;

    { Calcula apenas IS (para quando CBS/IBS já são conhecidos como zero) }
    class function CalcularIS(const ANCM: string;
                              const AValorOperacao: TRTCDecimal;
                              const AUF: string;
                              const AMunicipio: Integer;
                              const AData: TDateTime;
                              const AAliquotaISInformada: TRTCDecimal): TRTCDecimal; static;
  end;

implementation

uses
  Math;

{ ============================================================
  Cálculo Principal
  ============================================================ }

class function TRTCSimplesNacionalAdapter.Calcular(const AInput: TSimplesNacionalInput): TSimplesNacionalOutput;
var
  LAnexo: Integer;
  LAliquotaEfetiva: TRTCDecimal;
  LAliquotaIS: TRTCDecimal;
  LValorIS: TRTCDecimal;
  LIsento: Boolean;
begin
  FillChar(Result, SizeOf(Result), 0);

  { Inicialização padrão }
  Result.CRT := AInput.CRT;
  Result.TpSimples := AInput.TpSimples;
  Result.Sucesso := False;
  Result.Mensagem := '';

  { Validações }
  if Trim(AInput.NCM) = '' then
  begin
    Result.Mensagem := 'NCM não informado';
    Exit;
  end;

  if AInput.UF = '' then
  begin
    Result.Mensagem := 'UF não informada';
    Exit;
  end;

  if (AInput.CRT <> 1) and (AInput.CRT <> 2) then
  begin
    Result.Mensagem := Format('CRT inválido para Simples Nacional: %d (esperado 1 ou 2)', [AInput.CRT]);
    Exit;
  end;

  if (AInput.TpSimples < CTPSIMPLES_ME) or (AInput.TpSimples > CTPSIMPLES_MEI) then
  begin
    Result.Mensagem := Format('TpSimples inválido: %d (esperado 1=ME, 2=EPP, 3=MEI)', [AInput.TpSimples]);
    Exit;
  end;

  { CBS e IBS são SEMPRE zero no Simples Nacional }
  Result.ValorCBS := TRTCDecimalUtil.Zero;
  Result.ValorIBSUF := TRTCDecimalUtil.Zero;
  Result.ValorIBSMun := TRTCDecimalUtil.Zero;
  Result.AliquotaCBS := TRTCDecimalUtil.Zero;
  Result.AliquotaIBSUF := TRTCDecimalUtil.Zero;
  Result.AliquotaIBSMun := TRTCDecimalUtil.Zero;

  { Créditos também são zero }
  Result.CreditoCBS := TRTCDecimalUtil.Zero;
  Result.CreditoIBS := TRTCDecimalUtil.Zero;

  { Determina CST e cClassTrib }
  Result.CST := DeterminarCSTSimples(AInput.CRT, AInput.TpSimples, AInput.NCM, AInput.DataOperacao);
  Result.CClassTrib := DeterminarCClassTribSimples(AInput.CRT, AInput.TpSimples, AInput.NCM, AInput.DataOperacao);
  Result.TipoAliquota := 'Sem alíquota';

  { Verifica IS (Imposto Seletivo) - apenas a partir de 2027 }
  if YearOf(AInput.DataOperacao) >= 2027 then
  begin
    LAliquotaIS := ObterAliquotaIS(AInput.NCM, AInput.DataOperacao);

    { Se alíquota informada manualmente, prevalece (regra nominal) }
    if not TRTCDecimalUtil.Igual(AInput.AliquotaISInformada, TRTCDecimalUtil.Zero) then
      LAliquotaIS := AInput.AliquotaISInformada;

    if not TRTCDecimalUtil.Igual(LAliquotaIS, TRTCDecimalUtil.Zero) then
    begin
      Result.ISDevido := True;
      Result.AliquotaIS := LAliquotaIS;
      LValorIS := TRTCDecimalUtil.Multiplicar(AInput.ValorOperacao, TRTCDecimalUtil.Dividir(LAliquotaIS, TRTCDecimalUtil.DeInteiro(100)));
      Result.ValorIS := TRTCDecimalUtil.Arredondar(LValorIS, 2);
      Result.CodigoIS := 'IS_' + AInput.NCM;
    end
    else
    begin
      Result.ISDevido := False;
      Result.AliquotaIS := TRTCDecimalUtil.Zero;
      Result.ValorIS := TRTCDecimalUtil.Zero;
    end;
  end
  else
  begin
    { Antes de 2027, não há IS }
    Result.ISDevido := False;
    Result.AliquotaIS := TRTCDecimalUtil.Zero;
    Result.ValorIS := TRTCDecimalUtil.Zero;
  end;

  Result.Sucesso := True;
  Result.Mensagem := 'Cálculo Simples Nacional concluído com sucesso';
end;

{ ============================================================
  Cálculo isolado de IS
  ============================================================ }

class function TRTCSimplesNacionalAdapter.CalcularIS(const ANCM: string;
                                                      const AValorOperacao: TRTCDecimal;
                                                      const AUF: string;
                                                      const AMunicipio: Integer;
                                                      const AData: TDateTime;
                                                      const AAliquotaISInformada: TRTCDecimal): TRTCDecimal;
var
  LAliquotaIS: TRTCDecimal;
  LValorIS: TRTCDecimal;
begin
  Result := TRTCDecimalUtil.Zero;

  if YearOf(AData) < 2027 then
    Exit;

  LAliquotaIS := ObterAliquotaIS(ANCM, AData);

  if not TRTCDecimalUtil.Igual(AAliquotaISInformada, TRTCDecimalUtil.Zero) then
    LAliquotaIS := AAliquotaISInformada;

  if TRTCDecimalUtil.Igual(LAliquotaIS, TRTCDecimalUtil.Zero) then
    Exit;

  LValorIS := TRTCDecimalUtil.Multiplicar(AValorOperacao, TRTCDecimalUtil.Dividir(LAliquotaIS, TRTCDecimalUtil.DeInteiro(100)));
  Result := TRTCDecimalUtil.Arredondar(LValorIS, 2);
end;

{ ============================================================
  Helpers: Determinação de CST/cClassTrib para Simples
  ============================================================ }

class function TRTCSimplesNacionalAdapter.DeterminarCSTSimples(const ACRT, ATpSimples: Integer;
                                                                const ANCM: string;
                                                                const AData: TDateTime): string;
begin
  { Regras baseadas na legislação do Simples Nacional }
  case ATpSimples of
    CTPSIMPLES_MEI:
      begin
        { MEI: Isenção total - CST 102 }
        Result := '102';
      end;
    CTPSIMPLES_ME, CTPSIMPLES_EPP:
      begin
        { ME/EPP: Verifica se tem IS a partir de 2027 }
        if TReformaHelper.NCMTemImpostoSeletivo(ANCM) and (YearOf(AData) >= 2027) then
        begin
          { Tem IS: CST 101 (Isenção CBS/IBS com IS) }
          Result := '101';
        end
        else
        begin
          { Sem IS: CST 102 (Isenção total CBS/IBS) }
          Result := '102';
        end;
      end;
    else
      Result := '102';  { Default seguro }
  end;
end;

class function TRTCSimplesNacionalAdapter.DeterminarCClassTribSimples(const ACRT, ATpSimples: Integer;
                                                                       const ANCM: string;
                                                                       const AData: TDateTime): string;
begin
  { cClassTrib série 01xxxx = Alíquota Zero }
  case ATpSimples of
    CTPSIMPLES_MEI:
      Result := '010002';  { Isenção total MEI }
    CTPSIMPLES_ME, CTPSIMPLES_EPP:
      begin
        if TReformaHelper.NCMTemImpostoSeletivo(ANCM) and (YearOf(AData) >= 2027) then
          Result := '010001'  { Isenção CBS/IBS com IS }
        else
          Result := '010002';  { Isenção total }
      end;
    else
      Result := '010002';
  end;
end;

{ ============================================================
  Helpers: Anexos e Alíquotas Simples (para referência)
  ============================================================ }

class function TRTCSimplesNacionalAdapter.ObterAnexoPorNCM(const ANCM: string): Integer;
var
  LNCM4: string;
begin
  LNCM4 := Copy(ANCM, 1, 4);

  { Mapeamento simplificado de NCM para Anexo do Simples }
  { Anexo I: Comércio (45-47, 49-50, 52-63, 65-71, 73-83, 85-87, 89-96) }
  { Anexo II: Indústria (01-33, 35-44, 64, 72, 84, 97) }
  { Anexo III: Serviços (excluídos do Simples em alguns casos) }
  { Anexo IV: Serviços específicos }
  { Anexo V: Serviços específicos }

  Result := 1;  { Default: Anexo I - Comércio }

  if (LNCM4 >= '0100') and (LNCM4 <= '3399') then Result := 2      { Indústria }
  else if (LNCM4 >= '3500') and (LNCM4 <= '4499') then Result := 2 { Indústria }
  else if (LNCM4 >= '6400') and (LNCM4 <= '6499') then Result := 2  { Indústria }
  else if (LNCM4 >= '7200') and (LNCM4 <= '7299') then Result := 2  { Indústria }
  else if (LNCM4 >= '8400') and (LNCM4 <= '8499') then Result := 2  { Indústria }
  else if (LNCM4 >= '9700') and (LNCM4 <= '9799') then Result := 2  { Indústria }
  else if (LNCM4 >= '4500') and (LNCM4 <= '4799') then Result := 1  { Comércio }
  else if (LNCM4 >= '4900') and (LNCM4 <= '5099') then Result := 1  { Comércio }
  else if (LNCM4 >= '5200') and (LNCM4 <= '6399') then Result := 1  { Comércio }
  else if (LNCM4 >= '6500') and (LNCM4 <= '7199') then Result := 1  { Comércio }
  else if (LNCM4 >= '7300') and (LNCM4 <= '8399') then Result := 1  { Comércio }
  else if (LNCM4 >= '8500') and (LNCM4 <= '8799') then Result := 1  { Comércio }
  else if (LNCM4 >= '8900') and (LNCM4 <= '9699') then Result := 1  { Comércio }
  else
    Result := 3;  { Serviços - Anexo III }
end;

class function TRTCSimplesNacionalAdapter.ObterAliquotaEfetiva(const AAnexo: Integer; const AFaturamentoAnual: TRTCDecimal): TRTCDecimal;
var
  LFat: Double;
begin
  Result := TRTCDecimalUtil.Zero;
  LFat := TRTCDecimalUtil.ParaDouble(AFaturamentoAnual);

  { Tabelas do Simples Nacional 2024 (valores aproximados) }
  case AAnexo of
    1: { Anexo I - Comércio }
      if LFat <= 180000 then Result := TRTCDecimalUtil.DeTexto('4.00')
      else if LFat <= 360000 then Result := TRTCDecimalUtil.DeTexto('7.30')
      else if LFat <= 720000 then Result := TRTCDecimalUtil.DeTexto('9.50')
      else if LFat <= 1800000 then Result := TRTCDecimalUtil.DeTexto('10.70')
      else if LFat <= 3600000 then Result := TRTCDecimalUtil.DeTexto('14.30')
      else if LFat <= 4800000 then Result := TRTCDecimalUtil.DeTexto('19.00')
      else Result := TRTCDecimalUtil.DeTexto('22.50');

    2: { Anexo II - Indústria }
      if LFat <= 180000 then Result := TRTCDecimalUtil.DeTexto('4.50')
      else if LFat <= 360000 then Result := TRTCDecimalUtil.DeTexto('7.80')
      else if LFat <= 720000 then Result := TRTCDecimalUtil.DeTexto('10.00')
      else if LFat <= 1800000 then Result := TRTCDecimalUtil.DeTexto('11.20')
      else if LFat <= 3600000 then Result := TRTCDecimalUtil.DeTexto('14.70')
      else if LFat <= 4800000 then Result := TRTCDecimalUtil.DeTexto('19.50')
      else Result := TRTCDecimalUtil.DeTexto('30.00');

    3: { Anexo III - Serviços }
      if LFat <= 180000 then Result := TRTCDecimalUtil.DeTexto('6.00')
      else if LFat <= 360000 then Result := TRTCDecimalUtil.DeTexto('11.20')
      else if LFat <= 720000 then Result := TRTCDecimalUtil.DeTexto('13.50')
      else if LFat <= 1800000 then Result := TRTCDecimalUtil.DeTexto('16.00')
      else if LFat <= 3600000 then Result := TRTCDecimalUtil.DeTexto('21.00')
      else if LFat <= 4800000 then Result := TRTCDecimalUtil.DeTexto('30.50')
      else Result := TRTCDecimalUtil.DeTexto('33.00');

    4: { Anexo IV - Serviços específicos }
      if LFat <= 180000 then Result := TRTCDecimalUtil.DeTexto('4.50')
      else if LFat <= 360000 then Result := TRTCDecimalUtil.DeTexto('9.00')
      else if LFat <= 720000 then Result := TRTCDecimalUtil.DeTexto('10.20')
      else if LFat <= 1800000 then Result := TRTCDecimalUtil.DeTexto('14.00')
      else if LFat <= 3600000 then Result := TRTCDecimalUtil.DeTexto('22.00')
      else if LFat <= 4800000 then Result := TRTCDecimalUtil.DeTexto('33.00')
      else Result := TRTCDecimalUtil.DeTexto('34.50');

    5: { Anexo V - Serviços específicos }
      if LFat <= 180000 then Result := TRTCDecimalUtil.DeTexto('15.50')
      else if LFat <= 360000 then Result := TRTCDecimalUtil.DeTexto('18.00')
      else if LFat <= 720000 then Result := TRTCDecimalUtil.DeTexto('19.50')
      else if LFat <= 1800000 then Result := TRTCDecimalUtil.DeTexto('20.50')
      else if LFat <= 3600000 then Result := TRTCDecimalUtil.DeTexto('23.00')
      else if LFat <= 4800000 then Result := TRTCDecimalUtil.DeTexto('28.50')
      else Result := TRTCDecimalUtil.DeTexto('30.50');
  end;
end;

class function TRTCSimplesNacionalAdapter.ObterAliquotaIS(const ANCM: string; const AData: TDateTime): TRTCDecimal;
begin
  Result := TRTCDecimalUtil.Zero;

  { IS só existe a partir de 2027 }
  if YearOf(AData) < 2027 then
    Exit;

  { Verifica se NCM tem IS (usando TReformaHelper) }
  if not TReformaHelper.NCMTemImpostoSeletivo(ANCM) then
    Exit;

  { Alíquotas IS por NCM (exemplos - tabela real viria do banco) }
  { Cigarros: 15-30%, Bebidas alcoólicas: 5-15%, Combustíveis: 0.5-2%, etc. }
  { Por enquanto retorna zero - implementação completa requer tabela IS no banco }
  Result := TRTCDecimalUtil.Zero;
end;

end.
