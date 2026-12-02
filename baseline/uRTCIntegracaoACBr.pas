unit uRTCIntegracaoACBr;

{
  Ponte entre os grupos do XML (uRTCGrupos) e a árvore ACBrNFe do
  notafiscal_menu.

  O ACBr não tem fontes neste ambiente, então esta unit NÃO nomeia nenhum
  tipo do ACBr: as façades devolvem/aceitam apenas registros planos e tipos
  simples, e o menu faz as atribuições nos seus with (Det.add / Imposto /
  Total) exatamente como já fazia - só que com os valores vindos daqui,
  aplicando as regras de presença e as fórmulas do motor Java oficial.

  Uso em notafiscal_menu.pas (por item, dentro do loop de itens):
    LGrupos := RTC_GruposDoItem(LResultado, LUF, LData);
    RTC_AdicionarItem(LAcc, LGrupos, LResultado);
  ... e, depois do loop:
    LTotais := RTC_MontarTotais(LAcc, Total.ICMSTot.vNF);
}

interface

uses
  SysUtils, uRTCGrupos, uIntegracaoNFeReforma;

type
  { Mesma estrutura dos totalizadores do leiaute (IBSCBSTot/ISTot/vNFTot). }
  TRTCTotaisACBr = TRTCTotaisNota;

{ Groups de UM item (regras de presença + fórmulas do Java). }
function RTC_GruposDoItem(const AResultado: TIBSCBSNFe;
  const AUF: string; AData: TDateTime): TRTCItemGrupos;

{ Acumula no totalizador da nota só o emitido no item. }
procedure RTC_AdicionarItem(var AAcc: TRTCAccumuladorNota;
  const AGrupos: TRTCItemGrupos; const AResultado: TIBSCBSNFe);

{ Zera o acumulador da nota. }
procedure RTC_ZerarAcumulador(var AAcc: TRTCAccumuladorNota);

{ Totalizadores da nota (vNFTot = vNF + soma dos tributos dos itens). }
function RTC_MontarTotaisACBr(const AAcc: TRTCAccumuladorNota;
  AvNF: Currency): TRTCTotaisACBr;

implementation

function RTC_GruposDoItem(const AResultado: TIBSCBSNFe;
  const AUF: string; AData: TDateTime): TRTCItemGrupos;
begin
  Result := RTC_MontarGruposItem(AResultado, AUF, AData);
end;

procedure RTC_AdicionarItem(var AAcc: TRTCAccumuladorNota;
  const AGrupos: TRTCItemGrupos; const AResultado: TIBSCBSNFe);
begin
  RTC_AdicionarItem(AAcc, AGrupos, AResultado);
end;

procedure RTC_ZerarAcumulador(var AAcc: TRTCAccumuladorNota);
begin
  RTC_ZerarAcumulador(AAcc);
end;

function RTC_MontarTotaisACBr(const AAcc: TRTCAccumuladorNota;
  AvNF: Currency): TRTCTotaisACBr;
begin
  Result := RTC_MontarTotais(AAcc, AvNF);
end;

end.
