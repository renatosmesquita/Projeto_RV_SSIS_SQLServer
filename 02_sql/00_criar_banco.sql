/* Execute com usuário autorizado. Ajuste nome/instância conforme ambiente. */
IF DB_ID(N'RV_DW') IS NULL CREATE DATABASE RV_DW;
GO
USE RV_DW;
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name=N'stg') EXEC(N'CREATE SCHEMA stg');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name=N'dw') EXEC(N'CREATE SCHEMA dw');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name=N'rv') EXEC(N'CREATE SCHEMA rv');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name=N'aud') EXEC(N'CREATE SCHEMA aud');
GO
