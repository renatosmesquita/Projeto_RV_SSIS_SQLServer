USE RV_DW;
GO
CREATE OR ALTER PROCEDURE rv.usp_ValidarCarga @LoteId bigint
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @Periodo date;
 SELECT @Periodo=PeriodoRef FROM aud.LoteExecucao WHERE LoteId=@LoteId;
 IF @Periodo IS NULL THROW 51001,'Lote inexistente.',1;

 INSERT aud.Pendencia(LoteId,PeriodoRef,Entidade,ChaveRegistro,Codigo,Descricao)
 SELECT @LoteId,@Periodo,'PRODUCAO',p.ChaveOrigem,'SEM_CAGEN',
        N'Produção sem matrícula correspondente no snapshot CAGEN do período.'
 FROM stg.Producao p
 WHERE p.LoteId=@LoteId AND p.Matricula IS NOT NULL
 AND NOT EXISTS(SELECT 1 FROM stg.Cagen c WHERE c.LoteId=@LoteId AND c.Matricula=p.Matricula);

 INSERT aud.Pendencia(LoteId,PeriodoRef,Entidade,ChaveRegistro,Codigo,Descricao)
 SELECT @LoteId,@Periodo,'CAGEN',c.Matricula,'SNAPSHOT_DIVERGENTE',
        N'Data do snapshot diferente do último dia do mês de referência.'
 FROM stg.Cagen c
 WHERE c.LoteId=@LoteId AND c.DataSnapshot<>EOMONTH(@Periodo);

 INSERT aud.EventoProcessamento(LoteId,PeriodoRef,Etapa,Status,Detalhe)
 SELECT @LoteId,@Periodo,'VALIDACAO',
        CASE WHEN EXISTS(SELECT 1 FROM aud.Pendencia WHERE LoteId=@LoteId AND Resolvida=0)
             THEN 'COM_PENDENCIA' ELSE 'OK' END,
        N'Validação de vínculo e fotografia cadastral concluída.';
END;
GO

/* Regra demonstrativa baseada no exemplo de Engenharia/Massivo/Kits do material.
   Gatilho e valor unitário são parâmetros aprovados por vigência. */
CREATE OR ALTER PROCEDURE rv.usp_CalcularEngenhariaMassivo
 @LoteId bigint,
 @GatilhoUR decimal(18,4)=280,
 @ValorPorUR decimal(18,4)=2,
 @TetoMassivoUR decimal(18,4)=830
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @Periodo date;
 SELECT @Periodo=PeriodoRef FROM aud.LoteExecucao WHERE LoteId=@LoteId;
 IF @Periodo IS NULL THROW 51002,'Lote inexistente.',1;

 ;WITH Equipe AS(
   SELECT p.Equipe, SUM(p.Quantidade) URsEquipe
   FROM stg.Producao p
   WHERE p.LoteId=@LoteId AND p.Modalidade='ENGENHARIA'
   GROUP BY p.Equipe
 ), Membros AS(
   SELECT Equipe, COUNT(DISTINCT Matricula) Qtde
   FROM stg.Cagen WHERE LoteId=@LoteId AND Situacao='ATIVO'
   GROUP BY Equipe
 ), Massivo AS(
   SELECT Matricula, SUM(Quantidade) URsMassivo
   FROM stg.Producao
   WHERE LoteId=@LoteId AND Modalidade='MASSIVO'
   GROUP BY Matricula
 ), Base AS(
   SELECT c.Matricula,
          COALESCE(e.URsEquipe/NULLIF(m.Qtde,0),0) +
          CASE WHEN COALESCE(ma.URsMassivo,0)>@TetoMassivoUR THEN @TetoMassivoUR
               ELSE COALESCE(ma.URsMassivo,0) END AS URsTotal
   FROM stg.Cagen c
   LEFT JOIN Equipe e ON e.Equipe=c.Equipe
   LEFT JOIN Membros m ON m.Equipe=c.Equipe
   LEFT JOIN Massivo ma ON ma.Matricula=c.Matricula
   WHERE c.LoteId=@LoteId AND c.Situacao='ATIVO'
 )
 MERGE rv.ResultadoColaborador AS T
 USING(
   SELECT Matricula,URsTotal,CASE WHEN URsTotal>@GatilhoUR THEN URsTotal-@GatilhoUR ELSE 0 END Excedente
   FROM Base
 ) S
 ON T.LoteId=@LoteId AND T.Matricula=S.Matricula AND T.Modalidade='ENGENHARIA_MASSIVO_KITS'
 WHEN MATCHED THEN UPDATE SET ProducaoBase=S.URsTotal,Gatilho=@GatilhoUR,
   Excedente=S.Excedente,ValorBase=S.Excedente*@ValorPorUR,DataCalculo=sysdatetime()
 WHEN NOT MATCHED THEN INSERT(LoteId,PeriodoRef,Matricula,Modalidade,ProducaoBase,Gatilho,Excedente,ValorBase)
 VALUES(@LoteId,@Periodo,S.Matricula,'ENGENHARIA_MASSIVO_KITS',S.URsTotal,@GatilhoUR,S.Excedente,S.Excedente*@ValorPorUR);
 INSERT aud.EventoProcessamento(LoteId,PeriodoRef,Etapa,Status,Detalhe)
 VALUES(@LoteId,@Periodo,'CALCULO_ENG_MASSIVO','OK',N'Cálculo demonstrativo executado; validar disponibilidade e regra do teto com o negócio.');
