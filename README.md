# Análise de Ameaças Cibernéticas em Tráfego de Rede

Projeto de análise de dados sobre 10.000 eventos de rede rotulados (tráfego benigno e 9 tipos de ataque), guiado por uma pergunta prática de um time de segurança (SOC):

> **Quais sinais simples nos logs separam ataques de tráfego normal, e quantos alertas falsos uma detecção baseada neles geraria?**

## Status

- [x] **Etapa 1:** estrutura do projeto e auditoria de qualidade dos dados
- [ ] **Etapa 2:** análise exploratória com SQL (DuckDB)
- [ ] **Etapa 3:** regras de detecção e métricas (precisão, recall, alertas falsos por dia)
- [ ] **Etapa 4:** dashboard e conclusões finais

## Achados até agora

**Etapa 1: qualidade dos dados** ([notebook](notebooks/01_qualidade_dados.ipynb) · [relatório](reports/01_relatorio_qualidade.csv))

- **Formato impecável:** nenhum duplicado, nenhum valor fora do domínio e 90 dias de coleta sem lacunas.
- **Base desbalanceada:** só 4% dos eventos são ataques. Um classificador que dissesse "tudo benigno" acertaria 96% e não detectaria nada, por isso a avaliação será por precisão e recall.
- **Inconsistências de rede** que indicam dados sintéticos:
  - 6,6% dos eventos têm **IP de origem multicast**, o que é impossível;
  - de 1.534 eventos marcados como **tráfego interno**, 1.522 usam apenas IPs públicos;
  - 325 eventos **ICMP têm portas** e 202 têm URL, mas ICMP não usa portas nem carrega HTTP;
  - cada IP aparece uma única vez, o que impede análises por origem, como o ranking de atacantes.

![Tipos de ataque](reports/figures/01_tipos_de_ataque.png)


## Como executar o projeto

Requer Python 3.10 ou superior.

```bash
git clone https://github.com/<seu-usuario>/cybersecurity-threat-analysis.git
cd cybersecurity-threat-analysis
python -m venv .venv
```

Ative o ambiente virtual (Windows: `.venv\Scripts\activate`; Linux/macOS: `source .venv/bin/activate`) e então:

```bash
pip install -r requirements.txt
python -m src.dados
jupyter lab
```

## Tecnologias usadas

Python · pandas · matplotlib · DuckDB (SQL) · Jupyter

## Dados

[Cybersecurity Threat Detection Dataset](https://www.kaggle.com/datasets/dhrubangtalukdar/cybersecurity-threat-detection-dataset) (Kaggle, licença MIT). Detalhes em [`data/README.md`](data/README.md).

## Autor

Vitor Bittencourt dos Santos · [LinkedIn] https://www.linkedin.com/in/vitor-bittencourt-5240992a8/