unit uRTCGrupos;

{
  Grupos do XML da Reforma Tributária (CBS/IBS/IS) - paridade com o motor
  oficial Java (SERPRO RTC).

  Referências Java (código-fonte-backend):
    - CalculoCbsIbsService.java  (getIBSCBS, getGIBSCBS, getIBSUF, getIBSMun,
      getCbs, getMonofasia, getCompraGovernamental)
    - CalculoTributoService.java (calcular)
    - Grupos do leiaute: TTribNFe, TCIBS, TTribRegular, TTribCompraGov,
      TIS, TMonofasia, TIBSCBSMonoTot

  Regras de presença implementadas aqui (mesmas do Java):
    * gIBSCBS     : o CST exige o grupo (SITUACAO_TRIBUTARIA.SITR_IND_GIBSCBS
                    = 1) e a operação não é monofásica;
    * gIBSCBSMono : o CST é monofásico (SITR_IND_GIBSCBSMONO = 1);
    * gTribRegular: dados de tributação regular do item;
    * gTribCompraGov: dados de compra governamental (fase futura - sempre
      omitido por enquanto);
    * gDevTrib, gTransfCred, gAjusteCompet, gEstornoCred, gCredPresOper,
      gCredPresIBSZFM: o Java devolve null (stubs) - os grupos NÃO existem
      aqui e não entram no XML.

  As flags de presença (TemCalculoIBSCBS, TemMonofasia, TemReducao,
  TemDiferimento, TemTribRegular, TemCompraGov) são resolvidas por
  uIntegracaoNFeReforma a partir da SITUACAO_TRIBUTARIA do CST (flags
  SITR_IND_*) e dos dados do item - nunca por heurística de prefixo de
  cClassTrib.

  Esta unit é pura (nenhum tipo do ACBr): o menu atribui os campos da
  árvore ACBr a partir dos registros daqui.
}

interface

uses
  SysUtils, DateUtils, Math, uIntegracaoNFeReforma;

