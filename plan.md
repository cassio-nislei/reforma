# Plano por Fases — RFTrib: paridade fiscal Delphi sem alterar a entrada simplificada

**Data:** 2026-12-01  
**Escopo:** nova implementação Delphi isolada em `rftrib`; os fontes atuais permanecem intactos.  
**Referências:** `REQUISITOS_NEGOCIO_AMBIENTE.md`, `PLANO_FASES_DELPHI_FUNCIONAL.md`, `docs/correcoes/analise_comparativa_delphi_java_2026-11-19.md`, `docs/correcoes/auditoria_geral_projeto_2026-11-27.md` e as solicitações do usuário nesta conversa.

## Resumo

O objetivo é corrigir o motor Delphi para acompanhar os comportamentos efetivamente suportados pelos projetos oficiais Java de regime regular e Simples Nacional, sem mudar os campos, a forma de construção nem as chamadas simplificadas já usadas pelo ERP. A estratégia separa o contrato público existente de um motor interno completo: uma fachada/adaptador traduz a entrada simplificada para os novos contratos RFTrib e traduz a saída de volta.

As 36 units Delphi de nome `u*.pas` da raiz foram copiadas sem alteração para `rftrib/baseline/`. Os 36 pares tiveram SHA-256 idêntico após a cópia. Essa pasta é somente referência; não deve ser adicionada ao search path nem compilada junto com os fontes originais. As novas units de trabalho serão criadas em `rftrib/src/`, evitando duplicar nomes de units compiladas.

“Correção plena” neste plano significa paridade reproduzível com as regras e os dados que a referência oficial implementa. Funcionalidades que também estejam ausentes ou marcadas como TODO no Java não devem ser inventadas no Delphi: devem ser registradas como fora do comportamento de referência e submetidas a decisão fiscal antes de implementação.

## Requisitos do plano

- **REQ-001 — Isolamento:** manter as cópias em `rftrib/baseline/` e criar a implementação nova em `rftrib/src/`, sem alterar os fontes originais durante as fases de desenvolvimento.
- **REQ-002 — Compatibilidade de entrada:** preservar os campos e a forma de chamada simplificada existentes; enriquecer os dados apenas internamente por adaptadores, sem obrigar os chamadores a preencher novos parâmetros.
- **REQ-003 — Paridade de regra:** reproduzir os comportamentos aplicáveis dos projetos oficiais de regime regular e Simples Nacional, usando a mesma versão de dados e casos de entrada.
- **REQ-004 — Compatibilidade Delphi:** manter compilação nas versões Delphi 10.2, 10.3 e 10.4.
- **REQ-005 — Evidência real:** validar todos os regimes e módulos no escopo, comparando resultados por item e total, XML e erros; harness sem casos executados não pode resultar em sucesso.

## Contexto técnico

**Linguagem/versões:** Object Pascal; alvo Delphi 10.2–10.4. O ambiente tem `dcc32`/`dcc64` da versão 35.0 (Delphi 11), mas não possui compiladores 10.2, 10.3 ou 10.4; validação local não substitui a matriz-alvo.  
**Dependências principais:** FireDAC/SQLite; ACBr na integração de documentos fiscais; implementação Java oficial como oráculo de comportamento.  
**Dados:** base `calculadora.db` / cópias de teste identificadas por versão funcional, hash e origem. A referência oficial corrente foi gerada pelas migrações Flyway do commit `0d4b073da96db8d015e50736d1552bbc7623224e` (schema v0074, SHA-256 `4422794644e440c488fdc899449d72b7f5618583b1ef375c3dd35361e710e80d`). Não alterar a base de referência in-place nem assumir equivalência apenas pelo número de versão.
**Testes:** consoles Delphi e testes Java existentes, mais harness de paridade estrito com dados de teste independentes.  
**Evidência oficial corrente:** com JDK 25.0.5.1, passaram 20 testes de `Teste_SimplesNacionalCalculoService` no commit `a926d5a76095ac0295a6612a9a54db7ffead2396` e 3 testes do backend oficial (CST 000, CST 515 e regressão multi-item) no commit citado acima. A base Flyway v0074 não possui NCM `87033200` vigente em 2026-06-15 nem classificação `510002` vigente em 2026-01-01. Os testes backend Simples, MEI e diferimento que falharam na execução anterior pertencem ao checkout local mais antigo e não existem no backend oficial corrente. O usuário autorizou implementar apenas o subconjunto comprovado pela main oficial e registrar as lacunas, sem declarar paridade plena. T002 está concluída para esse subconjunto; não foi localizado fixture MEI executável nos dois repositórios oficiais. Há compilador Delphi 11 (35.0) para validação local, mas não os três compiladores da matriz-alvo; ACBr também precisa ser validado no ambiente do ERP.

