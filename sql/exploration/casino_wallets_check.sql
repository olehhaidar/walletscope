-- Checks which casino hot wallets really pay players: unique receivers and USDT sent over the last 7 days.

WITH casinos (casino, address) AS (
    VALUES
        ('Stake',     'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'),
        ('1win',      'TRKZWuxZ5pPBoK3ei1nQDnjAo4YyUFUMKB'),
        ('Shuffle',   'TWGSJz33dNGMhQYhSRLSKKUyFNewh8JEnp'),
        ('Gamdom',    'TKDYroWqvxbEfJBmVa81rKCSoHn7sDCLQE'),
        ('Rainbet',   'TKBuRdEFxHGb9RWoUtZXYS7dGJC7sqGd6T'),
        ('Duel',      'TDWxBugxYrTWDUnrKEyNNQ1FNxXraN4SFk'),
        ('BetFury',   'TCY3Pt4YFh8MLPK6yUKzsDsGi7Tq3CMqo3'),
        ('CasinoBet', 'TAwRECE1AJgawySxGB8FmqhL8URs1hj1J2'),
        ('Roobet',    'TRYtrEkTFiZbuuzt7o7ac7TVeEC5PLsnQa')
)

SELECT
    c.casino,
    COUNT(DISTINCT t.to_varchar)  AS players,
    SUM(t.amount)                 AS total_usdt
FROM tokens_tron.transfers t
JOIN casinos c ON t.from_varchar = c.address
WHERE t.block_date >= current_date - interval '7' day
  AND t.contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'   -- USDT on Tron
  AND t.amount < 1000000                                                  -- drop casino internal transfers
GROUP BY c.casino
ORDER BY players DESC
