# Projeto SSIS - ProjetoRV

Este diretório documenta o pacote de integração e contém um esqueleto de projeto SSIS.

## Pacote proposto: CargaRV.dtsx
Control Flow:
1. Execute SQL Task: abrir lote (`aud.LoteExecucao`).
2. Sequence Container `Carga CAGEN`: Data Flow para `stg.Cagen`.
3. Sequence Container `Carga Producao`: Data Flow para `stg.Producao` (Click/CRE/SPEC/Kits).
4. Sequence Container `Carga Indicadores`: Data Flow para `stg.Indicador`.
5. Data Flow PCP: `stg.Pcp`.
6. Execute SQL Task: atualizar status do lote para CARREGADO.
7. OnError: registrar erro e marcar lote FALHA_CARGA.

## Data Flow padrão
Flat File/OLE DB Source -> Data Conversion -> Derived Column (LoteId, PeriodoRef, SistemaOrigem) -> Lookup de chaves quando aplicável -> Conditional Split (válidos/rejeitados) -> OLE DB Destination (staging) / tabela de rejeição.

## Connection Managers
- CM_SQL_RV: OLE DB para banco RV_DW.
- CM_SRC_CAGEN: origem do snapshot cadastral.
- CM_SRC_CLICK, CM_SRC_CRE, CM_SRC_SPEC, CM_SRC_PCP: configurar somente quando os conectores e layouts forem confirmados.
- CM_FF_*: arquivos recebidos, se aplicável.

Não há credenciais ou connection strings reais no repositório. Configure parâmetros via SSISDB Environment e referências de ambiente.
