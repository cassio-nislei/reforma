unit uHelperReformaTributaria;

interface

uses
  System.SysUtils, System.DateUtils, System.Generics.Collections, System.StrUtils,
  FireDAC.Comp.Client;

type
  TCClassTribGrupo = (
    ctNormal,                        // 00xxxx
    ctAliquotaZero,                  // 01xxxx
    ctIsencao,                       // 02xxxx
    ctImunidade,                     // 03xxxx
    ctTratamentoEspecifico,          // 20xxxx
    ctTratamentoEspecificoComReducao,// 22xxxx (se existir no seu cenário)
    ctMonofasico,                    // 62xxxx
    ctTransfCredito,                 // 80xxxx
    ctCredPresZFM,                   // 81xxxx
    ctDesconhecido
  );

  // Resultado consolidado para você decidir o que gerar no XML
  TResultadoReforma = record
    CST: string;             // "000","011","200","220","620","800","810"...
    cClassTrib: string;      // sempre normalizado 6 dígitos
    Grupo: TCClassTribGrupo;
    FallbackAplicado: Boolean;

    PodeCalcular: Boolean;         // pode existir gIBSCBS?
    PodeReducao: Boolean;          // gRed permitido?
    ReducaoObrigatoria: Boolean;   // gRed obrigatório?
    PodeTribRegular: Boolean;      // gTribRegular permitido?
  end;

  // Lista simples de mensagens para o pré-validador
  TErrosReforma = TList<string>;

  TReformaHelper = class
  public
    { ===== Normalização / util ===== }
    class function SoNumeros(const S: string): string;
    class function NormalizaCClassTrib(const ACClassTrib: string): string;
    class function ExtraiCSTDeCClassTrib(const ACClassTrib: string): string;

    { ===== cClassTrib => Grupo ===== }
    class function GetGrupoCClassTrib(const ACClassTrib: string): TCClassTribGrupo;

    { ===== Regras base (matriz por grupo) ===== }
    class function PodeCalcularIBSCBS(const ACClassTrib: string): Boolean;
    class function PodeIBSCBSMono(const ACClassTrib: string): Boolean;
    class function PodeTransfCredito(const ACClassTrib: string): Boolean;
    class function PodeCredPresZFM(const ACClassTrib: string): Boolean;

    class function PodeReducao(
      const ACClassTrib, AUF: string;
      const AData: TDateTime
    ): Boolean;

    class function ReducaoObrigatoria(
      const ACClassTrib, AUF: string;
      const AData: TDateTime
    ): Boolean;

    class function PodeTribRegular(
      const ACClassTrib: string
    ): Boolean;

    { ===== IBS/CBS x NCM (suas regras atuais; você pode evoluir depois) ===== }
    class function NCMIsCestaBasica(const ANCM: string): Boolean;
    class function ValidaCClassTribXNCM(const ACClassTrib, ANCM: string): Boolean;
    class function NCMAdmiteTributacaoNormal(const ANCM: string; AConnection: TFDConnection = nil): Boolean;

    { ===== Resolver (NCM × cClassTrib × UF × Data) ===== }
    class function ResolverTributacao(
      const ANCM, ACClassTribOrig, AUF: string;
      const AData: TDateTime
    ): TResultadoReforma; overload;

    // overload compatível com seu código antigo
    class function ResolverTributacao(
      const ANCM: string;
      const ACClassTribOrig: string
    ): TResultadoReforma; overload;

    { ===== Pré-validador (bloqueia XML inválido) ===== }
    class function PreValidar(
      const ANCM, AUF: string;
      const AData: TDateTime;
      const ACClassTribOrig: string;
      const APretendeCriarGRed: Boolean;
      const APretendeCriarTribRegular: Boolean;
      out AResultado: TResultadoReforma;
      AErros: TErrosReforma
    ): Boolean;

    { ===== Imposto Seletivo (IS) ===== }
    class function NCMTemImpostoSeletivo(const ANCM: string): Boolean;
    class function PermiteIS(const ANCM: string; const AData: TDateTime): Boolean;
  end;

implementation

{ ===== Util ===== }

class function TReformaHelper.SoNumeros(const S: string): string;
var
  C: Char;
begin
  Result := '';
  for C in S do
    if CharInSet(C, ['0'..'9']) then
      Result := Result + C;
end;

class function TReformaHelper.NormalizaCClassTrib(const ACClassTrib: string): string;
var
  N: string;