type
  { TDif.java: pDif + vDif }
  TRTCDiferimento = record
    pDif: Currency;
    vDif: Currency;
  end;

  { TRed.java: pRedAliq + pAliqEfet }
  TRTCReducao = record
    pRedAliq: Currency;
    pAliqEfet: Currency;
  end;

  { GIBSUF/GIBSMun/GCBS: pX, gDif?, gDevTrib?(null no Java), gRed?, vX }
  TRTCIBSUF = record
    TemDif: Boolean;
    TemRed: Boolean;
    pIBSUF: Currency;
    vIBSUF: Currency;
    gDif: TRTCDiferimento;
    gRed: TRTCReducao;
  end;

  TRTCIBSMun = record
    TemDif: Boolean;
    TemRed: Boolean;
    pIBSMun: Currency;
    vIBSMun: Currency;
    gDif: TRTCDiferimento;
    gRed: TRTCReducao;
  end;

  TRTCCBS = record
    TemDif: Boolean;
    TemRed: Boolean;
    pCBS: Currency;
    vCBS: Currency;
    gDif: TRTCDiferimento;
    gRed: TRTCReducao;
  end;

  { TTribRegular: CSTReg, cClassTribReg + 6 campos }
  TRTCTribRegular = record
    Tem: Boolean;
    CSTReg: string;
    cClassTribReg: string;
    pAliqEfetRegIBSUF: Currency;
    vTribRegIBSUF: Currency;
    pAliqEfetRegIBSMun: Currency;
    vTribRegIBSMun: Currency;
    pAliqEfetRegCBS: Currency;
    vTribRegCBS: Currency;
  end;

  { TTribCompraGov: sempre omitido em F7 (sem entrada de compra governamental) }
  TRTCCompraGov = record
    Tem: Boolean;
    pAliqIBSUF: Currency;
    vTribIBSUF: Currency;
    pAliqIBSMun: Currency;
    vTribIBSMun: Currency;
    pAliqCBS: Currency;
    vTribCBS: Currency;
  end;

  { TMonofasia: 4 etapas + vTot (fórmulas do Java) }
  TRTCMonoPadrao = record
    qBCMono: Currency;
    adRemIBS: Currency;
    adRemCBS: Currency;
    vIBSMono: Currency;
    vCBSMono: Currency;
  end;

  TRTCMonoReten = record
    qBCMonoReten: Currency;
    adRemIBSReten: Currency;
    adRemCBSReten: Currency;
    vIBSMonoReten: Currency;
    vCBSMonoReten: Currency;
  end;

  TRTCMonoRet = record
    qBCMonoRet: Currency;
    adRemIBSRet: Currency;
    adRemCBSRet: Currency;
    vIBSMonoRet: Currency;
    vCBSMonoRet: Currency;
  end;

  TRTCMonoDif = record
    pDifIBS: Currency;
    vIBSMonoDif: Currency;
    pDifCBS: Currency;
    vCBSMonoDif: Currency;
  end;

  TRTCMono = record
    gMonoPadrao: TRTCMonoPadrao;
    gMonoReten: TRTCMonoReten;
    gMonoRet: TRTCMonoRet;
    gMonoDif: TRTCMonoDif;
    vTotIBSMonoItem: Currency;
    vTotCBSMonoItem: Currency;
  end;

  { TIS (Imposto.ISel do item) }
  TRTCGrupoIS = record
    CSTIS: string;
    cClassTribIS: string;
    vBCIS: Currency;
    pIS: Currency;
    pISEspec: Currency;
    uTrib: string;
    qTrib: Currency;
    vIS: Currency;
  end;

  { Grupos de UM item, já com as regras de presença do Java aplicadas }
  TRTCItemGrupos = record
    TemIBSCBS: Boolean;
    vBC: Currency;
    vIBS: Currency;
    gIBSUF: TRTCIBSUF;
    gIBSMun: TRTCIBSMun;
    gCBS: TRTCCBS;
    gTribRegular: TRTCTribRegular;
    gTribCompraGov: TRTCCompraGov;
    TemMono: Boolean;
    Mono: TRTCMono;
    TemIS: Boolean;
    GrupoIS: TRTCGrupoIS;
  end;

  { Acumulador por NOTA (D19): só o que foi efetivamente emitido em cada
    item entra aqui; os totalizadores são a soma dos itens. }
  TRTCAccumuladorNota = record
    TemAlgumIBSCBS: Boolean;
    TemAlgumMono: Boolean;
    TemAlgumIS: Boolean;
    vBCIBSCBS: Currency;
    vIBSUF: Currency;
    vIBSMun: Currency;
    vIBS: Currency;
    vCBS: Currency;
    vDifIBSUF: Currency;
    vDevTribIBSUF: Currency;   { gDevTrib: Java emite quando populado (devolução); soma dos itens }
    vDifIBSMun: Currency;
    vDevTribIBSMun: Currency;
    vDifCBS: Currency;
    vDevTribCBS: Currency;
    vCredPresIBS: Currency;    { gCredPresOper é stub null no Java: sempre 0 }
    vCredPresCondSusIBS: Currency;
    vCredPresCBS: Currency;
    vCredPresCondSusCBS: Currency;
    vIBSMono: Currency;
    vCBSMono: Currency;
    vIBSMonoReten: Currency;
    vCBSMonoReten: Currency;
    vIBSMonoRet: Currency;
    vCBSMonoRet: Currency;
    vIS: Currency;
    TotalTributos: Currency;
  end;

  { Totalizadores da nota no formato das folhas do leiaute
    (Total.IBSCBSTot + Total.ISTot + vNFTot) }
  TRTCTotaisNota = record
    TemIBS: Boolean;            { gIBS do total: anulável no Java }
    vBCIBSCBS: Currency;
    vIBSUF: Currency;
    vDevTribIBSUF: Currency;
    vDifIBSUF: Currency;
    vIBSMun: Currency;
    vDevTribIBSMun: Currency;
    vDifIBSMun: Currency;
    vIBS: Currency;
    vCredPres: Currency;
    vCredPresCondSus: Currency;
    vCBS: Currency;
    vDevTribCBS: Currency;
    vDifCBS: Currency;
    vCredPresCBS: Currency;
    vCredPresCondSusCBS: Currency;
    vIBSMono: Currency;
    vCBSMono: Currency;
    vIBSMonoReten: Currency;
    vCBSMonoReten: Currency;
    vIBSMonoRet: Currency;
    vCBSMonoRet: Currency;
    TemISTot: Boolean;
    vIS: Currency;
    vNFTot: Currency;
  end;

