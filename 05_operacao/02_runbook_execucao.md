# Runbook de execução

## Carga
1. Criar registro em `aud.LoteExecucao` para cada fonte/período.
2. Executar `CargaRV.dtsx` via SSISDB.
3. Conferir `LoteExecucao.Status`, contagens e erros.
4. Não iniciar cálculo enquanto houver fonte obrigatória ausente.

## Validação e cálculo
```sql
USE RV_DW;
DECLARE @LoteId bigint = (SELECT MAX(LoteId) FROM aud.LoteExecucao);
EXEC rv.usp_ValidarCarga @LoteId;
-- Somente após resolver todas as pendências:
EXEC rv.usp_CalcularEngenhariaMassivo @LoteId, 280, 2, 830;
EXEC rv.usp_CalcularDemaisModalidades @LoteId;
EXEC rv.usp_ConsolidarPeriodo @LoteId;
```

## Reprocessamento
- Não alterar resultados de período FECHADO sem processo formal de reabertura.
- Registrar novo lote para nova carga.
- Corrigir/reconciliar pendências e reexecutar procedures idempotentes.
- Preservar logs e comparar totais entre lotes.

## Incidentes
- Falha SSIS: verificar catálogo SSISDB, credenciais, acesso a origem, arquivo e metadados.
- Divergência de total: interromper fechamento, comparar origem x staging x resultado.
- Colaborador sem equipe: validar CAGEN e cadastro da equipe no CRE; não atribuir equipe por inferência.
- Regra não parametrizada: deixar modalidade pendente e solicitar validação formal.
