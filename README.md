# RFTrib Delphi — estado da implementação

## Status

Esta pasta contém a implementação isolada RFTrib em Delphi. **Ainda não está liberada para produção nem representa paridade completa.** O contrato de entrada legado não foi alterado, e os fontes Java não foram modificados nesta etapa.

Estado do plano: 13/21 tarefas concluídas, 2 em andamento, 2 bloqueadas (T015/T016) e 4 pendentes (T018–T021). Concluídos no escopo verificado: T001–T008, T011–T014 e T017. T009 e T010 permanecem parciais. Este documento registra o estado conhecido; não substitui os gates pendentes da T021.

## Regras cobertas e evidências

- Classificação/CST, alíquotas e vigência consultados por código e tributo.
- Lookup exato de NCM para `cClassTrib`; ausência e ambiguidade são erros explícitos.
- Redução resolvida pela classificação, tributo e vigência, com validação da permissão e da faixa de 0 a 100%.
- Diferimento resolvido pelas expressões vigentes da base; o cálculo expõe `pDif` e `vDif` por tributo e falha se a expressão exigir variável indisponível.
- Cálculo por item, agregação CBS/IBS/IS, preservação dos grupos publicados e persistência transacional por documento/item, incluindo grupos ausentes como `NULL`.
- `TesteRFTRIBClassificacao`, `TesteRFTRIBRegimeRegular`, `TesteRFTRIBSaida` e `TesteRFTRIBPersistencia` compilaram e passaram no Delphi 11 Win32 (DCC32 35.0). A classificação foi exercitada contra `calculadora.db` V0066 em modo somente leitura e o hash foi confirmado antes/depois; a persistência usou FireDAC/SQLite. O DDL foi verificado em SQLite, não em Firebird.

T009 ainda não cobre monofasia, desoneração, compra governamental integrada nem todos os casos de IS. T010 não teve o DDL executado em Firebird. Não há fachada simplificada ligada à API de produção; portanto, os testes de unidades não provam paridade end-to-end.

A política confirmada para NCM com múltiplas classificações é falhar explicitamente e exigir `cClassTrib` resolvida pelo chamador. A sobrecarga posicional simplificada não recebe esse campo; logo, não pode calcular esses NCMs sem uma fonte de classificação já resolvida, e nenhuma assinatura foi ampliada.

Para permitir regressões sem o cadastro real, [simulated_cnae_activity.json](tests/fixtures/simulated_cnae_activity.json) contém apenas identificadores `SIMULADO-*`. `TesteRFTRIBRegime.dpr` consome o arquivo exclusivamente no teste para cobrir atividade válida, ausente e CNAE sem mapeamento. O fixture exige `simulationOnly: true`; nenhum código de produção o consulta e ele não serve como regra fiscal.

## Bases e hashes

| Artefato | Versão/origem | SHA-256 |
|---|---|---|
| `calculadora.db` na raiz | V0066; leitura somente | `1c6c640677c2fbc0260ad2d11bdfd9e44a5d569890e7fe4aeb3cb0487e16bc4f` |
| Base congelada das fixtures | Flyway v0074, checkout oficial isolado; não substitui a base V0066 acima | `4422794644e440c488fdc899449d72b7f5618583b1ef375c3dd35361e710e80d` |
| Entrada `backend_varios_itens_2027.json` | Fixture congelada | `49a98aef16f35443a4a78bcb5f727d4ab8f41b739ddd520515f719fccad8024f` |
| Saída `backend_varios_itens_2027.json` | Fixture congelada | `8dfd534873c1d201447d8621dba0a889427bbff1db16d3dd836734c4046533d0` |
| `simulated_cnae_activity.json` | Dados sintéticos, exclusivos de teste | `557016385d1f46bc7c6f8b47a7d416bc01815743272d9ec2dd4a9a907673999d` |
| `create_rftrib_nfe_item_firebird.sql` | Schema isolado atual, 43 colunas | `f710a5967eee65628593851963d4cdd2cdac9e297495b6f637037b442f6f26af` |

O inventário das fixtures, commits de origem e hashes adicionais está em [`tests/fixtures/cases.json`](tests/fixtures/cases.json). A versão funcional não identifica sozinha o conteúdo da base; comparar também o hash.

## Dependências e gates pendentes

- Validado apenas com Delphi 11 Win32 / DCC32 35.0 e FireDAC SQLite.
- Delphi 10.2–10.4 e o ambiente Smart_System/ACBr para compilação e validação XML não estão disponíveis nesta sessão; o usuário informou que pode fornecer acesso/instruções, ainda pendentes.
- Firebird `isql`/servidor não está disponível; a criação real da tabela e as restrições ainda precisam de validação.
- Isolamento do motor fechado em 2026-12-01 (R1.1): `rftrib/src/uRFTRIBNFSePedagio.pas` e `rftrib/tests/TesteRFTRIBNFSePedagio.dpr` migraram de `uRTCDecimal.pas` (Currency) para `uRFTRIBDecimal.pas` (8 casas, HALF_EVEN). Build dcc32 35.0: 0 erros e 0 warnings — antes 3 warnings W1050 em `uRTCDecimal.pas`; runner com `OK: NFS-e base, pedagio e lacuna NBS`, exit 0, mesmas expectativas numéricas. `rftrib/src/` e `rftrib/tests/` não referenciam mais nenhuma unit legada; as cópias em `rftrib/baseline/` permanecem read-only.
- O banco local V0066 contém `ATIVIDADE_SIMPLES_NACIONAL` com `ATSN_CATIVSN`, mas sem coluna CNAE e sem tabela chamada `000004`. O vínculo real mencionado para `cnae` não pôde ser verificado; substituir o fixture sintético por fonte aprovada antes de integrar, e nunca usar a simulação em produção.
- Faltam comparação integral por item/total/grupos/erros, acesso ao ambiente para validar XML e piloto em modo sombra. Cutover depende de autorização explícita.
- Nenhum projeto ou fonte Java foi alterado ou executado nesta etapa.

## Rollback

Nenhuma tabela de produção foi alterada e o DDL não foi aplicado. A integração RFTrib permanece isolada; mantenha a rota legada como caminho ativo até todos os gates acima passarem. Para um piloto futuro, habilite a nova rota apenas em modo sombra e preserve a saída legada como referência. Se o schema isolado vier a ser aplicado, qualquer reversão deve ser aprovada pelo DBA e preservar/exportar os dados antes de remover a tabela.
"# reforma" 
