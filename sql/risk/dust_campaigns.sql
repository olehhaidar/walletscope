-- Senders that hit many Stake players with tiny USDT transfers (spam ads, address poisoning) over the last 30 days.

WITH players AS (
    SELECT DISTINCT to_varchar AS player
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '30' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- USDT on Tron
      AND from_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'
),

dust AS (
    SELECT
        from_varchar  AS sender,
        to_varchar    AS player,
        amount
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '30' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- real USDT only, fake tokens are filtered out here
      AND to_varchar IN (SELECT player FROM players)
      AND from_varchar <> 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'                                    -- the casino itself is not a dust sender
      AND amount < 1
)

SELECT
    sender,
    COUNT(DISTINCT player)  AS players_hit,
    COUNT(*)                AS transfers,
    SUM(amount)             AS total_usdt
FROM dust
GROUP BY sender
HAVING COUNT(DISTINCT player) >= 5
ORDER BY players_hit DESC