## Verificação de princípios do projeto

| Princípio | Decisão | Resultado |
|---|---|---|
| Preservar chamadas e entrada simplificada | Adaptador compatível; não alterar assinaturas públicas existentes | Atende |
| Não mascarar erro de regra, banco ou configuração | Erros explícitos e códigos/mensagens; sem fallback fiscal silencioso | Atende |
| Manter Java e Delphi alinhados | Casos e base identificados, comparação automática e revisão de divergências | Atende |
| Não alterar base de referência | Usar cópia identificada para testes; registrar hash e versão | Atende |
| Manter compatibilidade Delphi 10.2–10.4 | Evitar recursos posteriores e validar em cada compilador suportado | Atende |
| Isolar mudanças solicitadas | Baseline imutável; fontes de trabalho sob `rftrib/src/` | Atende |

## Diretrizes aplicadas

- Seguir as convenções do `AGENTS.md`: units `u...`, tipos `T...`, indentação Pascal de dois espaços, testes de regressão por regra alterada e mesma base nos testes de paridade.
- Não foi encontrada guideline de migração específica para Delphi. O plano trata-se de evolução brownfield, não de mudança de framework.
- A referência Java é fonte de comportamento, não autorização para copiar defeitos conhecidos nem implementar funcionalidades que ela não suporte. Cada divergência ou TODO upstream deve ser classificado antes de definir resultado esperado.

## Fases de implementação

### Fase 0 — Baseline isolada (concluída)

- **Evidência:** 36 units `u*.pas` copiadas para `rftrib/baseline/`, preservando bytes e nomes; 36/36 hashes SHA-256 iguais.
- **Regra:** não editar o baseline; não incluí-lo em `Preforma.dproj` nem no search path de produção.

### Fase 1 — Contrato simplificado e critérios de aceite

#### Item 1.1 — Inventariar a API que não pode quebrar
- **Requisitos:** REQ-001, REQ-002.
- Registrar assinaturas públicas, DTOs, campos e chamadas existentes em NF-e, NFC-e e consoles. Definir o limite entre contrato simplificado e contexto interno RFTrib.
- Toda necessidade adicional deve ser obtida por adaptação, configuração já existente ou dado opcional compatível; não inserir valores fiscais fictícios para simular dados ausentes.

#### Item 1.2 — Congelar cenários de referência e erros esperados
- **Requisitos:** REQ-003, REQ-005.
- Montar fixtures Java independentes para os regimes e classificações cobertos; registrar versão/hash da base, data do fato gerador, entradas, valores por item, totais, grupos presentes/ausentes e erros esperados.
- Resolver antes de codificar as decisões de negócio listadas em `REQUISITOS_NEGOCIO_AMBIENTE.md`, especialmente precedência CST/`cClassTrib`, local de incidência e origem dos dados de compra governamental.

### Fase 2 — Fundação de dados e aritmética

#### Item 2.1 — Repositórios e contrato de banco
- **Requisitos:** REQ-003, REQ-005.
- Implementar acesso somente leitura, consultas parametrizadas e vigência pela data da operação. Conferir cada SQL e coluna contra o schema real antes de usar.
- Verificar compatibilidade da `calculadora.db` com o schema e os dados da referência Flyway oficial corrente por tabelas, colunas, vigências, dados e hash. Não criar automaticamente tabelas de configuração ausentes nem transformar falha de consulta em “tributo não aplicável”.

#### Item 2.2 — Decimal, arredondamento e expressões
- **Requisitos:** REQ-003, REQ-004, REQ-005.
- Fixar precisão interna e arredondamento por item conforme a referência Java. Corrigir empates HALF_EVEN, parsing independente de locale, conversões e formatos publicados.
- Completar e testar o avaliador de expressões para o subconjunto utilizado pela base. Variável ausente, divisão por zero, expressão inválida e overflow devem ter comportamento explícito e coberto.

### Fase 3 — Regime regular

