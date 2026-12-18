# Arquitetura técnica

## Zonas de dados
- Landing: arquivos extraídos, preservados por data de ingestão.
- STG: dados tipados e identificados por lote.
- DW: dimensões e fatos integrados.
- RV: resultados por colaborador/modalidade e consolidação mensal.

## Padrão de execução
`SQL Agent -> SSIS catalog/package -> STG -> validação SQL -> cálculo SQL -> reconciliação -> aprovação/fechamento`

## Idempotência
A chave técnica de uma carga é `(LoteId, SistemaOrigem, ChaveOrigem)`. O cálculo usa `PeriodoId + Matricula + Modalidade + VersaoRegra`. Antes do reprocessamento, resultados do lote/período são substituídos em transação controlada, sem apagar execuções anteriores.

## Segurança
- Segredos em SSISDB Environments / parâmetros sensíveis ou Credential/Proxy do Agent.
- Contas de serviço com privilégio mínimo.
- Separar permissões de carga, cálculo, aprovação e consulta.
- Não versionar connection strings com senha, arquivos reais ou dados pessoais.
