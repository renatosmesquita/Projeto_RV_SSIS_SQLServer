USE RV_DW;
GO
CREATE TABLE aud.LoteExecucao(
 LoteId bigint IDENTITY(1,1) PRIMARY KEY,
 PeriodoRef date NOT NULL,
 SistemaOrigem varchar(40) NOT NULL,
 Inicio datetime2(0) NOT NULL DEFAULT sysdatetime(),
 Fim datetime2(0) NULL,
 Status varchar(30) NOT NULL DEFAULT 'INICIADO',
 LinhasLidas bigint NULL, LinhasGravadas bigint NULL, LinhasRejeitadas bigint NULL,
 Mensagem nvarchar(2000) NULL,
 UsuarioExecucao sysname NOT NULL DEFAULT suser_sname()
);
CREATE TABLE aud.EventoProcessamento(
 EventoId bigint IDENTITY PRIMARY KEY,
 LoteId bigint NULL,
 PeriodoRef date NOT NULL,
 Etapa varchar(60) NOT NULL,
 Status varchar(30) NOT NULL,
 Detalhe nvarchar(2000) NULL,
 DataEvento datetime2(0) NOT NULL DEFAULT sysdatetime(),
 CONSTRAINT FK_Evento_Lote FOREIGN KEY(LoteId) REFERENCES aud.LoteExecucao(LoteId)
);
CREATE TABLE stg.Cagen(
 LoteId bigint NOT NULL, PeriodoRef date NOT NULL, DataSnapshot date NOT NULL,
 Matricula varchar(30) NOT NULL, NomeColaborador nvarchar(150) NULL,
 Cargo varchar(100) NULL, CentroCusto varchar(40) NULL, Hierarquia varchar(100) NULL,
 Equipe varchar(80) NULL, Situacao varchar(30) NULL, DiasTrabalhados decimal(8,2) NULL,
 CONSTRAINT PK_stg_Cagen PRIMARY KEY(LoteId,Matricula)
);
CREATE TABLE stg.Producao(
 ProducaoId bigint IDENTITY PRIMARY KEY, LoteId bigint NOT NULL, PeriodoRef date NOT NULL,
 SistemaOrigem varchar(40) NOT NULL, ChaveOrigem varchar(100) NOT NULL,
 Matricula varchar(30) NULL, Equipe varchar(80) NULL, Modalidade varchar(40) NOT NULL,
 TipoProducao varchar(60) NULL, Quantidade decimal(18,4) NOT NULL,
 PontosPositivos decimal(18,4) NULL, PontosNegativos decimal(18,4) NULL,
 DataProducao date NULL,
 CONSTRAINT UQ_stg_Producao UNIQUE(LoteId,SistemaOrigem,ChaveOrigem)
);
CREATE TABLE stg.Indicador(
 IndicadorId bigint IDENTITY PRIMARY KEY, LoteId bigint NOT NULL, PeriodoRef date NOT NULL,
 Matricula varchar(30) NULL, Equipe varchar(80) NULL, NomeIndicador varchar(80) NOT NULL,
 Valor decimal(18,6) NOT NULL, Meta decimal(18,6) NULL,
 SistemaOrigem varchar(40) NOT NULL, ChaveOrigem varchar(100) NOT NULL,
 CONSTRAINT UQ_stg_Indicador UNIQUE(LoteId,SistemaOrigem,ChaveOrigem)
);
CREATE TABLE stg.Pcp(
 LoteId bigint NOT NULL, PeriodoRef date NOT NULL, Matricula varchar(30) NOT NULL,
 DiasPrevistos decimal(8,2) NOT NULL, CONSTRAINT PK_stg_Pcp PRIMARY KEY(LoteId,Matricula)
);
CREATE TABLE aud.Pendencia(
 PendenciaId bigint IDENTITY PRIMARY KEY, LoteId bigint NOT NULL,
 PeriodoRef date NOT NULL, Entidade varchar(60) NOT NULL, ChaveRegistro varchar(100) NULL,
 Codigo varchar(50) NOT NULL, Descricao nvarchar(1000) NOT NULL,
 DataCriacao datetime2(0) NOT NULL DEFAULT sysdatetime(), Resolvida bit NOT NULL DEFAULT 0
);
GO