#### Item 3.1 — Classificação, alíquotas e base
- **Requisitos:** REQ-003, REQ-005.
- Implementar lookup de CST/`cClassTrib`, tipo de alíquota, alíquota nominal, alíquota por tributo e localidade, redução por tributo, vigência e componentes da base.
- Remover heurísticas por prefixo e defaults fixos como fonte de regra. Dados obrigatórios ausentes devem gerar validação/erro compatível com a referência.

#### Item 3.2 — Cálculo CBS/IBS/IS e tratamentos
- **Requisitos:** REQ-003, REQ-005.
- Implementar o pipeline regular com diferimento, desoneração/tributação regular, monofasia, compra governamental e demais grupos apenas quando a referência oficial e os dados de entrada definirem comportamento verificável.
- Preservar a ordem das operações e o arredondamento por item da implementação de referência. Não tratar diferença conhecida do Java como regra fiscal sem decisão explícita.

#### Item 3.3 — Grupos, totalizadores e persistência
- **Requisitos:** REQ-003, REQ-005.
- Gerar grupos e totalizadores somente quando aplicáveis e garantir que totais sejam soma dos itens publicados.
- Validar mapeamento Firebird e evitar gravar valores de imposto normal em campos de ajuste/estorno. Persistir somente dados efetivamente calculados.

### Fase 4 — Simples Nacional

#### Item 4.1 — Motor Simples independente do adapter legado
- **Requisitos:** REQ-003, REQ-005.
- Reutilizar e completar a lógica baseada em `uRTCBaseSimplesNacional` e `uRTCCalculoSimplesNacional`; não manter o adapter antigo que zera CBS/IBS como caminho de cálculo.
- Cobrir tipo de receita, atividade, anexo/fator, destinos de valores, valores pendentes/suspensos, compra governamental e arredondamento por item de acordo com o Java oficial.

#### Item 4.2 — Roteamento de CRT e `tpRegimeIBSCBS`
- **Requisitos:** REQ-002, REQ-003, REQ-005.
- Mapear CRT, `tpRegimeIBSCBS`, `cAtivSN` e `tpRBSN` quando disponíveis no contrato atual ou resolvíveis pelo cadastro.
- Distinguir regime que calcula tributos do regime `SOMENTE_RECEITA`; neste último, não gerar IBS/CBS. A ausência de informação necessária deve ser explicitada, nunca substituída por dado inventado.

### Fase 5 — Módulos especializados e documentos

#### Item 5.1 — IS e validações fiscais
- **Requisitos:** REQ-003, REQ-005.
- Reaproveitar o núcleo IS existente após comprovar seus resultados e validações na nova suíte; garantir que erro SQL não vire resultado “sem IS”.

#### Item 5.2 — NFS-e, NBS e pedágio
- **Requisitos:** REQ-003, REQ-005.
- Verificar o estado real dos núcleos standalone e integrá-los somente após seus contratos, validações, totais e casos Java estarem cobertos.
- Registrar como fora do comportamento de referência qualquer recurso sem implementação equivalente no Java; não marcar como paridade completa apenas por existirem classes Delphi.

### Fase 6 — Fachada e integração sem quebra de chamadas

#### Item 6.1 — Adaptador de entrada e saída
- **Requisitos:** REQ-001, REQ-002.
- Criar uma fachada em `rftrib/src/` que receba o contrato simplificado atual, construa os parâmetros internos completos com fontes reais e converta o resultado de volta ao DTO atual.
- Manter isoladas as units de baseline e usar nomes de unit novos para o motor RFTrib.

#### Item 6.2 — Integração gradual
- **Requisitos:** REQ-002, REQ-003.
- Conectar a nova fachada atrás da API atual, preservando as assinaturas e chamadas existentes. Primeiro habilitar execução paralela/sombra sem alterar XML emitido; somente liberar o novo resultado após os gates.
- Não modificar menus para preencher dados fictícios nem alterar o modelo de entrada simplificado.

### Fase 7 — Paridade, compilação e documentos fiscais

#### Item 7.1 — Harness confiável e regressões
- **Requisitos:** REQ-003, REQ-005.
- Endurecer os validadores para falhar com executável/fixture ausente, exceção, caso zero ou formato inesperado. Remover modos demo de qualquer resultado de aceite.
- Criar regressões para cada CST, `cClassTrib`, tipo de alíquota, base, arredondamento, regime, grupo e erro alterados; comparar valores por item antes dos totais.

