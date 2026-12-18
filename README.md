# Plataforma de Apuração de Remuneração Variável (RV)

Projeto de portfólio: integração, validação, cálculo e fechamento mensal de Remuneração Variável usando **SSIS + SQL Server + SQL Server Agent**.

> Projeto demonstrativo reconstruído a partir dos materiais fornecidos: apresentação `RV_CE.pptx` e modelo Bizagi `Minha RV` (`.bpm`). Não contém dados reais de colaboradores. Valores, metas e regras são parametrizados e precisam de validação do negócio antes de qualquer uso produtivo.

## 1. O que o processo faz

A RV consolida produção operacional, cadastro/hierarquia do colaborador e indicadores de qualidade para calcular valores individuais ou coletivos. O PowerPoint apresenta seis famílias:
- Click: técnicos Voz/Velox/Multiskill/DTH, cabistas e operadores de DG; também coordenadores.
- Engenharia / Massivo / Kits 02, 03 e 04.
- Kit 01.
- Fibra.
- Dados.
- Coordenadores de Voz/Velox/DTH, Rede Metálica, Dados e Fibra.

A regra transversal mais importante é a **fotografia cadastral do último dia do mês de produção (CAGEN)**. A apuração precisa manter o mês de referência, a versão do cadastro usada, a origem dos dados e o histórico de execução.

## 2. Arquitetura proposta

```mermaid
flowchart LR
  A[Fontes operacionais: Click, CRE, SPEC, CAGEN, indicadores] --> B[SSIS: extração e carga]
  B --> C[SQL Server: STG]
  C --> D[Validação / qualidade / elegibilidade]
  D --> E[DW RV: dimensões e fatos]
  E --> F[Procedures de cálculo por modalidade]
  F --> G[Consolidação e fechamento]
  G --> H[Consulta / arquivo de pagamento / portal]
  J[SQL Server Agent] --> B
  J --> D
  J --> F
  J --> G
  I[Auditoria e controle de lote] --- B
  I --- D
  I --- F
  I --- G
```

### Responsabilidades

| Componente | Responsabilidade |
|---|---|
| SSIS | Extrair arquivos/tabelas das fontes, padronizar tipos, carregar staging e registrar lote |
| SQL Server STG | Preservar dados recebidos e metadados da carga |
| SQL Server DW | Modelo integrado de colaboradores, equipes, metas, produção e indicadores |
| Stored procedures | Validar elegibilidade, calcular cada modalidade, consolidar e fechar |
| SQL Server Agent | Orquestrar a execução mensal, dependências, tentativas e alertas |
| Auditoria | Rastrear lote, período, contagens, erros, parâmetros e valores calculados |

## 3. Processo Bizagi fornecido

O BPMN `Minha RV` descreve uma solução de aplicação com camadas e componentes, não um fluxo detalhado de cálculo da RV. O modelo identifica:
- Servidor de aplicação `CPAPV20 Server / Aplication Server`.
- Servidor de banco `CPDBV021 (DB Server)`.
- Artefato `Minha RV DB` e ambiente `MSSQL Server`.
- Web API, Angular SPA/PWA, Worker Services e ambiente .NET Core 2.1.
- Cliente Web (Google Chrome) e aplicativo Android (`RV.APK`).

A proposta deste repositório **não substitui** a aplicação web/mobile representada no BPMN. Ela implementa uma camada batch de integração e apuração no SQL Server, que pode alimentar a aplicação/portal por API ou views de consumo.

## 4. Fluxo mensal sugerido

1. Abrir período de apuração e criar `LoteExecucao`.
2. Extrair CAGEN com fotografia do último dia do mês.
3. Carregar produção e indicadores de Click, CRE, SPEC, Kits e demais fontes.
4. Validar duplicidades, chaves, equipes, matrículas, datas e completude.
5. Resolver elegibilidade e vínculo colaborador/equipe conforme cadastro de fechamento.
6. Calcular modalidades independentes.
7. Consolidar resultados, aplicar proporcionalizações e exceções autorizadas.
8. Executar reconciliações e gerar relatório de pendências.
9. Submeter para aprovação humana; somente então marcar o período como fechado.
10. Disponibilizar resultado para consulta/integração com a aplicação.

## 5. Regras extraídas da apresentação

### Click - técnicos
- Produtividade do plano operacional é o gatilho; o material informa flexibilização vigente para 95% do plano.
- Ao atingir o gatilho, recebe saldo da produção (pontos positivos menos pontos negativos).
- Bônus 1: produtividade 5% acima do plano; valor indicado como Nota PEO × 10, limitado a R$ 100.
- Bônus 2: produtividade 10% acima da meta e atingimento da cesta de Repetida, Garantia, Eficácia de OS e Eficácia de BD; valor indicado de R$ 500.
- Bônus 2 proporcionalizado para período trabalhado inferior a 20 dias.
- Exceção TUP mono: R$ 1 por reparo, limitado a R$ 180, quando não alcançar o gatilho.
- Cadastro, centro de custo e hierarquia usam CAGEN do último dia do mês.

