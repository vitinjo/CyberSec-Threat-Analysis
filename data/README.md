# Dados

**Fonte:** [Cybersecurity Threat Detection Dataset](https://www.kaggle.com/datasets/dhrubangtalukdar/cybersecurity-threat-detection-dataset), publicado no Kaggle por Dhrubang Talukdar sob licença MIT.

O CSV não é versionado neste repositório. Para baixá-lo, rode na raiz do projeto:

```bash
python -m src.dados
```

Também é possível baixar manualmente pelo Kaggle e copiar `cybersecurity.csv` para `data/raw/`.

## Dicionário de dados

10.000 linhas, uma por evento de rede, de 01/10/2025 a 29/12/2025.

| Coluna | Significado | Tipo |
|---|---|---|
| `timestamp` | Data e hora do evento | data/hora |
| `src_ip` / `dst_ip` | IP de origem / destino | texto |
| `src_port` / `dst_port` | Porta de origem / destino | inteiro |
| `protocol` | Protocolo de transporte (TCP, UDP, ICMP) | categoria |
| `bytes_sent` / `bytes_received` | Volume enviado / recebido pela origem | inteiro |
| `user_agent` | Identificação do cliente HTTP (navegador, script, ferramenta) | texto |
| `url` | URL acessada, quando houver (32% vazia) | texto |
| `is_internal_traffic` | Indica se o tráfego é interno à rede (ver limitações) | booleano |
| `label` | **Alvo:** 0 = benigno, 1 = ataque | inteiro |
| `attack_type` | `benign` ou um de 9 tipos de ataque | categoria |

As limitações conhecidas desta base estão documentadas em [`notebooks/01_qualidade_dados.ipynb`](../notebooks/01_qualidade_dados.ipynb).