{ Presença do gIBSCBS: flag de banco do CST (SITR_IND_GIBSCBS) e não
  monofasia (regra do Java: getIBSCBS devolve null quando monofasia != null). }
function RTC_TemGrupoIBSCBS(const AResultado: TIBSCBSNFe): Boolean;

{ Monta os grupos de UM item aplicando TODAS as regras de presença e de
  cálculo do Java (vBC, vIBS = vIBSUF + vIBSMun, vTot da monofasia, etc.). }
function RTC_MontarGruposItem(const AResultado: TIBSCBSNFe;
  const AUF: string; AData: TDateTime): TRTCItemGrupos;

{ Zera o acumulador da nota. }
procedure RTC_ZerarAcumulador(var AAcc: TRTCAccumuladorNota);

{ Acumula no totalizador da nota SÓ o que foi efetivamente emitido no item. }
procedure RTC_AdicionarItem(var AAcc: TRTCAccumuladorNota;
  const AGrupos: TRTCItemGrupos; const AResultado: TIBSCBSNFe);

{ Monta os totalizadores da nota (regras do ROC do Java: gIBS/gEstornoCred
  anuláveis - só quando algum item emitiu; gCBS/gMono sempre presentes,
  zerados quando não há dados; gDevTrib = soma dos itens (Java emite quando
  populado); gCredPres = 0 (stub null); vNFTot = vNF + tributos). }
function RTC_MontarTotais(const AAcc: TRTCAccumuladorNota;
  AvNF: Currency): TRTCTotaisNota;

implementation

function RTC_TemGrupoIBSCBS(const AResultado: TIBSCBSNFe): Boolean;
begin
  Result := AResultado.TemCalculoIBSCBS and not AResultado.TemMonofasia;
end;

function RTC_MontarGruposItem(const AResultado: TIBSCBSNFe;
  const AUF: string; AData: TDateTime): TRTCItemGrupos;
var
  LRedObrigatoria: Boolean;
  LCSTReg: string;
  LClassTribReg: string;