### Cabistas e operadores de DG
- Gatilho de produtividade do setor (material também cita flexibilização para 95%).
- Saldo de produção somado a 50% da média de RV dos técnicos do setor.
- Exclusões: cabistas em centros de custo de Obras, Massivo e Fibra.
- Média do setor proporcionalizada quando menos de 20 dias trabalhados.

### Engenharia / Massivo / Kits 02, 03 e 04
- Produção de obras/engenharia originada no CRE, em URs, na granularidade equipe, com equivalências operacionais conforme TSRA.
- Equipes do CRE precisam constar no CAGEN; ausência de equipe/mapeamento impede avaliação.
- Composição da equipe é a fotografia do CAGEN do último dia do mês.
- Kit 02 = 200 URs; Kit 03 = 500 URs; Kit 04 = 800 URs.
- Massivo vem do SPEC na granularidade técnico; teto de 830 URs por colaborador.
- O exemplo do material usa gatilho de 280 URs e pagamento de R$ 2 por UR excedente.
- Produção de equipe por colaborador = URs da equipe / número de membros, ajustado conforme disponibilidade.
- Exemplo apresentado: 400 URs da equipe + 200 de Massivo - 280 de gatilho = 320 excedentes; 320 × R$ 2 = R$ 640.

### Kit 01
- Produção encerrada em Click, associada à matrícula, avaliação individual.
- Diferencia dedicado e não dedicado.
- Performance = kits encerrados / dias previstos PCP.
- Pagamento limitado a 3 kits/dia após atingir o gatilho.
- A tabela de metas e valores unitários não ficou legível/disponível no texto extraído; deve ser cadastrada após validação da tabela original.

### Fibra e Dados
- Fibra: modelo coletivo por metas bonificadas; potencial informado de R$ 550 para técnicos/auxiliares e R$ 150 para vistoriadores; CC de Implantação excluído.
- Dados: mínimo de 20 pontos por dia trabalhado para atingir gatilho; bônus possíveis até R$ 800; proporcionalização das bonificações abaixo de 20 dias.
- As fórmulas detalhadas e tabelas completas de metas não estão integralmente descritas no texto extraído. Não foram inventadas neste projeto.

### Coordenadores
- Métrica geral: média de RV da equipe × fator RV, condicionada ao gatilho.
- Para coordenadores Click, o material cita gatilho de Eficácia de OS de 60%, fator RV total e desconto SESMT quando houver acidente.
- A tabela de fatores varia por função e indicador; fatores máximos indicados somam 3,00.
- Coordenador de Fibra em Implantação tem composição especial: Produtividade (1,50) + Combustível (1,50).

## 6. Estrutura do repositório

```text
01_documentacao/       processo, regras e decisões
02_sql/                schema, tabelas, procedures, jobs e consultas
03_ssis/               projeto SSIS e pacote de carga
04_dados_exemplo/      CSVs sintéticos para testes
05_operacao/           checklist, execução e troubleshooting
```

## 7. Pré-requisitos e implantação

- SQL Server 2019+ (ajustável para a versão do ambiente).
- SQL Server Integration Services (SSIS) e extensão SSIS Projects no Visual Studio.
- SQL Server Agent habilitado.
- Permissão para criar banco, schemas, procedures, jobs e credenciais/proxies necessários.
- Conectores/credenciais das fontes reais (não incluídos).

Ordem:
1. Executar `02_sql/00_criar_banco.sql`.
2. Executar scripts em `02_sql` na ordem numérica.
3. Abrir `03_ssis/ProjetoRV.sln` ou criar projeto Integration Services no Visual Studio e importar/recriar o pacote com as conexões do ambiente.
4. Configurar parâmetros e Connection Managers; não armazenar senhas no repositório.
5. Executar `02_sql/05_jobs_sql_agent.sql` após ajustar caminho/servidor e proxy.
6. Rodar primeiro em homologação com dados sintéticos; comparar totais e aprovar regras com o negócio.

## 8. Limites e decisões explícitas

- O material é histórico (apresentação contém metas e referência a 2019); os valores não devem ser tratados como política atual.
- O BPMN é de arquitetura da aplicação Minha RV, não um desenho completo de ETL nem um catálogo de fontes.
- Fontes reais, layouts, chaves naturais, calendário de corte, tabelas completas de metas, valores de Kit 01, fórmulas de Fibra/Dados e fluxo de aprovação precisam ser confirmados.
- Os CSVs são fictícios.
- O pacote SSIS é um esqueleto de implementação com Data Flow de exemplo e deve receber Connection Managers/metadata reais no Visual Studio. O SQL é executável após revisão dos parâmetros e permissões.
- Não contém credenciais, dados pessoais reais ou conexão com sistemas corporativos.

## 9. Próximas evoluções

- Implementar CDC ou watermark conforme capacidade de cada fonte.
- Criar catálogo de regras versionadas por vigência.
- Implementar trilha de aprovação e reprocessamento controlado.
- Publicar API/views de consulta para o portal Minha RV.
- Adicionar testes automatizados de reconciliação e CI/CD para SSDT/SSIS.
