# WalletScope

On-chain analysis of a crypto casino's players, starting from one public wallet.

The project covers **Stake**, USDT on **Tron**. From Stake's hot wallet it finds the players,
groups them by withdrawal volume, traces where whales got their first funds,
shows which other casinos they use and checks them against Tether's blacklist.

**Dashboard:** https://dune.com/sunrisezy/walletscope

<img width="1402" height="1178" alt="dune_dashboard" src="https://github.com/user-attachments/assets/f59753bf-4c64-41ec-8a86-0978a1da7428" />

## Key findings (December 2026)

- About 2-3k unique players withdraw every day, usually $10-30M in total, with no weekend drop.
- Whales ($100k+ in 7 days) account for about 65% of withdrawals, while being only 1-2% of players.
- The top 20 deposit addresses sent about $39M to Stake in 7 days.
- Stake shares the most players with Shuffle: 441 wallets received withdrawals from both within 30 days. 1win follows with 392.
- Among whales first funded from a labeled exchange, Binance leads, followed by Bybit and KuCoin. Most whales (about 93%) were first funded from addresses without an exchange label.
- 22 transfers reached players directly from addresses blacklisted by Tether (30 days).

## How it works

```
Dune (Tron transfers, exchange labels, Tether blacklist events)
   |  SQL: players -> tiers -> first funders -> shared players -> risk checks
   v
Dune dashboard
   |  Dune API
   v
src/fetch_all.py -> data/*.csv
```

SQL runs on Dune, where the data is. Python downloads the finished results through the Dune API.

## Repository layout

| Path | What it is |
| --- | --- |
| `sql/discovery/` | seed wallet overview, players, tiers, daily withdrawals, top deposits, shared players |
| `sql/profiler/` | first funder of each whale, groups of whales with one funder |
| `sql/risk/` | Tether blacklist exposure, dust and spam campaigns |
| `sql/exploration/` | supporting checks: USDT receivers on Tron, casino hot wallets |
| `src/fetch_all.py` | downloads Dune query results to `data/` |
| `seeds.csv` | known casino wallets, labels from Arkham |

## Run

You need a Dune API key.

```
python -m venv venv
venv\Scripts\activate            # Windows; on macOS/Linux: source venv/bin/activate
pip install -r requirements.txt
copy .env.example .env           # macOS/Linux: cp; then put your Dune API key into .env
python src/fetch_all.py
```

## Notes on the data

- `block_date` is the partition column, so transfer queries filter on it.
- USDT is selected by contract address, because the transfers table also holds TRX and fake tokens.
- In `cex.addresses`, Tron addresses are stored as UTF-8 bytes of the `T...` text, so joins use `to_utf8` / `from_utf8`.
- Receivers of a single transfer of $1M+ are treated as casino internal wallets and excluded.
- A "hot wallet" label is not enough: the Roobet and Gamdom wallets had one receiver each, so they were left out.

## Limitations

- One hot wallet per casino is covered, so real numbers are higher.
- A wallet is not a person: one player can use several wallets, and one deposit address is assumed to be one player.
- Exchange labels on Tron are incomplete.
- Whales that share a first funder are a hypothesis, not proof of one owner.
- Blacklist checks cover direct incoming transfers only.
