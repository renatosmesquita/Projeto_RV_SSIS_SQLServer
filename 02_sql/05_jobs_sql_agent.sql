USE msdb;
GO
/* Ajustar @ssis_package_path, ambiente SSISDB, credenciais e servidor.
   O job abaixo chama procedures T-SQL como exemplo de orquestração.
   A etapa SSIS deve ser criada no Agent após publicar o projeto no SSISDB. */
IF NOT EXISTS(SELECT 1 FROM msdb.dbo.sysjobs WHERE name=N'RV - Validar e calcular')
BEGIN
 EXEC dbo.sp_add_job @job_name=N'RV - Validar e calcular',
   @enabled=1,@description=N'Pipeline mensal de validação e cálculo de RV.';
 EXEC dbo.sp_add_jobstep @job_name=N'RV - Validar e calcular',
   @step_name=N'Validar carga e calcular Engenharia',
   @subsystem=N'TSQL',
   @database_name=N'RV_DW',
   @command=N'
DECLARE @LoteId bigint = (SELECT MAX(LoteId) FROM aud.LoteExecucao WHERE Status IN (''CARREGADO'',''VALIDADO''));
IF @LoteId IS NULL THROW 51100,''Nenhum lote carregado encontrado.'',1;
EXEC rv.usp_ValidarCarga @LoteId;
IF NOT EXISTS(SELECT 1 FROM aud.Pendencia WHERE LoteId=@LoteId AND Resolvida=0)
BEGIN
 EXEC rv.usp_CalcularEngenhariaMassivo @LoteId;
 EXEC rv.usp_CalcularDemaisModalidades @LoteId;
 EXEC rv.usp_ConsolidarPeriodo @LoteId;
END;',
   @on_success_action=1,@on_fail_action=2;
 EXEC dbo.sp_add_jobserver @job_name=N'RV - Validar e calcular';
END;
GO
/* Recomenda-se criar job separado de SSIS Catalog:
   subsystem = SSIS; package source = SSIS Catalog; package = \SSISDB\ProjetoRV\CargaRV.dtsx
   O deploy do pacote e o binding do ambiente são específicos de cada instância.
*/