begin
  N := SoNumeros(Trim(ACClassTrib));
  // cClassTrib na Reforma é usualmente 6 dígitos
  while Length(N) < 6 do
    N := '0' + N;
  if Length(N) > 6 then
    N := Copy(N, 1, 6);
  Result := N;
end;

class function TReformaHelper.ExtraiCSTDeCClassTrib(const ACClassTrib: string): string;
var
  C: string;
begin
  C := NormalizaCClassTrib(ACClassTrib);
  // Prática da NT: 3 primeiros dígitos do cClassTrib correspondem ao CST (ex.: 200003 → 200) :contentReference[oaicite:1]{index=1}
  Result := Copy(C, 1, 3);
end;

{ ===== Grupo ===== }

class function TReformaHelper.GetGrupoCClassTrib(const ACClassTrib: string): TCClassTribGrupo;
var
  P: string;
  C: string;
begin
  C := NormalizaCClassTrib(ACClassTrib);
  P := Copy(C, 1, 2);

  if P = '00' then Exit(ctNormal);
  if P = '01' then Exit(ctAliquotaZero);
  if P = '02' then Exit(ctIsencao);
  if P = '03' then Exit(ctImunidade);
  if P = '20' then Exit(ctTratamentoEspecifico);
  if P = '22' then Exit(ctTratamentoEspecificoComReducao);
  if P = '62' then Exit(ctMonofasico);
  if P = '80' then Exit(ctTransfCredito);
  if P = '81' then Exit(ctCredPresZFM);

  Result := ctDesconhecido;
end;

{ ===== Matriz base (por grupo) ===== }

class function TReformaHelper.PodeCalcularIBSCBS(const ACClassTrib: string): Boolean;
begin
  case GetGrupoCClassTrib(ACClassTrib) of
    ctNormal,
    ctAliquotaZero,
    ctIsencao,
    ctImunidade,
    ctTratamentoEspecifico,
    ctTratamentoEspecificoComReducao:
      Result := True;
  else
    Result := False;
  end;
end;

class function TReformaHelper.PodeIBSCBSMono(const ACClassTrib: string): Boolean;
begin
  Result := GetGrupoCClassTrib(ACClassTrib) = ctMonofasico;
end;

class function TReformaHelper.PodeTransfCredito(const ACClassTrib: string): Boolean;
begin
  Result := GetGrupoCClassTrib(ACClassTrib) = ctTransfCredito;
end;

class function TReformaHelper.PodeCredPresZFM(const ACClassTrib: string): Boolean;
begin
  Result := GetGrupoCClassTrib(ACClassTrib) = ctCredPresZFM;
end;

class function TReformaHelper.PodeReducao(
  const ACClassTrib, AUF: string;
  const AData: TDateTime
): Boolean;
var
  G: TCClassTribGrupo;
  UF: string;
  C: string;
begin
  C := NormalizaCClassTrib(ACClassTrib);
  UF := UpperCase(Trim(AUF));
  G := GetGrupoCClassTrib(C);

  // Regras gerais por grupo (base)
  // 01/02/03 (Aliquota Zero, Isencao, Imunidade) podem ter reduções
  if G in [ctAliquotaZero, ctIsencao, ctImunidade] then
    Exit(True);

  // 22xxxx (Tratamento Específico com Redução obrigatória) sempre permite
  if G = ctTratamentoEspecificoComReducao then
    Exit(True);

  // 20xxxx (Tratamento Específico) - PERMITE gRed para qualquer estado e data
  // Conforme NT 2024/2025: cClassTrib série 20 EXIGE ou PERMITE gRed
  if G = ctTratamentoEspecifico then
    Exit(True);

  Result := False;
end;

class function TReformaHelper.ReducaoObrigatoria(
  const ACClassTrib, AUF: string;
  const AData: TDateTime
): Boolean;
var
  G: TCClassTribGrupo;
  UF: string;
  C: string;
begin
  C := NormalizaCClassTrib(ACClassTrib);
  UF := UpperCase(Trim(AUF));
  G := GetGrupoCClassTrib(C);

  // Para 01/02/03 normalmente é “lógica” de redução/efetiva
  if G in [ctAliquotaZero, ctIsencao, ctImunidade] then
    Exit(True);

  // Caso prático: AC/2026 + 200003 => gRed obrigatório
  if (C = '200003') and (UF = 'AC') and (YearOf(AData) = 2026) then
    Exit(True);

  Result := False;
end;

class function TReformaHelper.PodeTribRegular(const ACClassTrib: string): Boolean;
var
  Cst: string;
