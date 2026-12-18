USE RV_DW;
GO
-- Resultado detalhado por colaborador e modalidade
SELECT PeriodoRef,Matricula,Modalidade,ProducaoBase,Gatilho,Excedente,
       ValorBase,ValorBonus,ValorDesconto,ValorTotal,StatusCalculo
FROM rv.ResultadoColaborador
ORDER BY PeriodoRef,Matricula,Modalidade;

-- Pendências por lote
SELECT LoteId,Codigo,COUNT(*) Quantidade
FROM aud.Pendencia WHERE Resolvida=0
GROUP BY LoteId,Codigo ORDER BY LoteId,Codigo;

-- Reconciliação de totais por modalidade
SELECT PeriodoRef,Modalidade,COUNT(*) Colaboradores,
       SUM(ValorBase) ValorBase,SUM(ValorBonus) Bonus,
       SUM(ValorDesconto) Descontos,SUM(ValorTotal) Total
FROM rv.ResultadoColaborador
GROUP BY PeriodoRef,Modalidade;

-- Histórico da execução
SELECT * FROM aud.EventoProcessamento ORDER BY DataEvento DESC;
GO
