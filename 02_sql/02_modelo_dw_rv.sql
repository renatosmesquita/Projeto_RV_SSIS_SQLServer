USE RV_DW;
GO
CREATE TABLE dw.DimColaborador(
 ColaboradorKey int IDENTITY PRIMARY KEY, Matricula varchar(30) NOT NULL,
 NomeColaborador nvarchar(150) NULL, Cargo varchar(100) NULL,
 CentroCusto varchar(40) NULL, Hierarquia varchar(100) NULL,
 Equipe varchar(80) NULL, Situacao varchar(30) NULL,
 ValidoDesde date NOT NULL, ValidoAte date NULL,
 CONSTRAINT UQ_DimColaborador UNIQUE(Matricula,ValidoDesde)
);
CREATE TABLE rv.ParametroRegra(
 ParametroId int IDENTITY PRIMARY KEY, Modalidade varchar(50) NOT NULL,
 NomeParametro varchar(80) NOT NULL, Valor decimal(18,6) NOT NULL,
 VigenciaInicio date NOT NULL, VigenciaFim date NULL,
 FonteRegra varchar(200) NULL, Aprovado bit NOT NULL DEFAULT 0
);
CREATE TABLE rv.ResultadoColaborador(
 ResultadoId bigint IDENTITY PRIMARY KEY, LoteId bigint NOT NULL,
 PeriodoRef date NOT NULL, Matricula varchar(30) NOT NULL,
 Modalidade varchar(50) NOT NULL, ProducaoBase decimal(18,4) NULL,
 Gatilho decimal(18,4) NULL, Excedente decimal(18,4) NULL,
 ValorBase decimal(18,2) NOT NULL DEFAULT 0,
 ValorBonus decimal(18,2) NOT NULL DEFAULT 0,
 ValorDesconto decimal(18,2) NOT NULL DEFAULT 0,
 ValorTotal AS (ValorBase+ValorBonus-ValorDesconto) PERSISTED,
 StatusCalculo varchar(30) NOT NULL DEFAULT 'CALCULADO',
 VersaoRegra varchar(30) NOT NULL DEFAULT '1.0',
 DataCalculo datetime2(0) NOT NULL DEFAULT sysdatetime(),
 CONSTRAINT UQ_Resultado UNIQUE(LoteId,Matricula,Modalidade)
);
CREATE TABLE rv.Fechamento(
 PeriodoRef date PRIMARY KEY, Status varchar(30) NOT NULL,
 LoteId bigint NOT NULL, AprovadoPor sysname NULL,
 DataAprovacao datetime2(0) NULL, DataFechamento datetime2(0) NULL,
 Observacao nvarchar(1000) NULL
);
GO