begin
  // Conservador: só permita se você tiver certeza.
  // Você já viu rejeição por “não permite informar tributação regular”.
  //
  // Regra prática: só cria gTribRegular quando o integrador devolve
  // explicitamente valores “Reg” e você habilita por regra/tabela.
  //
  // Aqui: default FALSE para os mais comuns.
  Cst := ExtraiCSTDeCClassTrib(ACClassTrib);
//  Result := not (Cst in ['000','011','020','030','200','220','510','550','620','800','810']);
  Result := not MatchText(CST, [
  '000','011','020','030','200','220','510','550','620','800','810'
]);

end;

{ ===== IBS/CBS x NCM (suas regras atuais) ===== }

class function TReformaHelper.NCMIsCestaBasica(const ANCM: string): Boolean;
begin
  // Sua regra atual (capítulo 02)
  Result := Copy(SoNumeros(ANCM), 1, 2) = '02';
end;

class function TReformaHelper.ValidaCClassTribXNCM(const ACClassTrib, ANCM: string): Boolean;
var
  C: string;
begin
  C := NormalizaCClassTrib(ACClassTrib);

  if NCMIsCestaBasica(ANCM) then
    Result := Copy(C, 1, 2) <> '00'   // sua lógica antiga
  else
    Result := True;
end;

class function TReformaHelper.NCMAdmiteTributacaoNormal(const ANCM: string; AConnection: TFDConnection = nil): Boolean;
var
  LNCMNumerico: string;
  LQuery: TFDQuery;
begin
  // NCMs que NÃO admitem fallback automático de 20xxxx -> 00xxxx
  // Estas categorias precisam de tratamento especial (diferimento, redução, etc.)

  LNCMNumerico := SoNumeros(ANCM);

  // Padronizar para 8 dígitos
  if Length(LNCMNumerico) < 8 then
    LNCMNumerico := StringOfChar('0', 8 - Length(LNCMNumerico)) + LNCMNumerico;

  // Passo 6: Consultar NCM_APLICAVEL via banco de dados (se a conexão for fornecida).
  // Se o NCM estiver cadastrado na tabela NCM_APLICAVEL, ele admite tributação normal.
  if (AConnection <> nil) and AConnection.Connected then
  begin
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := AConnection;
      LQuery.SQL.Text :=
        'SELECT COUNT(1) AS QTD FROM NCM_APLICAVEL ' +
        'WHERE NCMA_NCM_CD = :ncm ' +
        'AND NCMA_INICIO_VIGENCIA <= :data_hoje ' +
        'AND (NCMA_FIM_VIGENCIA IS NULL OR NCMA_FIM_VIGENCIA >= :data_hoje)';
      LQuery.ParamByName('ncm').AsString := LNCMNumerico;
      LQuery.ParamByName('data_hoje').AsDateTime := Date;
      LQuery.Open;

      // Se encontrou o NCM na tabela (QTD > 0), admite tributação normal.
      // Se não encontrou, NÃO admite (evita fallback indevido para 00xxxx).
      Result := (LQuery.FieldByName('QTD').AsInteger > 0);
      LQuery.Close;
    finally
      LQuery.Free;
    end;
    Exit;
  end;

  // Fallback (sem conexão): mantém a regra fixa por capítulo para compatibilidade.
  // NCMs de Materias-primas (Capítulo 31) - precisam de diferimento ou tratamento especial
  if Copy(LNCMNumerico, 1, 2) = '31' then
    Exit(False);

  // NCMs de Produtos vegetais (Capítulo 52) - precisam de diferimento ou tratamento especial
  if Copy(LNCMNumerico, 1, 2) = '52' then
    Exit(False);

  // NCMs de Produtos animais (Capítulo 54) - precisam de diferimento ou tratamento especial
  if Copy(LNCMNumerico, 1, 2) = '54' then
    Exit(False);

  // Para outros NCMs: permitir fallback automático
  Result := True;
end;

{ ===== Resolver ===== }

class function TReformaHelper.ResolverTributacao(
  const ANCM: string;
  const ACClassTribOrig: string
): TResultadoReforma;
begin
  Result := ResolverTributacao(ANCM, ACClassTribOrig, '', Date);
end;

class function TReformaHelper.ResolverTributacao(
  const ANCM, ACClassTribOrig, AUF: string;
  const AData: TDateTime
): TResultadoReforma;
var
  C: string;
  G: TCClassTribGrupo;
