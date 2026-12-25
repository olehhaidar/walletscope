-- Top 20 Stake deposit addresses by USDT sent to the hot wallet over the last 7 days (dashboard chart).

SELECT
    substr(from_varchar, 1, 4) || '...' || substr(from_varchar, -4)  AS deposit_address,   -- shortened, full addresses are not published
    COUNT(*)                                                         AS deposits,
    SUM(amount)                                                      AS total_usdt
FROM tokens_tron.transfers
WHERE block_date >= current_date - interval '7' day
  AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- USDT on Tron
  AND to_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'                 -- Stake hot wallet
GROUP BY from_varchar
HAVING MAX(amount) < 1000000                                            -- drop casino internal transfers
ORDER BY total_usdt DESC
LIMIT 20
