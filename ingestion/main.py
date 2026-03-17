import time
import subprocess

while True:
    print("Starting pipeline run...")

    subprocess.run(["python", "tickers.py"])
    subprocess.run(["python", "klines.py"])
    subprocess.run(["python", "binance_trades.py"])

    print("Running dbt transformations...")
    subprocess.run(["/home/kepha/dbtenv/bin/dbt", "run"], cwd="/home/kepha/crypto_pipeline/dbt_crypto")

    print("Pipeline run complete. Waiting 10 minutes for next run...")
    time.sleep(600)