#### Item 7.2 — Matriz Delphi e XML
- **Requisitos:** REQ-004, REQ-005.
- Compilar e executar em Delphi 10.2, 10.3 e 10.4 com o mesmo conjunto identificado de dependências e ACBr.
- Validar NF-e/NFC-e, NFS-e quando aplicável, grupos e schemas da versão suportada. Registrar a origem/versão de ACBr e a versão/hash das bases utilizadas.

### Fase 8 — Liberação controlada

#### Item 8.1 — Piloto e rollback
- **Requisitos:** REQ-002, REQ-003, REQ-005.
- Executar comparação sombra em casos reais autorizados, sem persistir ou emitir pelo motor novo. Investigar e resolver todas as divergências antes de habilitar o resultado.
- Manter chave de retorno ao motor atual até aceite fiscal e técnico, com critérios de rollback e logs sem dados sensíveis desnecessários.

#### Item 8.2 — Fechamento de escopo e documentação
- **Requisitos:** REQ-001, REQ-003, REQ-004, REQ-005.
- Publicar matriz de regras cobertas, limitações do Java upstream, dependências, resultados de build/teste por versão e procedimento de implantação.
- Não declarar “pleno” enquanto qualquer regime/modalidade planejado estiver sem caso executado, ou enquanto houver exceções/fallbacks silenciosos no fluxo.

## Tarefas executáveis

- [x] T001 [Plan:1.1] Registrar assinaturas, DTOs e chamadas simplificadas em `rftrib/compatibility-contract.md` [Source: uCalculadoraTributos.pas, uIntegracaoNFeReforma.pas, notafiscal_menu.pas, nfe/notafiscal_menu.pas]
- [x] T002 [Plan:1.2] Congelar fixtures e hashes da referência oficial corrente para o subconjunto comprovado, registrando lacunas MEI/diferimento em `rftrib/tests/fixtures/`
- [x] T003 [Plan:2.1] Implementar repositório somente leitura e parametrizado em `rftrib/src/uRFTRIBRepositorio.pas` [Source: uRTCRepositorioSimplesNacional.pas, uRTCRepositorioPedagio.pas]
- [x] T004 [Plan:2.2] Completar decimal/arredondamento e regressões em `rftrib/src/uRFTRIBDecimal.pas` e `rftrib/tests/`
- [x] T005 [Plan:2.2] Implementar/validar avaliação das expressões necessárias em `rftrib/src/uRFTRIBAvaliadorExpressao.pas` [Source: uRTCAvaliadorExpressao.pas]
- [x] T006 [Plan:3.1] Implementar resolução data-driven de CST, classificação, alíquotas e tipos em `rftrib/src/uRFTRIBClassificacao.pas` [Source: uRTCCSTResolver.pas, uHelperReformaTributaria.pas]
- [x] T007 [Plan:3.1] Implementar cálculo da base por componentes, documento, natureza e vigência em `rftrib/src/uRFTRIBBaseCalculo.pas` [Source: uRTCBaseCalculo.pas]
- [x] T008 [Plan:3.2] Implementar o núcleo de cálculo por item de CBS/IBS do regime regular em `rftrib/src/uRFTRIBRegimeRegular.pas`; os tratamentos da T009 permanecem fora deste núcleo.
- [ ] T009 [Plan:3.2] Cobrir tratamentos, redução, diferimento, monofasia, desoneração, compra governamental e IS com casos independentes em `rftrib/tests/`. Lookup NCM→cClassTrib, resolução de redução e diferimento pela base vigente, cálculo e validação de pDif/vDif foram implementados e testados; monofasia, desoneração, compra governamental e cenários adicionais de IS ainda estão pendentes.
- [ ] T010 [Plan:3.3] Completar grupos, totalizadores e persistência sem misturar valores em `rftrib/src/uRFTRIBSaida.pas`. Agregação CBS/IBS/IS e persistência Delphi, inclusive pRedAliq/pAliqEfet/pDif/vDif, foram implementadas e testadas; falta executar/validar o schema standalone de 43 colunas em Firebird.
- [x] T011 [Plan:4.1] Implementar cálculo completo do Simples em `rftrib/src/uRFTRIBSimplesNacional.pas` [Source: uRTCBaseSimplesNacional.pas, uRTCCalculoSimplesNacional.pas]
- [x] T012 [Plan:4.2] Implementar o roteamento CRT/`tpRegimeIBSCBS` e o resultado `SOMENTE_RECEITA` em `rftrib/src/uRFTRIBRegime.pas` [Source: uRTCSimplesNacionalAdapter.pas]
- [x] T013 [Plan:5.1] Integrar IS e validações sem fallback de falha para “não aplicável” em `rftrib/src/` [Source: uRTCCalculoIS.pas, uRTCValidacoes.pas]
- [x] T014 [Plan:5.2] Validar integração de NFS-e e pedágio no subconjunto verificável; NBS permanece explicitamente não verificado [Source: uRTCIntegracaoNFSe.pas, uRTCBasePedagio.pas, uRTCCalculoPedagio.pas]
- [ ] T015 [Plan:6.1] Criar adaptador de entrada/saída compatível em `rftrib/src/uRFTRIBFachadaSimplificada.pas` [Source: uCalculadoraTributos.pas, uIntegracaoNFeReforma.pas]
- [ ] T016 [Plan:6.2] Integrar a fachada atrás da API existente sem mudar assinaturas em `rftrib/src/` e no projeto de validação
- [x] T017 [Plan:7.1] Fazer o harness reprovar execução com zero casos, executável ausente ou exceções em `paridade/`
- [ ] T018 [Plan:7.1] Adicionar comparação por item, total, grupos e erros para os cenários congelados em `rftrib/tests/`
- [ ] T019 [Plan:7.2] Compilar/executar a matriz Delphi 10.2–10.4 e validar XML no ambiente Smart_System
- [ ] T020 [Plan:8.1] Executar modo sombra e registrar divergências antes do cutover
- [ ] T021 [Plan:8.2] Documentar regras cobertas, limitações, hashes, dependências e rollback em `rftrib/README.md`

