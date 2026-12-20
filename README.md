# Análise de Ameaças Cibernéticas em Tráfego de Rede

Projeto de análise de dados sobre 10.000 eventos de rede rotulados (tráfego benigno e 9 tipos de ataque), guiado por uma pergunta prática de um time de segurança (SOC):

> **Quais sinais simples nos logs separam ataques de tráfego normal, e quantos alertas falsos uma detecção baseada neles geraria?**

## Status

- [x] **Etapa 1:** estrutura do projeto e auditoria de qualidade dos dados
- [x] **Etapa 2:** análise exploratória com SQL (DuckDB)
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

**Etapa 2: análise exploratória com SQL** ([notebook](notebooks/02_eda.ipynb) · [consultas](sql/02_eda.sql))

- **Quatro sinais simples cobrem 7 dos 9 tipos de ataque:**
  - SQL injection, XSS e command injection vêm **100% de ferramentas ou scripts**, nunca de navegador;
  - **100% dos port-scans** miram portas fora dos 10 serviços comuns;
  - **DDoS** envia em mediana 6,4 MB por evento, cerca de **290 vezes** o tráfego normal;
  - **brute-force (80%)** e **credential stuffing (75%)** saem de portas de origem abaixo de 1024, um artefato do dataset sintético, já que ataques reais usam portas efêmeras.
- **Todo sinal também aparece no tráfego benigno** (de 1% a 19% dos eventos), o que antecipa alarmes falsos.
- **Protocolo, horário e a flag de tráfego interno não diferenciam** ataques; **exploit-attempt e C2** não se destacam em nenhum sinal.

![Matriz de sinais](reports/figures/02_matriz_de_sinais.png)


## Como executar o projeto

Requer Python 3.10 ou superior.

```bash
git clone https://github.com/vitinjo/CyberSec-Threat-Analysis.git
cd CyberSec-Threat-Analysis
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

Vitor Bittencourt dos Santos · [LinkedIn](https://www.linkedin.com/in/vitor-bittencourt-5240992a8/)
