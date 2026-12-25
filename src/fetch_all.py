# Downloads the latest results of the WalletScope Dune queries and saves each one as a CSV in data/.

import os

import pandas as pd
import requests
from dotenv import load_dotenv

load_dotenv()                          # reads .env into environment variables
API_KEY = os.getenv("DUNE_API_KEY")


def fetch_query(query_id, filename):
    """Gets the last saved result of a Dune query and writes it to data/<filename>.csv."""
    url = f"https://api.dune.com/api/v1/query/{query_id}/results"
    headers = {"X-Dune-API-Key": API_KEY}        # the key goes in a header, never in the URL

    response = requests.get(url, headers=headers, timeout=30)
    response.raise_for_status()                  # stop on 4xx / 5xx instead of saving empty data

    rows = response.json()["result"]["rows"]     # table rows; the rest of the JSON is metadata
    df = pd.DataFrame(rows)
    df.to_csv(f"data/{filename}.csv", index=False)

    print(f"{filename}: saved {len(df)} rows")


fetch_query(9336460, "daily_withdrawals")
fetch_query(9336544, "segments_summary")
fetch_query(9336551, "whale_funders")
fetch_query(9378291, "top_deposits")
fetch_query(9378351, "shared_players")