begin
  Result.CST := '';
  Result.cClassTrib := '';
  Result.Grupo := ctNormal;
  Result.FallbackAplicado := False;
  Result.PodeCalcular := False;
  Result.PodeReducao := False;
  Result.ReducaoObrigatoria := False;
  Result.PodeTribRegular := False;

  Result.FallbackAplicado := False;

  C := NormalizaCClassTrib(ACClassTribOrig);
  G := GetGrupoCClassTrib(C);

  Result.cClassTrib := C;
  Result.Grupo := G;

  // CST padrão vindo do cClassTrib
  Result.CST := ExtraiCSTDeCClassTrib(C);

  // flags
  Result.PodeCalcular := PodeCalcularIBSCBS(C);
  Result.PodeReducao := PodeReducao(C, AUF, AData);
  Result.ReducaoObrigatoria := ReducaoObrigatoria(C, AUF, AData);
  Result.PodeTribRegular := PodeTribRegular(C);

  // Fallback automático 20xxxx -> 00xxxx “quando permitido”
  // (você pediu: 20xxxx → 00xxxx quando permitido + corrigir CST)
  if (G = ctTratamentoEspecifico) and NCMAdmiteTributacaoNormal(ANCM) then
  begin
    // Só aplica se não violar sua validação NCM x cClassTrib
    if ValidaCClassTribXNCM('000003', ANCM) then
    begin
      Result.cClassTrib := '000003';
      Result.CST := '000';
      Result.Grupo := ctNormal;
      Result.FallbackAplicado := True;

      Result.PodeCalcular := PodeCalcularIBSCBS(Result.cClassTrib);
      Result.PodeReducao := PodeReducao(Result.cClassTrib, AUF, AData);
      Result.ReducaoObrigatoria := ReducaoObrigatoria(Result.cClassTrib, AUF, AData);
      Result.PodeTribRegular := PodeTribRegular(Result.cClassTrib);
    end;
  end;
end;

{ ===== Pré-validador ===== }

class function TReformaHelper.PreValidar(
  const ANCM, AUF: string;
  const AData: TDateTime;
  const ACClassTribOrig: string;
  const APretendeCriarGRed: Boolean;
  const APretendeCriarTribRegular: Boolean;
  out AResultado: TResultadoReforma;
  AErros: TErrosReforma
): Boolean;
begin
  if AErros <> nil then
    AErros.Clear;

  AResultado := ResolverTributacao(ANCM, ACClassTribOrig, AUF, AData);

  // 1) NCM x cClassTrib
  if not ValidaCClassTribXNCM(AResultado.cClassTrib, ANCM) then
    if AErros <> nil then
      AErros.Add(Format('cClassTrib %s incompatível com NCM %s', [AResultado.cClassTrib, ANCM]));

  // 2) gIBSCBS só pode existir se PodeCalcular
  if not AResultado.PodeCalcular then
    if AErros <> nil then
      AErros.Add(Format('cClassTrib %s não permite gerar gIBSCBS', [AResultado.cClassTrib]));

  // 3) gRed obrigatório vs proibido
  if AResultado.ReducaoObrigatoria and (not APretendeCriarGRed) then
    if AErros <> nil then
      AErros.Add(Format('cClassTrib %s exige gRed (UF=%s, ano=%d)', [AResultado.cClassTrib, AUF, YearOf(AData)]));

  if APretendeCriarGRed and (not AResultado.PodeReducao) then
    if AErros <> nil then
      AErros.Add(Format('cClassTrib %s NÃO permite gRed (evite criar redução)', [AResultado.cClassTrib]));

  // 4) gTribRegular
  if APretendeCriarTribRegular and (not AResultado.PodeTribRegular) then
    if AErros <> nil then
      AErros.Add(Format('cClassTrib %s não permite gTribRegular (provável rejeição)', [AResultado.cClassTrib]));

  Result := (AErros = nil) or (AErros.Count = 0);
end;

{ ===== IS ===== }

class function TReformaHelper.NCMTemImpostoSeletivo(const ANCM: string): Boolean;
var
  N: string;
begin
  N := SoNumeros(ANCM);

  if Copy(N, 1, 4) = '2203' then Exit(True); // cerveja
  if Copy(N, 1, 4) = '2208' then Exit(True); // destilados
  if Copy(N, 1, 2) = '24' then Exit(True);   // cigarros
  if Copy(N, 1, 2) = '27' then Exit(True);   // combustíveis

  Result := False;
end;

class function TReformaHelper.PermiteIS(const ANCM: string; const AData: TDateTime): Boolean;
begin
  Result := (YearOf(AData) >= 2027) and NCMTemImpostoSeletivo(ANCM);
end;

end.

