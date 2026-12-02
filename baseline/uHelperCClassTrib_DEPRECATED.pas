unit uHelperCClassTrib;

interface

type
  TCClassTribGrupo = (
    ctNormal,              // 00xxxx
    ctAliquotaZero,        // 01xxxx
    ctIsencao,             // 02xxxx
    ctImunidade,           // 03xxxx
    ctTratamentoEspecifico,// 20xxxx
    ctMonofasico,          // 62xxxx
    ctTransfCredito,       // 80xxxx
    ctCredPresZFM,         // 81xxxx
    ctDesconhecido
  );

  TCClassTribHelper = class
  public
    class function GetGrupo(const ACClassTrib: string): TCClassTribGrupo;

    { Regras principais }
    class function PermiteIBSCBS(const ACClassTrib: string): Boolean;
    class function PermiteReducao(const ACClassTrib: string): Boolean;
    class function ExigeReducao(const ACClassTrib: string): Boolean;

    class function PermiteTributacaoRegular(const ACClassTrib: string): Boolean;
    class function PermiteMonofasia(const ACClassTrib: string): Boolean;
    class function PermiteTransfCredito(const ACClassTrib: string): Boolean;
    class function PermiteCredPresZFM(const ACClassTrib: string): Boolean;
  end;

implementation

uses System.SysUtils;

class function TCClassTribHelper.GetGrupo(const ACClassTrib: string): TCClassTribGrupo;
var
  Prefixo: string;
begin
  if Length(ACClassTrib) < 2 then
    Exit(ctDesconhecido);

  Prefixo := Copy(ACClassTrib, 1, 2);

  if Prefixo = '00' then Exit(ctNormal);
  if Prefixo = '01' then Exit(ctAliquotaZero);
  if Prefixo = '02' then Exit(ctIsencao);
  if Prefixo = '03' then Exit(ctImunidade);
  if Prefixo = '20' then Exit(ctTratamentoEspecifico);
  if Prefixo = '62' then Exit(ctMonofasico);
  if Prefixo = '80' then Exit(ctTransfCredito);
  if Prefixo = '81' then Exit(ctCredPresZFM);

  Result := ctDesconhecido;
end;

{ ===== IBS / CBS ===== }

class function TCClassTribHelper.PermiteIBSCBS(const ACClassTrib: string): Boolean;
begin
  Result := GetGrupo(ACClassTrib) in [
    ctNormal,
    ctTratamentoEspecifico
  ];
end;

class function TCClassTribHelper.PermiteReducao(const ACClassTrib: string): Boolean;
begin
  Result := GetGrupo(ACClassTrib) in [
    ctTratamentoEspecifico
  ];
end;

class function TCClassTribHelper.ExigeReducao(const ACClassTrib: string): Boolean;
begin
  Result := GetGrupo(ACClassTrib) = ctTratamentoEspecifico;
end;

class function TCClassTribHelper.PermiteTributacaoRegular(
  const ACClassTrib: string
): Boolean;
begin
  // ⚠️ REGRA IMPORTANTE (sua rejeição atual vem daqui)
  Result := GetGrupo(ACClassTrib) in [
    ctNormal
  ];
end;

{ ===== Grupos especiais ===== }

class function TCClassTribHelper.PermiteMonofasia(
  const ACClassTrib: string
): Boolean;
begin
  Result := GetGrupo(ACClassTrib) = ctMonofasico;
end;

class function TCClassTribHelper.PermiteTransfCredito(
  const ACClassTrib: string
): Boolean;
begin
  Result := GetGrupo(ACClassTrib) = ctTransfCredito;
end;

class function TCClassTribHelper.PermiteCredPresZFM(
  const ACClassTrib: string
): Boolean;
begin
  Result := GetGrupo(ACClassTrib) = ctCredPresZFM;
end;

end.

