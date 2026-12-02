# Contrato de compatibilidade RFTrib

## Objetivo e limite

Este documento congela a API pública Delphi que a nova implementação em
`rftrib/src/` deve preservar. A baseline em `rftrib/baseline/` e os fontes
atuais são referências de leitura; esta etapa não os altera.

O contrato de entrada simplificada não garante paridade tributária por si só.
Ele define apenas os dados que o chamador pode fornecer hoje. O motor interno
pode derivar dados de cadastros e regras versionadas, mas não pode exigir novos
argumentos nem inventar fatos fiscais quando a entrada e os cadastros não os
contêm.

## API da calculadora

Em [uCalculadoraTributos.pas](../uCalculadoraTributos.pas#L133), o record
`TOperacaoInput` é o contrato completo já disponível. Seus campos são:

| Grupo | Campos existentes |
|---|---|
| Identificação/localidade | `NCM`, `Estado`, `Municipio`, `anoFatoGerador`, `tipoDocumento`, `DataOperacao` |
| Regime e atividade | `regimeTributario`, `cnae`, `faturamento`, `CRT`, `TpSimples`, `TipoOperacao` |
| Componentes de valor | `vProd`, `vFrete`, `vSeg`, `vOutro`, `vII`, `vIS`, `vDesc`, `vPIS`, `vCOFINS`, `vICMS`, `vICMSUFDest`, `vFCP`, `vFCPUFDest`, `vICMSMono`, `vISSQN` |
| Classificação e produto | `CST`, `CClassTrib`, `Quantidade`, `NBS`, `Tipo`, `Unidade` |
| Tratamentos | `PercentualReducao`, `PercentualDiferimento` |
| Alíquotas nominais opcionais | `AliquotaNominalCBS`, `AliquotaNominalIBSUF`, `AliquotaNominalIBSMun`, `AliquotaNominalISAdValorem`, `AliquotaNominalISAdRem` |

`CST` e `CClassTrib` são opcionais no record e podem ser resolvidos pelo
cadastro quando ausentes. A API simplificada mínima declarada em
[uCalculadoraTributos.pas](../uCalculadoraTributos.pas#L343) recebe sete
argumentos, nesta ordem: NCM, valor, CRT, tipo de Simples, UF, município e
data. Existem sete overloads de `CalcularTributosSimplificado`, com 7 a 13
argumentos; os adicionais são, em sequência, tipo de operação e alíquotas
nominais CBS, IBS-UF, IBS-Mun, IS ad valorem e IS ad rem. A entrada de
classificação explicita ou a entrada por CRT também está disponível em quatro
overloads de `CalcularTributosParaItem` ([declarações](../uCalculadoraTributos.pas#L434)).

Todas essas rotinas retornam `TTributosCompletos`. A forma de saída existente
([declaração](../uCalculadoraTributos.pas#L252)) contém resultado CBS/IBS,
resultado IS, total, regime informado e indicador `PossuiIS`. Os campos
internos de CBS/IBS incluem alíquotas e valores por esfera, base, origem e
destino, diferenciais, devoluções e créditos presumidos. O record existente
não deve ser reduzido ou substituído por um tipo incompatível.

## API de integração NF-e/NFC-e

`TIntegradorNFeReforma.CalcularNFeCompleto` mantém overloads posicionais para
uma base simples e para a base composta por produto, frete, seguro, outras
despesas, II e desconto. A forma legada de sete argumentos permanece válida:
NCM, UF, cidade, valor, operação, data e CFOP. Overloads avançados preservam
os parâmetros opcionais ao final para quantidade, CRT, tipo de documento,
ente governamental e flags de compra governamental, estorno e ajuste de
competência ([declarações](../uIntegracaoNFeReforma.pas#L473)).

`CalcularNFeCompletoComOpcoes` oferece as formas simples e composta, agrupando
os dados adicionais em `TNFeOpcoesAvancadas`
([declarações](../uIntegracaoNFeReforma.pas#L452)). O record atual contém
`CFOP`, `Quantidade`, `CRT`, `TpDoc`, `TipoEnteGov`, `CompraGov`,
`EstornoCredito` e `AjusteCompetencia`
([declaração](../uIntegracaoNFeReforma.pas#L75)). O resultado é o record
`TIBSCBSNFe`, que representa CST/cClassTrib, base, valores e grupos fiscais
([declaração](../uIntegracaoNFeReforma.pas#L144)).

## Chamadas de produção inventariadas

- [notafiscal_menu.pas](../notafiscal_menu.pas#L3000) e
  [nfe/notafiscal_menu.pas](../nfe/notafiscal_menu.pas#L3047) usam a forma
  composta de `CalcularNFeCompletoComOpcoes`.
- [uFormaPagamento.pas](../uFormaPagamento.pas#L6679) chama a forma de sete
  argumentos de `CalcularNFeCompleto`; há outro callsite no mesmo unit.
- [TesteCalculadora.dpr](../TesteCalculadora.dpr) exercita chamadas
  simplificadas, classificações explícitas, CRTs e tipos de operação;
  [TesteCompletoReforma.pas](../TesteCompletoReforma.pas#L345) também chama
  `CalcularNFeCompleto`. Os demais consoles atuais cobrem expressão, NFS-e,
  pedágio e bateria, sem chamadas diretas a essas APIs nos arquivos de entrada.
  Esses testes caracterizam o comportamento Delphi atual; seus resultados não
  são automaticamente resultados-oráculo Java.

Os menus NF-e ainda não recebem dados reais para compra governamental, ente,
estorno ou ajuste de competência. O menu raiz registra esses campos como
placeholders e mantém as flags desativadas; `teUniao` é apenas um valor
inicial válido, não evidência de que a operação seja uma compra da União
([trecho](../notafiscal_menu.pas#L2980)). A nova implementação não deve
ativar tais regras nem preencher fatos fiscais fictícios.

## Invariantes para implementação

1. Manter nomes, tipos, ordem, defaults e overloads existentes; chamadas
   atuais devem continuar compilando sem alterações nos chamadores.
2. Construir qualquer entrada interna mais rica por adaptador, preservando
   os DTOs e os resultados públicos atuais.
3. Usar somente informação fornecida ou resolvida por cadastros/regras
   verificáveis. Ausência de dado obrigatório deve produzir erro explícito,
   não zero, regime presumido ou valor fiscal inventado.
4. Preservar os records de saída para que menus, persistência e integração
   fiscal continuem consumindo os mesmos campos.
5. Tratar os resultados dos testes Delphi existentes como caracterização,
   não como garantia de paridade oficial; comparar com fixtures Java
   independentes antes de substituir qualquer cálculo.

## Lacunas para resolver antes do motor

- A API mínima não recebe `tpRegimeIBSCBS`, `cAtivSN` nem `tpRBSN`
  explicitamente. A fase de regras precisa comprovar se cada valor pode ser
  derivado do cadastro ou se uma chamada simplificada deve falhar com
  diagnóstico claro.
- Campos como tipo de documento, faturamento, CST/cClassTrib e alíquotas
  nominais só estão disponíveis nas formas mais completas do record/overloads;
  os adaptadores mínimos não podem tratá-los como se tivessem sido informados.
- As fixtures precisam distinguir o resultado implementado pelo Java
  upstream do comportamento desejado pela legislação quando forem diferentes
  ou estiverem sem implementação no upstream.