### Estado incremental — 2026-12-01

- T008 foi compilada e executada no Delphi 11; o teste cobre o fixture congelado `regular-cst000-000001` e quatro regressões de insumo ausente/inválido, omissão de grupo e arredondamento.
- T012 foi compilada e executada no Delphi 11 com o diretório de fixtures obrigatório; passou o roteamento CRT, `SOMENTE_RECEITA` e erros de configuração. O console T011 também passou novamente nos três fixtures CRT 1/2/3 durante a execução delegada.
- T010 tem agregação por item, preservação da presença dos grupos, totalizadores CBS/IBS/IS e persistência transacional por documento/item testados no Delphi 11 com FireDAC/SQLite. A persistência valida os dados antes do DELETE, preserva transações externas e reverte falhas quando abre a transação. Foi criado um schema Firebird isolado por item, sem alterar tabelas legadas nem criar FK para uma tabela ainda não confirmada. O DDL ainda não foi executado/validado em Firebird real.
- T013 foi compilada e executada no Delphi 11 contra a base local em leitura; aplicabilidade e validações IS passaram, com erros explícitos.
- T014 foi compilada e executada no Delphi 11; base NFS-e, vigência e pedágio passaram. NBS continua sem verificação. **A dependência legada foi removida em 2026-12-01 (R1.1)**: `rftrib/src/uRFTRIBNFSePedagio.pas` e `rftrib/tests/TesteRFTRIBNFSePedagio.dpr` passaram a usar `uRFTRIBDecimal.pas` (`TRFTRIBDecimal`, 8 casas, HALF_EVEN); o build com dcc32 35.0 ficou com 0 erros e 0 warnings (antes: 3 warnings W1050 em `uRTCDecimal.pas`) e o runner saiu com `OK: NFS-e base, pedagio e lacuna NBS`, exit 0, com as mesmas expectativas numéricas. O isolamento do motor (REQ-001) está fechado; a ressalva de integração em produção passa a depender das demais pendências (NBS, T015/T016, T018–T021).
- A camada simplificada ainda não pode resolver toda a rota Simples: a base V0066 tem `ATSN_CATIVSN`, sem coluna CNAE; a tabela `000004` mencionada pelo usuário não existe nesse schema e suas colunas não foram confirmadas. Foi adicionado um mapeamento sintético exclusivamente em `rftrib/tests/fixtures/simulated_cnae_activity.json`; ele não é carregado por código de produção.
- T009 está parcial: a base local permite lookup exato NCM→cClassTrib e resolução de redução/diferimento por vigência; a engine calcula pRedAliq/pAliqEfet e pDif/vDif. As regressões focadas de classificação, cálculo regular, saída e persistência passaram. Monofasia, desoneração, compra governamental e cenários adicionais de IS permanecem pendentes; não alegar cobertura plena.
- T010 está parcial: schema isolado tem 43 colunas; testes Delphi de persistência e restrições foram executados com SQLite em memória/cópias. O DDL ainda não foi executado em Firebird real.
- A política para NCM ambíguo foi definida: erro explícito, exigindo classificação resolvida pelo chamador; a sobrecarga simplificada não recebe `cClassTrib`, então não pode resolver esse caso sem fonte adicional. O usuário indicou uma tabela `000004` para CNAE, mas ela não existe no schema V0066 local e não foi possível confirmar seu nome/colunas. O teste usa mapeamento sintético, sem valores reais, para exercitar atividade válida/ausente e falha sem fallback. T015/T016 seguem bloqueadas para integração real até o cadastro ser identificado.
- T018 ainda precisa da comparação integral por item/total/grupos/erros. T019/T020 aguardam as instruções/acesso prometidos para Delphi 10.2–10.4 e Smart_System/ACBr, além da autorização para o piloto em modo sombra.
- Nenhum projeto ou fonte Java foi alterado ou executado nesta etapa. Delphi 10.2–10.4 e testes XML/ACBr continuam sem acesso nesta sessão; o usuário informou que fornecerá acesso/instruções.

