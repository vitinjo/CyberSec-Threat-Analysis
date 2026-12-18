"""Funções para baixar e carregar o dataset de detecção de ameaças.

Uso pelo terminal (a partir da raiz do projeto):
    python -m src.dados
"""
from __future__ import annotations

import io
import urllib.request
import zipfile
from pathlib import Path

import pandas as pd

RAIZ = Path(__file__).resolve().parents[1]
PASTA_RAW = RAIZ / "data" / "raw"
ARQUIVO_CSV = PASTA_RAW / "cybersecurity.csv"

URL_KAGGLE = (
    "https://www.kaggle.com/api/v1/datasets/download/"
    "dhrubangtalukdar/cybersecurity-threat-detection-dataset"
)


def baixar_dataset(forcar: bool = False) -> Path:
    """Baixa o CSV do Kaggle para data/raw/, se ele ainda não estiver lá."""
    if ARQUIVO_CSV.exists() and not forcar:
        print(f"Dataset já existe em {ARQUIVO_CSV.relative_to(RAIZ)}")
        return ARQUIVO_CSV

    PASTA_RAW.mkdir(parents=True, exist_ok=True)
    print("Baixando dataset do Kaggle...")
    with urllib.request.urlopen(URL_KAGGLE, timeout=60) as resposta:
        conteudo = resposta.read()

    with zipfile.ZipFile(io.BytesIO(conteudo)) as arquivo_zip:
        arquivo_zip.extract(ARQUIVO_CSV.name, PASTA_RAW)

    print(f"Dataset salvo em {ARQUIVO_CSV.relative_to(RAIZ)}")
    return ARQUIVO_CSV


def carregar_dados(caminho: Path = ARQUIVO_CSV) -> pd.DataFrame:
    """Lê o CSV já convertendo a coluna de data/hora."""
    if not caminho.exists():
        raise FileNotFoundError(
            f"{caminho} não encontrado. Rode `python -m src.dados` "
            "ou copie o CSV baixado do Kaggle para data/raw/."
        )
    return pd.read_csv(caminho, parse_dates=["timestamp"])


if __name__ == "__main__":
    baixar_dataset()