begin
  Result := Default(TRTCItemGrupos);

  { Redução obrigatória por lei (cClassTrib 200003 + AC a partir de 2026),
    mantida da regra já validada nas fases anteriores. }
  LRedObrigatoria := (AResultado.cClassTrib = '200003') and (AUF = 'AC') and
    (YearOf(AData) >= 2026);

  { ===== gIS (Imposto.ISel) ===== }
  Result.TemIS := AResultado.TemIS;
  if Result.TemIS then
  begin
    Result.GrupoIS.CSTIS := AResultado.CSTIS;
    Result.GrupoIS.cClassTribIS := AResultado.cClassTribIS;
    Result.GrupoIS.vBCIS := AResultado.vBCIS;
    Result.GrupoIS.pIS := AResultado.AliquotaIS;
    { pISEspec = alíquota específica (ad rem) do IS, paridade com o
      mapeamento anterior do menu (Imposto.ISel.adRemIS). }
    Result.GrupoIS.pISEspec := AResultado.AliquotaISAdRem;
    Result.GrupoIS.uTrib := AResultado.uTribIS;
    Result.GrupoIS.qTrib := AResultado.qTribIS;
    Result.GrupoIS.vIS := AResultado.ValorIS;
  end;

  { ===== gIBSCBSMono (Java: monofasia != null -> gIBSCBS := null) ===== }
  if AResultado.TemMonofasia then
  begin
    Result.TemMono := True;
    with AResultado.grupoMonofasia do
    begin
      Result.Mono.gMonoPadrao.qBCMono := tributoMonofasico.quantidade;
      Result.Mono.gMonoPadrao.adRemIBS := tributoMonofasico.aliquotaAdRem;
      Result.Mono.gMonoPadrao.adRemCBS := tributoMonofasico.aliquotaAdRem;
      Result.Mono.gMonoPadrao.vIBSMono := tributoMonofasico.valor;
      Result.Mono.gMonoPadrao.vCBSMono := tributoMonofasico.valor;

      Result.Mono.gMonoReten.qBCMonoReten := tributoSujeitoRetencao.quantidade;
      Result.Mono.gMonoReten.adRemIBSReten := tributoSujeitoRetencao.aliquotaAdRem;
      Result.Mono.gMonoReten.adRemCBSReten := tributoSujeitoRetencao.aliquotaAdRem;
      Result.Mono.gMonoReten.vIBSMonoReten := tributoSujeitoRetencao.valor;
      Result.Mono.gMonoReten.vCBSMonoReten := tributoSujeitoRetencao.valor;

      Result.Mono.gMonoRet.qBCMonoRet := tributoRetido.quantidade;
      Result.Mono.gMonoRet.adRemIBSRet := tributoRetido.aliquotaAdRem;
      Result.Mono.gMonoRet.adRemCBSRet := tributoRetido.aliquotaAdRem;
      Result.Mono.gMonoRet.vIBSMonoRet := tributoRetido.valor;
      Result.Mono.gMonoRet.vCBSMonoRet := tributoRetido.valor;

      if tributoDiferido.valor <> 0 then
      begin
        Result.Mono.gMonoDif.pDifIBS := AResultado.pDifIBSUF;
        Result.Mono.gMonoDif.vIBSMonoDif := tributoDiferido.valor;
        Result.Mono.gMonoDif.pDifCBS := AResultado.pDifCBS;
        Result.Mono.gMonoDif.vCBSMonoDif := tributoDiferido.valor;
      end;
    end;
    { Fórmulas do Java: vTot = etapa + retenção - diferido }
    Result.Mono.vTotIBSMonoItem := RoundTo(
      Result.Mono.gMonoPadrao.vIBSMono + Result.Mono.gMonoReten.vIBSMonoReten -
      Result.Mono.gMonoDif.vIBSMonoDif, -2);
    Result.Mono.vTotCBSMonoItem := RoundTo(
      Result.Mono.gMonoPadrao.vCBSMono + Result.Mono.gMonoReten.vCBSMonoReten -
      Result.Mono.gMonoDif.vCBSMonoDif, -2);
  end
  else
  begin
    { ===== gIBSCBS (só quando o CST exige o grupo) ===== }
    if RTC_TemGrupoIBSCBS(AResultado) then
    begin
      Result.TemIBSCBS := True;
      Result.vBC := AResultado.vBC;

      { IBS-UF }
      Result.gIBSUF.pIBSUF := AResultado.AliquotaIBSUF;
      Result.gIBSUF.vIBSUF := AResultado.ValorIBSUF;
      if AResultado.TemDiferimento and
         ((AResultado.pDifIBSUF <> 0) or (AResultado.vDif_DifIBSUF <> 0)) then
      begin
        Result.gIBSUF.TemDif := True;
        Result.gIBSUF.gDif.pDif := AResultado.pDifIBSUF;
        Result.gIBSUF.gDif.vDif := AResultado.vDif_DifIBSUF;
      end;
      if (AResultado.TemReducao or LRedObrigatoria) and
         (AResultado.pRedAliqIBSUF > 0) then
      begin
        Result.gIBSUF.TemRed := True;
        Result.gIBSUF.gRed.pRedAliq := AResultado.pRedAliqIBSUF;
        if (AResultado.cClassTrib = '200003') and (AUF = 'AC') then
          Result.gIBSUF.gRed.pAliqEfet := 0
        else if AResultado.pAliqEfetIBSUF > 0 then
          Result.gIBSUF.gRed.pAliqEfet := AResultado.pAliqEfetIBSUF
        else
          Result.gIBSUF.gRed.pAliqEfet := AResultado.AliquotaIBSUF;
      end;

      { IBS-Município }
      Result.gIBSMun.pIBSMun := AResultado.AliquotaIBSMun;
      Result.gIBSMun.vIBSMun := AResultado.ValorIBSMun;
      if AResultado.TemDiferimento and
         ((AResultado.pDifIBSMun <> 0) or (AResultado.vDif_DifIBSMun <> 0)) then
      begin
        Result.gIBSMun.TemDif := True;
        Result.gIBSMun.gDif.pDif := AResultado.pDifIBSMun;
        Result.gIBSMun.gDif.vDif := AResultado.vDif_DifIBSMun;
      end;
      if (AResultado.TemReducao or LRedObrigatoria) and
         (AResultado.pRedAliqIBSMun > 0) then
      begin
        Result.gIBSMun.TemRed := True;
        Result.gIBSMun.gRed.pRedAliq := AResultado.pRedAliqIBSMun;
        if (AResultado.cClassTrib = '200003') and (AUF = 'AC') then
          Result.gIBSMun.gRed.pAliqEfet := 0
        else if AResultado.pAliqEfetIBSMun > 0 then
          Result.gIBSMun.gRed.pAliqEfet := AResultado.pAliqEfetIBSMun
        else
          Result.gIBSMun.gRed.pAliqEfet := AResultado.AliquotaIBSMun;
      end;

      { Total do IBS do item (Java: vIBS = vIBSUF + vIBSMun) }
      Result.vIBS := AResultado.ValorIBSUF + AResultado.ValorIBSMun;

      { CBS }
      Result.gCBS.pCBS := AResultado.AliquotaCBS;
      Result.gCBS.vCBS := AResultado.ValorCBS;
      if AResultado.TemDiferimento and
         ((AResultado.pDifCBS <> 0) or (AResultado.vDifCBS_Diferido <> 0)) then
      begin
        Result.gCBS.TemDif := True;
        Result.gCBS.gDif.pDif := AResultado.pDifCBS;
        Result.gCBS.gDif.vDif := AResultado.vDifCBS_Diferido;
      end;
      if (AResultado.TemReducao or LRedObrigatoria) and
         (AResultado.pRedAliqCBS > 0) then
      begin
        Result.gCBS.TemRed := True;
        Result.gCBS.gRed.pRedAliq := AResultado.pRedAliqCBS;
        if (AResultado.cClassTrib = '200003') and (AUF = 'AC') then
          Result.gCBS.gRed.pAliqEfet := 0
        else if AResultado.pAliqEfetCBS > 0 then
          Result.gCBS.gRed.pAliqEfet := AResultado.pAliqEfetCBS
        else
          Result.gCBS.gRed.pAliqEfet := AResultado.AliquotaCBS;
      end;

      { gTribRegular (Java: emitido quando temTributacaoRegular; CSTReg/
        cClassTribReg vêm do primeiro tributo com tributação regular) }
      if AResultado.TemTribRegular then
      begin
        Result.gTribRegular.Tem := True;
        LCSTReg := '';
        LClassTribReg := '';
        if AResultado.tributacaoRegularCBS.cst <> '' then
        begin
          LCSTReg := AResultado.tributacaoRegularCBS.cst;
          LClassTribReg := AResultado.tributacaoRegularCBS.cClassTrib;
        end
        else if AResultado.tributacaoRegularIBSUF.cst <> '' then
        begin
          LCSTReg := AResultado.tributacaoRegularIBSUF.cst;
          LClassTribReg := AResultado.tributacaoRegularIBSUF.cClassTrib;
        end
        else if AResultado.tributacaoRegularIBSMun.cst <> '' then
        begin
          LCSTReg := AResultado.tributacaoRegularIBSMun.cst;
          LClassTribReg := AResultado.tributacaoRegularIBSMun.cClassTrib;
        end;
        Result.gTribRegular.CSTReg := LCSTReg;
        Result.gTribRegular.cClassTribReg := LClassTribReg;
        Result.gTribRegular.pAliqEfetRegIBSUF :=
          AResultado.tributacaoRegularIBSUF.aliquotaEfetiva;
        Result.gTribRegular.vTribRegIBSUF :=
          AResultado.tributacaoRegularIBSUF.tributoDevido;
        Result.gTribRegular.pAliqEfetRegIBSMun :=
          AResultado.tributacaoRegularIBSMun.aliquotaEfetiva;
        Result.gTribRegular.vTribRegIBSMun :=
          AResultado.tributacaoRegularIBSMun.tributoDevido;
        Result.gTribRegular.pAliqEfetRegCBS :=
          AResultado.tributacaoRegularCBS.aliquotaEfetiva;
        Result.gTribRegular.vTribRegCBS :=
          AResultado.tributacaoRegularCBS.tributoDevido;
      end;

      { gTribCompraGov: só quando há compra governamental informada
        (temCompraGovernamental exige os três tributos; sem entrada em F7
        o grupo é sempre omitido - o Java também não o emite). }
      Result.gTribCompraGov.Tem := AResultado.TemCompraGov;
      if Result.gTribCompraGov.Tem then
      begin
        Result.gTribCompraGov.pAliqIBSUF := AResultado.AliquotaIBSUF;
        Result.gTribCompraGov.vTribIBSUF := AResultado.ValorIBSUF;
        Result.gTribCompraGov.pAliqIBSMun := AResultado.AliquotaIBSMun;
        Result.gTribCompraGov.vTribIBSMun := AResultado.ValorIBSMun;
        Result.gTribCompraGov.pAliqCBS := AResultado.AliquotaCBS;
        Result.gTribCompraGov.vTribCBS := AResultado.ValorCBS;
        { Java: com tributação regular, compraGovernamental.zerarValores() }
        if AResultado.TemTribRegular then
        begin
          Result.gTribCompraGov.pAliqIBSUF := 0;
          Result.gTribCompraGov.vTribIBSUF := 0;
          Result.gTribCompraGov.pAliqIBSMun := 0;
          Result.gTribCompraGov.vTribIBSMun := 0;
          Result.gTribCompraGov.pAliqCBS := 0;
          Result.gTribCompraGov.vTribCBS := 0;
        end;
      end;
    end;
  end;