## Estrutura alvo

```text
rftrib/
  baseline/                 # 36 units copiadas; somente referência, não compilar
  src/                      # units novas RFTrib; sem colisão de nomes com baseline
  tests/
    fixtures/               # entradas e saídas Java identificadas
  checkpoints/              # rastreabilidade do plano e das tarefas
  plan.md
  compatibility-contract.md # produzido na Fase 1
  README.md                 # produzido na Fase 8
```

## Estratégia de testes

- **Tipo de aplicação:** biblioteca/engine Delphi integrada a aplicação VCL e fluxos fiscais.
- **Jornadas críticas:** regime regular com CST/cClassTrib padrão; reduções/diferimento/monofasia; Simples com cálculo de IBS/CBS; regime `SOMENTE_RECEITA`; IS; integração NF-e/NFC-e e totalização; NFS-e/NBS e pedágio quando cobertos.
- **Stack principal:** compiladores Delphi 10.2, 10.3 e 10.4; consoles de teste; testes Java oficiais como referência; ACBr/schema da NT fixados por versão.
- **Fallback de ambiente:** análise estática e fixtures de consulta SQLite podem ajudar no desenvolvimento, mas não aprovam build, execução Delphi, geração XML nem paridade final.
- **Dados:** cópias de teste somente leitura; registrar hash, versão funcional e origem em cada execução. A mesma base e os mesmos parâmetros devem ser usados nos dois motores.
- **Aceite:** zero divergência nos valores/grupos/erros especificados; todos os casos executados; nenhum sucesso com zero casos; builds verdes nas três versões; XML validado nos documentos do escopo; nenhuma mudança no contrato simplificado.
- **Revisão final:** confirmar que a baseline não foi modificada, que a implementação nova está isolada e que lacunas upstream/decisões fiscais estão declaradas.

## Mapeamento de requisitos

| REQ ID | Descrição | Itens do plano | Evidência de implementação |
|---|---|---|---|
| REQ-001 | Isolar baseline e implementação nova em `rftrib`, preservando os fontes originais | 1.1, 2.1, 6.1, 8.2 | `rftrib/baseline/`, `rftrib/src/`, `rftrib/README.md` |
| REQ-002 | Preservar o modelo e as chamadas simplificadas de entrada | 1.1, 4.2, 6.1, 6.2, 8.1 | `compatibility-contract.md`, `uRFTRIBFachadaSimplificada.pas`, testes de compatibilidade |
| REQ-003 | Alinhar regras suportadas com os projetos oficiais Java e os dados correspondentes | 1.2, 2.1, 2.2, 3.1–3.3, 4.1–4.2, 5.1–5.2, 6.2, 7.1, 8.1–8.2 | Units RFTrib, fixtures e relatórios de paridade |
| REQ-004 | Compilar e executar em Delphi 10.2, 10.3 e 10.4 | 2.2, 7.2 | Matriz de build/teste versionada por compilador |
| REQ-005 | Testar todos os regimes/módulos no escopo com resultados reais e sem falsos positivos | 1.2, 2.1–2.2, 3.1–3.3, 4.1–4.2, 5.1–5.2, 7.1–7.2, 8.1–8.2 | Fixtures executadas, relatórios com contagem > 0 e XML validado |
