-- Players, volume and share of withdrawals per value tier over the last 7 days (dashboard chart).

WITH players AS (
    SELECT
        to_varchar       AS player,
        COUNT(*)         AS withdrawals,
        SUM(amount)      AS total_usdt,
        MAX(amount)      AS max_withdrawal,
        MIN(block_time)  AS first_tx,
        MAX(block_time)  AS last_tx
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - INTERVAL '7' DAY
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- USDT on Tron
      AND from_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'
    GROUP BY to_varchar
),

labeled AS (
    SELECT
        p.*,
        CASE
            WHEN p.max_withdrawal >= 1000000 THEN 'Internal Transfer'      -- casino internal moves, excluded below
            ELSE 'player'
        END AS receiver_type
    FROM players p
),

segmented AS (
    SELECT
        l.*,
        CASE
            WHEN l.total_usdt >= 100000 THEN 'Whale'
            WHEN l.total_usdt >= 50000  THEN 'High'
            WHEN l.total_usdt >= 25000  THEN 'Mid'
            WHEN l.total_usdt >= 10000  THEN 'Low'
            ELSE 'Casual'
        END AS player_tier
    FROM labeled l
    WHERE l.receiver_type = 'player'
),

tiers AS (
    SELECT
        player_tier,
        COUNT(*)         AS players_qty,
        SUM(total_usdt)  AS total_usdt
    FROM segmented
    GROUP BY player_tier
)

SELECT
    player_tier,
    players_qty,
    total_usdt,
    ROUND(total_usdt * 100 / SUM(total_usdt) OVER (), 2) AS share_pct      -- tier share of all player withdrawals
FROM tiers
ORDER BY CASE player_tier                                                  -- fixed tier order instead of alphabetical
    WHEN 'Whale' THEN 1
    WHEN 'High'  THEN 2
    WHEN 'Mid'   THEN 3
    WHEN 'Low'   THEN 4
    ELSE 5
END
