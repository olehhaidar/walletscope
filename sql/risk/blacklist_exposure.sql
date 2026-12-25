-- Stake players (last 30 days) who received USDT directly from addresses blacklisted by Tether. Keep private: lists addresses.

WITH players AS (
    SELECT DISTINCT to_varchar AS player
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '30' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- USDT on Tron
      AND from_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'               -- Stake hot wallet
      AND to_varchar <> 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'                 -- exclude the USDT contract itself
),

blacklist AS (
    SELECT DISTINCT to_tron_address(_user) AS address                       -- _user is raw 20 bytes, convert to T... format
    FROM tether_tron.tether_usd_evt_addedblacklist
),

risky_inflows AS (
    SELECT
        to_varchar    AS player,
        from_varchar  AS risky_sender,
        amount,
        block_time
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '30' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'
      AND to_varchar   IN (SELECT player  FROM players)
      AND from_varchar IN (SELECT address FROM blacklist)
)

SELECT *
FROM risky_inflows
ORDER BY amount DESC
