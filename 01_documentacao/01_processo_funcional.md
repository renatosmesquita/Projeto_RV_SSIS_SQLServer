# Processo funcional de RV

## Objetivo
Apurar remuneração variável mensal por modalidade, com rastreabilidade de origem, fotografia cadastral, elegibilidade, metas, produção, indicadores, exceções e aprovação.

## Entradas previstas
- CAGEN: colaborador, matrícula, cargo, centro de custo, hierarquia, equipe, situação e dias trabalhados.
- Click: produção/pontos, reparos, kits encerrados, produtividade e PEO.
- CRE: URs de engenharia/obras por equipe e tipo de atividade.
- SPEC: produção Massivo por técnico.
- PCP: dias previstos para Kit 01.
- Indicadores: Repetida, Garantia, Eficácia OS, Eficácia BD, combustível, FCT, TMT/TMR/TMI e indicadores específicos por operação.
- Parâmetros: metas, gatilhos, faixas, valores unitários, limites e vigências.

Os nomes acima refletem o material funcional e precisam ser confirmados com os responsáveis pelas fontes e layouts.

## Regras de integridade
1. Toda linha de produção deve apontar para período e origem.
2. Matrícula e equipe devem ser resolvidas usando o snapshot CAGEN do último dia do mês.
3. Produção sem colaborador/equipe mapeados vai para pendência; não descartar silenciosamente.
4. Cada regra deve ter vigência inicial/final e versão.
5. Cada execução deve ser idempotente: reprocessar o mesmo período não duplica resultados.
6. Fechamento exige reconciliação, ausência de erros bloqueantes e aprovação.

## Estados do período
ABERTO -> CARREGADO -> VALIDADO -> CALCULADO -> AGUARDANDO_APROVACAO -> FECHADO
Estados de erro: COM_PENDENCIA, FALHA_CARGA, FALHA_CALCULO. Reprocessamento cria novo lote e mantém histórico.

## Modalidades
- CLICK_TECNICO
- CLICK_CABISTA_DG
- ENGENHARIA_MASSIVO_KITS
- KIT_01
- FIBRA
- DADOS
- COORDENADOR

## Pontos de atenção
- A apresentação cita flexibilidade de 95% do plano operacional, mas não fornece a tabela integral de metas.
- Para Engenharia/Massivo/Kits, exemplo usa gatilho de 280 UR e R$ 2 por UR excedente; tratar como parâmetro com vigência, não constante no código.
- A regra do teto de Massivo de 830 UR precisa ser validada quanto à aplicação antes/depois da soma e ao limite de excedente.
- Para proporcionalização, definir com o negócio a fórmula exata, arredondamento e base de dias.
- Bônus de Kit 01, Fibra e Dados dependem de tabelas/indicadores que não estão totalmente disponíveis no material.