end;

procedure RTC_ZerarAcumulador(var AAcc: TRTCAccumuladorNota);
begin
  AAcc := Default(TRTCAccumuladorNota);
end;

procedure RTC_AdicionarItem(var AAcc: TRTCAccumuladorNota;
  const AGrupos: TRTCItemGrupos; const AResultado: TIBSCBSNFe);
begin
  { SOMA o que foi efetivamente emitido no item (paridade: totais =
    soma dos itens; grupos omitidos não entram no totalizador). }
  if AGrupos.TemIBSCBS then
  begin
    AAcc.TemAlgumIBSCBS := True;
    AAcc.vBCIBSCBS := AAcc.vBCIBSCBS + AGrupos.vBC;
    AAcc.vIBSUF := AAcc.vIBSUF + AGrupos.gIBSUF.vIBSUF;
    AAcc.vIBSMun := AAcc.vIBSMun + AGrupos.gIBSMun.vIBSMun;
    AAcc.vIBS := AAcc.vIBS + AGrupos.vIBS;
    AAcc.vCBS := AAcc.vCBS + AGrupos.gCBS.vCBS;
    if AGrupos.gIBSUF.TemDif then
      AAcc.vDifIBSUF := AAcc.vDifIBSUF + AGrupos.gIBSUF.gDif.vDif;
    if AGrupos.gIBSMun.TemDif then
      AAcc.vDifIBSMun := AAcc.vDifIBSMun + AGrupos.gIBSMun.gDif.vDif;
    if AGrupos.gCBS.TemDif then
      AAcc.vDifCBS := AAcc.vDifCBS + AGrupos.gCBS.gDif.vDif;
    { gDevTrib: Java emite quando populado (devolução) - soma dos itens;
      gCredPresOper: stub null no Java - sempre 0 }
    AAcc.vDevTribIBSUF := AAcc.vDevTribIBSUF + AResultado.vDevTribIBSUF;
    AAcc.vDevTribIBSMun := AAcc.vDevTribIBSMun + AResultado.vDevTribIBSMun;
    AAcc.vDevTribCBS := AAcc.vDevTribCBS + AResultado.vDevTribCBS;
  end;

  if AGrupos.TemMono then
  begin
    AAcc.TemAlgumMono := True;
    AAcc.vIBSMono := AAcc.vIBSMono + AGrupos.Mono.gMonoPadrao.vIBSMono;
    AAcc.vCBSMono := AAcc.vCBSMono + AGrupos.Mono.gMonoPadrao.vCBSMono;
    AAcc.vIBSMonoReten := AAcc.vIBSMonoReten + AGrupos.Mono.gMonoReten.vIBSMonoReten;
    AAcc.vCBSMonoReten := AAcc.vCBSMonoReten + AGrupos.Mono.gMonoReten.vCBSMonoReten;
    AAcc.vIBSMonoRet := AAcc.vIBSMonoRet + AGrupos.Mono.gMonoRet.vIBSMonoRet;
    AAcc.vCBSMonoRet := AAcc.vCBSMonoRet + AGrupos.Mono.gMonoRet.vCBSMonoRet;
  end;

  if AGrupos.TemIS then
  begin
    AAcc.TemAlgumIS := True;
    AAcc.vIS := AAcc.vIS + AGrupos.GrupoIS.vIS;
  end;

  AAcc.TotalTributos := AAcc.TotalTributos + AResultado.TotalTributos;
