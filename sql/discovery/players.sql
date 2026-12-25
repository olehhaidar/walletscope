-- Player list: everyone who withdrew USDT from the seed wallet in the last 7 days, with totals and a value tier.

WITH players AS (
    SELECT
        to_varchar       AS player,
        COUNT(*)         AS withdrawals,
        SUM(amount)      AS total_usdt,
        MAX(amount)      AS max_withdrawal,
        MIN(block_time)  AS first_tx,
        MAX(block_time)  AS last_tx
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '7' day
        AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- USDT on Tron
        AND from_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM' 
    GROUP BY to_varchar
),

labeled AS (
    SELECT
        p.*,
        CASE
            WHEN p.max_withdrawal >= 1000000 THEN 'internal_transfer'   -- single transfers of $1M+ are casino internal moves, not players
            ELSE 'player'
        END AS receiver_type
    FROM players p
)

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
ORDER BY l.total_usdt DESC
