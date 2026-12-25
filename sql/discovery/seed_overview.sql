-- How much USDT goes in and out of the seed wallet over the last 7 days, and with how many counterparties.

SELECT
    CASE
        WHEN to_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM' THEN 'in'
        ELSE 'out'
    END                                      AS direction,
    COUNT(*)                                 AS transfers,
    COUNT(DISTINCT CASE
        WHEN to_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM' THEN from_varchar
        ELSE to_varchar
    END)                                     AS counterparties,
    SUM(amount)                              AS total_usdt,
    AVG(amount)                              AS avg_transfer,
    approx_percentile(amount, 0.5)           AS median_transfer
FROM tokens_tron.transfers
WHERE block_date >= current_date - interval '7' day                        -- partition filter, keeps the query cheap
  AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'    -- USDT on Tron
  AND (to_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM' OR from_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM')
GROUP BY 1