end;

function RTC_MontarTotais(const AAcc: TRTCAccumuladorNota;
  AvNF: Currency): TRTCTotaisNota;
begin
  Result := Default(TRTCTotaisNota);

  { vBCIBSCBS: soma das bases dos itens com gIBSCBS (sempre emitido no ROC) }
  Result.vBCIBSCBS := AAcc.vBCIBSCBS;

  { gIBS do total: anulável no Java - só quando algum item emitiu }
  if AAcc.TemAlgumIBSCBS then
  begin
    Result.TemIBS := True;
    Result.vIBSUF := AAcc.vIBSUF;
    Result.vDevTribIBSUF := AAcc.vDevTribIBSUF;
    Result.vDifIBSUF := AAcc.vDifIBSUF;
    Result.vIBSMun := AAcc.vIBSMun;
    Result.vDevTribIBSMun := AAcc.vDevTribIBSMun;
    Result.vDifIBSMun := AAcc.vDifIBSMun;
    Result.vIBS := AAcc.vIBS;
    Result.vCredPres := 0;       { gCredPresOper: stub null no Java }
    Result.vCredPresCondSus := 0;
  end;

  { gCBS do total: sempre presente no Java, zerado quando não há dados }
  Result.vCBS := AAcc.vCBS;
  Result.vDevTribCBS := AAcc.vDevTribCBS;
  Result.vDifCBS := AAcc.vDifCBS;
  Result.vCredPresCBS := 0;
  Result.vCredPresCondSusCBS := 0;

  { gMono do total: sempre presente no Java, zerado quando não há dados }
  Result.vIBSMono := AAcc.vIBSMono;
  Result.vCBSMono := AAcc.vCBSMono;
  Result.vIBSMonoReten := AAcc.vIBSMonoReten;
  Result.vCBSMonoReten := AAcc.vCBSMonoReten;
  Result.vIBSMonoRet := AAcc.vIBSMonoRet;
  Result.vCBSMonoRet := AAcc.vCBSMonoRet;

  { gEstornoCred do total: anulável e o item nunca emite (stub null) }

  { ISTot.vIS }
  Result.TemISTot := AAcc.TemAlgumIS;
  Result.vIS := AAcc.vIS;

  { vNFTot = vNF + soma dos tributos dos itens }
  Result.vNFTot := AvNF + AAcc.TotalTributos;
end;

end.
