-- Daily unique players and USDT withdrawn from the seed wallet over the last 30 full days (dashboard chart).

SELECT
    block_date,
    COUNT(DISTINCT to_varchar)  AS unique_users,
    SUM(amount)                 AS total_usdt
FROM tokens_tron.transfers
WHERE block_date >= current_date - interval '30' day
  AND block_date < current_date                                            -- skip today, it is not complete yet
  AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'    -- USDT contract on Tron
  AND from_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM' -- Stake hot wallet
GROUP BY block_date
ORDER BY block_date
