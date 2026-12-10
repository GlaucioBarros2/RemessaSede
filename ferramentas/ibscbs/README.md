# Regras NCM -> cClassTrib (IBS/CBS)

Fluxo sugerido entre o cadastro de produtos e a contabilidade:

1. **Cadastro -> contabilidade:** exportar da tabela de produtos uma lista unica de `NCM;descricao`
   (uma linha por NCM, com 2-3 exemplos de descricao, pois o anexo da LC 214 depende da descricao).
2. **Contabilidade -> cadastro:** devolve `regras.csv` (`ncm;cClassTrib;dIni;dFim;base_legal;observacao`),
   uma linha por NCM e periodo de vigencia.
3. **Validacao:** `python validar_regras.py regras.csv tabela_oficial.csv --data AAAA-MM-DD`
   confere NCM (8 digitos), existencia do cClassTrib, CST = 3 primeiros digitos, periodo dentro da
   vigencia oficial (dIniVig/dFimVig), sobreposicao de periodos e cobertura na data de emissao.
4. **Importacao:** so o arquivo validado (`--saida`) entra na tabela de regras do sistema.
   Na geracao do XML, buscar a regra por NCM + data de emissao (e o CFOP/CST da operacao).

`tabela_oficial.csv` e exportada da IT 2025.002 vigente (colunas `cClassTrib;CST;dIniVig;dFimVig`).
Os arquivos `*_exemplo.csv` sao ficticios, apenas para testar o script.
