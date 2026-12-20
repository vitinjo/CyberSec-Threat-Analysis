-- =====================================================================
-- 02 · Análise exploratória: consultas usadas no notebook 02_eda.ipynb
-- Banco: DuckDB. O caminho do CSV é relativo à raiz do projeto.
-- Funciona em qualquer cliente do DuckDB (CLI do DuckDB, DBeaver etc.).
-- =====================================================================

CREATE OR REPLACE TABLE logs AS
SELECT * FROM read_csv_auto('data/raw/cybersecurity.csv');

-- Estrutura da tabela
DESCRIBE logs;

-- 1. Visão geral
SELECT
    COUNT(*)                     AS total_eventos,
    SUM(label)                   AS ataques,
    ROUND(100.0 * AVG(label), 1) AS pct_ataques
FROM logs;

-- 2. Eventos por tipo
SELECT
    attack_type,
    COUNT(*)                                            AS eventos,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS pct_do_total
FROM logs
GROUP BY attack_type
ORDER BY eventos DESC;

-- 3. Volume enviado por tipo (média x mediana)
SELECT
    attack_type,
    COUNT(*)                AS eventos,
    ROUND(AVG(bytes_sent))  AS media_bytes,
    MEDIAN(bytes_sent)      AS mediana_bytes,
    MAX(bytes_sent)         AS maximo_bytes
FROM logs
GROUP BY attack_type
ORDER BY mediana_bytes DESC;

-- 4. Porta de destino incomum por tipo
SELECT
    attack_type,
    COUNT(*) AS eventos,
    ROUND(100.0 * AVG(
        CASE WHEN dst_port NOT IN (21, 22, 25, 53, 80, 443, 445, 1433, 3306, 3389)
             THEN 1 ELSE 0 END
    ), 1) AS pct_porta_incomum
FROM logs
GROUP BY attack_type
ORDER BY pct_porta_incomum DESC;

-- 5. Porta de origem abaixo de 1024 por tipo
SELECT
    attack_type,
    COUNT(*) AS eventos,
    ROUND(100.0 * AVG(CASE WHEN src_port < 1024 THEN 1 ELSE 0 END), 1) AS pct_origem_abaixo_1024
FROM logs
GROUP BY attack_type
ORDER BY pct_origem_abaixo_1024 DESC;

-- 6.1 Taxa de ataque por user-agent
SELECT
    user_agent,
    COUNT(*)                     AS eventos,
    SUM(label)                   AS ataques,
    ROUND(100.0 * AVG(label), 1) AS pct_ataque
FROM logs
GROUP BY user_agent
ORDER BY pct_ataque DESC;

-- 6.2 Categoria de user-agent por tipo
WITH eventos_com_categoria AS (
    SELECT
        *,
        CASE
            WHEN user_agent ILIKE '%sqlmap%' OR user_agent ILIKE '%zgrab%' THEN 'ferramenta'
            WHEN user_agent ILIKE 'curl%'    OR user_agent ILIKE 'python%' THEN 'script'
            WHEN user_agent ILIKE '%googlebot%'                             THEN 'robo_busca'
            ELSE 'navegador'
        END AS categoria_ua
    FROM logs
)
SELECT
    attack_type,
    COUNT(*)                                                   AS eventos,
    SUM(CASE WHEN categoria_ua = 'navegador'  THEN 1 ELSE 0 END) AS navegador,
    SUM(CASE WHEN categoria_ua = 'robo_busca' THEN 1 ELSE 0 END) AS robo_busca,
    SUM(CASE WHEN categoria_ua = 'script'     THEN 1 ELSE 0 END) AS script,
    SUM(CASE WHEN categoria_ua = 'ferramenta' THEN 1 ELSE 0 END) AS ferramenta
FROM eventos_com_categoria
GROUP BY attack_type
ORDER BY navegador / eventos;

-- 7.1 Taxa de ataque por protocolo
SELECT
    protocol,
    COUNT(*)                     AS eventos,
    SUM(label)                   AS ataques,
    ROUND(100.0 * AVG(label), 1) AS pct_ataque
FROM logs
GROUP BY protocol
ORDER BY protocol;

-- 7.2 Taxa de ataque por flag de tráfego interno
SELECT
    is_internal_traffic,
    COUNT(*)                     AS eventos,
    ROUND(100.0 * AVG(label), 1) AS pct_ataque
FROM logs
GROUP BY is_internal_traffic;

-- 7.3 Variação da taxa de ataque por hora do dia
WITH por_hora AS (
    SELECT
        HOUR(timestamp)    AS hora,
        COUNT(*)           AS eventos,
        100.0 * AVG(label) AS pct_ataque
    FROM logs
    GROUP BY HOUR(timestamp)
)
SELECT
    ROUND(MIN(pct_ataque), 1) AS menor_pct_hora,
    ROUND(MAX(pct_ataque), 1) AS maior_pct_hora,
    MIN(eventos)              AS menor_n_eventos_hora
FROM por_hora;

-- 8. Ataques por dia com média móvel de 7 dias
WITH por_dia AS (
    SELECT
        CAST(timestamp AS DATE) AS dia,
        COUNT(*)                AS eventos,
        SUM(label)              AS ataques
    FROM logs
    GROUP BY CAST(timestamp AS DATE)
)
SELECT
    dia,
    eventos,
    ataques,
    ROUND(AVG(ataques) OVER (
        ORDER BY dia
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 1) AS media_movel_7d
FROM por_dia
ORDER BY dia;

-- 9. Matriz de sinais por tipo
SELECT
    attack_type,
    COUNT(*) AS eventos,
    ROUND(100.0 * AVG(CASE WHEN user_agent ILIKE '%sqlmap%' OR user_agent ILIKE '%zgrab%'
                            OR user_agent ILIKE 'curl%'   OR user_agent ILIKE 'python%'
                           THEN 1 ELSE 0 END))                                        AS cliente_automatizado,
    ROUND(100.0 * AVG(CASE WHEN dst_port NOT IN (21, 22, 25, 53, 80, 443, 445, 1433, 3306, 3389)
                           THEN 1 ELSE 0 END))                                        AS porta_destino_incomum,
    ROUND(100.0 * AVG(CASE WHEN src_port < 1024 THEN 1 ELSE 0 END))                   AS porta_origem_baixa,
    ROUND(100.0 * AVG(CASE WHEN bytes_sent > 1000000 THEN 1 ELSE 0 END))              AS volume_acima_1mb
FROM logs
GROUP BY attack_type;
