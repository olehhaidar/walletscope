-- Number of whales whose first funding came from a labeled exchange, per exchange (dashboard chart).

WITH players AS (
    SELECT
        to_varchar   AS player,
        SUM(amount)  AS total_usdt,
        MAX(amount)  AS max_withdrawal
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '7' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- USDT on Tron
      AND from_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'
    GROUP BY to_varchar
),

deposit_addresses AS (
    SELECT DISTINCT from_varchar AS address                                -- addresses that send USDT to the casino = its deposit addresses
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '90' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'
      AND to_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'
),

whales AS (
    SELECT player
    FROM players
    WHERE max_withdrawal < 1000000                                         -- drop casino internal transfers
      AND total_usdt >= 10000
      AND player NOT IN (SELECT address FROM deposit_addresses)
),

inflows AS (
    SELECT
        to_varchar    AS player,
        from_varchar  AS funder,
        amount,
        block_time
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '90' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'
      AND to_varchar IN (SELECT player FROM whales)
      AND from_varchar <> 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'                                    -- casino payouts are not funding
      AND amount >= 10                                                     -- ignore dust
),

first_funding AS (
    SELECT
        player,
        min_by(funder, block_time)  AS first_funder,                       -- sender of the earliest inflow
        MIN(block_time)             AS first_funded_at
    FROM inflows
    GROUP BY player
),

profiled AS (
    SELECT
        f.*,
        c.cex_name
    FROM first_funding f
    LEFT JOIN cex.addresses c
           ON c.address = to_utf8(f.first_funder)                          -- Tron addresses in cex.addresses are stored as UTF-8 bytes of the T... text
          AND c.blockchain = 'tron'
)

SELECT
    cex_name  AS funder_type,
    COUNT(*)  AS whales
FROM profiled
WHERE cex_name IS NOT NULL
GROUP BY cex_name
ORDER BY whales DESC