END;
GO

/* Ponto de extensão: as regras completas das demais modalidades exigem tabelas de metas e
   layouts que não estão integralmente disponíveis na apresentação. */
CREATE OR ALTER PROCEDURE rv.usp_CalcularDemaisModalidades @LoteId bigint
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @Periodo date;
 SELECT @Periodo=PeriodoRef FROM aud.LoteExecucao WHERE LoteId=@LoteId;
 IF @Periodo IS NULL THROW 51003,'Lote inexistente.',1;
 INSERT aud.EventoProcessamento(LoteId,PeriodoRef,Etapa,Status,Detalhe)
 VALUES(@LoteId,@Periodo,'CALCULO_DEMAIS_MODALIDADES','PENDENTE',
 N'Click, Cabista/DG, Kit 01, Fibra, Dados e Coordenadores aguardam tabelas completas de metas e regras homologadas.');
END;
GO

CREATE OR ALTER PROCEDURE rv.usp_ConsolidarPeriodo @LoteId bigint
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @Periodo date;
 SELECT @Periodo=PeriodoRef FROM aud.LoteExecucao WHERE LoteId=@LoteId;
 IF @Periodo IS NULL THROW 51004,'Lote inexistente.',1;
 IF EXISTS(SELECT 1 FROM aud.Pendencia WHERE LoteId=@LoteId AND Resolvida=0)
   THROW 51005,'Existem pendências abertas. Consolidação bloqueada.',1;
 IF EXISTS(SELECT 1 FROM rv.Fechamento WHERE PeriodoRef=@Periodo AND Status='FECHADO')
   THROW 51006,'Período já fechado. Use procedimento formal de reabertura.',1;
 MERGE rv.Fechamento AS T USING(SELECT @Periodo PeriodoRef) S
 ON T.PeriodoRef=S.PeriodoRef
 WHEN MATCHED THEN UPDATE SET Status='AGUARDANDO_APROVACAO',LoteId=@LoteId
 WHEN NOT MATCHED THEN INSERT(PeriodoRef,Status,LoteId) VALUES(@Periodo,'AGUARDANDO_APROVACAO',@LoteId);
 INSERT aud.EventoProcessamento(LoteId,PeriodoRef,Etapa,Status,Detalhe)
 VALUES(@LoteId,@Periodo,'CONSOLIDACAO','AGUARDANDO_APROVACAO',N'Resultados consolidados para aprovação humana.');
END;
GO
