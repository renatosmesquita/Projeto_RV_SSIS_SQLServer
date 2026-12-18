# Mapeamento do BPMN Bizagi para a solução de dados

O arquivo Bizagi fornecido tem o processo/pacote chamado `Minha RV`. A piscina de aplicação contém lanes:
- `CPAPV20 Server / Aplication Server`
- `CPDBV021 (DB Server)`
- `DVICE`

Artefatos/ambientes identificados:
- `.Net Core 2.1` e dois `Worker Service`
- `IIS10`
- `Angular SPA` e `Angular PWA`
- `Minha RV DB`
- `MSSQL. Server`
- `Browser (Google Chrome)` e `Sistema Operacional`
- `RV.APK` e `Android`
- `Web API`

## Interpretação para o portfólio
O BPMN mostra uma solução web/mobile e serviços de aplicação apoiados em SQL Server. Ele não descreve, de forma explícita, a sequência das regras de cálculo nem os sistemas de origem da apresentação. Por isso:
- A aplicação .NET/Angular/Android permanece como camada de interação.
- O banco SQL Server continua como persistência.
- SSIS e SQL Agent são propostos como uma esteira batch complementar para ingestão e cálculo mensal.
- Views e/ou API podem disponibilizar os resultados à aplicação Minha RV.

Não se afirma que SSIS ou SQL Agent existiam no ambiente original; são a arquitetura proposta para o projeto demonstrativo.
