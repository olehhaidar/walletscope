-- Stake players who also received withdrawals from other casinos over the last 30 days (dashboard chart).

WITH casinos (casino, address) AS (
    VALUES                                                                -- Roobet and Gamdom are left out: their wallets had one receiver each
        ('1win',      'TRKZWuxZ5pPBoK3ei1nQDnjAo4YyUFUMKB'),
        ('Shuffle',   'TWGSJz33dNGMhQYhSRLSKKUyFNewh8JEnp'),
        ('Rainbet',   'TKBuRdEFxHGb9RWoUtZXYS7dGJC7sqGd6T'),
        ('Duel',      'TDWxBugxYrTWDUnrKEyNNQ1FNxXraN4SFk'),
        ('BetFury',   'TCY3Pt4YFh8MLPK6yUKzsDsGi7Tq3CMqo3'),
        ('CasinoBet', 'TAwRECE1AJgawySxGB8FmqhL8URs1hj1J2')
),

stake_players AS (
    SELECT DISTINCT to_varchar AS player
    FROM tokens_tron.transfers
    WHERE block_date >= current_date - interval '30' day
      AND contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t' -- USDT on Tron
      AND from_varchar = 'TZ8Ksz21Hk1tQuztCKCUJBRXStCav9uyjM'             -- Stake hot wallet
      AND amount < 1000000                                                -- drop casino internal transfers
)

SELECT
    c.casino,
    COUNT(DISTINCT t.to_varchar)  AS shared_players,
    SUM(t.amount)                 AS total_usdt                           -- withdrawn from the other casino, not from Stake
FROM tokens_tron.transfers t
JOIN casinos c       ON t.from_varchar = c.address
JOIN stake_players s ON t.to_varchar = s.player
WHERE t.block_date >= current_date - interval '30' day
  AND t.contract_address_varchar = 'TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t'
  AND t.amount < 1000000
GROUP BY c.casino
ORDER BY shared_players DESC
