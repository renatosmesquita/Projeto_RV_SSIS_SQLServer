# Publicação e implantação

## GitHub
1. Descompacte o ZIP.
2. Crie um repositório público sem dados corporativos.
3. Faça commit dos diretórios e do README.
4. Inclua imagens próprias/diagramas adicionais se desejar; não publique arquivos de origem que contenham dados internos sem autorização.

## SQL Server
Execute os scripts numerados de `02_sql` em ordem, em ambiente de desenvolvimento.

## SSIS
1. Instale Visual Studio com extensão SQL Server Integration Services Projects.
2. Crie um Integration Services Project chamado `ProjetoRV`.
3. Adicione os Data Flows documentados em `README_SSIS.md`.
4. Configure Connection Managers e parâmetros.
5. Teste com CSVs sintéticos.
6. Deploy no SSISDB e configure Environment Reference.
7. Crie Job SQL Agent para executar o pacote e, em seguida, as procedures.

O arquivo `.dtsx` é um ponto de partida/placeholder estrutural, não um pacote de produção validado pelo designer SSIS. Recrie os Data Flows no Visual Studio usando os layouts reais.
