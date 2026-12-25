-- Classifies every USDT receiver on Tron for yesterday as exchange, micro-payment service, unlabeled service or other.

WITH receivers AS (
    SELECT
        to_varchar                    AS receiver,
        COUNT(DISTINCT from_varchar)  AS uniq_senders,
        SUM(amount)                   AS total_usdt,
        AVG(amount)                   AS avg_transfer
    FROM tokens_tron.transfers
    WHERE block_date = current_date - interval '1' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- USDT on Tron
    GROUP BY to_varchar
),

labeled AS (
    SELECT
        r.*,
        c.cex_name
    FROM receivers r
    LEFT JOIN cex.addresses c
           ON from_utf8(c.address) = r.receiver                            -- Tron addresses in cex.addresses are stored as UTF-8 bytes
          AND c.blockchain = 'tron'
),

classified AS (
    SELECT
        *,
        CASE
            WHEN cex_name IS NOT NULL                       THEN 'cex'
            WHEN uniq_senders >= 1000 AND avg_transfer < 10 THEN 'micro_service'
            WHEN uniq_senders >= 1000                       THEN 'service_unlabeled'
            ELSE 'other'
        END AS address_type
    FROM labeled
)

SELECT
    address_type,
    COUNT(*)         AS addresses,
    SUM(total_usdt)  AS volume
FROM classified
GROUP BY address_type
ORDER BY volume DESC
